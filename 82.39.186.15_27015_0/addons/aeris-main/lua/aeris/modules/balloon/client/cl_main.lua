-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/balloon/client/cl_main.lua
local CFG = Aeris.Balloon.Config
local STATES = Aeris.Balloon.States

local BALLOON_CLASS = "ent_aeris_balloon"
local WIND_SOUND = "aeris/attacks/air/wind_loop.wav"
local WIND_PITCH = 80
local WIND_VOLUME, CLOUD_VOLUME = 0.12, 0.3
local SOUND_FADE = 0.25
local BLIP_SIZE = 19

local blips = {}

function Aeris.Balloon.GetBalloon(line)
	for _, balloon in ipairs(Aeris.GetByClass(BALLOON_CLASS)) do
		if IsValid(balloon) and balloon:GetLine() == line then return balloon end
	end
end

local function formatSeconds(seconds)
	return math.max(math.ceil(seconds), 0) .. " s"
end

function Aeris.Balloon.GetStatus(line, index)
	local balloon = Aeris.Balloon.GetBalloon(line)
	if not balloon then return "Hors service", "" end

	local isHere = balloon:GetDock() == index
	if balloon:GetState() == STATES.FLYING then
		local left = formatSeconds(Aeris.Balloon.GetTimeLeft(balloon))
		if isHere then return "En vol", "Arrivée là-bas dans " .. left end

		return "Arrive dans " .. left, "Reste sur le quai"
	end

	if not isHere then return "De l'autre côté", "E : l'appeler" end

	local seats = balloon:GetPassengerCount() .. " / " .. #CFG.Slots .. " à bord"
	if balloon:GetState() == STATES.BOARDING then
		return "Départ dans " .. formatSeconds(balloon:GetStamp() - CurTime()), seats
	end

	return "Prêt à partir", "E : monter à bord"
end

function Aeris.Balloon.IsRising(balloon)
	local line, from, time = balloon:GetLine(), balloon:GetDock(), Aeris.Balloon.GetFlightTime(balloon)
	local now = Aeris.Balloon.GetFlightPlace(line, from, time)

	return Aeris.Balloon.GetFlightPlace(line, from, time + 0.05).z > now.z
end

function Aeris.Balloon.GetVisibility(balloon)
	if Aeris.Balloon.GetRide(LocalPlayer()) == balloon then return 1 end

	local _, near = Aeris.Balloon.GetCloud(balloon)

	return 1 - math.Clamp(near * 2 - 1, 0, 1)
end

local function setWind(balloon, volume)
	local sound = balloon.windSound
	if not sound then
		if volume <= 0 then return end

		sound = CreateSound(balloon, WIND_SOUND)
		balloon.windSound = sound
	end

	if not sound:IsPlaying() then sound:PlayEx(0, WIND_PITCH) end
	sound:ChangeVolume(volume, SOUND_FADE)
end

function Aeris.Balloon.UpdateSounds(balloon)
	if (balloon.nextSound or 0) > RealTime() then return end

	balloon.nextSound = RealTime() + SOUND_FADE
	local isRiding = Aeris.Balloon.GetRide(LocalPlayer()) == balloon and balloon:GetState() == STATES.FLYING
	local wind = isRiding and WIND_VOLUME + Aeris.Balloon.GetCloud(balloon) * CLOUD_VOLUME or 0
	setWind(balloon, wind)
end

function Aeris.Balloon.StopSounds(balloon)
	if balloon.windSound then balloon.windSound:Stop() end
end

function Aeris.Balloon.RefreshBlips()
	local all = Aeris.HUD.Config.MinimapBlips
	for _, blip in ipairs(blips) do table.RemoveByValue(all, blip) end

	blips = {}
	local map = Aeris.Balloon.GetMap()
	if not map then return end

	for _, docks in ipairs(map.Lines) do
		for _, dock in ipairs(docks) do
			local blip = {icon = CFG.BlipIcon, pos = dock.pos, size = BLIP_SIZE}
			blips[#blips + 1] = blip
			all[#all + 1] = blip
		end
	end
end

hook.Add("Aeris:Loaded", "aeris/balloon/add-blips", Aeris.Balloon.RefreshBlips)

local function fitPassenger(ply)
	local mins, maxs = ply:GetModelBounds()
	local scale = ply:GetModelScale()
	local height = maxs.z * scale
	local width = math.max(maxs.x - mins.x, maxs.y - mins.y) * scale
	local fit = math.min(CFG.PassengerHeight / height, CFG.PassengerWidth / width, 1)

	local matrix = Matrix()
	matrix:Scale(Vector(fit, fit, fit))
	ply:EnableMatrix("RenderMultiply", matrix)
	ply.AerisBalloonFit = true
end

hook.Add("PrePlayerDraw", "aeris/balloon/place-passengers", function(ply)
	if Aeris.Balloon.IsAboard(ply) then
		if not ply.AerisBalloonFit and Aeris.Fight.IsPokemonPlayer(ply) then fitPassenger(ply) end
		ply:SetRenderAngles(Angle(0, ply:EyeAngles().y, 0))
		ply:InvalidateBoneCache()
		ply:SetupBones()
	elseif ply.AerisBalloonFit then
		ply:DisableMatrix("RenderMultiply")
		ply.AerisBalloonFit = nil
	end
end)

