-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_poigne_singe/shared.lua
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

ENT.PrintName = "Poigne du Singe"
ENT.Type     = "anim"
ENT.Base     = "base_anim"
ENT.Category = "Arkaia | Fuinjutsu"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ENT.Model = "models/slayn/arkaia/arkaia_mainsinge/arkaia_mainsinge.mdl"
ENT.Damage = 100
ENT.Duration = 2
ENT.MaxEmergeDuration = 1
ENT.MaxGoBackDuration = 1
ENT.BaseDuration = 3
ENT.AnimRefDuration = 1.5  
ENT.TranslationPosZ = -350

function ENT:SetupDataTables()
    self:NetworkVar("Bool",   0, "IsAttached")
    self:NetworkVar("Float",  0, "Duration")
    self:NetworkVar("Entity", 0, "Target")
end

function ENT:Initialize()
    self:SetModel(self.Model)
    self:SetIsAttached(true)
    self.CreationTime = CurTime()
    self:SetDuration(self.Duration)

    if SERVER then
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:DrawShadow(false)
        timer.Simple(0.4, function()
            if IsValid(self) then
                self:EmitSound("slayn/arkaia/arkaia_battle/taijutsu3.wav", 85, 100)
            end
        end)
    end

    if CLIENT then
        self.handModel = ClientsideModel(self.Model)
        if IsValid(self.handModel) then
            self.handModel:SetParent(self)
            self.handModel:SetLocalPos(Vector(0, 0, 0))
            self.handModel:SetLocalAngles(Angle(0, 0, 0))
            self.handModel:SetModelScale(2)
            self.handModel:SetNoDraw(true)

            self.handModel.Matrix = Matrix()
            self.handModel.Matrix:SetTranslation(Vector(0, 0, self.TranslationPosZ))
            self.handModel:EnableMatrix("RenderMultiply", self.handModel.Matrix)

            local seq = self.handModel:LookupSequence("d53_ninjutsu_d53nj3_hand_l_attack")
            if seq and seq >= 0 then
                self.handModel:ResetSequence(seq)
            end

            self.Particle = CreateParticleSystem(self.handModel, "arkaia_circle_tourbillon_2", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 10))
        end
        self.StartRemove = false
    end
end

function ENT:DrawTranslucent()
    if not IsValid(self.handModel) then return end

    local timeElapsed = CurTime() - (self.CreationTime or CurTime())
    local totalDuration = self:GetDuration()
    local timeRemaining = totalDuration - timeElapsed

    local emergeDuration = math.min(self.MaxEmergeDuration, totalDuration * 0.7)
    local goBackDuration = math.min(self.MaxGoBackDuration, totalDuration * 0.3)

    local power
    local isGoingBack = false
    if timeElapsed < emergeDuration then
        power = math.ease.OutCirc(timeElapsed / emergeDuration)
    elseif timeRemaining > goBackDuration then
        power = math.ease.OutCirc(1)
    else
        isGoingBack = true
        local goBackProgress = 1 - (timeRemaining / goBackDuration)
        power = math.ease.OutCirc(0.9) - (math.ease.InCirc(goBackProgress) * 1)
    end

    if self.handModel:GetCycle() > 0.95 then
        self.handModel:SetCycle(0.95)
    end

    local rate = self.BaseDuration / self.AnimRefDuration
    self.handModel:SetPlaybackRate(rate)
    self.handModel:FrameAdvance()

    self.handModel.Matrix:SetTranslation(Vector(0, 0, self.TranslationPosZ + 200 * power))
    self.handModel:EnableMatrix("RenderMultiply", self.handModel.Matrix)
    self.handModel:SetupBones()
    self.handModel:DrawModel()

    if isGoingBack and not self.StartRemove then
        if IsValid(self.Particle) then
            self.Particle:StopEmission()
        end
        self.StartRemove = true
    end
end

function ENT:OnRemove()
    if IsValid(self.handModel) then self.handModel:Remove() end
    if IsValid(self.Particle) then
        self.Particle:StopEmissionAndDestroyImmediately()
    end
end

