-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/cl_draw.lua
--[[ LimuleLib v2 — UI : primitives de dessin.
     Flou, masque (stencil), word-wrap, barres de progression, panels 3D2D,
     titres flottants, tooltips et animation d'apparition. ]]

LimuleLib = LimuleLib or {}
LimuleLib.UI = LimuleLib.UI or {}

local blur = Material("pp/blurscreen")

-- Couleurs pré-allouées (évite une allocation Color() par frame)
local _col_tooltip_bg    = Color(20, 20, 25, 250)
local _col_tooltip_acc   = Color(0, 0, 0, 255)
local _col_tooltip_text  = Color(230, 230, 230, 255)
local _col_tooltip_right = Color(200, 200, 200, 255)
local _col_3d2d_bg       = Color(20, 20, 25, 0)
local _col_3d2d_title    = Color(255, 255, 255, 255)
local _col_3d2d_sub      = Color(200, 200, 200, 255)
local _col_prog_bg       = Color(0, 0, 0, 200)
local _col_prog_fill     = Color(0, 0, 0, 255)
local _col_prog_lbl      = Color(255, 255, 255, 255)
local _col_float_status  = Color(180, 180, 180, 255)

-- Flou en fond d'un panel.
function LimuleLib.UI.DrawBlur(panel, amount)
    local x, y = panel:LocalToScreen(0, 0)
    local scrW, scrH = ScrW(), ScrH()
    surface.SetDrawColor(255, 255, 255)
    surface.SetMaterial(blur)
    for i = 1, 3 do
        blur:SetFloat("$blur", (i / 3) * (amount or 6))
        blur:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
    end
end

-- Cercle plein lisse (vrai rond via DrawPoly, pas un RoundedBox facetté).
function LimuleLib.UI.DrawCircle(cx, cy, radius, color, segments)
    segments = segments or 48
    surface.SetDrawColor(color.r, color.g, color.b, color.a or 255)
    draw.NoTexture()

    local poly = { { x = cx, y = cy } } -- centre (éventail de triangles)
    for i = 0, segments do
        local a = math.rad((i / segments) * 360)
        poly[#poly + 1] = { x = cx + math.cos(a) * radius, y = cy + math.sin(a) * radius }
    end
    surface.DrawPoly(poly)
end

-- Tronque un texte à `maxWidth` px en ajoutant "..." s'il déborde.
-- Retourne (texteAffiché, tronqué?).
function LimuleLib.UI.TruncateText(text, font, maxWidth)
    text = tostring(text or "")
    surface.SetFont(font)
    if surface.GetTextSize(text) <= maxWidth then return text, false end

    local ell = "..."
    local avail = maxWidth - surface.GetTextSize(ell)
    if avail <= 0 then return ell, true end

    local out = ""
    for _, cp in utf8.codes(text) do
        local nxt = out .. utf8.char(cp)
        if surface.GetTextSize(nxt) > avail then break end
        out = nxt
    end
    return out .. ell, true
end

-- Dessine un texte tronqué (…) et, si survolé + tronqué, prépare un tooltip avec
-- le texte complet. À appeler dans le Paint d'un panel (résultat mis en cache).
function LimuleLib.UI.DrawTruncated(panel, text, font, x, y, maxWidth, color, xAlign, yAlign, hovered)
    panel._trunc = panel._trunc or {}
    local key = font .. "|" .. math.floor(maxWidth) .. "|" .. tostring(text)
    local r = panel._trunc[key]
    if not r then
        local disp, cut = LimuleLib.UI.TruncateText(text, font, maxWidth)
        r = { disp, cut }
        panel._trunc[key] = r
    end
    draw.SimpleText(r[1], font, x, y, color, xAlign, yAlign)
    if r[2] and hovered then LimuleLib.UI.DrawTooltip(text, "") end
end

-- Cadre arrondi : boîte `innerColor` entourée d'un bord `borderColor` d'épaisseur
-- `thickness`. Pour un contour seul (centre "vide"), passe la couleur du fond comme innerColor.
function LimuleLib.UI.DrawRoundedBorder(radius, x, y, w, h, borderColor, thickness, innerColor)
    thickness = thickness or 1
    draw.RoundedBox(radius, x, y, w, h, borderColor)
    draw.RoundedBox(math.max(radius - thickness, 0), x + thickness, y + thickness,
        w - thickness * 2, h - thickness * 2, innerColor)
end

-- Masque à coins arrondis (stencil). BeginMask dans Paint, EndMask dans PaintOver.
function LimuleLib.UI.BeginMask(radius, x, y, w, h)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)

    draw.RoundedBox(radius, x, y, w, h, color_white)

    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(1)
end

function LimuleLib.UI.EndMask()
    render.SetStencilEnable(false)
end

-- Découpe un texte sur plusieurs lignes pour tenir dans maxWidth (coupe les mots trop longs).
function LimuleLib.UI.WordWrap(text, font, maxWidth)
    surface.SetFont(font)

    local words = string.Explode(" ", text)
    local lines = {}
    local line = ""

    for _, word in ipairs(words) do
        local wordW = surface.GetTextSize(word)
        if wordW > maxWidth then
            if line ~= "" then
                table.insert(lines, line)
                line = ""
            end

            local sub = ""
            for i = 1, #word do
                local char = string.sub(word, i, i)
                local testSub = sub .. char
                if surface.GetTextSize(testSub) > maxWidth then
                    table.insert(lines, sub)
                    sub = char
                else
                    sub = testSub
                end
            end
            line = sub
        else
            local testLine = line == "" and word or line .. " " .. word
            if surface.GetTextSize(testLine) > maxWidth then
                table.insert(lines, line)
                line = word
            else
                line = testLine
            end
        end
    end

    table.insert(lines, line)
    return table.concat(lines, "\n")
end

-- Barre de progression. pct entre 0 et 1. label optionnel au-dessus.
function LimuleLib.UI.DrawProgressBar(x, y, w, h, pct, label, color, alpha)
    color = color or LimuleLib.UI.Colors.Accent
    alpha = alpha or 255
    pct = math.Clamp(pct, 0, 1)
    if alpha < 1 then return end

    local ratio = alpha / 255
    _col_prog_bg.a = 200 * ratio
    draw.RoundedBox(LimuleLib.UI.ScaleH(4), x, y, w, h, _col_prog_bg)

    if pct > 0 then
        _col_prog_fill.r, _col_prog_fill.g, _col_prog_fill.b = color.r, color.g, color.b
        _col_prog_fill.a = (color.a or 255) * ratio
        draw.RoundedBox(LimuleLib.UI.ScaleH(4), x + LimuleLib.UI.ScaleH(2), y + LimuleLib.UI.ScaleH(2),
            (w - LimuleLib.UI.ScaleH(4)) * pct, h - LimuleLib.UI.ScaleH(4), _col_prog_fill)
    end

    if label then
        _col_prog_lbl.a = alpha
        draw.SimpleText(label, "LimuleLib_Font_Subtitle_Small", x + w / 2, y - LimuleLib.UI.ScaleH(30),
            _col_prog_lbl, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- Panel 3D dans le monde. Fade auto à distance (max 1000u) + mode billboard.
function LimuleLib.UI.Draw3D2D(pos, ang, scale, w, h, title, subtitle, color, contentFunc, animate, billboard)
    local distSqr = LocalPlayer():GetPos():DistToSqr(pos)
    if distSqr > 1000 * 1000 then return end

    local alpha = 255
    if distSqr > 300 * 300 then
        alpha = alpha * math.Clamp(math.Remap(math.sqrt(distSqr), 300, 1000, 1, 0), 0, 1)
    end
    if alpha < 0.05 then return end

    if billboard then
        ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
    end
    if animate then
        pos = pos + Vector(0, 0, math.sin(CurTime() * 2) * 5)
    end

    cam.Start3D2D(pos, ang, scale)
        local x, y = -w / 2, -h / 2
        local ratio = alpha / 255

        _col_3d2d_bg.a = 230 * ratio
        draw.RoundedBox(8, x, y, w, h, _col_3d2d_bg)

        if color then
            surface.SetDrawColor(color.r, color.g, color.b, 255 * ratio)
            surface.DrawOutlinedRect(x, y, w, h, 4)
        end

        if title then
            _col_3d2d_title.a = alpha
            draw.SimpleText(LimuleLib.UI.Upper(title), "LimuleLib_Font_Title", 0, -20, _col_3d2d_title, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if subtitle then
            if color then
                _col_3d2d_sub.r, _col_3d2d_sub.g, _col_3d2d_sub.b = color.r, color.g, color.b
            else
                _col_3d2d_sub.r, _col_3d2d_sub.g, _col_3d2d_sub.b = 200, 200, 200
            end
            _col_3d2d_sub.a = alpha
            draw.SimpleText(LimuleLib.UI.Upper(subtitle), "LimuleLib_Font_Subtitle", 0, 40, _col_3d2d_sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if contentFunc then contentFunc(w, h, alpha) end
    cam.End3D2D()
end

-- Raccourci : dessine en 3D2D face au joueur local (coordonnées locales au billboard).
function LimuleLib.UI.DrawBillboard(pos, scale, drawFunc)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local ang = (ply:EyePos() - pos):Angle()
    ang:RotateAroundAxis(ang:Right(), 90)
    ang:RotateAroundAxis(ang:Up(), -90)

    cam.Start3D2D(pos, ang, scale or 0.1)
        drawFunc()
    cam.End3D2D()
end

-- Titre 3D flottant au-dessus d'une position (tronque le texte trop long).
function LimuleLib.UI.DrawFloatingTitle(pos, title, subtitle, zOffset, status, drawDots)
    if drawDots == nil then drawDots = false end
    pos = pos + Vector(0, 0, zOffset or 0)

    title = LimuleLib.UI.WordWrap(title, "LimuleLib_Font_Subtitle", 380)
    local firstLine = string.Explode("\n", title)[1] or title
    if firstLine ~= title then firstLine = firstLine .. "..." end
    title = firstLine

    surface.SetFont("LimuleLib_Font_Subtitle")
    local tw = surface.GetTextSize(title)

    local hasSubtitle = subtitle and subtitle ~= "" and subtitle ~= "Anonyme"
    local hasStatus = status and status ~= ""

    local h = 30
    if hasSubtitle then h = h + 20 end
    if hasStatus then h = h + 20 end

    local w = math.max(tw + 20, 100)
    if hasSubtitle then
        surface.SetFont("LimuleLib_Font_Subtitle_Small")
        w = math.max(w, surface.GetTextSize(subtitle) + 20)
    end
    if hasStatus then
        surface.SetFont("LimuleLib_Font_Subtitle_Italic")
        local statusText = drawDots and (status .. "...") or status
        w = math.max(w, (surface.GetTextSize(statusText) or 100) + 20)
    end

    LimuleLib.UI.Draw3D2D(pos, angle_zero, 0.05, w, h, nil, nil, nil, function()
        local titleY = 0
        if hasSubtitle and hasStatus then titleY = -20
        elseif hasSubtitle or hasStatus then titleY = -10 end

        draw.SimpleText(title, "LimuleLib_Font_Subtitle", 0, titleY, LimuleLib.UI.Colors.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        if hasSubtitle then
            draw.SimpleText(subtitle, "LimuleLib_Font_Subtitle_Small", 0, titleY + 25, LimuleLib.UI.Colors.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if hasStatus then
            local statY = titleY + (hasSubtitle and 45 or 25)
            local dots = drawDots and string.rep(".", math.floor(CurTime() * 2) % 4) or ""
            draw.SimpleText(status .. dots, "LimuleLib_Font_Subtitle_Italic", 0, statY, _col_float_status, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end, true, true)
end

-- Tooltip stylisée au curseur. Appeler DrawTooltip dans un PaintOver à chaque frame.
LimuleLib.UI.TooltipState = LimuleLib.UI.TooltipState or { NextData = nil, CurrentData = nil, Alpha = 0, Layout = nil }

function LimuleLib.UI.DrawTooltip(title, desc, rightText)
    LimuleLib.UI.TooltipState.NextData = { title = title, desc = desc, rightText = rightText }
end

hook.Add("DrawOverlay", "LimuleLib.UI.RenderTooltip", function()
    local state = LimuleLib.UI.TooltipState
    local data = state.NextData

    state.Alpha = LimuleLib.UI.Lerp(state.Alpha, data and 255 or 0, 20)

    if state.Alpha < 1 then
        if not data then state.CurrentData = nil state.Layout = nil end
        state.NextData = nil
        return
    end

    if data then
        local isNew = not state.CurrentData
            or state.CurrentData.title ~= data.title
            or state.CurrentData.desc ~= data.desc
            or state.CurrentData.rightText ~= data.rightText

        if isNew then
            state.CurrentData = data

            local titleStr = LimuleLib.UI.Upper(data.title or "N/A")
            local desc = data.desc
            local hasDesc = desc ~= nil and desc ~= ""
            if #titleStr > 100 then titleStr = string.sub(titleStr, 1, 100) .. "..." end
            if hasDesc and #desc > 500 then desc = string.sub(desc, 1, 500) .. "\n[Tronqué]" end

            surface.SetFont("LimuleLib_Font_Subtitle")
            local titleTextW, titleH = surface.GetTextSize(titleStr)

            local rightTextW = data.rightText and surface.GetTextSize(data.rightText) or 0
            local totalTitleW = titleTextW
                + (rightTextW > 0 and (rightTextW + LimuleLib.UI.ScaleW(30)) or 0)
                + LimuleLib.UI.ScaleW(30)

            local maxW = math.Clamp(totalTitleW, LimuleLib.UI.ScaleW(300), LimuleLib.UI.ScaleW(600))
            local wrappedTitle = string.Explode("\n", LimuleLib.UI.WordWrap(titleStr, "LimuleLib_Font_Subtitle", maxW - LimuleLib.UI.ScaleW(20)))

            surface.SetFont("LimuleLib_Font_Body")
            local _, th = surface.GetTextSize("Test")
            local wrappedDesc = hasDesc and string.Explode("\n", LimuleLib.UI.WordWrap(desc, "LimuleLib_Font_Body", maxW - LimuleLib.UI.ScaleW(20))) or {}

            local lineStart = (#wrappedTitle * titleH) + (hasDesc and LimuleLib.UI.ScaleH(20) or 0)

            state.Layout = {
                wrappedTitle = wrappedTitle, titleH = titleH, wrappedDesc = wrappedDesc,
                rightText = data.rightText, w = maxW,
                h = lineStart + (#wrappedDesc * th) + LimuleLib.UI.ScaleH(20),
                th = th, lineStart = lineStart,
            }
        end
    end

    local layout = state.Layout
    if not layout then return end

    local mx, my = gui.MousePos()
    local offset = LimuleLib.UI.ScaleW(20)

    local tipX = mx + offset
    local tipY = my + offset
    if tipX + layout.w > ScrW() then tipX = mx - (layout.w + offset) end
    if my > ScrH() * 0.5 then tipY = my - layout.h - offset end

    local ratio = state.Alpha / 255
    _col_tooltip_bg.a = 250 * ratio
    _col_tooltip_acc.r, _col_tooltip_acc.g, _col_tooltip_acc.b = LimuleLib.UI.Colors.Accent.r, LimuleLib.UI.Colors.Accent.g, LimuleLib.UI.Colors.Accent.b
    _col_tooltip_acc.a = 255 * ratio
    _col_tooltip_text.a = 255 * ratio

    draw.RoundedBox(0, tipX, tipY, layout.w, layout.h, _col_tooltip_bg)
    surface.SetDrawColor(_col_tooltip_acc)
    surface.DrawOutlinedRect(tipX, tipY, layout.w, layout.h)

    local innerPad = LimuleLib.UI.ScaleW(10)
    for i, line in ipairs(layout.wrappedTitle) do
        draw.SimpleText(line, "LimuleLib_Font_Subtitle", tipX + innerPad, tipY + innerPad + ((i - 1) * layout.titleH), _col_tooltip_acc)
    end

    if layout.rightText then
        _col_tooltip_right.a = 255 * ratio
        draw.SimpleText(layout.rightText, "LimuleLib_Font_Subtitle", tipX + layout.w - innerPad, tipY + innerPad, _col_tooltip_right, TEXT_ALIGN_RIGHT)
    end

    for i, line in ipairs(layout.wrappedDesc) do
        draw.SimpleText(line, "LimuleLib_Font_Body", tipX + innerPad, tipY + layout.lineStart + ((i - 1) * layout.th), _col_tooltip_text)
    end

    state.NextData = nil
end)

-- Anime l'apparition d'un panel (alpha-fade + slide vers le haut). Compatible docké
-- (un panel docké ne peut pas bouger : on ne fait alors que le fondu).
-- delay = attente avant de démarrer, en secondes (sert aux cascades, cf. AnimateChildren).
function LimuleLib.UI.AnimateAppear(panel, duration, slideDistance, delay)
    duration = duration or 0.4
    slideDistance = slideDistance or 50
    delay = delay or 0
    panel:SetAlpha(0)

    local animatePos = not (panel.GetDock and panel:GetDock() ~= 0)
    local x, targetY, startY

    if animatePos then
        local px, py = panel:GetPos()
        x, targetY, startY = px, py, py + slideDistance
        panel:SetPos(x, startY)
    end

    local startTime = CurTime() + delay
    panel.OnThinkAnimation = function(s)
        local p = math.Clamp((CurTime() - startTime) / duration, 0, 1)
        local ease = 1 - math.pow(1 - p, 4)
        s:SetAlpha(255 * ease)
        if animatePos then s:SetPos(x, Lerp(ease, startY, targetY)) end
        if p >= 1 then s.OnThinkAnimation = nil end
    end

    -- Un seul wrapper de Think par panel : ré-animer le même panel ne doit pas
    -- empiler les chaînes de Think (sinon l'ancien think est appelé N fois).
    if not panel.LimuleAnimHooked then
        panel.LimuleAnimHooked = true
        local oldThink = panel.Think
        panel.Think = function(s)
            if s.OnThinkAnimation then s.OnThinkAnimation(s) end
            if oldThink then oldThink(s) end
        end
    end
end

-- Anime l'apparition des enfants d'un panel en cascade (chacun démarre un poil après
-- le précédent). Sert au contenu des onglets : à chaque changement d'onglet, le
-- panneau se re-remplit de haut en bas au lieu d'apparaître d'un bloc.
-- stagger = retard ajouté par enfant ; maxDelay borne la cascade (une longue liste
-- ne doit pas mettre 3 secondes à finir d'apparaître).
function LimuleLib.UI.AnimateChildren(parent, duration, stagger, maxDelay)
    if not IsValid(parent) then return end
    duration = duration or 0.22
    stagger = stagger or 0.03
    maxDelay = maxDelay or 0.25

    for i, child in ipairs(parent:GetChildren()) do
        LimuleLib.UI.AnimateAppear(child, duration, nil, math.min((i - 1) * stagger, maxDelay))
    end
end

