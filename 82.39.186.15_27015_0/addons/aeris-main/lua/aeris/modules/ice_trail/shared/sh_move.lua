-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ice_trail/shared/sh_move.lua
local IceTrail = Aeris.IceTrail
local CONFIG = IceTrail.Config
local LIFT = CONFIG.SurfaceLift
local STEP = CONFIG.StepDepth
local PROBE_DOWN = LIFT + 2
local ABOVE_TOLERANCE = 0.05
local SNAP_DEPTH = 4
local LANDING_SPEED = 60
local LANDING_GRACE = 0.3
local DIVE_DELAY = 0.45
local SURFACE_MASK = bit.bor(MASK_PLAYERSOLID_BRUSHONLY, CONTENTS_WATER)
local OWNER_CHECK_INTERVAL = 0.25
local FREEZE_STEP_SQR = CONFIG.FreezeStep * CONFIG.FreezeStep

local start, finish, trace = Vector(), Vector(), {}
local traceData = {start = start, endpos = finish, mask = SURFACE_MASK, output = trace}

local function isIceType(pokemon)
	local types = pokemon and pokemon.type
	if istable(types) then return table.HasValue(types, CONFIG.Type) end

	return types == CONFIG.Type
end

function IceTrail:CanFreeze(ply)
	if ply:Alive() == false then return false end
	if ply:GetCharacterType() == "pokemon" then return isIceType(ply:GetCharacterPokemon()) end

	local mount = Aeris.Montures and Aeris.Montures:GetMount(ply)
	if not mount or mount.kind == "swim" then return false end

	return isIceType(Aeris.CharacterCreator:GetPokemonByID(Aeris.Montures:GetMountId(ply)))
end

function IceTrail:IsForbidden(ply)
	if ply:GetNWBool("AerisIceForbidden", false) then return true end

	return Aeris.Epreuve ~= nil and Aeris.Epreuve.IsInTrial(ply)
end

local function getWaterSurface(ply, pos, up, down)
	start:SetUnpacked(pos.x, pos.y, pos.z + up)
	finish:SetUnpacked(pos.x, pos.y, pos.z - down)
	traceData.filter = ply
	util.TraceLine(traceData)
	if trace.StartSolid or trace.Hit == false or bit.band(trace.Contents, CONTENTS_WATER) == 0 then return end

	return trace.HitPos.z
end

local function updateDiving(ply, mv, state)
	if ply:GetIsFlying() then state.lastFlight = CurTime() end

	if mv:KeyDown(IN_DUCK) == false then
		state.diving, state.isHeld = false, false
	elseif state.isHeld == false then
		state.isHeld = true
		state.diving = CurTime() - state.lastFlight > LANDING_GRACE
		state.diveAt = CurTime() + ((ply.AerisOnIce or ply:IsOnGround()) and DIVE_DELAY or 0)
	end
end

local function getState(ply)
	local state = ply.AerisIceTrail
	if not state then
		state = {x = 0, y = 0, nextFreeze = 0, startZ = 0, lastFlight = 0, diveAt = 0, diving = false, isHeld = false}
		ply.AerisIceTrail = state
	end

	return state
end

local function freezePatch(ply, state, pos, vel, surface, ahead)
	local now = CurTime()
	local dx, dy = pos.x - state.x, pos.y - state.y
	if now < state.nextFreeze and dx * dx + dy * dy < FREEZE_STEP_SQR then return end

	state.x, state.y, state.nextFreeze = pos.x, pos.y, now + CONFIG.FreezeRefresh
	local x, y = math.Round(pos.x + vel.x * ahead), math.Round(pos.y + vel.y * ahead)
	IceTrail:Freeze(ply, x, y, surface)
	if SERVER then IceTrail:SendPatch(ply, x, y, surface, false) end
end

local function freezeUnder(ply, state, pos, vel, surface)
	if ply.AerisOnIce ~= true then
		state.nextFreeze = 0
		freezePatch(ply, state, pos, vel, surface, 0)
		state.nextFreeze = 0

		return
	end

	local ahead = math.min(CONFIG.FreezeAhead, CONFIG.FreezeAheadMax / math.max(vel:Length2D(), 1))
	freezePatch(ply, state, pos, vel, surface, ahead)
