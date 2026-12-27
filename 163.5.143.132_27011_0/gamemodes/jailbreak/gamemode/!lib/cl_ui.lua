-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/!lib/cl_ui.lua
-- Shared base for every HTML UI (HUD, TAB, craft, vending machine).
-- Each UI gets: the charter as CSS variables, the fonts, a reset, and a JS bridge "JB".
-- Lua -> JS : JailBreak.UI:Push(panel, "event", data)  => JB.on("event", function(data) ... end) in the page
JailBreak.UI = JailBreak.UI or {}

local FONT_FILES = {
    { family = "Barlow Condensed", weight = 600, file = "BarlowCondensed-SemiBold.ttf" },
    { family = "Barlow Condensed", weight = 700, file = "BarlowCondensed-Bold.ttf" },
    { family = "Barlow",           weight = 500, file = "Barlow-Medium.ttf" },
    { family = "Barlow",           weight = 700, file = "Barlow-Bold.ttf" },
}

function JailBreak.UI:ThemeCSS()
    local lines = { ":root{" }
    for name, value in SortedPairs(JailBreak.Theme.colors) do
        lines[#lines + 1] = "--" .. name .. ":" .. value .. ";"
    end
    lines[#lines + 1] = "--font-display:'Barlow Condensed','Arial Narrow',sans-serif;"
    lines[#lines + 1] = "--font-sans:'Barlow','Segoe UI',sans-serif;"
    lines[#lines + 1] = "}"

    -- Fonts ship with the gamemode (content/resource/fonts). Google Fonts is only a fallback.
    for _, f in ipairs(FONT_FILES) do
        lines[#lines + 1] = string.format(
            "@font-face{font-family:'%s';font-weight:%d;src:url('asset://garrysmod/resource/fonts/%s') format('truetype');}",
            f.family, f.weight, f.file)
    end
    return table.concat(lines, "\n")
end

local BASE_CSS = [==[
*{box-sizing:border-box}
html,body{margin:0;padding:0;width:100%;height:100%;overflow:hidden;background:transparent;
  color:var(--ink);font-family:var(--font-sans);-webkit-font-smoothing:antialiased;user-select:none}
.hidden{display:none!important}
*:focus{outline:none}
/* Scrollbars in the charter for every page (the default white Windows bar is never shown).
   Rule: any list that is rebuilt while open must keep its scroll position (save scrollTop, rebuild, put it back). */
::-webkit-scrollbar{width:8px;height:8px}
::-webkit-scrollbar-track,::-webkit-scrollbar-corner{background:transparent}
::-webkit-scrollbar-thumb{background:#3a4652;border-radius:4px}
::-webkit-scrollbar-thumb:hover{background:#58697a}
::-webkit-scrollbar-button{display:none}
]==]

local BRIDGE_JS = [==[
window.JB = {
  handlers: {},
  on: function (event, fn) { (this.handlers[event] = this.handlers[event] || []).push(fn); },
  emit: function (event, data) { (this.handlers[event] || []).forEach(function (fn) { fn(data); }); }
};
// No keyboard navigation in game menus: Tab must not select buttons or rows
document.addEventListener("keydown", function (e) { if (e.keyCode === 9) e.preventDefault(); }, true);
// (text fields keep focus: the chat needs it)
document.addEventListener("focusin", function (e) { var t = e.target; if (t && t.blur && t.tagName !== "INPUT" && t.tagName !== "TEXTAREA") t.blur(); }, true);
]==]

-- Builds a complete HTML document for a UI.
function JailBreak.UI:Document(body, css, js)
    return table.concat({
        "<!doctype html><html lang='fr'><head><meta charset='utf-8'>",
        "<link href='https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@600;700&family=Barlow:wght@500;700&display=swap' rel='stylesheet'>",
        "<style>", self:ThemeCSS(), BASE_CSS, css or "", "</style>",
        "<script>", BRIDGE_JS, self.IconsJS or "", self.BadgeJS or "", "</script>",
        "</head><body>", body or "",
        "<script>", js or "", "</script>",
        "</body></html>"
    })
end

---------------------------------------------------------------------------
-- Lua autorefresh
-- Every UI file keeps its panel in a local. When a file is saved it runs again, that local is empty and
-- nothing can close the old panel any more: it stayed on screen, with the mouse. So each window is also
-- listed here, in a table that survives the refresh, with the function that closes it.
---------------------------------------------------------------------------
JailBreak.UI.Tracked = JailBreak.UI.Tracked or {}

-- name: one per window. A panel already listed under this name is an orphan: it is removed.
-- close: closes the window from its own file (optional, the panel is removed anyway).
-- keep: the panel stays after a refresh (HUD, chat, pages only hidden when closed); close is still called.
function JailBreak.UI:Track(name, panel, close, keep)
    local old = self.Tracked[name]
    if old and old.panel ~= panel and IsValid(old.panel) then old.panel:Remove() end
    self.Tracked[name] = { panel = panel, close = close, keep = keep }
end

-- Closes every open window. Called at the top of each UI file (nothing is open on the first load)
-- and after a gamemode refresh.
function JailBreak.UI:CloseMenus()
    for _, name in ipairs(table.GetKeys(self.Tracked)) do
        local entry = self.Tracked[name]
        if IsValid(entry.panel) and entry.close then ProtectedCall(entry.close) end
        if not entry.keep and IsValid(entry.panel) then entry.panel:Remove() end
        if not IsValid(entry.panel) and self.Tracked[name] == entry then self.Tracked[name] = nil end
    end
end

-- Builds a permanent page again after a refresh. One frame later: its markup file loads after it.
function JailBreak.UI:Rebuild(name, create)
    if not IsValid(LocalPlayer()) then return end -- first load: InitPostEntity does it
    timer.Create("JailBreak:UI_Rebuild_" .. name, 0, 1, create)
end

hook.Add("OnReloaded", "JailBreak:UI_CloseMenus", function() JailBreak.UI:CloseMenus() end)
JailBreak.UI:CloseMenus()

-- Read-only check: jb_ui_debug prints every web page alive in the game and the pages listed in Tracked.
-- A page marked "NOT TRACKED" was left by an older version of the UI code (or belongs to another addon).
JailBreak.UI.Version = "2026-12-21.2"
JailBreak.UI.Loads = (JailBreak.UI.Loads or 0) + 1 -- 1 = never refreshed since the player joined

concommand.Add("jb_ui_debug", function()
    local names = {}
    for name, entry in pairs(JailBreak.UI.Tracked) do
        if IsValid(entry.panel) then names[entry.panel] = name end
    end

    print("[JailBreak UI] version " .. JailBreak.UI.Version .. ", loads: " .. JailBreak.UI.Loads)
    local count, seen = 0, {}
    local function Walk(parent)
        for _, child in ipairs(parent:GetChildren()) do
            if not seen[child] then
                seen[child] = true
                if child.ClassName == "DHTML" then
                    count = count + 1
                    print(string.format("  %-12s visible=%s", names[child] or "NOT TRACKED", tostring(child:IsVisible())))
                end
                Walk(child)
            end
        end
    end
    Walk(vgui.GetWorldPanel())
    if IsValid(GetHUDPanel()) then Walk(GetHUDPanel()) end
    print("[JailBreak UI] pages alive: " .. count .. ", tracked: " .. table.Count(names))
end)

-- Sends data to the page. The page must be loaded (see OnDocumentReady).
function JailBreak.UI:Push(panel, event, data)
    if not IsValid(panel) then return end
    panel:QueueJavascript("JB.emit(" .. util.TableToJSON({ event }):sub(2, -2) .. "," .. util.TableToJSON(data or {}) .. ")")
end

