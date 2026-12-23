-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/render/cl_npcs.lua
local DM = DynamicMinimap
local Util = DM.Util

DM.NPCMarkers = DM.NPCMarkers or {}
local NPCMarkers = DM.NPCMarkers

local GROUND_INTERVAL = 0.25
local SEGMENTS = 8
local TRIS_PER_MARKER = SEGMENTS * 4 + 1

local npcList = {}
local pendingEntities = {}
local groundCache = setmetatable( {}, { __mode = "k" } )
local visible = {}

local COLOURS = {
	friendly = Color( 45, 245, 105 ),
	hostile = Color( 255, 45, 55 ),
	fearful = Color( 255, 174, 64 ),
	neutral = Color( 105, 190, 255 ),
}

local FRIENDLY_CLASSES = {
	npc_alyx = true,
	npc_barney = true,
	npc_citizen = true,
	npc_dog = true,
	npc_eli = true,
	npc_kleiner = true,
	npc_magnusson = true,
	npc_mossman = true,
	npc_vortigaunt = true,
}

local HOSTILE_HINTS = {
	"antlion", "barnacle", "combine", "headcrab", "hunter", "manhack",
	"metropolice", "scanner", "stalker", "strider", "turret", "zombie",
}

-- Track NPCs and nextbots directly when their client entity becomes available (Entity -> nil).
local function trackNPC( ent )
	if IsValid( ent ) and ( ent:IsNPC() or ent:IsNextBot() ) then
		npcList[ent] = true
	end
end

-- Populate existing entities once at startup or after a Lua reload.
local function refreshNPCs()
	for npc in pairs( npcList ) do npcList[npc] = nil end
	for _, ent in ents.Iterator() do trackNPC( ent ) end
end

timer.Remove( "dm_npc_marker_scan" )
hook.Add( "OnEntityCreated", "dm_npc_marker_created", function( ent )
	-- Entity properties may not be initialized during this hook.
	pendingEntities[ent] = true
end )
hook.Add( "NetworkEntityCreated", "dm_npc_marker_networked", trackNPC )
hook.Add( "Think", "dm_npc_marker_pending", function()
	for ent in pairs( pendingEntities ) do
		pendingEntities[ent] = nil
		trackNPC( ent )
	end
end )
hook.Add( "EntityRemoved", "dm_npc_marker_removed", function( ent, fullUpdate )
	if fullUpdate then return end
	npcList[ent] = nil
	pendingEntities[ent] = nil
	groundCache[ent] = nil
end )
hook.Add( "InitPostEntity", "dm_npc_marker_boot", refreshNPCs )
refreshNPCs()

local function relationshipColour( npc, ply )
	if npc.Disposition then
		local ok, disposition = pcall( npc.Disposition, npc, ply )

		if ok then
			if disposition == D_LI then return COLOURS.friendly end
			if disposition == D_HT then return COLOURS.hostile end
			if disposition == D_FR then return COLOURS.fearful end
		end
	end

	local class = string.lower( npc:GetClass() or "" )
	if FRIENDLY_CLASSES[class] then return COLOURS.friendly end

	for i = 1, #HOSTILE_HINTS do
		if string.find( class, HOSTILE_HINTS[i], 1, true ) then
			return COLOURS.hostile
		end
	end

	return COLOURS.neutral
end

local function sampleGround( npc, now )
	local cached = groundCache[npc]
	local pos = npc:GetPos()

	if cached and now < cached.expires and cached.source:DistToSqr( pos ) < 256 then
		return cached.pos, cached.normal
	end

	local ground, normal = DM.Marker.GroundSample( pos, npc )
	if not cached then
		cached = {}
		groundCache[npc] = cached
	end
	cached.source, cached.pos, cached.normal = pos, ground, normal
	cached.expires = now + GROUND_INTERVAL

	return ground, normal
end

local function basis( normal, yaw )
	local heading = Angle( 0, yaw, 0 ):Forward()
	local right = normal:Cross( heading )

	if right:LengthSqr() < 0.001 then
		right = Vector( 0, 1, 0 )
	else
		right:Normalize()
	end

	local forward = right:Cross( normal )
	forward:Normalize()

	return forward, right
