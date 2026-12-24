-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/editor/cl_editor_gizmo.lua
local DM = DynamicMinimap
local Util = DM.Util

DM.Gizmo = DM.Gizmo or {}
local Gizmo = DM.Gizmo

local GRAB_RADIUS = 14

local AXES = {
	{ dir = Vector( 1, 0, 0 ), color = Color( 255, 90, 90 ),  name = "X" },
	{ dir = Vector( 0, 1, 0 ), color = Color( 110, 255, 110 ), name = "Y" },
	{ dir = Vector( 0, 0, 1 ), color = Color( 110, 160, 255 ), name = "Z" },
}

local drag = nil
local hovered = nil

local function selectionBounds()
	local selection = DM.Editor.GetSelection()
	if not selection then return nil end

	local kind, obj = selection.kind, selection.obj

	if kind == DM.OBJ.POI then
		local half = Vector( 20, 20, 20 )
		return obj.pos, obj.pos - half, obj.pos + half, kind
	end

	if kind == DM.OBJ.PROP then
		return obj.pos, obj.mins, obj.maxs, kind
	end

	return ( obj.mins + obj.maxs ) * 0.5, obj.mins, obj.maxs, kind
end

local function handleScale( view, center )
	if view.ortho then return view.ortho * 0.09 end
	return math.max( view.origin:Distance( center ) * 0.09, 8 )
end

local function pointSegmentDistance( px, py, ax, ay, bx, by )
	local dx, dy = bx - ax, by - ay
	local lengthSq = dx * dx + dy * dy

	if lengthSq < 0.0001 then
		local ex, ey = px - ax, py - ay
		return math.sqrt( ex * ex + ey * ey )
	end

	local t = Util.Clamp( ( ( px - ax ) * dx + ( py - ay ) * dy ) / lengthSq, 0, 1 )
	local cx, cy = ax + dx * t, ay + dy * t
	local ex, ey = px - cx, py - cy

	return math.sqrt( ex * ex + ey * ey )
end

local function buildHandles( view )
	local center, mins, maxs, kind = selectionBounds()
	if not center then return {} end

	local tool = DM.Editor.State.tool
	local scale = handleScale( view, center )
	local handles = {}

	if tool == DM.TOOL.SCALE and kind == DM.OBJ.PROP then
		handles[#handles + 1] = {
			origin = center,
			dir    = Vector( 0, 0, 1 ),
			sign   = 1,
			axis   = 3,
			color  = Color( 255, 210, 90 ),
			kind   = "propscale",
			length = scale * 1.5,
		}

		return handles
	end

	if tool == DM.TOOL.ROTATE and kind == DM.OBJ.PROP then
		handles[#handles + 1] = {
			origin = center + Vector( 0, 0, ( maxs.z - center.z ) + scale * 0.4 ),
			dir    = Vector( 0, 1, 0 ),
			sign   = 1,
			axis   = 3,
			color  = Color( 255, 210, 90 ),
			kind   = "propyaw",
			length = scale * 1.6,
		}

		return handles
	end

	if tool == DM.TOOL.SCALE and kind ~= DM.OBJ.POI then

		for axisIndex, axis in ipairs( AXES ) do
			for _, sign in ipairs( { 1, -1 } ) do
				local origin = Vector( center.x, center.y, center.z )
				local component = axis.name == "X" and "x" or axis.name == "Y" and "y" or "z"
				origin[component] = sign > 0 and maxs[component] or mins[component]

				handles[#handles + 1] = {
					origin = origin,
					dir    = axis.dir,
					sign   = sign,
					axis   = axisIndex,
					color  = axis.color,
					kind   = "scale",
					length = scale * 0.6,
				}
			end
		end

		return handles
	end

	if tool == DM.TOOL.ROTATE then
		if kind == DM.OBJ.POI then return {} end

		handles[#handles + 1] = {
			origin = center + Vector( 0, 0, ( maxs.z - center.z ) + scale * 0.4 ),
			dir    = Vector( 0, 1, 0 ),
			sign   = 1,
			axis   = 3,
			color  = Color( 255, 210, 90 ),
			kind   = "rotate",
			length = scale * 1.6,
		}

		return handles
	end

	for axisIndex, axis in ipairs( AXES ) do
		handles[#handles + 1] = {
			origin = center,
			dir    = axis.dir,
			sign   = 1,
			axis   = axisIndex,
			color  = axis.color,
			kind   = "move",
			length = scale * 1.5,
		}
	end

	return handles
