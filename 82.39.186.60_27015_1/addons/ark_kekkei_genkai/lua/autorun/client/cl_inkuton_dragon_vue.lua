-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/client/cl_inkuton_dragon_vue.lua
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

-- ============================================================================
--  INKUTON — LA VUE DE CELUI QU'ON EMPORTE
--
--  LA VICTIME VOYAIT N'IMPORTE QUOI, ET IL Y AVAIT UNE RAISON PRÉCISE.
--
--  Elle est `SetParent` sur le dragon, `SetNoDraw(true)`, en collision de
--  véhicule : sa POSITION suit donc le dragon au pixel près. Mais ses ANGLES DE
--  VUE restent les siens — le parentage ne les touche pas. Résultat : elle
--  voyait le monde défiler depuis un point qui bouge, avec une orientation qui
--  ne bouge pas, et le dragon lui apparaissait figé de travers alors qu'il
--  virait. C'est le décalage qu'elle décrivait.
--
--  On lui donne DONC LA MÊME VUE QU'AU PILOTE : le mode caméra « dragon » du
--  cœur (ark_core/cam/cl_ark_camera.lua:836) place l'œil six cents unités
--  derrière la monture, cent vingt au-dessus, orienté comme elle. On refait ce
--  cadrage depuis le dragon lui-même. Elle voit ce que voit celui qui la porte
--  — le vol se lit, le virage se lit, et on comprend enfin où on est emmené.
--
--  POURQUOI PAS `ArkCameraMode` = « dragon » SUR LA VICTIME. C'est une valeur
--  UNIQUE que douze systèmes se disputent (transformations, cinématiques,
--  susano) : la poser sur un joueur qu'on ne contrôle pas, c'est écraser l'état
--  d'un autre système et le lui rendre faux à la sortie. On lit l'ENTITÉ, qui
--  n'appartient qu'à cette technique.
-- ============================================================================

if not CLIENT then return end

-- Le même cadrage que le mode « dragon » du cœur, pour que la victime et le
-- pilote voient la scène sous le même angle.
local RECUL  = 600
local HAUTEUR = 120

-- Réécrits, jamais recréés : `CalcView` tourne à chaque image (OPTIMISATION.md).
local ORIG = Vector(0, 0, 0)
local ANG  = Angle(0, 0, 0)

--- Le PILOTE, pas le dragon. On remonte la chaîne : la victime est parentée au
--- dragon, et le dragon est parenté à son pilote (inkuton_oiseaux.lua:121).
---
--- ET C'EST TOUTE LA CORRECTION. La première version prenait l'orientation du
--- DRAGON — or il est posé en `SetLocalAngles(angle_zero)` sur le joueur : ses
--- angles monde sont donc ceux du MODÈLE du pilote, dont le tangage vaut
--- toujours zéro et dont le lacet traîne derrière le regard. La victime voyait
--- donc une monture qui ne piquait jamais et qui virait en retard : « l'angle
--- n'est pas visible ».
---
--- Le pilote, lui, a une caméra bâtie sur ses ANGLES DE VUE (mode « dragon »,
--- ark_core/cam/cl_ark_camera.lua:836). On prend la même source, et les deux
--- voient enfin la même scène.
local function Pilote(lp)
    local dragon = lp:GetParent()
    if not IsValid(dragon) then return nil, nil end

    local pilote = dragon:GetParent()
    if not IsValid(pilote) or not pilote:IsPlayer() then return nil, dragon end

    return pilote, dragon
end

hook.Add("CalcView", "ARK_Inkuton_VueVictime", function(ply, pos, angles, fov)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_InkutonGrabbed", false) then return end

    local pilote, dragon = Pilote(ply)
    if not dragon then return end

    -- LES YEUX DU PILOTE FONT FOI. Le lacet ET le tangage : c'est lui qui
    -- pique, monte et vire, et c'est ce mouvement-là qu'il faut voir.
    ANG:Set(IsValid(pilote) and pilote:EyeAngles() or dragon:GetAngles())
    ANG.r = 0

    ORIG:Set(dragon:GetPos())
    local f, u = ANG:Forward(), ANG:Up()
    ORIG.x = ORIG.x - f.x * RECUL + u.x * HAUTEUR
    ORIG.y = ORIG.y - f.y * RECUL + u.y * HAUTEUR
    ORIG.z = ORIG.z - f.z * RECUL + u.z * HAUTEUR

    -- ON NE TRAVERSE PAS LES MURS. Le dragon rase les toits : sans cette trace,
    -- la caméra passe dans le décor et la victime voit l'intérieur d'un mur
    -- pendant tout le transport.
    local tr = util.TraceHull({
        start  = dragon:GetPos() + u * HAUTEUR,
        endpos = ORIG,
        mins   = Vector(-8, -8, -8),
        maxs   = Vector(8, 8, 8),
        filter = { ply, dragon, pilote },
        mask   = MASK_SOLID_BRUSHONLY,
    })
    if tr.Hit then ORIG:Set(tr.HitPos + tr.HitNormal * 8) end

    return {
        origin   = ORIG,
        angles   = ANG,
        fov      = (ARK_CamFov and ARK_CamFov(fov) or fov),
        drawviewer = true,   -- on se voit emporté, sinon on ne sait pas où on est
    }
end)

