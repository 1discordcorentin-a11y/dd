-- oink.industries
-- lua source: addons/slownls_atm/lua/entities/slownls_atm_money.lua
--[[  
    Addon: ATM
    By: SlownLS
]]

AddCSLuaFile()

ENT.Base = "base_anim"
ENT.Type = "anim"
ENT.PrintName = "Money"
ENT.Category = "SlownLS | ATM"
ENT.Spawnable = true

if ( SERVER ) then
    function ENT:Initialize()
        self:SetName("SlownLS ATM - Money")
        self:SetModel("models/props/cs_assault/money.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NOCLIP)
        self:SetUseType(SIMPLE_USE)
        self:PhysWake()

        self.boolMove = true
    end

    function ENT:Use(_, pPlayer)
        if ( self.boolMove ) then return end
        self.parent:CreateAnim("idle", 1)

        SlownLS.ATM.Config.AddMoney(pPlayer, self.intAmount or 0)

        self:Remove()
    end

    function ENT:Think()
        if ( not self.boolMove ) then return end
        self:Move()
    end

    function ENT:Move()
        if ( not IsValid(self.parent) ) then return end
        
        self:SetVelocity(self:GetVelocity() * - 1)
        
        timer.Simple(.1, function()
            if( not IsValid(self) ) then return end
            if( not IsValid(self.parent) ) then return end
            self:SetVelocity(self:GetRight() * 5)
        end)

        if ( timer.Exists("SlownLS:ATM:Money:" .. self:EntIndex()) ) then return end

        timer.Create("SlownLS:ATM:Money:" .. self:EntIndex(), 2, 1, function()
            if ( not IsValid(self) ) then return end

            self.boolMove = false 

            self:SetMoveType(MOVETYPE_NONE)
        end)
    end

    return
end

