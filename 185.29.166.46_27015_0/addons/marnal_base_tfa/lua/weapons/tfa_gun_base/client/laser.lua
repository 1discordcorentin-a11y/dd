-- oink.industries
-- lua source: addons/marnal_base_tfa/lua/weapons/tfa_gun_base/client/laser.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local vector_origin = Vector()

local att, angpos, attname, elemname, targetent
local col = Color(255, 0, 0, 255)
local pc
local laserline
local laserdot
local laserFOV = 1.5
local traceres

local render = render
local Material = Material
local ProjectedTexture = ProjectedTexture
local math = math

-- beam of the other players' lasers
local beamEnd = Vector()
local beamResult = {}
local beamTrace = {endpos = beamEnd, output = beamResult}

-- the three axes of an angle, in columns
local function AxesFromAngle(p, y, r)
	p, y, r = math.rad(p), math.rad(y), math.rad(r)
	local sp, cp, sy, cy, sr, cr = math.sin(p), math.cos(p), math.sin(y), math.cos(y), math.sin(r), math.cos(r)

	return cp * cy, sp * sr * cy - cr * sy, sp * cr * cy + sr * sy, cp * sy, sp * sr * sy + cr * cy, sp * cr * sy - sr * cy, -sp, sr * cp, cr * cp
end

SWEP.LaserDistance = 12 * 50 -- default 50 feet
SWEP.LaserDistanceVisual = 12 * 4 --default 4 feet

local function IsHolstering(wep)
	if IsValid(wep) and TFA.Enum.HolsterStatus[wep:GetStatus()] then return true end

	return false
end

