-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_shoton_block/cl_init.lua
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
    local vecPos = self:GetPos()
    local angAng = self:GetAngles()

    self.eBlock = ClientsideModel("models/arkaia/slayn/968/shoton_slash_sword.mdl")
    if IsValid(self.eBlock) then
        self.eBlock:SetPos(vecPos)
        self.eBlock:SetAngles(angAng)
        self.eBlock:SetParent(self)
        self.eBlock:SetNoDraw(true)
    end

    self.iLerpUp = 0
    self.vecPosLerp = vecPos
    self.angAngLerp = angAng
end

function ENT:Draw()
    self.iLerpUp = math.Approach(self.iLerpUp or 0, 1, FrameTime() * 2)

    if IsValid(self.eBlock) then
        self.vecPosLerp = LerpVector(FrameTime() * 10, self.vecPosLerp, self:GetPos() - Vector(0, 0, 200 * (1 - self.iLerpUp)))
        self.angAngLerp = LerpAngle(FrameTime() * 10, self.angAngLerp, self:GetAngles())

        self.eBlock:SetPos(self.vecPosLerp)
        self.eBlock:SetAngles(self.angAngLerp)
        self.eBlock:DrawModel()
    end
end

function ENT:OnRemove()
    if IsValid(self.eBlock) then
        self.eBlock:Remove()
    end
end

