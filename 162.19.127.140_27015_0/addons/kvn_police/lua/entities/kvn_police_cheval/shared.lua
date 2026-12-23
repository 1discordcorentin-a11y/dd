-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_police_cheval/shared.lua



ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Cheval de la gendarmerie"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Siege")
	self:NetworkVar("Entity", 1, "Proprio")
	self:NetworkVar("Int", 0, "Allure")
	self:NetworkVar("Float", 0, "Vitesse")
end

