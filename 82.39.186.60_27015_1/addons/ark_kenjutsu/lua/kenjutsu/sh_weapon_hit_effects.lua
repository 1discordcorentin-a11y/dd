-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/sh_weapon_hit_effects.lua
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

AddCSLuaFile()

if SERVER then
    util.AddNetworkString("ARK_WeaponHitEffect")
end

ARK_WEAPON_EFFECTS = ARK_WEAPON_EFFECTS or {}
ARK_WEAPON_EFFECTS.Registry = ARK_WEAPON_EFFECTS.Registry or {}

function ARK_WEAPON_EFFECTS.Register(weaponClass, effectDef)
    if not weaponClass or not effectDef or not effectDef.id then return end

    ARK_WEAPON_EFFECTS.Registry[weaponClass] = ARK_WEAPON_EFFECTS.Registry[weaponClass] or {}
    ARK_WEAPON_EFFECTS.Registry[weaponClass][effectDef.id] = effectDef
end

function ARK_WEAPON_EFFECTS.GetEffects(weaponClass)
    return ARK_WEAPON_EFFECTS.Registry[weaponClass] or {}
end

if SERVER then

    local _Stacks = {}

    local function GetStackKey(attacker, target, effectId)
        return attacker:EntIndex() .. "_" .. target:EntIndex() .. "_" .. effectId
    end

    function ARK_WEAPON_EFFECTS.GetStacks(attacker, target, effectId)
        local key = GetStackKey(attacker, target, effectId)
        return _Stacks[key] or 0
    end

    function ARK_WEAPON_EFFECTS.AddStack(attacker, target, effectId, maxStacks)
        local key = GetStackKey(attacker, target, effectId)
        _Stacks[key] = math.min((_Stacks[key] or 0) + 1, maxStacks or 99)
        return _Stacks[key]
    end

    function ARK_WEAPON_EFFECTS.ClearStacks(attacker, target, effectId)
        local key = GetStackKey(attacker, target, effectId)
        _Stacks[key] = nil
    end

    function ARK_WEAPON_EFFECTS.ProcessPreHit(attacker, target, damage, weapon)
        if not IsValid(weapon) then return damage end
        local effects = ARK_WEAPON_EFFECTS.GetEffects(weapon:GetClass())

        for _, effect in pairs(effects) do
            if effect.fnPreHit then
                local result = effect.fnPreHit(attacker, target, damage, weapon)
                if result == nil or result == false then
                    return nil
                end
                damage = result
            end
        end

        return damage
    end

    function ARK_WEAPON_EFFECTS.ProcessOnHit(attacker, target, damage, weapon)
        if not IsValid(weapon) then return end
        local effects = ARK_WEAPON_EFFECTS.GetEffects(weapon:GetClass())

        for _, effect in pairs(effects) do
            if effect.fnOnHit then

                if effect.stackable then
                    local stacks = ARK_WEAPON_EFFECTS.AddStack(attacker, target, effect.id, effect.maxStacks or 5)

                    effect.fnOnHit(attacker, target, damage, weapon, stacks)
                else
                    effect.fnOnHit(attacker, target, damage, weapon, 1)
                end
            end
        end
    end

    -- Toutes les charges ou ce joueur est attaquant ou cible.
    local function ViderCharges(ply)
        local eidx = ply:EntIndex()
        for key, _ in pairs(_Stacks) do
            if string.find(key, "_" .. eidx .. "_", 1, true) or string.StartWith(key, eidx .. "_") then
                _Stacks[key] = nil
            end
        end
    end

    hook.Add("PlayerDeath", "ARK_WeaponEffects_CleanupDeath", ViderCharges)

    -- 18/12 (N15 n.9) : les charges sont rangees par numero d'entite ; un joueur qui part laissait les siennes au suivant
    -- qui reprend son numero (Samehada deja a 5 charges). Nom hors prefixe ARK_/Ark_/NRP_ : ces departs-la sont differes
    -- et recoivent une copie ou IsValid est faux.
    hook.Add("PlayerDisconnected", "KenEffetsArmes_ChargesDepart", ViderCharges)