end

local function handleUnderCursor( view, px, py )
	local handles = buildHandles( view )
	if #handles == 0 then return nil end

	local proj = view.projector
	local best, bestDist = nil, GRAB_RADIUS

	for _, handle in ipairs( handles ) do
		local tip = handle.origin + handle.dir * ( handle.length * handle.sign )

		local ax, ay, aVisible = Util.Project( proj, handle.origin )
		local bx, by, bVisible = Util.Project( proj, tip )

		if aVisible or bVisible then
			local distance

			if handle.kind ~= "scale" then
				distance = pointSegmentDistance( px, py, ax, ay, bx, by )
			else
				local dx, dy = px - bx, py - by
				distance = math.sqrt( dx * dx + dy * dy )
			end

			if distance < bestDist then
				best, bestDist = handle, distance
			end
		end
	end

	return best
end

local function axisParameter( view, px, py, origin, dir )
	local rayOrigin, rayDir = Util.ScreenToRay( view, px, py )
	return Util.ClosestPointOnLines( origin, dir, rayOrigin, rayDir )
end

function Gizmo.IsDragging() return drag ~= nil end
function Gizmo.GetHovered() return hovered end

function Gizmo.OnMousePressed( view, px, py )
	local handle = handleUnderCursor( view, px, py )
	if not handle then return false end

	local selection = DM.Editor.GetSelection()
	if not selection then return false end

	local obj = selection.obj

	DM.Editor.PushUndo()

	drag = {
		handle = handle,
		kind   = handle.kind,
		start  = axisParameter( view, px, py, handle.origin, handle.dir ),
		object = obj,
		objKind = selection.kind,
		accum  = 0,
	}

	if selection.kind == DM.OBJ.POI then
		drag.startPos = Util.CopyVector( obj.pos )
	elseif selection.kind == DM.OBJ.PROP then
		drag.startPos = Util.CopyVector( obj.pos )
		drag.startAng = Angle( obj.ang.p, obj.ang.y, obj.ang.r )
		drag.startScale = obj.scale
		drag.startMins = Util.CopyVector( obj.mins )
		drag.startMaxs = Util.CopyVector( obj.maxs )
	else
		drag.startMins = Util.CopyVector( obj.mins )
		drag.startMaxs = Util.CopyVector( obj.maxs )

		if selection.kind == DM.OBJ.ZONE
			and DM.MapData.NormalizeZoneShape( obj.shape ) == "polygon" then
			drag.startPoints = {}
			for index, point in ipairs( obj.points or {} ) do
				drag.startPoints[index] = Util.CopyVector( point )
			end
		end
	end

	return true
end

function Gizmo.OnMouseReleased()
	if not drag then return end
	drag = nil
end

Gizmo.CancelDrag = Gizmo.OnMouseReleased

