-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_scellement_de_feu.lua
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

SWEP.Base      = "ark_swep_base_kenjutsu"
SWEP.PrintName = "Scellement du feu"
SWEP.WorldModel = "models/fire_model/arkaia/itononome/sword_itononome.mdl"
SWEP.ViewModel  = "models/fire_model/arkaia/itononome/sword_itononome.mdl"
SWEP.Spawnable  = true

if SERVER then
    util.AddNetworkString("ARK_ScellementDeFeu_Aura")
    util.AddNetworkString("ARK_ScellementFeu_SPE")
    util.AddNetworkString("ARK_ScellementFeu_Burn")
end

if CLIENT then
    local _speParts  = {}
    local _burnParts = {}

    net.Receive("ARK_ScellementFeu_SPE", function()
        local caster = net.ReadEntity()
        local active = net.ReadBool()
        if not IsValid(caster) then return end

        if active then
            if _speParts[caster] then
                for _, p in ipairs(_speParts[caster]) do
                    if IsValid(p) then p:StopEmission() end
                end
            end
            _speParts[caster] = {}
            local p1 = CreateParticleSystem(caster, "foc_nrp_aurafloor", PATTACH_ABSORIGIN_FOLLOW, 0)
            if IsValid(p1) then table.insert(_speParts[caster], p1) end
            local p2 = CreateParticleSystem(caster, "izox_taijutsu_aura_saiyan_bis_a_oto", PATTACH_ABSORIGIN_FOLLOW, 0)
            if IsValid(p2) then table.insert(_speParts[caster], p2) end
        else
            if _speParts[caster] then
                for _, p in ipairs(_speParts[caster]) do
                    if IsValid(p) then p:StopEmission() end
                end
                _speParts[caster] = nil
            end
        end
    end)

    net.Receive("ARK_ScellementFeu_Burn", function()
        local target = net.ReadEntity()
        local active = net.ReadBool()
        if not IsValid(target) then return end

        if active then
            if IsValid(_burnParts[target]) then _burnParts[target]:StopEmission() end
            _burnParts[target] = CreateParticleSystem(target, "arkaia_21_burning_add_3", PATTACH_ABSORIGIN_FOLLOW, 0)
        else
            if IsValid(_burnParts[target]) then
                _burnParts[target]:StopEmission()
                _burnParts[target] = nil
            end
        end
    end)
end

function SWEP:Deploy()
    local ply = self:GetOwner()
    if not IsValid(ply) then return true end
    if not ply:GetNWBool("InKenjutsu", false) then return false end

    self.NextAttack = CurTime() + 0.3
    return true
end

function SWEP:Holster()
    return true
end

if SERVER then
    function SWEP:DoSlash(attackType)
        local ply = self:GetOwner()
        if not IsValid(ply) then return end

        ply:LagCompensation(true)

        local ab = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetAbility("ark_swep_scellement_de_feu") or {}

        local startPos = ply:GetShootPos()
        local aimVec   = ply:GetAimVector()
        local tr = util.TraceHull({
            start  = startPos,
            endpos = startPos + aimVec * 60,
            filter = ply,
            mins   = Vector(-12, -12, -12),
            maxs   = Vector(12, 12, 12),
            mask   = MASK_SHOT_HULL
        })

        if tr.Hit and IsValid(tr.Entity) and (tr.Entity:IsPlayer() or tr.Entity:IsNPC()) then
            if CombatDamage and CombatDamage.ApplyKenjutsu then
                CombatDamage:ApplyKenjutsu(ply, tr.Entity, 5)
            else
                local d = DamageInfo()
                d:SetDamage(5) d:SetAttacker(ply) d:SetDamageType(DMG_SLASH)
                tr.Entity:TakeDamageInfo(d)
            end
        end

        local eyeAng = ply:EyeAngles()
        eyeAng.p = 0 ; eyeAng.r = 0

        local slashDist   = ab.slashRange   or 150
        local slashRadius = ab.slashRadius  or 90
        local slashDmg    = ab.slashDamage  or 25
        local slashPos    = ply:GetPos() + eyeAng:Forward() * slashDist + Vector(0, 0, 50)

        local forward = eyeAng:Forward()
        local right   = eyeAng:Right()
        local partPos = ply:GetPos() + right * 0.74 + forward * 5.62 + Vector(0, 0, 11.11)

        local part = ents.Create("info_particle_system")
        if IsValid(part) then
            part:SetKeyValue("effect_name", "arkaia_cut_fire_01")
            part:SetPos(partPos)
            part:SetAngles(Angle(42, 22, 170))
            part:Spawn()
            part:Activate()
            part:Fire("Start")
            timer.Simple(0.5, function()
                if IsValid(part) then
                    part:Fire("StopPlayback")
                    part:Remove()
                end
            end)
        end

        ply:EmitSound("kenjutsu/autoattacks/solve_geams_sword_autoattack_0" .. math.random(1, 4) .. ".wav", 70, 100)

        local hitMap = {}
        for _, target in ipairs(ents.FindInSphere(slashPos, slashRadius)) do
            if not IsValid(target) then continue end
            if target == ply then continue end
            if not (target:IsPlayer() or target:IsNPC()) then continue end
            if hitMap[target] then continue end
            if ARK_SWORD_ABILITIES and not ARK_SWORD_ABILITIES:CanBeAffected(target) then continue end
            hitMap[target] = true

            if CombatDamage and CombatDamage.ApplyJutsu then
                CombatDamage:ApplyJutsu(ply, target, slashDmg)
            else
                local d = DamageInfo()
                d:SetDamage(slashDmg) d:SetAttacker(ply) d:SetDamageType(DMG_BURN)
                target:TakeDamageInfo(d)
            end

            if ARK_ApplyBurn and ARK_MakeKatonBurnData then
                ARK_ApplyBurn(target, ply, ARK_MakeKatonBurnData(
                    ab.burnDuration or 8,
                    ab.burnTick     or 1,
                    ab.burnDmgTick  or 6,
                    "scellement_de_feu_m1"
                ))
            end

            target:EmitSound("fire/fireloop1.wav", 65, 110)
        end

        ply:LagCompensation(false)
    end
end

