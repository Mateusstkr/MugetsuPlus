param([Parameter(Mandatory)][string]$Work, [Parameter(Mandatory)][string]$OutDir)
$ErrorActionPreference = 'Stop'
$dest = Join-Path $OutDir 'Core\Wiki'
$cache = Join-Path $Work 'wiki-dependencies'
New-Item -ItemType Directory -Force $dest,$cache | Out-Null

function Expand-VerifiedPackage($Name, $Uri, $Digest, $Folder) {
    $archive = Join-Path $cache "$Name.zip"
    if (!(Test-Path -LiteralPath $archive)) {
        Invoke-WebRequest -UseBasicParsing -Uri $Uri -OutFile $archive
    }
    if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $Digest) {
        throw "Unexpected checksum for $Name"
    }
    New-Item -ItemType Directory -Force $Folder | Out-Null
    & "$env:SystemRoot\System32\tar.exe" -xf $archive -C $Folder
    if ($LASTEXITCODE) { throw "Cannot unpack $Name" }
}

$version = '1.0.4402.50'
$sdk = Join-Path $cache 'sdk'
Expand-VerifiedPackage "webview2-$version" "https://api.nuget.org/v3-flatcontainer/microsoft.web.webview2/$version/microsoft.web.webview2.$version.nupkg" 'CE932A5FC2E49A050839434EEC3D31F8FF0B7CB8E2FFCC79CB541B256F4B1F2B' $sdk
Expand-VerifiedPackage 'enhanced-0.1.0' 'https://github.com/60GHz/aqw-wiki-enhanced/releases/download/v0.1.0/aqw-wiki-enhanced-chromium-v0.1.0.zip' '7C235053BE6833755C5AFC5257C08734C2A792BC6D55CA4C49AE79FA41825788' (Join-Path $dest 'Enhanced')

# The embedded Enhanced popup and the account page share the sync indicator.
$common = Join-Path $dest 'Enhanced/src/common.js'
[IO.File]::AppendAllText($common, [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'enhanced.js')))
[IO.File]::AppendAllText($common, [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'quests.js')))

# Start account restore during parsing, leaving DOM work at document_idle.
$manifestPath = Join-Path $dest 'Enhanced/manifest.json'
$manifest = Get-Content -Raw -LiteralPath $manifestPath | ConvertFrom-Json
$boot, $wiki = $manifest.content_scripts | Where-Object { $_.matches -contains '*://aqwwiki.wikidot.com/*' }
$boot.js += 'src/common.js'
$wiki.js = @($wiki.js | Where-Object { $_ -ne 'src/common.js' })
# The broader account script already loads common.js and the legend index.
$accountHover = $manifest.content_scripts | Where-Object { $_.js -contains 'src/content/account-hover.js' }
$accountHover.js = @('src/content/hover.js', 'src/content/account-hover.js')
[IO.File]::WriteAllText($manifestPath, ($manifest | ConvertTo-Json -Depth 12))

# The character page can still show ownership if Wiki art is unavailable.
$hoverPath = Join-Path $dest 'Enhanced/src/content/hover.js'
$hover = [IO.File]::ReadAllText($hoverPath)
$append = 'document.body.appendChild(card);'
$wait = 'const data = await dataP;'
if (!$hover.Contains($append) -or !$hover.Contains($wait)) { throw 'Unexpected Enhanced hover engine' }
$hover = $hover.Replace($append, $append + ' AQWE.charStatus?.(card, data.title || currentAnchor?.textContent.trim());')
$hover = $hover.Replace($wait, @'
if (AQWE.charStatus && my === token && anchorEl.matches(":hover")) {
                // Give an immediate local answer while the preview downloads.
                remove();
                card = document.createElement("div");
                card.className = "aqwe-hover";
                document.body.appendChild(card);
                AQWE.charStatus(card, anchorEl.textContent.trim());
                place();
            }
            const data = await dataP;
'@)
# Fit even dual-image detailed cards within a short or narrow WebView.
$measure = 'const pad = 18, W = card.offsetWidth, H = card.offsetHeight;'
if (!$hover.Contains($measure)) { throw 'Unexpected Enhanced preview layout' }
$hover = $hover.Replace($measure, @'
const scale = Math.min(1, Math.max(1, innerWidth - 16) / card.offsetWidth,
            Math.max(1, innerHeight - 16) / card.offsetHeight);
        card.style.transformOrigin = "top left";
        card.style.transform = 'scale(' + scale + ')';
        const pad = 18, W = card.offsetWidth * scale, H = card.offsetHeight * scale;
'@)
$hover = $hover.Replace('function place() {', 'window.addEventListener("resize", place); function place() {')
[IO.File]::WriteAllText($hoverPath, $hover)

$wikiStyle = Join-Path $dest 'Enhanced/src/content/wiki.css'
[IO.File]::AppendAllText($wikiStyle, [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'responsive.css')))
$wikiPath = Join-Path $dest 'Enhanced/src/content/wiki.js'
$wikiSource = [IO.File]::ReadAllText($wikiPath)
$read = 'const state = await AQWE.storage.get('
if (!$wikiSource.Contains($read)) { throw 'Missing Wiki inventory read' }
[IO.File]::WriteAllText($wikiPath, $wikiSource.Replace($read, "await AQWE.accountReady;$([Environment]::NewLine)    $read"))

# The Wiki now schedules startup sync. Share a request with manual and periodic refresh.
$workerPath = Join-Path $dest 'Enhanced/src/background.js'
$worker = [IO.File]::ReadAllText($workerPath)
# Keep optional usage reporting disabled even for existing profiles.
$telemetry = 'const TELEMETRY_URL = "https://aqwe-telemetry.60ghz.workers.dev/";'
if (!$worker.Contains($telemetry)) { throw 'Review upstream telemetry settings before packaging' }
$worker = $worker.Replace($telemetry, 'const TELEMETRY_URL = "";')
$worker = $worker -replace '(?m)(    fetchBoosts\(\);\r?\n)    trySync\(\);\r?\n', '$1'
# The account service can return a login page instead of JSON after expiration.
$worker = $worker.Replace('const json = await res.json();', 'if (res.redirected && res.headers.get("content-type")?.includes("text/html")) throw new Error("Not logged in");
    const json = await res.json();')
$sync = @"
let pendingInventory;
function trySync() {
    return pendingInventory ??= refreshInventory().finally(() => { pendingInventory = null; });
}
async function refreshInventory() {
"@
if (!$worker.Contains('async function trySync() {')) { throw 'Missing inventory sync' }
[IO.File]::WriteAllText($workerPath, $worker.Replace('async function trySync() {', $sync))

$native = Join-Path $sdk 'build\native'
& cl.exe /nologo /std:c++20 /O2 /MT /EHsc /utf-8 "/I$native\include" "$PSScriptRoot\panel.cpp" "/Fo$cache\panel.obj" "/Fe$dest\Wiki.exe" /link /SUBSYSTEM:WINDOWS "$native\x64\WebView2LoaderStatic.lib" user32.lib gdi32.lib shell32.lib ole32.lib oleaut32.lib version.lib shlwapi.lib advapi32.lib uuid.lib
if ($LASTEXITCODE) { throw 'Wiki build failed. Use the x64 Visual Studio developer shell.' }

