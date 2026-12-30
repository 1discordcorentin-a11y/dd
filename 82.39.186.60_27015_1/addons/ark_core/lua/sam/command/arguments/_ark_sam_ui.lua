-- oink.industries
-- lua source: addons/ark_core/lua/sam/command/arguments/_ark_sam_ui.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(0, 0, 0, 80) }

if SAM_LOADED then return end

ARK_SAM_UI = ARK_SAM_UI or {}

function ARK_SAM_UI.WrapSetResult(set_result)
    return function(value)
        if value == nil then
            set_result(nil)
        else
            set_result(tostring(value))
        end
    end
end

function ARK_SAM_UI.CreatePanel(buttons, tall, build)
    local panel = buttons:Add("SAM.Panel")
    panel:Dock(TOP)
    panel:SetTall(tall)
    panel:DockMargin(0, 0, 0, 5)
    panel.Paint = function() end
    if build then
        build(panel)
    end
    return panel
end

local SAM_COLOR_FALLBACK = {
    menu                  = Color(38,  38,  43,  255),
    menu_option           = Color(38,  38,  43,  0  ),
    menu_option_hover     = Color(55,  55,  68,  200),
    menu_option_text      = Color(200, 200, 210, 255),
    menu_option_hover_text= Color(255, 255, 255, 255),
}
local function samColor(key)
    if sam and sam.SUI and sam.SUI.GetColor then
        return sam.SUI.GetColor(key)
    end
    return SAM_COLOR_FALLBACK[key] or Color(255, 255, 255, 255)
end

local _samOptionFont = nil
local function samOptionFont()
    if _samOptionFont then return _samOptionFont end

    if sam and sam.SUI and sam.SUI.GetFont then
        local f = sam.SUI.GetFont("MenuOption")
        local ok = pcall(surface.SetFont, f)
        if ok then _samOptionFont = f return f end
    end

    surface.CreateFont("ArkSAMDropdownOpt", { font = "Roboto Medium", size = 15, weight = 500, extended = true })
    _samOptionFont = "ArkSAMDropdownOpt"
    return _samOptionFont
end

