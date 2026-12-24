-- oink.industries
-- lua source: addons/onyx_scoreboard/lua/onyx/modules/scoreboard/core/cl_00_ld_theme.lua
--[[
LockDown aesthetic bridge for Onyx Scoreboard.
Depends on ld_ui (LDUI). Keeps Onyx panel logic; remaps chrome to LD tokens.
]]

if (not LDUI) then
    ErrorNoHalt('[onyx.scoreboard] ld_ui missing - LD theme skipped\n')
    return
end

LDUI.CreateFonts()

local C = LDUI.C
local S = LDUI.S
local MAT_MENU_WING = Material('onyx_framework/wing.png', 'smooth mips')

--- Apply LD palette onto onyx.cfg so existing onyx:Config lookups match LockDown.
-- @return nil
local function applyOnyxColors()
    if (not onyx or not onyx.cfg) then return end

    onyx.cfg.colors = onyx.cfg.colors or {}
    onyx.cfg.colors.primary = Color(C.card.r, C.card.g, C.card.b, 255)
    onyx.cfg.colors.secondary = Color(C.raised.r, C.raised.g, C.raised.b, 255)
    onyx.cfg.colors.tertiary = Color(40, 40, 40, 255)
    onyx.cfg.colors.quaternary = Color(C.inset.r, C.inset.g, C.inset.b, 255)
    onyx.cfg.colors.accent = Color(C.red.r, C.red.g, C.red.b, 255)
    onyx.cfg.colors.lightgray = Color(C.text.r, C.text.g, C.text.b, 255)
    onyx.cfg.colors.gray = Color(C.muted.r, C.muted.g, C.muted.b, 255)
    onyx.cfg.colors.positive = Color(C.ok.r, C.ok.g, C.ok.b, 255)
    onyx.cfg.colors.negative = Color(C.err.r, C.err.g, C.err.b, 255)
end

applyOnyxColors()

onyx.scoreboard = onyx.scoreboard or {}
onyx.scoreboard.LD = {
    C = C,
    S = S,
    font = {
        display = 'LD.Display',
        head = 'LD.Headline',
        sub = 'LD.Subhead',
        body = 'LD.Body',
        small = 'LD.Small',
        cap = 'LD.Caption',
        over = 'LD.Overline',
        mono = 'LD.Mono',
    },
    shellCut = 14,
}

--- Bevel cut in pixels for the scoreboard shell.
-- @return number
function onyx.scoreboard.GetLDShellCut()
    return S(onyx.scoreboard.LD.shellCut or 14)
end

-- Reused octagon for 4-corner chamfer paints (scoreboard-wide)
local BEVEL_ALL_POLY = {
    { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 },
    { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 },
}

--- Fill BEVEL_ALL_POLY for an axis-aligned rect; clamps cut.
-- @param x number
-- @param y number
-- @param w number
-- @param h number
-- @param cut number
-- @return number Applied cut
local function setBevelAllPoly(x, y, w, h, cut)
    cut = math.floor(tonumber(cut) or 0)
    cut = math.min(cut, math.floor(math.min(w, h) * .45))
    if (cut < 1) then return 0 end

    local p = BEVEL_ALL_POLY
    p[1].x, p[1].y = x + cut, y
    p[2].x, p[2].y = x + w - cut, y
    p[3].x, p[3].y = x + w, y + cut
    p[4].x, p[4].y = x + w, y + h - cut
    p[5].x, p[5].y = x + w - cut, y + h
    p[6].x, p[6].y = x + cut, y + h
    p[7].x, p[7].y = x, y + h - cut
    p[8].x, p[8].y = x, y + cut
    return cut
end

--- Paint a rect with chamfers on all four corners.
-- @param x number
-- @param y number
-- @param w number
-- @param h number
-- @param cut number Pixel cut per corner
-- @param fillCol Color|nil
-- @param borderCol Color|nil
-- @return number Applied cut
function onyx.scoreboard.PaintLDBevelAll(x, y, w, h, cut, fillCol, borderCol)
    cut = setBevelAllPoly(x, y, w, h, cut)

    if (cut < 1) then
        if (fillCol) then
            surface.SetDrawColor(fillCol.r, fillCol.g, fillCol.b, fillCol.a or 255)
            surface.DrawRect(x, y, w, h)
        end
        if (borderCol) then
            surface.SetDrawColor(borderCol.r, borderCol.g, borderCol.b, borderCol.a or 255)
            surface.DrawOutlinedRect(x, y, w, h, 1)
        end
        return 0
    end

    if (fillCol) then
        surface.SetDrawColor(fillCol.r, fillCol.g, fillCol.b, fillCol.a or 255)
        draw.NoTexture()
        surface.DrawPoly(BEVEL_ALL_POLY)
    end

    if (borderCol) then
        surface.SetDrawColor(borderCol.r, borderCol.g, borderCol.b, borderCol.a or 255)
        for i = 1, 8 do
            local a = BEVEL_ALL_POLY[i]
            local b = BEVEL_ALL_POLY[i % 8 + 1]
            surface.DrawLine(a.x, a.y, b.x, b.y)
        end
    end

    return cut