end

local function freezeLanding(ply, state, pos, vel, surface)
	if vel.z >= 0 or vel.z < -CONFIG.BreakSpeed then return end

	local delay = (pos.z - surface - LIFT) / -vel.z
	if delay < CONFIG.LandAhead then freezePatch(ply, state, pos, vel, surface, delay) end
end

local function breakUnder(ply, pos)
	local surface = IceTrail:GetCellSurface(pos)
	if not surface then return end

	local x, y = math.Round(pos.x), math.Round(pos.y)
	IceTrail:Break(x, y, surface)
	if SERVER then IceTrail:SendPatch(ply, x, y, surface, true) end
end

local function leave(ply)
	if ply.AerisOnIce then ply.AerisOnIce = false end
end

local function isMovable(ply)
	return ply:GetMoveType() == MOVETYPE_WALK and ply:InVehicle() == false
		and Aeris.PokemonCatch:IsPokemonInBall(ply) == false
end

hook.Add("FinishMove", "aeris/ice-trail/stand-on-ice", function(ply, mv)
	local canFreeze = IceTrail:CanFreeze(ply)
	if canFreeze == false and next(IceTrail.Cells) == nil or isMovable(ply) == false then return leave(ply) end

	local state = getState(ply)
	local pos, vel = mv:GetOrigin(), mv:GetVelocity()
	if state.diving and CurTime() >= state.diveAt then
		if ply.AerisOnIce and IsFirstTimePredicted() then breakUnder(ply, pos) end

		return leave(ply)
	end

	local reach = math.max(STEP, state.startZ - pos.z)
	local probe = math.max(PROBE_DOWN, LIFT - vel.z * CONFIG.LandAhead)
	local surface = canFreeze and getWaterSurface(ply, pos, reach + LIFT, probe)
		or IceTrail:GetCellSurface(pos)
	if not surface or IceTrail:IsForbidden(ply) then return leave(ply) end

	local depth = surface + LIFT - pos.z
	if depth < -ABOVE_TOLERANCE then
		if canFreeze and IsFirstTimePredicted() then freezeLanding(ply, state, pos, vel, surface) end

		return leave(ply)
	end

	if depth > reach + LIFT then return leave(ply) end

	if vel.z < -CONFIG.BreakSpeed then
		if IsFirstTimePredicted() then breakUnder(ply, pos) end

		return leave(ply)
	end

	local wasAbove = state.startZ > surface + LIFT - SNAP_DEPTH
	pos.z = pos.z + (wasAbove and depth or math.min(depth, CONFIG.ClimbSpeed * FrameTime()))
	if vel.z > -LANDING_SPEED then ply:SetGroundEntity(game.GetWorld()) end

	vel.z = 0
	mv:SetOrigin(pos)
	mv:SetVelocity(vel)
	if canFreeze and IsFirstTimePredicted() then freezeUnder(ply, state, pos, vel, surface) end

	ply.AerisOnIce = true
end)

hook.Add("SetupMove", "aeris/ice-trail/prepare-move", function(ply, mv)
	local state = getState(ply)
	state.startZ = mv:GetOrigin().z
	updateDiving(ply, mv, state)
	if ply:WaterLevel() == 0 or mv:KeyDown(IN_JUMP) == false or mv:KeyDown(IN_DUCK) then return end
	if ply:IsOnGround() or isMovable(ply) == false or IceTrail:CanFreeze(ply) == false then return end

	local pos = mv:GetOrigin()
	local surface = getWaterSurface(ply, pos, ply:OBBMaxs().z, PROBE_DOWN)
	if not surface or IceTrail:IsForbidden(ply) then return end

	local vel = mv:GetVelocity()
	vel.z = math.max(vel.z, CONFIG.ClimbSpeed)
	mv:SetVelocity(vel)
end)

timer.Create("aeris/ice-trail/purge-lost-owners", OWNER_CHECK_INTERVAL, 0, function()
	for ply in pairs(IceTrail.Owners) do
		if IsValid(ply) == false or IceTrail:CanFreeze(ply) == false then IceTrail:PurgeOwner(ply) end
	end
end)

