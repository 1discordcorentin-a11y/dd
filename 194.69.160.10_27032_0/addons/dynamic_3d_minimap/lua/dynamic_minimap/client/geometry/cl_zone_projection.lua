-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/geometry/cl_zone_projection.lua
local DM = DynamicMinimap
DM.ZoneProjection = {}
local Projection = DM.ZoneProjection
local DOWN = Vector( 0, 0, -1 )
local UP = Vector( 0, 0, 1 )
local LIFT = 4
local EPSILON = 0.001

local function signedArea( points )
	local area = 0

	for index = 1, #points do
		local nextIndex = index % #points + 1
		area = area + points[index].x * points[nextIndex].y
			- points[nextIndex].x * points[index].y
	end

	return area * 0.5
end

local function pointInTriangle( point, a, b, c )
	local function cross( p1, p2, p3 )
		return ( p2.x - p1.x ) * ( p3.y - p1.y )
			- ( p2.y - p1.y ) * ( p3.x - p1.x )
	end

	local ab = cross( a, b, point )
	local bc = cross( b, c, point )
	local ca = cross( c, a, point )
	local hasNegative = ab < -0.001 or bc < -0.001 or ca < -0.001
	local hasPositive = ab > 0.001 or bc > 0.001 or ca > 0.001
	return not ( hasNegative and hasPositive )
end

