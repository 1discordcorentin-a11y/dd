-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/sh_chess_pose.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Pose des joueurs assis à une table d'échecs : assis en tailleur (jambes croisées) au lieu de la pose du siège.
-- La séquence est une animation de la collection d'Arkaïa, déjà présente sur le modèle des joueurs du serveur (gestionnaire d'animations) :
-- ce système n'ajoute aucune animation, il choisit celle-ci pour les joueurs dont le siège est un siège de table d'échecs
-- (variable réseau « ArkChessSeat » posée par le serveur sur le siège). Même code des deux côtés (aucune décision de jeu ici).

ArkChess = ArkChess or {}
local C = ArkChess.Config

local P = ArkChess.Pose or {}
ArkChess.Pose = P

local ID = "ArkChess_Pose"

-- Siège de table d'échecs du joueur (ou nil)
function P.SeatOf(ply)
    if not IsValid(ply) then return nil end
    local veh = ply:GetVehicle()
    if IsValid(veh) and veh:GetNWBool("ArkChessSeat", false) then return veh end
    return nil
end

-- Os du squelette commun à tous les personnages : cherchés par leur nom court (« Head1 », « R_Hand », « Spine2 »...) dans la liste des os du modèle,
-- mémorisés par modèle (le nom complet d'un os n'est écrit nulle part). Renvoie le numéro d'os ou nil.
function P.Bone(ply, short)
    local mdl = ply:GetModel()
    local cache = ply.ArkChessBones
    if not cache or cache.model ~= mdl then
        local by, n = {}, ply:GetBoneCount() or 0
        for i = 0, n - 1 do
            local name = ply:GetBoneName(i)
            local s = name and string.match(name, "Bip01_(.+)$")
            if s then by[s] = i end
        end
        cache = { model = mdl, by = by }
        if n > 0 then ply.ArkChessBones = cache end              -- modèle pas encore chargé (0 os) : on recommencera à l'appel suivant
    end
    return cache.by[short]
end

-- Os EMPRUNTÉS par les échecs (côté client seulement) : avant le premier changement d'un os, sa valeur actuelle (posée par un autre système,
-- par exemple l'amputation d'ark_medical ou la pose d'ark_sit) est notée ; « rendre » remet exactement cette valeur, jamais zéro.
P.borrowed = P.borrowed or setmetatable({}, { __mode = "k" })
local function rec(ply, idx)
    local t = P.borrowed[ply]
    if not t then t = {} P.borrowed[ply] = t end
    local r = t[idx]
    if not r then
        r = { ang = ply:GetManipulateBoneAngles(idx), scale = ply:GetManipulateBoneScale(idx), pos = ply:GetManipulateBonePosition(idx) }
        t[idx] = r
    end
    return r
end
function P.Ang(ply, idx, a) if idx then rec(ply, idx) ply:ManipulateBoneAngles(idx, a) end end
function P.Scale(ply, idx, v) if idx then rec(ply, idx) ply:ManipulateBoneScale(idx, v) end end
function P.Pos(ply, idx, v) if idx then rec(ply, idx) ply:ManipulateBonePosition(idx, v) end end
-- rend un os (angle, échelle, position) à sa valeur d'avant les échecs
function P.Give(ply, idx)
    local t = idx and IsValid(ply) and P.borrowed[ply]
    local r = t and t[idx]
    if not r then return end
    ply:ManipulateBoneAngles(idx, r.ang)
    ply:ManipulateBoneScale(idx, r.scale)
    ply:ManipulateBonePosition(idx, r.pos)
    t[idx] = nil
end
-- rend TOUS les os empruntés d'un joueur (08/11/2026 : en se levant, le bras qui venait de jouer restait tendu,
-- main ouverte, parce que seuls l'épaule et l'avant-bras de la pose de repos étaient rendus)
function P.GiveAll(ply)
    local t = IsValid(ply) and P.borrowed[ply]
    if not t then return false end
    local idx = {}
    for i in pairs(t) do idx[#idx + 1] = i end
    for _, i in ipairs(idx) do P.Give(ply, i) end
    P.borrowed[ply] = nil
    return true
end
-- remet seulement l'ANGLE d'un os à sa valeur d'avant (l'emprunt continue : échelle et position restent les nôtres)
function P.ResetAng(ply, idx)
    local t = idx and P.borrowed[ply]
    local r = t and t[idx]
    if r then ply:ManipulateBoneAngles(idx, r.ang) end
