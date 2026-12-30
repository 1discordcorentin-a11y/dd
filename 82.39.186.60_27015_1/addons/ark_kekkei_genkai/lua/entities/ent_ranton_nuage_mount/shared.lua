-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_ranton_nuage_mount/shared.lua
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

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Ranton Nuage Noir (monture)"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true

local GARDE_SOL    = 24     -- u laissees entre le dessous du joueur et le sol
local SONDE_SOL    = 64     -- u sondees en plus sous la garde (une descente rapide sur un tick)
local REMONTEE_SOL = 400    -- u/s : montee maximale pour retrouver la garde

hook.Add("SetupMove", "Ranton_NuageMount_SetupMove", function(ply, mv, cmd)
    if not ply:GetNWBool("Ark_RantonNuage_Mounted", false) then return end

    local speed = ply:GetNWFloat("Ark_RantonNuage_FlightSpeed", 0)
    if speed <= 0 then
        local m = ply:GetNWEntity("MountEnt")
        if IsValid(m) and m.GetNWFloat then
            speed = m:GetNWFloat("RFlightSpeed", 400)
        else
            speed = 400
        end
    end

    local eye = ply:EyeAngles()
    local fwd = eye:Forward()
    local right = eye:Right()

    local wish = Vector(0, 0, 0)
    if mv:KeyDown(IN_FORWARD) then wish = wish + fwd end
    if mv:KeyDown(IN_BACK) then wish = wish - fwd end
    if mv:KeyDown(IN_MOVERIGHT) then wish = wish + right end
    if mv:KeyDown(IN_MOVELEFT) then wish = wish - right end
    if mv:KeyDown(IN_JUMP) then wish = wish + Vector(0, 0, 1) end
    if mv:KeyDown(IN_DUCK) then wish = wish - Vector(0, 0, 1) end

    if wish:LengthSqr() > 0 then
        wish:Normalize()
        wish:Mul(speed)
    end

    -- LE NUAGE NE TOUCHE PLUS LE SOL (retour du 27/11/2026 : « il arrive qu'on marche
    -- sur le sol avec, et on est bloque sur le sol »). En MOVETYPE_FLY, le moteur
    -- ARRETE NET le joueur au premier contact d'une surface ou l'on peut marcher
    -- (PerformFlyCollisionResolution : sol pose, vitesse remise a zero, sans rebond).
    -- Pose au sol, avancer en regardant un peu vers le bas, ou monter en avancant
    -- contre une bosse du terrain, ne faisait donc plus rien : le nuage restait colle.
    -- Il garde maintenant GARDE_SOL unites sous lui, mesurees la ou il sera au tick
    -- suivant : la descente s'arrete a cette hauteur, et s'il y est deja, il remonte.
    -- Trace de coque contre le decor seul (MASK_PLAYERSOLID_BRUSHONLY : un joueur
    -- dessous n'est pas un sol). Meme calcul chez le client : la prediction suit.
    local dt = engine.TickInterval()
    local o = mv:GetOrigin()
    local mins, maxs = ply:GetHull()
    if ply:Crouching() then mins, maxs = ply:GetHullDuck() end
    local devant = Vector(o.x + wish.x * dt, o.y + wish.y * dt, o.z)
    local tr = util.TraceHull({
        start = devant + Vector(0, 0, GARDE_SOL), endpos = devant - Vector(0, 0, GARDE_SOL + SONDE_SOL),
        mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID_BRUSHONLY, filter = ply,
    })
    if tr.StartSolid then
        -- devant, un mur ou un plafond : la sonde part d'ou il est
        devant.x, devant.y = o.x, o.y
        tr = util.TraceHull({
            start = devant, endpos = devant - Vector(0, 0, GARDE_SOL + SONDE_SOL),
            mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID_BRUSHONLY, filter = ply,
        })
    end
    if tr.Hit and not tr.StartSolid then
        -- vitesse verticale qui le pose a GARDE_SOL au-dessus du sol au prochain tick :
        -- la pente devant est suivie en entier, la garde perdue se reprend a REMONTEE_SOL
        local monte = tr.HitPos.z - o.z
        local vMin = math.min((monte + GARDE_SOL) / dt, math.max(monte, 0) / dt + REMONTEE_SOL)
        if wish.z < vMin then wish.z = vMin end
    end

    mv:SetVelocity(wish)

    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetMaxClientSpeed(speed)
end)

if CLIENT then
    local function getMountedSitSequence(ply)
        local seq = ply:LookupSequence("sit8")
        if seq and seq >= 0 then return seq end
        return -1
    end

    hook.Add("CalcMainActivity", "Ranton_NuageMount_SitAnim", function(ply, velocity)
        if not IsValid(ply) then return end
        if not ply:GetNWBool("Ark_RantonNuage_Mounted", false) then return end
        local seq = getMountedSitSequence(ply)
        if seq >= 0 then
            return ACT_INVALID, seq
        end
    end)

    hook.Add("UpdateAnimation", "Ranton_NuageMount_SitAnim", function(ply, velocity, maxSeqGroundSpeed)
        if not IsValid(ply) then return end
        if not ply:GetNWBool("Ark_RantonNuage_Mounted", false) then return end
        local seq = getMountedSitSequence(ply)
        if seq >= 0 then
            if ply:GetSequence() ~= seq then
                ply:SetSequence(seq)
                ply:SetCycle(0)
            elseif ply:GetCycle() >= 0.99 then
                ply:SetCycle(0)
            end
            ply:SetPlaybackRate(1)
            return true
        end
    end)
end

