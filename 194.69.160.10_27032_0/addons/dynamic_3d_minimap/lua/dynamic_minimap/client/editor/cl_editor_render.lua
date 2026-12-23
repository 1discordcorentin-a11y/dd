-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/editor/cl_editor_render.lua
local DM = DynamicMinimap
local Util = DM.Util
local Extract = DM.Extract

local Editor = DM.Editor
local S = Editor.State

if Editor.ReleaseSelectionMesh then Editor.ReleaseSelectionMesh() end

local REBUILD_INTERVAL = 0.06
local MAX_TRIS_PER_MESH = 16000
local HIGHLIGHT_OFFSET = 0.6

local highlight = {
	meshes  = {},
	dirty   = ( S.faceCount or 0 ) > 0,
	nextAt  = 0,
	tris    = 0,
	cache   = {},
}

local function destroyHighlight()
	for _, imesh in ipairs( highlight.meshes ) do
		if imesh and imesh.Destroy then imesh:Destroy() end
	end
	highlight.meshes = {}
	highlight.tris = 0
end

local preview = {}

local function previewEntity( model )
	local ent = preview[model]
	if IsValid( ent ) then return ent end

	ent = ClientsideModel( model, RENDERGROUP_OTHER )
	if not IsValid( ent ) then return nil end

	ent:SetNoDraw( true )
	preview[model] = ent

	return ent
end

local function releasePreview()
	for _, ent in pairs( preview ) do
		if IsValid( ent ) then ent:Remove() end
	end

	preview = {}
end

function Editor.ReleaseSelectionMesh()
	destroyHighlight()
	releasePreview()
	highlight.cache = {}
	highlight.dirty = false
end

function Editor.MarkSelectionDirty( immediate )
	highlight.dirty = true
	if immediate then highlight.nextAt = 0 end
end

function Editor.RefreshSelectionMesh()
	Editor.MarkSelectionDirty( true )
end

local function faceTriangles( rec )
	local cached = highlight.cache[rec.id]
	if cached then return cached end

	local positions = Extract.GetTrianglePositions( rec )
	if not positions then return nil end

	local offset = rec.normal * HIGHLIGHT_OFFSET
	for i = 1, #positions do
		positions[i] = positions[i] + offset
	end

	highlight.cache[rec.id] = positions
	return positions
end

local function pruneCache()
	for id in pairs( highlight.cache ) do
		if not S.selectedFaces[id] then highlight.cache[id] = nil end
	end
end

function Editor.ClearHighlightCache()
	highlight.cache = {}
end

