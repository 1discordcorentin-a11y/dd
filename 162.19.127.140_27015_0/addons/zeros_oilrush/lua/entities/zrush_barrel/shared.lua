-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_barrel/shared.lua
ENT.Type					= "anim"
ENT.Base					= "base_anim"
ENT.RenderGroup             = RENDERGROUP_OPAQUE
ENT.Spawnable		        =  true
ENT.AdminSpawnable		    =  false

ENT.PrintName		        = "Barrel"
ENT.Author					= "ClemensProduction aka Zerochain"
ENT.Information				= "info"
ENT.Category				= "Zeros OilRush"
ENT.Model                   = "models/zerochain/props_oilrush/zor_barrel.mdl"

ENT.AutomaticFrameAdvance   = true
ENT.DisableDuplicator		= false

function ENT:SetupDataTables()
	self:NetworkVar( "Float", 0, "Oil" )
	self:NetworkVar( "Float", 1, "Fuel" )

	self:NetworkVar( "Int",0,"FuelTypeID")

	if(SERVER)then
		self:SetFuelTypeID(0)
        self:SetOil(0)
	    self:SetFuel(0)
	end
end

