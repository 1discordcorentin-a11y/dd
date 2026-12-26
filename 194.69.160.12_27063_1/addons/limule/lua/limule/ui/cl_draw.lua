-- oink.industries
-- lua source: addons/limule/lua/limule/ui/cl_draw.lua
--[[ Dessin : boîtes arrondies, texte coupé ou replié, couleurs mélangées sans allocation.
     Tout ce qui est appelé à chaque frame réutilise ses tables et ses couleurs. ]]--

Limule.UI = Limule.UI or {}
local UI = Limule.UI

-- Texte de l'interface : UI.T("home.all_good") -> limule.ui.home.all_good
function UI.T(key, vars)
    return Limule.L("limule.ui." .. key, vars)
end

-- UI.Plural("config.changes", 3) -> limule.ui.config.changes_one / _few / _many selon la langue, avec {n}.
function UI.Plural(key, n, vars)
    return Limule.Plural("limule.ui." .. key, n, vars)
end

function UI.R()
    return UI.S(UI.Radius)
end

-- Boîte arrondie, avec un bord de 1 px si border est donné. Coins lissés (UI.RoundRect) : draw.RoundedBox de GMod
-- donnait, à ces rayons, des coins coupés en biais ou en escalier.
function UI.Box(x, y, w, h, fill, border, r)
    r = r or UI.R()
    if border then
        UI.RoundRect(x, y, w, h, r, border)
        if fill then UI.RoundRect(x + 1, y + 1, w - 2, h - 2, math.max(r - 1, 0), fill) end
    elseif fill then
        UI.RoundRect(x, y, w, h, r, fill)
    end
end

function UI.Rect(x, y, w, h, col)
    surface.SetDrawColor(col.r, col.g, col.b, col.a)
    surface.DrawRect(x, y, w, h)
end

