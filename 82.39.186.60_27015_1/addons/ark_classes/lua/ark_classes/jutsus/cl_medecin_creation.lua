-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_medecin_creation.lua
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

net.Receive("ARK_Class_CreationRenewalActivate", function()
    local ply = net.ReadEntity()
    local level = net.ReadUInt(8)

    if not IsValid(ply) then return end

    ply:EmitSound("ambient/energy/zap" .. math.random(1, 3) .. ".wav", 75, 100, 1, CHAN_AUTO)

    local effectData = EffectData()
    effectData:SetOrigin(ply:GetPos())
    effectData:SetEntity(ply)
    effectData:SetScale(level)
    util.Effect("ark_creation_renewal_aura", effectData)

    if ply.ParticleEmitter then
        local emitter = ParticleEmitter(ply:GetPos())
        if emitter then
            for i = 1, 20 do
                local particle = emitter:Add("slayn/arkaia/arkaia_effects/spark", ply:GetPos() + Vector(0, 0, 40))
                if particle then
                    particle:SetVelocity(VectorRand() * 50)
                    particle:SetLifeTime(0)
                    particle:SetDieTime(2)
                    particle:SetStartAlpha(255)
                    particle:SetEndAlpha(0)
                    particle:SetStartSize(5)
                    particle:SetEndSize(0)
                    particle:SetColor(100, 255, 100)
                    particle:SetGravity(Vector(0, 0, 50))
                end
            end
            emitter:Finish()
        end
    end
end)

local EFFECT_AURA = {}

function EFFECT_AURA:Init(data)
    local ent = data:GetEntity()
    if not IsValid(ent) then return end

    local pos = ent:GetPos() + Vector(0, 0, 40)
    local emitter = ParticleEmitter(pos)
    if not emitter then return end

    for i = 1, 5 do
        local particle = emitter:Add("slayn/arkaia/arkaia_effects/spark", pos + VectorRand() * 30)
        if particle then
            particle:SetVelocity(Vector(0, 0, math.random(20, 40)))
            particle:SetLifeTime(0)
            particle:SetDieTime(1)
            particle:SetStartAlpha(200)
            particle:SetEndAlpha(0)
            particle:SetStartSize(8)
            particle:SetEndSize(0)
            particle:SetColor(100, 255, 100)
            particle:SetGravity(Vector(0, 0, 10))
        end
    end

    emitter:Finish()
end

function EFFECT_AURA:Think()
    return false
end

function EFFECT_AURA:Render()
end

effects.Register(EFFECT_AURA, "ark_creation_renewal_aura")

local EFFECT_DRAIN = {}

function EFFECT_DRAIN:Init(data)
    local ent = data:GetEntity()
    if not IsValid(ent) then return end

    local pos = ent:GetPos() + Vector(0, 0, 40)
    local emitter = ParticleEmitter(pos)
    if not emitter then return end

    for i = 1, 3 do
        local particle = emitter:Add("slayn/arkaia/arkaia_effects/spark", pos + VectorRand() * 20)
        if particle then
            particle:SetVelocity(Vector(0, 0, -math.random(10, 20)))
            particle:SetLifeTime(0)
            particle:SetDieTime(0.8)
            particle:SetStartAlpha(150)
            particle:SetEndAlpha(0)
            particle:SetStartSize(6)
            particle:SetEndSize(0)
            particle:SetColor(100, 100, 255)
            particle:SetGravity(Vector(0, 0, -20))
        end
    end

    emitter:Finish()
end

function EFFECT_DRAIN:Think()
    return false
end

function EFFECT_DRAIN:Render()
end

effects.Register(EFFECT_DRAIN, "ark_chakra_drain_effect")

local EFFECT_HEAL = {}

function EFFECT_HEAL:Init(data)
    local ent = data:GetEntity()
    if not IsValid(ent) then return end

    local pos = data:GetOrigin()
    local emitter = ParticleEmitter(pos)
    if not emitter then return end

    for i = 1, 3 do
        local particle = emitter:Add("slayn/arkaia/arkaia_effects/spark", pos + VectorRand() * 15)
        if particle then
            particle:SetVelocity(VectorRand() * 20)
            particle:SetLifeTime(0)
            particle:SetDieTime(0.5)
            particle:SetStartAlpha(180)
            particle:SetEndAlpha(0)
            particle:SetStartSize(4)
            particle:SetEndSize(0)
            particle:SetColor(150, 255, 150)
        end
    end

    emitter:Finish()
end

function EFFECT_HEAL:Think()
    return false
end

function EFFECT_HEAL:Render()
end

effects.Register(EFFECT_HEAL, "ark_heal_effect")

