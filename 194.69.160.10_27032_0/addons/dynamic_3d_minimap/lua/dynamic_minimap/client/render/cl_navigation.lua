-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/render/cl_navigation.lua
local DM = DynamicMinimap
local Util = DM.Util

DM.Navigation = DM.Navigation or {}
local Navigation = DM.Navigation

local REFRESH_INTERVAL = 2.0
local MOVE_THRESHOLD   = 320
local DASH             = 46
local GAP              = 34
local CRAWL_SPEED      = 90
local DEST_SEGMENTS    = 24

local destination = nil
local destinationNormal = nil
local label = nil
local path = nil
local source = DM.NAV_SOURCE.DIRECT
local lastRequestPos = nil
local lastRequestTime = 0
local pathLength = 0

local ARRIVAL_SOUNDS = {
	classic = "buttons/button17.wav",
	chime = "buttons/button9.wav",
	blip = "buttons/blip1.wav",
}

Navigation.ArrivalSounds = ARRIVAL_SOUNDS

function Navigation.PlayArrivalSound( soundId )
	soundId = tostring( soundId or DM.Config.Get( "dm_cl_waypoint_sound" ) or "classic" )
	local soundPath = ARRIVAL_SOUNDS[soundId]
	if not soundPath then return false end

	surface.PlaySound( soundPath )
	return true
end

function Navigation.HasDestination() return destination ~= nil end
function Navigation.GetDestination() return destination end
function Navigation.GetLabel() return label end
function Navigation.GetPath() return path end
function Navigation.GetSource() return source end
function Navigation.GetSourceName() return DM.NAV_SOURCE_NAME[source] or "?" end
function Navigation.GetLength() return pathLength end

function Navigation.GetRemaining()
	if not path or #path < 2 then
		if destination and IsValid( LocalPlayer() ) then
			return LocalPlayer():GetPos():Distance( destination )
		end
		return 0
	end
	return pathLength
end

function Navigation.SetDestination( pos, name, normal )
	if not DM.Config.Get( "dm_sv_nav_enabled" ) then
		notification.AddLegacy( DM.L( "Navigation is disabled on this server" ), NOTIFY_ERROR, 4 )
		return
	end

	destination = Util.CopyVector( pos )
	destinationNormal = normal and Util.CopyVector( normal ):GetNormalized() or nil
	label = name
	path = nil
	pathLength = 0
	lastRequestPos = nil
	lastRequestTime = 0

	Navigation.Request()
	hook.Run( "DynamicMinimapDestinationChanged", destination, label )
end

function Navigation.Clear()
	if not destination then return end

	destination = nil
	destinationNormal = nil
	label = nil
	path = nil
	pathLength = 0

	net.Start( DM.NET.NAV_CLEAR )
	net.SendToServer()

	hook.Run( "DynamicMinimapDestinationChanged", nil, nil )
end

function Navigation.Request()
	if not destination then return end

	local ply = LocalPlayer()
	if not IsValid( ply ) then return end

	lastRequestPos = ply:GetPos()
	lastRequestTime = RealTime()

	net.Start( DM.NET.NAV_REQUEST )
		net.WriteVector( destination )
	net.SendToServer()
end

net.Receive( DM.NET.NAV_RESULT, function()
	local src = net.ReadUInt( 3 )
	local count = net.ReadUInt( 12 )

	local points = {}
	for i = 1, count do
		points[i] = net.ReadVector()
	end

	if not destination then return end

	source = src
	path = points
	pathLength = Util.PathLength( points )
end )

hook.Add( "Think", "dm_nav_refresh", function()
	if not destination then return end

	local ply = LocalPlayer()
	if not IsValid( ply ) then return end

	if ply:GetPos():DistToSqr( destination ) < 120 * 120 then
		Navigation.Clear()
		Navigation.PlayArrivalSound()
		return
	end

	local now = RealTime()
	local moved = lastRequestPos and ply:GetPos():DistToSqr( lastRequestPos ) > MOVE_THRESHOLD * MOVE_THRESHOLD

	if moved or now - lastRequestTime > REFRESH_INTERVAL then
		Navigation.Request()
	end
end )

local function emitVertex( pos, col )
	mesh.Position( pos )
	mesh.Color( col.r, col.g, col.b, col.a or 255 )
	mesh.TexCoord( 0, 0, 0 )
	mesh.AdvanceVertex()
end

local function emitTriangle( a, b, c, col )
	emitVertex( a, col )
	emitVertex( b, col )
	emitVertex( c, col )
end

