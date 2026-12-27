-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_editor_menu.lua
--[[
    lovelyHud – Editor window: elements, themes and colors, saving
    Open it with the chat command from sh_config.lua or "lovelyhud_edit" in the console.
]]

local D = LovelyHud.Draw
local Editor = LovelyHud.Editor
local UI = LovelyHud.UI
local C = UI.Colors
local U = UI.U
local L = LovelyHud.L

local function ChatMessage(text)
    chat.AddText(Color(255, 64, 129), "[lovelyHud] ", color_white, text)
end

-- "#FF5E8C", plus the alpha as hex when the color is see-through
local function HexCode(c)
    local hex = string.format("#%02X%02X%02X", math.Round(c.r), math.Round(c.g), math.Round(c.b))
    if c.a < 255 then hex = hex .. string.format("%02X", math.Round(c.a)) end
    return hex
end

------------------------------------------------------------------------
-- Layout tab
------------------------------------------------------------------------

local function BuildLayoutTab(parent, admin)
    local scroll = UI.ScrollPanel(parent)

    -- Language: applies right away, the window comes back in the new one (cl_lang.lua)
    UI.Section(scroll, L"Language")
    local languageCard = UI.Card(scroll)
    local codes, options = { "system" }, { L"System" }
    for _, code in ipairs(LovelyHud.LanguageOrder) do
        codes[#codes + 1] = code
        options[#options + 1] = LovelyHud.Languages[code].name -- each in its own language
    end
    local language = UI.Segmented(UI.Row(languageCard), options, function(index)
        LovelyHud.SetLanguage(codes[index])
    end)
    for i, code in ipairs(codes) do
        if code == LovelyHud.LanguageSetting() then language.selected, language.anim = i, i end
    end
    language:Dock(FILL)
    language:DockMargin(U(8), U(6), U(8), U(6))
    UI.FitCard(languageCard)
    UI.Note(scroll, L("System uses the language of your game ({1}).", LovelyHud.Languages[LovelyHud.GameLanguage()].name))

    UI.Section(scroll, L"Size")
    local styleCard = UI.Card(scroll)
    local styleRow = UI.Row(styleCard)

    local minimal = UI.Switch(styleRow, LovelyHud.Editing.minimal == true, function(on) LovelyHud.Editing.minimal = on end)
    minimal:Dock(RIGHT)
    minimal:DockMargin(0, U(9), U(16), U(9))

    local minimalLabel = UI.Label(styleRow, L"Minimal")
    minimalLabel:Dock(FILL)
    minimalLabel:DockMargin(U(16), 0, 0, 0)
    UI.FitCard(styleCard)
    UI.Note(scroll, L"Smaller, tidier boxes that still show everything.")

    -- pop-ups like payday or "You can't afford this": on or off, top or bottom
    UI.Section(scroll, L"Notifications")
    local notifyCard = UI.Card(scroll)

    local showRow = UI.Row(notifyCard)
    local show = UI.Switch(showRow, LovelyHud.Editing.notifications ~= false, function(on)
        LovelyHud.Editing.notifications = on
        if on then LovelyHud.Notify(L"Notifications look like this", "info", 3) end
    end)
    show:Dock(RIGHT)
    show:DockMargin(0, U(9), U(16), U(9))

    local showLabel = UI.Label(showRow, L"Show pop-ups")
    showLabel:Dock(FILL)
    showLabel:DockMargin(U(16), 0, 0, 0)

    local placeRow = UI.Row(notifyCard)
    local place = UI.Segmented(placeRow, { L"Top", L"Bottom" }, function(index)
        LovelyHud.Editing.notifyPosition = index == 1 and "top" or "bottom"
        LovelyHud.Notify(L"Notifications show up here", "info", 3)
    end)
    place.selected = LovelyHud.Editing.notifyPosition == "top" and 1 or 2
    place.anim = place.selected
    place:SetWide(U(150))
    place:Dock(RIGHT)
    place:DockMargin(0, U(6), U(16), U(6))

    local placeLabel = UI.Label(placeRow, L"Position")
    placeLabel:Dock(FILL)
    placeLabel:DockMargin(U(16), 0, 0, 0)
    UI.FitCard(notifyCard)
    UI.Note(scroll, L"Messages from DarkRP, GMod and the admin mod, on the right side of the screen. Turned off, they don't show up at all.")

    -- areas admins named with the Locations tool
    UI.Section(scroll, L"Locations")
    local placeCard = UI.Card(scroll)
    local announceRow = UI.Row(placeCard)
    local announce = UI.Switch(announceRow, LovelyHud.Editing.announceLocation ~= false, function(on)
        LovelyHud.Editing.announceLocation = on
    end)
    announce:Dock(RIGHT)
    announce:DockMargin(0, U(9), U(16), U(9))
    local announceLabel = UI.Label(announceRow, L"Show area names")
    announceLabel:Dock(FILL)
    announceLabel:DockMargin(U(16), 0, 0, 0)
    UI.FitCard(placeCard)
    UI.Note(scroll, L"When you walk into an area, its name fades in at the top. Admins mark and name areas in the Locations tab. The Location row under Elements shows where you are.")

    UI.Section(scroll, L"Elements")
    local card = UI.Card(scroll)
    local switches = {}

    for _, id in ipairs(LovelyHud.ModuleOrder) do
        local row = UI.Row(card)

        local switch = UI.Switch(row, Editor.IsShown(id), function(on) Editor.SetShown(id, on) end)
        switch:Dock(RIGHT)
        switch:DockMargin(0, U(9), U(16), U(9))
        switches[id] = switch

        local label = UI.Label(row, L(LovelyHud.Modules[id].label))
        label:Dock(FILL)
        label:DockMargin(U(16), 0, 0, 0)
    end
    UI.FitCard(card)

    UI.Note(scroll, L"Drag the boxes and rows on your screen to move and rearrange them. Drag a row onto empty space to give it its own box.")

    local resetCard = UI.Card(scroll)
    resetCard:DockMargin(U(16), U(16), U(16), 0)
    UI.RowButton(resetCard, L"Reset layout", C.accent, function()
        Editor.ResetLayout()
        for id, switch in pairs(switches) do switch:SetValue(Editor.IsShown(id)) end
    end)
    UI.FitCard(resetCard)

    -- In a vehicle (or on a seat): move the bottom left boxes up, hide what you don't need
    UI.Section(scroll, L"In a vehicle")
    local hidden = LovelyHud.Editing.vehicleHidden

    local function SwitchRow(card, text, value, onChange)
        local row = UI.Row(card)
        local switch = UI.Switch(row, value, onChange)
        switch:Dock(RIGHT)
        switch:DockMargin(0, U(9), U(16), U(9))
        local label = UI.Label(row, text)
        label:Dock(FILL)
        label:DockMargin(U(16), 0, 0, 0)
        return switch
    end

    -- "Hide name", "Hide FPS": "Name" becomes "name", "FPS" stays. Translated as a whole, since
    -- other languages put it together differently (German: "Name ausblenden").
    local function HideText(label)
        local lower = string.match(label, "^%u%l") and string.lower(string.sub(label, 1, 1)) .. string.sub(label, 2) or label
        return L("Hide " .. lower)
    end

    local hideSwitches = {} -- id -> switch (on = hidden in a vehicle)
    local function SetHidden(id, on)
        table.RemoveByValue(hidden, id)
        if on then table.insert(hidden, id) end
    end
    local function AllHidden()
        for id in pairs(hideSwitches) do
            if not table.HasValue(hidden, id) then return false end
        end
        return true
    end

    local vehicleCard = UI.Card(scroll)
    SwitchRow(vehicleCard, L"Move boxes up", LovelyHud.Editing.vehicleMove ~= false, function(on) LovelyHud.Editing.vehicleMove = on end)
    local everything = SwitchRow(vehicleCard, L"Hide everything", false, function(on)
        for id, switch in pairs(hideSwitches) do
            SetHidden(id, on)
            switch:SetValue(on)
        end
    end)
    UI.FitCard(vehicleCard)
    UI.Note(scroll, L"Move boxes up: the boxes in the bottom left corner go up to the middle of the left edge, out of the way of speedometers.")

    -- the HUD rows, then the rest of the screen
    local function HideCard(items)
        local card = UI.Card(scroll)
        card:DockMargin(U(16), U(12), U(16), 0)
        for _, item in ipairs(items) do
            hideSwitches[item.id] = SwitchRow(card, HideText(item.label), table.HasValue(hidden, item.id), function(on)
                SetHidden(item.id, on)
                everything:SetValue(AllHidden())
            end)
        end
        UI.FitCard(card)
    end

    local hudRows, parts = {}, {}
    for _, id in ipairs(LovelyHud.ModuleOrder) do hudRows[#hudRows + 1] = { id = id, label = LovelyHud.Modules[id].label } end
    for _, part in ipairs(LovelyHud.VehicleParts) do
        if not part.darkrp or DarkRP then parts[#parts + 1] = part end
    end
    HideCard(hudRows)
    HideCard(parts)
    everything:SetValue(AllHidden())
    everything.anim = everything.on and 1 or 0
    UI.Note(scroll, L"Turned on, it hides while you sit in a vehicle (or on a seat) and comes back when you get out. Opening the chat always works.")

    if not LovelyHud.PlayersCanEdit() then
        -- everyone sees the admins' HUD here (e.g. DarkRP)
        UI.Section(scroll, L"Everyone's HUD")
        local server = UI.Card(scroll)
        UI.RowButton(server, L"Reset everyone to the built-in HUD", C.danger, function()
            LovelyHud.ClearServerDefault()
            LovelyHud.CloseEditor(false)
            ChatMessage(L"Everyone uses the built-in HUD again.")
        end)
        UI.FitCard(server)
        UI.Note(scroll, L"Everyone on this server sees the same HUD. Saving changes it for all players.")
    elseif admin then
        UI.Section(scroll, L"Everyone's HUD")
        local server = UI.Card(scroll)
        UI.RowButton(server, L"Use this layout for everyone", C.accent, function()
            LovelyHud.SendServerDefault(LovelyHud.Editing)
            ChatMessage(L"Saved as the server default. Players without their own layout see it now.")
        end)
        UI.RowButton(server, L"Remove server default", C.danger, function()
            LovelyHud.ClearServerDefault()
            ChatMessage(L"Server default removed.")
        end)
        UI.FitCard(server)
        UI.Note(scroll, L"Only admins see this. Players get the server default until they make their own layout.")
    end

    return scroll
end

------------------------------------------------------------------------
-- Theme tab
------------------------------------------------------------------------

-- A theme card shows a tiny HUD in the theme's colors and style
local function PaintThemeCard(w, h, theme, name, selected, edited)
    local r = U(12)
    if selected then
        D.RoundedBox(r + U(2), 0, 0, w, h, C.accent)
        D.RoundedBox(r, U(2), U(2), w - U(4), h - U(4), C.card)
    else
        D.RoundedBox(r, 0, 0, w, h, C.card)
    end

    local c, style = theme.Colors, LovelyHud.StyleOf(theme)
    local x, y, pw, ph = U(10), U(10), w - U(20), U(38)
    local pr = math.min(U(math.Round(theme.Radius / 2)), U(10))
    if style == LovelyHud.Styles.soft then D.RoundedBox(pr, x - 1, y - 1, pw + 2, ph + 2, C.line) end
    style.Panel(x, y, pw, ph, pr, c.Background, c.Accent, true)

    local barW = pw - U(40)
    style.Meter(x + U(10), y + U(10), barW, U(6), 0.8, 0.8, c.Health, c.HealthGhost, c.Track)
    style.Meter(x + U(10), y + U(22), barW, U(6), 0.5, 0.5, c.Armor, c.ArmorGhost, c.Track)
    style.Dot(x + pw - U(20), y + ph / 2 - U(5), U(10), c.Accent)

    local editedW = edited and D.TextWidth(L"Edited", "LovelyHud_UI_Small") + U(8) or 0
    local label = D.FitText(name, "LovelyHud_UI_Bold", w - U(24) - editedW)
    draw.SimpleText(label, "LovelyHud_UI_Bold", U(12), h - U(10), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    if edited then
        draw.SimpleText(L"Edited", "LovelyHud_UI_Small", w - U(12), h - U(11), C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end
end

local function BuildThemeTab(parent)
    local settings = LovelyHud.Editing
    local scroll = UI.ScrollPanel(parent)

    local syncing = false
    local selectedSlot
    local grid, deleteBtn, nameCard, nameEntry, radiusSlider, colorsCard, picker, mixer, hexEntry
    local cornerSection, cornerCard
    local RefreshInfo, RefreshValues

    local function Current() return LovelyHud.GetTheme(settings) end
    local function IsPreset() return LovelyHud.Themes[settings.theme] ~= nil end
    local function IsChanged() return settings.customThemes[settings.theme] ~= nil end -- own theme or edited preset
    local function IsCustom() return IsChanged() and not IsPreset() end

    local function UniqueName(base)
        local name, n = base, 2
        while settings.customThemes[name] or LovelyHud.Themes[name] do
            name = base .. " " .. n
            n = n + 1
        end
        return name
    end

    local function Relayout()
        scroll:GetCanvas():InvalidateLayout()
        scroll:InvalidateLayout()
    end

    local function RebuildGrid()
        grid:Clear()

        local names = table.Copy(LovelyHud.ThemeOrder)
        for name in SortedPairs(settings.customThemes) do
            if not LovelyHud.Themes[name] then table.insert(names, name) end -- edited presets keep their card
        end

        for _, name in ipairs(names) do
            local card = vgui.Create("DButton", grid)
            card:SetText("")
            card.Paint = function(_, w, h)
                local theme = settings.customThemes[name] or LovelyHud.Themes[name]
                local edited = LovelyHud.Themes[name] ~= nil and settings.customThemes[name] ~= nil
                if theme then PaintThemeCard(w, h, theme, name, settings.theme == name, edited) end
            end
            card.DoClick = function()
                settings.theme = name
                RefreshInfo()
                RefreshValues()
            end
        end

        grid:InvalidateLayout()
    end

    -- built-in themes can be reset, your own themes deleted and renamed
    function RefreshInfo()
        local custom = IsCustom()
        deleteBtn.label = L(IsPreset() and "Reset" or "Delete")
        deleteBtn:SetEnabled(IsChanged())
        nameCard:SetVisible(custom)
        if not nameEntry:HasFocus() then nameEntry:SetText(custom and settings.theme or "") end

        -- the corner setting only for styles that use it
        local corners = LovelyHud.StyleOf(Current()).corners ~= nil
        cornerSection:SetVisible(corners)
        cornerCard:SetVisible(corners)
        Relayout()
    end

    function RefreshValues()
        syncing = true
        radiusSlider:SetValue(Current().Radius)
        if selectedSlot then
            local c = Current().Colors[selectedSlot]
            mixer:SetColor(Color(c.r, c.g, c.b, c.a)) -- a copy, so the picker never edits a theme directly
            if not hexEntry:HasFocus() then hexEntry:SetText(HexCode(c)) end
        end
        syncing = false
    end

    local function UseCopy(name)
        settings.customThemes[name] = table.Copy(Current())
        settings.theme = name
        RebuildGrid()
        RefreshInfo()
    end

    -- Changes go straight into the selected theme. A built-in theme keeps them under
    -- its own name (the original stays untouched) until you press Reset.
    local function EnsureEditable()
        if IsChanged() then return end
        settings.customThemes[settings.theme] = table.Copy(Current())
        RefreshInfo()
    end

    -- Themes
    UI.Section(scroll, L"Themes")

    grid = vgui.Create("EditablePanel", scroll)
    grid:Dock(TOP)
    grid:DockMargin(U(16), 0, U(16), 0)
    grid.PerformLayout = function(self, w, h)
        local gap, cardH = U(10), U(84)
        local cardW = math.floor((w - gap) / 2)
        local children = self:GetChildren()
        for i, child in ipairs(children) do
            child:SetPos(((i - 1) % 2) * (cardW + gap), math.floor((i - 1) / 2) * (cardH + gap))
            child:SetSize(cardW, cardH)
        end

        local rows = math.ceil(#children / 2)
        local tall = rows * cardH + math.max(rows - 1, 0) * gap
        if tall ~= h then self:SetTall(tall) end
    end

    local actions = vgui.Create("EditablePanel", scroll)
    actions:Dock(TOP)
    actions:DockMargin(U(16), U(12), U(16), 0)
    actions:SetTall(U(40))

    local duplicate = UI.Button(actions, L"Duplicate", "secondary", function()
        UseCopy(UniqueName(IsPreset() and L("{1} (custom)", settings.theme) or settings.theme))
    end)

    -- "Reset" for built-in themes, "Delete" for your own
    deleteBtn = UI.Button(actions, L"Delete", "secondary-danger", function()
        settings.customThemes[settings.theme] = nil
        if not IsPreset() then settings.theme = LovelyHud.Config.DefaultTheme end
        RebuildGrid()
        RefreshInfo()
        RefreshValues()
    end)
    actions.PerformLayout = function(_, w, h)
        local bw = math.floor((w - U(10)) / 2)
        duplicate:SetPos(0, 0)
        duplicate:SetSize(bw, h)
        deleteBtn:SetPos(w - bw, 0)
        deleteBtn:SetSize(bw, h)
    end

    -- Name of your own theme
    nameCard = UI.Card(scroll)
    nameCard:DockMargin(U(16), U(12), U(16), 0)
    local nameRow = UI.Row(nameCard)

    local nameLabel = UI.Label(nameRow, L"Name")
    nameLabel:Dock(LEFT)
    nameLabel:DockMargin(U(16), 0, 0, 0)
    nameLabel:SetWide(U(64))

    local nameBox
    nameBox, nameEntry = UI.TextEntry(nameRow, L"Theme name")
    nameBox:Dock(FILL)
    nameBox:DockMargin(0, U(7), U(12), U(7))
    UI.FitCard(nameCard)

    local function Rename()
        local name = string.Trim(nameEntry:GetValue())
        if not IsCustom() or name == "" or name == settings.theme then return end

        name = UniqueName(name)
        settings.customThemes[name] = settings.customThemes[settings.theme]
        settings.customThemes[settings.theme] = nil
        settings.theme = name
        RebuildGrid()
        RefreshInfo()
    end

    local baseLoseFocus = vgui.GetControlTable("DTextEntry").OnLoseFocus
    nameEntry.OnEnter = Rename
    nameEntry.OnLoseFocus = function(self)
        Rename()
        if baseLoseFocus then baseLoseFocus(self) end
    end

    -- Style: the shape of boxes and bars, each shown small in the theme's colors
    UI.Section(scroll, L"Style")
    local styleCard = UI.Card(scroll)
    for _, key in ipairs(LovelyHud.StyleOrder) do
        local style = LovelyHud.Styles[key]
        local row = UI.Row(styleCard, U(58))

        local button = vgui.Create("DButton", row)
        button:SetText("")
        button:Dock(FILL)
        button.Paint = function(self, w, h)
            local c = Current().Colors
            local px, py, pw, ph = U(16), U(12), U(58), h - U(24)
            style.Panel(px, py, pw, ph, U(6), c.Background, c.Accent, true)
            style.Meter(px + U(9), py + math.floor(ph / 2) - U(3), pw - U(18), U(6), 0.7, 0.7, c.Health, c.HealthGhost, c.Track)

            draw.SimpleText(L(style.label), "LovelyHud_UI_Bold", U(90), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            draw.SimpleText(L(style.description), "LovelyHud_UI_Small", U(90), h / 2 + U(2), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            -- a check mark on the one in use
            if (Current().Style or "soft") == key then
                local cx, cy = w - U(28), h / 2
                D.Line(cx - U(7), cy, cx - U(2), cy + U(5), U(2), C.accent)
                D.Line(cx - U(2), cy + U(5), cx + U(8), cy - U(6), U(2), C.accent)
            end
            if self:IsDown() then D.RoundedBox(U(12), 0, 0, w, h, C.pressed) end
        end
        button.DoClick = function()
            if (Current().Style or "soft") == key then return end
            EnsureEditable()
            Current().Style = key
            RefreshInfo()
            RefreshValues()
        end
    end
    UI.FitCard(styleCard)
    UI.Note(scroll, L"The shape of boxes and bars: soft and rounded, neon frames with cut corners, sharp, or slanted.")

    -- Corners: roundness, or the corner cut
    cornerSection = UI.Section(scroll, L"Corners")
    cornerCard = UI.Card(scroll)
    local cornerRow = UI.Row(cornerCard, U(78))
    cornerRow.Paint = function(_, w)
        draw.SimpleText(L(LovelyHud.StyleOf(Current()).corners or "Roundness"), "LovelyHud_UI", U(16), U(14), C.text)
        draw.SimpleText(Current().Radius .. " px", "LovelyHud_UI", w - U(16), U(14), C.sub, TEXT_ALIGN_RIGHT)
    end

    radiusSlider = UI.Slider(cornerRow, 0, 24, Current().Radius, function(value)
        if syncing then return end
        EnsureEditable()
        Current().Radius = value
    end)
    cornerRow.PerformLayout = function(_, w, h)
        radiusSlider:SetPos(U(12), h - U(38))
        radiusSlider:SetSize(w - U(24), U(28))
    end
    UI.FitCard(cornerCard)

    -- Colors: tap a color, the picker opens right below it
    UI.Section(scroll, L"Colors")
    colorsCard = UI.Card(scroll)

    local function ToggleSlot(key, index)
        if selectedSlot == key then
            selectedSlot = nil
            picker:SetVisible(false)
        else
            selectedSlot = key
            picker:SetZPos(index * 2 + 1)
            picker:SetVisible(true)
            RefreshValues()
        end

        colorsCard:InvalidateLayout()
        UI.FitCard(colorsCard)
        Relayout()
    end

    for i, slot in ipairs(LovelyHud.ColorSlots) do
        local row = UI.Row(colorsCard)
        row:SetZPos(i * 2)

        local button = vgui.Create("DButton", row)
        button:SetText("")
        button:Dock(FILL)
        button.Paint = function(_, w, h)
            local c = Current().Colors[slot.key]
            local selected = selectedSlot == slot.key
            local cx, size = U(29), U(26)

            if selected then
                UI.Circle(cx, h / 2, size + U(8), C.accent)
                UI.Circle(cx, h / 2, size + U(4), C.white)
            end
            UI.Circle(cx, h / 2, size + 2, C.line)
            UI.Circle(cx, h / 2, size, c)

            draw.SimpleText(L(slot.label), selected and "LovelyHud_UI_Bold" or "LovelyHud_UI", U(56), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(HexCode(c), "LovelyHud_UI_Small", w - U(16), h / 2, C.sub, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        button.DoClick = function() ToggleSlot(slot.key, i) end
    end

    picker = vgui.Create("EditablePanel", colorsCard)
    picker:Dock(TOP)
    picker:SetTall(U(252))
    picker:SetVisible(false)
    picker.Paint = function(_, w)
        surface.SetDrawColor(C.line)
        surface.DrawRect(U(16), 0, w - U(16), 1)
    end

    mixer = vgui.Create("DColorMixer", picker)
    mixer:Dock(TOP)
    mixer:DockMargin(U(16), U(14), U(16), 0)
    mixer:SetTall(U(180))
    mixer:SetPalette(false)
    mixer:SetAlphaBar(true)
    mixer:SetWangs(false)
    mixer.ValueChanged = function(_, c)
        if syncing or not selectedSlot then return end
        EnsureEditable()
        Current().Colors[selectedSlot] = Color(c.r, c.g, c.b, c.a)
        if not hexEntry:HasFocus() then hexEntry:SetText(HexCode(c)) end
    end

    local hexRow = vgui.Create("EditablePanel", picker)
    hexRow:Dock(TOP)
    hexRow:DockMargin(U(16), U(12), U(16), 0)
    hexRow:SetTall(U(32))

    local hexLabel = UI.Label(hexRow, "Hex", "LovelyHud_UI", C.sub)
    hexLabel:Dock(LEFT)
    hexLabel:SetWide(U(48))

    local hexBox
    hexBox, hexEntry = UI.TextEntry(hexRow, "#RRGGBB")
    hexBox:Dock(FILL)

    -- accepts RRGGBB or RRGGBBAA, with or without "#"
    hexEntry.OnEnter = function(self)
        local hex = string.gsub(string.Trim(self:GetValue()), "^#", "")
        if not selectedSlot or not (#hex == 6 or #hex == 8) or not string.match(hex, "^%x+$") then return end

        local function channel(i) return tonumber(string.sub(hex, i, i + 1), 16) end
        EnsureEditable()
        Current().Colors[selectedSlot] = Color(channel(1), channel(3), channel(5), #hex == 8 and channel(7) or 255)
        RefreshValues()
    end

    UI.FitCard(colorsCard)
    UI.Note(scroll, L"Changes apply to the selected theme. Reset brings a built-in theme back to how it was, Duplicate makes your own copy.")

    -- Share: the theme as a code to copy, and a field to paste someone else's
    UI.Section(scroll, L"Share")
    local shareCard = UI.Card(scroll)
    local feedback, feedbackColor, feedbackUntil = nil, C.accent, 0
    local function Say(text, color)
        feedback, feedbackColor, feedbackUntil = text, color, RealTime() + 2.5
    end

    local copyRow = UI.Row(shareCard)
    local copy = vgui.Create("DButton", copyRow)
    copy:SetText("")
    copy:Dock(FILL)
    copy.Paint = function(self, w, h)
        if self:IsDown() then surface.SetAlphaMultiplier(0.5) end
        draw.SimpleText(L"Copy theme code", "LovelyHud_UI", U(16), h / 2, C.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if feedback and RealTime() < feedbackUntil then
            draw.SimpleText(feedback, "LovelyHud_UI_Small", w - U(16), h / 2, feedbackColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        surface.SetAlphaMultiplier(1)
    end
    copy.DoClick = function()
        SetClipboardText(LovelyHud.ThemeCode(settings.theme, Current()))
        Say(L"Copied", C.accent)
    end

    local pasteRow = UI.Row(shareCard)
    local add = UI.Button(pasteRow, L"Add", "primary", function() end)
    add:Dock(RIGHT)
    add:SetWide(math.max(U(64), D.TextWidth(L"Add", "LovelyHud_UI_Bold") + U(24)))
    add:DockMargin(0, U(7), U(12), U(7))

    local pasteBox, pasteEntry = UI.TextEntry(pasteRow, L"Paste a theme code")
    pasteBox:Dock(FILL)
    pasteBox:DockMargin(U(12), U(7), U(8), U(7))

    local function Import()
        local name, theme = LovelyHud.ReadThemeCode(pasteEntry:GetValue())
        if not theme then
            Say(L"That code doesn't work", C.danger)
            return
        end
        name = UniqueName(name)
        settings.customThemes[name] = theme
        settings.theme = name
        pasteEntry:SetText("")
        RebuildGrid()
        RefreshInfo()
        RefreshValues()
        Say(L("Added \"{1}\"", name), C.accent)
    end
    add.DoClick = Import
    pasteEntry.OnEnter = Import

    UI.FitCard(shareCard)
    UI.Note(scroll, L"Send the code to someone: they paste it here and get the same theme as their own.")

    RebuildGrid()
    RefreshInfo()
    RefreshValues()
    return scroll
end

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------

-- What the window has: which tabs, and whose HUD it saves. The server settings decide it.
-- With the master switch off (on = false) there's only the Server tab.
local function TabsShown(admin)
    local superadmin = LocalPlayer():IsSuperAdmin()
    return {
        on = LovelyHud.IsOn(),
        chat = LovelyHud.Config.Chat ~= false and superadmin,
        locations = LovelyHud.Config.Locations ~= false and admin,
        server = superadmin,
        admin = admin,
        playersEdit = LovelyHud.PlayersCanEdit(),
    }
end

-- startTab: the key of the tab to show first ("server", …; the window gets built again, see Rebuild)
local function BuildWindow(overlay, admin, startTab)
    local shown = TabsShown(admin)

    UI.Setup()

    local win = vgui.Create("EditablePanel", overlay)
    LovelyHud.EditorWindow = win
    win:SetSize(U(380), math.min(U(720), ScrH() - U(60)))
    win:Center()
    win.Paint = function(_, w, h)
        D.RoundedBox(U(18), 0, 0, w, h, C.bg)
    end

    -- Header: drag it to move the window
    local header = vgui.Create("EditablePanel", win)
    header:Dock(TOP)
    header:SetTall(U(72))
    header:SetMouseInputEnabled(true)
    header:SetCursor("sizeall")
    header.Paint = function()
        surface.SetFont("LovelyHud_UI_Title")
        local _, titleH = surface.GetTextSize("W")
        local top, heart = U(14), U(22)

        -- heart right next to the title, centered on its capital letters
        D.Icon(D.Mat.Heart, U(20) + heart / 2, top + titleH * (D.CAP_TOP + D.BASELINE) / 2, heart, C.accent)

        local textX = U(20) + heart + U(6)
        draw.SimpleText("lovelyHud", "LovelyHud_UI_Title", textX, top, C.text)
        local subtitle = not shown.on and L"lovelyHud is off for everyone"
            or L(LovelyHud.PlayersCanEdit() and "Customize your HUD" or "Changes apply to everyone")
        draw.SimpleText(subtitle, "LovelyHud_UI_Small", textX, top + titleH, not shown.on and C.danger or C.sub)
    end
    header.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        local x, y = win:GetPos()
        self.grab = { gui.MouseX() - x, gui.MouseY() - y }
        self:MouseCapture(true)
    end
    header.OnMouseReleased = function(self)
        self.grab = nil
        self:MouseCapture(false)
    end
    header.Think = function(self)
        if not self.grab then return end
        win:SetPos(
            math.Clamp(gui.MouseX() - self.grab[1], 0, ScrW() - win:GetWide()),
            math.Clamp(gui.MouseY() - self.grab[2], 0, ScrH() - win:GetTall())
        )
    end

    local close = vgui.Create("DButton", header)
    close:SetText("")
    close:SetSize(U(30), U(30))
    close.hover = 0
    close.Paint = function(self, w, h)
        -- just an ×, it turns red when you point at it
        self.hover = UI.Animate(self.hover, self:IsHovered() and 1 or 0)
        draw.SimpleText("×", "LovelyHud_UI_Close", w / 2, h / 2, UI.LerpColor(self.hover, C.sub, C.danger), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    close.DoClick = function() LovelyHud.CloseEditor(false) end
    header.PerformLayout = function(_, w)
        close:SetPos(w - U(16) - close:GetWide(), U(21))
    end

    -- Layout | Theme, then the tabs that change things for everyone right away:
    -- Chat (superadmins), Locations (admins) and Server (superadmins)
    local keys, names, icons, pages, footer = {}, {}, {}, {}, nil
    local function Tab(key, name, icon)
        keys[#keys + 1], names[#names + 1], icons[#icons + 1] = key, name, icon
    end
    if shown.on then
        Tab("layout", L"Layout", D.Icons.layout)
        Tab("theme", L"Theme", D.Icons.theme)
        if shown.chat then Tab("chat", L"Chat", D.Icons.chat) end
        if shown.locations then Tab("locations", L"Locations", D.Mat.Pin) end
    end
    if shown.server then Tab("server", L"Server", D.Icons.server) end

    -- only Layout and Theme wait for the save button, the others apply right away
    local function HasSave(index) return keys[index] == "layout" or keys[index] == "theme" end

    local tabs = UI.Segmented(win, names, function(index)
        for i, page in ipairs(pages) do page:SetVisible(i == index) end
        footer:SetVisible(HasSave(index))
        win:InvalidateLayout()
    end, icons)
    tabs:Dock(TOP)
    tabs:DockMargin(U(16), 0, U(16), U(4))

    -- Footer with the main buttons
    footer = vgui.Create("EditablePanel", win)
    footer:Dock(BOTTOM)
    footer:DockPadding(U(16), U(12), U(16), U(14))
    footer.Paint = function(_, w)
        surface.SetDrawColor(C.line)
        surface.DrawRect(0, 0, w, 1)
    end

    local buttons = vgui.Create("EditablePanel", footer)
    buttons:Dock(TOP)
    buttons:SetTall(U(44))

    local cancel = UI.Button(buttons, L"Cancel", "secondary", function() LovelyHud.CloseEditor(false) end)
    local save
    if LovelyHud.PlayersCanEdit() then
        save = UI.Button(buttons, L"Save", "primary", function() LovelyHud.CloseEditor(true) end)
    else
        -- only admins get here: their HUD becomes everyone's HUD
        save = UI.Button(buttons, L"Save for everyone", "primary", function()
            LovelyHud.SendServerDefault(LovelyHud.Editing)
            LovelyHud.CloseEditor(false)
            ChatMessage(L"Saved. Everyone on the server sees the new HUD now.")
        end)
    end

    buttons.PerformLayout = function(_, w, h)
        local bw = math.floor((w - U(10)) / 2)
        cancel:SetPos(0, 0)
        cancel:SetSize(bw, h)
        save:SetPos(w - bw, 0)
        save:SetSize(bw, h)
    end

    if LovelyHud.PlayersCanEdit() then
        local reset = UI.Button(footer, L"Reset to default", "subtle", function()
            LovelyHud.ResetPersonal()
            LovelyHud.CloseEditor(false)
            ChatMessage(L"Your HUD uses the default layout again.")
        end)
        reset:Dock(TOP)
        reset:DockMargin(0, U(6), 0, 0)
        reset:SetTall(U(30))

        footer:SetTall(U(12) + U(44) + U(6) + U(30) + U(14))
    else
        footer:SetTall(U(12) + U(44) + U(14))
    end

    -- Tab contents
    local content = vgui.Create("EditablePanel", win)
    content:Dock(FILL)

    local builders = {
        layout = function() return BuildLayoutTab(content, admin) end,
        theme = function() return BuildThemeTab(content) end,
        chat = function() return LovelyHud.BuildChatTab(content) end,
        locations = function() return LovelyHud.BuildLocationsTab(content) end,
        server = function() return LovelyHud.BuildServerTab(content) end,
    }
    for i, key in ipairs(keys) do pages[i] = builders[key]() end

    local first = 1
    for i, key in ipairs(keys) do
        if key == startTab then first = i end
    end
    tabs.selected, tabs.anim = first, first
    footer:SetVisible(HasSave(first))
    for i, page in ipairs(pages) do
        page:Dock(FILL)
        page:SetVisible(i == first)
    end
    win.tabs, win.tabKeys, win.shown = tabs, keys, shown
end

-- The window is built again, on the same tab and in the same spot: in another language, or when
-- the server settings changed who may do what (tabs, save button). Unsaved changes stay, they're
-- in LovelyHud.Editing.
local function Rebuild()
    timer.Simple(0, function() -- not in the middle of the click that caused it
        local win, overlay = LovelyHud.EditorWindow, LovelyHud.EditorPanel
        if not IsValid(win) or not IsValid(overlay) or not LovelyHud.Editing then return end
        if not LovelyHud.CanEdit(LocalPlayer()) then
            LovelyHud.CloseEditor(false)
            return
        end

        local x, y = win:GetPos()
        local tab = win.tabKeys and win.tabs and win.tabKeys[win.tabs.selected]
        win:Remove()
        overlay.admin = LovelyHud.IsAdmin(LocalPlayer())
        BuildWindow(overlay, overlay.admin, tab)
        LovelyHud.EditorWindow:SetPos(x, y)
    end)
end

hook.Add("LovelyHud_LanguageChanged", "LovelyHud_Editor", Rebuild)

hook.Add("LovelyHud_ConfigChanged", "LovelyHud_Editor", function()
    local win = LovelyHud.EditorWindow
    if not IsValid(win) or not win.shown then return end
    for key, value in pairs(TabsShown(LovelyHud.IsAdmin(LocalPlayer()))) do
        if win.shown[key] ~= value then return Rebuild() end
    end
end)

------------------------------------------------------------------------
-- Opening and closing
------------------------------------------------------------------------

function LovelyHud.OpenEditor()
    if IsValid(LovelyHud.EditorPanel) then return end
    if not LovelyHud.CanEdit(LocalPlayer()) then return end -- no hint for players who may not edit

    local admin = LovelyHud.IsAdmin(LocalPlayer())

    Editor.Begin()

    local overlay = vgui.Create("EditablePanel")
    LovelyHud.EditorPanel = overlay
    overlay.admin = admin
    overlay:SetSize(ScrW(), ScrH())
    overlay:MakePopup()

    local menuWasOpen = gui.IsGameUIVisible() -- e.g. opened from the console

    overlay.Paint = function()
        Editor.Paint()
        if IsValid(LovelyHud.EditorWindow) then UI.Shadow(LovelyHud.EditorWindow, U(18)) end
    end
    overlay.Think = function(self)
        self:SetCursor(Editor.Cursor())

        -- Escape closes the editor without saving
        local menuOpen = gui.IsGameUIVisible()
        if menuOpen and not menuWasOpen then
            gui.HideGameUI()
            LovelyHud.CloseEditor(false)
            return
        end
        menuWasOpen = menuOpen
    end
    overlay.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        self:MouseCapture(true)
        Editor.MousePressed(gui.MouseX(), gui.MouseY())
    end
    overlay.OnMouseReleased = function(self, code)
        if code ~= MOUSE_LEFT then return end
        self:MouseCapture(false)
        Editor.MouseReleased(gui.MouseX(), gui.MouseY())
    end
    overlay.OnCursorMoved = function(_, x, y) Editor.MouseMoved(x, y) end
    overlay.OnRemove = function()
        if LovelyHud.Editing then Editor.Stop() end
    end

    BuildWindow(overlay, admin)
end

function LovelyHud.CloseEditor(save)
    if save then LovelyHud.SavePersonal(LovelyHud.Editing) end
    Editor.Stop()
    if IsValid(LovelyHud.EditorPanel) then LovelyHud.EditorPanel:Remove() end
end

concommand.Add("lovelyhud_edit", function() LovelyHud.OpenEditor() end)
net.Receive("lovelyhud_open", function() LovelyHud.OpenEditor() end)