end
-- valeur d'origine de l'échelle d'un os (celle d'avant les échecs si on l'a empruntée)
function P.OrigScale(ply, idx)
    local t = P.borrowed[ply]
    local r = t and t[idx]
    return r and r.scale or ply:GetManipulateBoneScale(idx)
end

-- Numéro de la séquence d'assise pour ce joueur (LookupSequence parcourt toutes les séquences : résultat gardé par modèle)
function P.SequenceOf(ply)
    local mdl = ply:GetModel()
    local c = ply.ArkChessPoseCache
    if c and c.model == mdl and (c.id >= 0 or CurTime() < c.retry) then return c.id end
    local id = ply:LookupSequence(C.Pose.Sequence)
    if id and id >= 0 and string.lower(ply:GetSequenceName(id) or "") ~= string.lower(C.Pose.Sequence) then id = -1 end    -- id de substitution pendant le chargement
    ply.ArkChessPoseCache = { model = mdl, id = id or -1, retry = CurTime() + 2 }
    return id or -1
end

-- Animation jouée par un joueur debout (signes de main, main au sol) : variables réseau du joueur posées par le serveur
-- « ArkChess_Anim » (nom de la séquence), « ArkChess_AnimT0 » (début), « ArkChess_AnimLen » (durée jouée). Même code des deux côtés.
if SERVER then
    function P.PlayAnim(ply, seq, len)
        if not IsValid(ply) then return end
        ply:SetNWString("ArkChess_Anim", seq or "")
        ply:SetNWFloat("ArkChess_AnimT0", CurTime())
        ply:SetNWFloat("ArkChess_AnimLen", len or 1)
    end
    function P.StopAnim(ply) if IsValid(ply) then ply:SetNWString("ArkChess_Anim", "") end end
end

local animCache = setmetatable({}, { __mode = "k" })
local function animOf(ply)
    local name = ply:GetNWString("ArkChess_Anim", "")
    if name == "" then return nil end
    local len = ply:GetNWFloat("ArkChess_AnimLen", 1)
    local u = (CurTime() - ply:GetNWFloat("ArkChess_AnimT0", 0)) / math.max(len, 0.05)
    if u < 0 or u > 1 then return nil end
    local c = animCache[ply]
    if not c or c.name ~= name or c.model ~= ply:GetModel() then
        local id = ply:LookupSequence(name)
        c = { name = name, model = ply:GetModel(), id = (id and id >= 0 and string.lower(ply:GetSequenceName(id) or "") == string.lower(name)) and id or -1 }
        animCache[ply] = c
    end
    if c.id < 0 then return nil end
    return c.id, u
end
P.AnimOf = animOf

-- 08/11/2026 : l'invocation joue sa sequence par ARK_ANIM (sv_chess_arkaia.lua) ; ce hook ne
-- sert plus qu'aux joueurs ASSIS a une table. InVehicle d'abord : il tournait pour chaque
-- joueur a chaque image (lecture reseau + GetVehicle), meme sans table sur la map.
hook.Add("CalcMainActivity", ID, function(ply, velocity)
    if not ply:InVehicle() then return end
    if not P.SeatOf(ply) then return end
    local id = P.SequenceOf(ply)
    if id >= 0 then return -1, id end
end)

-- Paramètres de pose neutres (affichage seulement) : sans cela « head_yaw » et « aim_yaw » restent à leur minimum (-75° et -63°) et la tête
-- du personnage assis est tournée de côté ; le regard ajouté par cl_chess_gaze.lua part alors d'une tête bien droite.
if CLIENT then
    local NEUTRAL = { head_yaw = 0, head_pitch = 0, head_roll = 0, aim_yaw = 0, aim_pitch = 0, body_yaw = 0, body_pitch = 0, spine_yaw = 0, spine_pitch = 0 }
    hook.Add("UpdateAnimation", ID, function(ply)
        if not ply:InVehicle() or not P.SeatOf(ply) then return end
        for name, v in pairs(NEUTRAL) do ply:SetPoseParameter(name, v) end
    end)
end

