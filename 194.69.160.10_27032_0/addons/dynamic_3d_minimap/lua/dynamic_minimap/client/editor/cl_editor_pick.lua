-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/editor/cl_editor_pick.lua
local DM = DynamicMinimap
local Util = DM.Util
local Extract = DM.Extract

DM.EditorPick = DM.EditorPick or {}
local Pick = DM.EditorPick

local GRID_CELL = 512
local MAX_PICK_DISTANCE = 32768
local POI_HALF = Vector( 28, 28, 28 )

local grid = Pick.GetGrid and Pick.GetGrid() or nil
local candidates = {}

function Pick.BuildGrid( yielder )
	yielder = yielder or function() end

	local index = Extract.GetIndex()
	if not index then
		grid = nil
		return
	end

	grid = DM.Spatial.New( GRID_CELL )

	local total = math.max( #index, 1 )

	for i = 1, #index do
		local rec = index[i]
		grid:Insert( rec, rec.mins, rec.maxs )

		if i % 2000 == 0 then
			yielder( i / total, "indexing for selection" )
		end
	end

end

function Pick.ReleaseGrid()
	grid = nil
	candidates = {}
end

function Pick.GetGrid() return grid end

function Pick.IsFaceEligible( rec )
	local state = DM.Editor.State
	local doc = state.doc

	if doc and doc.hidden[rec.id] then return false end

	local layers = state.layers
	local class = rec.class

	if class == DM.SURFACE.ROAD then
		if not layers[DM.LAYER.ROADS] then return false end
	elseif class == DM.SURFACE.WATER then
		if not layers[DM.LAYER.WATER] then return false end
	elseif DM.SURFACE_TERRAIN[class] then
		if not layers[DM.LAYER.TERRAIN] then return false end
	elseif not layers[DM.LAYER.WORLD] then
		return false
	end

	if state.isolate and not state.selectedFaces[rec.id] then return false end

	return true
end

function Pick.PickFace( view, px, py )
	local origin, dir = Util.ScreenToRay( view, px, py )
	local state = DM.Editor.State
	local pos, _, rec = DM.SurfaceQuery.Pick( grid, origin, dir, {
		recordFilter = Pick.IsFaceEligible,
		clipZ = state.cutaway and DM.Editor.GetCutawayZ() or nil,
		clipInvert = DM.Config.Get( "dm_cl_clip_invert" ),
		doubleSided = state.cutaway,
		maxDistance = 80000,
	} )
	return rec, pos, pos and ( pos - origin ):Length() or nil
end

function Pick.PickProp( view, px, py )
	local grid = DM.Props.GetGrid()
	if not grid then return nil end

	local origin, dir = Util.ScreenToRay( view, px, py )
	local bestProp, bestT = nil, nil

	local list, count = grid:QueryRay( origin, dir, MAX_PICK_DISTANCE, {} )

	for i = 1, count do
		local rec = list[i]
		local t = Util.RayBox( origin, dir, rec.mins, rec.maxs )

		if t and ( not bestT or t < bestT ) then
			bestProp, bestT = rec, t
		end
	end

	for _, rec in ipairs( DM.Props.GetOversizedPickProps() ) do
		local t = Util.RayBox( origin, dir, rec.mins, rec.maxs )

		if t and ( not bestT or t < bestT ) then
			bestProp, bestT = rec, t
		end
	end

	return bestProp, bestT
end

function Pick.PickObject( view, px, py )
	local state = DM.Editor.State
	local doc = state.doc
	if not doc then return nil end

	local origin, dir = Util.ScreenToRay( view, px, py )

	local bestKind, bestObj, bestT = nil, nil, nil

	local function test( kind, obj, mins, maxs )
		local t = Util.RayBox( origin, dir, mins, maxs )
		if t and ( not bestT or t < bestT ) then
			bestKind, bestObj, bestT = kind, obj, t
		end
	end

	local function testOverlayZone( zone )
		if math.abs( dir.z ) > 0.0001 then
			local distance = ( zone.mins.z - origin.z ) / dir.z

			if distance > 0 and ( not bestT or distance < bestT ) then
				local point = origin + dir * distance
				if DM.MapData.ZoneContainsXY( zone, point.x, point.y ) then
					bestKind, bestObj, bestT = DM.OBJ.ZONE, zone, distance
					return
				end
			end
		end

		local distance = Util.RayBox( origin, dir, zone.mins, zone.maxs )
		if distance and ( not bestT or distance < bestT ) then
			local point = origin + dir * distance
			if DM.MapData.ZoneContainsXY( zone, point.x, point.y ) then
				bestKind, bestObj, bestT = DM.OBJ.ZONE, zone, distance
			end
		end
	end

	if state.layers[DM.LAYER.POI] then
		for _, poi in ipairs( doc.pois ) do
			test( DM.OBJ.POI, poi, poi.pos - POI_HALF, poi.pos + POI_HALF )
		end
	end

	if state.layers[DM.LAYER.PROPS] then
		local prop, distance = Pick.PickProp( view, px, py )
		if prop and ( not bestT or distance < bestT ) then
			bestKind, bestObj, bestT = DM.OBJ.PROP, prop, distance
		end
	end

	if bestKind then return bestKind, bestObj, bestT end

	if state.layers[DM.LAYER.ZONES] then
		for _, zone in ipairs( doc.zones ) do
			testOverlayZone( zone )
		end
	end

	if state.layers[DM.LAYER.RENDERZONE] then
		for _, zone in ipairs( doc.renderZones ) do
			test( DM.OBJ.RENDERZONE, zone, zone.mins, zone.maxs )
		end
	end

	return bestKind, bestObj, bestT
end

function Pick.MarqueeFaces( view, x0, y0, x1, y1 )
	local index = Extract.GetIndex()
	if not index then return {} end

	if x0 > x1 then x0, x1 = x1, x0 end
	if y0 > y1 then y0, y1 = y1, y0 end

	local proj = view.projector
	local eye = view.origin
	local out, n = {}, 0

	for i = 1, #index do
		local rec = index[i]

		if Pick.IsFaceEligible( rec ) then

			local toFace = rec.center - eye
			if rec.normal:Dot( toFace ) < 0 then
				local sx, sy, visible = Util.Project( proj, rec.center )

				if visible and sx >= x0 and sx <= x1 and sy >= y0 and sy <= y1 then
					n = n + 1
					out[n] = rec
				end
			end
		end
	end

	return out
end

function Pick.GrowSelection( rec, maxFaces )
	if not grid or not rec then return {} end

	maxFaces = maxFaces or 400

	local out, n = { rec }, 1
	local seen = { [rec] = true }
	local queue, head = { rec }, 1

	local reach = Vector( 12, 12, 12 )

	while head <= #queue and n < maxFaces do
		local current = queue[head]
		head = head + 1

		local list, count = grid:QueryBox( current.mins - reach, current.maxs + reach, candidates )

		for i = 1, count do
			local other = list[i]

			if not seen[other] and Pick.IsFaceEligible( other ) then

				if other.mat == current.mat and other.normal:Dot( current.normal ) > 0.9 then
					seen[other] = true
					n = n + 1
					out[n] = other
					queue[#queue + 1] = other

					if n >= maxFaces then break end
				end
			end
		end
	end

	return out
end

