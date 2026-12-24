-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/render/cl_zones.lua
local DM = DynamicMinimap
local Util = DM.Util

DM.Zones = DM.Zones or {}
local Zones = DM.Zones

local current = nil
local currentStack = {}

function Zones.Update()
	local ply = LocalPlayer()
	if not IsValid( ply ) then return end

	local doc = DM.MapData.Get()
	if #doc.zones == 0 then
		current = nil
		currentStack = {}
		return
	end

	local pos = ply:GetPos() + Vector( 0, 0, 16 )
	currentStack = DM.MapData.FindZonesAt( doc.zones, pos )

	local newZone = currentStack[1]

	if newZone ~= current then
		current = newZone
		hook.Run( "DynamicMinimapZoneChanged", newZone )
	end
end

timer.Create( "dm_zones_track", 0.25, 0, function()
	Zones.Update()
end )

function Zones.GetCurrent() return current end

function Zones.GetStack() return currentStack end

if Zones.InvalidateGeometry then Zones.InvalidateGeometry() end
local geometryCache, jobs = {}, {}
local buildDeadline = 0

local function destroyGeometry( geometry )
	for _, buffer in ipairs( geometry and geometry.meshes or {} ) do buffer:Destroy() end
end

local function zoneSignature( zone )
	local parts = {
		tostring( DM.Bake.Version or 0 ),
		DM.MapData.NormalizeZoneShape( zone.shape ),
		string.format( "%.2f,%.2f,%.2f", zone.mins.x, zone.mins.y, zone.mins.z ),
		string.format( "%.2f,%.2f,%.2f", zone.maxs.x, zone.maxs.y, zone.maxs.z ),
	}

	for _, point in ipairs( zone.points or {} ) do
		parts[#parts + 1] = string.format( "%.2f,%.2f,%.2f", point.x, point.y, point.z )
	end

	return table.concat( parts, ":" )
end

local function checkpoint()
	if SysTime() >= buildDeadline then coroutine.yield() end
end

local function buildBuffers( geometry )
	geometry.meshes = geometry.meshes or {}
	local vertices = geometry.triangles

	for first = 1, #vertices, 1536 do
		local last = math.min( first + 1535, #vertices )
		local buffer = Mesh( DM.Assets.ZoneOverlay or DM.Assets.WorldTranslucent )
		geometry.meshes[#geometry.meshes + 1] = buffer
		mesh.Begin( buffer, MATERIAL_TRIANGLES, ( last - first + 1 ) / 3 )
		for index = first, last do
			mesh.Position( vertices[index] )
			mesh.Color( 255, 255, 255, 255 )
			mesh.TexCoord( 0, 0, 0 )
			mesh.AdvanceVertex()
		end
		mesh.End()
		checkpoint()
	end
	geometry.triangles = nil
end

local function cancel( id )
	local job = jobs[id]
	if job then destroyGeometry( job.geometry ); jobs[id] = nil end
end

local function previewGeometry( zone )
	local points = DM.MapData.GetZoneFootprint( zone, 40 )
	local outline = {}
	for i, point in ipairs( points ) do
		local following = points[i % #points + 1]
		outline[#outline + 1] = Vector( point.x, point.y, point.z + 4 )
		outline[#outline + 1] = Vector( following.x, following.y, following.z + 4 )
	end

	return { pending = true, meshes = {}, outline = outline }
end

local function getGeometry( zone )
	local signature = zoneSignature( zone )
	local cached = geometryCache[zone.id]
	if cached and cached.signature == signature then return cached end
	local job = jobs[zone.id]
	if job and job.signature ~= signature then cancel( zone.id ); job = nil end
	if not job then
		local center = ( zone.mins + zone.maxs ) * 0.5
		if DM.MapData.NormalizeZoneShape( zone.shape ) == "volume" then
			destroyGeometry( cached )
			cached = { signature = signature, volume = true, meshes = {}, outline = {},
				anchor = Vector( center.x, center.y, zone.maxs.z + 6 ), mins = zone.mins, maxs = zone.maxs }
			geometryCache[zone.id] = cached
			return cached
		end
		job = { signature = signature, source = zone, preview = previewGeometry( zone ) }
		local snapshot = table.Copy( zone )
		job.thread = coroutine.create( function()
			job.geometry = DM.ZoneProjection.Build( snapshot, checkpoint )
			job.geometry.signature = signature
			buildBuffers( job.geometry )
		end )
		jobs[zone.id] = job
		if not cached then
			cached = job.preview
			geometryCache[zone.id] = cached
		end
	end
	return job.preview
end

function Zones.InvalidateGeometry()
	for _, geometry in pairs( geometryCache ) do destroyGeometry( geometry ) end
	for id in pairs( jobs ) do cancel( id ) end
	geometryCache, jobs = {}, {}
end

local nextCleanup = 0
hook.Add( "Think", "dm_zone_geometry", function()
	if SysTime() >= nextCleanup then
		nextCleanup = SysTime() + 1
		local live = {}
		for _, zone in ipairs( DM.MapData.Get().zones ) do live[zone.id] = true end
		for id, geometry in pairs( geometryCache ) do
			if not live[id] then cancel( id ); destroyGeometry( geometry ); geometryCache[id] = nil end
		end
	end
	buildDeadline = SysTime() + 0.002
	for id, job in pairs( jobs ) do
		if zoneSignature( job.source ) ~= job.signature then cancel( id )
		else
			local ok, err = coroutine.resume( job.thread )
			if not ok then
				cancel( id )
				geometryCache[id].signature = job.signature
				DM.Warn( "zone projection: ", tostring( err ) )
			elseif coroutine.status( job.thread ) == "dead" then
				destroyGeometry( geometryCache[id] )
				geometryCache[id], jobs[id] = job.geometry, nil
			end
		end
		if SysTime() >= buildDeadline then break end
	end
end )
hook.Add( "ShutDown", "dm_zone_geometry", Zones.InvalidateGeometry )

local function inFrustum( view, zone )
	local cached = geometryCache[zone.id]
	if cached and cached.mins and cached.signature == zoneSignature( zone ) then
		return Util.BoxInFrustum( view.frustum, cached.mins, cached.maxs )
	end

	local mins, maxs = DM.Bake.GetWorldBounds()
	return Util.BoxInFrustum( view.frustum, Vector( zone.mins.x, zone.mins.y, mins.z ),
		Vector( zone.maxs.x, zone.maxs.y, maxs.z + 8 ) )
end

function Zones.Draw3D( view, opts )
	local doc = DM.MapData.Get()
	if #doc.zones == 0 then return end

	opts = opts or {}
	local alphaScale = opts.alphaScale or 1
	local filter = opts.filter

	for _, zone in ipairs( doc.zones ) do
		if ( not filter or filter( zone ) ) and inFrustum( view, zone ) then
			local geometry = getGeometry( zone )
			local col = zone.color
			local fill = Color(
				math.floor( col.r * 0.8 ),
				math.floor( col.g * 0.8 ),
				math.floor( col.b * 0.8 ),
				math.min( ( col.a or 52 ) * 0.72 * alphaScale, 128 )
			)
			local outline = Color(
				math.floor( col.r + ( 255 - col.r ) * 0.3 ),
				math.floor( col.g + ( 255 - col.g ) * 0.3 ),
				math.floor( col.b + ( 255 - col.b ) * 0.3 ),
				math.min( 235 * alphaScale, 255 )
			)

			render.SetMaterial( DM.Assets.ZoneOverlay or DM.Assets.WorldTranslucent )

			if geometry.volume then
				local center = ( zone.mins + zone.maxs ) * 0.5
				local mins, maxs = zone.mins - center, zone.maxs - center

				render.SetColorMaterial()

				if opts.volumes ~= false then
					render.DrawBox( center, angle_zero, mins, maxs, fill )
				end

				if opts.outlines ~= false then
					render.DrawWireframeBox( center, angle_zero, mins, maxs, outline, true )
				end
			end

			if opts.volumes ~= false and #geometry.meshes > 0 then
				local material = DM.Assets.ZoneOverlay or DM.Assets.WorldTranslucent
				local previousColour = material:GetVector( "$color" ) or Vector( 1, 1, 1 )
				local previousAlpha = material:GetFloat( "$alpha" ) or 1
				material:SetVector( "$color", Vector( fill.r / 255, fill.g / 255, fill.b / 255 ) )
				material:SetFloat( "$alpha", fill.a / 255 )
				render.SetMaterial( material )
				for _, buffer in ipairs( geometry.meshes ) do buffer:Draw() end
				material:SetVector( "$color", previousColour )
				material:SetFloat( "$alpha", previousAlpha )
			end

			if opts.outlines ~= false and #geometry.outline > 1 then
				render.SetMaterial( DM.Assets.ZoneOutline or DM.Assets.Beam )
				for index = 1, #geometry.outline - 1, 2 do
					if geometry.pending then
						render.DrawLine( geometry.outline[index], geometry.outline[index + 1], outline, true )
					else
						render.DrawBeam( geometry.outline[index],
							geometry.outline[index + 1], 5, 0, 1, outline )
					end
				end
			end
		end
	end
end

local LABEL_FONTS = { "DM_ZoneLabel3D", "DM_ZoneLabel3DMid", "DM_ZoneLabel3DSmall" }
local LABEL_LIFT = 6
local LABEL_MIN_PIXELS = 13
local LABEL_MAX_PIXELS = 64
local LABEL_FOOTPRINT = 0.8
local LABEL_BUDGET = 0.85

local function fitFont( name, budgetWidth, budgetHeight )
	local font, width, height

	for index = 1, #LABEL_FONTS do
		font = LABEL_FONTS[index]
		surface.SetFont( font )
		width, height = surface.GetTextSize( name )

		if width <= budgetWidth and height <= budgetHeight then break end
	end

	return font, width, height
end

local function viewYaw( view )
	if view.yaw then return view.yaw end
	return view.angles and view.angles.y or 0
end

local function worldPerPixel( view, pos )
	if view.ortho then return ( view.ortho * 2 ) / math.max( view.h, 1 ) end

	local depth = ( pos - view.origin ):Dot( view.angles:Forward() )
	if depth < 1 then depth = 1 end

	local tanY = math.tan( math.rad( view.fov ) * 0.5 ) / math.max( view.aspect or 1, 0.0001 )
	return ( 2 * depth * tanY ) / math.max( view.h, 1 )
end

function Zones.Draw3DLabels( view, opts )
	local doc = DM.MapData.Get()
	if #doc.zones == 0 then return end

	opts = opts or {}

	local filter = opts.filter
	local clipZ = opts.clipZ
	local maxDistance = opts.maxDistance or 60000
	local baseAlpha = opts.alpha or 255
	local minPixels = opts.minPixels or LABEL_MIN_PIXELS
	local maxPixels = opts.maxPixels or LABEL_MAX_PIXELS
	local angle = Angle( 0, viewYaw( view ) - 90, 0 )
	local forward, right = angle:Forward(), angle:Right()
	local budgetWidth = math.max( view.w * LABEL_BUDGET, 64 )
	local budgetHeight = math.max( view.h * LABEL_BUDGET, 32 )

	cam.IgnoreZ( true )
	render.DepthRange( 0, 0.01 )

	for _, zone in ipairs( doc.zones ) do
		local name = zone.label and tostring( zone.name or "" ) or ""

		if name ~= "" and ( not filter or filter( zone ) )
			and inFrustum( view, zone ) then

			local anchor = getGeometry( zone ).anchor
			local depth = anchor and anchor:Distance( view.origin ) or math.huge

			if depth < maxDistance and ( not clipZ or anchor.z <= clipZ ) then
				local font, textWidth, textHeight = fitFont( name, budgetWidth, budgetHeight )

				if textWidth > 0 and textHeight > 0 then
					local footprint = math.min( zone.maxs.x - zone.mins.x,
						zone.maxs.y - zone.mins.y )

					local scale = math.max( footprint * LABEL_FOOTPRINT, 1 ) / textWidth
					local perPixel = math.max( worldPerPixel( view, anchor ), 0.0001 )
					local screenHeight = textHeight * scale / perPixel

					if screenHeight < minPixels then
						scale = minPixels * perPixel / textHeight
					elseif screenHeight > maxPixels then
						scale = maxPixels * perPixel / textHeight
					end

					local fade = 1 - Util.Clamp( ( depth - maxDistance * 0.72 )
						/ ( maxDistance * 0.28 ), 0, 1 )
					local alpha = math.floor( baseAlpha * fade )

					if scale > 0 and alpha > 4 then
						local shadow = math.max( textHeight * 0.06, 2 )

						local origin = Vector( anchor.x, anchor.y, anchor.z + LABEL_LIFT )
							- forward * ( textWidth * 0.5 * scale )
							- right * ( textHeight * 0.5 * scale )

						cam.Start3D2D( origin, angle, scale )

						draw.SimpleText( name, font, shadow, shadow,
							Color( 0, 0, 0, math.floor( alpha * 0.75 ) ),
							TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

						draw.SimpleText( name, font, 0, 0,
							Color( 255, 255, 255, alpha ),
							TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

						cam.End3D2D()
					end
				end
			end
		end
	end

	render.DepthRange( 0, 1 )
	cam.IgnoreZ( false )
end

