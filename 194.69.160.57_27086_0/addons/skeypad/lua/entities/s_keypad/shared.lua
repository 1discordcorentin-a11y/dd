-- oink.industries
-- lua source: addons/skeypad/lua/entities/s_keypad/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Keypad"
ENT.Author = "Stromic"
ENT.Category = "Keypad" 
ENT.Spawnable = false
ENT.IsKeypad = true

function ENT:SetupDataTables()
	self:NetworkVar("Int",0,"State")
	self:NetworkVar("Entity",1,"owning_ent")
	self:NetworkVar("Bool", 0, "Persisted")
end

function ENT:SendCommand() -- To prevent errors casued by the old keypad.
end

function ENT:IsPermaKeypad()
	return SERVER and self.pid or self:GetPersisted()
end
