-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/entities/zgo2_pot/shared.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

ENT.Type                    = "anim"
ENT.Base                    = "base_anim"
ENT.AutomaticFrameAdvance   = false
ENT.PrintName               = "Pot"
ENT.Author                  = "ZeroChain"
ENT.Category                = "Zeros GrowOP 2"
ENT.Spawnable               = true
ENT.AdminSpawnable          = false
ENT.Model                   = "models/zerochain/props_growop2/zgo2_pot01.mdl"
ENT.RenderGroup             = RENDERGROUP_BOTH
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "PotID")
	self:NetworkVar("Entity", 0, "Plant")
	self:NetworkVar("Bool", 0, "HasSoil")
	self:NetworkVar("Int", 1, "Water")
	self:NetworkVar("Bool", 1, "IsCramped")
	if (SERVER) then
		self:SetPotID(1)
		self:SetPlant(NULL)
		self:SetHasSoil(false)
		self:SetWater(0)
		self:SetIsCramped(false)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a

function ENT:CanProperty(ply)
    return ply:IsSuperAdmin()
end

function ENT:CanTool(ply, tab, str)
    return ply:IsSuperAdmin()
end

function ENT:CanDrive(ply)
    return false
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9478aecd34313751b9c3c759678f9c2812a750c073795cd99ab38b68b399f0a6

