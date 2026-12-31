# Builds Mugetsu+.exe from Ruffle's source and the patches in this folder.
#
#   powershell -ExecutionPolicy Bypass -File build-windows.ps1            (with the speed profile)
#   powershell -ExecutionPolicy Bypass -File build-windows.ps1 -NoPgo     (without it)
#   powershell -ExecutionPolicy Bypass -File build-windows.ps1 -PrepareOnly   (patched source only, no build)
#
# Needs: Rust (the version in RUST_VERSION), Java 17+ (Ruffle compiles its Flash classes
# with it) and git. The result is build\out\Mugetsu+.exe.
#
# Optional, for building without downloads: MUGETSU_RUFFLE_REMOTE (a local clone of Ruffle
# to fetch the commit from) and MUGETSU_CRATES_DIR (a folder with the unpacked crates, e.g.
# Cargo's registry/src/index.crates.io-*).
param([switch]$NoPgo, [switch]$PrepareOnly)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$work = Join-Path $root 'build'
$ruffle = Join-Path $work 'ruffle'
$out = Join-Path $work 'out'

function Run($exe, [string[]]$arguments) {
    & $exe @arguments
    if ($LASTEXITCODE -ne 0) { throw "$exe $($arguments -join ' ') failed ($LASTEXITCODE)" }
}

$commit = (Get-Content (Join-Path $root 'RUFFLE_COMMIT') -Raw).Trim()
$remote = if ($env:MUGETSU_RUFFLE_REMOTE) { $env:MUGETSU_RUFFLE_REMOTE } else { 'https://github.com/ruffle-rs/ruffle.git' }

# 1. Ruffle at the commit Mugetsu+ is based on (only that commit is downloaded).
function Clear-GeneratedFolder([string]$path) {
    if (!(Test-Path -LiteralPath $path)) { return }
    $folder = Get-Item -LiteralPath $path -Force
    if ($folder.LinkType -or (Get-Item -LiteralPath $work -Force).LinkType -or
        $folder.Parent.FullName -ne $work -or $folder.Name -notin @('ruffle','out')) {
        throw "Unexpected build path $path"
    }
    Remove-Item -LiteralPath $folder.FullName -Recurse -Force
}
Clear-GeneratedFolder $ruffle
New-Item -ItemType Directory -Force $ruffle | Out-Null
Run git @('-C', $ruffle, 'init', '-q')
# Ruffle's tests have paths longer than Windows' old 260-character limit.
Run git @('-C', $ruffle, 'config', 'core.longpaths', 'true')
Run git @('-C', $ruffle, 'config', 'core.autocrlf', 'false')
Run git @('-C', $ruffle, 'fetch', '-q', '--depth', '1', $remote, $commit)
Run git @('-C', $ruffle, '-c', 'advice.detachedHead=false', 'checkout', '-q', 'FETCH_HEAD')

# 2. Mugetsu+'s changes to Ruffle.
Run git @('-C', $ruffle, 'apply', '--whitespace=nowarn', (Join-Path $root 'patches\ruffle.patch'))

Copy-Item (Join-Path $root 'Core/Wiki/bridge.rs') (Join-Path $ruffle 'desktop/src/wiki.rs')
Copy-Item (Join-Path $root 'Core/Wiki/menu.rs') (Join-Path $ruffle 'core/src/display_object/wiki_menu.rs')
Copy-Item (Join-Path $root 'Core/Stats/stats.rs') (Join-Path $ruffle 'core/src/display_object/stats.rs')

Copy-Item (Join-Path $root 'Core/Enhancements/EnhancementTips.as') (Join-Path $ruffle 'core/src/avm2/globals/EnhancementTips.as')
Copy-Item (Join-Path $root 'Core/Enhancements/Consumables.as') (Join-Path $ruffle 'core/src/avm2/globals/Consumables.as')
Copy-Item (Join-Path $root 'Core/Dailies/DailyPanel.as') (Join-Path $ruffle 'core/src/avm2/globals/DailyPanel.as')
Copy-Item (Join-Path $root 'Core/Ultras/Ultras.as') (Join-Path $ruffle 'core/src/avm2/globals/Ultras.as')
Copy-Item (Join-Path $root 'Core/Enhancements/enhancements.rs') (Join-Path $ruffle 'core/src/avm2/enhancements.rs')

# Offline chat translation
Run git @('-C', $ruffle, 'apply', '--whitespace=nowarn', (Join-Path $root 'patches\translator.patch'))
Copy-Item "$root/Core/Translator/installer.rs" "$ruffle/desktop/src/installer.rs"
Copy-Item "$root/Core/Translator/translator_path.rs" "$ruffle/core/src/translator_path.rs"
$avm=Join-Path $ruffle 'core/src/avm2'
Copy-Item "$root/Core/Translator/local_chat.rs" "$avm/globals/flash/net/local_chat.rs"
Copy-Item "$root/Core/Translator/LocalChat.as" "$avm/globals/flash/net/LocalChat.as"
Add-Content "$avm/globals/flash/net.rs" 'pub mod local_chat;' -Encoding UTF8
Add-Content "$avm/globals/globals.as" 'include "flash/net/LocalChat.as"' -Encoding UTF8
Copy-Item "$root/Core/Translator/ChatTranslator.as" "$avm/globals/ChatTranslator.as"

