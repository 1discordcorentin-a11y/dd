-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_generator/cl_init.lua
include("shared.lua")

local FW = ForestWorks
local UI = FW.UI

ENT.ViewRadius = 70
ENT.ViewHeight = 80


function ENT:Draw()
	local visual = self:GetVisual()
	if not visual then return end

	local pos = self:GetPos()

	if self:IsRunning() then
		local time, load = RealTime(), 1 + self:GetBusy() * 0.25

		pos = pos + Vector(math.sin(time * 61) * 0.1, math.sin(time * 53) * 0.1, math.abs(math.sin(time * 47)) * 0.18) * load
	end

	FW.Visual.Draw(visual, pos, self:GetAngles())
end

local SCALE = 0.05




local function minutesLeft(ent)
	local cfg = FW.Config.Generator
	local draw = (cfg.IdlePerMinute + cfg.WorkPerMinute * ent:GetBusy()) / 60

	return draw > 0 and math.floor(ent:GetFuel() / draw / 60) or 0
end

function ENT:DrawScreen()
	local limit = FW.Config.Generator.TabletDistance
	if EyePos():DistToSqr(self:GetPos()) > limit * limit then return end

	local pos, angles = LocalToWorld(self.ScreenPos, self.ScreenAngle, self:GetPos(), self:GetAngles())
	pos = pos + angles:Up() * 0.12


	if (EyePos() - pos):Dot(angles:Up()) <= 0 then return end

	local w, h = self.ScreenSize[1] / SCALE, self.ScreenSize[2] / SCALE

	cam.Start3D2D(pos, angles, SCALE)
		self:PaintScreen(-w / 2, -h / 2, w, h)
	cam.End3D2D()
end


