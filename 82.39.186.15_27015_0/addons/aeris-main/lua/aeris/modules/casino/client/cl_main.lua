-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/casino/client/cl_main.lua
local Casino = Aeris.Casino
local CFG = Casino.Config

local CAMERA_FOV = 60
local CAMERA_TIME = 0.6
local SOUND_LEVEL = 62
local VIEW_MARGIN = 120

Casino.Views = Casino.Views or {}

local camera

function Casino:PlayAt(station, name, volume, pitch)
	sound.Play(CFG.Sounds[name], station.center, SOUND_LEVEL, pitch or 100, volume or 0.5)
end

function Casino:GetOpened()
	return camera and camera.station
end

function Casino:GetCameraOrigin()
	return camera and camera.origin
end

net.Receive("Aeris:Casino:State", function()
	local station = Casino:GetStations()[net.ReadUInt(Casino.STATION_BITS)]
	if station then Casino.Views[station.kind].Read(station) end
end)

net.Receive("Aeris:Casino:Open", function()
	local station = Casino:GetStations()[net.ReadUInt(Casino.STATION_BITS)]
	if not station then return end

	local model = station.model
	local origin, look = Casino:ToWorld(station, model.camera), Casino:ToWorld(station, model.look)
	camera = {
		station = station,
		start = RealTime(),
		from = EyePos(),
		fromAngles = EyeAngles(),
		origin = origin,
		angles = (look - origin):Angle()
	}
	Casino:OpenInterface(station)
end)

net.Receive("Aeris:Casino:Close", function()
	if IsValid(Casino.vInterface) then Casino.vInterface:Remove() end
end)

function Casino:OnInterfaceClosed()
	if not camera then return end

	Aeris.ThirdPerson:SnapCamera(camera.origin, camera.angles)
	camera = nil
	net.Start("Aeris:Casino:Leave")
	net.SendToServer()
end

hook.Add("CalcView", "aeris/casino/camera", function()
	if not camera then return end

	local blend = math.ease.InOutCubic(math.min((RealTime() - camera.start) / CAMERA_TIME, 1))

	return {
		origin = LerpVector(blend, camera.from, camera.origin),
		angles = LerpAngle(blend, camera.fromAngles, camera.angles),
		fov = CAMERA_FOV,
		drawviewer = true
	}
end)

hook.Add("PrePlayerDraw", "aeris/casino/clear-view", function(ply)
	if camera and camera.station.kind == "slots" and ply:GetPos():DistToSqr(camera.origin) < VIEW_MARGIN ^ 2 then
		return true
	end
end)

hook.Add("PostDrawTranslucentRenderables", "aeris/casino/draw", function(isDepth, isSkybox)
	if isDepth or isSkybox or render.GetRenderTarget() ~= nil then return end

	local eye, forward = EyePos(), EyeVector()
	for _, station in ipairs(Casino:GetStations()) do
		local offset = station.center - eye
		local isAhead = offset:Dot(forward) > -VIEW_MARGIN
		if isAhead and offset:LengthSqr() < CFG.DrawDistance ^ 2 then Casino.Views[station.kind].Draw(station) end
	end
end)

function Casino.IsUsePress()
	local binding = input.LookupBinding("+use")
	if not binding or not input.IsButtonDown(input.GetKeyCode(binding)) then return false end

	return Casino:Find(LocalPlayer()) ~= nil
end

hook.Add("Aeris:Seats:Hints", "aeris/casino/hints", function(ply, seatedHints)
	local station = Casino:Find(ply)
	if not station then return end
	if not seatedHints then return {{bind = "+use", text = Casino.Views[station.kind].Config.action}} end

	return {{bind = "+attack", text = "Jouer"}, unpack(seatedHints)}
end)

