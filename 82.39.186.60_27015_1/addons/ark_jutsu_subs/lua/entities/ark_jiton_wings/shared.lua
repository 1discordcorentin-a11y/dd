-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_jiton_wings/shared.lua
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
ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Jiton Wings"
ENT.Category = "Arkaia | Jiton"
ENT.Spawnable = false

ENT.MaxAcceleration = 10
ENT.Speed = 2000
ENT.MaxSpeed = 1500
ENT.DashVelocity = 500

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "Stamp")
    self:NetworkVar("Float", 1, "Duration")
    self:SetDuration(5)

    self:NetworkVarNotify("Duration", function(s, n, old, new)
        if SERVER then
            SafeRemoveEntityDelayed(self, new)
        end
    end)
end

function ENT:Initialize()
    self:SetStamp(CurTime())
    self:SetModel("models/slayn/arkaia/arkaia_jintonaile/arkaia_jintonaile.mdl")
    self:SetModelScale(2)
    self:DrawShadow(false)

    if SERVER then
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
    end

    self.Progress = 0
    self:ResetSequence("aileatk")
    timer.Simple(2, function()
        if IsValid(self) then self:ResetSequence("aileidle") end
    end)
end

function ENT:Think()
    local owner = self:GetOwner()

    if not IsValid(owner) or not owner:Alive() then
        if SERVER then self:Remove() end
        return
    end

    local velocity = owner:GetVelocity():Length()

    if CLIENT then
        local cycle = 0
        if velocity > 300 then
            cycle = (CurTime() * 0.4) % 1
            self:SetCycle(cycle)
        else
            cycle = CurTime() % 1
            self:SetCycle(cycle)
        end
        if not self.LastCycle then self.LastCycle = cycle end
        if (self.LastCycle < 0.85 and cycle >= 0.85) and velocity > 300 then
            self:EmitSound("slayn/arkaia/arkaia_jutsu_futon/futon5.wav", 75, 100, 0.4)
        end
        self.LastCycle = cycle
    end

    if SERVER then
        self:NextThink(CurTime())
        return true
    end
end

function ENT:OnRemove()
    if CLIENT then return end

    local owner = self:GetOwner()
    if IsValid(owner) then
        self:EmitSound("slayn/arkaia/arkaia_jutsu_futon/futon5.wav", 120)
        owner:SetMoveType(MOVETYPE_WALK)
    end
end

function ENT:Draw()
    if (self.Progress or 0) < 1 then
        self.Progress = (self.Progress or 0) + FrameTime()
    end

    if self:GetCycle() > 0.95 then
        self:SetCycle(0)
    end

    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    local boneID = owner:LookupBone("ValveBiped.Bip01_Spine2")
    if not boneID then return end

    local pos, boneAng = owner:GetBonePosition(boneID)
    boneAng:RotateAroundAxis(boneAng:Forward(), 90)
    boneAng:RotateAroundAxis(boneAng:Right(), -90)

    local ang = Angle(boneAng.p, owner:EyeAngles().y, boneAng.r)
    self:SetPos(pos + ang:Forward() * 5)
    self:SetAngles(ang)
    self:FrameAdvance()

    render.SetBlend(self.Progress or 0)
    self:DrawModel()
    render.SetBlend(1)
end

