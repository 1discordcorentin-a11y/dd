-- oink.industries
-- lua source: lua/tilebuild/cl_render.lua
-- Tile Build Enchanted - client rendering module
-- Draws the build grid, the snap-aware 3D cursor and brush vertex highlights.

TileBuild = TileBuild or {}

local ang_zero = Angle( 0, 0, 0 )

-- Cursor / grid colour per snap type.
local snapColors = {
	world  = Color( 255, 255, 255 ),
	prop   = Color( 255, 210, 70 ),
	grid   = Color( 70, 190, 255 ),
	vertex = Color( 120, 255, 130 ),
}

function TileBuild.SnapColor( snaptype )

	return snapColors[snaptype] or snapColors.world

end

-- Draws the 3D cursor with an appearance that reflects the active snap type.
function TileBuild.DrawCursor( pos, snaptype )

	local col = TileBuild.SnapColor( snaptype )

	if snaptype == "vertex" then

		-- Boxed cross: emphasises that we locked onto an exact point.
		render.DrawWireframeBox( pos, ang_zero, Vector( -2.5, -2.5, -2.5 ), Vector( 2.5, 2.5, 2.5 ), col, true )
		render.DrawLine( pos - Vector( 4, 0, 0 ), pos + Vector( 4, 0, 0 ), col, true )
		render.DrawLine( pos - Vector( 0, 4, 0 ), pos + Vector( 0, 4, 0 ), col, true )
		render.DrawLine( pos - Vector( 0, 0, 4 ), pos + Vector( 0, 0, 4 ), col, true )

	elseif snaptype == "grid" then

		render.DrawWireframeSphere( pos, 2.5, 8, 8, col, true )

	elseif snaptype == "prop" then

		render.DrawWireframeSphere( pos, 2, 6, 6, col, true )

	else

		render.DrawWireframeSphere( pos, 1.5, 6, 6, col, true )

	end

end

-- Local-offset -> world helper for the grid drawing.
local function gridPoint( center, ang, x, y, z )

	local off = Vector( x, y, z )
	off:Rotate( ang )

	return center + off

end

