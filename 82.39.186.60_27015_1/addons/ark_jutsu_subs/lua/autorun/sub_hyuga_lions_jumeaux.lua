-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_hyuga_lions_jumeaux.lua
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

local JUTSU_ID = "sub_hyuga_lions_jumeaux"
local LIONS_PFX_CAST = "arkaia_hyuga_aura"
local LIONS_PFX_HAND = "arkaia_hyuga_hand"

if SERVER then
    util.AddNetworkString("Ark_SubHyugaLions_HandFX_Start")
    util.AddNetworkString("Ark_SubHyugaLions_HandFX_Stop")
    util.AddNetworkString("Ark_SubHyugaLions_Aura_Start")
    util.AddNetworkString("Ark_SubHyugaLions_Aura_Stop")
end

if CLIENT then
    net.Receive("Ark_SubHyugaLions_HandFX_Start", function()
        local ply = net.ReadEntity()
        if not IsValid(ply) then return end

        timer.Simple(0.05, function()
            if not IsValid(ply) then return end

            if ply.Ark_SubHyugaLionsHandFX then
                for _, fx in ipairs(ply.Ark_SubHyugaLionsHandFX) do
                    if IsValid(fx) then fx:StopEmission(false, true) end
                end
            end
            if ply._ArkLionsHandFXUsedAttachOnly then
                ply:StopParticles()
            end
            ply.Ark_SubHyugaLionsHandFX = {}
            ply._ArkLionsHandFXUsedAttachOnly = nil

            local lh = ply:LookupAttachment("anim_attachment_LH")
            local rh = ply:LookupAttachment("anim_attachment_RH")

            local function spawnOnAtt(att)
                if not att or att <= 0 then return nil end
                if not CreateParticleSystem then
                    ParticleEffectAttach(LIONS_PFX_HAND, PATTACH_POINT_FOLLOW, ply, att)
                    ply._ArkLionsHandFXUsedAttachOnly = true
                    return nil
                end
                return CreateParticleSystem(ply, LIONS_PFX_HAND, PATTACH_POINT_FOLLOW, att)
            end

            local fxL = spawnOnAtt(lh)
            local fxR = spawnOnAtt(rh)
            if IsValid(fxL) then table.insert(ply.Ark_SubHyugaLionsHandFX, fxL) end
            if IsValid(fxR) then table.insert(ply.Ark_SubHyugaLionsHandFX, fxR) end
        end)
    end)

    net.Receive("Ark_SubHyugaLions_HandFX_Stop", function()
        local ply = net.ReadEntity()
        if not IsValid(ply) then return end

        if ply.Ark_SubHyugaLionsHandFX then
            for _, fx in ipairs(ply.Ark_SubHyugaLionsHandFX) do
                if IsValid(fx) then fx:StopEmission(false, true) end
            end
            ply.Ark_SubHyugaLionsHandFX = nil
        end

        if ply._ArkLionsHandFXUsedAttachOnly then
            ply:StopParticles()
            ply._ArkLionsHandFXUsedAttachOnly = nil
        end
    end)

    net.Receive("Ark_SubHyugaLions_Aura_Start", function()
        local ply = net.ReadEntity()
        if not IsValid(ply) then return end

        timer.Simple(0.05, function()
            if not IsValid(ply) then return end

            if IsValid(ply.Ark_SubHyugaLionsAuraFX) then
                ply.Ark_SubHyugaLionsAuraFX:StopEmission(false, true)
                ply.Ark_SubHyugaLionsAuraFX = nil
            end
            if ply._ArkLionsAuraUsedAttachOnly then
                ply:StopParticles()
                ply._ArkLionsAuraUsedAttachOnly = nil
            end

            if CreateParticleSystem then
                local fx = CreateParticleSystem(ply, LIONS_PFX_CAST, PATTACH_ABSORIGIN_FOLLOW, 0)
                if IsValid(fx) then
                    ply.Ark_SubHyugaLionsAuraFX = fx
                    return
                end
            end

            ParticleEffectAttach(LIONS_PFX_CAST, PATTACH_ABSORIGIN_FOLLOW, ply, 0)
            ply._ArkLionsAuraUsedAttachOnly = true
        end)
    end)

    net.Receive("Ark_SubHyugaLions_Aura_Stop", function()
        local ply = net.ReadEntity()
        if not IsValid(ply) then return end

        if IsValid(ply.Ark_SubHyugaLionsAuraFX) then
            ply.Ark_SubHyugaLionsAuraFX:StopEmission(false, true)
            ply.Ark_SubHyugaLionsAuraFX = nil
        end

        if ply._ArkLionsAuraUsedAttachOnly then
            ply:StopParticles()
            ply._ArkLionsAuraUsedAttachOnly = nil
        end
    end)
end

if not SERVER then return end

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local function StopLionsHandFX(ply)
    if not IsValid(ply) then return end
    net.Start("Ark_SubHyugaLions_HandFX_Stop")
        net.WriteEntity(ply)
    net.SendPVS(ply:GetPos())
end

local function StopLionsAuraFX(ply)
    if not IsValid(ply) then return end
    net.Start("Ark_SubHyugaLions_Aura_Stop")
        net.WriteEntity(ply)
    net.SendPVS(ply:GetPos())
end