local function drawDisc( origin, forward, right, radius, col )
	mesh.Begin( MATERIAL_TRIANGLES, DEST_SEGMENTS )

	for i = 0, DEST_SEGMENTS - 1 do
		local a = ( i / DEST_SEGMENTS ) * math.pi * 2
		local b = ( ( i + 1 ) / DEST_SEGMENTS ) * math.pi * 2
		local pa = origin + forward * ( math.cos( a ) * radius ) + right * ( math.sin( a ) * radius )
		local pb = origin + forward * ( math.cos( b ) * radius ) + right * ( math.sin( b ) * radius )

		emitTriangle( origin, pa, pb, col )
	end

	mesh.End()
end

local function drawRing( origin, forward, right, innerRadius, outerRadius, col )
	mesh.Begin( MATERIAL_TRIANGLES, DEST_SEGMENTS * 2 )

	for i = 0, DEST_SEGMENTS - 1 do
		local a = ( i / DEST_SEGMENTS ) * math.pi * 2
		local b = ( ( i + 1 ) / DEST_SEGMENTS ) * math.pi * 2
		local ac, as = math.cos( a ), math.sin( a )
		local bc, bs = math.cos( b ), math.sin( b )
		local outerA = origin + forward * ( ac * outerRadius ) + right * ( as * outerRadius )
		local outerB = origin + forward * ( bc * outerRadius ) + right * ( bs * outerRadius )
		local innerA = origin + forward * ( ac * innerRadius ) + right * ( as * innerRadius )
		local innerB = origin + forward * ( bc * innerRadius ) + right * ( bs * innerRadius )

		emitTriangle( outerA, outerB, innerB, col )
		emitTriangle( outerA, innerB, innerA, col )
	end

	mesh.End()
end

local function drawPin( origin, normal, forward, right, radius, height, col )
	local center = origin + normal * ( height * 0.52 )
	local top = origin + normal * height
	local bottom = origin + normal * 2
	local points = {
		center + forward * radius,
		center + right * radius,
		center - forward * radius,
		center - right * radius,
	}

	mesh.Begin( MATERIAL_TRIANGLES, 8 )

	for i = 1, 4 do
		local nextIndex = i == 4 and 1 or i + 1
		emitTriangle( points[i], points[nextIndex], top, col )
		emitTriangle( points[nextIndex], points[i], bottom, col )
	end

	mesh.End()
end

