-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_conveyor/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_cart"
ENT.PanelHeight = 56
ENT.ViewRadius = 90

local LOG_MUL = Vector(0.8, 0.8, 0.8)
local PACK_MUL = Vector(0.62, 0.5, 0.5)
local LOG_ANGLE = Angle(0, 90, 0)
local SHIFT_SPEED = 55

local function parseLoad(text)
	local list = {}

	for serial, skin, kind in string.gmatch(text or "", "(%d+):(%d+):(%a)") do
		list[#list + 1] = { serial = tonumber(serial), species = FW.Config.SpeciesOrder[tonumber(skin) + 1], pack = kind == "p" }
	end

	return list
end

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local pos, angles = self:GetPos(), self:GetAngles()
	local working = self:GetWorking()

	FW.Visual.Draw(visual, pos, angles, { spinning = working, level = FW.MachineLevel(self) })
	FW.Visual.DrawLevelKits(self, "Conveyor", pos, angles)

	local text = self:GetLoad()

	if text ~= self.FWLoadText then
		self.FWLoadText = text
		self.FWList = parseLoad(text)
	end

	local list = self.FWList or {}
	if #list == 0 then return end

	local shown = self.FWShown or {}
	self.FWShown = shown

	local now = CurTime()
	local delta = math.min(FrameTime(), 0.1)
	local moving = self:GetMoveSerial()
	local deck = self.DeckHeight
	local log, pack = FW.Visual.Shared("Log"), FW.Visual.Shared("PlankBundle")
	local machine = self:GetTarget()
	local intoMachine = IsValid(machine) and machine.EntryPoint ~= nil
	local starts = self.FWMoveFrom or {}
	local seen = {}

	self.FWMoveFrom = starts

	for index, entry in ipairs(list) do
		local serial = entry.serial
		local target = self:SlotX(index)

		local x = shown[serial] or (-self.Front + 10)
		local at, logAngles

		seen[serial] = true

		if serial == moving then
			starts[serial] = starts[serial] or x

			local t = math.Clamp((now - self:GetMoveAt()) / (FW.Config.Conveyor.Travel * FW.UpgradeFactor(self, "speed")), 0, 1)

			if intoMachine then


				local roll = math.min(1, t / 0.65)
				x = Lerp(roll, starts[serial], self.Front)

				local edge = LocalToWorld(Vector(x, 0, deck), angle_zero, pos, angles)
				local across = select(2, LocalToWorld(vector_origin, LOG_ANGLE, pos, angles))

				at, logAngles = edge, across

				if t > 0.65 then
					local enter = (t - 0.65) / 0.35
					local eased = enter * enter * (3 - 2 * enter)
					local entryPos, entryAngles = LocalToWorld(machine.EntryPoint, machine.EntryAngle, machine:GetPos(), machine:GetAngles())

					at = LerpVector(eased, edge, entryPos)
					logAngles = LerpAngle(math.min(1, enter * 1.6), across, entryAngles)
				end
			else

				x = Lerp(t, starts[serial], self.Front + 4)
			end
		else
			starts[serial] = nil
			x = math.Approach(x, target, SHIFT_SPEED * delta)
		end

		shown[serial] = x

		if not at then
			at = LocalToWorld(Vector(x, 0, deck), angle_zero, pos, angles)
			logAngles = select(2, LocalToWorld(vector_origin, LOG_ANGLE, pos, angles))
		end


		if serial == self:GetAddSerial() then
			local from = self:GetAddFrom()
			if self:GetAddByHand() then from = FW.Visual.CarryStart(self:GetFWOwner(), from) end


			at, logAngles = FW.Visual.Arrival(from, at, logAngles, self:GetAddAt(), not self:GetAddByHand() and 0.6 or nil,
				self:GetAddFromBelt() and logAngles or nil)
		end

		if entry.pack then
			FW.Visual.Draw(pack, at, logAngles, { mul = PACK_MUL, species = entry.species })
		else
			FW.Visual.Draw(log, at, logAngles, { mul = LOG_MUL, species = entry.species })
		end
	end

	for serial in pairs(shown) do
		if not seen[serial] then shown[serial] = nil starts[serial] = nil end
	end
end

function ENT:PanelContent()
	local list = self.FWList or parseLoad(self:GetLoad())
	local lines = { FW.L("panel_load", #list, FW.Config.Conveyor.Capacity) }

	if not self:GetPowered() then
		lines[2] = FW.L("panel_no_power")
	elseif not IsValid(self:GetTarget()) then
		lines[2] = FW.L("panel_conveyor_none")
	elseif self:GetWrong() then
		lines[2] = FW.L("panel_conveyor_wrong")
	else
		lines[2] = FW.L(self:GetWorking() and "panel_conveyor_feeding" or "panel_conveyor_ready")
	end

	return FW.L("ent_conveyor"), lines
end

function ENT:UpdateLoop(working)
	if working and not self.FWLoop then
		local path = FW.Sound("ConveyorLoop")
		if not path then return end

		self.FWLoop = CreateSound(self, path)
		self.FWLoop:SetSoundLevel(62)
		self.FWLoop:PlayEx(0.35, 100)
	elseif not working and self.FWLoop then
		self.FWLoop:Stop()
		self.FWLoop = nil
	end
end

function ENT:Think()
	self:UpdateLoop(not self:IsDormant() and self:GetWorking())
	self:SetNextClientThink(CurTime() + 0.3)

	return true
end

function ENT:NotifyShouldTransmit(visible)
	if not visible then self:UpdateLoop(false) end
end

function ENT:RemovedClient()
	self:UpdateLoop(false)
end

