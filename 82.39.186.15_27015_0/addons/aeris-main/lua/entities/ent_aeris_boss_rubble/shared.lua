-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_boss_rubble/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Éboulement de donjon"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "BossID")
	self:NetworkVar("Float", 0, "OpenAt")

	if CLIENT then
		self:NetworkVarNotify("OpenAt", self.OnOpen)
	end
end

