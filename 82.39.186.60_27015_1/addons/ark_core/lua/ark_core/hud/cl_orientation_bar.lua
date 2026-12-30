-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/hud/cl_orientation_bar.lua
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

surface.CreateFont("ARK_Compass_Cardinal", {
    font = "Acme",
    size = 22,
    weight = 700,
    antialias = true,
})

surface.CreateFont("ARK_Compass_Inter", {
    font = "Acme",
    size = 15,
    weight = 500,
    antialias = true,
})

surface.CreateFont("ARK_Compass_Coords", {
    font = "Acme",
    size = 12,
    weight = 400,
    antialias = true,
})

local CFG = {
    BAR_HEIGHT   = 30,
    WIDTH_RATIO  = 0.3,
    TOP_MARGIN   = 20,
    ANGLE_RANGE  = 120,

    COLORS = {
        tick       = Color(255, 255, 255, 120),
        cardinal   = Color(255, 255, 255, 255),
        inter      = Color(200, 200, 200, 180),
        coords     = Color(200, 200, 200, 140),
    }
}

local CARDINALS = {
    [0]   = {name = "N",  main = true},
    [45]  = {name = "NW", main = false},
    [90]  = {name = "W",  main = true},
    [135] = {name = "SW", main = false},
    [180] = {name = "S",  main = true},
    [225] = {name = "SE", main = false},
    [270] = {name = "E",  main = true},
    [315] = {name = "NE", main = false},
}

local function NormalizeAngle(a)
    a = a % 360
    if a < 0 then a = a + 360 end
    return a
end

-- Constantes hoistees + cache des labels de degres : la boussole est visible
-- 100% du temps, avant elle allouait 1 table + ~6 Color + 3 string.format
-- par frame. Cache borne (~361 entrees).
local OUTLINE_CARD  = Color(0, 0, 0, 150)
local OUTLINE_COORD = Color(0, 0, 0, 100)
local DEG_OFFSETS   = { -CFG.ANGLE_RANGE / 2, 0, CFG.ANGLE_RANGE / 2 }
local degText = {}

-- 09/12 (FPS) : draw.SimpleTextOutlined a contour 1 = 10 draw.SimpleText, donc
-- 10 SetFont + 10 GetTextSize + 10 tostring par libelle, ~5 libelles par image.
-- Meme dessin ici : 9 passes de contour puis le texte, aux memes pixels
-- (ceil(x - w/2 + d) = ceil(x - w/2) + d pour d entier), taille lue une fois
-- par texte et gardee. Coupe-circuit serveur : ark_hud_boussole_rapide 0.
local SetFont, GetTextSize = surface.SetFont, surface.GetTextSize
local SetTextPos, SetTextColor, DrawText = surface.SetTextPos, surface.SetTextColor, surface.DrawText
local ceil = math.ceil
local tailleW, tailleH = {}, {}
local cvRapide

local function TexteContour(txt, font, x, y, col, basEnBas, ocol)
    SetFont(font)
    local tw, th = tailleW[font], tailleH[font]
    if not tw then tw, th = {}, {} tailleW[font], tailleH[font] = tw, th end
    local w = tw[txt]
    local h
    if w then
        h = th[txt]
    else
        w, h = GetTextSize(txt)
        tw[txt], th[txt] = w, h
    end
    local cx = ceil(x - w / 2)
    local cy = ceil(basEnBas and (y - h) or y)
    SetTextColor(ocol.r, ocol.g, ocol.b, ocol.a)
    for dx = -1, 1 do
        for dy = -1, 1 do
            SetTextPos(cx + dx, cy + dy)
            DrawText(txt)
        end
    end
    SetTextColor(col.r, col.g, col.b, col.a)
    SetTextPos(cx, cy)
    DrawText(txt)
end

hook.Add("OnScreenSizeChanged", "ARK_OrientationBar_Tailles", function()
    tailleW, tailleH = {}, {}
end)

local function DrawOrientationBar()
    if _G.ARK_CINEMA_ACTIVE then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    local scrW = ScrW()
    local barW = math.floor(scrW * CFG.WIDTH_RATIO)
    local barH = CFG.BAR_HEIGHT
    local barX = (scrW - barW) / 2
    local barY = CFG.TOP_MARGIN
    local halfRange = CFG.ANGLE_RANGE / 2

    local playerAngle = NormalizeAngle(ply:EyeAngles().y)

    cvRapide = cvRapide or GetConVar("ark_hud_boussole_rapide")
    local rapide = cvRapide == nil or cvRapide:GetBool()

    surface.SetDrawColor(255, 255, 255, 40)
    surface.DrawRect(barX, barY + barH / 2, barW, 1)

    for azimuth = 0, 315, 45 do
        local diff = azimuth - playerAngle
        while diff > 180 do diff = diff - 360 end
        while diff < -180 do diff = diff + 360 end

        if math.abs(diff) <= halfRange then
            local progress = (diff + halfRange) / CFG.ANGLE_RANGE
            local tickX = barX + progress * barW

            local card = CARDINALS[azimuth]
            if card then

                local tickH = card.main and 10 or 7
                surface.SetDrawColor(card.main and CFG.COLORS.cardinal or CFG.COLORS.tick)
                surface.DrawRect(tickX - 1, barY + (barH / 2) - (tickH / 2), 2, tickH)

                local col = card.main and CFG.COLORS.cardinal or CFG.COLORS.inter
                local font = card.main and "ARK_Compass_Cardinal" or "ARK_Compass_Inter"
                if rapide then
                    TexteContour(card.name, font, tickX, barY + barH - 2, col, true, OUTLINE_CARD)
                else
                draw.SimpleTextOutlined(
                    card.name, font,
                    tickX, barY + barH - 2,
                    col,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM,
                    1, OUTLINE_CARD
                )
                end
            end
        end
    end

    for i = 0, 7 do
        local azimuth = 22.5 + i * 45
        local diff = azimuth - playerAngle
        while diff > 180 do diff = diff - 360 end
        while diff < -180 do diff = diff + 360 end

        if math.abs(diff) <= halfRange then
            local progress = (diff + halfRange) / CFG.ANGLE_RANGE
            local tickX = barX + progress * barW

            surface.SetDrawColor(CFG.COLORS.tick)
            surface.DrawRect(tickX, barY + (barH / 2) - 2, 1, 4)
        end
    end

    for _, offset in ipairs(DEG_OFFSETS) do
        local deg = NormalizeAngle(playerAngle + offset)
        local progress = (offset + halfRange) / CFG.ANGLE_RANGE
        local degX = barX + progress * barW

        -- label memoise sur la cle arrondie (coincide avec %.0f)
        local key = math.floor(deg + 0.5)
        if key >= 360 then key = key - 360 end
        local s = degText[key]
        if not s then s = key .. "°" degText[key] = s end

        if rapide then
            TexteContour(s, "ARK_Compass_Coords", degX, barY + 2, CFG.COLORS.coords, false, OUTLINE_COORD)
        else
        draw.SimpleTextOutlined(
            s, "ARK_Compass_Coords",
            degX, barY + 2,
            CFG.COLORS.coords,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP,
            1, OUTLINE_COORD
        )
        end
    end
end

hook.Add("HUDPaint", "ARK_OrientationBar_Draw", DrawOrientationBar)

