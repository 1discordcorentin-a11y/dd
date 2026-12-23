-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_sawline/cl_init.lua
include("shared.lua")

local FW = ForestWorks

ENT.PanelIcon = "ui_blade"
ENT.PanelHeight = 78
ENT.ViewRadius = 240
ENT.ViewHeight = 140

local LOG_MUL = Vector(0.8, 0.8, 0.8)
local PACK_MUL = Vector(0.62, 0.5, 0.5)
local PLANK_MUL = Vector(0.6, 0.55, 0.6)
local RADIUS = 6.5
local ROLL_SPEED = 38
local BLADE_RADIUS = 16
local CUTTER = Vector(73, 0, 42)
local EXHAUST = Vector(-12, 30, 61)

local function parseLoad(text)
	local list = {}

	for serial, skin, slot in string.gmatch(text or "", "(%d+):(%d+):l:(%d+)") do
		list[#list + 1] = { serial = tonumber(serial), species = FW.Config.SpeciesOrder[tonumber(skin) + 1], slot = tonumber(slot) }
	end

	return list
end

local function speciesOf(self, key)
	local value = self:GetNWString(key, "")

	return value ~= "" and value or nil
end

function ENT:ClientCapacity()
	local list = FW.Config.SawLine.Capacity

	return math.min(self:SlotCount(), list[FW.MachineLevel(self)] or list[#list] or 1)
end


function ENT:StageProgress(fromKey, toKey)
	local from, to = self:GetNWFloat(fromKey, 0), self:GetNWFloat(toKey, 0)
	if to <= 0 then return end

	if self:GetNWBool("FW.Paused", false) then
		self.FWStageFrozen = self.FWStageFrozen or {}
		self.FWStageFrozen[fromKey] = self.FWStageFrozen[fromKey] or math.Clamp((CurTime() - from) / math.max(0.01, to - from), 0, 1)

		return self.FWStageFrozen[fromKey]
	end

	if self.FWStageFrozen then self.FWStageFrozen[fromKey] = nil end

	return math.Clamp((CurTime() - from) / math.max(0.01, to - from), 0, 1)
end

function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local pos, angles = self:GetPos(), self:GetAngles()
	local now = CurTime()
	local level = FW.MachineLevel(self)
	local sawing = self:StageProgress("FW.SawFrom", "FW.SawTo")
	local planing = self:StageProgress("FW.PlaneFrom", "FW.PlaneTo")
	local paused = self:GetNWBool("FW.Paused", false)

	FW.Visual.Draw(visual, pos, angles, { spinning = (planing ~= nil or sawing ~= nil) and not paused, level = level })
	FW.Tier.Draw(self, pos, angles, level, (planing ~= nil or sawing ~= nil) and not paused)



	local working = planing and not paused



	local cutter = FW.Visual.Shared("SawLineCutter")

	if not cutter.emergency then
		self.FWCutterSpin = ((self.FWCutterSpin or 0) + (working and 1500 or 0) * math.min(FrameTime(), 0.1)) % 360
		local at, turned = LocalToWorld(CUTTER, Angle(self.FWCutterSpin, 0, 0), pos, angles)

		FW.Visual.Draw(cutter, at, turned, { level = level })
	end

	self:DrawStacker(pos, angles, now, planing, level)
	self:DrawStatusScreen(pos, angles, sawing ~= nil or planing ~= nil)
	self:DrawSawScreen(pos, angles, sawing)
	self:DrawOwnerPlate(pos, angles)


	local text = self:GetLoad()
	if text ~= self.FWLoadText then self.FWLoadText, self.FWList = text, parseLoad(text) end

	local shown, spins, starts = self.FWShown or {}, self.FWSpins or {}, self.FWMoveFrom or {}
	self.FWShown, self.FWSpins, self.FWMoveFrom = shown, spins, starts

	local delta = math.min(FrameTime(), 0.1)
	local moving = self:GetMoveSerial()
	local log = FW.Visual.Shared("Log")
	local travel = FW.Config.SawLine.Travel * FW.UpgradeFactor(self, "speed")
	local bed = Vector(self.BedX, 0, self.DeckHeight)
	local seen = {}

	for _, entry in ipairs(self.FWList or {}) do
		local serial = entry.serial
		local target = self:SlotPos(entry.slot)
		local here = shown[serial] or target
		local logAngles

		seen[serial] = true

		if serial == moving then

			starts[serial] = starts[serial] or here

			local t = math.Clamp((now - self:GetMoveAt()) / math.max(0.1, travel), 0, 1)
			local hop = math.sin(math.min(1, t * 1.4) * math.pi) * 6

			here = LerpVector(t * t * (3 - 2 * t), starts[serial], bed) + Vector(0, 0, hop)
			spins[serial] = ((spins[serial] or 0) - delta * 300) % 360
		else
			starts[serial] = nil

			local gap = target - here
			local length = gap:Length()

			if length > 0.01 then
				local step = math.min(length, ROLL_SPEED * delta)

				here = here + gap * (step / length)
				spins[serial] = ((spins[serial] or 0) + (gap.x < 0 and -1 or 1) * step / RADIUS * 57.3) % 360
			end
		end

		shown[serial] = here
		logAngles = select(2, LocalToWorld(vector_origin, Angle(0, 90, spins[serial] or 0), pos, angles))

		local at = LocalToWorld(here, angle_zero, pos, angles)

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


	local headY = -self.HeadTravel - 8

	if sawing then
		local sawSp = speciesOf(self, "FW.SawSp")
		local _, across = LocalToWorld(vector_origin, Angle(0, 90, 0), pos, angles)

		FW.Visual.Draw(log, LocalToWorld(bed, angle_zero, pos, angles), across, { mul = LOG_MUL, species = sawSp })


		local cut = math.min(1, sawing / 0.88)
		headY = sawing < 0.88 and Lerp(cut, -self.HeadTravel, self.HeadTravel) or Lerp((sawing - 0.88) / 0.12, self.HeadTravel, -self.HeadTravel - 8)
	end

	local head = FW.Visual.Shared("SawLineHead")
	if not head.emergency then FW.Visual.Draw(head, LocalToWorld(Vector(self.BedX, headY, 0), angle_zero, pos, angles), angles, { level = level }) end

	local blade = FW.Visual.Shared("SawLineBlade")

	if not blade.emergency then
		local spin = (sawing and not paused) and (RealTime() * 900) % 360 or 0
		local _, bladeAngles = LocalToWorld(vector_origin, Angle(0, 0, spin), pos, angles)
		local centre = LocalToWorld(Vector(self.BedX, headY, 46), angle_zero, pos, angles)

		FW.Visual.Draw(blade, centre - bladeAngles:Up() * BLADE_RADIUS, bladeAngles, { level = level })
	end


	local dust = math.min(1, (self.FWDustCount or 0) / math.max(1, FW.Config.SawLine.DustPile or 30))

	if dust > 0 then
		local pile = FW.Visual.Shared("SawDust")

		if not pile.emergency then
			FW.Visual.Draw(pile, LocalToWorld(Vector(self.BedX, 2, 0.2), angle_zero, pos, angles), angles,
				{ mul = Vector(0.4 + 0.6 * dust, 0.45 + 1.25 * dust, 0.25 + 0.75 * dust) })
		end
	end


	local packAt = self:GetNWFloat("FW.PackAt", 0)
	local beltTime = FW.Config.SawLine.BeltTime or 3

	if packAt > 0 and now - packAt < beltTime then
		local t = (now - packAt) / beltTime
		local x = Lerp(t, self.BeltFrom, self.BeltTo)

		FW.Visual.Draw(FW.Visual.Shared("PlankBundle"), LocalToWorld(Vector(x, 0, self.BeltHeight), angle_zero, pos, angles), angles,
			{ mul = PACK_MUL, species = speciesOf(self, "FW.PackSp") })
	end

end









local STACK_X, STRAP_XS, LIFT_TOP = 124, { 112.6, 135.4 }, 35
local BOARDS, LAYER, LANES = 12, 1.86, { -3.47, 0, 3.47 }
local BEAM_REST, HEAD_REST, HEAD_LOW = 50, 59, 50.8
local BOARD_UP = 2.4
local INFEED_X, ROUGH = 30, 0.62

local function smooth(t)
	t = math.Clamp(t, 0, 1)

	return t * t * (3 - 2 * t)
end

function ENT:DrawBoards(pos, angles, count, liftZ, species)
	local board = FW.Visual.Shared("PlankBoard")
	if board.emergency then return end

	for index = 0, count - 1 do
		local layer, lane = math.floor(index / 3), index % 3 + 1

		FW.Visual.Draw(board, LocalToWorld(Vector(STACK_X, LANES[lane], liftZ + layer * LAYER + 0.07), angle_zero, pos, angles), angles,
			{ mul = PLANK_MUL, species = species })
	end
end

function ENT:DrawStacker(pos, angles, now, planing, level)
	local outAt = self:GetNWFloat("FW.OutAt", 0)
	local total = FW.Config.SawLine.StrapTime or 2.4
	local liftZ, beamZ, strapDip = LIFT_TOP, BEAM_REST, 0
	local full = LIFT_TOP - (BOARDS / 3) * LAYER

	if outAt > 0 and now - outAt < total then
		local s = (now - outAt) / total * 2.4
		local species = speciesOf(self, "FW.OutSp")

		if s < 0.5 then
			liftZ = Lerp(smooth(s / 0.5), full, LIFT_TOP)
			self:DrawBoards(pos, angles, BOARDS, liftZ, species)
		else
			if s < 1.3 then strapDip = math.sin((s - 0.5) / 0.8 * math.pi) end

			if s < 0.9 then
				self:DrawBoards(pos, angles, BOARDS, LIFT_TOP, species)
			else
				local x = s < 1.3 and STACK_X or Lerp(smooth((s - 1.3) / 1.1), STACK_X, self.OutTo)

				FW.Visual.Draw(FW.Visual.Shared("PlankRefined"), LocalToWorld(Vector(x, 0, LIFT_TOP), angle_zero, pos, angles), angles,
					{ mul = PLANK_MUL, species = species })
			end
		end

		self.FWLiftZ = liftZ
	elseif planing then
		local species = speciesOf(self, "FW.PlaneSp")
		local f = planing * BOARDS
		local placed = math.min(BOARDS, math.floor(f))
		local frac = f - placed
		local layers = math.floor(placed / 3)
		local target = LIFT_TOP - layers * LAYER


		self.FWLiftZ = math.Approach(self.FWLiftZ or target, target, math.min(FrameTime(), 0.1) * 6)
		liftZ = self.FWLiftZ
		self:DrawBoards(pos, angles, placed, liftZ, species)


		local waiting = math.max(0, BOARDS - placed - 1)
		local board = FW.Visual.Shared("PlankBoard")

		if not board.emergency then
			for index = 0, waiting - 1 do
				local layer, lane = math.floor(index / 3), index % 3 + 1

				FW.Visual.Draw(board, LocalToWorld(Vector(INFEED_X, LANES[lane], LIFT_TOP + layer * LAYER + 0.07), angle_zero, pos, angles), angles,
					{ mul = PLANK_MUL, species = species, shade = ROUGH })
			end
		end

		if placed < BOARDS and not board.emergency then
			local lane = placed % 3 + 1
			local rest = liftZ + layers * LAYER + 0.07
			local fromY, fromZ = LANES[waiting % 3 + 1], LIFT_TOP + math.floor(waiting / 3) * LAYER + 0.07
			local x, y, z = STACK_X, LANES[lane], rest
			local shade = 1






			if frac < 0.12 then
				local k = smooth(frac / 0.12)
				x, y, z = Lerp(k, INFEED_X, 46), fromY, Lerp(k, fromZ, LIFT_TOP)
				shade = ROUGH
			elseif frac < 0.42 then
				local k = (frac - 0.12) / 0.3
				x, y, z = Lerp(k, 46, 96), Lerp(smooth(k), fromY, LANES[lane]), LIFT_TOP
				shade = x < CUTTER.x and ROUGH or 1
			elseif frac < 0.58 then
				local k = smooth((frac - 0.42) / 0.16)
				x, z = Lerp(k, 96, STACK_X), Lerp(k, LIFT_TOP, rest + BOARD_UP)
			elseif frac < 0.7 then
				z = rest + BOARD_UP
				beamZ = Lerp(smooth((frac - 0.58) / 0.12), BEAM_REST, z + 1.78)
			elseif frac < 0.84 then
				z = rest + BOARD_UP * (1 - smooth((frac - 0.7) / 0.14))
				beamZ = z + 1.78
			else
				beamZ = Lerp(smooth((frac - 0.84) / 0.16), rest + 1.78, BEAM_REST)
			end

			FW.Visual.Draw(board, LocalToWorld(Vector(x, y, z), angle_zero, pos, angles), angles, { mul = PLANK_MUL, species = species, shade = shade })
		end	else
		self.FWLiftZ = LIFT_TOP
	end

	local lift = FW.Visual.Shared("SawLineLift")
	if not lift.emergency then FW.Visual.Draw(lift, LocalToWorld(Vector(STACK_X, 0, liftZ), angle_zero, pos, angles), angles, { level = level }) end

	local beam = FW.Visual.Shared("SawLineStacker")
	if not beam.emergency then FW.Visual.Draw(beam, LocalToWorld(Vector(STACK_X, 0, beamZ), angle_zero, pos, angles), angles, { level = level }) end

	local head = FW.Visual.Shared("SawLineStrapper")

	if not head.emergency then
		for _, x in ipairs(STRAP_XS) do
			FW.Visual.Draw(head, LocalToWorld(Vector(x, 0, Lerp(strapDip, HEAD_REST, HEAD_LOW)), angle_zero, pos, angles), angles, { level = level })
		end
	end


	if strapDip > 0.97 and (self.FWStrapClick or 0) < now - 0.3 then
		self.FWStrapClick = now
		self:EmitSound("buttons/lever7.wav", 60, 140, 0.4)
	end
end

function ENT:DrawTranslucent()
	self.BaseClass.DrawTranslucent(self)

	local working = (self:StageProgress("FW.SawFrom", "FW.SawTo") or self:StageProgress("FW.PlaneFrom", "FW.PlaneTo")) ~= nil and not self:GetNWBool("FW.Paused", false)

	FW.Tier.DrawTranslucent(self, self:GetPos(), self:GetAngles(), FW.MachineLevel(self), working)
end

function ENT:Think()
	local sawing = self:GetNWFloat("FW.SawTo", 0) > 0 and not self:GetNWBool("FW.Paused", false)
	local planing = self:GetNWFloat("FW.PlaneTo", 0) > 0 and not self:GetNWBool("FW.Paused", false)

	self:UpdateLoop(not self:IsDormant() and (sawing or planing))
	if not self:IsDormant() then FW.Tier.Tick(self, FW.MachineLevel(self), sawing or planing) end



	local group = self:GetCollisionGroup()
	if (group == COLLISION_GROUP_PASSABLE_DOOR or group == COLLISION_GROUP_NONE) and self.FWHullLevel ~= FW.MachineLevel(self) then self:BuildHull(FW.MachineLevel(self)) end


	local sawTo = self:GetNWFloat("FW.SawTo", 0)

	if sawTo > 0 and sawTo ~= self.FWLastSawTo then
		if self.FWLastSawTo ~= nil then self.FWDustCount = math.min(FW.Config.SawLine.DustPile or 30, (self.FWDustCount or 0) + 1) end

		self.FWLastSawTo = sawTo
	elseif self.FWLastSawTo == nil then
		self.FWLastSawTo = sawTo
	end

	if not self:IsDormant() and EyePos():DistToSqr(self:GetPos()) < 1400 * 1400 then
		if sawing and FW.Visual.Chips then
			local y = Lerp(math.min(1, (self:StageProgress("FW.SawFrom", "FW.SawTo") or 0) / 0.88), -self.HeadTravel, self.HeadTravel)

			FW.Visual.Chips(self:LocalToWorld(Vector(self.BedX, y, 40)), self:GetRight() * 0.6 + self:GetUp() * 0.4, 3, 1.4, 0.7, self:GetNWString("FW.SawSp", "") ~= "" and self:GetNWString("FW.SawSp") or nil)
		end

		if planing then
			self.FWDustAt = self.FWDustAt or 0


			local f = (self:StageProgress("FW.PlaneFrom", "FW.PlaneTo") or 0) * 12 % 1

			if FW.Visual.Chips and f > 0.18 and f < 0.39 then
				FW.Visual.Chips(self:LocalToWorld(CUTTER + Vector(2, -4, 4)), self:GetUp() * 0.7 - self:GetRight() * 0.3 + self:GetForward() * 0.3, 2, 1.0, 0.5, self:GetNWString("FW.PlaneSp", "") ~= "" and self:GetNWString("FW.PlaneSp") or nil)
			end

			if CurTime() >= self.FWDustAt then
				self.FWDustAt = CurTime() + 0.35
				FW.Visual.Dust(self:LocalToWorld(Vector(96, 0, 42)), 2, 4, { 232, 205, 160 })

				FW.Visual.Smoke(self:LocalToWorld(Vector(56, 26, 90)))
			end
		end


		if sawing or planing then
			self.FWExhaustAt = self.FWExhaustAt or 0

			if CurTime() >= self.FWExhaustAt then
				self.FWExhaustAt = CurTime() + 0.6
				FW.Visual.Smoke(self:LocalToWorld(EXHAUST))
			end
		end
	end

	self:SetNextClientThink(CurTime() + ((sawing or planing) and 0.08 or 0.4))

	return true
end





function ENT:UpdateLoop(working)
	if working and not self.FWLoop then
		local path = FW.Sound("MachineLoop")
		if not path then return end

		self.FWLoop = CreateSound(self, path)
		self.FWLoop:SetSoundLevel(68)
		self.FWLoop:PlayEx(0.45, 112)

		local diesel = FW.Sound("GeneratorLoop")

		if diesel then
			self.FWDiesel = CreateSound(self, diesel)
			self.FWDiesel:SetSoundLevel(64)
			self.FWDiesel:PlayEx(0.3, 96)
		end
	elseif not working and self.FWLoop then
		self.FWLoop:Stop()
		self.FWLoop = nil

		if self.FWDiesel then
			self.FWDiesel:Stop()
			self.FWDiesel = nil
		end
	end
end

function ENT:RemovedClient()
	self:UpdateLoop(false)
end





local SCREEN_AT, SCREEN_ANG, SCREEN_SCALE = Vector(5.5, -54.62, 40), Angle(0, 0, 90), 0.05
local SCREEN_W, SCREEN_H = 180, 120



local GRAVURE = Color(52, 32, 18)

local function ecran(w, h, titre, etat, couleur, voyant)
	local D, UI = FW.D, FW.UI

	D.Boite(0, 0, w, h, 8, D.ENCRE0, 255)
	D.Boite(0, 0, w, 20, 8, D.ARDOISE, 255)
	D.Rect(0, 12, w, 8, D.ARDOISE, 255)
	UI.Text(UI.Fit(titre, "FW.ScreenTiny", w - 12), "FW.ScreenTiny", 7, 10, D.MENTHE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	D.Boite(7, 26, 12, 12, 6, couleur, voyant)
	UI.Text(UI.Fit(etat, "FW.ScreenTiny", w - 32), "FW.ScreenTiny", 25, 32, couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function ENT:DrawStatusScreen(pos, angles, working)
	if EyePos():DistToSqr(pos) > 420 * 420 then return end

	local D, UI = FW.D, FW.UI
	local at, ang = LocalToWorld(SCREEN_AT, SCREEN_ANG, pos, angles)
	local fuel = self:GetNWFloat("FW.Fuel", 0)
	local tank = FW.Config.SawLine.Tank
	local empty = fuel < FW.Config.SawLine.FuelPerLog
	local list = self.FWList or {}
	local state, color, light = FW.L("line_screen_idle"), D.OR, 255

	if working and not self:GetNWBool("FW.Paused", false) then

		state, color, light = FW.L("line_screen_running"), D.VALIDE, 150 + 105 * math.abs(math.sin(RealTime() * 3))
	elseif empty then
		state, color, light = FW.L("line_screen_empty"), D.CORAIL, 140 + 115 * math.abs(math.sin(RealTime() * 3))
	end

	cam.Start3D2D(at, ang, SCREEN_SCALE)
		ecran(SCREEN_W, SCREEN_H, FW.L("line_screen_title"), state, color, light)
		UI.Text(FW.L("line_screen_fuel", math.floor(fuel), tank), "FW.ScreenTiny", 7, 54, UI.Color("Text", 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		D.Barre(7, 64, SCREEN_W - 14, 9, fuel / tank, empty and D.CORAIL or D.SARCELLE, 255, D.CRAIE, 30)
		UI.Text(FW.L("line_screen_logs", #list, self:ClientCapacity()), "FW.ScreenTiny", 7, 92, UI.Color("Text", 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end




local SAW_AT, SAW_W, SAW_H = Vector(-87.5, -48.42, 48.2), 160, 108

function ENT:DrawSawScreen(pos, angles, sawing)
	if EyePos():DistToSqr(pos) > 420 * 420 then return end

	local D, UI = FW.D, FW.UI
	local at, ang = LocalToWorld(SAW_AT, SCREEN_ANG, pos, angles)
	local list = self.FWList or {}
	local species = self:GetNWString("FW.SawSp", "")
	local paused = self:GetNWBool("FW.Paused", false)
	local state, color = FW.L("saw_screen_empty"), UI.Color("Muted")

	if sawing and not paused then
		state, color = FW.L("saw_screen_cutting"), D.VALIDE
	elseif #list > 0 then
		state, color = FW.L("saw_screen_ready"), D.OR
	end

	cam.Start3D2D(at, ang, SCREEN_SCALE)
		ecran(SAW_W, SAW_H, FW.L("saw_screen_title"), state, color, 255)

		if sawing and species ~= "" then
			UI.Text(UI.Fit(FW.SpeciesName(species), "FW.ScreenTiny", SAW_W - 14), "FW.ScreenTiny", 7, 54, UI.Color("Text", 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			D.Barre(7, 64, SAW_W - 14, 9, sawing, D.SARCELLE, 255, D.CRAIE, 30)
		end

		UI.Text(FW.L("line_screen_logs", #list, self:ClientCapacity()), "FW.ScreenTiny", 7, 92, UI.Color("Text", 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end





local PLATE_AT, PLATE_ANG, PLATE_SCALE = Vector(-155.9, 23, 40.0), Angle(0, -90, 90), 0.1

function ENT:DrawOwnerPlate(pos, angles)
	if EyePos():DistToSqr(pos) > 900 * 900 then return end

	local owner = self:GetFWOwner()
	local name = IsValid(owner) and owner:Nick() or self:GetNWString("FW.OwnerName", "")
	if name == "" then return end

	local at, ang = LocalToWorld(PLATE_AT, PLATE_ANG, pos, angles)

	cam.Start3D2D(at, ang, PLATE_SCALE)
		FW.UI.Text(FW.UI.Fit(name, "FW.Screen", 440), "FW.Screen", 230, 30, GRAVURE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end
function ENT:PanelContent()
	local list = self.FWList or parseLoad(self:GetLoad())
	local lines = { FW.L("panel_load", #list, self:ClientCapacity()) }

	if not self:GetPowered() then
		lines[2] = FW.L("panel_no_power")
	elseif #list > 0 and self:GetNWFloat("FW.Fuel", 0) < FW.Config.SawLine.FuelPerLog and self:GetNWFloat("FW.SawTo", 0) <= 0 then
		lines[2] = FW.L("panel_sawline_no_fuel")
	elseif self:GetNWFloat("FW.SawTo", 0) > 0 or self:GetNWFloat("FW.PlaneTo", 0) > 0 then
		lines[2] = FW.L("panel_sawline_working")
	else
		lines[2] = FW.L(#list > 0 and "panel_deck_feeding" or "panel_sawline_idle")
	end

	return FW.L("ent_sawline"), lines, self:StageProgress("FW.PlaneFrom", "FW.PlaneTo") or self:StageProgress("FW.SawFrom", "FW.SawTo")
end

