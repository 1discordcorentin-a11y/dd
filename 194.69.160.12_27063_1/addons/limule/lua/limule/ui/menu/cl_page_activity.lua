-- oink.industries
-- lua source: addons/limule/lua/limule/ui/menu/cl_page_activity.lua
--[[ Activité : changements de config et événements du serveur, groupés par jour, filtrables. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end
UI.Pages = UI.Pages or {}

local function dayLabel(at)
    local day = os.date("%Y%m%d", at)
    if day == os.date("%Y%m%d") then return UI.T("activity.today") end
    if day == os.date("%Y%m%d", os.time() - 86400) then return UI.T("activity.yesterday") end
    return os.date("%d/%m/%Y", at)
end

-- Valeurs d'historique : "(changed)" / "(cleared)" des secrets traduits.
function UI.HistoryValue(v)
    if v == "(changed)" then return UI.T("activity.changed") end
    if v == "(cleared)" then return UI.T("activity.cleared") end
    return v
end

local function activityRow(parent, e)
    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    row:SetTall(S(44))
    local mono, bold, text = UI.Font(12, 400, { mono = true }), UI.Font(13, 600), UI.Font(13, 500)
    local who = e.who or UI.T("server")
    local what, right, rightCol, rightMono
    if e.kind == "config" then
        what = e.config .. " › " .. e.field
        local old, new = UI.HistoryValue(e.old or ""), UI.HistoryValue(e.new or "")
        if e.old == "***" then right = new else right = old .. " → " .. new end
        rightMono = true
    else
        what = e.text
        if e.level == "bad" then right, rightCol = UI.T("state.failed"), UI.Colors.Bad
        elseif e.level == "warn" then right, rightCol = "", UI.Colors.Warn end
    end
    row.Paint = function(_, w, h)
        local C = UI.Colors
        draw.SimpleText(os.date("%H:%M", e.at), mono, S(16), h / 2, C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local x = S(16) + S(60)
        local whoW = math.min(UI.TextW(who, bold), S(120))
        UI.DrawFit(row, who, bold, x, h / 2, S(120), C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + math.max(whoW, S(90)) + S(12)
        local rw = 0
        if right and right ~= "" then
            local font = rightMono and mono or UI.Font(12, 600)
            local shown = UI.Ellipsis(right, font, math.floor(w * 0.35))
            rw = UI.TextW(shown, font)
            if shown ~= right then UI.TipZone(row, w - S(16) - rw, 0, rw, h, right) end
            if rightMono and e.old and e.old ~= "***" and string.find(shown, " → ", 1, true) then
                -- Ancienne valeur en gris, nouvelle en clair.
                local oldPart = string.match(shown, "^(.-) → ")
                local newPart = string.sub(shown, #oldPart + 1)
                local nw = UI.TextW(newPart, font)
                draw.SimpleText(newPart, font, w - S(16), h / 2, C.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText(oldPart, font, w - S(16) - nw, h / 2, C.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(shown, font, w - S(16), h / 2, rightCol or C.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        if e.level == "warn" and not right then rw = 0 end
        UI.DrawFit(row, what, text, x, h / 2, w - x - rw - S(40), e.kind == "server" and e.level == "warn" and C.Warn or C.Text2,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return row
end

UI.Pages.activity = {
    order = 3, icon = "clock-counter-clockwise", staff = true, live = true, needsData = true,
    Build = function(page, root)
        local data = root.data
        page.filter = page.filter or "all"
        UI.PageTop(page, root, {
            title = UI.T("nav.activity"),
            sub = UI.T("activity.sub"),
            right = function(top)
                local seg = vgui.Create("LimuleUISeg", top)
                seg:SetOptions({
                    { value = "all", label = UI.T("activity.all") },
                    { value = "config", label = UI.T("activity.config") },
                    { value = "server", label = UI.T("activity.server") },
                })
                seg:SetValue(page.filter)
                seg:Dock(RIGHT)
                seg:DockMargin(S(8), S(25), 0, S(25))
                seg.OnSelect = function(_, v)
                    page.filter = v
                    root:BuildPage()
                end
            end,
        })
        local body = UI.PageBody(page)
        if not data or not data.activity then
            UI.Loading(body)
            return
        end

        local shown, lastDay, surf = 0, nil, nil
        for _, e in ipairs(data.activity) do
            if page.filter == "all" or e.kind == page.filter then
                local day = dayLabel(e.at)
                if day ~= lastDay then
                    local sec = UI.Section(body, day)
                    surf = vgui.Create("LimuleUISurface", sec)
                    surf:Dock(TOP)
                    lastDay = day
                end
                activityRow(surf, e)
                shown = shown + 1
            end
        end
        if shown == 0 then UI.Empty(body, UI.T("activity.empty"), "clock-counter-clockwise") end
    end,
}