local function triangulate( points )
	local indices = {}
	local triangles = {}

	if signedArea( points ) >= 0 then
		for index = 1, #points do indices[index] = index end
	else
		for index = #points, 1, -1 do indices[#indices + 1] = index end
	end

	local guard = 0
	while #indices > 3 and guard < 256 do
		guard = guard + 1
		local clipped = false

		for listIndex = 1, #indices do
			local previous = indices[( listIndex - 2 ) % #indices + 1]
			local currentIndex = indices[listIndex]
			local nextIndex = indices[listIndex % #indices + 1]
			local a, b, c = points[previous], points[currentIndex], points[nextIndex]
			local cross = ( b.x - a.x ) * ( c.y - a.y ) - ( b.y - a.y ) * ( c.x - a.x )

			if cross > 0.001 then
				local containsPoint = false

				for _, candidateIndex in ipairs( indices ) do
					if candidateIndex ~= previous and candidateIndex ~= currentIndex
						and candidateIndex ~= nextIndex
						and pointInTriangle( points[candidateIndex], a, b, c ) then
						containsPoint = true
						break
					end
				end

				if not containsPoint then
					triangles[#triangles + 1] = { a, b, c }
					table.remove( indices, listIndex )
					clipped = true
					break
				end
			end
		end

		if not clipped then break end
	end

	if #indices == 3 then
		triangles[#triangles + 1] = {
			points[indices[1]], points[indices[2]], points[indices[3]],
		}
	end

	if #triangles == 0 and #points >= 3 then
		for index = 2, #points - 1 do
			triangles[#triangles + 1] = { points[1], points[index], points[index + 1] }
		end
	end

	return triangles
end

local function cross( a, b, p )
	return ( b.x - a.x ) * ( p.y - a.y ) - ( b.y - a.y ) * ( p.x - a.x )
end

local function clip( polygon, a, b )
	local out = {}
	local previous = polygon[#polygon]
	local before = cross( a, b, previous )
	for _, point in ipairs( polygon ) do
		local after = cross( a, b, point )
		if ( before >= 0 ) ~= ( after >= 0 ) then
			local t = before / ( before - after )
			out[#out + 1] = previous + ( point - previous ) * t
		end
		if after >= 0 then out[#out + 1] = point end
		previous, before = point, after
	end
	return out
end

local function onEdge( point, a, b )
	local dx, dy = b.x - a.x, b.y - a.y
	local length = dx * dx + dy * dy
	local along = ( point.x - a.x ) * dx + ( point.y - a.y ) * dy
	return length > 0 and math.abs( cross( a, b, point ) ) <= EPSILON * math.sqrt( length )
		and along >= -EPSILON and along <= length + EPSILON
end

local function referenceHeight( point, triangle )
	local a, b, c = triangle[1], triangle[2], triangle[3]
	local area = cross( a, b, c )
	local wa, wb = cross( b, c, point ) / area, cross( c, a, point ) / area
	return a.z * wa + b.z * wb + c.z * ( 1 - wa - wb )
end

local function surfaceLayer( point, referenceZ )
	local origin = Vector( point.x, point.y, referenceZ + 16 )
	local below = DM.Bake.PickSurface( origin, DOWN, { terrainOnly = true, minNormalZ = 0.05 } )
	local distance = below and math.abs( below.z - referenceZ ) or 80000
	local above
	if distance > 16 then
		above = DM.Bake.PickSurface( origin, UP, { terrainOnly = true, minNormalZ = 0.05,
			doubleSided = true, maxDistance = distance - 16 + EPSILON } )
	end
	if above and math.abs( above.z - referenceZ ) < distance then return above, true end
	if below then return below, true end

	return DM.Bake.PickSurface( Vector( point.x, point.y, referenceZ + 32 ), DOWN,
		{ groundOnly = true, minNormalZ = 0.05 } ), false
end

local function appendPolygon( geometry, polygon, footprint, center )
	if #polygon < 3 or math.abs( signedArea( polygon ) ) < EPSILON then return end
	local raised = {}
	for i, p in ipairs( polygon ) do
		local point = Vector( p.x, p.y, p.z + LIFT )
		raised[i] = point
		DM.Util.ExpandBounds( geometry.mins, geometry.maxs, point )
	end
	for i = 2, #raised - 1 do
		local a, b, c = raised[1], raised[i], raised[i + 1]
		if math.abs( cross( a, b, c ) ) > EPSILON then
			local n = #geometry.triangles
			geometry.triangles[n + 1], geometry.triangles[n + 2], geometry.triangles[n + 3] = a, b, c
			local midpoint = ( a + b + c ) / 3
			local distance = ( midpoint.x - center.x ) ^ 2 + ( midpoint.y - center.y ) ^ 2
			if pointInTriangle( center, a, b, c ) then
				local area = cross( a, b, c )
				local wa, wb = cross( b, c, center ) / area, cross( c, a, center ) / area
				midpoint = Vector( center.x, center.y, a.z * wa + b.z * wb + c.z * ( 1 - wa - wb ) )
				distance = 0
			end
			if distance < geometry.anchorDistance then
				geometry.anchor, geometry.anchorDistance = midpoint, distance
			end
		end
	end

	for i, a in ipairs( polygon ) do
		local nextIndex = i % #polygon + 1
		local b = polygon[nextIndex]
		if ( b - a ):LengthSqr() > EPSILON then
			for j, edge in ipairs( footprint ) do
				local edgeEnd = footprint[j % #footprint + 1]
				if onEdge( a, edge, edgeEnd ) and onEdge( b, edge, edgeEnd ) then
					local n = #geometry.outline
					geometry.outline[n + 1], geometry.outline[n + 2] = raised[i], raised[nextIndex]
					break
				end
			end
		end
	end
end

function Projection.Build( zone, yield )
	yield = yield or function() end
	local footprint = DM.MapData.GetZoneFootprint( zone, 40 )
	local geometry = { triangles = {}, outline = {},
		mins = Vector( zone.mins ), maxs = Vector( zone.maxs ),
		anchorDistance = math.huge }
	if #footprint < 3 then return geometry end
	local pieces = triangulate( footprint )
	local center = Vector( 0, 0, 0 )
	for _, point in ipairs( footprint ) do center = center + point end
	center = center / #footprint
	local records = DM.Bake.QuerySurfaceRecords(
		Vector( zone.mins.x, zone.mins.y, -math.huge ),
		Vector( zone.maxs.x, zone.maxs.y, math.huge ), yield )
	for _, rec in ipairs( records ) do
		if DM.SurfaceQuery.IsGround( rec ) then
			local positions = DM.SurfaceQuery.GetTriangles( rec ) or {}
			for i = 1, #positions - 2, 3 do
				local a, b, c = positions[i], positions[i + 1], positions[i + 2]
				local normal = ( b - a ):Cross( c - a )
				if normal:Dot( rec.normal ) < 0 then normal = -normal end
				if normal.z > 0.05 * normal:Length() then
					for _, piece in ipairs( pieces ) do
						local polygon = { a, b, c }
						for edge = 1, 3 do
							polygon = clip( polygon, piece[edge], piece[edge % 3 + 1] )
							if #polygon < 3 then break end
						end
						if #polygon >= 3 then
							local p = Vector( 0, 0, 0 )
							for _, point in ipairs( polygon ) do p = p + point end
							p = p / #polygon
							local layer, terrain = surfaceLayer( p, referenceHeight( p, piece ) )

							local tolerance = not rec.disp and terrain and 16 or 0.1
							local ground = layer and math.abs( layer.z - p.z ) <= tolerance
							if ground then appendPolygon( geometry, polygon, footprint, center ) end
						end
					end
				end
				if i % 48 == 1 then yield() end
			end
		end
		yield()
	end
	geometry.anchorDistance = nil
	return geometry
end