local function markerBasis( normal )
	local approach = path and #path >= 2
		and path[#path] - path[#path - 1]
		or Vector( 1, 0, 0 )
	approach = approach - normal * approach:Dot( normal )

	if approach:LengthSqr() < 0.001 then
		approach = Vector( 1, 0, 0 ) - normal * normal.x
	end

	approach:Normalize()

	local right = normal:Cross( approach )
	if right:LengthSqr() < 0.001 then right = Vector( 0, 1, 0 ) end
	right:Normalize()

	return approach, right
end

local function drawDestinationMarker( col, width )
	if not destination then return end

	local normal = destinationNormal or Vector( 0, 0, 1 )
	local forward, right = markerBasis( normal )
	local origin = destination + normal * 1.5
	local radius = 24 + width * 0.5
	local ringWidth = math.max( 3, width * 0.22 )
	local pulse = ( math.sin( RealTime() * 3.2 ) + 1 ) * 0.5
	local dark = Color( 7, 9, 14, 225 )

	render.SetMaterial( DM.Assets.Marker )

	drawRing( origin, forward, right,
		radius - ringWidth * 1.7, radius + ringWidth * 1.7, dark )
	drawRing( origin + normal * 0.5, forward, right,
		radius - ringWidth, radius + ringWidth, Color( col.r, col.g, col.b, 245 ) )
	drawRing( origin + normal, forward, right,
		radius + 5 + pulse * 5, radius + 7 + pulse * 5,
		Color( col.r, col.g, col.b, 40 + pulse * 70 ) )
	drawDisc( origin + normal * 0.25, forward, right, radius * 0.48, Color( 7, 9, 14, 170 ) )

	drawPin( origin - normal * 0.5, normal, forward, right,
		radius * 0.34, radius * 1.15, dark )
	drawPin( origin + normal * 0.5, normal, forward, right,
		radius * 0.25, radius, Color( col.r, col.g, col.b, 255 ) )
end

function Navigation.Draw3D( view, opts )
	if not destination then return end

	opts = opts or {}
	local theme = DM.Themes.GetActive()
	local col = opts.color or theme.ui.path
	local width = opts.width or 12
	local above = opts.above or 1.5

	if not path or #path < 2 then
		drawDestinationMarker( col, width )
		return
	end

	local period = DASH + GAP
	local phase = ( RealTime() * CRAWL_SPEED ) % period

	render.SetMaterial( DM.Assets.Beam )
	render.OverrideDepthEnable( true, false )

	local travelled = 0

	for i = 1, #path - 1 do
		local a = path[i] + Vector( 0, 0, above )
		local b = path[i + 1] + Vector( 0, 0, above )

		local segLength = a:Distance( b )

		if segLength > 0.5 then
			local dir = ( b - a ) / segLength

			local local0 = travelled + phase
			local dashStart = math.floor( local0 / period ) * period - phase

			local cursor = dashStart
			while cursor < travelled + segLength do
				local dashA = math.max( cursor, travelled )
				local dashB = math.min( cursor + DASH, travelled + segLength )

				if dashB > dashA then
					local pa = a + dir * ( dashA - travelled )
					local pb = a + dir * ( dashB - travelled )

					if Util.SphereInFrustum( view.frustum, ( pa + pb ) * 0.5, ( dashB - dashA ) * 0.5 + width ) then
						render.DrawBeam( pa, pb, width, 0, 1, col )
					end
				end

				cursor = cursor + period
			end

			travelled = travelled + segLength
		end
	end

	if destination then
		local last = path[#path - 1]
		local delta = destination - last
		local length = delta:Length()

		if length > 1 then
			local approach = delta / length
			local markerRadius = 24 + width * 0.5
			local startDistance = math.min( math.max( markerRadius * 2.2, 80 ), length )
			local endDistance = math.min( markerRadius * 0.72, length )
			local connectorStart = destination - approach * startDistance + Vector( 0, 0, above )
			local connectorEnd = destination - approach * endDistance + Vector( 0, 0, above )

			if connectorStart:DistToSqr( connectorEnd ) > 1 then
				render.DrawBeam( connectorStart, connectorEnd, width * 0.86, 0, 1, col )
			end
		end
	end

	render.OverrideDepthEnable( false, false )
	drawDestinationMarker( col, width )
end

DM.Waypoints = DM.Waypoints or {}
local Waypoints = DM.Waypoints

local ownMark = nil
local shared = {}

function Waypoints.GetAll()
	local me = LocalPlayer()
	local out = {}

	if not DM.Config.Get( "dm_sv_player_waypoints" ) then return out end

	for index, mark in pairs( shared ) do
		out[index] = mark
	end

	if ownMark and IsValid( me ) then
		out[me:EntIndex()] = ownMark
	end

	return out
end

function Waypoints.GetOwn() return ownMark end

function Waypoints.Set( pos, name )
	if not DM.Config.Get( "dm_sv_player_waypoints" ) then return end

	local me = LocalPlayer()
	local col = IsValid( me ) and me:GetPlayerColor() * 255 or Vector( 255, 255, 255 )

	ownMark = {
		pos  = Util.CopyVector( pos ),
		name = name or "Waypoint",
		nick = IsValid( me ) and me:Nick() or "",
		r = math.floor( col.x ), g = math.floor( col.y ), b = math.floor( col.z ),
	}

	net.Start( DM.NET.WAYPOINT_SET )
		net.WriteBool( false )
		net.WriteVector( pos )
		net.WriteString( name or "" )
	net.SendToServer()
end

function Waypoints.Clear()
	local me = LocalPlayer()

	ownMark = nil
	if IsValid( me ) then shared[me:EntIndex()] = nil end

	net.Start( DM.NET.WAYPOINT_SET )
		net.WriteBool( true )
	net.SendToServer()
end

net.Receive( DM.NET.WAYPOINTS, function()
	local count = net.ReadUInt( 8 )
	local list = {}

	for _ = 1, count do
		local index = net.ReadUInt( 8 )
		local pos = net.ReadVector()
		local name = net.ReadString()
		local nick = net.ReadString()
		local r, g, b = net.ReadUInt( 8 ), net.ReadUInt( 8 ), net.ReadUInt( 8 )

		list[index] = { pos = pos, name = name, nick = nick, r = r, g = g, b = b }
	end

	shared = list
	ownMark = nil
end )

concommand.Add( "dm_nav_clear", function()
	Navigation.Clear()
end, nil, "Clears the current minimap route." )

concommand.Add( "dm_nav_here", function()
	local ply = LocalPlayer()
	if not IsValid( ply ) then return end

	local tr = ply:GetEyeTrace()
	if not tr.Hit then return end

	Navigation.SetDestination( tr.HitPos, "Marked position", tr.HitNormal )
end, nil, "Routes to whatever you are looking at." )

