-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/safezones/shared/sh_main.lua
local CFG = Aeris.SafeZones.Config
local NW_PROTECTED_AT = "Aeris.SafeZones.ProtectedAt"

local zones

local function addZone(pos, ang, mins, maxs)
	local center = LocalToWorld((mins + maxs) / 2, angle_zero, pos, ang)

	zones[#zones + 1] = {
		pos = pos,
		ang = ang,
		mins = mins,
		maxs = maxs,
		center = center,
		radiusSqr = mins:DistToSqr(maxs) / 4
	}
end

local function build()
	zones = {}

	local map = game.GetMap()
	for _, zone in ipairs(CFG.Zones[map] or {}) do
		addZone(vector_origin, angle_zero, zone[1], zone[2])
	end

	for _, building in ipairs(AerisArenes.CITY and AerisArenes.CITY.Buildings or {}) do
		local box = building.safe
		if box then addZone(building.pos, Angle(0, building.yaw, 0), box[1], box[2]) end
	end

	local interiors = Aeris.Weather.Config.Night.Interiors
	local models = {}
	for _, model in ipairs(CFG.Buildings) do
		models[model] = interiors[model]
	end

	local props = Aeris.Seats.ReadStaticProps("maps/" .. map .. ".bsp", models)
	if not props then return print("[Aeris SafeZones] Bâtiments de la map illisibles :", map) end

	local margin = Vector(0, 0, CFG.FloorMargin)
	for _, prop in ipairs(props) do
		for _, box in ipairs(prop.model) do
			addZone(prop.pos, prop.ang, box[1] - margin, box[2])
		end
	end
end

function Aeris.SafeZones.GetAll()
	if not zones then build() end

	return zones
end

function Aeris.SafeZones.IsInside(pos)
	for _, zone in ipairs(Aeris.SafeZones.GetAll()) do
		if pos:DistToSqr(zone.center) > zone.radiusSqr then continue end
		if WorldToLocal(pos, angle_zero, zone.pos, zone.ang):WithinAABox(zone.mins, zone.maxs) then return true end
	end

	return false
end

function Aeris.SafeZones.IsPlayerInside(ply)
	local tick = engine.TickCount()
	if ply.AerisSafeZoneTick ~= tick then
		ply.AerisSafeZoneTick = tick
		ply.AerisInSafeZone = Aeris.Balloon.IsAboard(ply) or Aeris.SafeZones.IsInside(ply:GetPos())
	end

	return ply.AerisInSafeZone
end

function Aeris.SafeZones.GetProtectionDelay(ply)
	return math.max(ply:GetNWFloat(NW_PROTECTED_AT) - CurTime(), 0)
end

function Aeris.SafeZones.IsProtected(ent)
	return IsValid(ent) and ent:IsPlayer() and Aeris.SafeZones.GetProtectionDelay(ent) == 0
		and Aeris.SafeZones.IsPlayerInside(ent)
end

function Aeris.SafeZones.MarkAttack(ply)
	ply:SetNWFloat(NW_PROTECTED_AT, CurTime() + CFG.CombatDelay)
end

hook.Add("Aeris:Loaded", "aeris/safezones/build", build)

