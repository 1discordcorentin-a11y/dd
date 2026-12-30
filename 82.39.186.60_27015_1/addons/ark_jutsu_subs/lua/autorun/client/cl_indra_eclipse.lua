-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_indra_eclipse.lua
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
-- L'Éclipse du Mangekyou Madara — rendu.
--
-- RIEN n'est forcé sur le client : aucune cvar, aucun fog, aucun réglage
-- graphique touché, le ciel du moteur reste intact (cf. les règles de rendu
-- de la map). Le disque est dessiné DANS le ciel via PostDraw2DSkyBox, donc
-- il se comporte comme un corps céleste : pas de parallaxe, caché par les
-- reliefs, à l'échelle du ciel. Si ce hook ne rend rien sur une build, le
-- repli dessine le disque très loin en espace monde — moins pur, mais sûr.
--
-- L'assombrissement est un post-process LOCAL : il ne s'applique qu'au joueur
-- qui se trouve dans la zone, et disparaît dès qu'il en sort. C'est ce qui
-- rend la limite lisible — la couleur revient, on sait où aller.

if not CLIENT then return end

local JUTSU_ID = "sub_mangekyo_sharingan_indra"

-- Géométrie céleste
local SKY_DIST      = 1400   -- distance de dessin dans le repère du ciel
local DISC_SIZE     = 420    -- diamètre du disque noir
local RIM_SEGMENTS  = 48     -- segments de la couronne de braise
local RIM_THICK     = 46
local SKY_PITCH     = -34    -- élévation du disque (négatif = vers le haut)

-- Montée / descente
local RISE_TIME     = 2.2
local FALL_TIME     = 2.0

local COL_EMBER = Color(255, 96, 24)
local MAT_GLOW  = Material("sprites/light_glow02_add")

-- Assombrissement local. Table réutilisée : DrawColorModify est appelé par
-- frame, en allouer une neuve à chaque fois serait une allocation par frame
-- dans le chemin de rendu.
local CMOD = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

-- Éclipses en cours, pilotées par ARK_FxScan (scan 5 Hz partagé) : un porteur
-- entre et sort du set au scan, sans test de distance (le disque se voit dans
-- le ciel de toute la map). Pendant l'éclipse, EclipseState relit ses 4 NW à
-- chaque image (19/12 : le commentaire disait le contraire).
ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k)
    return function(...) table.insert(ARK_FxScan._pending, { kind = k, args = { ... } }) end
end
ARK_FxScan.RegisterFloatEnd = ARK_FxScan.RegisterFloatEnd or _fxstub("floatEnd")

local eclipses = {}

-- Progression 0→1→0 : le disque monte, tient, puis redescend.
local function EclipseState(ply)
    local endT = ply:GetNWFloat("Ark_IndraEclipse_Until", 0)
    if endT <= 0 then return nil end

    local left = endT - CurTime()
    if left <= 0 then return nil end

    local radius = ply:GetNWFloat("Ark_IndraEclipse_Radius", 1400)
    local center = ply:GetNWVector("Ark_IndraEclipse_Center", vector_origin)
    local yaw    = ply:GetNWFloat("Ark_IndraEclipse_Yaw", 0)

    -- On ne connaît pas la durée totale ici : la montée se déduit du temps
    -- restant en fin, et de l'ancienneté en début. Une valeur d'apparition
    -- mémorisée localement suffit, elle n'a pas besoin d'être exacte.
    ply._ArkEclipseSeen = ply._ArkEclipseSeen or CurTime()
    local age = CurTime() - ply._ArkEclipseSeen

    local rise = math.Clamp(age / RISE_TIME, 0, 1)
    local fall = math.Clamp(left / FALL_TIME, 0, 1)
    local amount = math.min(rise, fall)

    return amount, center, radius, yaw
end

-- ── Le disque, dessiné dans le ciel ────────────────────────────────────

local skyboxDrew = false

