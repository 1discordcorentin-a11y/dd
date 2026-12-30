-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/jutsu_lance_raiton/cl_init.lua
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

local LANCE_MODEL = "models/arkaia/slayn/742/raiton/chidory_eiso.mdl"
local LANCE_SCALE = 1
-- Décalage d'angle si la lance ne pointe pas dans le sens du déplacement
local ANGLE_OFFSET = Angle(0, 0, 0)

function ENT:Initialize()
    self.CSModel = nil

    timer.Simple(0, function()
        if not IsValid(self) then return end

        self.CSModel = ClientsideModel(LANCE_MODEL)
        if IsValid(self.CSModel) then
            self.CSModel:SetNoDraw(true)
            if LANCE_SCALE ~= 1 then
                local m = Matrix()
                m:Scale(Vector(LANCE_SCALE, LANCE_SCALE, LANCE_SCALE))
                self.CSModel:EnableMatrix("RenderMultiply", m)
            end
        end

        -- Trail électrique le long de la lance
        ParticleEffectAttach("arkaia_raiton_chidori", PATTACH_ABSORIGIN_FOLLOW, self, 0)
    end)
end

function ENT:Draw()
    if not IsValid(self.CSModel) then return end

    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Up(),      ANGLE_OFFSET.y)
    ang:RotateAroundAxis(ang:Right(),   ANGLE_OFFSET.p)
    ang:RotateAroundAxis(ang:Forward(), ANGLE_OFFSET.r)

    self.CSModel:SetPos(self:GetPos())
    self.CSModel:SetAngles(ang)
    self.CSModel:SetupBones()
    self.CSModel:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.CSModel) then
        self.CSModel:Remove()
    end
    self:StopParticles()
end

