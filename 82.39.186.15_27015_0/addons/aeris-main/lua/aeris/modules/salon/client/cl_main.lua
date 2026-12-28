-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/salon/client/cl_main.lua
local CFG = Aeris.Salon.Config

local OPEN_DELAY = 1.5
local CAMERA_TIME = 0.8
local CAMERA_FOV = 62
local CAMERA_LIFT = Vector(0, 0, 30)
local CAMERA_RADIUS = Vector(4, 4, 4)
local MARGIN = 40
local BASE_RATIO = 4 / 3

local requested = 0
local camera

local function getModule(npc)
	return Aeris[CFG.Services[npc:GetClass()].module]
end

function Aeris.Salon:Request(npc)
	if not IsValid(npc) then return end

	requested = RealTime()
	net.Start("Aeris.Salon:Start")
	net.WriteEntity(npc)
	net.SendToServer()
end

local function startCamera(npc, frame)
	camera = {
		frame = frame,
		offset = CFG.Services[npc:GetClass()].camera,
		start = RealTime(),
		from = EyePos(),
		fromAngles = EyeAngles()
	}
	Aeris.NPC.bDialogCamera = true
	Aeris.HUD.Hidden = true
end

local function stopCamera()
	if not camera then return end

	camera = nil
	Aeris.NPC.bDialogCamera = false
	Aeris.HUD.Hidden = nil
end

local function placeOnSide(frame)
	Aeris:DrawBackground(nil)
	frame.Center = function(self)
		self:SetPos(ScrW() - self:GetWide() - RY(MARGIN), (ScrH() - self:GetTall()) / 2)
	end
	frame:Center()
end

local function onClosed()
	stopCamera()
	net.Start("Aeris.Salon:Stop")
	net.SendToServer()
end

local function openInterface(npc, isSeated)
	local service = getModule(npc)
	service:OpenInterface(npc)

	local frame = service.vInterface
	if not IsValid(frame) then return onClosed() end

	local remove = frame.OnRemove
	frame.OnRemove = function(self)
		remove(self)
		onClosed()
	end
	if not isSeated then return end

	placeOnSide(frame)
	startCamera(npc, frame)
end

net.Receive("Aeris.Salon:Open", function()
	local npc, isSeated = net.ReadEntity(), net.ReadBool()
	timer.Create("Aeris.Salon:Open", math.max(0, requested + OPEN_DELAY - RealTime()), 1, function()
		if IsValid(npc) then openInterface(npc, isSeated) else onClosed() end
	end)
end)

net.Receive("Aeris.Salon:Closed", function()
	timer.Remove("Aeris.Salon:Open")
	for _, service in pairs(CFG.Services) do
		local frame = Aeris[service.module].vInterface
		if IsValid(frame) then frame:Close() end
	end
end)

local function getSeatView()
	local ply, offset = LocalPlayer(), camera.offset
	local ang = Angle(0, ply:GetNWFloat(Aeris.Seats.NW_YAW), 0)
	local center = ply:GetNWVector(Aeris.Seats.NW_ANCHOR) + ang:Forward() * 8 + CAMERA_LIFT
	local trace = util.TraceHull({
		start = center + vector_up * offset.z,
		endpos = center + ang:Forward() * offset.x + ang:Right() * offset.y + vector_up * offset.z,
		mins = -CAMERA_RADIUS,
		maxs = CAMERA_RADIUS,
		mask = MASK_SOLID_BRUSHONLY
	})

	return trace.HitPos, (center - trace.HitPos):Angle()
end

local function getSideAngle()
	local free = (ScrW() - camera.frame:GetWide() - RY(MARGIN)) / ScrW()
	local halfWidth = math.tan(math.rad(CAMERA_FOV / 2)) * ScrW() / ScrH() / BASE_RATIO

	return math.deg(math.atan((1 - free) * halfWidth))
end

hook.Add("CalcView", "aeris/salon/camera", function()
	if not camera or not IsValid(camera.frame) then return end

	local pos, angles = getSeatView()
	local blend = math.ease.InOutCubic(math.min((RealTime() - camera.start) / CAMERA_TIME, 1))

	return {
		origin = LerpVector(blend, camera.from, pos),
		angles = LerpAngle(blend, camera.fromAngles, angles - Angle(0, getSideAngle(), 0)),
		fov = CAMERA_FOV,
		drawviewer = true
	}
end)