function ARK_SAM_UI.BuildSearchCombo(buttons, opts)
    opts = opts or {}
    local TIMER_NAME = (opts.timerPrefix or "ark_search") .. "_" .. tostring(buttons)

    local panel = buttons:Add("SAM.Panel")
    panel:Dock(TOP)
    panel:SetTall(opts.tall or 28)
    panel:DockMargin(0, 0, 0, 5)
    panel.Paint = function() end

    local combo = panel:Add("SAM.ComboBox")
    combo:SetValue(opts.hint or "Sélectionner...")
    combo._values = {}

    local searchEntry = panel:Add("SAM.TextEntry")
    searchEntry:SetPlaceholder(opts.searchHint or "Rechercher...")
    searchEntry:SetUpdateOnType(true)
    searchEntry:SetVisible(false)

    function panel:PerformLayout(w, h)
        combo:SetSize(w, h)
        combo:SetPos(0, 0)
        searchEntry:SetSize(w, h)
        searchEntry:SetPos(0, 0)
    end

    local _dropPanel = nil

    local function closeDropdown()
        timer.Remove(TIMER_NAME)
        if IsValid(_dropPanel) then _dropPanel:Remove() end
        _dropPanel = nil
        if IsValid(searchEntry) and IsValid(combo) then
            searchEntry:SetVisible(false)
            searchEntry:SetText("")
            combo:SetVisible(true)
        end
    end

    local function openDropdown()
        closeDropdown()
        if not combo._getChoices then return end

        combo:SetVisible(false)
        searchEntry:SetVisible(true)
        searchEntry:SetText("")

        local MAX_VIS = 10
        local PAD     = 4
        local ROW_H   = 28
        local W       = math.max(panel:GetWide(), 180)
        local sx, sy  = panel:LocalToScreen(0, panel:GetTall())

        local drop = vgui.Create("DPanel")
        drop:SetSize(W, 2)
        drop:SetPos(sx, sy)
        drop:MakePopup()
        drop:SetKeyboardInputEnabled(false)
        drop:SetDrawOnTop(true)
        drop:MoveToFront()

        drop.Paint = function(s, w, h)
            local bg = samColor("menu")
            draw.RoundedBox(4, 2, 2, w, h, _CP[1])
            draw.RoundedBox(4, 0, 0, w, h, bg)
            s:MoveToFront()
        end

        _dropPanel = drop

        drop.OnRemove = function()
            timer.Remove(TIMER_NAME)
            if _dropPanel == drop then _dropPanel = nil end
        end

        timer.Simple(0, function()
            if IsValid(searchEntry) and IsValid(_dropPanel) then
                searchEntry:RequestFocus()
            end
        end)

        local scroll = drop:Add("DScrollPanel")
        scroll:SetPos(0, PAD)
        scroll:SetSize(W, 0)

        local sbar = scroll:GetVBar()
        if IsValid(sbar) then
            sbar:SetWide(4)
            function sbar:Paint() end
            function sbar.btnUp:Paint() end
            function sbar.btnDown:Paint() end
        end

        local selectedText = combo:GetValue()

        local function populate(rawText)
            if not IsValid(scroll) or not IsValid(drop) then return end
            scroll:Clear()

            local text    = string.lower(string.Trim(rawText or ""))
            local choices = combo._getChoices and combo._getChoices(text) or {}
            local count   = math.min(#choices, MAX_VIS)

            for _, ch in ipairs(choices) do
                local txt = ch.text
                local val = ch.value
                local sel = (txt == selectedText)

                local row = scroll:Add("DButton")
                row:Dock(TOP)
                row:SetTall(ROW_H)
                row:SetText("")

                row.Paint = function(s, w, h)
                    local hov = s:IsHovered()
                    local bg  = samColor(hov and "menu_option_hover" or "menu_option")
                    local fg  = samColor(hov and "menu_option_hover_text" or "menu_option_text")
                    if sel and not hov then
                        bg = Color(45, 85, 165, 180)
                        fg = samColor("menu_option_hover_text")
                    end
                    draw.RoundedBox(0, 0, 0, w, h, bg)
                    draw.SimpleText(txt, samOptionFont(), 10, h * 0.5, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end

                row.DoClick = function()
                    combo:SetValue(txt)
                    selectedText = txt
                    if combo._onSearchSelect then combo._onSearchSelect(val, txt) end
                    closeDropdown()
                end
            end

            local newH = count * ROW_H + PAD * 2
            drop:SetTall(newH)
            scroll:SetSize(W, count * ROW_H)
            scroll:SetPos(0, PAD)
        end

        searchEntry.OnValueChange = function(_, v)
            timer.Remove(TIMER_NAME)
            timer.Create(TIMER_NAME, 0.12, 1, function()
                if IsValid(drop) then populate(v) end
            end)
        end

        searchEntry.OnKeyCodeTyped = function(_, code)
            if code == KEY_ESCAPE then closeDropdown() end
        end

        local wasDown = false
        drop.Think = function(s)
            if not IsValid(s) then return end
            local isDown = input.IsMouseDown(MOUSE_LEFT)
            if isDown and not wasDown then
                local mx, my = input.GetCursorPos()
                local dpx, dpy = s:GetPos()
                local dpw, dph = s:GetSize()
                local inDrop = mx >= dpx and mx <= dpx + dpw and my >= dpy and my <= dpy + dph
                local inSearch = false
                if IsValid(searchEntry) and searchEntry:IsVisible() then
                    local sex, sey = searchEntry:LocalToScreen(0, 0)
                    local sew, seh = searchEntry:GetSize()
                    inSearch = mx >= sex and mx <= sex + sew and my >= sey and my <= sey + seh
                end
                if not inDrop and not inSearch then
                    closeDropdown()
                end
            end
            wasDown = isDown
        end

        populate("")
    end

    function combo:DoClick()
        if IsValid(_dropPanel) then
            closeDropdown()
        else
            openDropdown()
        end
    end

    function combo:CloseDropdown()
        closeDropdown()
    end

    local origAnim = panel.AnimatedSetVisible
    function panel:AnimatedSetVisible(v)
        if not v then closeDropdown() end
        if origAnim then origAnim(self, v) end
    end

    function combo:OnRemove()
        closeDropdown()
    end

    return panel, combo
end