end

--- Blur clipped to the 4-corner bevel poly (no square bleed in cuts).
-- @param pnl Panel
-- @param layers number|nil
-- @param cut number
-- @return number Applied cut
function onyx.scoreboard.PaintBlurBevelAll(pnl, layers, cut)
    local w, h = pnl:GetWide(), pnl:GetTall()
    cut = setBevelAllPoly(0, 0, w, h, cut)

    if (cut < 1) then
        if (LDUI.PaintBlur) then
            LDUI.PaintBlur(pnl, layers or 1)
        end
        return 0
    end

    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.SetStencilPassOperation(STENCIL_REPLACE)

    render.OverrideColorWriteEnable(true, false)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(BEVEL_ALL_POLY)
    render.OverrideColorWriteEnable(false, false)

    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)

    if (LDUI.PaintBlur) then
        LDUI.PaintBlur(pnl, layers or 1)
    end

    render.SetStencilEnable(false)
    return cut
end

--- Paint LockDown glass shell (1 blur + 4-corner bevel + red dept bar).
-- @param pnl Panel Root panel
-- @param w number Width
-- @param h number Height
-- @param opts table|nil { cut?, noBlur?, noBar?, noSheen? }
-- @return nil
function onyx.scoreboard.PaintLDShell(pnl, w, h, opts)
    opts = opts or {}
    local cut = opts.cut or onyx.scoreboard.GetLDShellCut()

    if (not opts.noBlur) then
        onyx.scoreboard.PaintBlurBevelAll(pnl, 1, cut)
    end

    cut = onyx.scoreboard.PaintLDBevelAll(0, 0, w, h, cut, C.surface, C.border)

    if (not opts.noBar) then
        surface.SetDrawColor(C.red)
        surface.DrawRect(cut, 0, math.max(0, w - cut * 2), S(3))
    end

    if (not opts.noSheen) then
        surface.SetMaterial(LDUI.Mat.gradDown)
        surface.SetDrawColor(C.white10)
        surface.DrawTexturedRect(cut + 1, S(3), math.max(0, w - cut * 2 - 2), S(18))
    end
end

--- Paint a flat LD card with 4-corner bevel (no blur).
-- @param w number
-- @param h number
-- @param fill Color|nil
-- @param cutU number|nil Unscaled cut @1080 (default 6)
-- @return nil
function onyx.scoreboard.PaintLDCard(w, h, fill, cutU)
    onyx.scoreboard.PaintLDBevelAll(0, 0, w, h, S(cutU or 6), fill or C.card, C.border)
end

--- Paint a list row: 4-corner bevel + left accent stripe.
-- @param w number
-- @param h number
-- @param fill Color
-- @param stripe Color|nil
-- @param hovered boolean
-- @param wash Color|nil Soft team tint over the row body
-- @return nil
function onyx.scoreboard.PaintLDRow(w, h, fill, stripe, hovered, wash)
    local cut = S(4)
    local border = hovered and C.borderHover or C.border
    cut = onyx.scoreboard.PaintLDBevelAll(0, 0, w, h, cut, fill, border)

    local band = S(3)
    local sc = stripe or C.red
    surface.SetDrawColor(sc.r, sc.g, sc.b, sc.a or 255)
    surface.DrawRect(0, cut, band, math.max(0, h - cut * 2))

    if (wash) then
        surface.SetDrawColor(wash.r, wash.g, wash.b, wash.a or 18)
        surface.DrawRect(band, cut, math.max(0, w - band - cut), math.max(0, h - cut * 2))
    end

    if (hovered) then
        surface.SetDrawColor(C.hover)
        surface.DrawRect(band, cut, math.max(0, w - band - cut), math.max(0, h - cut * 2))
    end
