-- oink.industries
-- lua source: gamemodes/militaryrp/entities/entities/mrp_parachute_ground/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Voile au sol"
ENT.Author = "Paradox MilitaryRP"
ENT.Spawnable = false
ENT.DisableDuplicator = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "ChuteOwner")
	self:NetworkVar("Int", 0, "Motif")
	self:NetworkVar("Float", 0, "LandedAt")
	self:NetworkVar("Float", 1, "ExpiresAt")
	self:NetworkVar("Float", 2, "RepackAt") -- 0 : personne ne rembobine
end

