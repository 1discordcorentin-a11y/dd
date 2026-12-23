-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_machinecrate/shared.lua
ENT.Type					= "anim"
ENT.Base					= "base_anim"
ENT.RenderGroup             = RENDERGROUP_OPAQUE
ENT.Spawnable		        =  true
ENT.AdminSpawnable		    =  false

ENT.PrintName		        = "MachineCrate"
ENT.Author					= "ClemensProduction aka Zerochain"
ENT.Information				= "info"
ENT.Category				= "Zeros OilRush"
ENT.Model                   = "models/zerochain/props_oilrush/zor_machinecrate.mdl"

ENT.AutomaticFrameAdvance   = true
ENT.DisableDuplicator		= false


function ENT:SetupDataTables()
	self:NetworkVar( "String", 0, "MachineID" )
	self:NetworkVar( "String", 1, "OccupiedByUser" )

	if(SERVER)then
		self:SetMachineID("nil")
		self:SetOccupiedByUser("nil")
	end
end

