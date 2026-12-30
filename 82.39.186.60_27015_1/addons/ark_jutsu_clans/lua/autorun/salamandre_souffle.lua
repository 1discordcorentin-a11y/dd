-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/salamandre_souffle.lua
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

if SERVER then
    util.AddNetworkString("Ark_SalamandreSouffle_Particle")
end

if CLIENT then
    net.Receive("Ark_SalamandreSouffle_Particle", function()
        local ply = net.ReadEntity()
        local active = net.ReadBool()
        if not IsValid(ply) then return end

        if active then
            -- PATTACH_POINT_FOLLOW attend un POINT D'ATTACHE, pas un os : le
            -- numero de l'os de la tete designait un point quelconque du modele,
            -- et le souffle partait de la et dans sa direction (report 22/10 :
            -- « le souffle a une mauvaise hitbox »). Bouche, sinon yeux.
            local att = ply:LookupAttachment("mouth")
            if not att or att <= 0 then att = ply:LookupAttachment("eyes") end
            if att and att > 0 then
                ParticleEffectAttach("arkaia_souffle_salamandre_2", PATTACH_POINT_FOLLOW, ply, att)
            else
                ParticleEffectAttach("arkaia_souffle_salamandre_2", PATTACH_ABSORIGIN_FOLLOW, ply, 0)
            end
        else
            ply:StopParticlesNamed("arkaia_souffle_salamandre_2")
        end
    end)
end

if not SERVER then return end
AddCSLuaFile()

local JUTSU_ID = "salamandre_souffle"
local CLAN_NAME = "Salamandre"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function BroadcastParticle(ply, active)
    net.Start("Ark_SalamandreSouffle_Particle")
        net.WriteEntity(ply)
        net.WriteBool(active)
    net.SendPVS(ply:GetPos())
end

local function ApplyPoisonDoT(pVictim, pAttacker, duration, tick, damage)
    -- Un joueur, ou un mannequin d'entrainement (ark_mannequins) : le poison y
    -- compte aussi.
    if not IsValid(pVictim) or not (pVictim:IsPlayer() or pVictim.ArkMannequinCible == true) then return end
    local id = ("Ark_SalamandreSouffle_DoT_%i"):format(pVictim:EntIndex())
    timer.Remove(id)
    local ticks = math.floor(duration / tick)
    if ticks < 1 then ticks = 1 end

    timer.Create(id, tick, ticks, function()
        if not IsValid(pVictim) or not pVictim:Alive() then
            timer.Remove(id)
            return
        end
        if CombatDamage and CombatDamage.ApplyJutsu and IsValid(pAttacker) then
            CombatDamage:ApplyJutsu(pAttacker, pVictim, damage)
        else
            local dmg = DamageInfo()
            dmg:SetDamage(damage)
            dmg:SetAttacker(IsValid(pAttacker) and pAttacker or pVictim)
            dmg:SetDamageType(DMG_POISON)
            pVictim:TakeDamageInfo(dmg)
        end
    end)
end

local function StopSouffle(ply)
    if not IsValid(ply) then return end
    local entIndex = ply:EntIndex()

    ply.Ark_SalamandreSouffle_Active = false
    ply.Ark_CombatFrozen = false

    timer.Remove("Ark_SalamandreSouffle_Tick_" .. entIndex)
    timer.Remove("Ark_SalamandreSouffle_End_" .. entIndex)

    BroadcastParticle(ply, false)
    if ARK_StopDuration then ARK_StopDuration(ply, JUTSU_ID) end

    local marked = ply.Ark_SalamandreSouffle_Marked or {}
    local cfg = ply.Ark_SalamandreSouffle_Cfg
    if cfg then
        for pVictim, _ in pairs(marked) do
            if IsValid(pVictim) and (pVictim:IsPlayer() or pVictim.ArkMannequinCible == true) and pVictim:Alive() then
                ApplyPoisonDoT(pVictim, ply, cfg.effect_duration or 5, cfg.effect_tick or 1, cfg.effect_damage or 6)
            end
        end
    end
    ply.Ark_SalamandreSouffle_Marked = nil
    ply.Ark_SalamandreSouffle_Cfg = nil
