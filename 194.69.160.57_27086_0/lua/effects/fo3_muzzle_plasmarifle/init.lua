-- oink.industries
-- lua source: lua/effects/fo3_muzzle_plasmarifle/init.lua
/*---------------------------------------------------------
    EFFECT:Init(data)
---------------------------------------------------------*/
function EFFECT:Init(data)
	self.WeaponEnt = data:GetEntity()
	self.Attachment = data:GetAttachment()
	self.Position = self:GetTracerShootPos(data:GetOrigin(), self.WeaponEnt, self.Attachment)
	self.Forward = data:GetNormal()
	self.Angle = self.Forward:Angle()
	self.Right = self.Angle:Right()
	self.Up = self.Angle:Up()

	local emitter = ParticleEmitter(self.Position)
	if not emitter then return end

	local particle = emitter:Add("effects/combinemuzzle" .. math.random(1, 2), self.Position + 8 * self.Forward)

	if particle then
		particle:SetVelocity(350 * self.Forward)
		particle:SetAirResistance(160)
		particle:SetDieTime(math.Rand(0, 0.05))
		particle:SetStartAlpha(255)
		particle:SetEndAlpha(255)
		particle:SetStartSize(0)
		particle:SetEndSize(25)
		particle:SetRoll(math.Rand(180, 480))
		particle:SetRollDelta(math.Rand(-1, 1))
		particle:SetColor(70, 255, 70)
	end

	local startPos = self.Position + 8 * self.Forward
	local owner = IsValid(self.WeaponEnt) and self.WeaponEnt:GetOwner() or nil
	local filter = {self.WeaponEnt}

	if IsValid(owner) then
		filter[#filter + 1] = owner
	end

	local trace = util.TraceLine({
		start = startPos,
		endpos = startPos + self.Forward * 10000,
		filter = filter,
		mask = MASK_SHOT
	})

	local particle = emitter:Add("effects/combinemuzzle" .. math.random(1, 2), startPos)

	if particle then
		local speed = 15000
		local distance = startPos:Distance(trace.HitPos)
		local ownerVelocity = IsValid(owner) and owner:GetVelocity() or Vector(0, 0, 0)

		particle:SetVelocity(speed * self.Forward + 1.1 * ownerVelocity)
		particle:SetAirResistance(0)
		particle:SetDieTime(math.min(2, distance / speed))
		particle:SetStartAlpha(255)
		particle:SetEndAlpha(0)
		particle:SetStartSize(35)
		particle:SetEndSize(0)
		particle:SetRoll(math.Rand(180, 480))
		particle:SetRollDelta(math.Rand(-1, 1))
		particle:SetColor(70, 255, 70)
		particle:SetCollide(true)
		particle:SetBounce(0)
	end

	for i = 1, 3 do
		local particle = emitter:Add("effects/combinemuzzle" .. math.random(1, 2), self.Position)

		if particle then
			particle:SetVelocity(100 * self.Forward + 8 * VectorRand())
			particle:SetAirResistance(100)
			particle:SetGravity(Vector(0, 0, math.Rand(-100, -25)))
			particle:SetDieTime(math.Rand(0, 4))
			particle:SetStartAlpha(255)
			particle:SetEndAlpha(255)
			particle:SetStartSize(math.Rand(1, 3))
			particle:SetEndSize(0)
			particle:SetRoll(math.Rand(-25, 25))
			particle:SetRollDelta(math.Rand(-0.05, 0.05))
			particle:SetColor(70, 255, 70)
		end
	end

	emitter:Finish()
end

/*---------------------------------------------------------
    EFFECT:Think()
---------------------------------------------------------*/
function EFFECT:Think()
	return false
end

/*---------------------------------------------------------
    EFFECT:Render()
---------------------------------------------------------*/
function EFFECT:Render()
end
