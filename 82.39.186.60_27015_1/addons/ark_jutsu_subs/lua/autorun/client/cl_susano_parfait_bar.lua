-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_susano_parfait_bar.lua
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

--
-- Barre de vie du Susanoo Parfait, au-dessus du colosse.
--
-- Dessinée en 2D après projection du point monde (ToScreen) plutôt qu'en
-- 3D2D : la plaque fait ainsi toujours face à la caméra et garde la même
-- taille de trait quel que soit l'angle, comme dans un jeu. Un panneau 3D2D
-- se serait aplati de profil et aurait crénelé de loin.
--
-- Visible de TOUS, porteur compris : c'est une information de combat, pas un
-- HUD personnel.

if not CLIENT then return end

-- Toute la plaque est mise à l'échelle de la hauteur d'écran. En pixels
-- fixes elle paraissait minuscule au-delà du 1080p, et les polices basses
-- définitions donnaient ce rendu crénelé.
local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end

surface.CreateFont("ArkSPBar_Name", {
    font = "Roboto Bold", size = S(30), weight = 800, extended = true,
    outline = true, antialias = true,
})
surface.CreateFont("ArkSPBar_Num", {
    font = "Roboto Bold", size = S(21), weight = 700, extended = true,
    outline = true, antialias = true,
})

local MAT_ICON = Material("ark_sub/ark_susanoparfait.png", "smooth")

local COL_TRACK  = Color(24, 18, 30, 230)
local COL_EDGE   = Color(12, 8, 16, 245)
local COL_FILL   = Color(226, 74, 210)
local COL_SHINE  = Color(255, 168, 245, 120)
local COL_NAME   = Color(255, 255, 255)
local COL_ICONBG = Color(40, 24, 46, 245)

local PLATE_W  = S(330)
local BAR_H    = S(22)
local ICON_R   = S(27)
local MAX_DIST = 4200   -- au-delà, la plaque n'apporte plus rien

-- Les porteurs sont relevés à 5 Hz : chercher les entités à chaque image du
-- HUD serait un scan complet par frame pour une plaque qui bouge à peine.
local carriers = {}

timer.Create("ArkSPBar_Scan", 0.2, 0, function()
    carriers = {}
    for _, e in ipairs(ents.FindByClass("ark_susano_parfait")) do
        if IsValid(e) then
            local o = e:GetOwner()
            if IsValid(o) and o:IsPlayer() and o:GetNWBool("Ark_SusanoParfait_Active", false) then
                carriers[#carriers + 1] = { ent = e, ply = o }
            end
        end
    end
end)

-- Hauteur de la plaque : au-dessus de la tête du colosse, donc dérivée de
-- son échelle. Elle suit toute seule si on change ark_susano_parfait_scale.
local function PlateHeight()
    local cv = GetConVar("ark_susano_parfait_scale")
    return 520 * (cv and cv:GetFloat() or 1.6) * 1.16
end

local function DrawPlate(x, y, frac, cur, max, alpha)
    local w, h = PLATE_W, BAR_H
    local gap = S(9)
    local bx = x - w * 0.5 + ICON_R * 2 + gap
    local bw = w - ICON_R * 2 - gap

    -- Nom, posé au-dessus de la barre.
    draw.SimpleText("Susanoo", "ArkSPBar_Name", bx, y - S(18),
        ColorAlpha(COL_NAME, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    -- Piste : un liseré sombre puis le fond, ce qui détache la barre du
    -- décor quelle que soit la couleur derrière.
    draw.RoundedBox(h * 0.5 + S(3), bx - S(3), y - S(3), bw + S(6), h + S(6), ColorAlpha(COL_EDGE, alpha))
    draw.RoundedBox(h * 0.5, bx, y, bw, h, ColorAlpha(COL_TRACK, alpha))

    -- Remplissage. En dessous d'une certaine largeur les coins arrondis
    -- mangent tout le rectangle : on passe au carré pour que le dernier
    -- souffle de vie reste lisible.
    local fw = math.floor(bw * math.Clamp(frac, 0, 1))
    if fw > 2 then
        local r = fw > h and h * 0.5 or 0
        draw.RoundedBox(r, bx, y, fw, h, ColorAlpha(COL_FILL, alpha))
        -- Reflet haut : c'est lui qui donne le rendu « jeu » plutôt qu'un
        -- aplat de couleur.
        draw.RoundedBox(r, bx, y + S(3), fw, math.max(S(3), h * 0.32), ColorAlpha(COL_SHINE, alpha * 0.55))
    end

    draw.SimpleText(cur .. "/" .. max, "ArkSPBar_Num", bx + bw - S(7), y + h * 0.5 + 1,
        ColorAlpha(COL_NAME, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    -- Médaillon rond à gauche, avec l'icône de la technique dedans.
    local cx, cy = x - w * 0.5 + ICON_R, y + h * 0.5
    draw.RoundedBox(ICON_R + S(3), cx - ICON_R - S(3), cy - ICON_R - S(3),
        (ICON_R + S(3)) * 2, (ICON_R + S(3)) * 2, ColorAlpha(COL_EDGE, alpha))
    draw.RoundedBox(ICON_R, cx - ICON_R, cy - ICON_R, ICON_R * 2, ICON_R * 2,
        ColorAlpha(COL_ICONBG, alpha))

    if MAT_ICON and not MAT_ICON:IsError() then
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(MAT_ICON)
        local s = ICON_R * 1.55
        surface.DrawTexturedRect(cx - s * 0.5, cy - s * 0.5, s, s)
    end
end

hook.Add("HUDPaint", "ArkSPBar_Draw", function()
    if #carriers == 0 then return end

    local eye = EyePos()
    local up = PlateHeight()

    for i = 1, #carriers do
        local c = carriers[i]
        local ent, ply = c.ent, c.ply
        if IsValid(ent) and IsValid(ply) then
            local pos = ent:GetPos() + Vector(0, 0, up)
            local d = eye:Distance(pos)

            if d <= MAX_DIST then
                local scr = pos:ToScreen()
                if scr.visible then
                    local max = ply:GetNWInt("Ark_SusanoParfait_HPMax", 0)
                    if max > 0 then
                        local cur = math.max(0, ply:GetNWInt("Ark_SusanoParfait_HP", 0))

                        -- S'efface sur le dernier quart de la portée au lieu
                        -- de disparaître d'un coup.
                        local a = 255
                        if d > MAX_DIST * 0.75 then
                            a = 255 * (1 - (d - MAX_DIST * 0.75) / (MAX_DIST * 0.25))
                        end

                        DrawPlate(scr.x, scr.y, cur / max, cur, max, math.Clamp(a, 0, 255))
                    end
                end
            end
        end
    end
end)

