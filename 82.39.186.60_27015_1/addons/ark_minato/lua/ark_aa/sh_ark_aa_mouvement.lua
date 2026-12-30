-- oink.industries
-- lua source: addons/ark_minato/lua/ark_aa/sh_ark_aa_mouvement.lua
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

ARK_AA = ARK_AA or {}

if SERVER then util.AddNetworkString("ark_aa_mv") end

local function Maintenant() return CurTime() end

function ARK_AA.Elan(ent, vel, duree)
    if not IsValid(ent) then return end
    local st = {v = vel, t1 = Maintenant() + (duree or 0.2)}
    ent.ArkAA_Mv = st

    if SERVER and ARK_AA.PnjEnElan and not ent:IsPlayer() and string.sub(ent:GetClass(), 1, 4) == "npc_" then ARK_AA.PnjEnElan[ent] = true end
    if SERVER and ent:IsPlayer() and not ent:IsBot() then
        net.Start("ark_aa_mv")
        net.WriteVector(vel)
        net.WriteFloat(st.t1)
        net.Send(ent)
    end
end

function ARK_AA.StopElan(ent, garderVertical)
    if not IsValid(ent) then return end
    ent.ArkAA_Mv = nil
    if SERVER then
        if ent:IsPlayer() then
            local v = ent:GetVelocity()
            ent:SetVelocity(-Vector(v.x, v.y, garderVertical and 0 or v.z))
            if not ent:IsBot() then
                net.Start("ark_aa_mv")
                net.WriteVector(vector_origin)
                net.WriteFloat(0)
                net.Send(ent)
            end
        end
    end
end

function ARK_AA.FinElan(ent)
    if not IsValid(ent) then return end
    local st = ent.ArkAA_Mv
    if not st then return end
    st.t1 = Maintenant()
    if SERVER and ent:IsPlayer() and not ent:IsBot() then
        net.Start("ark_aa_mv")
        net.WriteVector(st.v)
        net.WriteFloat(st.t1)
        net.Send(ent)
    end
end

function ARK_AA.Arreter(ent)
    if CLIENT or not IsValid(ent) or not ent:IsPlayer() then return end
    ent:SetVelocity(-ent:GetVelocity())
end

if CLIENT then
    net.Receive("ark_aa_mv", function()
        local v, t1 = net.ReadVector(), net.ReadFloat()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        ply.ArkAA_Mv = t1 > 0 and {v = v, t1 = t1} or nil
    end)
end

function ARK_AA.Etourdi(ent)
    return IsValid(ent) and ent:GetNW2Float("ArkAA_Etourdi", 0) > CurTime()
end

function ARK_AA.Projete(ent)
    return IsValid(ent) and ent:GetNW2Bool("ArkAA_Projete", false)
end

-- 19/12/2026 : ce crochet tourne pour chaque commande de chaque joueur. ArkAA_Mv est lu et remis a nil dans la table
-- de l'entite (ce que font le __index et le __newindex de player.lua, aucune meta ne porte ce nom), et Etourdi / Projete
-- sont mis en ligne (seule definition d'ARK_AA.Etourdi et d'ARK_AA.Projete ; ply est toujours valide dans Move).
local ENT_GetTable = FindMetaTable("Entity").GetTable
hook.Add("Move", "ArkAA_Mouvement", function(ply, mv)
    local tab = ENT_GetTable(ply)
    local st = tab.ArkAA_Mv
    if st then
        if Maintenant() >= st.t1 then
            tab.ArkAA_Mv = nil

            if ply:OnGround() then
                local v, f = mv:GetVelocity(), ARK_AA.Config.FREIN_FIN_ELAN
                mv:SetVelocity(Vector(v.x * f, v.y * f, v.z))
            end
        else
            mv:SetVelocity(st.v)
        end
    end
    if ply:GetNW2Float("ArkAA_Etourdi", 0) > CurTime() or ply:GetNW2Bool("ArkAA_Projete", false) then
        mv:SetForwardSpeed(0)
        mv:SetSideSpeed(0)
        mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
    end
end)

if CLIENT then return end

-- `ccType` : "hitstun" par defaut (le coup qui tient entre deux frappes) ; "stun"
-- pour un vrai etourdissement, celui que le jeu affiche et que les resistances
-- comptent. Rend vrai si l'etourdissement est pose.
function ARK_AA.Etourdir(ent, d, att, ccType)
    if not IsValid(ent) then return false end
    if ent:IsPlayer() and ARK_CC and ARK_CC.Add then
        if not ARK_CC.Add(ent, ccType or "hitstun", "minato_etourdi", d, IsValid(att) and att or nil) then return false end
    end
    ent:SetNW2Float("ArkAA_Etourdi", math.max(ent:GetNW2Float("ArkAA_Etourdi", 0), CurTime() + d))
    return true
end