--[[ Pastille ronde centrée sur x, y. Par Limule.Paint : un vrai disque, bord adouci sur un pixel et quart
     (draw.RoundedBox, à 7 px, donnait un octogone). L'opacité du panneau vient de surface.GetAlphaMultiplier,
     qu'un maillage ignorerait sinon. Sans paint, ou s'il plante : l'ancienne boîte arrondie. ]]--
local dotCol, dotFade, dotPair, dotFailed = Color(0, 0, 0), Color(0, 0, 0, 0), {}, false
-- Cercle lissé livré avec la lib (128 px, mipmaps) : bouts des pilules, et disques si paint manque.
local circleMat = Material("limule/circle.png", "smooth mips")
local circleOk = circleMat and not circleMat:IsError()
function UI.Dot(x, y, size, col)
    local s = math.max(size, 2)
    local P = not dotFailed and Limule.Paint
    if P then
        local mul = surface.GetAlphaMultiplier and surface.GetAlphaMultiplier() or 1
        UI.UnGM(dotCol, col)
        dotCol.a = math.Round((col.a or 255) * mul)
        dotFade.r, dotFade.g, dotFade.b = dotCol.r, dotCol.g, dotCol.b
        dotPair[1], dotPair[2] = dotCol, dotFade
        local r = s / 2
        P.startVGUI()
        local ok, err = pcall(P.circles.drawCircle, x, y, r - 0.5, r - 0.5, dotCol, 32)
        if ok then ok, err = pcall(P.circles.drawOutline, x, y, r + 0.75, r + 0.75, dotPair, 1.25, 32) end
        P.endVGUI()
        if ok then return end
        dotFailed = true
        Limule.Log("limule").warn("paint dot failed, back to rounded boxes: %s", tostring(err))
    end
    if circleOk then
        surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
        surface.SetMaterial(circleMat)
        surface.DrawTexturedRect(math.Round(x - s / 2), math.Round(y - s / 2), s, s)
        return
    end
    draw.RoundedBox(math.floor(s / 2), math.Round(x - s / 2), math.Round(y - s / 2), s, s, col)
end

--[[ Pilule (bouts ronds) : les deux moitiés d'une texture de cercle lissée (materials/limule/circle.png,
     128 px, mipmaps) et un rectangle entre elles. draw.RoundedBox, à rayon = moitié de la hauteur, donnait des
     bouts en octogone sous 20 px. Sans la texture : disques de UI.Dot. ]]--
function UI.Pill(x, y, w, h, col)
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    if not circleOk then
        local r = h / 2
        if w <= h then return UI.Dot(x + w / 2, y + r, h, col) end
        UI.Rect(x + math.floor(r), y, w - math.floor(r) * 2, h, col)
        UI.Dot(x + r, y + r, h, col)
        UI.Dot(x + w - r, y + r, h, col)
        return
    end
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    surface.SetMaterial(circleMat)
    if w <= h then
        surface.DrawTexturedRect(x + math.floor((w - h) / 2), y, h, h)
        return
    end
    local capL = math.floor(h / 2)
    local capR = h - capL
    surface.DrawTexturedRectUV(x, y, capL, h, 0, 0, capL / h, 1)
    surface.DrawTexturedRectUV(x + w - capR, y, capR, h, 1 - capR / h, 0, 1, 1)
    draw.NoTexture()
    surface.DrawRect(x + capL, y, w - capL - capR, h)
end

--[[ Rectangle à coins arrondis de rayon r, coins tirés de la même texture que UI.Pill : à h = 2r, c'est exactement
     une pilule. Une pilule qui s'agrandit (notification ouverte) garde ainsi ses bouts ronds sans changer de dessin.
     Remplace draw.RoundedBox dans toute la lib. Sans la texture (contenu pas téléchargé) : draw.RoundedBox. ]]--
function UI.RoundRect(x, y, w, h, r, col)
    return UI.RoundRectEx(x, y, w, h, r, col, true, true, true, true)
end

-- Comme UI.RoundRect, coins choisis (haut gauche, haut droit, bas gauche, bas droit), comme draw.RoundedBoxEx.
function UI.RoundRectEx(x, y, w, h, r, col, tl, tr, bl, br)
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    if w <= 0 or h <= 0 then return end
    r = math.min(math.floor(r), math.floor(h / 2), math.floor(w / 2))
    if not circleOk or r < 1 then return draw.RoundedBoxEx(math.max(r, 0), x, y, w, h, col, tl, tr, bl, br) end
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    surface.SetMaterial(circleMat)
    -- Un quart de la texture par coin : le disque entier ferait 2r de diamètre.
    if tl then surface.DrawTexturedRectUV(x, y, r, r, 0, 0, 0.5, 0.5) end
    if tr then surface.DrawTexturedRectUV(x + w - r, y, r, r, 0.5, 0, 1, 0.5) end
    if bl then surface.DrawTexturedRectUV(x, y + h - r, r, r, 0, 0.5, 0.5, 1) end
    if br then surface.DrawTexturedRectUV(x + w - r, y + h - r, r, r, 0.5, 0.5, 1, 1) end
    draw.NoTexture()
    if not tl then surface.DrawRect(x, y, r, r) end
    if not tr then surface.DrawRect(x + w - r, y, r, r) end
    if not bl then surface.DrawRect(x, y + h - r, r, r) end
    if not br then surface.DrawRect(x + w - r, y + h - r, r, r) end
    surface.DrawRect(x + r, y, w - r * 2, h)
    if h > r * 2 then
        surface.DrawRect(x, y + r, r, h - r * 2)
        surface.DrawRect(x + w - r, y + r, r, h - r * 2)
    end
end

--[[ Masque arrondi : entre UI.MaskBegin et UI.MaskEnd, rien ne se dessine hors du rectangle arrondi donné
     (coordonnées du panneau). Pour les lueurs, qu'une découpe rectangulaire laissait déborder dans les coins.
     Un polygone (pas la texture, dont les coins transparents marqueraient aussi le masque), bord net : à
     réserver à ce qui est déjà doux au bord (lueurs, dégradés). Ne s'imbrique pas. ]]--
local maskPoly = {}
local MASK_SEGS = 8
local function roundPoly(x, y, w, h, r)
    r = math.max(math.min(r, w / 2, h / 2), 0)
    local i = 0
    local function arc(cx, cy, a0)
        for k = 0, MASK_SEGS do
            local a = math.rad(a0 + 90 * k / MASK_SEGS)
            i = i + 1
            local v = maskPoly[i]
            if not v then v = {} maskPoly[i] = v end
            v.x, v.y = cx + math.cos(a) * r, cy + math.sin(a) * r
        end
    end
    -- Sens horaire à l'écran (y vers le bas), comme surface.DrawPoly le veut.
    arc(x + r, y + r, 180)
    arc(x + w - r, y + r, 270)
    arc(x + w - r, y + h - r, 0)
    arc(x + r, y + h - r, 90)
    for k = #maskPoly, i + 1, -1 do maskPoly[k] = nil end
    return maskPoly
end

local maskOn = false
function UI.MaskBegin(x, y, w, h, r)
    maskOn = true
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.OverrideColorWriteEnable(true, false)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(roundPoly(x, y, w, h, r))
    render.OverrideColorWriteEnable(false, false)
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
end

function UI.MaskEnd()
    maskOn = false
    render.SetStencilEnable(false)
end

-- Filet : si un dessin plante entre MaskBegin et MaskEnd, le masque ne survit pas à l'image.
hook.Add("PostRenderVGUI", "Limule.UI.Mask", function()
    if maskOn then UI.MaskEnd() end
end)

-- === Logo (le pingouin, materials/limule/logo.png : disque centré, 256 px) =========
-- La texture est blanche (pingouin noir sur disque blanc) : on la teinte avec l'accent, pour qu'elle suive la couleur
-- choisie par le serveur (UI.SetAccent).

local logoMat = Material("limule/logo.png", "smooth mips")
local logoOk = logoMat and not logoMat:IsError()

--[[ Logo centré sur cx, cy ; w, h (h = w par défaut), ang en degrés (sens horaire), alpha 0-255.
     Sans la texture : l'ancien losange sur un carré vert. ]]--
--[[ Lueur de la lib : celle des bannières (halo des annonces). Dégradé radial de tint, opacité GLOW_A au centre
     (× alpha, 0 à 1), transparent au bord de l'ellipse rx × ry. Par Limule.Paint ; rien sans lui (renvoie false).
     opts.clip : fonction rappelée après le début du maillage (une coupe à remettre, comme UI.HeroClip).
     Tous les écrans passent par elle (crédits, bannières, cartes de l'accueil, bulles) : une seule lueur partout. ]]--
local GLOW_A = 60
local glowFailed = false
local glowIn, glowOut, glowCols = Color(0, 0, 0), Color(0, 0, 0, 0), {}
UI.GLOW_A = GLOW_A
function UI.PaintGlow(cx, cy, rx, ry, tint, alpha, opts)
    local P = Limule.Paint
    alpha = math.min(alpha or 1, 1)
    if not P or glowFailed or alpha <= 0.01 or not tint then return false end
    UI.UnGM(glowIn, tint)
    -- 32 paliers : Paint garde un maillage par couleur, pas un par image d'un fondu.
    glowIn.a = math.Round(GLOW_A * math.Round(alpha * 32) / 32)
    glowOut.r, glowOut.g, glowOut.b, glowOut.a = glowIn.r, glowIn.g, glowIn.b, 0
    glowCols[1], glowCols[2] = glowIn, glowOut
    P.startVGUI()
    if opts and opts.clip then opts.clip() end
    local ok, err = pcall(P.circles.drawCircle, cx, cy, rx, ry or rx, glowCols, 64)
    P.endVGUI()
    if not ok then
        glowFailed = true
        Limule.Log("limule").warn("paint glow failed, no glow: %s", tostring(err))
    end
    return ok
end

function UI.DrawLogo(cx, cy, w, h, ang, alpha)
    h = h or w
    if not logoOk then
        local C = UI.Colors
        local s = math.min(w, h)
        UI.Box(math.Round(cx - s / 2), math.Round(cy - s / 2), s, s, UI.Alpha(C.Accent, alpha or 255))
        UI.DrawIcon("diamond", cx, cy, math.Round(s * 0.55 / UI.S(1)), UI.Alpha(C.OnAccent, alpha or 255), "fill")
        return
    end
    local a = UI.Colors.Accent
    surface.SetDrawColor(a.r, a.g, a.b, alpha or 255)
    surface.SetMaterial(logoMat)
    surface.DrawTexturedRectRotated(cx, cy, w, h, -(ang or 0))
end

--[[ Chargement (S4 de maquettes/limule_spin1.html) : le pingouin fait de petits sauts, écrasé à l'atterrissage.
     Clés : temps (0-1), hauteur du saut (part de la taille), largeur, hauteur. ]]--
local HOP = {
    { 0, 0, 1.08, 0.92 }, { 0.12, 0, 1, 1 }, { 0.5, -0.29, 0.97, 1.03 }, { 0.88, 0, 1, 1 }, { 1, 0, 1.08, 0.92 },
}
local HOP_PERIOD = 0.9

function UI.DrawLoader(cx, cy, size, alpha)
    local t = (RealTime() % HOP_PERIOD) / HOP_PERIOD
    local a, b = HOP[1], HOP[2]
    for i = 1, #HOP - 1 do
        if t >= HOP[i][1] and t <= HOP[i + 1][1] then a, b = HOP[i], HOP[i + 1] break end
    end
    local k = UI.Ease.inOut((t - a[1]) / (b[1] - a[1]))
    local dy = (a[2] + (b[2] - a[2]) * k) * size
    local sx = a[3] + (b[3] - a[3]) * k
    local sy = a[4] + (b[4] - a[4]) * k
    -- Écrasé depuis le bas : les pieds restent au sol.
    local w, h = size * sx, size * sy
    UI.DrawLogo(cx, cy + size / 2 - h / 2 + dy, w, h, 0, alpha)
end

--[[ Icône tournée de ang degrés (sens horaire) autour de son centre. Matrice en coordonnées d'écran :
     le pivot vient de pnl:LocalToScreen. Matrice, vecteur et angle réutilisés (appelé à chaque frame
     par une icône qui tourne) ; cam.PushModelMatrix en garde une copie. ]]--
local rotM, rotV, rotA = Matrix(), Vector(0, 0, 0), Angle(0, 0, 0)
function UI.DrawIconRotated(pnl, name, cx, cy, size, col, style, ang)
    local sx, sy = pnl:LocalToScreen(cx, cy)
    local m = rotM
    m:Identity()
    rotV.x, rotV.y = sx, sy
    m:Translate(rotV)
    rotA.y = ang
    m:Rotate(rotA)
    rotV.x, rotV.y = -sx, -sy
    m:Translate(rotV)
    render.PushFilterMag(TEXFILTER.ANISOTROPIC)
    render.PushFilterMin(TEXFILTER.ANISOTROPIC)
    cam.PushModelMatrix(m, true)
    UI.DrawIcon(name, cx, cy, size, col, style)
    cam.PopModelMatrix()
    render.PopFilterMin()
    render.PopFilterMag()
end

function UI.Text(text, font, x, y, col, ax, ay)
    return draw.SimpleText(text, font, x, y, col, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

function UI.TextSize(text, font)
    surface.SetFont(font)
    return surface.GetTextSize(text)
end

function UI.TextW(text, font)
    surface.SetFont(font)
    return (surface.GetTextSize(text))
end

-- === Couleurs =================================================================

function UI.Lerp(t, a, b)
    return a + (b - a) * t
end

-- Mélange a -> b dans out (une Color à soi, réutilisée) ; renvoie out.
-- Arrondi : GMod tronque les décimales, une couleur qui approche 36 restait à 35 jusqu'à la fin
-- de l'animation puis sautait d'un cran d'un coup.
local round = math.Round
function UI.LerpColor(out, t, a, b)
    out.r = round(a.r + (b.r - a.r) * t)
    out.g = round(a.g + (b.g - a.g) * t)
    out.b = round(a.b + (b.b - a.b) * t)
    out.a = round((a.a or 255) + ((b.a or 255) - (a.a or 255)) * t)
    return out
end

-- Même couleur, opacité multipliée par f (0 à 1), dans out.
function UI.Fade(out, col, f)
    out.r, out.g, out.b = col.r, col.g, col.b
    out.a = (col.a or 255) * f
    return out
end

-- Une couleur de travail par panneau et par nom : pnl:C("bg") ailleurs, ici UI.PC(pnl, "bg").
function UI.PC(pnl, name)
    local cs = pnl._cols
    if not cs then cs = {} pnl._cols = cs end
    local c = cs[name]
    if not c then c = Color(0, 0, 0) cs[name] = c end
    return c
end

--[[ Dégradé horizontal opaque, de c1 (gauche) à c2 (droite).
     Pas de texture ni d'alpha : GMod mélange la transparence en espace linéaire, un dégradé par texture
     (vgui/gradient-*) monte donc trop vite. Ici chaque nuance est une bande de couleur unie : entre deux
     couleurs proches, une quinzaine de rectangles. radiusRight arrondit le bord droit (coins d'une boîte). ]]--
local gradCache, gradCount = {}, 0
local gradEnd = Color(0, 0, 0)

local function gradSegments(w, c1, c2)
    local key = w .. ":" .. math.Round(c1.r) .. "," .. math.Round(c1.g) .. "," .. math.Round(c1.b)
        .. ":" .. math.Round(c2.r) .. "," .. math.Round(c2.g) .. "," .. math.Round(c2.b)
    local segs = gradCache[key]
    if segs then return segs end
    segs = {}
    local last
    for px = 0, w - 1 do
        local t = w > 1 and px / (w - 1) or 0
        local r = math.Round(c1.r + (c2.r - c1.r) * t)
        local g = math.Round(c1.g + (c2.g - c1.g) * t)
        local b = math.Round(c1.b + (c2.b - c1.b) * t)
        local id = r * 65536 + g * 256 + b
        if id ~= last then
            segs[#segs + 1] = { x = px, r = r, g = g, b = b }
            last = id
        end
    end
    for i, s in ipairs(segs) do s.w = (segs[i + 1] and segs[i + 1].x or w) - s.x end
    -- Pendant un fondu de couleur, une clé par frame : on vide de temps en temps.
    gradCount = gradCount + 1
    if gradCount > 300 then gradCache, gradCount = {}, 0 end
    gradCache[key] = segs
    return segs
end

function UI.HGradient(x, y, w, h, c1, c2, radiusRight)
    w, h = math.floor(w), math.floor(h)
    if w <= 0 or h <= 0 then return end
    local segs = gradSegments(w, c1, c2)
    local rr = radiusRight or 0
    local flatW = w - rr * 2
    for _, s in ipairs(segs) do
        local sw = math.min(s.w, flatW - s.x)
        if sw > 0 then
            surface.SetDrawColor(s.r, s.g, s.b, 255)
            surface.DrawRect(x + s.x, y, sw, h)
        end
    end
    if rr > 0 then
        local e = segs[#segs]
        gradEnd.r, gradEnd.g, gradEnd.b = e.r, e.g, e.b
        UI.RoundRectEx(x + w - rr * 2, y, rr * 2, h, rr, gradEnd, false, true, false, true)
    end
end

-- === Anneau ===================================================================

--[[ Anneau de segments segs = { { couleur, nombre }, ... }, dans l'ordre, sens horaire depuis le haut.
     Centre (cx, cy), rayon extérieur r, épaisseur th ; alpha = opacité 0 à 1 (fondu du panneau).
     Par Limule.Paint (lisse, tramé, couleurs de la maquette) ; sinon polygones de surface (bords en escalier).
     Anticrénelage fait main (un maillage n'en a pas) : un liseré d'un pixel et quart de chaque côté, qui passe
     de la couleur au transparent. ]]--
local ringCols, ringFade, ringPair, ringFailed = {}, {}, {}, false
local ringPoly = {}

local function ringArcPoly(cx, cy, r, th, a0, a1, col)
    local steps = math.max(2, math.ceil((a1 - a0) / 6))
    draw.NoTexture()
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    local rad = math.pi / 180
    for i = 0, steps - 1 do
        local t0, t1 = (a0 + (a1 - a0) * i / steps) * rad, (a0 + (a1 - a0) * (i + 1) / steps) * rad
        local ri = r - th
        for k = 1, 4 do ringPoly[k] = ringPoly[k] or {} end
        ringPoly[1].x, ringPoly[1].y = cx + math.cos(t0) * r, cy + math.sin(t0) * r
        ringPoly[2].x, ringPoly[2].y = cx + math.cos(t1) * r, cy + math.sin(t1) * r
        ringPoly[3].x, ringPoly[3].y = cx + math.cos(t1) * ri, cy + math.sin(t1) * ri
        ringPoly[4].x, ringPoly[4].y = cx + math.cos(t0) * ri, cy + math.sin(t0) * ri
        surface.DrawPoly(ringPoly)
    end
end

function UI.Ring(cx, cy, r, th, segs, alpha)
    local total = 0
    for _, sg in ipairs(segs) do total = total + sg[2] end
    if total <= 0 then return end
    alpha = alpha or 1
    local P = not ringFailed and Limule.Paint
    local a0 = -90
    if P then P.startVGUI() end
    for i, sg in ipairs(segs) do
        if sg[2] > 0 then
            local a1 = a0 + 360 * sg[2] / total
            local col = ringCols[i]
            if not col then col = Color(0, 0, 0) ringCols[i] = col end
            if P then
                UI.UnGM(col, sg[1])
                col.a = math.Round(255 * alpha)
                local fade = ringFade[i]
                if not fade then fade = Color(0, 0, 0, 0) ringFade[i] = fade end
                fade.r, fade.g, fade.b = col.r, col.g, col.b
                local verts = math.max(4, math.ceil(128 * (a1 - a0) / 360))
                local f = UI.S(1) + 0.25
                local ok, err = pcall(P.circles.drawOutline, cx, cy, r - f, r - f, col, th - f * 2, verts, a0, a1)
                if ok then
                    -- Liseré extérieur (couleur -> transparent vers le dehors), puis intérieur (transparent -> couleur).
                    ringPair[1], ringPair[2] = col, fade
                    ok, err = pcall(P.circles.drawOutline, cx, cy, r, r, ringPair, f, verts, a0, a1)
                end
                if ok then
                    ringPair[1], ringPair[2] = fade, col
                    ok, err = pcall(P.circles.drawOutline, cx, cy, r - th + f, r - th + f, ringPair, f, verts, a0, a1)
                end
                if not ok then
                    ringFailed = true
                    Limule.Log("limule").warn("paint ring failed, back to polygons: %s", tostring(err))
                end
            else
                col.r, col.g, col.b, col.a = sg[1].r, sg[1].g, sg[1].b, math.Round(255 * alpha)
                ringArcPoly(cx, cy, r, th, a0, a1, col)
            end
            a0 = a1
        end
    end
    if P then P.endVGUI() end
end

--[[ Liseré arrondi, intérieur laissé tel quel : rectangle x, y, w, h de rayon r, épaisseur t, couleur col. Pour
     cerner une photo ou un dessin déjà fait (carte survolée, choisie). Des bandes droites sous UI.MaskBegin
     laissaient un trou à chaque coin : l'arrondi passe à l'intérieur du coin carré des bandes dès que t < 0,3 r.
     Côtés en rectangles, coins en quarts d'anneau (polygones, bord net comme celui du masque), sans recouvrement :
     une couleur transparente reste égale partout. Un liseré plus épais que le rayon est ramené au rayon. ]]--
function UI.RoundOutline(x, y, w, h, r, t, col)
    x, y, w, h = math.Round(x), math.Round(y), math.Round(w), math.Round(h)
    if w <= 0 or h <= 0 then return end
    r = math.max(math.min(math.floor(r), math.floor(w / 2), math.floor(h / 2)), 0)
    t = math.min(math.Round(t), math.floor(w / 2), math.floor(h / 2))
    if r >= 1 then t = math.min(t, r) end
    if t <= 0 then return end
    local side = math.max(r, t)
    draw.NoTexture()
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    surface.DrawRect(x + r, y, w - r * 2, t)
    surface.DrawRect(x + r, y + h - t, w - r * 2, t)
    surface.DrawRect(x, y + side, t, h - side * 2)
    surface.DrawRect(x + w - t, y + side, t, h - side * 2)
    if r < 1 then return end
    ringArcPoly(x + r, y + r, r, t, 180, 270, col)
    ringArcPoly(x + w - r, y + r, r, t, 270, 360, col)
    ringArcPoly(x + w - r, y + h - r, r, t, 0, 90, col)
    ringArcPoly(x + r, y + h - r, r, t, 90, 180, col)
end

-- === Texte coupé / replié (mis en cache) ======================================

local ellipsisCache, wrapCache = {}, {}
local cacheSize = 0

local function flushIfBig()
    cacheSize = cacheSize + 1
    if cacheSize > 4000 then ellipsisCache, wrapCache, cacheSize = {}, {}, 0 end
end

-- Texte qui tient dans maxW (écran), avec « … » si coupé.
function UI.Ellipsis(text, font, maxW)
    text = tostring(text or "")
    local byFont = ellipsisCache[font]
    if not byFont then byFont = {} ellipsisCache[font] = byFont end
    local key = maxW .. "\1" .. text
    local hit = byFont[key]
    if hit then return hit end

    surface.SetFont(font)
    local out = text
    if surface.GetTextSize(text) > maxW then
        local len = Limule.String.Len(text)
        local lo, hi = 0, len
        while lo < hi do
            local mid = math.ceil((lo + hi) / 2)
            if surface.GetTextSize(Limule.String.Truncate(text, mid) .. "…") <= maxW then lo = mid else hi = mid - 1 end
        end
        out = lo > 0 and (Limule.String.Truncate(text, lo) .. "…") or ""
    end
    byFont[key] = out
    flushIfBig()
    return out
end

--[[ Info-bulle d'une zone dessinée : pendant son Paint, un panneau déclare qu'au survol de ce rectangle
     (coordonnées du panneau) la bulle montre text. Sert aux textes coupés ; valable tant qu'on le redessine. ]]--
function UI.TipZone(pnl, x, y, w, h, text)
    if not IsValid(pnl) then return end
    local frame = FrameNumber()
    if pnl._tipFrame ~= frame then
        pnl._tipFrame = frame
        pnl._tipZones = {}
    end
    local z = pnl._tipZones
    z[#z + 1] = { x = x, y = y, w = w, h = h, text = text }
end

-- draw.SimpleText d'un texte coupé à maxW ; s'il a fallu le couper, le texte complet passe en info-bulle.
function UI.DrawFit(pnl, text, font, x, y, maxW, col, ax, ay)
    text = tostring(text or "")
    ax, ay = ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP
    local shown = UI.Ellipsis(text, font, maxW)
    local w, h = draw.SimpleText(shown, font, x, y, col, ax, ay)
    if shown ~= text then
        local zx = ax == TEXT_ALIGN_CENTER and x - w / 2 or ax == TEXT_ALIGN_RIGHT and x - w or x
        local zy = ay == TEXT_ALIGN_CENTER and y - h / 2 or ay == TEXT_ALIGN_BOTTOM and y - h or y
        UI.TipZone(pnl, zx, zy, w, h, text)
    end
    return w, h
end

-- UI.TextMid (centré verticalement sur cy) avec la même règle.
function UI.TextMidFit(pnl, text, font, x, cy, maxW, col, ax)
    return UI.DrawFit(pnl, text, font, x, UI.TextCY(font, cy), maxW, col, ax, TEXT_ALIGN_TOP)
end

-- Lignes qui tiennent dans maxW ; les \n sont respectés.
function UI.Wrap(text, font, maxW)
    text = tostring(text or "")
    local byFont = wrapCache[font]
    if not byFont then byFont = {} wrapCache[font] = byFont end
    local key = maxW .. "\1" .. text
    local hit = byFont[key]
    if hit then return hit end

    surface.SetFont(font)
    local lines = {}
    for para in string.gmatch(text .. "\n", "(.-)\n") do
        local line = ""
        for word in string.gmatch(para, "%S+") do
            local try = line == "" and word or line .. " " .. word
            if line ~= "" and surface.GetTextSize(try) > maxW then
                lines[#lines + 1] = line
                line = word
            else
                line = try
            end
        end
        lines[#lines + 1] = line
    end
    byFont[key] = lines
    flushIfBig()
    return lines
end

local lineHCache = {}

function UI.LineH(font)
    local h = lineHCache[font]
    if h then return h end
    surface.SetFont(font)
    h = select(2, surface.GetTextSize("Ag"))
    lineHCache[font] = h
    return h
end

--[[ Manrope pose le texte bas dans sa ligne (ligne de base à 78 %) : centré avec TEXT_ALIGN_CENTER,
     un libellé en minuscules sort ~2 px trop bas dans une pastille (mesuré le 24/09 sur « players »).
     UI.TextCY donne le haut de ligne (TEXT_ALIGN_TOP) qui le centre à l'œil sur cy : remonté de 6 %,
     les capitales tombent pile et les minuscules à moins d'un pixel. ]]--
function UI.TextCY(font, cy)
    local h = UI.LineH(font)
    return math.Round(cy - h / 2 - h * 0.06)
end

-- Opacité réelle d'un panneau (la sienne fois celle de ses parents), 0 à 1. Pour les maillages de Limule.Paint,
-- qui ignorent le fondu des panneaux (fermeture du menu, changement de page).
function UI.PanelAlpha(pnl)
    local a = 1
    while IsValid(pnl) do
        a = a * (pnl:GetAlpha() or 255) / 255
        pnl = pnl:GetParent()
    end
    return a
end

-- Libellé centré à l'œil sur cy, pour du texte dans une boîte (bouton, pastille, onglet).
function UI.TextMid(text, font, x, cy, col, ax)
    return draw.SimpleText(text, font, x, UI.TextCY(font, cy), col, ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

--[[ Flou du jeu derrière un panneau (pp/blurscreen de GMod, en trois passes), à appeler au début de son Paint.
     amount : force du flou (4 par défaut). Ne dessine que le flou : le voile par-dessus est au panneau.
       pnl.Paint = function(s, w, h) UI.DrawBlur(s, 4) UI.Rect(0, 0, w, h, UI.Alpha(UI.Colors.Bg, 150)) end ]]--
local blurMat = Material("pp/blurscreen")
function UI.DrawBlur(pnl, amount)
    amount = amount or 4
    local sx, sy = pnl:LocalToScreen(0, 0)
    surface.SetMaterial(blurMat)
    surface.SetDrawColor(255, 255, 255, 255)
    for i = 1, 3 do
        blurMat:SetFloat("$blur", amount * i / 3)
        blurMat:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(-sx, -sy, ScrW(), ScrH())
    end
    draw.NoTexture()
end

-- Heure (aujourd'hui) ou date courte.
function UI.When(at)
    at = tonumber(at) or 0
    if os.date("%Y%m%d", at) == os.date("%Y%m%d") then return os.date("%H:%M", at) end
    return os.date("%d/%m %H:%M", at)
end

hook.Add("Limule.UI.ScaleChanged", "Limule.UI.Draw", function()
    ellipsisCache, wrapCache, cacheSize = {}, {}, 0
    lineHCache = {}
end)