end

ARK_WEAPON_EFFECTS.Register("ark_swep_samehada", {
    id = "samehada_chakra_drain",
    stackable = true,
    maxStacks = 5,
    fnOnHit = function(attacker, target, damage, weapon, stacks)
        if not IsValid(target) or not target:IsPlayer() then return end

        -- 18/12 (avis de l'Audit) : le vol passe par ARK_TryStealChakra. Ecrit en direct, il passait a travers les
        -- protections (ARK_PreChakraSteal, garde de la Chastiefol, mode staff). Memes quantites : la cible perd
        -- 10 + 5 par charge (au plus ce qu'elle a), le porteur en recoit la moitie, bornee a son vrai maximum.
        if SERVER and ARK_TryStealChakra then
            ARK_TryStealChakra(attacker, target, 10 + (stacks * 5), 0.5)
        end
    end
})

ARK_WEAPON_EFFECTS.Register("ark_swep_kubikiribocho", {
    id = "kubikiri_execute",
    fnPreHit = function(attacker, target, damage, weapon)
        if not IsValid(target) or not target:IsPlayer() then return damage end
        local hp = target:GetNWInt("Ark_HP", 100)
        local maxHP = target:GetNWInt("Ark_MaxHP", 100)
        if hp < maxHP * 0.5 then
            return damage * 1.3
        end
        return damage
    end
})

ARK_WEAPON_EFFECTS.Register("ark_swep_nuibari", {
    id = "nuibari_slow",
    stackable = true,
    maxStacks = 3,
    fnOnHit = function(attacker, target, damage, weapon, stacks)
        if not ARK_EstCibleCombat(target) then return end
        if SERVER and stacks >= 3 and ARK_CC and ARK_CC.Add then
            ARK_CC.Add(target, "root", "nuibari_stitch", 1.5, attacker)
            ARK_WEAPON_EFFECTS.ClearStacks(attacker, target, "nuibari_slow")
            target:EmitSound("slayn/arkaia/arkaia_physics_body/body_medium_impact_hard5.wav", 75, 100)
        end
    end
})

ARK_WEAPON_EFFECTS.Register("ark_swep_kiba", {
    id = "kiba_lightning",
    fnOnHit = function(attacker, target, damage, weapon, stacks)
        if not ARK_EstCibleCombat(target) then return end
        if SERVER then

            if math.random() < 0.25 then
                if ARK_CC and ARK_CC.Add then
                    ARK_CC.Add(target, "stun", "kiba_shock", 0.5, attacker)
                end
                target:EmitSound("ambient/energy/zap" .. math.random(1, 3) .. ".wav", 70, 120)
            end
        end
    end
})

ARK_WEAPON_EFFECTS.Register("ark_swep_shibuki", {
    id = "shibuki_explosion",
    -- report-bug #46 (Kanban #1209), 22/12 : l'Explosion critique (x2, une chance sur 5) part aussi sur les coups
    -- d'epee contre un JOUEUR. Ces coups passent par CombatDamage:ApplyKenjutsu, sans TakeDamageInfo : le crochet
    -- EntityTakeDamage de sh_sword_passives.lua (borne a la lame par eab591e31) ne les voyait jamais. ProcessPreHit
    -- n'est appele que par les coups d'epee (DoSlash, M1 Katana d'ark_toshi), jamais par une technique, et seulement
    -- sur un joueur ou un mannequin (ARK_EstCibleCombat) ; le reste (PNJ, invocations) garde le tirage de
    -- EntityTakeDamage, qui les exclut a son tour : un seul tirage par coup.
    -- Le message et l'explosion attendent le coup passe (fnOnHit) : un coup pare ou absorbe n'annonce rien.
    fnPreHit = function(attacker, target, damage, weapon)
        weapon.ArkShibukiExplosion = nil   -- ProcessPreHit ne passe qu'une arme valide
        if not IsValid(target) then return damage end
        if math.random(1, 5) ~= 1 then return damage end
        weapon.ArkShibukiExplosion = target
        return damage * 2
    end,
    fnOnHit = function(attacker, target, damage, weapon, stacks)
        if not IsValid(target) or not IsValid(weapon) then return end
        if SERVER and weapon.ArkShibukiExplosion == target then
            weapon.ArkShibukiExplosion = nil
            local effectdata = EffectData()
            effectdata:SetOrigin(target:GetPos() + Vector(0, 0, 40))
            util.Effect("Explosion", effectdata)
            if IsValid(attacker) and attacker:IsPlayer() then
                attacker:ChatPrint("💥 Shibuki : Explosion critique (x2 Dégâts) !")
            end
        end
        if SERVER and weapon.ComboIsFinisher then

            local pos = target:GetPos()
            local radius = 200
            for _, ent in ipairs(ents.FindInSphere(pos, radius)) do
                if ARK_EstCibleCombat(ent) and ent ~= attacker and ent ~= target and ent:Alive() then
                    if CombatDamage and CombatDamage.Apply then
                        CombatDamage:Apply(ent, damage * 0.3, "kenjutsu", attacker)
                    end
                end
            end
            util.ScreenShake(pos, 10, 10, 0.5, radius)
            target:EmitSound("ambient/explosions/explode_4.wav", 85, 100)
        end
    end
})

ARK_WEAPON_EFFECTS.Register("ark_swep_shinobu_no_kata", {
    id = "shinobu_hit_victim_fx",
    fnOnHit = function(attacker, target, damage, weapon, stacks)
        if not SERVER then return end
        if not IsValid(target) or not target:IsPlayer() or not target:Alive() then return end

        net.Start("ARK_WeaponHitEffect")
        net.WriteUInt(1, 8)
        net.WriteEntity(target)
        net.SendPVS(target:GetPos())
    end,
})

if CLIENT then
    local FX_SHINOBU_VICTIM = 1

    net.Receive("ARK_WeaponHitEffect", function()
        local fxType = net.ReadUInt(8)
        if fxType ~= FX_SHINOBU_VICTIM then return end

        local target = net.ReadEntity()
        if not IsValid(target) or not target:IsPlayer() or not target:Alive() then return end

        target:SetupBones()

        local relMid = target:OBBCenter()
        if relMid:Length() < 4 then
            relMid = Vector(0, 0, 36)
        end

        ParticleEffect("arkaia_swordhit_blood_2", relMid, angle_zero, target)
        ParticleEffect("arkaia_swordhit_add_2", relMid, angle_zero, target)

        local love = CreateParticleSystem(target, "arkaia_love_slashes_parent", PATTACH_ABSORIGIN_FOLLOW, 0, relMid)
        if love then
            if love.StartEmission then love:StartEmission() end
            timer.Simple(0.2, function()
                if not IsValid(love) then return end
                if love.StopEmissionAndDestroyImmediately then
                    love:StopEmissionAndDestroyImmediately()
                elseif love.StopEmission then
                    love:StopEmission(false, true)
                end
            end)
        end
    end)
end

-- ─── Saignement Jashin ──────────────────────────────────────────────────────
-- Saignement CONSTANT sur chaque M1/M2 des lames de Jashin. Valeurs lues live
-- depuis la config (bleedTickDamage/bleedTickRate/bleedDuration) -> tunables au
-- panel equilibrage. Le coup special reutilise ARK_JASHIN_APPLY_BLEED avec les
-- cles specialBleed* (voir sv_jashin_ritual). Chaque tick passe par
-- CombatDamage:ApplyKenjutsu => LIFESTEAL/vampirisme + Ark_EquipBleedDamageMult
-- (Talisman Jashin) s'appliquent automatiquement.
if SERVER then include("ark_sv_blocs/kenjutsu/sh_weapon_hit_effects.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/kenjutsu/sh_weapon_hit_effects.lua, plus envoyee aux joueurs



