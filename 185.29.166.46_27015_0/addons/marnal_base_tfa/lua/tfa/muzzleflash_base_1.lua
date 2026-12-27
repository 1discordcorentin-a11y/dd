-- oink.industries
-- lua source: addons/marnal_base_tfa/lua/tfa/muzzleflash_base.lua
local vector_origin = Vector()

EFFECT.Life = 0.1
EFFECT.XFlashSize = 1
EFFECT.FlashSize = 1
EFFECT.SmokeSize = 1
EFFECT.SparkSize = 1
EFFECT.HeatSize = 1
EFFECT.Color = Color(255, 192, 64)
EFFECT.ColorSprites = false
EFFECT.UseDynamicLight = true

-- A flash makes about forty particles. Positions and speeds are plain numbers, put in one reused vector for the calls that
-- need one (they keep a copy): the vectors thrown away on every shot made the game freeze when it cleaned its memory.
local rand, random, rad, abs, sqrt = math.Rand, math.random, math.rad, math.abs, math.sqrt
local FrameTime, CurTime, SysTime = FrameTime, CurTime, SysTime
local shared = Vector()
local smokeGravity, heatGravity = Vector(0, 0, 60), Vector(0, 0, 40)

local function vec(x, y, z)
	shared:SetUnpacked(x, y, z)

	return shared
end

-- The sparks fly about at random. Only their speed and their own drift change, so all those of one size share a function.
local sparkThinks = {}

local function GetSparkThink(size)
	local think = sparkThinks[size]
	if think then return think end

	function think(particle)
		math.randomseed(SysTime())
		local vx, vy, vz = particle:GetVelocity():Unpack()
		local speed = sqrt(vx * vx + vy * vy + vz * vz) * 12
		local drift = particle.ranvel

		if not drift then
			drift = Vector(rand(-1, 1) * speed, rand(-1, 1) * speed, rand(-1, 1) * speed)
			particle.ranvel = drift
		end

		local x, y, z = drift:Unpack()
		local dt = FrameTime()
		local change = speed * sqrt(dt)
		x, y, z = x + rand(-1, 1) * change, y + rand(-1, 1) * change, z + rand(-1, 1) * change
		drift:SetUnpacked(x, y, z)
		dt = dt * size
		particle:SetVelocity(vec(vx + x * dt, vy + y * dt, vz + z * dt))
		particle:SetNextThink(CurTime())
	end

	sparkThinks[size] = think

	return think
end

local function SetFlashColor(self, particle)
	if self.ColorSprites then
		particle:SetColor(self.Color.r, self.Color.g, self.Color.b)
	else
		particle:SetColor(255, 255, 255)
	end

	particle:SetLighting(false)
end

