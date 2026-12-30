-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_hoshigaki_hamecon/cl_init.lua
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

function ENT:Initialize()
    self.sharkModel = ClientsideModel("models/slayn/arkaia/arkaia_shark/arkaia_shark.mdl")
    if IsValid(self.sharkModel) then
        self.sharkModel:SetModelScale(0.25)
        self.sharkModel:SetMaterial("geams/slayn/arkaia/jutsu_rework/material_shark")
        self.sharkModel:SetNoDraw(true)
    end

    self.GroundParticle = CreateParticleSystem(self, "arkaia_aura_02_ground", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, -50))

    self.SwimTime = 0
    self.LerpedAng = self:GetAngles()
    self.OriginPos = self:GetPos()
end

-- Volontairement vide : l'entite doit rester dans le leaf system pour etre
-- interpolee (pas de SetNoDraw serveur), sans rien dessiner de plus qu'avant.
function ENT:DrawTranslucent()
end

-- Code dormant : sous EF_NODRAW ce DrawTranslucent ne tournait jamais en prod,
-- le requin ClientsideModel n'a donc jamais ete visible. Conserve, non appele.
function ENT:_DrawTranslucentDormant()
    local target = self:GetTrappedTarget()
    if not IsValid(self.sharkModel) then return end

    self.SwimTime = (self.SwimTime or 0) + FrameTime()

    local swimOffsetX = math.sin(self.SwimTime * 3) * 15
    local swimOffsetZ = math.sin(self.SwimTime * 6) * 5

    if IsValid(target) then
        -- Alpha borne a 1 : FrameTime() * 20 vaut deja 1,0 a 20 images/s, et le
        -- DEPASSE en dessous. Le lissage franchit alors sa cible puis revient :
        -- ca oscille au lieu de glisser, precisement quand le jeu rame.
        self.OriginPos = LerpVector(math.min(FrameTime() * 20, 1), self.OriginPos or target:GetPos(), target:GetPos())
    end

    local targetAngle = Angle(-80, 90, 90)
    if IsValid(target) then
        local eyeAng = target:EyeAngles()
        eyeAng.p = 0
        eyeAng.r = 0
        targetAngle = eyeAng + Angle(-80, 90, 90)
    end

    self.LerpedAng = LerpAngle(math.min(FrameTime() * 20, 1), self.LerpedAng or targetAngle, targetAngle)

    local finalPos = self.OriginPos + Vector(swimOffsetX, 0, 35 + swimOffsetZ)

    self.sharkModel:SetPos(finalPos)
    self.sharkModel:SetAngles(self.LerpedAng)
    self.sharkModel:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.sharkModel) then
        self.sharkModel:Remove()
    end
    if IsValid(self.GroundParticle) then
        self.GroundParticle:StopEmission()
    end
end

function ENT:Draw() end

