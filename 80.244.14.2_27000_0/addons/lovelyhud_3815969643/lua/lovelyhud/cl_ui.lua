-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_ui.lua
--[[
    lovelyHud – Small iOS-style UI kit for the editor window
    White cards on a light grey background, switches, segmented control, pill buttons.
]]

local D = LovelyHud.Draw

local UI = {}
LovelyHud.UI = UI

local scale = 1

-- Pixels at 1080p -> screen pixels (the window scales with the resolution)
function UI.U(px)
    return math.Round(px * scale)
end

local U = UI.U

UI.Colors = {
    bg         = Color(242, 242, 247),
    card       = Color(255, 255, 255),
    text       = Color(28, 28, 30),
    sub        = Color(142, 142, 147),
    line       = Color(229, 229, 234),
    fill       = Color(118, 118, 128, 31),
    accent     = Color(255, 64, 129),
    danger     = Color(255, 59, 48),
    toggleOff  = Color(229, 229, 234),
    white      = Color(255, 255, 255),
    knobShadow = Color(0, 0, 0, 30),
    hover      = Color(255, 255, 255, 35),
    pressed    = Color(0, 0, 0, 25),
}

local C = UI.Colors

function UI.Setup()
    scale = math.Clamp(ScrH() / 1080, 0.8, 2)

    surface.CreateFont("LovelyHud_UI_Title",   { font = "Roboto", size = U(24), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_UI_Bold",    { font = "Roboto", size = U(16), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_UI_Tab",     { font = "Roboto", size = U(14), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_UI",         { font = "Roboto", size = U(16), weight = 400, extended = true })
    surface.CreateFont("LovelyHud_UI_Small",   { font = "Roboto", size = U(13), weight = 400, extended = true })
    surface.CreateFont("LovelyHud_UI_Section", { font = "Roboto", size = U(12), weight = 700, extended = true })
    surface.CreateFont("LovelyHud_UI_Close",   { font = "Roboto", size = U(32), weight = 400, extended = true })
end

------------------------------------------------------------------------
-- Drawing helpers
------------------------------------------------------------------------

local mix = Color(0, 0, 0)

function UI.LerpColor(t, a, b)
    mix.r, mix.g, mix.b, mix.a = Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a, b.a)
    return mix
end

local function Animate(current, target, speed)
    return Lerp(math.min(RealFrameTime() * (speed or 14), 1), current, target)
end

UI.Animate = Animate

local shadow = Color(0, 0, 0, 7)

-- Soft shadow around a panel, drawn by its parent before the panel itself
function UI.Shadow(panel, radius)
    local x, y = panel:GetPos()
    local w, h = panel:GetSize()
    for i = 6, 1, -1 do
        local s = U(i * 2)
        D.RoundedBox(radius + s, x - s, y - s + U(6), w + s * 2, h + s * 2, shadow)
    end
end

function UI.Circle(cx, cy, size, color)
    D.RoundedBox(size / 2, cx - size / 2, cy - size / 2, size, size, color)
end

------------------------------------------------------------------------
-- Layout pieces
------------------------------------------------------------------------

function UI.ScrollPanel(parent)
    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:GetCanvas():DockPadding(0, 0, 0, U(16))

    local bar = scroll:GetVBar()
    bar:SetWide(U(6))
    bar:SetHideButtons(true)
    bar.Paint = function() end
    bar.btnGrip.Paint = function(_, w, h)
        D.RoundedBox(math.floor(w / 2), 0, 0, w, h, C.fill)
    end

    return scroll
end

-- Grey caption above a card, like iOS settings
function UI.Section(parent, text)
    local label = vgui.Create("DLabel", parent)
    label:SetFont("LovelyHud_UI_Section")
    label:SetTextColor(C.sub)
    label:SetText(D.Upper(text))
    label:SizeToContents()
    label:Dock(TOP)
    label:DockMargin(U(32), U(20), U(16), U(6))
    return label
end

-- Small grey note below a card
function UI.Note(parent, text)
    local label = vgui.Create("DLabel", parent)
    label:SetFont("LovelyHud_UI_Small")
    label:SetTextColor(C.sub)
    label:SetText(text)
    label:SetWrap(true)
    label:SetAutoStretchVertical(true)
    label:Dock(TOP)
    label:DockMargin(U(32), U(6), U(32), 0)
    return label
end

-- White rounded card; rows are docked inside it
function UI.Card(parent)
    local card = vgui.Create("EditablePanel", parent)
    card:Dock(TOP)
    card:DockMargin(U(16), 0, U(16), 0)
    card.Paint = function(_, w, h)
        D.RoundedBox(U(12), 0, 0, w, h, C.card)
    end
    return card
end

-- Makes a card exactly as tall as its visible rows
function UI.FitCard(card)
    local h = 0
    for _, child in ipairs(card:GetChildren()) do
        if child:IsVisible() then h = h + child:GetTall() end
    end
    card:SetTall(h)
end

-- A row inside a card, with a thin line above every row but the first
function UI.Row(card, height)
    local row = vgui.Create("EditablePanel", card)
    row:Dock(TOP)
    row:SetTall(height or U(46))
    row.first = #card:GetChildren() == 1
    row.Paint = function(self, w)
        if self.first then return end
        surface.SetDrawColor(C.line)
        surface.DrawRect(U(16), 0, w - U(16), 1)
    end
    return row
end

function UI.Label(parent, text, font, color)
    local label = vgui.Create("DLabel", parent)
    label:SetFont(font or "LovelyHud_UI")
    label:SetTextColor(color or C.text)
    label:SetText(text)
    label:SetContentAlignment(4)
    return label
end

------------------------------------------------------------------------
-- Controls
------------------------------------------------------------------------

-- iOS switch
function UI.Switch(parent, value, onChange)
    local switch = vgui.Create("DButton", parent)
    switch:SetText("")
    switch:SetSize(U(46), U(28))
    switch.on = value
    switch.anim = value and 1 or 0

    function switch:SetValue(v) self.on = v end

    function switch:DoClick()
        self.on = not self.on
        onChange(self.on)
    end

    function switch:Paint(w, h)
        self.anim = Animate(self.anim, self.on and 1 or 0)
        D.RoundedBox(math.floor(h / 2), 0, 0, w, h, UI.LerpColor(self.anim, C.toggleOff, C.accent))

        local knob = h - U(4)
        local x = Lerp(self.anim, U(2), w - knob - U(2))
        D.RoundedBox(knob / 2, x, U(3), knob, knob, C.knobShadow)
        D.RoundedBox(knob / 2, x, U(2), knob, knob, C.white)
    end

    return switch
end

-- Rounded button. Styles: "primary" (pink), "secondary" / "secondary-danger" (grey),
-- "plain" / "danger" / "subtle" (text only)
function UI.Button(parent, text, style, onClick)
    local button = vgui.Create("DButton", parent)
    button:SetText("")
    button:SetTall(U(44))
    button.label = text
    button.DoClick = function(self)
        if self:IsEnabled() then onClick() end
    end

    function button:Paint(w, h)
        local fill, textColor = nil, C.accent
        if style == "primary" then fill, textColor = C.accent, C.white
        elseif style == "secondary" then fill, textColor = C.fill, C.text
        elseif style == "secondary-danger" then fill, textColor = C.fill, C.danger
        elseif style == "danger" then textColor = C.danger
        elseif style == "subtle" then textColor = C.sub end

        local enabled = self:IsEnabled()
        if not enabled then surface.SetAlphaMultiplier(0.35) end

        local r = U(12)
        if fill then D.RoundedBox(r, 0, 0, w, h, fill) end
        if enabled and fill then
            if self:IsDown() then D.RoundedBox(r, 0, 0, w, h, C.pressed)
            elseif self:IsHovered() then D.RoundedBox(r, 0, 0, w, h, C.hover) end
        end
        if enabled and not fill and self:IsDown() then surface.SetAlphaMultiplier(0.5) end

        draw.SimpleText(self.label, "LovelyHud_UI_Bold", w / 2, h / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        surface.SetAlphaMultiplier(1)
    end

    return button
end

-- A whole card row that acts as a button (text on the left)
function UI.RowButton(card, text, color, onClick)
    local row = UI.Row(card)
    local button = vgui.Create("DButton", row)
    button:SetText("")
    button:Dock(FILL)
    button.DoClick = onClick
    button.Paint = function(self, w, h)
        if self:IsDown() then surface.SetAlphaMultiplier(0.5) end
        draw.SimpleText(text, "LovelyHud_UI", U(16), h / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetAlphaMultiplier(1)
    end
    return row
end

-- Two or more options in a rounded track, the selected one is a white pill
-- icons (optional): a material per option, in front of its text while every option has room for it
function UI.Segmented(parent, options, onSelect, icons)
    local seg = vgui.Create("EditablePanel", parent)
    seg:SetTall(U(34))
    seg:SetMouseInputEnabled(true)
    seg:SetCursor("hand")
    seg.selected = 1
    seg.anim = 1

    function seg:OnMousePressed(code)
        if code ~= MOUSE_LEFT then return end
        local x = self:CursorPos()
        local index = math.Clamp(math.floor(x / (self:GetWide() / #options)) + 1, 1, #options)
        if index ~= self.selected then
            self.selected = index
            onSelect(index)
        end
    end

    function seg:Paint(w, h)
        self.anim = Animate(self.anim, self.selected)
        D.RoundedBox(U(9), 0, 0, w, h, C.fill)

        local segW = w / #options
        local x = (self.anim - 1) * segW + U(2)
        D.RoundedBox(U(7), x, U(3), segW - U(4), h - U(4), C.knobShadow)
        D.RoundedBox(U(7), x, U(2), segW - U(4), h - U(4), C.white)

        -- a smaller font when a word doesn't fit (many tabs, long words in some languages)
        local font = "LovelyHud_UI_Bold"
        for _, text in ipairs(options) do
            if D.TextWidth(text, font) > segW - U(10) then font = "LovelyHud_UI_Tab" break end
        end

        local icon, iconGap = U(15), U(6)
        local withIcons = icons ~= nil
        for _, text in ipairs(options) do
            if withIcons and D.TextWidth(text, font) + icon + iconGap > segW - U(16) then withIcons = false end
        end

        for i, text in ipairs(options) do
            local cx = (i - 0.5) * segW
            if withIcons then
                local x = math.Round(cx - (icon + iconGap + D.TextWidth(text, font)) / 2)
                D.Icon(icons[i], x + icon / 2, h / 2, icon, C.text)
                draw.SimpleText(text, font, x + icon + iconGap, h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText(text, font, cx, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    return seg
end

-- iOS slider with a white knob
function UI.Slider(parent, min, max, value, onChange)
    local slider = vgui.Create("EditablePanel", parent)
    slider:SetTall(U(28))
    slider:SetMouseInputEnabled(true)
    slider:SetCursor("hand")
    slider.value = value

    function slider:SetValue(v) self.value = math.Clamp(v, min, max) end

    local function FromCursor(self)
        local knob = U(24)
        local x = self:CursorPos()
        local v = math.Round(min + math.Clamp((x - knob / 2) / (self:GetWide() - knob), 0, 1) * (max - min))
        if v ~= self.value then
            self.value = v
            onChange(v)
        end
    end

    function slider:OnMousePressed(code)
        if code ~= MOUSE_LEFT then return end
        self.dragging = true
        self:MouseCapture(true)
        FromCursor(self)
    end

    function slider:OnMouseReleased(code)
        if code ~= MOUSE_LEFT then return end
        self.dragging = false
        self:MouseCapture(false)
    end

    function slider:Think()
        if self.dragging then FromCursor(self) end
    end

    function slider:Paint(w, h)
        local knob = U(24)
        local track = w - knob
        local frac = (self.value - min) / (max - min)
        local y = math.floor(h / 2) - U(2)

        D.RoundedBox(U(2), knob / 2, y, track, U(4), C.line)
        D.RoundedBox(U(2), knob / 2, y, track * frac, U(4), C.accent)

        -- white knob with a thin grey ring, so it stays visible on white cards
        local x, y2 = track * frac, (h - knob) / 2
        D.RoundedBox(knob / 2, x, y2 + U(2), knob, knob, C.knobShadow)
        D.RoundedBox(knob / 2 + 1, x - 1, y2 - 1, knob + 2, knob + 2, C.line)
        D.RoundedBox(knob / 2, x, y2, knob, knob, C.white)
    end

    return slider
end

-- Text field in a light grey rounded box
function UI.TextEntry(parent, placeholder)
    local box = vgui.Create("EditablePanel", parent)
    box.Paint = function(_, w, h)
        D.RoundedBox(U(8), 0, 0, w, h, C.bg)
    end

    local entry = vgui.Create("DTextEntry", box)
    entry:Dock(FILL)
    entry:DockMargin(U(8), 0, U(8), 0)
    entry:SetFont("LovelyHud_UI")
    entry:SetDrawLanguageID(false) -- no "DE"/"FR" box for non-English keyboards
    entry.Paint = function(self, w, h)
        if self:GetText() == "" and not self:HasFocus() then
            draw.SimpleText(placeholder or "", "LovelyHud_UI", 2, h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        self:DrawTextEntryText(C.text, C.accent, C.text)
    end

    return box, entry
end