-- Draws a 3D grid volume centred on the cursor.
-- ang controls orientation (world axes, or a prop's local axes for surface anchoring).
function TileBuild.DrawGrid( center, gx, gy, gz, ang, col )

	-- Keep the rendered grid bounded so small steps don't spawn thousands of lines.
	local cellsx = math.Clamp( math.floor( 96 / gx ), 2, 16 )
	local cellsy = math.Clamp( math.floor( 96 / gy ), 2, 16 )
	local cellsz = math.Clamp( math.floor( 96 / gz ), 2, 16 )

	local rx = cellsx * gx
	local ry = cellsy * gy
	local rz = cellsz * gz

	for iy = -cellsy, cellsy do
		for iz = -cellsz, cellsz do

			local y = iy * gy
			local z = iz * gz
			render.DrawLine( gridPoint( center, ang, -rx, y, z ), gridPoint( center, ang, rx, y, z ), col, true )

		end
	end

	for ix = -cellsx, cellsx do
		for iz = -cellsz, cellsz do

			local x = ix * gx
			local z = iz * gz
			render.DrawLine( gridPoint( center, ang, x, -ry, z ), gridPoint( center, ang, x, ry, z ), col, true )

		end
	end

	for ix = -cellsx, cellsx do
		for iy = -cellsy, cellsy do

			local x = ix * gx
			local y = iy * gy
			render.DrawLine( gridPoint( center, ang, x, y, -rz ), gridPoint( center, ang, x, y, rz ), col, true )

		end
	end

end

-- Highlights nearby brush vertices when vertex snapping is enabled.
function TileBuild.DrawVertices( pos, radius, snapped )

	if not TileBuild.HasVertexData() then return end

	local verts = TileBuild.GetVerticesInRadius( pos, radius )
	local col = snapColors.vertex
	local dim = Color( col.r, col.g, col.b, 120 )

	for i = 1, #verts do

		local v = verts[i]
		local hot = snapped and v:DistToSqr( snapped ) < 1

		render.DrawWireframeBox( v, ang_zero, Vector( -1.5, -1.5, -1.5 ), Vector( 1.5, 1.5, 1.5 ), hot and col or dim, true )

	end

end

--
-- Improved outline (edges + dimension net)
--

-- The 8 local corners of a min/max box.
local function boxCorners( mins, maxs )

	return {
		Vector( mins.x, mins.y, mins.z ),
		Vector( maxs.x, mins.y, mins.z ),
		Vector( maxs.x, maxs.y, mins.z ),
		Vector( mins.x, maxs.y, mins.z ),
		Vector( mins.x, mins.y, maxs.z ),
		Vector( maxs.x, mins.y, maxs.z ),
		Vector( maxs.x, maxs.y, maxs.z ),
		Vector( mins.x, maxs.y, maxs.z ),
	}

end

-- The six faces as corner-index quads.
local boxFaces = {
	{ 1, 2, 3, 4 }, -- bottom
	{ 5, 6, 7, 8 }, -- top
	{ 1, 2, 6, 5 }, -- -y
	{ 2, 3, 7, 6 }, -- +x
	{ 3, 4, 8, 7 }, -- +y
	{ 4, 1, 5, 8 }, -- -x
}

-- Draws a net on a face spaced by a fixed world step along both edges.
-- The line count is capped so a tiny step never floods the frame.
local function faceNet( o, uVec, vVec, step, col )

	local ulen = uVec:Length()
	local vlen = vVec:Length()

	local du = math.Clamp( math.floor( ulen / step ), 1, 24 )
	local dv = math.Clamp( math.floor( vlen / step ), 1, 24 )

	for i = 1, du - 1 do
		local f = i / du
		render.DrawLine( o + uVec * f, o + uVec * f + vVec, col, true )
	end

	for j = 1, dv - 1 do
		local f = j / dv
		render.DrawLine( o + vVec * f, o + vVec * f + uVec, col, true )
	end

end

-- Improved outline: solid edges + a "net" wrapping the prop dimensions.
-- step is the net spacing in units (kept in sync with the snap divisor by the caller).
function TileBuild.DrawOutline( pos, ang, mins, maxs, edgeCol, step )

	local lc = boxCorners( mins, maxs )
	local wc = {}

	for i = 1, 8 do
		wc[i] = LocalToWorld( lc[i], ang_zero, pos, ang )
	end

	-- Solid box edges.
	render.DrawWireframeBox( pos, ang, mins, maxs, edgeCol, true )

	-- Dimension net on each face.
	step = math.max( step or 12, 1 )
	local netCol = Color( edgeCol.r, edgeCol.g, edgeCol.b, 110 )

	for f = 1, #boxFaces do

		local q = boxFaces[f]
		local o = wc[q[1]]
		local uVec = wc[q[2]] - wc[q[1]]
		local vVec = wc[q[4]] - wc[q[1]]

		faceNet( o, uVec, vVec, step, netCol )

	end

end

--
-- 3D2D dimension ruler
--

local function fmtUnits( n )

	return string.format( "%.0f", n )

end

-- Draws a single axis dimension label that always faces the camera.
-- The 3D2D scale grows with the camera distance so the number keeps a roughly
-- constant, readable on-screen size no matter how far away the build is.
local function dimLabel( a, b, text, col )

	local mid = ( a + b ) * 0.5
	local eye = EyePos()
	local toCam = eye - mid
	toCam:Normalize()

	local ang = toCam:Angle()
	ang:RotateAroundAxis( ang:Up(), 90 )
	ang:RotateAroundAxis( ang:Forward(), 90 )

	-- Axis guide line (drawn through obstacles).
	render.DrawLine( a, b, col, true )

	-- Distance based scale: keeps the text large and legible at any range.
	local dist = eye:Distance( mid )
	local scale = math.Clamp( dist * 0.0016, 0.08, 2 )

	cam.IgnoreZ( true )
	cam.Start3D2D( mid, ang, scale )
		draw.SimpleTextOutlined( text, "TargetID", 0, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black )
	cam.End3D2D()
	cam.IgnoreZ( false )

end

-- Draws a 3-axis ruler around the oriented box, labelling each axis size in units.
function TileBuild.DrawRuler( pos, ang, mins, maxs )

	local lc = boxCorners( mins, maxs )
	local wc = {}

	for i = 1, 8 do
		wc[i] = LocalToWorld( lc[i], ang_zero, pos, ang )
	end

	local size = maxs - mins
	local colX = Color( 255, 110, 110 )
	local colY = Color( 120, 255, 120 )
	local colZ = Color( 120, 170, 255 )

	-- X edge (corner 1 -> 2), Y edge (1 -> 4), Z edge (1 -> 5).
	dimLabel( wc[1], wc[2], fmtUnits( math.abs( size.x ) ), colX )
	dimLabel( wc[1], wc[4], fmtUnits( math.abs( size.y ) ), colY )
	dimLabel( wc[1], wc[5], fmtUnits( math.abs( size.z ) ), colZ )

end

--
-- Collision preview (client-side, informational)
--

local collHitEdge = Color( 255, 60, 60 )

-- World-space AABB of an oriented box.
local function worldAABB( pos, ang, mins, maxs )

	local lc = boxCorners( mins, maxs )
	local wmin = Vector( math.huge, math.huge, math.huge )
	local wmax = Vector( -math.huge, -math.huge, -math.huge )

	for i = 1, 8 do
		local w = LocalToWorld( lc[i], ang_zero, pos, ang )
		wmin.x = math.min( wmin.x, w.x ); wmin.y = math.min( wmin.y, w.y ); wmin.z = math.min( wmin.z, w.z )
		wmax.x = math.max( wmax.x, w.x ); wmax.y = math.max( wmax.y, w.y ); wmax.z = math.max( wmax.z, w.z )
	end

	return wmin, wmax

end

-- Checks the preview box against the world and nearby props.
-- Returns: hitWorld (bool), hitEnts (table of overlapping entities).
function TileBuild.CheckCollision( pos, ang, mins, maxs, ignore )

	local hitWorld = false

	-- World check: sample the corners and the centre against solid contents.
	local lc = boxCorners( mins, maxs )
	local samples = { pos } -- centre-ish (box origin)

	for i = 1, 8 do
		-- Pull slightly inward so we don't false-positive on a flush surface.
		local w = LocalToWorld( lc[i] * 0.92, ang_zero, pos, ang )
		samples[#samples + 1] = w
	end

	for i = 1, #samples do
		if bit.band( util.PointContents( samples[i] ), CONTENTS_SOLID ) ~= 0 then
			hitWorld = true
			break
		end
	end

	-- Prop check via world AABB broad-phase.
	local wmin, wmax = worldAABB( pos, ang, mins, maxs )
	local hitEnts = {}

	for _, e in ipairs( ents.FindInBox( wmin, wmax ) ) do

		if IsValid( e ) and e ~= ignore and not e:IsPlayer() and e ~= game.GetWorld() then

			local cls = e:GetClass()
			if cls == "prop_physics" or cls == "primitive_shape" or e.IsPrimitive then
				hitEnts[#hitEnts + 1] = e
			end

		end

	end

	return hitWorld, hitEnts

end

-- Highlights the props that would be intersected by the preview box.
function TileBuild.DrawHitProps( hitEnts )

	if not hitEnts then return end

	for i = 1, #hitEnts do
		local e = hitEnts[i]
		if IsValid( e ) then
			local emin, emax = e:GetCollisionBounds()
			render.DrawWireframeBox( e:GetPos(), e:GetAngles(), emin, emax, collHitEdge, true )
		end
	end

end