end

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end

    if ply.Ark_SalamandreSouffle_Active then
        StopSouffle(ply)
        return
    end

    local lvl = ARK_GetClanJutsuLevel(ply, JUTSU_ID) or 1
    local cfg = ARK_CLANS_SV.GetJutsuConfig(CLAN_NAME, JUTSU_ID, lvl)
    if not cfg then return end

    if ARK_IsOnCooldown(ply, JUTSU_ID) then return end
    if not ARK_TryConsumeChakra(ply, cfg.chakra_cost) then return end
    ARK_SetJutsuCooldown(ply, JUTSU_ID, cfg.cooldown)

    local breathDuration = cfg.breath_duration or 3
    local coneLength = cfg.cone_length or 250
    local coneAngle = cfg.cone_angle or 60
    local slowAmount = cfg.slow_amount or 0.5
    local slowDuration = cfg.slow_duration or 1.5
    local tickInterval = cfg.tick_interval or 0.5
    local tickDamage = cfg.tick_damage or 8

    ply.Ark_SalamandreSouffle_Active = true
    ply.Ark_SalamandreSouffle_Marked = {}
    ply.Ark_SalamandreSouffle_Cfg = cfg

    ply:EmitSound("slayn/arkaia/arkaia_x/salamander_2.wav", 80, 100)
    if ARK_ANIM and ARK_ANIM.Play then
        ARK_ANIM:Play(ply, "ark_katon_bouledefeuair")
    end

    BroadcastParticle(ply, true)

    if ARK_StartDuration then
        ARK_StartDuration(ply, JUTSU_ID, "Souffle de Poison", breathDuration, {206, 16, 212})
    end

    local entIndex = ply:EntIndex()
    local tickTimer = "Ark_SalamandreSouffle_Tick_" .. entIndex
    local endTimer = "Ark_SalamandreSouffle_End_" .. entIndex

    timer.Create(tickTimer, tickInterval, 0, function()
        if not IsValid(ply) or not ply:Alive() or not ply.Ark_SalamandreSouffle_Active then
            timer.Remove(tickTimer)
            return
        end

        local shootPos = ply:EyePos()
        local aim = ply:GetAimVector()
        local cosAngle = math.cos(math.rad(coneAngle / 2))

        -- UN VRAI CONE. ents.FindInCone ne borne pas la distance (il part d'une
        -- boite de cote 2 x portee) : on touchait jusqu'a ~1,7 fois la portee,
        -- et a travers les murs. Ici : a portee du centre de la cible, dans
        -- l'angle, et en vue directe.
        local portee2 = coneLength * coneLength
        for _, target in ipairs(ents.FindInSphere(shootPos, coneLength + 40)) do
            if target == ply then continue end
            if not IsValid(target) or not (target:IsPlayer() or target.ArkMannequinCible == true) then continue end
            if not target:Alive() then continue end
            local centre = target:WorldSpaceCenter()
            local vers = centre - shootPos
            if vers:LengthSqr() > portee2 then continue end
            if vers:GetNormalized():Dot(aim) < cosAngle then continue end
            local vue = util.TraceLine({ start = shootPos, endpos = centre, filter = { ply, target }, mask = MASK_SHOT })
            if vue.Hit then continue end

            ply.Ark_SalamandreSouffle_Marked[target] = true

            if ARK_ApplySlow then
                ARK_ApplySlow(target, "salamandre_souffle", slowAmount, slowDuration, ply)
            end

            if CombatDamage and CombatDamage.ApplyJutsu then
                CombatDamage:ApplyJutsu(ply, target, tickDamage)
            else
                local dmg = DamageInfo()
                dmg:SetDamage(tickDamage)
                dmg:SetAttacker(ply)
                target:TakeDamageInfo(dmg)
            end
        end
    end)

    timer.Create(endTimer, breathDuration, 1, function()
        if IsValid(ply) and ply.Ark_SalamandreSouffle_Active then
            StopSouffle(ply)
        end
    end)
end

hook.Add("PlayerDeath", "Ark_SalamandreSouffle_Death", function(ply)
    if ply.Ark_SalamandreSouffle_Active then
        StopSouffle(ply)
    end
end)

hook.Add("PlayerDisconnected", "Ark_SalamandreSouffle_DC", function(ply)
    if ply.Ark_SalamandreSouffle_Active then
        StopSouffle(ply)
    end
end)

