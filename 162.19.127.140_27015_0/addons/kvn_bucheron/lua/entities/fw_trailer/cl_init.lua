-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_trailer/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_cart"
ENT.PanelHeight = 112
ENT.ViewRadius = 190
ENT.ViewHeight = 130

local LOG_MUL = Vector(0.92, 0.92, 0.92)
local BUNDLE_MUL = Vector(1, 0.62, 0.8)

function ENT:VisualKey()
	return self:GetHeavy() and "TrailerHeavy" or "Trailer"
end




local GLOW = Material("sprites/light_glow02_add")
local RED_DIM, RED_BRIGHT = Color(255, 30, 20, 120), Color(255, 40, 25, 255)
local AMBER = Color(255, 150, 20, 255)

local WHITE_DIM, AMBER_DIM = Color(255, 240, 210, 110), Color(255, 140, 20, 90)


ENT.TailLights = { Vector(-101.8, 38.6, 21), Vector(-101.8, -38.6, 21) }
ENT.Indicators = { Vector(-101.8, 30.6, 21), Vector(-101.8, -30.6, 21) }
ENT.PlateLight = Vector(-100.4, 0, 23.8)
ENT.SideMarkers = { Vector(-96, 48, 24.6), Vector(-96, -48, 24.6) }


local function towSignal(vehicle)
	if isfunction(vehicle.GetTurnSignalState) then return tonumber(vehicle:GetTurnSignalState()) or 0 end
	if isfunction(vehicle.GetTurnMode) then return tonumber(vehicle:GetTurnMode()) or 0 end

	if vehicle.signal_left ~= nil or vehicle.signal_right ~= nil then
		local left, right = vehicle.signal_left == true, vehicle.signal_right == true

		return left and right and 3 or (left and 1 or (right and 2 or 0))
	end

	local nw = vehicle:GetNWInt("TurnSignal", -1)
	if nw >= 0 then return nw end
end

ENT.TowSignal = towSignal

function ENT:SignalState()
	local vehicle = self:GetTow()
	if not IsValid(vehicle) then return end

	local now = RealTime()
	local dt = math.max(0.001, now - (self.FWSignalAt or now))
	local yaw = vehicle:GetAngles().y
	local speed = vehicle:GetVelocity():Length()

	self.FWSignalAt = now

	if self.FWPrevYaw then
		local rate = math.AngleDifference(yaw, self.FWPrevYaw) / dt

		self.FWYawRate = Lerp(math.min(1, dt * 6), self.FWYawRate or 0, rate)

		local accel = (speed - (self.FWPrevSpeed or speed)) / dt
		self.FWBrake = Lerp(math.min(1, dt * 8), self.FWBrake or 0, accel < -260 and 1 or 0)
	end

	self.FWPrevYaw, self.FWPrevSpeed = yaw, speed


	local signal = towSignal(vehicle)

	if signal ~= nil then
		self.FWBlink = signal >= 1 and signal <= 3 and signal or nil

		return self.FWBlink, (self.FWBrake or 0) > 0.5
	end


	local rate = self.FWYawRate or 0

	if speed > 40 and math.abs(rate) > 9 then
		self.FWBlink, self.FWBlinkUntil = rate > 0 and 1 or 2, now + 0.8
	elseif (self.FWBlinkUntil or 0) < now then
		self.FWBlink = nil
	end

	return self.FWBlink, (self.FWBrake or 0) > 0.5
end

function ENT:DrawLights()
	if EyePos():DistToSqr(self:GetPos()) > 2200 * 2200 then return end

	local vehicle = self:GetTow()
	if not IsValid(vehicle) then
		self.FWPrevYaw, self.FWBlink = nil, nil

		return
	end

	local blink, braking = self:SignalState()

	local phase = (RealTime() * 1.5) % 1
	local glow = phase < 0.5 and math.min(1, phase / 0.06) or math.max(0, 1 - (phase - 0.5) / 0.1)

	render.SetMaterial(GLOW)

	for _, spot in ipairs(self.TailLights) do
		local at = self:LocalToWorld(spot)

		render.DrawSprite(at, braking and 20 or 11, braking and 20 or 11, braking and RED_BRIGHT or RED_DIM)
		if braking then render.DrawSprite(at, 46, 20, RED_DIM) end
	end


	render.DrawSprite(self:LocalToWorld(self.PlateLight), 9, 9, WHITE_DIM)

	for _, spot in ipairs(self.SideMarkers) do
		render.DrawSprite(self:LocalToWorld(spot), 7, 7, AMBER_DIM)
	end

	if blink and glow > 0 then
		local size = 14 + glow * 14
		local colour = Color(AMBER.r, AMBER.g, AMBER.b, 255 * glow)

		for side = 1, 2 do
			if blink == side or blink == 3 then
				render.DrawSprite(self:LocalToWorld(self.Indicators[side]), size, size, colour)
				render.DrawSprite(self:LocalToWorld(self.SideMarkers[side]), size * 0.6, size * 0.6, colour)
			end
		end
	end
end










