-- oink.industries
-- lua source: addons/[wire]_wire_6ffacfd/lua/entities/gmod_wire_egp_hud/shared.lua
ENT.Type           = "anim"
ENT.Base           = "base_wire_entity"

ENT.PrintName      = "Wire EGP HUD"
ENT.Author         = "Divran"
ENT.Contact        = "Divran @ Wiremod"
ENT.Purpose        = "EGP Hud"
ENT.Instructions   = "WireLink To E2"

ENT.Spawnable      = false
ENT.IsEGP = true


function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Resolution")
end
