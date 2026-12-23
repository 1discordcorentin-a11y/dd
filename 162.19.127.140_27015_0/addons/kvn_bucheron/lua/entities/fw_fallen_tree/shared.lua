-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_fallen_tree/shared.lua
local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_base"
ENT.PrintName = FW.L("ent_fallen")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH


ENT.MaxZones = 3

function ENT:SetupFWData()
	self:NetworkVar("String", 0, "Species")
	self:NetworkVar("Bool", 0, "Landed")
	self:NetworkVar("Int", 0, "ZoneMask")
	self:NetworkVar("Int", 1, "ZoneCount")
	self:NetworkVar("Int", 2, "Variant")
	self:NetworkVar("Float", 0, "Length")
	self:NetworkVar("Float", 1, "FallStart")
	self:NetworkVar("Float", 2, "TreeYaw")
	self:NetworkVar("Float", 3, "Cut1")
	self:NetworkVar("Float", 4, "Cut2")
	self:NetworkVar("Float", 5, "Cut3")
	self:NetworkVar("Vector", 0, "BasePos")
end

function ENT:TrunkRadius()
	local def = FW.SpeciesData(self:GetSpecies())

	return def and def.TrunkRadius * 0.7 or 10
end

function ENT:HasZone(zone)
	return bit.band(self:GetZoneMask(), bit.lshift(1, zone - 1)) ~= 0
end

function ENT:ZoneOffset(zone)
	local count = math.max(1, self:GetZoneCount())
	local length = self:GetLength()

	return -length / 2 + length * (zone - 0.5) / count
end

function ENT:ZoneCenter(zone)
	return self:LocalToWorld(Vector(self:ZoneOffset(zone), 0, self:TrunkRadius()))
end

function ENT:GetZoneProgress(zone)
	if zone == 1 then return self:GetCut1() end
	if zone == 2 then return self:GetCut2() end

	return self:GetCut3()
end


function ENT:NearestZone(pos)
	local x = self:WorldToLocal(pos).x
	local best, distance

	for zone = 1, self:GetZoneCount() do
		if self:HasZone(zone) then
			local d = math.abs(x - self:ZoneOffset(zone))
			if not distance or d < distance then best, distance = zone, d end
		end
	end

	return best
end

function ENT:ZonesLeft()
	local left = 0

	for zone = 1, self:GetZoneCount() do
		if self:HasZone(zone) then left = left + 1 end
	end

	return left
end