function SubHyugaLions_EndBuff(ply)
    if not IsValid(ply) then return end
    if not ply._SubHyugaLionsActive then return end

    ARK_StopDuration(ply, JUTSU_ID)
    ply._SubHyugaLionsActive = false
    ply._SubHyugaLionsConfig = nil

    if ply.Ark_Runtime and ply.Ark_Runtime.SpeedLayers then
        ply.Ark_Runtime.SpeedLayers.sub_hyuga_lions_ms = nil
    end
    if ARK_RecalculateFinalSpeed then
        ARK_RecalculateFinalSpeed(ply)
    elseif ARK_ApplySpeed then
        ARK_ApplySpeed(ply)
    end

    StopLionsHandFX(ply)
    StopLionsAuraFX(ply)

    timer.Remove("SubHyugaLions_End_" .. ply:EntIndex())
    hook.Remove("PlayerFootstep", "SubHyugaLions_Foot_" .. ply:EntIndex())

end

_G.SubHyugaLions_EndBuff = SubHyugaLions_EndBuff

-- LE VOL DE CHAKRA SUR TOUS LES DEGATS DE TAIJUTSU (Kanban #1069, 19/11/2026) : coups de base,
-- techniques de taijutsu, paumes du Hakke. Avant, seul le M1 armait le vol (un marqueur pose par
-- sv_melee.lua). Le bonus de degats et la penetration suivent la meme regle dans sv_damage.lua.
-- ARK_CombatDamageAfterHP ne part pas sur un tick de degats sur la duree.
hook.Add("ARK_CombatDamageAfterHP", "SubHyugaLions_ChakraVamp", function(target, attacker, finDamage, dmgType)
    if dmgType ~= "taijutsu" then return end
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    if not attacker._SubHyugaLionsActive then return end
    if not IsValid(target) or not target:IsPlayer() or target == attacker then return end

    local cfg = attacker._SubHyugaLionsConfig
    local amt = math.floor((finDamage or 0) * (cfg and cfg.chakra_steal_ratio or 0.4))
    if amt <= 0 then return end

    -- 19/12 : le vol passe par l'outil commun : protections (ARK_PreChakraSteal, garde de baisse, mode staff, monde
    -- separe), et le Hyuga ne recoit que ce que la cible a vraiment perdu.
    if ARK_TryStealChakra then
        ARK_TryStealChakra(attacker, target, amt)
        return
    end

    local cur = (ARK_GetChakra and ARK_GetChakra(target)) or 0
    local steal = math.min(amt, cur)
    if steal <= 0 then return end

    if ARK_AddChakra then
        ARK_AddChakra(target, -steal)
    elseif ARK_SetChakra and ARK_GetChakra then
        ARK_SetChakra(target, math.max(0, cur - steal))
    else
        return
    end

    if ARK_AddChakra then
        ARK_AddChakra(attacker, steal)
    elseif ARK_SetChakra and ARK_GetChakra then
        local aCur = ARK_GetChakra(attacker)
        local aMax = attacker:GetNWInt("Ark_MaxChakra", 0)
        local aNew = aCur + steal
        if aMax > 0 then aNew = math.min(aNew, aMax) end
        ARK_SetChakra(attacker, aNew)
    end
end)

hook.Add("PlayerDeath", "SubHyugaLions_OnDeath", function(ply)
    if IsValid(ply) and ply._SubHyugaLionsActive then
        SubHyugaLions_EndBuff(ply)
    end
end)

ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
    if not IsValid(ply) or not ply:Alive() then return end

    local lvl = ARK_GetSubJutsuLevel(ply, JUTSU_ID) or 1
    local cfg = ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig(JUTSU_ID, lvl)
    if not cfg then return end

    if ply._SubHyugaLionsActive then
        return
    end

    if ARK_IsOnCooldown(ply, JUTSU_ID) then
        return
    end

    if not ARK_TryConsumeChakra(ply, cfg.chakra_cost) then return end
    ARK_SetJutsuCooldown(ply, JUTSU_ID, cfg.cooldown or 45)

    local duration = cfg.duration or 10

    ply:EmitSound("slayn/arkaia/arkaia_jutsu_hyuga/hyuga1.wav", 80, 100)

    if ARK_ANIM and ARK_ANIM.Play then
        ARK_ANIM:Play(ply, "ark_hyuga_paumes_stance")
    end

    hook.Add("PlayerFootstep", "SubHyugaLions_Foot_" .. ply:EntIndex(), function(pPlayer)
        if pPlayer == ply then
            hook.Remove("PlayerFootstep", "SubHyugaLions_Foot_" .. ply:EntIndex())
        end
    end)

    net.Start("Ark_SubHyugaLions_Aura_Start")
        net.WriteEntity(ply)
    net.SendPVS(ply:GetPos())

    net.Start("Ark_SubHyugaLions_HandFX_Start")
        net.WriteEntity(ply)
    net.SendPVS(ply:GetPos())

    ply._SubHyugaLionsActive = true
    ply._SubHyugaLionsConfig = {
        damage_bonus     = cfg.damage_bonus or 0.9,
        chakra_steal_ratio = cfg.chakra_steal_ratio or 0.4,
        resist_penetration = cfg.resist_penetration or 0.35,
    }

    ply.Ark_Runtime = ply.Ark_Runtime or {}
    ply.Ark_Runtime.SpeedLayers = ply.Ark_Runtime.SpeedLayers or {}
    ply.Ark_Runtime.SpeedLayers.sub_hyuga_lions_ms = cfg.speed_mult or 1.20
    if ARK_RecalculateFinalSpeed then
        ARK_RecalculateFinalSpeed(ply)
    elseif ARK_ApplySpeed then
        ARK_ApplySpeed(ply)
    end

    ARK_StartDuration(ply, JUTSU_ID, "Lions Jumeaux", duration)

    timer.Create("SubHyugaLions_End_" .. ply:EntIndex(), duration, 1, function()
        if IsValid(ply) then
            SubHyugaLions_EndBuff(ply)
        end
    end)
end