end

--- Restyle MiniSidebar tab into a compact LD rail chip (4-corner bevel).
-- @param tab Panel onyx.Sidebar.Tab
-- @return nil
function onyx.scoreboard.StyleLDRailTab(tab)
    if (not IsValid(tab)) then return end

    local cut = S(5)
    local iconSize = S(16)
    local chipH = S(36)

    tab:SetRoundness(0)
    tab:SetHiddenLabels(true)
    tab:SetTall(chipH)
    tab:DockMargin(S(6), S(6), S(6), 0)
    tab:SetColorIdle(Color(0, 0, 0, 0))
    tab:SetColorHover(Color(0, 0, 0, 0))
    tab:SetColorPressed(Color(0, 0, 0, 0))

    if (IsValid(tab.divIcon)) then
        tab.divIcon:SetImageSize(iconSize, iconSize)
        tab.divIcon:SetColor(C.muted)
        tab.divIcon:Dock(NODOCK)
    end

    if (IsValid(tab.lblTitle)) then
        tab.lblTitle:SetVisible(false)
    end
    if (IsValid(tab.lblDesc)) then
        tab.lblDesc:SetVisible(false)
    end

    -- Center icon; Onyx default docks icon as a full-height slab
    tab.PerformLayout = function(p, w, h)
        if (IsValid(p.divIcon)) then
            p.divIcon:SetSize(iconSize, iconSize)
            p.divIcon:SetPos(math.floor((w - iconSize) * .5), math.floor((h - iconSize) * .5))
        end
        p.lineThickness = 1
        p.mask = nil
    end

    tab.Paint = function(p, w, h)
        local active = p.state == true
        local hovered = p:IsHovered() and not active
        local fill = active and Color(C.red.r, C.red.g, C.red.b, 48) or (hovered and C.raised or C.void)
        local border = active and C.red or (hovered and C.borderHover or C.border)

        onyx.scoreboard.PaintLDBevelAll(0, 0, w, h, cut, fill, border)

        if (active) then
            surface.SetDrawColor(C.red)
            surface.DrawRect(0, cut, S(2), math.max(0, h - cut * 2))
        end
    end

    -- Keep icon tint in sync without the old dark-on-red text anim
    tab.SetState = function(p, bool)
        p.state = bool
        p:SetHoverBlocked(bool)

        if (not bool) then
            p:Call('OnCursorExited')
        end

        onyx.anim.Create(p, .12, {
            index = 44,
            target = { animFraction = bool and 1 or 0 }
        })

        if (IsValid(p.divIcon)) then
            p.divIcon:SetColor(bool and C.text or C.muted)
        end
    end
end

