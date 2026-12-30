-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/cl_chess_fx.lua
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

-- Effets côté client : le sceau et la fumée d'invocation (PCF communs) et les sons.
-- AUCUN dessin en Lua : on crée les systèmes de particules, on règle leur échelle (point de contrôle 1),
-- on leur donne la position de la caméra (point de contrôle 7, fondu de proximité) et on les arrête.

ArkChess = ArkChess or {}
ArkChess.Client = ArkChess.Client or {}
local K = ArkChess.Client
local C = ArkChess.Config
local NET = ArkChess.NET

local F = K.Fx or {}
K.Fx = F

F.active = F.active or {}      -- systèmes vivants suivis par le crochet de caméra
F.created = F.created or 0     -- compteur pour le banc

-- precache : a InitPostEntity, cote client (cl_chess_arkaia.lua) ; au chargement le systeme est inconnu

local function startFollow()
    if F.following then return end
    F.following = true
    hook.Add("PreRender", "ArkChess_FxCamera", function()
        local pos = EyePos()
        local any = false
        for p in pairs(F.active) do
            if IsValid(p) then
                p:SetControlPoint(7, pos)
                any = true
            else
                F.active[p] = nil
            end
        end
        if not any then
            hook.Remove("PreRender", "ArkChess_FxCamera")
            F.following = false
        end
    end)
end

function F.Create(name, pos, ang, scale, life)
    local p = CreateParticleSystemNoEntity(name, pos, ang or angle_zero)
    if not (p and p:IsValid()) then return nil end
    p:SetControlPoint(1, Vector(scale or 1, 0, 0))
    p:SetControlPoint(7, EyePos())
    F.active[p] = true
    F.created = F.created + 1
    startFollow()
    timer.Simple(life or 2.5, function()
        F.active[p] = nil
        if p and p:IsValid() then p:StopEmission() end
    end)
    return p
end

net.Receive(NET.Fx, function()
    local phase = net.ReadUInt(3)
    local pos = net.ReadVector()
    local ang = net.ReadAngle()
    local scale = net.ReadFloat()
    local E = ArkChess.FX
    if phase == E.Circle then
        F.Create(C.Fx.Circle, pos, ang, scale, C.Summon.CircleDuration + 0.8)
    elseif phase == E.Smoke or phase == E.SmokeDismiss then
        F.Create(C.Fx.Smoke, pos, ang, scale, 2.5)
    elseif phase == E.Seal then
        F.Create(C.Fx.Seal, pos, ang, scale, 4.0)
    elseif phase == E.SealEnd then
        F.Create(C.Fx.SealEnd, pos, ang, scale, 2.6)
    elseif phase == E.SmokeSmall then
        F.Create(C.Fx.Smoke, pos, ang, scale * 0.15, 1.5)
    end
end)

-- Sons de partie (08/11/2026). Les deux joueurs de la table entendent tout ; un spectateur
-- seulement dans C.Sounds.Rayon (~3 m), de plus en plus bas vers le bord ; au-dela, rien.
local function Jouer(ent, pos, son, pitch, vol)
    if not IsValid(ent) or not son then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local S = K.Session
    local f = 1
    if not (S and S.entIdx == ent:EntIndex()) then
        local R = C.Sounds.Rayon or 160
        local d = lp:GetPos():Distance(ent:GetPos())
        if d > R then return end
        f = 1 - 0.7 * (d / R)
    end
    if istable(son) then son = son[math.random(#son)] end
    sound.Play(son, pos or ent:GetPos(), 60, pitch, math.Clamp(vol * f, 0, 1))
end

local POSE = { coup = { "Pose", 128, 0.75 }, prise = { "Prise", 118, 0.65 }, bac = { "Bac", 140, 0.4 } }
local VEC = Vector()

--- La piece `e` du decor `deco` touche le plateau (« coup », « prise ») ou le bac (« bac »).
function F.Poser(deco, e, kind)
    local p = POSE[kind]
    local ent = deco and deco.ent
    if not p or not IsValid(ent) then return end
    local k = (deco.k and deco.k > 0) and deco.k or 1
    VEC.x, VEC.y, VEC.z = (e.x or 0) * k, (e.y or 0) * k, (e.z or 0) * k
    Jouer(ent, ent:LocalToWorld(VEC), C.Sounds[p[1]], p[2] + math.random(-8, 8), p[3])
    -- echec : une seule cloche par coup (le roque pose deux pieces)
    if kind ~= "bac" and ent.GetCheck and ent:GetCheck() and CurTime() - (deco.dernierEchec or 0) > 1 then
        deco.dernierEchec = CurTime()
        Jouer(ent, ent:GetPos(), C.Sounds.Check, 150, 0.3)
    end
end

-- Fin de partie : la cloche, grave
function F.Fin()
    local ent = K.GetTable and K.GetTable()
    if IsValid(ent) then Jouer(ent, ent:GetPos(), C.Sounds.Fin, 100, 0.4) end
end

function F.PlayIllegal()
    surface.PlaySound(C.Sounds.Illegal)
end

