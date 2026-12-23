-- oink.industries
-- lua source: addons/sunseteasy_hotel/lua/entities/sunseteasy_hotel.lua
-- Hôtel Sunset : un étage (hall visible, collisions de tout l'étage) ou la coque invisible. Posé par lua/sunseteasy_hotel/sv_hotel.lua.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Hôtel (décor)"
ENT.Author = "Sunset EasyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

if SERVER then
    -- self.Modele est donné avant Spawn()
    function ENT:Initialize()
        self:SetModel(self.Modele)
        self:DrawShadow(false)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
            phys:Sleep()
        else
            print("[Hotel] pas de collision pour " .. self.Modele)
        end
    end

    function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end
    function ENT:CanProperty() return false end
    function ENT:CanTool() return false end
else
    function ENT:Initialize()
        -- boîte de tout l'étage : le hall, les ailes et les chambres sont dessinés par cette seule entité
        self:SetRenderBounds(Vector(-668, -250, -2), Vector(668, 250, 126))
    end

    function ENT:Draw(flags)
        local f = SunsetHotel and SunsetHotel.DessinerEtage
        if f then f(self, flags) end
    end
end

