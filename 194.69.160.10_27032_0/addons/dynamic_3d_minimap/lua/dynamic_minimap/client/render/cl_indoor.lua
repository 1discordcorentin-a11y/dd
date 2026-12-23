-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/render/cl_indoor.lua
local DM = DynamicMinimap
local Util = DM.Util

DM.Indoor = DM.Indoor or {}
local Indoor = DM.Indoor

if DM.IndoorGeometry then
	DM.IndoorGeometry.Release()
	for _, event in ipairs( { "Think", "DynamicMinimapBaked", "DynamicMinimapDataChanged", "ShutDown" } ) do
		hook.Remove( event, "dm_indoor_geometry" )
	end
	DM.IndoorGeometry = nil
end
Indoor.GetRegion = nil
if DM.Bake then DM.Bake.BuildIndoorParts = nil end

local PROBE_HEIGHT  = 520
local ROOF_HITS     = 4
local PROBE_RATE    = 10
local ENTER_DELAY   = 0.1
local EXIT_DELAY    = 0.7
local EASE_SPEED    = 9

local ROOF_DIRECTIONS = {
	Vector( 0, 0, 1 ),
	Vector( 0.42, 0, 1 ),
	Vector( -0.42, 0, 1 ),
	Vector( 0, 0.42, 1 ),
	Vector( 0, -0.42, 1 ),
}

for i = 1, #ROOF_DIRECTIONS do ROOF_DIRECTIONS[i]:Normalize() end

local state = {
	indoors     = false,
	candidate   = false,
	since       = 0,
	nextProbe   = 0,
	clipZ       = nil,
	targetClipZ = nil,
	blend       = 0,
	zone        = nil,
}

local traceData = { mask = MASK_SOLID_BRUSHONLY }

local function probeRoof( eyePos )
	local hits, lowest = 0, PROBE_HEIGHT

	traceData.filter = LocalPlayer()

	for i = 1, #ROOF_DIRECTIONS do
		traceData.start = eyePos + Vector( 0, 0, 8 )
		traceData.endpos = eyePos + ROOF_DIRECTIONS[i] * PROBE_HEIGHT

		local tr = util.TraceLine( traceData )

		if tr.Hit and not tr.HitSky then
			hits = hits + 1

			local height = tr.HitPos.z - eyePos.z
			if height < lowest then lowest = height end
		end
	end

	return hits, lowest
end

local function indoorZone( pos )
	local doc = DM.MapData.Get()

	for _, zone in ipairs( doc.zones ) do
		if zone.indoor and DM.MapData.PointInZone( zone, pos ) then
			return zone
		end
	end

	return nil
end

function Indoor.Update()
	local ply = LocalPlayer()
	if not IsValid( ply ) or not ply:Alive()
		or not DM.Config.Get( "dm_sv_indoors" ) or not DM.Config.Get( "dm_cl_indoors" ) then
		state.indoors = false
		state.blend = 0
		state.clipZ = nil
		state.targetClipZ = nil
		state.candidate = false
		state.zone = nil
		return
	end

	local now = RealTime()
	local eyePos = ply:EyePos()

	if now >= state.nextProbe then
		state.nextProbe = now + 1 / PROBE_RATE

		local zone = indoorZone( eyePos )
		state.zone = zone

		local hits, roofHeight = probeRoof( eyePos )
		local roofed = hits >= ROOF_HITS

		state.roofHeight = roofed and roofHeight or nil

		local candidate = zone ~= nil or roofed

		if candidate ~= state.candidate then
			state.candidate = candidate
			state.since = now
		elseif candidate ~= state.indoors then
			local delay = candidate and ENTER_DELAY or EXIT_DELAY
			if now - state.since >= delay then
				state.indoors = candidate
				hook.Run( "DynamicMinimapIndoorChanged", candidate )
			end
		end
	end

	local dt = FrameTime()
	local cutaway = DM.Config.Get( "dm_sv_cutaway_height" )

	if state.indoors then

		local offset = cutaway

		if state.roofHeight then
			local limit = state.roofHeight - 8
			if limit < offset then offset = math.max( limit, 12 ) end
		end

		state.targetClipZ = eyePos.z + offset
		state.blend = Util.Approach( state.blend, 1, EASE_SPEED, dt )
	else
		state.blend = Util.Approach( state.blend, 0, EASE_SPEED, dt )
	end

	if state.targetClipZ then

		local goal = state.indoors and state.targetClipZ or ( state.targetClipZ + 4096 )
		state.clipZ = Util.Approach( state.clipZ or goal, goal, EASE_SPEED, dt )

		if state.blend <= 0.002 then
			state.clipZ = nil
			state.targetClipZ = nil
		end
	end
end

hook.Add( "Think", "dm_indoor_update", Indoor.Update )

function Indoor.IsIndoors() return state.indoors end
function Indoor.GetBlend() return state.blend end
function Indoor.GetZone() return state.zone end

function Indoor.GetClipZ()
	if state.blend <= 0.002 then return nil end
	return state.clipZ
end

function Indoor.GetViewClipZ( view )

	return Indoor.GetClipZ()
end

function Indoor.Override( indoors, clipZ )
	state.indoors = indoors
	state.blend = indoors and 1 or 0
	state.clipZ = clipZ
	state.targetClipZ = clipZ
end

