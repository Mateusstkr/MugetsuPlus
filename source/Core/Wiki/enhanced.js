
// Mugetsu+ integration for WebView2. Only the sync state is sent to the toolbar.
(() => {
    const isPopup = location.protocol === "chrome-extension:" && location.pathname === "/src/popup/popup.html";
    const isAccount = location.hostname === "account.aq.com";
    const isWiki = location.hostname === "aqwwiki.wikidot.com";
    if (window !== top || !(isPopup || isAccount || isWiki)) return;

    if (isWiki && openMugetsuQuest()) return;
    if (isAccount) {
        const remember = document.querySelector("input#rememberMe[type=checkbox]");
        if (remember) remember.checked = true;
    }
    const report = state => {
        document.documentElement.dataset.mugetsuSync = state;
    };
    const authError = error => /^(Not logged in|HTTP 401|HTTP 403)$/.test(error);
    // Keep the character preview in sync even when inventory arrives after page load.
    const isCharacter = isAccount && /^\/CharPage(?:\/|$)/i.test(location.pathname);
    let index, inventoryMessage, activeBadge;
    function renderBadge() {
        if (!activeBadge?.isConnected) return;
        const item = index?.get(activeBadge.dataset.title);
        const where = item?.qi ? "inv" : item?.qb ? "bank" : "";
        const name = activeBadge.parentElement.querySelector(".aqwe-hover-name");
        name?.classList.toggle("aqwe-name-inv", where === "inv");
        name?.classList.toggle("aqwe-name-bank", where === "bank");
        activeBadge.style.color = where === "inv" ? "var(--hv-owned)" :
            where === "bank" ? "var(--hv-bank)" : "var(--hv-text)";
        activeBadge.textContent = where === "inv" ? "No invent\u00e1rio" :
            where === "bank" ? "No banco" : inventoryMessage || "Sincronizando\u2026";
    }
    function updateInventory(inventory, error) {
        if (!isCharacter) return;
        index = !authError(error) && Array.isArray(inventory?.items)
            ? AQWE.ownedIndex(inventory.items) : null;
        inventoryMessage = !index ? "Entre para conferir seus itens" :
            error || inventory.items.length < inventory.serverTotal
                ? "Invent\u00e1rio incompleto" : "Voc\u00ea n\u00e3o tem este item";
        renderBadge();
    }
    if (isCharacter) {
        AQWE.charStatus = (card, title) => {
            activeBadge = document.createElement("div");
            activeBadge.dataset.title = title;
            activeBadge.className = "aqwe-hover-cap";
            activeBadge.style.cssText = "font-weight:700;text-align:center;white-space:nowrap";
            card.appendChild(activeBadge);
            renderBadge();
        };
    }
    let revision = 0;
    AQWE.api.storage.onChanged.addListener((changes, area) => {
        if (area !== "local") return;
        if (isCharacter && (changes.inventory || changes.inventoryError)) {
            AQWE.storage.get({ inventory: null, inventoryError: null })
                .then(state => updateInventory(state.inventory, state.inventoryError));
        }
        if (changes.inventory?.newValue?.at) {
            revision++;
            report("ready");
        } else if (authError(changes.inventoryError?.newValue) || changes.inventory) {
            revision++;
            report("login");
        }
    });

    // Read the saved inventory while the Wiki HTML loads.
    async function restore() {
        const before = revision;
        const { inventory, inventoryError, lastInventoryAttempt } = await AQWE.storage.get({
            inventory: null, inventoryError: null, lastInventoryAttempt: 0
        });
        if (before !== revision) return;
        updateInventory(inventory, inventoryError);
        const cached = !!inventory?.at && !authError(inventoryError);
        if (cached) report("ready");
        if (!isWiki) {
            if (!cached) report("login");
            return;
        }
        const now = Date.now();
        if (cached && now - Math.max(inventory.at, lastInventoryAttempt) < 300000) return;
        if (!cached && authError(inventoryError) && now - lastInventoryAttempt < 30000) {
            report("login");
            return;
        }
        await AQWE.storage.set({ lastInventoryAttempt: now });
        const sync = AQWE.send({ type: "SYNC_NOW" }).then(result => {
            if (before !== revision) return;
            if (result?.ok) report("ready");
            else if (!cached || authError(result?.error)) report("login");
        });
        if (!cached) await Promise.race([sync, new Promise(resolve => setTimeout(resolve, 1400))]);
    }
    const restored = restore();
    if (isWiki) AQWE.accountReady = restored;
    if (!isPopup) return;

    // Only expose popup features which work without Chromium's tab strip.
    const style = document.createElement("style");
    style.textContent = [
        "html{width:100%;overflow:auto;background:var(--surface)}",
        "body{margin:0 auto;width:100%;max-width:520px}",
        "section:has(.search-box),section.goals,.foot,.builtin-note{display:none}",
        ".boost-row:empty{display:block;color:var(--muted);font-size:12px;text-align:center}",
        ".boost-row:empty::after{content:'Nenhum boost ativo informado'}",
        ".pref-row{flex-wrap:wrap;gap:12px}",
        ".pref-desc{white-space:normal}"
    ].join("\n");
    document.head.appendChild(style);
    const sync = document.getElementById("sync-btn");
    sync.addEventListener("click", async e => {
        e.stopImmediatePropagation();
        sync.disabled = true;
        sync.classList.add("spin");
        try {
            const result = await AQWE.send({ type: "SYNC_NOW" });
            if (!result?.ok) location.assign("https://account.aq.com/AQW/Inventory");
        } finally {
            sync.disabled = false;
            sync.classList.remove("spin");
        }
    }, true);
    AQWE.api.storage.onChanged.addListener((changes, area) => {
        if (area === "local" && changes.boost) {
            document.getElementById("boost").replaceChildren();
            paintBoost(changes.boost.newValue);
        }
    });
    AQWE.send({ type: "REFRESH_BOOSTS" });
})();

