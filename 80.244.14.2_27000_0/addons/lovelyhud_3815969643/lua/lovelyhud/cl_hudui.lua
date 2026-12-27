-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_hudui.lua
--[[
    lovelyHud – Window kit
    What the admin menu and the F4 menu are built from, in the look of the HUD: a window that
    fades and slides in, text fields, pills, chips, buttons, and rounded avatars and icons.
]]

local D = LovelyHud.Draw
local S = D.S

local K = {}
LovelyHud.Kit = K

K.DANGER = Color(255, 69, 58)
K.WHITE = Color(255, 255, 255)
K.BLACK = Color(0, 0, 0)

-- Space around a window and the height of its header (pixels at 1080p)
K.PAD, K.HEAD = 20, 80

------------------------------------------------------------------------
-- Helpers
------------------------------------------------------------------------

function K.Approach(current, target, speed)
    return D.Approach(current, target, speed, RealFrameTime())
end

-- A color with another alpha, only for drawing it right away (the table is reused)
local tint = Color(0, 0, 0)
function K.Tint(color, alpha)
    tint.r, tint.g, tint.b, tint.a = color.r, color.g, color.b, alpha
    return tint
end

local mix = Color(0, 0, 0)
function K.Mix(t, a, b)
    mix.r, mix.g, mix.b, mix.a = Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a, b.a)
    return mix
end

-- Puts panels next to each other and wraps into new lines. Returns the y below them.
function K.Flow(panels, x, y, w, gap)
    local cx, lineH = x, 0
    for _, p in ipairs(panels) do
        local pw, ph = p:GetSize()
        if cx > x and cx + pw > x + w then
            cx, y, lineH = x, y + lineH + gap, 0
        end
        p:SetPos(cx, y)
        cx = cx + pw + gap
        lineH = math.max(lineH, ph)
    end
    return y + lineH
end

function K.ThinScrollbar(scroll, color)
    local bar = scroll:GetVBar()
    bar:SetWide(S(4))
    bar:SetHideButtons(true)
    bar.Paint = function() end
    bar.btnGrip.Paint = function(_, w, h) D.RoundedBox(math.floor(w / 2), 0, 0, w, h, color) end
end

-- The colors of a window, made from the current theme
function K.Palette()
    local theme = LovelyHud.GetTheme(LovelyHud.GetSettings())
    local c = theme.Colors
    local solid = Color(c.Background.r, c.Background.g, c.Background.b, 255)
    return {
        theme = theme,
        c = c,
        solid = solid,
        bg = Color(c.Background.r, c.Background.g, c.Background.b, math.max(c.Background.a, 242)),
        raised = Color(Lerp(0.07, solid.r, c.Text.r), Lerp(0.07, solid.g, c.Text.g), Lerp(0.07, solid.b, c.Text.b), 255),
        line = Color(c.Text.r, c.Text.g, c.Text.b, 18),
        marked = Color(c.Accent.r, c.Accent.g, c.Accent.b, 36),
        switchOff = Color(c.Text.r, c.Text.g, c.Text.b, 45),
        textMark = Color(c.Accent.r, c.Accent.g, c.Accent.b, 110),
    }
end

------------------------------------------------------------------------
-- Pictures with rounded corners
------------------------------------------------------------------------

-- Steam avatar
function K.Avatar(parent, ply, size, radius)
    local holder = vgui.Create("EditablePanel", parent)
    holder:SetSize(size, size)
    holder:SetMouseInputEnabled(false)

    local avatar = vgui.Create("AvatarImage", holder)
    avatar:SetSize(size, size)
    avatar:SetPlayer(ply, size > 64 and 184 or 64)
    avatar:SetMouseInputEnabled(false)
    avatar:SetPaintedManually(true)

    -- resizable: the picture follows the holder, holder.radius changes the corners
    holder.radius = radius
    holder.PerformLayout = function(_, w, h) avatar:SetSize(w, h) end
    holder.Paint = function(self, w, h)
        D.ClipRounded(w, h, self.radius, avatar.PaintManual, avatar)
    end

    return holder