end

local function vertex( pos, col, alpha )
	mesh.Position( pos )
	mesh.Color( col.r, col.g, col.b, alpha )
	mesh.TexCoord( 0, 0, 0 )
	mesh.AdvanceVertex()
end

local function triangle( a, b, c, col, alpha )
	vertex( a, col, alpha )
	vertex( b, col, alpha )
	vertex( c, col, alpha )
end

local function emitMarker( marker )
	local origin = marker.origin
	local normal = marker.normal
	local forward = marker.forward
	local right = marker.right
	local colour = marker.colour
	local radius = marker.radius
	local inner = radius * 0.7

	for segment = 0, SEGMENTS - 1 do
		local a0 = math.pi * 2 * segment / SEGMENTS
		local a1 = math.pi * 2 * ( segment + 1 ) / SEGMENTS
		local outerA = origin + forward * ( math.cos( a0 ) * radius ) + right * ( math.sin( a0 ) * radius )
		local outerB = origin + forward * ( math.cos( a1 ) * radius ) + right * ( math.sin( a1 ) * radius )
		local innerA = origin + forward * ( math.cos( a0 ) * inner ) + right * ( math.sin( a0 ) * inner )
		local innerB = origin + forward * ( math.cos( a1 ) * inner ) + right * ( math.sin( a1 ) * inner )

		triangle( outerA, outerB, innerB, colour, 210 )
		triangle( outerA, innerB, innerA, colour, 210 )
	end

	local center = origin + normal * ( marker.height * 0.58 )
	local top = origin + normal * marker.height
	local bottom = origin + normal * 2

	for segment = 0, SEGMENTS - 1 do
		local a0 = math.pi * 2 * segment / SEGMENTS
		local a1 = math.pi * 2 * ( segment + 1 ) / SEGMENTS
		local ringA = center + forward * ( math.cos( a0 ) * radius * 0.42 )
			+ right * ( math.sin( a0 ) * radius * 0.42 )
		local ringB = center + forward * ( math.cos( a1 ) * radius * 0.42 )
			+ right * ( math.sin( a1 ) * radius * 0.42 )

		triangle( ringA, ringB, top, colour, 255 )
		triangle( ringB, ringA, bottom, colour, 235 )
	end

	local arrowBase = origin + normal * 0.7 + forward * ( radius * 0.82 )
	triangle(
		arrowBase + right * ( radius * 0.34 ),
		arrowBase + forward * ( radius * 0.85 ),
		arrowBase - right * ( radius * 0.34 ),
		colour,
		245
	)
end

function NPCMarkers.Draw3D( view )
	local ply = LocalPlayer()
	if not IsValid( ply ) then return end

	local now = CurTime()
	local scale = DM.Config.Get( "dm_cl_marker_scale" )
	local radius = 16 * scale
	local height = 36 * scale
	local count = 0

	for npc in pairs( npcList ) do
		if not IsValid( npc ) then
			npcList[npc] = nil
		elseif not npc:GetNoDraw() and npc:Health() > 0
			and not npc:IsDormant() then
			local ground, normal = sampleGround( npc, now )
			local origin = ground + normal * 2

			if not view.frustum or Util.SphereInFrustum( view.frustum, origin, height + radius ) then
				local forward, right = basis( normal, npc:GetAngles().yaw )
				count = count + 1
				local marker = visible[count]
				if not marker then
					marker = {}
					visible[count] = marker
				end
				marker.origin, marker.normal = origin, normal
				marker.forward, marker.right = forward, right
				marker.colour = relationshipColour( npc, ply )
				marker.radius, marker.height = radius, height
			end
		end
	end

	if count == 0 then return end

	render.SetMaterial( DM.Assets.Marker )
	mesh.Begin( MATERIAL_TRIANGLES, count * TRIS_PER_MARKER )
		for i = 1, count do emitMarker( visible[i] ) end
	mesh.End()
end

