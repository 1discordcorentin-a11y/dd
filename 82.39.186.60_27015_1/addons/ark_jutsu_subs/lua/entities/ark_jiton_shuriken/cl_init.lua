-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_shuriken/cl_init.lua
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

local MODEL_FUMA = "models/slayn/arkaia/arkaia_shurikenfuma2_2/arkaia_shurikenfuma2_2.mdl"
local MODEL_NORMAL = "models/slayn/arkaia/arkaia_jiton_shuriken/arkaia_jiton_shuriken.mdl"
local SHURIKEN_SCALE = 2

function ENT:Initialize()
    self.CSModel = nil
    self.SpawnTime = RealTime()
    self.SoundLoop = nil

    timer.Simple(0, function()
        if not IsValid(self) then return end
        self:CreateModel()
    end)
end

function ENT:CreateModel()
    local mdl = self:GetFuma() and MODEL_FUMA or MODEL_NORMAL

    self.CSModel = ClientsideModel(mdl)
    if IsValid(self.CSModel) then
        self.CSModel:SetNoDraw(true)

        local mat = Matrix()
        mat:Scale(Vector(SHURIKEN_SCALE, SHURIKEN_SCALE, SHURIKEN_SCALE))
        self.CSModel:EnableMatrix("RenderMultiply", mat)
    end

    self.SoundLoop = CreateSound(self, "solve/jiton_iron_projectile_loop.wav")
    if self.SoundLoop then
        self.SoundLoop:Play()
        self.SoundLoop:ChangeVolume(0.5)
    end
end

function ENT:Think()

end

function ENT:Draw()
    if not IsValid(self.CSModel) then return end

    local pos = self:GetPos()
    local ang = self:GetAngles()

    ang:RotateAroundAxis(ang:Up(), (RealTime() * 720) % 360)

    self.CSModel:SetPos(pos)
    self.CSModel:SetAngles(ang)
    self.CSModel:SetupBones()
    self.CSModel:DrawModel()
end

function ENT:OnRemove()
    if IsValid(self.CSModel) then
        self.CSModel:Remove()
    end

    if self.SoundLoop then
        self.SoundLoop:Stop()
        self.SoundLoop = nil
    end
end