function ENT:PaintScreen(x, y, w, h)
	local D = FW.D
	local running = self:IsRunning()
	local fuel = self:GetFuel() / FW.Config.Generator.Tank
	local glow = running and 255 or 150

	D.Boite(x, y, w, h, 12, D.ENCRE0, 255)
	D.Boite(x + 8, y + 8, w - 16, 42, 10, D.ARDOISE, glow)
	UI.Icon("ui_bolt", x + 18, y + 17, 24, UI.Color("Accent", glow))
	UI.Text(FW.L("tablet_title"), "FW.Screen", x + 52, y + 29, UI.Color("Text", glow), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local state = FW.L(running and "tablet_on" or (self:GetOn() and "tablet_empty" or "tablet_off"))
	local pill = UI.TextWidth(state, "FW.ScreenTiny") + 20
	local tone = running and D.VALIDE or D.CORAIL

	D.Boite(x + w - 16 - pill, y + 17, pill, 24, 12, tone, 70)
	UI.Text(state, "FW.ScreenTiny", x + w - 16 - pill / 2, y + 29, tone, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	UI.Text(FW.L("tablet_fuel", math.floor(fuel * 100 + 0.5)), "FW.ScreenBody", x + 16, y + 70, UI.Color("Text", glow * 0.7), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	D.Barre(x + 16, y + 86, w - 32, 14, fuel, fuel < 0.2 and D.CORAIL or D.SARCELLE, glow, D.CRAIE, 30)

	UI.Text(FW.L("tablet_links", self:GetLinks(), FW.Config.Power.MaxMachines), "FW.ScreenBody", x + 16, y + 126, UI.Color("Text", glow), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI.Text(FW.L("tablet_busy", self:GetBusy()), "FW.ScreenBody", x + w - 16, y + 126, UI.Color("Good", glow), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local footer = running and FW.L("tablet_minutes", minutesLeft(self)) or FW.L("tablet_hint", FW.UseKey())
	UI.Text(UI.Fit(footer, "FW.ScreenTiny", w - 32), "FW.ScreenTiny", x + 16, y + h - 22, UI.Color("Text", glow * 0.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function ENT:DrawTranslucent()
	self:DrawScreen()
end




function ENT:UpdateLoop(running)
	if running and not self.FWLoop then
		local path = FW.Sound("GeneratorLoop")
		if not path then return end

		self.FWLoop = CreateSound(self, path)
		self.FWLoop:SetSoundLevel(68)
		self.FWLoop:PlayEx(0.5, 92)
	elseif not running and self.FWLoop then
		self.FWLoop:Stop()
		self.FWLoop = nil
	end

	if self.FWLoop then self.FWLoop:ChangePitch(92 + self:GetBusy() * 4, 0.5) end
end

function ENT:Think()
	local running = not self:IsDormant() and self:IsRunning()

	if running then FW.Visual.Dust(self:LocalToWorld(Vector(-14, 30, 53)), 1 + math.min(2, self:GetBusy()), 4, { 70, 70, 72 }) end

	self:UpdateLoop(running)
	self:SetNextClientThink(CurTime() + 0.5)

	return true
end

function ENT:NotifyShouldTransmit(visible)
	if not visible then self:UpdateLoop(false) end
end

function ENT:RemovedClient()
	self:UpdateLoop(false)
end




local CABLE = Material("cable/cable2")
local CABLE_COLOR = Color(40, 40, 42)



local fed, carriers, generators, nextScan = {}, {}, 0, 0

local function scan()
	for index = #fed, 1, -1 do fed[index] = nil end
	for index = #carriers, 1, -1 do carriers[index] = nil end

	generators = #ents.FindByClass("fw_generator")
	if generators == 0 then return end

	for class in pairs(FW.Config.Power.Classes) do
		for _, ent in ipairs(ents.FindByClass(class)) do
			if ent.GetPowerSource and IsValid(ent:GetPowerSource()) and not ent:IsDormant() then fed[#fed + 1] = ent end
		end
	end

	for _, ply in player.Iterator() do
		if IsValid(ply:GetNWEntity("FW.Cable")) then carriers[#carriers + 1] = ply end
	end
end


local POINTS = {}
for index = 1, 28 do POINTS[index] = Vector() end

local count = 0

local function add(x, y, z)
	count = count + 1
	POINTS[count]:SetUnpacked(x, y, z)
end

local function drawCable(from, to, fromGround, toGround)
	local steps = math.Clamp(math.floor(from:Distance(to) / 40), 2, 24)
	count = 0

	add(from.x, from.y, from.z)
	add(from.x, from.y, fromGround + 1.2)

	for index = 1, steps - 1 do
		local t = index / steps
		add(Lerp(t, from.x, to.x), Lerp(t, from.y, to.y), Lerp(t, fromGround, toGround) + 1.2 + math.sin(t * math.pi * 3) * 0.4)
	end

	add(to.x, to.y, toGround + 1.2)
	add(to.x, to.y, to.z)

	render.StartBeam(count)

	local along = 0

	for index = 1, count do
		if index > 1 then along = along + POINTS[index]:Distance(POINTS[index - 1]) end

		render.AddBeam(POINTS[index], 1.5, along / 24, CABLE_COLOR)
	end

	render.EndBeam()
end

hook.Add("PostDrawOpaqueRenderables", "ForestWorks.Cables", function(depth, skybox)
	if depth or skybox then return end

	local now = RealTime()

	if now >= nextScan then
		nextScan = now + 0.5
		scan()
	end

	if generators == 0 then return end


	render.SetMaterial(CABLE)

	for _, ply in ipairs(carriers) do
		local generator = IsValid(ply) and ply:GetNWEntity("FW.Cable")

		if IsValid(generator) and ply:Alive() and not ply:IsDormant() then
			local hand

			if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
				local view = Angle(0, EyeAngles().y, 0)
				hand = EyePos() + view:Forward() * 14 + view:Right() * 9 - Vector(0, 0, 15)
			else
				local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
				local matrix = bone and ply:GetBoneMatrix(bone)
				hand = matrix and matrix:GetTranslation() or ply:GetPos() + Vector(0, 0, 40)
			end

			drawCable(generator:LocalToWorld(generator.Socket or vector_origin), hand, generator:GetPos().z, ply:GetPos().z)
		end
	end

	if #fed == 0 then return end

	local limit = FW.Config.Generator.CableDistance
	local eye = EyePos()

	for _, machine in ipairs(fed) do
		local generator = IsValid(machine) and machine:GetPowerSource()

		if IsValid(generator) and eye:DistToSqr(machine:GetPos()) < limit * limit then
			local from = generator:LocalToWorld(generator.Socket or vector_origin)
			local mins, maxs = machine:OBBMins(), machine:OBBMaxs()
			local local_ = machine:WorldToLocal(from)
			local socket = Vector(math.Clamp(local_.x, mins.x, maxs.x), math.Clamp(local_.y, mins.y, maxs.y), 8)

			drawCable(from, machine:LocalToWorld(socket), generator:GetPos().z, machine:GetPos().z)
		end
	end
end)