local STRAP_COLOUR, RATCHET_COLOUR, HOOK_COLOUR = Color(232, 182, 34), Color(60, 62, 66), Color(170, 172, 176)
local STRAP_FROM, STRAP_TO, STRAP_SIDE, STRAP_H = -84, 84, 47.6, 3

function ENT:LoadTop(count)
	local top = 30

	for index = 0, math.min(count, 36) - 1 do
		top = math.max(top, self:LogSlot(index).z + 14.5)
	end

	return top
end


local function strand(pos, angles, a, b)
	local wa, wb = LocalToWorld(a, angle_zero, pos, angles), LocalToWorld(b, angle_zero, pos, angles)
	local dir = wb - wa
	local length = dir:Length()
	if length < 0.1 then return end


	render.DrawBox(wa, dir:Angle(), Vector(0, -0.2, -STRAP_H / 2), Vector(length, 0.2, STRAP_H / 2), STRAP_COLOUR)
end

function ENT:DrawStraps(pos, angles, count)
	if not self:GetNWBool("FW.Strapped", false) or count == 0 then return end

	local t = math.Clamp((CurTime() - self:GetNWFloat("FW.StrapAt", 0)) / 0.6, 0, 1)
	local sag = (1 - t) * 7
	local top = self:LoadTop(count)
	local heights = { 40, math.Clamp(top - 4, 50, self:GetHeavy() and 108 or 94) }

	render.SetColorMaterial()

	for _, s in ipairs({ -1, 1 }) do
		local y = s * STRAP_SIDE

		for _, z in ipairs(heights) do
			local a, b = Vector(STRAP_FROM, y, z), Vector(STRAP_TO, y, z)
			local mid = Vector(0, y + s * 0.4, z - sag)

			strand(pos, angles, a, mid)
			strand(pos, angles, mid, b)


			for _, x in ipairs({ STRAP_FROM, STRAP_TO }) do
				render.DrawBox(LocalToWorld(Vector(x, y, z), angle_zero, pos, angles), angles, Vector(-1, -0.5, -1.8), Vector(1, 0.5, 1.8), HOOK_COLOUR)
			end

			render.DrawBox(LocalToWorld(Vector(56, y + s * 0.8, z), angle_zero, pos, angles), angles, Vector(-3, -0.9, -2), Vector(3, 0.9, 2), RATCHET_COLOUR)
		end
	end
end

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local pos, angles = self:GetPos(), self:GetAngles()
	local ground, groundAngles = pos, angles
	local roll = FW.Visual.Rolling(self, pos, angles, 12.6)
	local dump = FW.Visual.DumpState(self)


	if dump then pos, angles = FW.Visual.DumpTransform(ground, groundAngles, dump, Vector(-96, 0, 14), 22) end

	FW.Visual.Draw(visual, pos, angles, { roll = roll })
	self:DrawLights()

	if dump then
		FW.Visual.DrawDumped(self, pos, angles, ground, groundAngles, dump, function(index) return self:LogSlot(index) end, -96, BUNDLE_MUL)
	end

	local count = self:GetLoadCount()
	if count == 0 then return end

	if not dump then self:DrawStraps(pos, angles, count) end

	local cargo = FW.ParseCargo(self:GetLoad())
	local fresh = math.min(self:GetAddCount(), count)
	local from, at = self:GetAddFrom(), self:GetAddAt()
	local ply, by = LocalPlayer(), self:GetNWEntity("FW.AddBy", NULL)

	if fresh > 0 and IsValid(ply) and from:DistToSqr(ply:GetPos() + Vector(0, 0, 62)) < 1600 then from = FW.Visual.CarryStart(ply, from) end

	for index = 0, math.min(count, #cargo, 36) - 1 do
		local item = cargo[index + 1]
		local spot, drawAngles = LocalToWorld(self:LogSlot(index), angle_zero, pos, angles), angles
		local order = index - (count - fresh)

		local mul = item.kind == "l" and LOG_MUL or BUNDLE_MUL
		local hidden, placed


		if order == 0 and IsValid(by) then hidden, placed = FW.Carry.Placing(by, at, spot, angles, mul, item.kind == "l" and "log" or "bundle") end
		if order >= 0 and not placed then spot, drawAngles = FW.Visual.Arrival(from, spot, angles, at + order * 0.08) end

		if not hidden then
			local visual = FW.Visual.Shared(item.kind == "l" and "Log" or item.kind == "r" and "PlankRefined" or "PlankBundle")

			FW.Visual.Draw(visual, spot, drawAngles, { mul = mul, species = item.species })
		end
	end
end

function ENT:PanelContent()
	return FW.L("ent_trailer"), {
		FW.L("panel_load", self:GetLoadCount(), self:GetMaxCount()) .. " · " .. FW.L("panel_weight", self:GetLoadWeight(), self:GetMaxWeight()),
		FW.L(IsValid(self:GetTow()) and "panel_hitched" or "panel_unhitched"),
	}, self:GetLoadWeight() / math.max(1, self:GetMaxWeight())
end