# 3. The libraries Mugetsu+ changes, from crates.io, patched into ruffle\patches\.
$crates = @(
    @{ Name = 'wgpu-core'; Version = '30.0.2'; SHA256 = 'AD661DA2EE99F208C30090B585284B2AB5B8BF2358DDF2D2215592808EC62F1A' },
    @{ Name = 'wgpu-hal'; Version = '30.0.2'; SHA256 = 'A57452FE453658E141AAFDB09DE1028AFA498805FAB518238DDF372A518813FF' },
    @{ Name = 'gc-arena'; Version = '0.7.0'; SHA256 = '160A11F93020EEA95CB4C59E2EDA2E4C6353F75AA4FBB01F2BF8729B2E4D6DD2' },
    @{ Name = 'lyon_path'; Version = '1.0.7'; SHA256 = '0047F508CD7A85AD6BAD9518F68CCE7B1BF6B943FB71F6DA0EE3BC1E8CB75F25' },
    @{ Name = 'lyon_algorithms'; Version = '1.0.5'; SHA256 = 'F13C9BE19D257C7D37E70608ED858E8EAB4B2AFCEA2E3C9A622E892ACBF43C08' },
    @{ Name = 'gpu-allocator'; Version = '0.28.0'; SHA256 = '51255EA7CFAADB6C5F1528D43E92A82ACB2B96C43365989A28B2D44EE38F8795' }
)
New-Item -ItemType Directory -Force (Join-Path $ruffle 'patches') | Out-Null
foreach ($crate in $crates) {
    $name = $crate.Name
    $full = "$name-$($crate.Version)"
    $dest = Join-Path $ruffle "patches\$name"
    if ($env:MUGETSU_CRATES_DIR) {
        Copy-Item -Recurse (Join-Path $env:MUGETSU_CRATES_DIR $full) $dest
    } else {
        $archive = Join-Path $work "$full.crate"
        Invoke-WebRequest -UseBasicParsing "https://static.crates.io/crates/$name/$full.crate" -OutFile $archive
        if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $crate.SHA256) {
            throw "Unexpected checksum for $full"
        }
        $unpack = Join-Path $work 'crates'
        New-Item -ItemType Directory -Force $unpack | Out-Null
        # Windows' own tar (another tar on PATH, e.g. Git's, reads 'C:' as a remote host).
        Run (Join-Path $env:SystemRoot 'System32\tar.exe') @('-xzf', $archive, '-C', $unpack)
        Move-Item (Join-Path $unpack $full) $dest
    }
    Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $dest '.cargo_vcs_info.json')
    # From Ruffle's folder: inside a repository, git apply skips paths outside the current folder.
    Run git @('-C', $ruffle, 'apply', '--whitespace=nowarn', '-p1', "--directory=patches/$name",
        (Join-Path $root "patches\$name.patch"))
}

if ($PrepareOnly) {
    Write-Host "Patched source ready in $ruffle"
    return
}

# 4. Build, for any 64-bit processor (x86-64; the builds up to 1.6.0 were x86-64-v3 and needed
# AVX2); paths in the program are shortened.
$flags = @('-Ctarget-feature=+crt-static', '-Ctarget-cpu=x86-64',
    "--remap-path-prefix=$ruffle=ruffle", "--remap-path-prefix=$env:USERPROFILE=home")
if ($env:CARGO_HOME) { $flags += "--remap-path-prefix=$env:CARGO_HOME=cargo" }
if (-not $NoPgo) {
    # The speed profile (PGO), recorded while playing AQW.
    $pgo = Join-Path $work 'pgo'
    Expand-Archive -Force (Join-Path $root 'pgo\aqw.profdata.zip') $pgo
    $flags += "-Cprofile-use=$(Join-Path $pgo 'aqw.profdata')"
}
$env:CARGO_ENCODED_RUSTFLAGS = $flags -join [char]31
$env:CARGO_TARGET_DIR = Join-Path $work 'target'
Push-Location $ruffle
try { Run cargo @('build', '--locked', '--package', 'ruffle_desktop', '--profile', 'dist') } finally { Pop-Location }

Clear-GeneratedFolder $out
New-Item -ItemType Directory -Force $out | Out-Null
Copy-Item -Force (Join-Path $env:CARGO_TARGET_DIR 'dist\ruffle_desktop.exe') (Join-Path $out 'Mugetsu+.exe')
& (Join-Path $root 'Core/Wiki/build.ps1') -Work $work -OutDir $out
# Include public distribution files only. User profiles stay in LocalAppData.
$packageRoot = Split-Path -Parent $root
$translator = Join-Path $out 'Core/Translator'
New-Item -ItemType Directory -Force $translator | Out-Null
Copy-Item -LiteralPath (Join-Path $root 'Core/Translator/translate.py') -Destination $translator -Force
foreach ($name in 'README.md', 'LICENSE', 'THIRD-PARTY-NOTICES.txt', 'LICENSES') {
    Copy-Item -LiteralPath (Join-Path $packageRoot $name) -Destination $out -Recurse -Force
}
foreach ($name in 'Core/Translator/translate.py', 'Core/Wiki/Wiki.exe', 'Core/Wiki/Enhanced/manifest.json', 'Core/Wiki/Enhanced/src/common.js') {
    if (!(Test-Path -LiteralPath (Join-Path $out $name) -PathType Leaf)) {
        throw "Missing release file: $name"
    }
}
Write-Host "Built $(Join-Path $out 'Mugetsu+.exe')"