function ARK_AA.Gravite(ent, g)
    if not IsValid(ent) or not ent:IsPlayer() then return end
    if g == 0 then
        ent:SetGravity(0.0001)
        local v = ent:GetVelocity()
        ent:SetVelocity(Vector(0, 0, -v.z))
    else
        ent:SetGravity(1)
    end
end

function ARK_AA.Ralentir(ent, f)
    if not IsValid(ent) or not ent:IsPlayer() then return end

    if ARK_RecalculateFinalSpeed then
        ent.Ark_Runtime = ent.Ark_Runtime or {}
        ent.Ark_Runtime.SpeedLayers = ent.Ark_Runtime.SpeedLayers or {}
        ent.Ark_Runtime.SpeedLayers.ArkAA_Ralenti = (f < 1) and math.Clamp(f, 0.05, 1) or nil
        ARK_RecalculateFinalSpeed(ent)
        return
    end
    if f >= 1 then
        if ent.ArkAA_Vitesses then
            ent:SetWalkSpeed(ent.ArkAA_Vitesses[1])
            ent:SetRunSpeed(ent.ArkAA_Vitesses[2])
            ent.ArkAA_Vitesses = nil
        end
        return
    end
    ent.ArkAA_Vitesses = ent.ArkAA_Vitesses or {ent:GetWalkSpeed(), ent:GetRunSpeed()}
    ent:SetWalkSpeed(ent.ArkAA_Vitesses[1] * f)
    ent:SetRunSpeed(ent.ArkAA_Vitesses[2] * f)
end

hook.Add("PlayerDeath", "ArkAA_Remise", function(ply) ARK_AA.Gravite(ply, 1) ARK_AA.Ralentir(ply, 1) end)
hook.Add("PlayerSilentDeath", "ArkAA_Remise", function(ply) ARK_AA.Gravite(ply, 1) ARK_AA.Ralentir(ply, 1) end)
hook.Add("PlayerDisconnected", "ArkAA_Remise", function(ply) ARK_AA.Gravite(ply, 1) end)

function ARK_AA.Impulsion(ent, v)
    if not IsValid(ent) then return end
    if ent:IsPlayer() then ent:SetVelocity(v) else ent:SetVelocity(ent:GetVelocity() + v) end
end

local deplaces = {}
local pnjEnElan = ARK_AA.PnjEnElan or {}
ARK_AA.PnjEnElan = pnjEnElan

function ARK_AA.Attire(ent, cible, duree)
    if not IsValid(ent) then return end
    deplaces[ent] = {de = ent:GetPos(), a = cible, t0 = CurTime(), t1 = CurTime() + math.max(duree or 0.3, 0.05)}
end

local projetes = {}

function ARK_AA.Projeter(ent, v, rappel)
    if not IsValid(ent) then return end
    deplaces[ent] = nil
    ARK_AA.Gravite(ent, 1)
    if ent:IsPlayer() then
        ent:SetPos(ent:GetPos() + Vector(0, 0, 2))
        ent:SetVelocity(v - ent:GetVelocity())
    end
    ent:SetNW2Bool("ArkAA_Projete", true)
    projetes[ent] = {rappel = rappel, t0 = CurTime()}
end

local function Glisser(ent, pos)

    local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
    local tr = util.TraceHull({start = ent:GetPos(), endpos = pos, mins = mins, maxs = maxs, filter = ent, mask = MASK_PLAYERSOLID})
    ent:SetPos(tr.HitPos)
end

hook.Add("Think", "ArkAA_Deplacements", function()
    local t = CurTime()
    for ent, d in pairs(deplaces) do
        if not IsValid(ent) then
            deplaces[ent] = nil
        elseif d.a then
            local f = math.Clamp((t - d.t0) / (d.t1 - d.t0), 0, 1)
            f = 1 - (1 - f) * (1 - f)
            Glisser(ent, LerpVector(f, d.de, d.a))
            if ent:IsPlayer() then ent:SetVelocity(-ent:GetVelocity()) end
            if f >= 1 then deplaces[ent] = nil end
        end
    end

    for ent in pairs(pnjEnElan) do
        local st = IsValid(ent) and ent.ArkAA_Mv
        if not st then
            pnjEnElan[ent] = nil
        elseif t >= st.t1 then
            ent.ArkAA_Mv = nil
            pnjEnElan[ent] = nil
        else
            local v = Vector(st.v.x, st.v.y, 0)
            Glisser(ent, ent:GetPos() + v * FrameTime())
        end
    end
    for ent, p in pairs(projetes) do
        if not IsValid(ent) then
            projetes[ent] = nil
        else
            local sol = ent:IsPlayer() and ent:OnGround() or not ent:IsPlayer()
            if (sol and t - p.t0 > 0.15) or t - p.t0 > 3 then
                projetes[ent] = nil
                timer.Simple(0.1, function()
                    if IsValid(ent) and not projetes[ent] then ent:SetNW2Bool("ArkAA_Projete", false) end
                end)
                if p.rappel then p.rappel() end
            end
        end
    end
end)