function Gizmo.Update( view, px, py )
	if not drag then
		hovered = handleUnderCursor( view, px, py )
		return
	end

	local handle = drag.handle
	local current = axisParameter( view, px, py, handle.origin, handle.dir )
	local delta = current - drag.start

	if input.IsKeyDown( KEY_LCONTROL ) then
		local snap = DM.Editor.State.snap
		if snap and snap > 0 then delta = Util.Snap( delta, snap ) end
	end

	local obj = drag.object

	if drag.kind == "move" then
		local offset = handle.dir * delta

		if drag.objKind == DM.OBJ.POI then
			obj.pos = drag.startPos + offset
		elseif drag.objKind == DM.OBJ.PROP then
			obj.pos = drag.startPos + offset
			obj.mins = drag.startMins + offset
			obj.maxs = drag.startMaxs + offset
		else
			obj.mins = drag.startMins + offset
			obj.maxs = drag.startMaxs + offset

			if drag.startPoints then
				obj.points = {}
				for index, point in ipairs( drag.startPoints ) do
					obj.points[index] = point + offset
				end
			end
		end

	elseif drag.kind == "propyaw" then
		local degrees = delta / math.max( handle.length, 1 ) * 90

		if input.IsKeyDown( KEY_LCONTROL ) then degrees = Util.Snap( degrees, 15 ) end

		obj.ang = Angle( drag.startAng.p, math.NormalizeAngle( drag.startAng.y + degrees ), drag.startAng.r )

	elseif drag.kind == "propscale" then
		local extent = math.max( drag.startMaxs.z - drag.startPos.z, 8 )
		local factor = Util.Clamp( 1 + delta / extent, 0.1, 8 )

		obj.scale = Util.Clamp( drag.startScale * factor, 0.05, 20 )

		local span = ( drag.startMaxs - drag.startMins ) * 0.5 * ( obj.scale / drag.startScale )
		obj.mins = obj.pos - span
		obj.maxs = obj.pos + span

	elseif drag.kind == "scale" then
		local component = handle.axis == 1 and "x" or handle.axis == 2 and "y" or "z"

		local mins = Util.CopyVector( drag.startMins )
		local maxs = Util.CopyVector( drag.startMaxs )
		local isCircle = drag.objKind == DM.OBJ.ZONE
			and DM.MapData.NormalizeZoneShape( obj.shape ) == "circle"

		if isCircle and component ~= "z" then
			local center = ( drag.startMins + drag.startMaxs ) * 0.5
			local startRadius = math.min( drag.startMaxs.x - drag.startMins.x,
				drag.startMaxs.y - drag.startMins.y ) * 0.5
			local radius = math.max( startRadius + delta * handle.sign, 8 )
			mins.x, mins.y = center.x - radius, center.y - radius
			maxs.x, maxs.y = center.x + radius, center.y + radius
		elseif handle.sign > 0 then
			maxs[component] = math.max( drag.startMaxs[component] + delta, mins[component] + 8 )
		else
			mins[component] = math.min( drag.startMins[component] + delta, maxs[component] - 8 )
		end

		DM.Editor.SetZoneBounds( obj, mins, maxs,
			drag.startMins, drag.startMaxs, drag.startPoints )

	elseif drag.kind == "rotate" then

		local center = ( drag.startMins + drag.startMaxs ) * 0.5
		local halfX = ( drag.startMaxs.x - drag.startMins.x ) * 0.5
		local halfY = ( drag.startMaxs.y - drag.startMins.y ) * 0.5

		local quarterTurns = math.floor( math.abs( delta ) / math.max( handle.length, 1 ) )

		if drag.startPoints then
			local direction = delta < 0 and -1 or 1
			local turns = ( quarterTurns * direction ) % 4
			obj.points = {}

			for index, point in ipairs( drag.startPoints ) do
				local x, y = point.x - center.x, point.y - center.y

				for _ = 1, turns do x, y = -y, x end
				obj.points[index] = Vector( center.x + x, center.y + y, point.z )
			end
		end

		if quarterTurns % 2 == 1 then
			obj.mins = Vector( center.x - halfY, center.y - halfX, drag.startMins.z )
			obj.maxs = Vector( center.x + halfY, center.y + halfX, drag.startMaxs.z )
		else
			obj.mins = Util.CopyVector( drag.startMins )
			obj.maxs = Util.CopyVector( drag.startMaxs )
		end
	end

	DM.Editor.NotifyObjectChanged( drag.objKind, obj )
end

function Gizmo.Draw3D( view )
	local handles = buildHandles( view )
	if #handles == 0 then return end

	local center = selectionBounds()

	cam.IgnoreZ( true )

	for _, handle in ipairs( handles ) do
		local tip = handle.origin + handle.dir * ( handle.length * handle.sign )
		local isHot = ( drag and drag.handle == handle )
			or ( hovered and hovered.axis == handle.axis and hovered.sign == handle.sign
				and hovered.kind == handle.kind )

		local col = handle.color
		local alpha = isHot and 255 or 190

		render.DrawLine( handle.origin, tip, Color( col.r, col.g, col.b, alpha ), true )

		local size = handle.kind == "scale" and 5 or 4
		if isHot then size = size + 2 end

		render.SetColorMaterial()
		render.DrawBox( tip, angle_zero, Vector( -size, -size, -size ), Vector( size, size, size ),
			Color( col.r, col.g, col.b, alpha ) )
	end

	if center and DM.Editor.State.tool == DM.TOOL.ROTATE then

		local radius = handles[1] and handles[1].length or 64
		local previous = nil

		for i = 0, 32 do
			local angle = math.rad( i / 32 * 360 )
			local point = center + Vector( math.cos( angle ) * radius, math.sin( angle ) * radius, 0 )
			if previous then
				render.DrawLine( previous, point, Color( 255, 210, 90, 160 ), true )
			end
			previous = point
		end
	end

	cam.IgnoreZ( false )
end

