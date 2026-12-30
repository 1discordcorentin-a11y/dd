-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_shoton_spikes/cl_init.lua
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

include("shared.lua")

local SPIKE_MODELS = {
    "models/forci_props/swtor/ilum_depositcrystal_purple03.mdl",
    "models/forci_props/swtor/ilum_depositcrystal_purple03.mdl",
    "models/forci_props/swtor/ilum_depositcrystal_purple03.mdl",
    "models/ark_s_custom_assets_ark_g/crystal01_kg.mdl",
    "models/ark_s_custom_assets_ark_g/crystal01_kg.mdl",
}

local MIN_SCALE = 0.8
local MAX_SCALE = 2.5
local ANIM_DELAY = 0.05

-- Vector scratch pour SetTranslation (la valeur est copiee par la matrice)
local TRANS_VEC = Vector()

function ENT:Initialize()
    self.SpikeData = {}

    for i = 1, self.SpikeCount do
        local spike = {}
        local model = SPIKE_MODELS[math.random(1, #SPIKE_MODELS)]

        spike.Model = ClientsideModel(model)
        if not IsValid(spike.Model) then continue end
        spike.Model:SetParent(self)

        local offset = (i - 1) * self.SpikeSpacing
        local worldPos = self:GetPos() + self:GetForward() * offset

        local groundTrace = util.TraceLine({
            start = worldPos + Vector(0, 0, 200),
            endpos = worldPos - Vector(0, 0, 1000),
            filter = {self},
            mask = MASK_SOLID
        })

        local groundPos = groundTrace.Hit and groundTrace.HitPos or worldPos
        if model == "models/forci_props/swtor/ilum_depositcrystal_purple03.mdl" then
            groundPos.z = groundPos.z + 25
        end
        spike.GroundPos = groundPos

        local pitch = 15 + math.Rand(-20, 20)
        local yaw = math.Rand(-60, 60)
        local roll = math.Rand(-10, 10)
        spike.Model:SetLocalAngles(Angle(pitch, yaw, roll))

        local scaleProgress = (i - 1) / math.max(1, self.SpikeCount - 1)
        spike.Scale = Lerp(scaleProgress, MIN_SCALE, MAX_SCALE)
        spike.Model:SetModelScale(spike.Scale)

        spike.Progress = 0
        spike.StartTime = CurTime() + (i - 1) * ANIM_DELAY
        spike.ParticleUsed = false
        spike.ShouldRetract = false
        spike.RetractStartTime = 0
        spike.IsRetracting = false

        spike.Matrix = Matrix()
        spike.Matrix:SetTranslation(Vector(0, 0, -300))
        spike.Model:EnableMatrix("RenderMultiply", spike.Matrix)

        table.insert(self.SpikeData, spike)
    end

    local duration = self:GetDuration()
    if duration <= 0 then duration = 5 end

    timer.Simple(math.max(0, duration - 2), function()
        if not IsValid(self) or not self.SpikeData then return end

        for i, spike in ipairs(self.SpikeData) do
            if IsValid(spike.Model) then
                spike.ShouldRetract = true
                spike.RetractStartTime = CurTime() + (i - 1) * ANIM_DELAY
            end
        end

        timer.Simple(2, function()
            if not IsValid(self) or not self.SpikeData then return end
            for _, spike in ipairs(self.SpikeData) do
                if IsValid(spike.Model) then
                    SafeRemoveEntity(spike.Model)
                end
            end
            self.SpikeData = {}
        end)
    end)
end

function ENT:Draw()
    if not self.SpikeData then return end

    local currentTime = CurTime()

    for _, spike in ipairs(self.SpikeData) do
        if not IsValid(spike.Model) then continue end

        spike.Model:SetPos(spike.GroundPos)

        if spike.ShouldRetract and currentTime >= spike.RetractStartTime and not spike.IsRetracting then
            spike.IsRetracting = true
            spike.RetractProgress = 0
            spike._grownSettled = false -- reset au basculement de phase
        end

        if spike.IsRetracting then
            -- guard par phase : matrice figee apres la derniere application a power=1
            if not spike._retractSettled then
                spike.RetractProgress = math.min(1, (currentTime - spike.RetractStartTime) * 5)
                local retractPower = math.ease.InCirc(spike.RetractProgress)

                local undergroundDepth = 250
                local modelScale = spike.Model:GetModelScale() or 1
                local maxRise = (undergroundDepth - 60 + (modelScale * 10))

                TRANS_VEC:SetUnpacked(0, 0, -undergroundDepth + maxRise * (1 - retractPower))
                spike.Matrix:SetTranslation(TRANS_VEC)
                spike.Model:EnableMatrix("RenderMultiply", spike.Matrix)

                if spike.RetractProgress >= 1 then
                    spike._retractSettled = true
                end
            end

        elseif currentTime >= spike.StartTime then

            if not spike.ParticleUsed then
                local particleOffset = Vector(0, 0, 0)
                if spike.Model:GetModel() == "models/forci_props/swtor/ilum_depositcrystal_purple03.mdl" then
                    particleOffset = Vector(0, 0, -20)
                end

                spike.Particle = CreateParticleSystem(spike.Model, "arkaia_explo_pink_pikes", PATTACH_ABSORIGIN_FOLLOW, nil, particleOffset)
                timer.Simple(0.1, function()
                    if IsValid(spike.Particle) then
                        spike.Particle:StopEmission()
                    end
                end)

                spike.ParticleUsed = true
            end

            -- guard par phase : matrice figee apres la derniere application a power=1
            if not spike._grownSettled then
                spike.Progress = math.min(1, (currentTime - spike.StartTime) * 5)
                local power = math.ease.OutCirc(spike.Progress)

                local undergroundDepth = 100
                local modelScale = spike.Model:GetModelScale() or 1
                local maxRise = (undergroundDepth - 60 + (modelScale * 10))

                TRANS_VEC:SetUnpacked(0, 0, -undergroundDepth + maxRise * power)
                spike.Matrix:SetTranslation(TRANS_VEC)
                spike.Model:EnableMatrix("RenderMultiply", spike.Matrix)

                if spike.Progress >= 1 then
                    spike._grownSettled = true
                end
            end
        end

        spike.Model:DrawModel()
    end
end

function ENT:OnRemove()
    if self.SpikeData then
        for _, spike in ipairs(self.SpikeData) do
            if IsValid(spike.Model) then
                SafeRemoveEntity(spike.Model)
            end
        end
        self.SpikeData = {}
    end
end

