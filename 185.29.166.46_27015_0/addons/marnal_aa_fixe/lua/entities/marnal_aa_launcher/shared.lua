-- oink.industries
-- lua source: addons/marnal_aa_fixe/lua/entities/marnal_aa_launcher/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Défense AA automatique"
ENT.Spawnable = false
ENT.DisableDuplicator = true
function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Level")
	self:NetworkVar("Int", 1, "AmmoCount")
	self:NetworkVar("Bool", 0, "Online")
	self:NetworkVar("Entity", 0, "Target")
	self:NetworkVar("Float", 0, "AimYaw")
	self:NetworkVar("Float", 1, "Elevation")
	self:NetworkVar("String", 0, "Family")
end

-- Native LVS uses this controller as a seeker, then the real missile as a chase alert.
function ENT:GetActive()
	return false
end

function ENT:GetLockTarget()
	return self:GetTarget()
end

function ENT:ApplyPose()
	local f = self:GetFamily()
	local y = self:GetAimYaw()
	local p = self:GetElevation()
	local function pose(n, a)
		local b = self:LookupBone(n)
		if b then self:ManipulateBoneAngles(b, a) end
	end

	pose(f == "gibka" and "turret_yaw" or "turret", Angle(0, y, 0))
	pose(f == "gibka" and "turret_pitch" or f == "hawk" and "launcher" or "cradle", Angle(-p, 0, 0))
	local function rotation(v, pitch)
		local out = Vector(v.x, v.y, v.z)
		out:Rotate(Angle(-pitch, 0, 0))
		return out
	end

	local function elevation(v)
		return math.deg(math.atan2(v.z, v.x))
	end

	if f == "hawk" then
		local pivot = Vector(0, 0, 25.590557)
		local rod = Vector(23.622047, 0, -.787407)
		local barrel = Vector(24.409449, 0, 2.755909)
		local mount = pivot + rotation(rod, p)
		local rest = pivot + rod
		pose("act_barrel", Angle(-(elevation(mount - barrel) - elevation(rest - barrel)), 0, 0))
		pose("act_rod", Angle(-(elevation(barrel - mount) - elevation(barrel - rest) - p), 0, 0))
	elseif f == "s125" then
		for _, side in ipairs({"L", "R"}) do
			local p0 = Vector(44.094509, side == "L" and 29.527573 or -29.527573, 31.496078)
			local eye = Vector(78.740196, p0.y, -14.173233)
			local pivot = Vector(0, 0, 82.6772)
			local delta = elevation(pivot + rotation(eye, p) - p0) - elevation(pivot + eye - p0)
			pose("ram_barrel_" .. side, Angle(-delta, 0, 0))
			pose("ram_rod_" .. side, Angle(-(delta - p), 0, 0))
		end
	end
end

