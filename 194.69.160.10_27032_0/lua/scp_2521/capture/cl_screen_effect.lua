-- oink.industries
-- lua source: lua/scp_2521/capture/cl_screen_effect.lua
-- Effet d'écran de la victime : l'image s'assombrit et des appendices noirs rampent depuis les bords jusqu'au noir complet.
-- Toutes les dimensions sont des fractions de ScrW() / ScrH(), recalculées à chaque image (responsive).
SCP_2521 = SCP_2521 or {}

local cfg = SCP_2521.Config.Screen
local NW_START = SCP_2521.Capture.NW_START
local HUD_ALWAYS_DRAWN = "CHudGMod" -- conservé : c'est lui qui appelle HUDPaint
local GRADIENT_TOP = Material("vgui/gradient_down")
local GRADIENT_BOTTOM = Material("vgui/gradient_up")
local GRADIENT_LEFT = Material("vgui/gradient-l")
local GRADIENT_RIGHT = Material("vgui/gradient-r")

local captureStart -- CurTime() du début de l'enlèvement du joueur local, nil sinon
local recoverStart -- CurTime() du début du retour à l'image normale, nil sinon
local recoverFrom = 0 -- couverture au moment où le retour a commencé
local recoverHold = 0 -- secondes de maintien de recoverFrom avant le fondu de retour

local colorModify = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

-- Paramètres fixes de chaque appendice, tirés une fois au chargement.
local tendrils = {}
for i = 1, cfg.TendrilCount do
    tendrils[i] = {
        edge = (i - 1) % 4,               -- 0 haut, 1 droite, 2 bas, 3 gauche
        along = math.Rand(0.1, 0.9),      -- position le long du bord
        width = math.Rand(cfg.TendrilMinWidth, cfg.TendrilMaxWidth),
        reach = math.Rand(0.95, 1.3),     -- longueur relative à la distance jusqu'au centre
        angle = math.Rand(-0.35, 0.35),   -- déviation par rapport au centre, en radians
        speed = math.Rand(2, 4),
        phase = math.Rand(0, math.pi * 2),
    }
end

-- Quadrilatère réutilisé pour dessiner chaque tronçon d'appendice (aucune allocation par image).
local quad = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

--- Calcule la couverture actuelle de l'écran, pendant l'enlèvement ou pendant le retour à l'image normale.
-- @param now number : CurTime() courant
-- @return number : couverture entre 0 et 1
local function ComputeCoverage(now)
    if captureStart then return SCP_2521.Capture.GetScreenCoverage(now - captureStart) end
    if not recoverStart then return 0 end

    local elapsed = math.max(now - recoverStart - recoverHold, 0)
    return math.max(recoverFrom * (1 - elapsed / cfg.RecoverDuration), 0)
end

--- Retourne le point de départ d'un appendice, reculé hors de l'écran derrière son bord.
-- Le recul dépasse la demi-largeur maximale : la base n'est jamais visible, quel que soit l'angle.
-- @param tendril table : paramètres de l'appendice
-- @param w number : largeur de l'écran
-- @param h number : hauteur de l'écran
-- @return number, number : coordonnées x, y en pixels
local function EdgePoint(tendril, w, h)
    local back = h * cfg.TendrilBackOffset
    if tendril.edge == 0 then return w * tendril.along, -back end
    if tendril.edge == 1 then return w + back, h * tendril.along end
    if tendril.edge == 2 then return w * tendril.along, h + back end

    return -back, h * tendril.along
end

--- Dessine un tronçon d'appendice entre deux points de sa colonne, avec leurs demi-largeurs.
-- Sommets dans le sens horaire (exigé par surface.DrawPoly), perpendiculaire (px, py) commune au tronçon.
-- @param x1 number @param y1 number @param hw1 number : premier point et demi-largeur
-- @param x2 number @param y2 number @param hw2 number : second point et demi-largeur
-- @param px number @param py number : perpendiculaire unitaire à l'axe de l'appendice
-- @return nil
local function DrawSegment(x1, y1, hw1, x2, y2, hw2, px, py)
    quad[1].x, quad[1].y = x1 - px * hw1, y1 - py * hw1
    quad[2].x, quad[2].y = x2 - px * hw2, y2 - py * hw2
    quad[3].x, quad[3].y = x2 + px * hw2, y2 + py * hw2
    quad[4].x, quad[4].y = x1 + px * hw1, y1 + py * hw1
    surface.DrawPoly(quad)