--- Restyle a single onyx.Menu option into an LD bevel chip.
-- @param btn Panel onyx.Button from Menu:AddOption
-- @param label string Display label (AddOption clears button text)
-- @return nil
function onyx.scoreboard.StyleLDMenuOption(btn, label)
    if (not IsValid(btn)) then return end

    local cut = S(4)
    local font = onyx.scoreboard.LD.font.body

    btn._ldLabel = tostring(label or btn._ldLabel or '')
    btn:SetColorIdle(Color(0, 0, 0, 0))
    btn:SetColorHover(Color(0, 0, 0, 0))
    btn:SetColorPressed(Color(0, 0, 0, 0))
    btn:SetTall(S(32))
    btn:DockMargin(S(2), 0, S(2), S(2))
    btn:SetContentAlignment(4)
    btn:SetText('')

    btn.GetContentWidth = function(panel)
        surface.SetFont(font)
        local w = surface.GetTextSize(panel._ldLabel or '')
        w = w + S(20)

        local material = panel.wimage and panel.wimage:GetMaterial() or panel.material
        if (material) then
            w = w + S(12) + S(6)
        end

        if (panel.submenu) then
            w = w + S(12) + S(6)
        end

        return w
    end

    btn.Paint = function(p, w, h)
        local hovered = p:IsHovered()
        local fill = hovered and C.raised or C.void
        local border = hovered and C.borderHover or C.border

        onyx.scoreboard.PaintLDBevelAll(0, 0, w, h, cut, fill, border)

        if (hovered) then
            surface.SetDrawColor(C.red)
            surface.DrawRect(0, cut, S(2), math.max(0, h - cut * 2))
        end

        local x = S(10)
        local col = hovered and C.text or C.muted
        local material = p.wimage and p.wimage:GetMaterial() or p.material

        if (material) then
            local size = S(12)
            surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
            surface.SetMaterial(material)
            surface.DrawTexturedRect(x, h * .5 - size * .5, size, size)
            x = x + size + S(6)
        end

        draw.SimpleText(p._ldLabel or '', font, x, h * .5, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        if (p.submenu) then
            local sz = math.floor(h * .28)
            surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
            surface.SetMaterial(MAT_MENU_WING)
            surface.DrawTexturedRectRotated(w - h * .5, h * .5, sz, sz, 90)
        end
    end
end

--- Restyle an onyx.Menu popup (quick actions) as an LD bevel shell.
-- @param menu Panel onyx.Menu
-- @return nil
function onyx.scoreboard.StyleLDMenu(menu)
    if (not IsValid(menu)) then return end

    local cut = S(8)

    menu._ldCut = cut
    menu.backgroundColor = Color(0, 0, 0, 0)
    menu.outlineColor = Color(0, 0, 0, 0)
    menu:SetMinimumWidth(S(160))
    menu:DockPadding(cut, S(4), cut, cut)

    if (IsValid(menu.canvas) and menu.canvas.SetSpace) then
        menu.canvas:SetSpace(0)
    end

    menu.Paint = function(p, w, h)
        onyx.scoreboard.PaintLDShell(p, w, h, {
            cut = cut,
            noBar = true,
            noSheen = true,
        })
    end

    -- Keep scroll chrome invisible so the bevel shell reads cleanly
    if (IsValid(menu.scroll)) then
        menu.scroll.Paint = nil
    end
    if (IsValid(menu.canvas)) then
        menu.canvas.Paint = nil
    end
end

--- Restyle an onyx.Frame header to LD chrome (transparent so shell bevel shows).
-- @param frame Panel onyx.Frame
-- @param overline string|nil
-- @return nil
function onyx.scoreboard.StyleLDFrame(frame, overline)
    if (not IsValid(frame) or not IsValid(frame.divHeader)) then return end

    local header = frame.divHeader
    local headerH = S(56)
    local cut = onyx.scoreboard.GetLDShellCut()

    frame._ldOverline = overline or 'CLEARANCE // SCOREBOARD'
    frame._ldTitle = frame._ldTitle or (IsValid(header.lblText) and header.lblText:GetText()) or 'SCOREBOARD'

    header:SetTall(headerH)

    if (IsValid(header.lblText)) then
        header.lblText:SetVisible(false)
    end

    if (IsValid(header.btnClose)) then
        header.btnClose:SetColorHover(C.red)
        header.btnClose:SetColorPressed(Color(C.red.r, C.red.g, C.red.b, 220))
    end

    header.Paint = function(p, w, h)
        -- No opaque fill: keep TL bevel visible through the shell.
        local textX = cut + S(8)

        draw.SimpleText(frame._ldOverline, onyx.scoreboard.LD.font.over, textX, S(10), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(frame._ldTitle, onyx.scoreboard.LD.font.sub, textX, S(26), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        surface.SetDrawColor(C.border)
        surface.DrawRect(0, h - 1, w, 1)
    end

    header.PerformLayout = function(p, w, h)
        p:SetTall(headerH)
        if (IsValid(p.btnClose)) then
            local sz = S(28)
            p.btnClose:SetSize(sz, sz)
            p.btnClose:SetPos(w - sz - S(8), (h - sz) * .5)
        end
    end

    local oldSetTitle = frame.SetTitle
    frame.SetTitle = function(self, text)
        self._ldTitle = onyx.utf8.upper(tostring(text or ''))
        if (oldSetTitle) then
            oldSetTitle(self, text)
        end
        if (IsValid(self.divHeader)) then
            self.divHeader:InvalidateLayout(true)
        end
    end

    frame.Paint = function(p, w, h)
        onyx.scoreboard.PaintLDShell(p, w, h)
    end

    -- Keep 4-corner bevel free of opaque children (header stays transparent)
    frame._ldCut = cut
    frame:DockPadding(cut, 0, cut, cut)
end

hook.Add('OnScreenSizeChanged', 'onyx.scoreboard.LDFonts', function()
    if (LDUI and LDUI.CreateFonts) then
        LDUI.CreateFonts()
    end
    if (onyx.scoreboard.LD) then
        onyx.scoreboard.LD.S = LDUI.S
    end
end)