end

-- Spawn icon of a model (jobs and items in the F4 menu). holder:SetIconModel changes it.
function K.ModelIcon(parent, model, size, radius, skin)
    local holder = vgui.Create("EditablePanel", parent)
    holder:SetSize(size, size)
    holder:SetMouseInputEnabled(false)

    local icon = vgui.Create("ModelImage", holder)
    icon:SetSize(size, size)
    icon:SetMouseInputEnabled(false)
    icon:SetPaintedManually(true)
    icon:SetModel(model or "models/error.mdl", skin or 0, "000000000")

    function holder:SetIconModel(mdl, sk)
        icon:SetModel(mdl or "models/error.mdl", sk or 0, "000000000")
    end

    holder.Paint = function(_, w, h)
        D.ClipRounded(w, h, radius, icon.PaintManual, icon)
    end

    return holder
end

-- 3D model view that can fade with its window (give it the window's alpha, whole numbers only).
-- GMod draws a model with less than full alpha see-through, so its insides would show; writing
-- its depth first keeps only its front visible while it fades.
function K.ModelView(parent)
    local view = vgui.Create("DModelPanel", parent)
    view:SetMouseInputEnabled(false)
    view.PreDrawModel = function(self, entity)
        local alpha = self:GetAlpha()
        if alpha >= 255 then return end
        render.SetBlend(1)
        render.OverrideColorWriteEnable(true, false)
        entity:DrawModel()
        render.OverrideColorWriteEnable(false, false)
        render.SetBlend(alpha / 255)
    end
    return view
end

------------------------------------------------------------------------
-- Controls (p = K.Palette())
------------------------------------------------------------------------

-- Text field on a rounded track, with a grey hint while it's empty
function K.Field(p, parent, hint)
    local box = vgui.Create("EditablePanel", parent)
    box.Paint = function(_, w, h) D.RoundedBox(S(10), 0, 0, w, h, p.c.Track) end

    local entry = vgui.Create("DTextEntry", box)
    entry:Dock(FILL)
    entry:DockMargin(S(12), 0, S(12), 0)
    entry:SetFont("LovelyHud_Small")
    entry:SetDrawLanguageID(false) -- no "DE"/"FR" box for non-English keyboards
    entry.Paint = function(self, w, h)
        if self:GetText() == "" then
            D.Text(hint, "LovelyHud_Small", 3, h / 2, p.c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        self:DrawTextEntryText(p.c.Text, p.textMark, p.c.Text)
    end

    return box, entry
end

-- Small accent pill with a word on it (Copy, Steam profile, SAM menu, …)
function K.Link(p, parent, text, onClick)
    local link = vgui.Create("DButton", parent)
    link:SetText("")
    link:SetSize(D.TextWidth(text, "LovelyHud_Caption") + S(20), S(22))
    link.label, link.hover, link.flash = text, 0, 0
    link.Paint = function(self, w, h)
        self.hover = K.Approach(self.hover, self:IsHovered() and 1 or 0, 14)
        self.flash = K.Approach(self.flash, 0, 4)
        D.RoundedBox(math.floor(h / 2), 0, 0, w, h, K.Tint(p.c.Accent, 26 + 34 * self.hover + 90 * self.flash))
        D.Text(self.label, "LovelyHud_Caption", w / 2, h / 2, p.c.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    link.DoClick = function(self)
        self.flash = 1
        onClick(self)
    end
    return link
end

-- Round option. opts: click, selected (function), dot (color in front of the text)
function K.Chip(p, parent, text, opts)
    local font = "LovelyHud_Small"
    local dot = opts.dot and S(14) or 0
    local chip = vgui.Create("DButton", parent)
    chip:SetText("")
    chip:SetSize(math.max(D.TextWidth(text, font) + dot + S(32), S(64)), S(34))
    chip.hover, chip.on = 0, 0
    chip.Paint = function(self, w, h)
        self.hover = K.Approach(self.hover, self:IsHovered() and 1 or 0, 14)
        self.on = K.Approach(self.on, opts.selected and opts.selected() and 1 or 0, 14)

        local r = math.floor(h / 2)
        D.RoundedBox(r, 0, 0, w, h, p.c.Track)
        if self.on > 0.01 then D.RoundedBox(r, 0, 0, w, h, K.Tint(p.c.Accent, 255 * self.on)) end
        if self.hover > 0.01 then D.RoundedBox(r, 0, 0, w, h, K.Tint(p.c.Text, 14 * self.hover)) end

        local x = math.floor((w - D.TextWidth(text, font) - dot) / 2)
        if opts.dot then
            -- a faint ring keeps dark team colors visible
            local cy = math.floor(h / 2)
            D.RoundedBox(S(5), x - S(1), cy - S(5), S(10), S(10), K.Tint(p.c.Text, 40))
            D.RoundedBox(S(4), x, cy - S(4), S(8), S(8), opts.dot)
            x = x + dot
        end
        D.Text(text, font, x, h / 2, K.Mix(self.on, p.c.Text, p.solid), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    chip.DoClick = function() opts.click() end
    return chip
end

-- Pill button. style: "danger" (red, final step of kicks and bans), "accent" (the main action)
-- or nil (quiet). button.disabled = true greys it out and ignores clicks.
function K.Button(p, parent, text, style, onClick)
    local font = "LovelyHud_Value"
    local button = vgui.Create("DButton", parent)
    button:SetText("")
    button:SetSize(math.max(D.TextWidth(text, font) + S(40), S(100)), S(38))
    button.label, button.hover = text, 0
    button.Paint = function(self, w, h)
        self.hover = K.Approach(self.hover, self:IsHovered() and not self.disabled and 1 or 0, 14)
        if self.disabled then surface.SetAlphaMultiplier(0.4 * surface.GetAlphaMultiplier()) end

        local r = math.floor(h / 2)
        local fill = style == "danger" and K.DANGER or style == "accent" and p.c.Accent
        if fill then
            D.RoundedBox(r, 0, 0, w, h, fill)
            if self.hover > 0.01 then D.RoundedBox(r, 0, 0, w, h, K.Tint(K.WHITE, 36 * self.hover)) end
        else
            D.RoundedBox(r, 0, 0, w, h, K.Tint(p.c.Text, 10 + 12 * self.hover))
        end
        if self:IsDown() and not self.disabled then D.RoundedBox(r, 0, 0, w, h, K.Tint(K.BLACK, 40)) end

        local color = style == "danger" and K.WHITE or style == "accent" and p.solid or p.c.Text
        D.Text(D.FitText(self.label, font, w - S(24)), font, w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if self.disabled then surface.SetAlphaMultiplier(surface.GetAlphaMultiplier() / 0.4) end
    end
    button.DoClick = function(self)
        if not self.disabled then onClick(self) end
    end
    return button
end

-- Just an ×, it turns red when you point at it
function K.CloseButton(p, parent, size, onClick)
    local close = vgui.Create("DButton", parent)
    close:SetText("")
    close:SetSize(size, size)
    close.hover = 0
    close.Paint = function(self, w, h)
        self.hover = K.Approach(self.hover, self:IsHovered() and 1 or 0, 14)
        D.Text("×", "LovelyHud_Close", w / 2, h / 2, K.Mix(self.hover, p.c.TextDim, K.DANGER), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    close.DoClick = onClick
    return close
end

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------

--[[ A window in the middle of the screen. opts:
       w, h        size in pixels
       title       next to the heart
       subtitle    function that returns the grey line below the title
       paint(w, h) draws more on the window, after its background
       titleRoom   room kept free right of the title, for more header buttons (default 160 at 1080p)
       think()     runs every frame
       toggleBind  e.g. "gm_showspare2": the key of that bind closes the window again
                   (a window takes the keyboard, so the bind itself doesn't fire)
     window.Close() fades it out. window.headerRight / headerY: room for more buttons left of the ×. ]]
function K.Window(p, opts)
    local W, H = opts.w, opts.h
    local pad, headH = S(K.PAD), S(K.HEAD)

    local frame = vgui.Create("EditablePanel")
    frame:SetSize(W, H)
    frame.homeX, frame.homeY = math.floor((ScrW() - W) / 2), math.floor((ScrH() - H) / 2)
    frame:SetPos(frame.homeX, frame.homeY + S(16))
    frame:SetAlpha(0)
    frame:MakePopup()
    frame.anim = 0

    -- fades out and gives the mouse back to the game right away
    function frame.Close()
        if frame.closing then return end
        frame.closing = true
        frame:SetMouseInputEnabled(false)
        frame:SetKeyboardInputEnabled(false)
    end

    -- the header: drag it to move the window
    local header = vgui.Create("EditablePanel", frame)
    header:SetPos(0, 0)
    header:SetSize(W - pad - S(44), headH - S(14))
    header:SetMouseInputEnabled(true)
    header:SetCursor("sizeall")
    header.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        self.grab = { gui.MouseX() - frame.homeX, gui.MouseY() - frame.homeY }
        self:MouseCapture(true)
    end
    header.OnMouseReleased = function(self)
        self.grab = nil
        self:MouseCapture(false)
    end
    header.Think = function(self)
        if not self.grab then return end
        frame.homeX = math.Clamp(gui.MouseX() - self.grab[1], 0, ScrW() - W)
        frame.homeY = math.Clamp(gui.MouseY() - self.grab[2], 0, ScrH() - H)
    end

    local closeX = W - pad - S(36) + S(6)
    local close = K.CloseButton(p, frame, S(36), function() frame.Close() end)
    close:SetPos(closeX, pad - S(4))
    frame.headerRight, frame.headerY = closeX - S(8), pad + S(3)

    frame.Paint = function(_, w, h)
        D.Box(0, 0, w, h, S(p.theme.Radius), p.bg)

        -- heart and title like the editor, a grey line below
        local titleFont = "LovelyHud_Big"
        local titleH, heart = D.FontHeight(titleFont), S(22)
        D.Icon(D.Mat.Heart, pad + heart / 2, pad + titleH * (D.CAP_TOP + D.BASELINE) / 2, heart, p.c.Accent)

        local x = pad + heart + S(8)
        D.Text(D.FitText(opts.title, titleFont, frame.headerRight - x - (opts.titleRoom or S(160))), titleFont, x, pad, p.c.Text)
        if opts.subtitle then
            D.Text(opts.subtitle(), "LovelyHud_Small", x, pad + titleH + S(2), p.c.TextDim)
        end

        surface.SetDrawColor(p.line)
        surface.DrawRect(pad, headH - S(12), w - pad * 2, 1)

        if opts.paint then opts.paint(w, h) end
    end

    -- fades in while it slides up a little, and the other way round when it closes
    local menuWasOpen = gui.IsGameUIVisible()
    local toggleKey, toggleDown = nil, true
    frame.Think = function(self)
        self.anim = K.Approach(self.anim, self.closing and 0 or 1, self.closing and 16 or 11)
        if self.closing and self.anim < 0.03 then self:Remove() return end
        if not self.closing and self.anim > 0.995 then self.anim = 1 end
        self:SetAlpha(math.Round(255 * self.anim))
        self:SetPos(self.homeX, self.homeY + math.Round((1 - self.anim) * S(16)))
        if self.closing then return end

        -- Escape closes the window instead of opening the game menu
        local menuOpen = gui.IsGameUIVisible()
        if menuOpen and not menuWasOpen then
            gui.HideGameUI()
            self.Close()
        end
        menuWasOpen = menuOpen

        if opts.toggleBind then
            local name = input.LookupBinding(opts.toggleBind)
            toggleKey = toggleKey or name and input.KeyNameToNumber(name)
            if toggleKey then
                -- the key that opened it is still held at first: wait for the next press
                local down = input.IsKeyDown(toggleKey)
                if down and not toggleDown then self.Close() end
                toggleDown = down
            end
        end

        if opts.think then opts.think() end
    end

    return frame
end