// The game's quest W sends qData.sName, without an NPC or quest ID.
function openMugetsuQuest() {
    const prefix = "/search:site/a/p/q/";
    const key = text => text.normalize("NFKD").toLowerCase().replace(/[^\p{L}\p{N}]/gu, "");
    const clean = text => text.trim().toLowerCase().replace(/[‘’]/g, "'").replace(/\s+/g, " ");
    const destination = (slug, name) =>
        "https://aqwwiki.wikidot.com/" + slug + "?mugetsuQuest=" + encodeURIComponent(name);

    if (location.pathname.startsWith(prefix)) {
        let name;
        try {
            name = decodeURIComponent(location.href.slice(location.origin.length + prefix.length)).trim();
        } catch {
            return false;
        }
        if (!name) return false;
        const exact = clean(name);
        const normalized = key(name);
        const suggestions = [];
        const bundled = mugetsuQuestPages();

        function lookup(pages) {
            let fallback;
            for (const [slug, titles] of Object.entries(pages)) {
                for (const title of titles) {
                    if (clean(title) === exact) return destination(slug, title);
                    const candidate = key(title);
                    if (normalized && normalized === candidate) fallback ??= destination(slug, title);
                    else if (normalized.length >= 4 && candidate.includes(normalized) && suggestions.length < 8)
                        suggestions.push([slug, title]);
                }
            }
            return fallback;
        }

        const local = lookup(bundled);
        if (local) {
            location.replace(local);
            return true;
        }

        // No startup task or polling. A missing title is the only update trigger.
        const controller = new AbortController();
        window.addEventListener("pagehide", () => controller.abort(), { once: true });
        const ready = document.readyState === "loading"
            ? new Promise(resolve => document.addEventListener("DOMContentLoaded", resolve, { once: true }))
            : Promise.resolve();
        let finished = false;
        ready.then(() => {
            const page = document.querySelector("#page-content");
            if (!finished && page && !controller.signal.aborted)
                page.replaceChildren("Procurando a missão na Wiki…");
        });
        findNewQuest(bundled, lookup, controller.signal).catch(() => null).then(async url => {
            finished = true;
            if (controller.signal.aborted) return;
            if (url) {
                location.replace(url);
                return;
            }
            await ready;
            const page = document.querySelector("#page-content");
            if (!page || controller.signal.aborted) return;
            page.replaceChildren("Missão ainda não encontrada no índice: " + name);
            for (const [slug, title] of [...suggestions, ["quests", "Ver todas as missões"]]) {
                const link = document.createElement("a");
                link.href = slug === "quests" ? "/quests" : destination(slug, title);
                link.textContent = title;
                page.append(document.createElement("br"), link);
            }
        });
        return true;
    }

    const title = new URLSearchParams(location.search).get("mugetsuQuest");
    if (!title) return false;
    document.addEventListener("DOMContentLoaded", () => requestAnimationFrame(() => {
        const tabs = [...document.querySelectorAll("#page-content .yui-nav > li > a")];
        const tab = tabs.find(a => clean(a.textContent) === clean(title)) ||
            tabs.find(a => key(title) && key(a.textContent) === key(title));
        if (!tab) return;
        // Reveal parent tab sets before selecting a nested quest.
        const chain = [tab];
        let set = tab.closest(".yui-navset");
        while (set) {
            const panel = set.closest(".yui-content > div");
            if (!panel) break;
            const index = [...panel.parentElement.children].indexOf(panel);
            set = panel.parentElement.closest(".yui-navset");
            const parent = set?.querySelectorAll(":scope > .yui-nav > li > a")[index];
            if (parent) chain.unshift(parent);
        }
        // Wikidot initializes YUI asynchronously, sometimes after the load event.
        const select = attempts => {
            for (const a of chain) {
                if (!a.parentElement.classList.contains("selected")) a.click();
                if (!a.parentElement.classList.contains("selected") && attempts > 0) {
                    setTimeout(() => select(attempts - 1), 100);
                    return;
                }
            }
            tab.scrollIntoView({ block: "center", inline: "nearest" });
        };
        select(30);
    }), { once: true });
    return false;
}

