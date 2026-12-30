-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_senju_scroll/cl_init.lua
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

local SCROLL_MODEL = "models/slayn/arkaia/arkaia_parchemin_inkuton/arkaia_parchemin_inkuton.mdl"

function ENT:Initialize()
    self.CSModel = nil

    timer.Simple(0, function()
        if not IsValid(self) then return end

        self.CSModel = ClientsideModel(SCROLL_MODEL)
        if IsValid(self.CSModel) then
            self.CSModel:SetNoDraw(true)
            self.CSModel:SetModelScale(1.2, 0)
        end

        ParticleEffectAttach("arkaia_shuriken_aura_01zz_2", PATTACH_ABSORIGIN_FOLLOW, self, 0)
    end)
end

function ENT:Draw()
    if not IsValid(self.CSModel) then return end

    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Right(), 90)
    ang:RotateAroundAxis(ang:Up(), (RealTime() * 540) % 360)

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