function EFFECT:Init(data)
	local weapon = data:GetEntity()
	self.WeaponEnt = weapon
	if not IsValid(weapon) then return end
	self.Attachment = data:GetAttachment()
	self.Position = self:GetTracerShootPos(data:GetOrigin(), weapon, self.Attachment)

	-- direction of the shot
	local dx, dy, dz
	local shooter = weapon:GetOwner()

	if IsValid(shooter) then
		if shooter ~= LocalPlayer() or shooter:ShouldDrawLocalPlayer() then
			dx, dy, dz = shooter:EyeAngles():Forward():Unpack()
		else
			weapon = weapon.OwnerViewModel
			self.WeaponEnt = weapon
		end
	end

	if not dx then
		dx, dy, dz = data:GetNormal():Unpack()
	end

	local ownerent = weapon:GetOwner()

	if not IsValid(ownerent) then
		ownerent = LocalPlayer()
	end

	-- position, and part of the speed of the shooter
	local px, py, pz = self.Position:Unpack()
	local ax, ay, az = ownerent:GetVelocity():Unpack()
	ax, ay, az = ax * 0.05, ay * 0.05, az * 0.05
	local vx, vy, vz = GetViewEntity():EyeAngles():Forward():Unpack()
	local length = sqrt(dx * dx + dy * dy + dz * dz)
	local halofac = length > 0 and abs(dx * vx + dy * vy + dz * vz) / length or 0
	local epos = ownerent:EyePos()
	local dist = self.Position:Distance(epos)

	local dlight
	if self.UseDynamicLight then
		dlight = DynamicLight(ownerent:EntIndex())

		if dlight then
			dlight.pos = epos + ownerent:EyeAngles():Forward() * dist
			dlight.r = self.Color.r
			dlight.g = self.Color.g
			dlight.b = self.Color.b
			dlight.brightness = 4.5
			dlight.decay = 200 / self.Life
			dlight.size = self.FlashSize * 96
			dlight.dietime = CurTime() + self.Life
		end
	end

	self.Dist = dist
	self.DLight = dlight
	self.DieTime = CurTime() + self.Life
	self.OwnerEnt = ownerent
	local emitter = ParticleEmitter(self.Position)
	local sval = 1 - random(0, 1) * 2
	local life, flashSize, smokeSize, sparkSize, heatSize = self.Life, self.FlashSize, self.SmokeSize, self.SparkSize, self.HeatSize
	local follows = TFA.Particles.ReadMuzzle(weapon, self.Attachment)
	-- where the particles that follow the muzzle start
	local dt = FrameTime()
	local sx, sy, sz = px + dt * ax, py + dt * ay, pz + dt * az

	weapon.XTick = 1 - (weapon.XTick or 0)

	if self.XFlashSize > 0 then
		local particle = emitter:Add(self.ColorSprites and "effects/muzzleflashx_nemole_w" or "effects/muzzleflashx_nemole", vec(sx, sy, sz))

		if particle then
			local halo = halofac * 0.8 + 0.2
			local speed, startSize, endSize = 4 * flashSize, 2 * halo * 0.3 * flashSize, 6 * halo * 0.3 * flashSize

			if weapon.XTick == 1 then
				speed, startSize, endSize = 4 * self.XFlashSize, 3 * halo * self.XFlashSize, 15 * halo * self.XFlashSize
			end

			particle:SetVelocity(vec(dx * speed, dy * speed, dz * speed))
			particle:SetLifeTime(0)
			particle:SetDieTime(life / 2)
			particle:SetStartAlpha(rand(200, 255))
			particle:SetEndAlpha(0)
			particle:SetStartSize(startSize)
			particle:SetEndSize(endSize)
			local r = rand(-10, 10) * 3.14 / 180
			particle:SetRoll(r)
			particle:SetRollDelta(r / 5)
			SetFlashColor(self, particle)
			if follows then TFA.Particles.StayOnMuzzle(particle, life / 2, sx, sy, sz) end
			particle:SetPos(vector_origin)
		end
	end

	local flashCount = math.Round(flashSize * 8)
	local spread = math.pow(1 / flashCount * 0.9, 0.8)

	for i = 1, flashCount do
		local particle = emitter:Add(self.ColorSprites and "effects/scotchmuzzleflashw" or "effects/scotchmuzzleflash4", vec(sx, sy, sz))

		if particle then
			local speed = 300 * (0.2 + (i / flashCount) * 0.8) * flashSize
			particle:SetVelocity(vec(dx * speed, dy * speed, dz * speed))
			particle:SetLifeTime(0)
			particle:SetDieTime(life * 0.75)
			particle:SetStartAlpha(rand(128, 255))
			particle:SetEndAlpha(0)
			local szsc = 1 + (flashCount - i) * spread
			particle:SetStartSize(1.25 * rand(1, 1.5) * szsc * flashSize)
			particle:SetEndSize(6 * rand(0.75, 1) * szsc * flashSize)
			particle:SetRoll(rad(rand(0, 360)))
			particle:SetRollDelta(rad(rand(15, 30)) * sval)
			SetFlashColor(self, particle)
			if follows then TFA.Particles.StayOnMuzzle(particle, life * 0.75, sx, sy, sz) end
		end
	end

	for _ = 1, flashCount do
		local particle = emitter:Add("effects/scotchmuzzleflash1", vec(sx, sy, sz))

		if particle then
			local speed = 6 * flashSize
			particle:SetVelocity(vec(dx * speed + 1.05 * ax, dy * speed + 1.05 * ay, dz * speed + 1.05 * az))
			particle:SetLifeTime(0)
			particle:SetDieTime(life)
			particle:SetStartAlpha(rand(40, 140))
			particle:SetEndAlpha(0)
			particle:SetStartSize(2 * rand(1, 1.5) * flashSize)
			particle:SetEndSize(20 * rand(0.5, 1) * flashSize)
			particle:SetRoll(rad(rand(0, 360)))
			particle:SetRollDelta(rad(rand(30, 60)) * sval)
			SetFlashColor(self, particle)
		end
	end

	local glowCount = math.ceil(flashSize * 3)

	for i = 1, glowCount do
		local along = 0.9 * i
		local x, y, z = px + dx * along, py + dy * along, pz + dz * along
		local particle = emitter:Add("effects/scotchmuzzleflash1", vec(x, y, z))

		if particle then
			local size = math.max(12 - 12 / glowCount * i * 0.5, 1) * flashSize
			particle:SetLifeTime(0)
			particle:SetDieTime(life * 0.75)
			particle:SetStartAlpha(255 * (1 - halofac))
			particle:SetEndAlpha(0)
			particle:SetStartSize(size * 0.2)
			particle:SetEndSize(size * 0.6)
			particle:SetRoll(rad(rand(0, 360)))
			particle:SetRollDelta(rad(rand(15, 30)) * sval)
			SetFlashColor(self, particle)
			if follows then TFA.Particles.StayOnMuzzle(particle, life * 0.75, x, y, z) end
		end
	end

	if TFA.GetMZFSmokeEnabled() then
		local smokeCount = math.ceil(smokeSize * 6)

		for _ = 0, smokeCount do
			local along = rand(3, 14)
			local particle = emitter:Add("particles/smokey", vec(px + dx * along, py + dy * along, pz + dz * along))

			if particle then
				local around = 10 * smokeSize
				local x, y, z = rand(-1, 1) * around, rand(-1, 1) * around, rand(-1, 1) * around
				local speed = rand(35, 50) * smokeSize
				particle:SetVelocity(vec(x + dx * speed + 1.05 * ax, y + dy * speed + 1.05 * ay, z + dz * speed + 1.05 * az))
				particle:SetDieTime(rand(0.6, 1) * life * 6)
				particle:SetStartAlpha(rand(12, 24))
				particle:SetEndAlpha(0)
				particle:SetStartSize(rand(5, 7) * smokeSize)
				particle:SetEndSize(rand(15, 20) * smokeSize)
				particle:SetRoll(rad(rand(0, 360)))
				particle:SetRollDelta(rand(-0.8, 0.8))
				particle:SetLighting(true)
				particle:SetAirResistance(20)
				particle:SetGravity(smokeGravity)
				particle:SetColor(255, 255, 255)
			end
		end
	end

	local sparkcount = math.Round(random(8, 12) * sparkSize)
	local sparkThink = GetSparkThink(sparkSize)

	for _ = 0, sparkcount do
		local particle = emitter:Add("effects/yellowflare", self.Position)

		if particle then
			local around = 30 * sparkSize
			local x, y, z = rand(-1, 1) * around + 1.15 * ax, rand(-1, 1) * around + 1.15 * ay, rand(-1, 1) * around + 1.15 * az
			-- pushed along the shot, less when it flies backwards
			local total = sqrt(x * x + y * y + z * z)
			local back = total > 0 and math.max(-(x * dx + y * dy + z * dz) / total, 0) or 0
			local push = rand(80, 100) * (1 - back) * sparkSize
			particle:SetVelocity(vec(x + dx * push, y + dy * push, z + dz * push))
			particle:SetLifeTime(0)
			particle:SetDieTime(life * rand(0.9, 1.1))
			particle:SetStartAlpha(255)
			particle:SetEndAlpha(0)
			particle:SetStartSize(0.6)
			particle:SetEndSize(1)
			particle:SetRoll(rad(rand(0, 360)))
			particle:SetGravity(vector_origin)
			particle:SetAirResistance(1)
			particle:SetStartLength(0.1)
			particle:SetEndLength(0.05)

			if self.ColorSprites then
				particle:SetColor(self.Color.r, self.Color.g, self.Color.b)
			else
				particle:SetColor(255, random(192, 225), random(140, 192))
			end

			particle:SetVelocityScale(true)
			particle:SetThinkFunction(sparkThink)
			particle:SetNextThink(CurTime() + 0.01)
		end
	end

	if TFA.GetGasEnabled() then
		local particle = emitter:Add("sprites/heatwave", vec(px + dx * 2, py + dy * 2, pz + dz * 2))

		if particle then
			local speed = 25 * heatSize
			particle:SetVelocity(vec(dx * speed + 1.05 * ax, dy * speed + 1.05 * ay, dz * speed + 1.05 * az))
			particle:SetLifeTime(0)
			particle:SetDieTime(life)
			particle:SetStartAlpha(rand(200, 225))
			particle:SetEndAlpha(0)
			particle:SetStartSize(rand(3, 5) * heatSize)
			particle:SetEndSize(rand(8, 12) * heatSize)
			particle:SetRoll(rand(0, 360))
			particle:SetRollDelta(rand(-2, 2))
			particle:SetAirResistance(5)
			particle:SetGravity(heatGravity)
			particle:SetColor(255, 255, 255)
		end
	end

	emitter:Finish()
end

function EFFECT:Think()
	local self2 = self:GetTable()

	if CurTime() > (self2.DieTime or 0) then
		return false
	elseif self2.DLight and IsValid(self2.OwnerEnt) then
		local x, y, z = self2.OwnerEnt:EyePos():Unpack()
		local dx, dy, dz = self2.OwnerEnt:EyeAngles():Forward():Unpack()
		local dist = self2.Dist
		local pos = self2.LightPos

		if not pos then
			pos = Vector()
			self2.LightPos = pos
		end

		pos:SetUnpacked(x + dx * dist, y + dy * dist, z + dz * dist)
		self2.DLight.pos = pos
	end

	return true
end

function EFFECT:Render()
end
