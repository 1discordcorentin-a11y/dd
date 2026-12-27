-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/autorun/marnal_mrp_marnal_ws_loader.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
MarnalWS = MarnalWS or {}
function MarnalWS.Delay(vehicle, delay, callback)
	timer.Simple(delay, function()
		if IsValid(vehicle) == false then return end
		callback()
	end)
end

-- Material() is costly; the HUD, optic and fuel overlays resolve the same literal paths every frame.
local materials = {}
function MarnalWS.Material(path)
	local material = materials[path]
	if not material then
		material = Material(path)
		materials[path] = material
	end
	return material
end

-- Rocket impact predictor of the helicopter HUDs: fixed 0.05 s steps over 2.5 s of flight keep the
-- trace count independent of the frame rate; the point is refreshed at 30 Hz and reused in between.
local ROCKET_IMPACT_DT = 0.05
local ROCKET_IMPACT_STEPS = 50
local ROCKET_IMPACT_INTERVAL = 1 / 30
local impactResult = {}
local impactTrace = {mask = MASK_SOLID_BRUSHONLY, output = impactResult}
local impactVel, impactGrav, impactStep = Vector(), Vector(), Vector()
local impactFrom, impactTo = Vector(), Vector()

function MarnalWS.RocketImpact(vehicle, speed, pitch)
	local now = CurTime()
	local impactPos = vehicle._rocketImpactPos

	if impactPos and vehicle._rocketImpactSpeed == speed and now < vehicle._nextRocketImpact then
		return impactPos
	end

	if not impactPos then
		impactPos = Vector()
		vehicle._rocketImpactPos = impactPos
	end

	vehicle._rocketImpactSpeed = speed
	vehicle._nextRocketImpact = now + ROCKET_IMPACT_INTERVAL

	local angles = pitch and vehicle:LocalToWorldAngles(Angle(pitch, 0, 0)) or vehicle:GetAngles()
	impactVel:Set(angles:Forward())
	impactVel:Mul(speed)
	impactGrav:Set(physenv.GetGravity())
	impactGrav:Mul(ROCKET_IMPACT_DT)
	-- Half a gravity step first: every step then ends exactly on P0 + V0 * t + g * t^2 / 2.
	impactStep:Set(impactGrav)
	impactStep:Mul(0.5)
	impactVel:Add(impactStep)

	local from, to = impactFrom, impactTo
	from:Set(vehicle:GetPos() + vehicle:GetUp() * 50)
	for _ = 1, ROCKET_IMPACT_STEPS do
		impactStep:Set(impactVel)
		impactStep:Mul(ROCKET_IMPACT_DT)
		to:Set(from)
		to:Add(impactStep)
		impactTrace.start = from
		impactTrace.endpos = to
		util.TraceLine(impactTrace)

		if impactResult.Hit then
			impactPos:Set(impactResult.HitPos)

			return impactPos
		end

		from, to = to, from
		impactVel:Add(impactGrav)
	end

	impactPos:Set(from)

	return impactPos
end

-- Radar contacts of the vehicle HUDs: one entity pass at 10 Hz (countermeasures included); the HUD
-- draws the cached list every frame from the live entity positions.
local RADAR_SCAN_INTERVAL = 0.1
local RADAR_FLARE_CLASSES = {
	gtav_cm_flare = true,
	sw_flr = true,
	lvs_missile_countermeasure = true,
	misc_flare = true,
}
local radarContacts = {
	air = function(v)
		return (v.LFS and v:GetEngineActive()) or (v.LVS and (v:GetVehicleType() == "helicopter"
			or v:GetVehicleType() == "plane")) or (v.isWacAircraft and v.active)
	end,
	lvs = function(v)
		return (v.LFS and v:GetEngineActive()) or v.LVS or (v.isWacAircraft and v.active)
	end,
	ground = function(v)
		return (v.LVS and (v:GetVehicleType() == "car" or v:GetVehicleType() == "tank") and v:GetEngineActive())
			or v.IsSimfphyscar
	end,
}

function MarnalWS.RadarPings(vehicle, radius, kind)
	local pings = vehicle._radarPings

	if not pings then
		pings = {}
		vehicle._radarPings = pings
	end

	local fresh = vehicle._radarPingsKind == kind and vehicle._radarPingsRadius == radius
	local now = CurTime()

	if fresh and now < vehicle._nextRadarScan then
		-- Contacts removed since the scan must not reach the HUD's GetPos calls.
		for i = #pings, 1, -1 do
			if not IsValid(pings[i]) then table.remove(pings, i) end
		end

		return pings
	end

	vehicle._radarPingsKind, vehicle._radarPingsRadius = kind, radius
	vehicle._nextRadarScan = now + RADAR_SCAN_INTERVAL

	local isContact = radarContacts[kind]
	local radarPos, radiusSqr = vehicle:GetPos(), radius * radius
	local count = 0
	for _, v in ents.Iterator() do
		if (v.LFS or v.LVS or v.isWacAircraft or v.IsSimfphyscar or v.Fired or v.IsRocket or v.Armed or v.Burnt)
			and v ~= vehicle and v:GetPos():DistToSqr(radarPos) <= radiusSqr then
			if isContact(v) then
				count = count + 1
				pings[count] = v
			end

			if v.Fired or v.IsRocket or v.Armed or v.Burnt then
				count = count + 1
				pings[count] = v
			end
		end

		if RADAR_FLARE_CLASSES[v:GetClass()] then
			count = count + 1
			pings[count] = v
		end
	end

	for i = #pings, count + 1, -1 do
		pings[i] = nil
	end

	return pings