end

--- Dessine un appendice qui rampe du bord de l'écran vers le centre.
-- @param tendril table : paramètres de l'appendice
-- @param coverage number : couverture entre 0 et 1
-- @param w number : largeur de l'écran
-- @param h number : hauteur de l'écran
-- @param now number : CurTime() courant
-- @return nil
local function DrawTendril(tendril, coverage, w, h, now)
    local ox, oy = EdgePoint(tendril, w, h)
    local dx, dy = w * 0.5 - ox, h * 0.5 - oy
    local angle = math.atan2(dy, dx) + tendril.angle
    local ax, ay = math.cos(angle), math.sin(angle)
    local px, py = -ay, ax
    local length = math.sqrt(dx * dx + dy * dy) * tendril.reach * math.ease.OutQuad(coverage)
    local baseHalf = h * tendril.width * 0.5 * (0.5 + 0.5 * coverage)
    local wobble = h * cfg.TendrilWobble

    local prevX, prevY, prevHalf = ox, oy, baseHalf
    for k = 1, cfg.TendrilSegments do
        local f = k / cfg.TendrilSegments
        local offset = math.sin(now * tendril.speed + tendril.phase + f * 7) * wobble * f
        local x = ox + ax * length * f + px * offset
        local y = oy + ay * length * f + py * offset
        local half = baseHalf * (1 - f) ^ 0.8

        DrawSegment(prevX, prevY, prevHalf, x, y, half, px, py)
        prevX, prevY, prevHalf = x, y, half
    end
end

--- Dessine l'assombrissement global et la vignette qui se resserre.
-- @param coverage number : couverture entre 0 et 1
-- @param w number : largeur de l'écran
-- @param h number : hauteur de l'écran
-- @return nil
local function DrawDarkness(coverage, w, h)
    surface.SetDrawColor(0, 0, 0, 255 * coverage * coverage)
    surface.DrawRect(0, 0, w, h)

    local bandH, bandW = h * 0.45 * coverage, w * 0.45 * coverage
    surface.SetDrawColor(0, 0, 0, 255 * coverage)
    surface.SetMaterial(GRADIENT_TOP)
    surface.DrawTexturedRect(0, 0, w, bandH)
    surface.SetMaterial(GRADIENT_BOTTOM)
    surface.DrawTexturedRect(0, h - bandH, w, bandH)
    surface.SetMaterial(GRADIENT_LEFT)
    surface.DrawTexturedRect(0, 0, bandW, h)
    surface.SetMaterial(GRADIENT_RIGHT)
    surface.DrawTexturedRect(w - bandW, 0, bandW, h)
end

hook.Add("EntityNetworkedVarChanged", "scp_2521_screen_track", function(ent, name, oldValue, newValue)
    if name ~= NW_START or ent ~= LocalPlayer() then return end

    local now = CurTime()
    if isnumber(newValue) and newValue > 0 then
        captureStart, recoverStart = newValue, nil
    elseif captureStart then
        recoverFrom = ComputeCoverage(now)
        recoverHold = recoverFrom >= 0.99 and cfg.BlackHoldDuration or 0
        captureStart, recoverStart = nil, now
    end
end)

hook.Add("RenderScreenspaceEffects", "scp_2521_screen_desaturate", function()
    local coverage = ComputeCoverage(CurTime())
    if coverage <= 0 then return end

    colorModify["$pp_colour_colour"] = 1 - coverage
    colorModify["$pp_colour_brightness"] = -0.2 * coverage
    DrawColorModify(colorModify)
end)

hook.Add("PostDrawHUD", "scp_2521_screen_tendrils", function()
    local now = CurTime()
    local coverage = ComputeCoverage(now)
    if coverage <= 0 then
        recoverStart = nil
        return
    end

    local w, h = ScrW(), ScrH()
    cam.Start2D()
        DrawDarkness(coverage, w, h)
        -- Pendant le retour à l'image normale, seul l'assombrissement s'estompe : aucun appendice.
        if captureStart then
            draw.NoTexture()
            surface.SetDrawColor(0, 0, 0, 255)
            for _, tendril in ipairs(tendrils) do DrawTendril(tendril, coverage, w, h, now) end
        end
    cam.End2D()
end)

hook.Add("HUDShouldDraw", "scp_2521_screen_hide_hud", function(name)
    if name ~= HUD_ALWAYS_DRAWN and ComputeCoverage(CurTime()) > 0 then return false end
end)