// Keep just the additions to the bundled index in this WebView2 profile.
// Timestamps are checked only on a miss. Closing the page cancels the request.
async function findNewQuest(bundled, lookup, signal) {
    const storage = AQWE.api.storage.local;
    const key = "mugetsuQuestIndexV1";
    const saved = (await storage.get(key).catch(() => ({})))[key] || {};
    const previous = saved.pages || {};
    const cached = lookup(previous);
    if (cached || signal.aborted || Date.now() < saved.nextCheck) return cached;

    const timeout = new AbortController();
    const timer = setTimeout(() => timeout.abort(), 15000);
    const options = {
        signal: AbortSignal.any([signal, timeout.signal]),
        credentials: "omit", referrerPolicy: "no-referrer", cache: "no-store"
    };
    const persist = async (data, delay) => {
        if (!signal.aborted) await storage.set({
            [key]: { ...data, nextCheck: Date.now() + delay }
        }).catch(() => {});
    };
    const hour = 3600000;
    try {
        // Compare the file version before downloading the full quest database.
        const meta = await fetch("https://api.github.com/repos/R41CY/AQWikiTools/contents/data/quests.json", options)
            .then(r => r.ok ? r.json() : null).catch(() => null);
        const sha = /^[0-9a-f]{40}$/.test(meta?.sha) ? meta.sha : "";
        if (sha && sha === saved.sha) {
            await persist(saved, hour);
            return null;
        }
        const limit = 32 * 1024 * 1024;
        if (meta?.size > limit) throw new Error("Quest data too large");
        const response = await fetch("https://raw.githubusercontent.com/R41CY/AQWikiTools/HEAD/data/quests.json", options);
        if (!response.ok || Number(response.headers.get("content-length")) > limit)
            throw new Error("Quest data unavailable");
        const data = await response.json();
        const additions = Object.create(null);
        let count = 0;
        for (const page of Object.values(data)) {
            if (!/^\/[a-z0-9-]{1,150}$/.test(page?.slug) || !Array.isArray(page.quests)) continue;
            const slug = page.slug.slice(1);
            const known = new Set([...(Object.hasOwn(bundled, slug) ? bundled[slug] : []),
                ...(Object.hasOwn(previous, slug) ? previous[slug] : [])]);
            for (const quest of page.quests) {
                const title = quest?.name;
                if (typeof title !== "string" || !title.trim() || title.length > 512) continue;
                count++;
                if (known.has(title)) continue;
                known.add(title);
                (additions[slug] ??= []).push(title);
            }
        }
        if (!count) throw new Error("Empty quest index");
        const pages = { ...previous };
        for (const [slug, titles] of Object.entries(additions))
            pages[slug] = Object.hasOwn(previous, slug) ? previous[slug].concat(titles) : titles;
        await persist({ pages, sha }, hour);
        return lookup(additions);
    } catch {
        await persist(saved, 5 * 60000);
        return null;
    } finally {
        clearTimeout(timer);
    }
}