end

-- Thermal sights: the materials are applied once when the view opens, then to the entities created while it
-- stays open; a 1 Hz sweep catches colour/material changes and entities coming back into the PVS. One
-- client-wide state: the local player looks through a single sight, and two owners would record each other's
-- thermal material as the original one.
local XRAY_HOOK = "MarnalWS.XRay"
local XRAY_MATERIAL = "marnal/vehicules/mrp/xray/living"
local XRAY_SWEEP_INTERVAL = 1
local XRAY_WHITE = Color(255, 255, 255, 255)
local xrayActive, xrayOwner, xrayFX, nextXRaySweep = false, nil, nil, 0
local xrayMats, xrayColors = {}, {}

local function XRayApply(v)
	if string.sub(v:GetModel() or "", -3) ~= "mdl" then return end

	local col = v:GetColor()

	if col.a <= 0 then return end

	if col.r ~= 255 or col.g ~= 255 or col.b ~= 255 or col.a ~= 255 then
		xrayColors[v] = col
		v:SetColor(XRAY_WHITE)
	end

	-- Compared with the material actually applied, so a sweep never records it as the original one.
	local mat = v:GetMaterial()

	if mat ~= XRAY_MATERIAL then
		xrayMats[v] = mat
		v:SetMaterial(XRAY_MATERIAL)
	end
end

local function XRayCreated(ent)
	-- Model, colour and material are only set after OnEntityCreated.
	timer.Simple(0, function()
		if xrayActive and IsValid(ent) then XRayApply(ent) end
	end)
end

local function XRayRemoved(ent, fullUpdate)
	-- A full update keeps the client entity and its overridden material: its record must survive.
	if fullUpdate then return end

	if ent == xrayOwner then
		MarnalWS.StopXRay(ent)

		return
	end

	xrayMats[ent], xrayColors[ent] = nil, nil
end

local function XRayLeave()
	-- Client side, LVS only runs it for the local player: whatever sight was open is closed.
	MarnalWS.StopXRay()
end

-- Called every frame while the sight shows the thermal view. The vehicle (optional) stops it when removed; fx
-- (optional) is drawn in RenderScreenspaceEffects, left out when the caller draws its own.
function MarnalWS.StartXRay(vehicle, fx)
	if fx and fx ~= xrayFX then
		xrayFX = fx
		hook.Add("RenderScreenspaceEffects", XRAY_HOOK, fx)
	end

	if vehicle then xrayOwner = vehicle end

	local now = CurTime()

	if xrayActive and now < nextXRaySweep then return end

	if not xrayActive then
		xrayActive = true
		hook.Add("OnEntityCreated", XRAY_HOOK, XRayCreated)
		hook.Add("EntityRemoved", XRAY_HOOK, XRayRemoved)
		hook.Add("LVS.PlayerLeaveVehicle", XRAY_HOOK, XRayLeave)
	end

	nextXRaySweep = now + XRAY_SWEEP_INTERVAL
	for _, v in ents.Iterator() do
		XRayApply(v)
	end
end

-- vehicle (optional): only stops the view that vehicle opened. keepRenderMode: the vehicle sights always forced
-- RENDERMODE_TRANSALPHA on restore, the helicopter HUD reset never did.
function MarnalWS.StopXRay(vehicle, keepRenderMode)
	if not xrayActive then return end

	if vehicle and vehicle ~= xrayOwner then return end

	xrayActive, xrayOwner, xrayFX = false, nil, nil
	hook.Remove("RenderScreenspaceEffects", XRAY_HOOK)
	hook.Remove("OnEntityCreated", XRAY_HOOK)
	hook.Remove("EntityRemoved", XRAY_HOOK)
	hook.Remove("LVS.PlayerLeaveVehicle", XRAY_HOOK)

	for ent, mat in pairs(xrayMats) do
		if IsValid(ent) then ent:SetMaterial(MarnalPackChemins.Material(mat)) end
	end

	for ent, col in pairs(xrayColors) do
		if IsValid(ent) then
			if not keepRenderMode then ent:SetRenderMode(RENDERMODE_TRANSALPHA) end

			ent:SetColor(col)
		end
	end

	xrayMats, xrayColors = {}, {}
end

if SERVER then
	AddCSLuaFile()
	include("marnal_ws/sv_projectiles.lua")
else
	surface.CreateFont("sw_hud", {
		font = "Arial",
		size = 20,
		weight = 500
	})

	surface.CreateFont("sw_digital", {
		font = "Consolas",
		size = 20,
		weight = 600
	})
end

