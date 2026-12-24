-- oink.industries
-- lua source: addons/led-screens/lua/entities/gb_rp_sign_wire/shared.lua
ENT.Type = "anim"
-- La base Wire peut être enregistrée après cette entité au démarrage.
local hasWireBase = scripted_ents.GetStored("base_wire_entity")
	or file.Exists("entities/base_wire_entity.lua", "LUA")
	or file.Exists(SERVER and "entities/base_wire_entity/init.lua" or "entities/base_wire_entity/cl_init.lua", "LUA")
ENT.Base = hasWireBase and "base_wire_entity" or "base_gmodentity"
ENT.PrintName = "Spawned Sign Wire"
ENT.WireDebugName	= "LED Screen"
ENT.Author = "Mac"
ENT.Spawnable = false
ENT.AdminSpawnable = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Text")
	self:NetworkVar("Vector", 0, "TColor")
	self:NetworkVar("Int", 0, "Type")
	self:NetworkVar("Int", 1, "Speed")
	self:NetworkVar("Int", 2, "Wide")
	self:NetworkVar("Int", 3, "On")
	self:NetworkVar("Int", 4, "FX")
end