local function rebuildHighlight()
	destroyHighlight()
	pruneCache()

	if S.faceCount == 0 then return end

	local theme = DM.Themes.GetActive()
	local col = theme.ui.selection
	local r, g, b = col.r * 0.55, col.g * 0.55, col.b * 0.55

	local buffer, n = {}, 0
	local material = DM.Assets.Additive

	local function flush()
		n = n - ( n % 3 )
		if n < 3 then
			n = 0
			return
		end

		local triangles = n / 3
		local imesh = Mesh( material )

		mesh.Begin( imesh, MATERIAL_TRIANGLES, triangles )
		for i = 1, n do
			mesh.Position( buffer[i] )
			mesh.Color( r, g, b, 255 )
			mesh.TexCoord( 0, 0, 0 )
			mesh.AdvanceVertex()
		end
		mesh.End()

		highlight.meshes[#highlight.meshes + 1] = imesh
		highlight.tris = highlight.tris + triangles
		n = 0
	end

	for _, rec in pairs( S.selectedFaces ) do
		local positions = faceTriangles( rec )

		if positions then
			for i = 1, #positions do
				n = n + 1
				buffer[n] = positions[i]
			end

			if n >= MAX_TRIS_PER_MESH * 3 then flush() end
		end
	end

	flush()
end

hook.Add( "Think", "dm_editor_highlight", function()
	if not S.open then return end
	if not highlight.dirty then return end
	if RealTime() < highlight.nextAt then return end

	highlight.dirty = false
	highlight.nextAt = RealTime() + REBUILD_INTERVAL

	rebuildHighlight()
end )

Editor.Cam = {
	mode     = "orbit",
	focus    = Vector( 0, 0, 0 ),
	yaw      = 45,
	pitch    = 55,
	distance = 3000,
	flyPos   = Vector( 0, 0, 0 ),
	flyAng   = Angle( 20, 0, 0 ),
	flySpeed = 900,
	ortho    = false,
	fov      = 75,
}

local Cam = Editor.Cam
local lastView = Editor.GetView and Editor.GetView() or nil
local look = { active = false, anchorX = 0, anchorY = 0 }
local pan = { active = false, x = 0, y = 0, source = nil }
local orbit = { active = false, anchorX = 0, anchorY = 0 }

function Editor.ResetCamera()
	local ply = LocalPlayer()
	local mins, maxs = DM.Bake.GetBounds()

	Cam.focus = ( mins + maxs ) * 0.5
	Cam.yaw = 45
	Cam.pitch = 58
	Cam.distance = Util.Clamp( math.max( maxs.x - mins.x, maxs.y - mins.y ) * 0.8, 1200, 40000 )
	Cam.mode = "orbit"
	Cam.ortho = false

	if IsValid( ply ) then
		Cam.focus = ply:GetPos() + Vector( 0, 0, 16 )
		Cam.yaw = ply:EyeAngles().y
		Cam.flyPos = ply:EyePos()
		Cam.flyAng = ply:EyeAngles()
	end
end

function Editor.GetView() return lastView end

function Editor.GetCameraLevelZ()
	if Cam.mode == "fly" then return Cam.flyPos.z end
	return Cam.focus.z
end

function Editor.GetCutawayZ()
	return Editor.GetCameraLevelZ() + DM.Config.Get( "dm_sv_cutaway_height" )
end

function Editor.BuildView( x, y, w, h )
	local view

	if Cam.mode == "fly" then
		view = DM.Camera.BuildFreeView( Cam.flyPos, Cam.flyAng, Cam.fov, w, h,
			Cam.ortho and math.max( Cam.distance * 0.5, 256 ) or nil )
	else
		view = DM.Camera.BuildOrbitView{
			focus    = Cam.focus,
			yaw      = Cam.yaw,
			pitch    = Cam.pitch,
			distance = Cam.distance,
			fov      = Cam.fov,
			ortho    = Cam.ortho,
			w        = w,
			h        = h,
		}
	end

	view.x, view.y = x, y
	lastView = view
	return view
end

local function anyRenderZone() return true end

local function cursorWorldPos( mx, my, clipZ, placement )
	local view = lastView
	if not view then return not placement and Cam.focus or nil end
	mx, my = mx or gui.MouseX(), my or gui.MouseY()
	local ground = DM.Marker.CursorGround( view, mx - view.x, my - view.y, true, {
		useViewClip = false, clipZ = clipZ,
		recordFilter = DM.EditorPick.IsFaceEligible,
		zoneFilter = anyRenderZone,
	} )
	if ground then return ground end

	return not placement and Cam.focus or nil
end

function Editor.GetCursorWorldPos( mx, my )
	local clipZ = S.cutaway and Editor.GetCutawayZ() or nil
	return cursorWorldPos( mx, my, clipZ, false )
end

function Editor.GetPlacementWorldPos( mx, my )

	local clipZ = S.cutaway and Editor.GetCutawayZ() or nil
	return cursorWorldPos( mx, my, clipZ, true )
end

local function movementSpeed( dt )
	local base = Cam.mode == "fly" and Cam.flySpeed
		or math.max( Cam.distance * 0.9, 200 )

	local speed = base * dt
	if input.IsKeyDown( KEY_LSHIFT ) then speed = speed * 3.5 end
	if input.IsKeyDown( KEY_LALT ) then speed = speed * 0.25 end

	return speed
end

function Editor.UpdateCamera( hovered, mx, my )
	local dt = FrameTime()

	if look.active or orbit.active then
		if not input.IsMouseDown( MOUSE_RIGHT ) then
			look.active = false
			orbit.active = false
		end
	end

	if look.active then
		local dx, dy = mx - look.anchorX, my - look.anchorY

		if dx ~= 0 or dy ~= 0 then
			Cam.flyAng = Angle(
				Util.Clamp( Cam.flyAng.p + dy * 0.22, -89, 89 ),
				math.NormalizeAngle( Cam.flyAng.y - dx * 0.22 ),
				0
			)
			gui.SetMousePos( look.anchorX, look.anchorY )
		end
	elseif orbit.active then
		local dx, dy = mx - orbit.anchorX, my - orbit.anchorY

		if dx ~= 0 or dy ~= 0 then
			Cam.yaw = math.NormalizeAngle( Cam.yaw - dx * 0.4 )
			Cam.pitch = Util.Clamp( Cam.pitch + dy * 0.3, -89, 89.5 )
			gui.SetMousePos( orbit.anchorX, orbit.anchorY )
		end
	end

	if pan.active then
		local held = pan.source == "space"
			and input.IsKeyDown( KEY_SPACE )
			or input.IsMouseDown( MOUSE_MIDDLE )

		if not held then
			pan.active = false
			pan.source = nil
		else
			local dx, dy = mx - pan.x, my - pan.y
			pan.x, pan.y = mx, my

			local view = lastView
			if view then
				local scale = ( view.ortho and view.ortho * 2 or Cam.distance ) / math.max( view.h, 1 )
				local right, up = view.angles:Right(), view.angles:Up()

				if Cam.mode == "fly" then
					Cam.flyPos = Cam.flyPos - right * ( dx * scale ) - up * ( dy * scale )
				else
					right.z = 0
					up.z = 0
					if right:LengthSqr() > 0.0001 then right:Normalize() end
					if up:LengthSqr() > 0.0001 then
						up:Normalize()
					else
						up:Set( Angle( 0, Cam.yaw, 0 ):Forward() * -1 )
					end
					Cam.focus = Cam.focus - right * ( dx * scale ) - up * ( dy * scale )
				end
			end
		end
	end

	if not hovered then return end

	local speed = movementSpeed( dt )
	local flat = Angle( 0, Cam.mode == "fly" and Cam.flyAng.y or Cam.yaw, 0 )
	local forward = Cam.mode == "fly" and Cam.flyAng:Forward() or flat:Forward()
	local right = flat:Right()

	local move = Vector( 0, 0, 0 )

	if input.IsKeyDown( KEY_W ) then move = move + forward end
	if input.IsKeyDown( KEY_S ) then move = move - forward end
	if input.IsKeyDown( KEY_A ) then move = move - right end
	if input.IsKeyDown( KEY_D ) then move = move + right end
	if input.IsKeyDown( KEY_E ) then move = move + Util.VEC_UP end
	if input.IsKeyDown( KEY_Q ) then move = move - Util.VEC_UP end

	if move:LengthSqr() > 0 then
		move:Normalize()
		move = move * speed

		if Cam.mode == "fly" then
			Cam.flyPos = Cam.flyPos + move
		else
			Cam.focus = Cam.focus + move
		end
	end
end

function Editor.BeginLook( mx, my )
	if Cam.mode == "fly" then
		look.active = true
		look.anchorX, look.anchorY = mx, my
	else
		orbit.active = true
		orbit.anchorX, orbit.anchorY = mx, my
	end
end

function Editor.BeginPan( mx, my, source )
	pan.active = true
	pan.x, pan.y = mx, my
	pan.source = source or "mouse"
end

function Editor.EndPan()
	pan.active = false
	pan.source = nil
end

function Editor.Zoom( delta, mx, my )
	if input.IsKeyDown( KEY_LCONTROL ) then
		Cam.flySpeed = Util.Clamp( Cam.flySpeed * ( 1 + delta * 0.2 ), 80, 20000 )
		return
	end

	if Cam.mode == "fly" then
		local step = Cam.flySpeed * 0.25 * delta
		Cam.flyPos = Cam.flyPos + Cam.flyAng:Forward() * step
		return
	end

	local previous = Cam.distance
	Cam.distance = Util.Clamp( Cam.distance * ( 1 - delta * 0.14 ), 80, 80000 )

	if delta > 0 and mx and lastView then
		local target = Editor.GetCursorWorldPos( mx, my )
		local shrink = 1 - Cam.distance / math.max( previous, 1 )
		Cam.focus = LerpVector( Util.Clamp( shrink, 0, 0.85 ), Cam.focus, target )
	end
end

function Editor.FocusSelection()
	local selection = Editor.GetSelection()

	if selection then
		local obj = selection.obj
		local center = selection.kind == DM.OBJ.POI and obj.pos or ( obj.mins + obj.maxs ) * 0.5
		local size = selection.kind == DM.OBJ.POI and 256 or obj.mins:Distance( obj.maxs )

		Cam.focus = Util.CopyVector( center )
		Cam.distance = Util.Clamp( size * 1.6, 300, 40000 )
		Cam.mode = "orbit"
		return
	end

	if S.lastFace then
		Cam.focus = Util.CopyVector( S.lastFace.center )
		Cam.distance = Util.Clamp( Cam.distance, 300, 6000 )
		Cam.mode = "orbit"
	end
end

local function drawEditedProps()
	if not S.layers[DM.LAYER.PROPS] then return end

	local props = DM.Props.GetAll()

	for i = 1, #props do
		local rec = props[i]

		if rec.edited then
			local ent = previewEntity( rec.model )

			if ent then
				ent:SetPos( rec.pos )
				ent:SetAngles( rec.ang )
				ent:SetModelScale( rec.scale, 0 )
				ent:SetupBones()
				ent:DrawModel()
			end
		end
	end
end

local function drawObjects( view )
	local doc = S.doc
	if not doc then return end

	local selection = Editor.GetSelection()

	drawEditedProps()

	render.SetColorMaterial()

	if S.layers[DM.LAYER.RENDERZONE] then
		render.OverrideDepthEnable( true, false )

		for _, zone in ipairs( doc.renderZones ) do
			if Util.BoxInFrustum( view.frustum, zone.mins, zone.maxs ) then
				local center = ( zone.mins + zone.maxs ) * 0.5
				local mins, maxs = zone.mins - center, zone.maxs - center
				local selected = selection and selection.obj == zone

				local base = zone.strict and Color( 90, 230, 230 ) or Color( 230, 90, 90 )
				local alpha = selected and 55 or 28

				render.DrawBox( center, angle_zero, mins, maxs, Color( base.r, base.g, base.b, alpha ) )
				render.DrawWireframeBox( center, angle_zero, mins, maxs,
					Color( base.r, base.g, base.b, selected and 255 or 170 ), true )
			end
		end

		render.OverrideDepthEnable( false, false )
	end

	if S.layers[DM.LAYER.ZONES] then
		DM.Zones.Draw3D( view, { volumes = true, outlines = true, alphaScale = 1.4 } )
	end

	if S.layers[DM.LAYER.POI] then
		cam.IgnoreZ( true )

		for _, poi in ipairs( doc.pois ) do
			local selected = selection and selection.obj == poi
			local size = selected and 16 or 12
			local col = poi.color

			render.DrawBox( poi.pos, angle_zero,
				Vector( -size, -size, -size ), Vector( size, size, size ),
				Color( col.r, col.g, col.b, 220 ) )

			render.DrawLine( poi.pos, poi.pos + Vector( 0, 0, 96 ), Color( col.r, col.g, col.b, 200 ), true )
		end

		cam.IgnoreZ( false )
	end

	if selection and selection.kind ~= DM.OBJ.POI and selection.kind ~= DM.OBJ.ZONE then
		local obj = selection.obj
		local center = ( obj.mins + obj.maxs ) * 0.5

		cam.IgnoreZ( true )
		render.DrawWireframeBox( center, angle_zero, obj.mins - center, obj.maxs - center,
			Color( 255, 200, 60, 255 ), true )
		cam.IgnoreZ( false )
	end
end

local function drawHighlight()
	if #highlight.meshes == 0 then return end

	render.SetMaterial( DM.Assets.Additive )
	for i = 1, #highlight.meshes do
		highlight.meshes[i]:Draw()
	end
end

local function drawPolygonDraft()
	local draft = Editor.GetPolygonDraft and Editor.GetPolygonDraft()
	if not draft or #draft.points == 0 then return end

	local colour = DM.Themes.GetActive().ui.zone
	local lineColour = Color(
		math.floor( colour.r + ( 255 - colour.r ) * 0.45 ),
		math.floor( colour.g + ( 255 - colour.g ) * 0.45 ),
		math.floor( colour.b + ( 255 - colour.b ) * 0.45 ),
		255
	)
	local function lifted( point ) return point + vector_up * 8 end

	cam.IgnoreZ( true )
	render.SetMaterial( DM.Assets.ZoneOutline or DM.Assets.Beam )

	for index = 1, #draft.points - 1 do
		render.DrawBeam( lifted( draft.points[index] ), lifted( draft.points[index + 1] ),
			6, 0, 1, lineColour )
	end

	if draft.hover then
		local target = draft.closeTarget and draft.points[1] or draft.hover
		render.DrawBeam( lifted( draft.points[#draft.points] ), lifted( target ),
			6, 0, 1, lineColour )
	end

	render.SetColorMaterial()
	for index, point in ipairs( draft.points ) do
		local first = index == 1
		local radius = first and ( draft.closeTarget and 13 or 10 ) or 7
		render.DrawSphere( lifted( point ), radius, 12, 8,
			first and Color( 255, 255, 255, 255 ) or lineColour )
	end

	cam.IgnoreZ( false )
end

function Editor.DrawExtra( view )
	drawHighlight()
	drawObjects( view )
	drawPolygonDraft()
	DM.Gizmo.Draw3D( view )
end

function Editor.GetHighlightStats()
	return { meshes = #highlight.meshes, tris = highlight.tris }
end

