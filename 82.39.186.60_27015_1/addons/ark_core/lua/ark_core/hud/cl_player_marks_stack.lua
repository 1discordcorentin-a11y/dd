-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/hud/cl_player_marks_stack.lua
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

if SERVER then return end

local MarkTypes = {}
local registryRevision = 0
local preparedPlayers = setmetatable({}, {__mode = "k"})

surface.CreateFont("ARK_PlayerMarkStack_Font", {
    font = "Chakra Petch",
    size = 44,
    weight = 800,
    antialias = true,
    outline = true,
})

function ARK_PlayerMarkStack_Register(def)
    if not istable(def) or not isstring(def.id) or not isfunction(def.getCount) or not isfunction(def.canSee) then return end
    if not isfunction(def.format) then
        def.format = function(n) return tostring(n) end
    end
    def.priority = tonumber(def.priority) or 100
    registryRevision = registryRevision + 1
    for i, d in ipairs(MarkTypes) do
        if d.id == def.id then
            MarkTypes[i] = def
            return
        end
    end
    MarkTypes[#MarkTypes + 1] = def
    table.sort(MarkTypes, function(a, b)
        return (a.priority or 100) < (b.priority or 100)
    end)
end

local PlyMarkTime = {}

local HEAD_OFFSET = Vector(0, 0, 86)
-- Ancree sur le vrai haut de la tete (ARK_HautDeTete) : les lignes descendent
-- a partir de ce point, et chez un grand personnage elles tombaient dans la
-- tete. Meme hauteur qu'avant a l'echelle 1 (72 + 14 = 86).
local MARGE_MARQUES = 14
local posMarques = Vector()
local C_OUTLINE = Color(0, 0, 0, 230)

local function sortRows(a, b)
    if a.changeTime ~= b.changeTime then
        return a.changeTime < b.changeTime
    end
    if a.prio ~= b.prio then
        return a.prio < b.prio
    end
    return (a.stableSeq or 0) < (b.stableSeq or 0)
end

local function bumpChangeTime(plyEid, id, count)
    PlyMarkTime[plyEid] = PlyMarkTime[plyEid] or {}
    local cell = PlyMarkTime[plyEid][id]
    if not cell then
        PlyMarkTime[plyEid][id] = { count = count, changeTime = CurTime() }
        return
    end
    if cell.count ~= count then
        cell.count = count
        cell.changeTime = CurTime()
    end
end

hook.Add("EntityRemoved", "ARK_PlayerMarkStack_ClearState", function(ent)
    if ent:IsPlayer() then
        PlyMarkTime[ent:EntIndex()] = nil
        preparedPlayers[ent] = nil
    end
end)

-- Une fois par vue : les passages suivants du meme joueur dans la meme vue
-- (translucide...) retomberaient sur les memes pixels (cl_ark_dessin_joueur.lua).
local _vuMarques = setmetatable({}, {__mode = "k"})
-- Position du joueur local lue une fois par image (elle ne bouge pas pendant le
-- rendu) au lieu d'une fois par joueur dessine : un Vector de moins par joueur.
local _lpPosImage, _lpPos = -1, nil
hook.Add("PostPlayerDraw", "ARK_PlayerMarkStack_Draw", function(ply, flags)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    -- Reflet de l'eau : ce passage ne montre que les jambes du joueur, ce qui
    -- se dessine ici est au-dessus de la surface (cl_ark_refraction_legere.lua).
    if ARK_PasseRefraction then return end
    if ARK_UneFoisParVue and ARK_UneFoisParVue(_vuMarques, ply, flags) then return end
    -- Passe RT contour : ces marqueurs 2D se blitteraient en BLANC dans la
    -- silhouette et deformeraient le contour (en plus du cout).
    if ARK_OutlinePass then return end
    if not IsValid(ply) or not ply:Alive() then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    -- corps a la premiere personne : ses propres marques flotteraient au-dessus de l'objectif
    if ply == lp and ARK_CORPS_PP and ARK_CORPS_PP.Actif() then return end

    -- Distance-cull : au-delà de ~2500u le texte empilé est sous-pixel. On saute le
    -- poll 5x GetNWInt + le bookkeeping pour les joueurs lointains (garde le LocalPlayer
    -- pour les marques au-dessus de soi en 3e personne).
    if ply ~= lp then
        local image = FrameNumber()
        if image ~= _lpPosImage then _lpPosImage, _lpPos = image, lp:GetPos() end
        if ply:GetPos():DistToSqr(_lpPos) > (2500 * 2500) then return end
    end

    local eid = ply:EntIndex()
    PlyMarkTime[eid] = PlyMarkTime[eid] or {}

    local prepared = preparedPlayers[ply]
    if not prepared then
        prepared = {rows = {}, pool = {}}
        preparedPlayers[ply] = prepared
    end
    local rows, rowPool = prepared.rows, prepared.pool
    local frame = FrameNumber()
    if prepared.frame ~= frame or prepared.revision ~= registryRevision then
        for i = #rows, 1, -1 do rows[i] = nil end
        local stableSeq = 0
        for _, def in ipairs(MarkTypes) do
            local n = tonumber(def.getCount(ply)) or 0
            if n <= 0 then
                PlyMarkTime[eid][def.id] = nil
            elseif def.canSee(lp, ply) then
                bumpChangeTime(eid, def.id, n)
                local t = PlyMarkTime[eid][def.id]
                local changeTime = t and t.changeTime or CurTime()
                stableSeq = stableSeq + 1
                local row = rowPool[stableSeq]
                if not row then row = {}; rowPool[stableSeq] = row end
                row.def = def
                row.n = n
                row.changeTime = changeTime
                row.prio = def.priority or 100
                row.id = def.id
                row.stableSeq = stableSeq
                row.text = def.format(n)
                rows[stableSeq] = row
            end
        end

        table.sort(rows, sortRows)
        prepared.frame, prepared.revision = frame, registryRevision
    end
    if #rows == 0 then return end

    local ang = EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    local pos
    if ARK_HautDeTete then
        pos = ARK_HautDeTete(ply, posMarques)
        pos.z = pos.z + MARGE_MARQUES * (ply:GetModelScale() or 1)
    else
        pos = ply:GetPos() + HEAD_OFFSET
    end
    local scale = 0.082
    local lineStep = 46

    cam.Start3D2D(pos, ang, scale)

    for i = #rows, 1, -1 do
        local row = rows[i]
        local y = (i - 1) * lineStep
        local txt = row.text
        local col = row.def.color or color_white
        draw.SimpleTextOutlined(txt, "ARK_PlayerMarkStack_Font", 0, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 3, C_OUTLINE)
    end
    cam.End3D2D()
end)

ARK_PlayerMarkStack_Register({
    id = "kuton_void_marks",
    priority = 10,
    getCount = function(ply)
        return ply:GetNWInt("Ark_KutonVoidMarks", 0)
    end,
    canSee = function()
        return true
    end,
    format = function(n)
        return ("Néant : %d"):format(n)
    end,
    color = Color(178, 102, 255),
})

ARK_PlayerMarkStack_Register({
    id = "taiton_hemorrhage",
    priority = 15,
    getCount = function(ply)
        return ply:GetNWInt("Ark_TaitonHemo", 0)
    end,
    canSee = function()
        return true
    end,
    format = function(n)
        return ("Hémorragie : %d"):format(n)
    end,
    color = Color(220, 35, 35),
})

ARK_PlayerMarkStack_Register({
    id = "jikuton_time_marks",
    priority = 21,
    getCount = function(ply)
        return ply:GetNWInt("Ark_JikutonMarks", 0)
    end,
    canSee = function()
        return true
    end,
    format = function(n)
        return ("Temps : %d"):format(n)
    end,
    color = Color(160, 210, 255),
})

ARK_PlayerMarkStack_Register({
    id = "shakuton_seche",
    priority = 20,
    getCount = function(ply)
        return ply:GetNWInt("Ark_ShakutonSeche", 0)
    end,
    canSee = function()
        return true
    end,
    format = function(n)
        return ("Sécheresse : %d"):format(n)
    end,
    color = Color(255, 140, 40),
})

ARK_PlayerMarkStack_Register({
    id = "ranton_statik",
    priority = 12,
    getCount = function(ply)
        return ply:GetNWInt("Ark_StatikCharges", 0)
    end,
    canSee = function()
        return true
    end,
    format = function(n)
        return ("STATIK : %d"):format(n)
    end,
    color = Color(120, 200, 255),
})

print("[ARK] HUD pile de marques joueur (3D2D) chargé.")

