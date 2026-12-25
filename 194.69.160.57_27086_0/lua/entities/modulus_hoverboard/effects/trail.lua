-- oink.industries
-- lua source: lua/entities/modulus_hoverboard/effects/trail.lua

local glow = Material("modulus_hoverboard/glow")
local trail = Material("modulus_hoverboard/trail")

function EFFECT:RemapValClamped(value, a, b, c, d)
	local v = math.Clamp((value - a) / (b - a), 0, 1) -- clamp to 0/1

	return c + (d - c) * v -- remap
end

function EFFECT:Init(pos, normal, scale)
	self.Position = pos -- pos and scale are the only things that interest us

	-- trail points
	self.Points = {}
	self.NextPoint = UnPredictedCurTime() + 0.05
end

function EFFECT:Think(id)
	self.ID = id

	-- time to update?
	if self.NextPoint > UnPredictedCurTime() or self.Board:GetBoardVelocity() < 150 or self.Board:IsGrinding() then return end

	-- add new trail points
	self.Points[#self.Points + 1] = {
		Position = self.Board:LocalToWorld(self.Position),
		DieTime = UnPredictedCurTime() + 0.5,
	}

	-- destroy dead trail segments
	for i = #self.Points, 1, -1 do

		if self.Points[i].DieTime <= UnPredictedCurTime() then
			table.remove(self.Points, i) -- die?
		end

	end

	self.NextPoint = UnPredictedCurTime() + 0.05 -- next update
end

local scratch = Color(255, 255, 255, 255)
local cv_lights

function EFFECT:Render()
	local board = self.Board
	if board:IsGrinding() or board:WaterLevel() > 0 then return end

	local count = #self.Points
	local alpha = self:RemapValClamped(board:GetBoardVelocity(), 150, 1000, 0, 255)
	local ts = board:GetTrailScale()
	local boost = board:Boost()

	-- get trail color
	local c = board:GetTrailColor()
	local r, g, b = c.x, c.y, c.z

	if board:IsBoosting() then

		local rc, bc = board:GetTrailRechargeColor(), board:GetTrailBoostColor()
		local p = (100 - boost) / 100
		r, g, b = Lerp(p, bc.x, rc.x), Lerp(p, bc.y, rc.y), Lerp(p, bc.z, rc.z)

	elseif boost < 100 then

		local rc = board:GetTrailRechargeColor()
		local p = boost / 100
		r, g, b = Lerp(p, rc.x, r), Lerp(p, rc.y, g), Lerp(p, rc.z, b)

	end

	scratch.r, scratch.g, scratch.b = r, g, b

	local anchor = board:LocalToWorld(self.Position)

	render.SetMaterial(glow)
	scratch.a = alpha * 0.5
	render.DrawSprite(anchor, 24 * ts, 24 * ts, scratch)
	scratch.a = alpha
	render.DrawSprite(anchor, math.Rand(8, 10) * ts, math.Rand(8, 10) * ts, scratch)

	render.SetMaterial(trail)
	render.StartBeam(count + 1)

	local now = UnPredictedCurTime()
	local width = 12 * ts

	for i = 1, count do

		local seg = self.Points[i]
		scratch.a = alpha * math.Clamp((seg.DieTime - now) / 0.5, 0, 1)
		render.AddBeam(seg.Position, width, (i - 1) / count, scratch)

	end

	scratch.a = alpha
	render.AddBeam(anchor, width, 1, scratch)

	render.EndBeam()

	cv_lights = cv_lights or GetConVar("hoverboard_lights")
	if not cv_lights or cv_lights:GetFloat() == 0 then return end

	local SaberLight = DynamicLight(board:EntIndex() + self.ID + 566) -- 655 is used on lightsabers
	if SaberLight then
		SaberLight.Pos = anchor
		SaberLight.r = r
		SaberLight.g = g
		SaberLight.b = b
		SaberLight.Brightness = 1
		SaberLight.Size = 256
		SaberLight.Decay = 0
		SaberLight.DieTime = CurTime() + 0.1
	end
end