-- 19/12 (FPS, lecture N16) : angles de la couronne calculés une fois, un point et une couleur réutilisés. Avant : ~6 Vector et
-- Color neufs par segment, 48 segments, à chaque image et chez tous les clients pendant toute l'éclipse. Mêmes points, même
-- couleur (Color() borne l'alpha à 255 : idem ici).
local RIM_A, RIM_C, RIM_S = {}, {}, {}
for i = 1, RIM_SEGMENTS do
    local a = (i / RIM_SEGMENTS) * math.pi * 2
    RIM_A[i], RIM_C[i], RIM_S[i] = a, math.cos(a), math.sin(a)
end
local RIM_P = Vector()
local RIM_COL = Color(COL_EMBER.r, COL_EMBER.g, COL_EMBER.b, 255)

local function DrawEclipseSky()
    local any = false

    for ply in pairs(eclipses) do
        if not IsValid(ply) then continue end
        local amount, _, _, yaw = EclipseState(ply)
        if not amount or amount <= 0.01 then continue end
        any = true

        -- Position céleste : direction fixe, donc aucune parallaxe quand le
        -- joueur se déplace — c'est ce qui le fait lire comme un astre et non
        -- comme un objet posé en l'air.
        local ang = Angle(SKY_PITCH, yaw, 0)
        local dir = ang:Forward()
        local pos = dir * SKY_DIST

        local size = DISC_SIZE * amount
        local normal = -dir

        -- Couronne de braise d'abord, le disque la recouvre ensuite : le noir
        -- doit MANGER l'intérieur de l'anneau, sinon on voit un beignet.
        render.SetMaterial(MAT_GLOW)
        local rimR = size * 0.5 + RIM_THICK * 0.35
        local up, right = ang:Up(), ang:Right()
        local px, py, pz = pos.x, pos.y, pos.z
        local rx, ry, rz, ux, uy, uz = right.x, right.y, right.z, up.x, up.y, up.z
        local t = CurTime()
        local w = RIM_THICK * amount
        RIM_COL.a = math.min(255 * amount, 255)
        for i = 1, RIM_SEGMENTS do
            local a, c, s = RIM_A[i], RIM_C[i], RIM_S[i]
            -- Respiration : l'anneau n'est pas un cercle parfait, il ondule.
            local wob = 1 + math.sin(a * 3 + t * 1.4) * 0.035
                          + math.sin(a * 7 - t * 0.9) * 0.02
            local k = rimR * wob
            RIM_P:SetUnpacked(px + (rx * c + ux * s) * k, py + (ry * c + uy * s) * k, pz + (rz * c + uz * s) * k)
            render.DrawSprite(RIM_P, w, w, RIM_COL)
        end

        -- Le disque : noir pur, non éclairé. Un vrai trou dans le ciel.
        render.SetColorMaterial()
        render.DrawQuadEasy(pos, normal, size, size, color_black, 0)
    end

    return any
end

hook.Add("PostDraw2DSkyBox", "Ark_IndraEclipse_Sky", function()
    if not next(eclipses) then return end
    render.OverrideDepthEnable(true, false)
        skyboxDrew = DrawEclipseSky() or skyboxDrew
    render.OverrideDepthEnable(false, false)
end)

-- Repli : sur une map sans ciel 2D (ou si le hook ne rend rien), le disque
-- est dessiné très loin en espace monde. On ne le fait QUE si le ciel n'a
-- jamais rien dessiné, pour ne pas le peindre deux fois.
hook.Add("PostDrawTranslucentRenderables", "Ark_IndraEclipse_Fallback", function(bDepth, bSky)
    if bSky then return end
    if skyboxDrew then return end
    if not next(eclipses) then return end

    local eye = EyePos()
    render.OverrideDepthEnable(true, false)
    for ply in pairs(eclipses) do
        if IsValid(ply) then
            local amount, _, _, yaw = EclipseState(ply)
            if amount and amount > 0.01 then
                local ang = Angle(SKY_PITCH, yaw, 0)
                local dir = ang:Forward()
                local pos = eye + dir * 12000
                render.SetColorMaterial()
                render.DrawQuadEasy(pos, -dir, 3600 * amount, 3600 * amount, color_black, 0)
            end
        end
    end
    render.OverrideDepthEnable(false, false)
end)

-- ── Le jour qui tombe, pour qui est dans l'ombre ───────────────────────

local function LocalDarkness()
    local ply = LocalPlayer()
    if not IsValid(ply) then return 0 end
    -- L'assombrissement est doux, mais il reste impose : une perception assez
    -- forte n'est pas atteinte, ici comme ailleurs.
    if ARK_IsPerceptionImmune and ARK_IsPerceptionImmune(ply) then return 0 end

    local strongest = 0
    local pos = ply:GetPos()

    for wearer in pairs(eclipses) do
        if not IsValid(wearer) then continue end
        local amount, center, radius = EclipseState(wearer)
        if not amount or amount <= 0 then continue end

        local d = pos:Distance(center)
        if d > radius then continue end

        -- Le bord n'est pas net : les 15 % extérieurs font une frange où la
        -- couleur revient progressivement. Sans elle, franchir la limite
        -- provoquerait un clignotement à chaque pas.
        local edge = math.Clamp((radius - d) / (radius * 0.15), 0, 1)
        local v = amount * edge
        if v > strongest then strongest = v end
    end

    return strongest
end

hook.Add("RenderScreenspaceEffects", "Ark_IndraEclipse_Darkness", function()
    if not next(eclipses) then return end

    local k = LocalDarkness()
    if k <= 0.01 then return end

    -- Le jour tombe : luminosité en baisse, contraste en hausse, couleurs
    -- tirées vers la braise. Jamais jusqu'au noir — on doit continuer à jouer.
    CMOD["$pp_colour_brightness"] = -0.13 * k
    CMOD["$pp_colour_contrast"]   = 1 + 0.28 * k
    CMOD["$pp_colour_colour"]     = 1 - 0.62 * k
    CMOD["$pp_colour_addr"]       = 0.055 * k
    CMOD["$pp_colour_addg"]       = 0.012 * k
    CMOD["$pp_colour_addb"]       = 0
    DrawColorModify(CMOD)
end)

-- ── Suivi des porteurs ─────────────────────────────────────────────────

ARK_FxScan.RegisterFloatEnd("Ark_IndraEclipse_Until", eclipses,
    function(ply) ply._ArkEclipseSeen = CurTime() end,
    function(ply)
        ply._ArkEclipseSeen = nil
        -- Plus aucune éclipse : le ciel peut de nouveau décider s'il dessine.
        if not next(eclipses) then skyboxDrew = false end
    end)

hook.Add("EntityRemoved", "Ark_IndraEclipse_Cleanup", function(ent)
    if ent:IsPlayer() then eclipses[ent] = nil end
end)

-- ── Touche E ───────────────────────────────────────────────────────────

timer.Simple(1, function()
    hook.Add("PlayerBindPress", "Ark_IndraMSJ_EclipseE", function(ply, bind, pressed)
        if not pressed then return end
        if ply ~= LocalPlayer() then return end
        if string.lower(bind or "") ~= "+use" then return end
        if not ply:GetNWBool("Ark_IndraMSJ_Active", false) then return end
        if not ARK_COMBAT or not ARK_COMBAT.JutsuMode or ARK_COMBAT.SelectedSlot == 0 then return end

        local selected = (ARK_COMBAT.EquippedJutsus or {})[ARK_COMBAT.SelectedSlot]
        -- Pupille unique : le slot équipé est "sub_sharingan".
        if selected ~= JUTSU_ID and selected ~= "sub_sharingan" then return end

        ply.Ark_IndraEclipseE_Next = ply.Ark_IndraEclipseE_Next or 0
        if CurTime() < ply.Ark_IndraEclipseE_Next then return end
        ply.Ark_IndraEclipseE_Next = CurTime() + 0.35

        net.Start("Ark_IndraMSJ_RequestEclipse")
        net.SendToServer()

        return true
    end)
end)

