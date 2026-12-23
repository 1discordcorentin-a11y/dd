-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_log_deck/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_cart"
ENT.PanelHeight = 56
ENT.ViewRadius = 110

local LOG_MUL = Vector(0.8, 0.8, 0.8)
local RADIUS = 6.5
local ROLL_SPEED = 38

local function parseLoad(text)
	local list = {}

	for serial, skin, slot in string.gmatch(text or "", "(%d+):(%d+):l:(%d+)") do
		list[#list + 1] = { serial = tonumber(serial), species = FW.Config.SpeciesOrder[tonumber(skin) + 1], slot = tonumber(slot) }
	end

	return list
end

function ENT:LoadList()
	local text = self:GetLoad()

	if text ~= self.FWLoadText then
		self.FWLoadText = text
		self.FWList = parseLoad(text)
	end

	return self.FWList or {}
end

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local pos, angles = self:GetPos(), self:GetAngles()

	FW.Visual.Draw(visual, pos, angles, { level = FW.MachineLevel(self) })
	FW.Visual.DrawLevelKits(self, "LogDeck", pos, angles)

	local list = self:LoadList()
	if #list == 0 then return end

	local shown, spins, starts = self.FWShown or {}, self.FWSpins or {}, self.FWMoveFrom or {}
	self.FWShown, self.FWSpins, self.FWMoveFrom = shown, spins, starts

	local now = CurTime()
	local delta = math.min(FrameTime(), 0.1)
	local moving = self:GetMoveSerial()
	local log = FW.Visual.Shared("Log")
	local machine = self:GetTarget()
	local travel = FW.Config.LogDeck.Travel * FW.UpgradeFactor(self, "speed")
	local seen = {}

	for _, entry in ipairs(list) do
		local serial = entry.serial
		local target = self:SlotPos(entry.slot)
		local here = shown[serial] or target
		local at, logAngles

		seen[serial] = true

		if serial == moving then


			starts[serial] = starts[serial] or here

			local t = math.Clamp((now - self:GetMoveAt()) / math.max(0.1, travel), 0, 1)
			local lip = Vector(self.Front - 2, 0, self.DeckHeight + 4.5)
			local roll = math.min(1, t / 0.55)
			local hop = math.sin(roll * math.pi) * 6

			here = LerpVector(roll, starts[serial], lip) + Vector(0, 0, hop)
			at = LocalToWorld(here, angle_zero, pos, angles)
			logAngles = select(2, LocalToWorld(vector_origin, Angle(0, 90, roll * 260), pos, angles))

			if t > 0.55 and IsValid(machine) then
				local enter = (t - 0.55) / 0.45
				local eased = enter * enter * (3 - 2 * enter)
				local entryPos, entryAngles

				if machine.EntryPoint then
					entryPos, entryAngles = LocalToWorld(machine.EntryPoint, machine.EntryAngle, machine:GetPos(), machine:GetAngles())
				elseif machine.BackPoint then
					entryPos, entryAngles = machine:BackPoint(), select(2, LocalToWorld(vector_origin, Angle(0, 90, 0), machine:GetPos(), machine:GetAngles()))
				end

				if entryPos then
					at = LerpVector(eased, at, entryPos)
					logAngles = LerpAngle(math.min(1, enter * 1.6), logAngles, entryAngles)
				end
			end
		else
			starts[serial] = nil


			local gap = target - here
			local length = gap:Length()

			if length > 0.01 then
				local step = math.min(length, ROLL_SPEED * delta)

				here = here + gap * (step / length)
				spins[serial] = ((spins[serial] or 0) + (gap.x < 0 and -1 or 1) * step / RADIUS * 57.3) % 360
			end

			shown[serial] = here
			at = LocalToWorld(here, angle_zero, pos, angles)
			logAngles = select(2, LocalToWorld(vector_origin, Angle(0, 90, spins[serial] or 0), pos, angles))
		end


		local hidden, placed

		if serial == self:GetAddSerial() then
			local from = self:GetAddFrom()

			if self:GetAddByHand() then

				hidden, placed = FW.Carry.Placing(self:GetNWEntity("FW.AddBy", NULL), self:GetAddAt(), at, logAngles, LOG_MUL, "log")
				from = FW.Visual.CarryStart(self:GetFWOwner(), from)
			end

			if not placed then at, logAngles = FW.Visual.Arrival(from, at, logAngles, self:GetAddAt(), not self:GetAddByHand() and 0.7 or nil) end
		end

		if not hidden then FW.Visual.Draw(log, at, logAngles, { mul = LOG_MUL, species = entry.species }) end
	end

	for serial in pairs(shown) do
		if not seen[serial] then shown[serial], spins[serial], starts[serial] = nil, nil, nil end
	end
end

function ENT:PanelContent()
	local list = self:LoadList()
	local lines = { FW.L("panel_load", #list, self:ClientCapacity()) }

	if not IsValid(self:GetTarget()) then
		lines[2] = FW.L("panel_conveyor_none")
	else
		lines[2] = FW.L(self:GetWorking() and "panel_deck_feeding" or "panel_deck_waiting")
	end

	return FW.L("ent_log_deck"), lines
end

function ENT:ClientCapacity()
	local list = FW.Config.LogDeck.Capacity

	return math.min(self:SlotCount(), list[FW.MachineLevel(self)] or list[#list] or 1)
end


function ENT:UpdateLoop()
end

