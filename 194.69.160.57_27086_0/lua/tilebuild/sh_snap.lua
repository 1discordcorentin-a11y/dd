-- oink.industries
-- lua source: lua/tilebuild/sh_snap.lua
-- Tile Build Enchanted - shared snapping module
-- Provides the configurable build grid and brush-vertex snapping used by the tool.
-- Runs on both server (actual placement) and client (preview) so results stay in sync.

TileBuild = TileBuild or {}

local math_Round = math.Round
local math_floor = math.floor
local math_max = math.max
local math_min = math.min
local triedNikNaksInclude = false

--
-- Grid snapping
--

-- Snaps a world position to a grid aligned to the world origin.
function TileBuild.SnapToGridWorld( pos, gx, gy, gz )

	return Vector(
		math_Round( pos.x / gx ) * gx,
		math_Round( pos.y / gy ) * gy,
		math_Round( pos.z / gz ) * gz
	)

end

-- Snaps a world position to a grid aligned to (and rotated with) an entity.
function TileBuild.SnapToGridLocal( pos, gx, gy, gz, ent )

	local l = ent:WorldToLocal( pos )

	l = Vector(
		math_Round( l.x / gx ) * gx,
		math_Round( l.y / gy ) * gy,
		math_Round( l.z / gz ) * gz
	)

	return ent:LocalToWorld( l )

end

-- Reads the configured grid step (clamped to a minimum of 1 unit).
function TileBuild.GetGridSteps( tool )

	return
		math_max( tool:GetClientNumber( "gridx" ), 1 ),
		math_max( tool:GetClientNumber( "gridy" ), 1 ),
		math_max( tool:GetClientNumber( "gridz" ), 1 )

end

-- Snaps an arbitrary world cursor to the active grid, honouring the anchor mode.
function TileBuild.SnapCursorToGrid( tool, cursor, targetprop )

	local gx, gy, gz = TileBuild.GetGridSteps( tool )

	if tool:GetClientNumber( "gridanchor" ) == 1 and IsValid( targetprop ) and targetprop ~= game.GetWorld() then

		return TileBuild.SnapToGridLocal( cursor, gx, gy, gz, targetprop )

	end

	return TileBuild.SnapToGridWorld( cursor, gx, gy, gz )

end

--
-- Brush vertex provider (powered by NikNaks)
--

local VCELL = 256

local function cellkey( x, y, z )

	return x .. ":" .. y .. ":" .. z

end

-- Returns true if brush vertex data is available on this map.
function TileBuild.HasVertexData()

	if NikNaks == nil and not triedNikNaksInclude then

		triedNikNaksInclude = true

		if file.Exists( "includes/modules/niknaks.lua", "LUA" ) then
			include( "includes/modules/niknaks.lua" )
		end

	end

	return NikNaks ~= nil and NikNaks.CurrentMap ~= nil

end

-- Builds a coarse spatial hash of every brush vertex so nearest-lookups stay cheap.
function TileBuild.BuildVertexGrid()

	if not TileBuild.HasVertexData() then return false end

	local verts = NikNaks.CurrentMap:GetVertex()

	if not verts then return false end

	local grid = {}

	for i = 0, #verts do

		local v = verts[i]

		if v then

			local k = cellkey( math_floor( v.x / VCELL ), math_floor( v.y / VCELL ), math_floor( v.z / VCELL ) )
			local b = grid[k]

			if b then b[#b + 1] = v else grid[k] = { v } end

		end

	end

	TileBuild._vertexGrid = grid

	return true

end

-- Returns the closest brush vertex within maxdist, or nil.
function TileBuild.GetNearestVertex( pos, maxdist )

	if not TileBuild._vertexGrid then

		if not TileBuild.BuildVertexGrid() then return nil end

	end

	local grid = TileBuild._vertexGrid
	local cx, cy, cz = math_floor( pos.x / VCELL ), math_floor( pos.y / VCELL ), math_floor( pos.z / VCELL )

	local best, bestd = nil, maxdist * maxdist

	for x = cx - 1, cx + 1 do
		for y = cy - 1, cy + 1 do
			for z = cz - 1, cz + 1 do

				local b = grid[cellkey( x, y, z )]

				if b then

					for i = 1, #b do

						local d = b[i]:DistToSqr( pos )

						if d < bestd then bestd = d; best = b[i] end

					end

				end

			end
		end
	end

	return best

end

-- Returns every brush vertex within radius of pos (used for highlighting).
function TileBuild.GetVerticesInRadius( pos, radius )

	local out = {}

	if not TileBuild._vertexGrid then

		if not TileBuild.BuildVertexGrid() then return out end

	end

	local grid = TileBuild._vertexGrid
	local range = math_max( 1, math.ceil( radius / VCELL ) )
	local radsqr = radius * radius
	local cx, cy, cz = math_floor( pos.x / VCELL ), math_floor( pos.y / VCELL ), math_floor( pos.z / VCELL )

	for x = cx - range, cx + range do
		for y = cy - range, cy + range do
			for z = cz - range, cz + range do

				local b = grid[cellkey( x, y, z )]

				if b then

					for i = 1, #b do

						if b[i]:DistToSqr( pos ) <= radsqr then out[#out + 1] = b[i] end

					end

				end

			end
		end
	end

	return out

end

--
-- Unified snap resolution
--

-- Resolves the snap point for the current trace.
-- Returns: snappedPos (Vector or nil when the legacy snap should be used), snapType (string).
-- snapType is always one of: "vertex", "grid", "prop", "world".
function TileBuild.Snap( tool, ply, tr, targetprop )

	local hitpos = tr.HitPos or vector_origin

	-- Vertex snapping wins when a brush vertex is within reach.
	if tool:GetClientNumber( "vertexsnap" ) == 1 and TileBuild.HasVertexData() then

		local v = TileBuild.GetNearestVertex( hitpos, math_max( tool:GetClientNumber( "vertexradius" ), 1 ) )

		if v then return v, "vertex" end

	end

	-- Configurable build grid.
	if tool:GetClientNumber( "gridsnap" ) == 1 then

		return TileBuild.SnapCursorToGrid( tool, hitpos, targetprop ), "grid"

	end

	-- No new-system snap active: signal the caller to fall back to the legacy snap,
	-- but still report a type so the cursor can be coloured correctly.
	if tool:GetClientNumber( "dynamicsnap" ) == 1 and IsValid( targetprop ) and targetprop ~= game.GetWorld() then

		return nil, "prop"

	end

	return nil, "world"

end

