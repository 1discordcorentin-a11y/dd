-- oink.industries
-- lua source: addons/limule/lua/limule/ui/menu/cl_page_updates.lua
--[[ Mises à jour : versions disponibles (remplies par la vérification en ligne, phase 6) et versions installées.
     data.updates = { checked = os.time() | nil, list = { { id, name, current, version, notes = { ... }, url, date } } } ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end
UI.Pages = UI.Pages or {}

local function updateCard(parent, u)
    local card = vgui.Create("Panel", parent)
    card:Dock(TOP)
    card:DockMargin(0, 0, 0, S(12))
    local btn = vgui.Create("LimuleUIButton", card)
    btn:SetVariant("primary")
    btn:SetLabel(UI.T("updates.download"))
    btn:SetIcon("arrow-square-out")
    btn:SetVisible(u.url ~= nil)
    btn.DoClick = function() gui.OpenURL(u.url) end
    local notes = u.notes or {}
    local noteFont = UI.Font(13, 500)
    card.PerformLayout = function(c, w)
        btn:SetPos(w - S(24) - btn:GetWide(), S(20))
        c.lines = {}
        for _, n in ipairs(notes) do
            for i, l in ipairs(UI.Wrap(n, noteFont, w - S(48) - S(16))) do c.lines[#c.lines + 1] = { l, i == 1 } end
        end
        local h = S(22) + S(34) + #c.lines * (UI.LineH(noteFont) + S(5)) + (u.date and S(28) or 0) + S(22)
        if c:GetTall() ~= h then c:SetTall(h) end
    end
    card.Paint = function(c, w, h)
        local C = UI.Colors
        UI.Box(0, 0, w, h, C.Surface1, C.Line)
        local nameFont = UI.Font(18, 700)
        local mono = UI.Font(13, 400, { mono = true })
        draw.SimpleText(u.name, nameFont, S(24), S(36), C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local x = S(24) + UI.TextW(u.name, nameFont) + S(14)
        draw.SimpleText(u.current or "?", mono, x, S(36), C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + UI.TextW(u.current or "?", mono) + S(18)
        UI.DrawIcon("arrow-right", x - S(8), S(36), 13, C.Text3)
        draw.SimpleText(u.version, mono, x + S(4), S(36), C.Info, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local y = S(22) + S(34)
        for _, l in ipairs(c.lines or {}) do
            if l[2] then UI.Dot(S(30), y + UI.LineH(noteFont) / 2, S(4), C.Text3) end
            draw.SimpleText(l[1], noteFont, S(40), y, C.Text2)
            y = y + UI.LineH(noteFont) + S(5)
        end
        if u.date then draw.SimpleText(u.date, UI.Font(12, 500), S(24), y + S(8), C.Text3) end
    end
    return card
end

local function installedRow(parent, name, version)
    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    row:SetTall(S(46))
    row.Paint = function(_, w, h)
        local C = UI.Colors
        draw.SimpleText(name, UI.Font(14, 600), S(16), h / 2, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(version or "", UI.Font(13, 400, { mono = true }), w - S(16), h / 2, C.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end

UI.Pages.updates = {
    order = 4, icon = "arrow-circle-up", staff = true, live = true, needsData = true,
    badge = function(data) return UI.UpdateCount(data) end, badgeColor = "info",
    Build = function(page, root)
        local data = root.data
        local upd = data and data.updates or {}
        UI.PageTop(page, root, {
            title = UI.T("nav.updates"),
            sub = upd.checked and UI.T("updates.sub_checked", { time = os.date("%H:%M", upd.checked) }) or UI.T("updates.sub_never"),
            right = function(top)
                -- Réglages de LimuleLib (vérification, notifications, nouveautés) et vérification à la demande.
                local settings = vgui.Create("LimuleUIButton", top)
                settings:SetLabel(UI.T("updates.settings"))
                settings:SetIcon("gear-six")
                settings:Dock(RIGHT)
                settings:DockMargin(S(8), S(25), 0, S(25))
                settings.DoClick = function() root:Go("addon", { id = "limule", sub = "config" }) end
                local check = vgui.Create("LimuleUIButton", top)
                check:SetVariant("ghost")
                check:SetLabel(UI.T("updates.check_now"))
                check:SetIcon("arrow-clockwise")
                check:Dock(RIGHT)
                check:DockMargin(S(8), S(25), 0, S(25))
                UI.BusyUntilData(check, UI.T("checking"), 12, function() Limule.Dash.Ask("checkupdates") end)
            end,
        })
        local body = UI.PageBody(page)
        if not data then
            UI.Loading(body)
            return
        end

        local list = upd.list or {}
        local pending = {}
        for _, u in ipairs(list) do pending[u.id] = true end
        if #list > 0 then
            local sec = UI.Section(body, UI.T("updates.available"), #list)
            for _, u in ipairs(list) do updateCard(sec, u) end
        end

        local sec = UI.Section(body, UI.T("updates.installed"), #data.addons + 1)
        local surf = vgui.Create("LimuleUISurface", sec)
        surf:Dock(TOP)
        installedRow(surf, "LimuleLib", data.lib and data.lib.version)
        for _, e in ipairs(data.addons) do
            if not pending[e.id] then installedRow(surf, e.name, e.version) end
        end
    end,
}

