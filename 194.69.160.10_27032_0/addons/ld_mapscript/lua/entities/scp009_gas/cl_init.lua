-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/scp009_gas/cl_init.lua
-- SCP-009 Red Ice Made by Tyrex --
-- https://steamcommunity.com/id/tyrex_de/ --
-- Made for the Community of ShadowFall334´s SCP Maps --

-- LEAVE THIS FILE ALONE UNLESS YOU KNOW WHAT YOU ARE DOING --

include("shared.lua")

function ENT:Initialize() 
    self.Emitter = ParticleEmitter(self:GetPos()) 
end

function ENT:Think()
    if not IsValid(self.Emitter) then return end
    local elapsed = CurTime() - self:GetNWFloat("StartTime")
    local progress = math.Clamp(elapsed / 7, 0, 1)
    local alpha = math.Clamp(150 * (1 - progress), 0, 150)
    local size = math.Clamp(150 * (1 - progress), 20, 150)
    local part = self.Emitter:Add("particles/smokey", self:GetPos() + Vector(math.random(-50,50), math.random(-50,50), math.random(0,50)))
    if part then
        part:SetDieTime(math.Rand(1, 2))
        part:SetStartAlpha(alpha)
        part:SetEndAlpha(0)
        part:SetStartSize(size)
        part:SetEndSize(size * 0.5)
        part:SetColor(255, 30, 30)
    end
end

function ENT:OnRemove() 
    if IsValid(self.Emitter) then self.Emitter:Finish() end 
end

function ENT:Draw() 
end