function SWEP:DrawLaser(vm)
	local self2 = self:GetTable()

	if not laserline then
		laserline = Material(MarnalPackChemins.Material(self2.LaserLine or "cable/smoke"))
	end

	if not laserdot then
		laserdot = Material(MarnalPackChemins.Material(self2.LaserDot or "effects/tfalaserdot"))
	end

	local ply = self:GetOwner()
	if not IsValid(ply) then return end

	-- resolve the laser attachment first: every path without a name and without a positive index ended in
	-- CleanLaser + return, so laser-less weapons (every visible player, every pass) stop here; the inner defaults
	-- are only read when the outer stat is nil, which is what GetStatL(a, GetStatL(b)) returned
	if vm then
		att = self2.GetStatL(self, "LaserSightAttachment")
		attname = self2.GetStatL(self, "LaserSightAttachmentName")
	else
		att = self2.GetStatL(self, "LaserSightAttachmentWorld")
		if att == nil then att = self2.GetStatL(self, "LaserSightAttachment") end

		attname = self2.GetStatL(self, "LaserSightAttachmentWorldName")
		if attname == nil then attname = self2.GetStatL(self, "LaserSightAttachmentName") end
	end

	if not attname and ((not att) or att <= 0) then
		self:CleanLaser()

		return
	end

	if ply:IsPlayer() then
		local f = ply.GetNW2Vector or ply.GetNWVector
		pc = f(ply, "TFALaserColor", vector_origin)
		col.r = pc.x
		col.g = pc.y
		col.b = pc.z
	else
		col.r = 255
		col.g = 0
		col.b = 0
	end

	if vm then
		targetent = IsValid(vm) and vm or self.OwnerViewModel
		elemname = self2.GetStatL(self, "LaserSight_VElement", self2.GetStatL(self, "LaserSight_Element"))

		local ViewModelElements = self:GetStatRaw("ViewModelElements", TFA.LatestDataVersion)

		if elemname and ViewModelElements[elemname] and IsValid(ViewModelElements[elemname].curmodel) then
			targetent = ViewModelElements[elemname].curmodel
		end

		if not IsValid(targetent) then
			self:CleanLaser()

			return
		end

		if attname then
			att = targetent:LookupAttachment(attname)
		end

		if (not att) or att <= 0 then
			self:CleanLaser()

			return
		end

		angpos = targetent:GetAttachment(att)

		if not angpos then
			self:CleanLaser()

			return
		end

		if self2.LaserDotISMovement and self2.CLIronSightsProgress > 0 then
			local isang = self2.GetStatL(self, "IronSightsAngle")
			angpos.Ang:RotateAroundAxis(angpos.Ang:Right(), isang.y * (self2.ViewModelFlip and -1 or 1) * self2.CLIronSightsProgress)
			angpos.Ang:RotateAroundAxis(angpos.Ang:Up(), -isang.x * self2.CLIronSightsProgress)
		end

		local localProjAng = select(2, WorldToLocal(vector_origin, angpos.Ang, vector_origin, EyeAngles()))
		localProjAng.p = localProjAng.p * ply:GetFOV() / self2.ViewModelFOV
		localProjAng.y = localProjAng.y * ply:GetFOV() / self2.ViewModelFOV
		local wsProjAng = select(2, LocalToWorld(vector_origin, localProjAng, vector_origin, EyeAngles())) --reprojection for trace angle
		traceres = util.QuickTrace(ply:GetShootPos(), wsProjAng:Forward() * 999999, ply)

		if not IsValid(ply.TFALaserDot) and not IsHolstering(self) then
			local lamp = ProjectedTexture()
			ply.TFALaserDot = lamp
			lamp:SetTexture(laserdot:GetString("$basetexture"))
			lamp:SetFarZ(self2.LaserDistance) -- How far the light should shine
			lamp:SetFOV(laserFOV)
			lamp:SetPos(angpos.Pos)
			lamp:SetAngles(angpos.Ang)
			lamp:SetBrightness(5)
			lamp:SetNearZ(1)
			lamp:SetEnableShadows(false)
			lamp:Update()
		end

		local lamp = ply.TFALaserDot

		if IsValid(lamp) then
			local lamppos = EyePos() + EyeAngles():Up() * 4
			local ang = (traceres.HitPos - lamppos):Angle()
			self2.laserpos_old = traceres.HitPos
			ang:RotateAroundAxis(ang:Forward(), math.Rand(-180, 180))
			lamp:SetPos(lamppos)
			lamp:SetAngles(ang)
			lamp:SetColor(col)
			lamp:SetFOV(laserFOV * math.Rand(0.9, 1.1))
			lamp:Update()
		end

		return
	end

	targetent = self

	elemname = self2.GetStatL(self, "LaserSight_WElement", self2.GetStatL(self, "LaserSight_Element"))

	local WorldModelElements = self:GetStatRaw("WorldModelElements", TFA.LatestDataVersion)

	if elemname and WorldModelElements[elemname] and IsValid(WorldModelElements[elemname].curmodel) then
		targetent = WorldModelElements[elemname].curmodel
	end

	if attname then
		att = targetent:LookupAttachment(attname)
	end

	if (not att) or att <= 0 then
		self:CleanLaser()

		return
	end

	angpos = targetent:GetAttachment(att)

	if not angpos then
		angpos = targetent:GetAttachment(1)
	end

	if not angpos then
		self:CleanLaser()

		return
	end

	-- start and direction of the beam, in plain numbers: this runs for every visible laser on every frame
	local pos, ang = angpos.Pos, angpos.Ang
	local x, y, z = pos:Unpack()
	local xx, xy, xz, yx, yy, yz, zx, zy, zz = AxesFromAngle(ang:Unpack())
	local dx, dy, dz = xx, yx, zx

	-- some world models have their laser attachment badly placed or facing the shooter; the weapon corrects it here
	local offset = self2.LaserAttachmentWorldOffset

	if offset and targetent == self then
		local ox, oy, oz = offset.Pos:Unpack()
		local fx, _, _, fy, _, _, fz = AxesFromAngle(offset.Ang:Unpack())
		x, y, z = x + xx * ox + xy * oy + xz * oz, y + yx * ox + yy * oy + yz * oz, z + zx * ox + zy * oy + zz * oz
		dx, dy, dz = xx * fx + xy * fy + xz * fz, yx * fx + yy * fy + yz * fz, zx * fx + zy * fy + zz * fz
		pos:SetUnpacked(x, y, z)
		-- the roll does not matter: the lamp turns at random around the beam
		ang:SetUnpacked(math.deg(math.atan2(-dz, math.sqrt(dx * dx + dy * dy))), math.deg(math.atan2(dy, dx)), 0)
	end

	if not IsValid(ply.TFALaserDot) and not IsHolstering(self) then
		local lamp = ProjectedTexture()
		ply.TFALaserDot = lamp
		lamp:SetTexture(laserdot:GetString("$basetexture"))
		lamp:SetFarZ(self2.LaserDistance) -- How far the light should shine
		lamp:SetFOV(laserFOV)
		lamp:SetPos(pos)
		lamp:SetAngles(ang)
		lamp:SetBrightness(5)
		lamp:SetNearZ(1)
		lamp:SetEnableShadows(false)
		lamp:Update()
	end

	local lamp = ply.TFALaserDot

	if IsValid(lamp) then
		-- a turn around its own forward axis
		ang.r = ang.r + math.Rand(-180, 180)
		lamp:SetPos(pos)
		lamp:SetAngles(ang)
		lamp:SetColor(col)
		lamp:SetFOV(laserFOV * math.Rand(0.9, 1.1))
		lamp:Update()
	end

	-- only the first LaserDistanceVisual units of the beam are drawn: no need to look for a wall further than that
	local length = math.min(self2.LaserDistance, self2.LaserDistanceVisual)

	-- the wall found last is kept for a moment while the beam has not moved: at most a third of a unit away at its end
	local last = self2.LaserLastTrace

	if not last then
		last = {}
		self2.LaserLastTrace = last
	end

	local now = CurTime()
	local mx, my, mz = x - (last.x or 0), y - (last.y or 0), z - (last.z or 0)
	local tx, ty, tz = dx - (last.dx or 0), dy - (last.dy or 0), dz - (last.dz or 0)

	if now >= (last.expires or 0) or last.length ~= length or mx * mx + my * my + mz * mz > 0.01 or tx * tx + ty * ty + tz * tz > 0.00002 then
		beamEnd:SetUnpacked(x + dx * length, y + dy * length, z + dz * length)
		beamTrace.start, beamTrace.filter = pos, ply
		util.TraceLine(beamTrace)
		last.x, last.y, last.z, last.dx, last.dy, last.dz = x, y, z, dx, dy, dz
		last.length, last.fraction, last.expires = length, beamResult.Fraction, now + 0.1
	end

	length = length * last.fraction
	beamEnd:SetUnpacked(x + dx * length, y + dy * length, z + dz * length)
	render.SetMaterial(MarnalPackChemins.Material(laserline))
	render.SetColorModulation(1, 1, 1)
	render.StartBeam(2)
	col.r = math.sqrt(col.r / 255) * 255
	col.g = math.sqrt(col.g / 255) * 255
	col.b = math.sqrt(col.b / 255) * 255
	render.AddBeam(pos, self2.LaserBeamWidth or 0.25, 0, col)
	col.a = 0
	render.AddBeam(beamEnd, 0, 0, col)
	render.EndBeam()
end

function SWEP:CleanLaser()
	local ply = self:GetOwner()

	if IsValid(ply) and IsValid(ply.TFALaserDot) then
		ply.TFALaserDot:Remove()
	end
end
