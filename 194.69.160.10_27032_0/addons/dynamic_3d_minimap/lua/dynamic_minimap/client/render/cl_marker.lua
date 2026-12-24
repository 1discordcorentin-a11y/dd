-- oink.industries
-- lua source: addons/dynamic_3d_minimap/lua/dynamic_minimap/client/render/cl_marker.lua
local DM = DynamicMinimap

DM.Marker = DM.Marker or {}
local Marker = DM.Marker

local LIFT = 4
local TRACE_UP = 64
local TRACE_DOWN = 16384

local SHAPE = {
	{ 34, 0 },
	{ -18, 24 },
	{ -9, 0 },
	{ -18, -24 },
}

local traceData = { mask = MASK_SOLID_BRUSHONLY }
local lastVehicleYaw = nil

local function usableTrace( tr )
	return tr.Hit and not tr.HitSky and not tr.StartSolid and not tr.AllSolid
end

local function groundSample( pos, filter )
	traceData.start = pos + Vector( 0, 0, TRACE_UP )
	traceData.endpos = pos - Vector( 0, 0, TRACE_DOWN )
	traceData.filter = filter
	local tr = util.TraceLine( traceData )
	local hit, normal
	if usableTrace( tr ) then hit, normal = tr.HitPos, tr.HitNormal end

	local rendered, renderedNormal = DM.Bake.PickSurface( traceData.start, Vector( 0, 0, -1 ), {
		maxDistance = TRACE_DOWN + TRACE_UP, minNormalZ = 0.05,
	} )

	if rendered and ( not hit or rendered.z > hit.z ) then hit, normal = rendered, renderedNormal end
	return hit or pos, normal or Vector( 0, 0, 1 )
end

Marker.GroundSample = groundSample

function Marker.CursorGround( view, px, py, exact, options )
	local origin, dir = DM.Util.ScreenToRay( view, px, py )
	options = options or {}
	local clipZ = options.clipZ
	if options.useViewClip ~= false then
		clipZ = DM.Indoor and DM.Indoor.GetViewClipZ( view ) or nil
	end
	local invert = DM.Config.Get( "dm_cl_clip_invert" )
	local hit, normal = DM.Bake.PickSurface( origin, dir, {
		clipZ = clipZ, clipInvert = invert, doubleSided = clipZ ~= nil,
		zoneFilter = options.zoneFilter or ( DM.RenderZones and DM.RenderZones.Filter ),
		recordFilter = options.recordFilter,
	} )
	if hit then return hit + normal * 2, normal end

	if DM.Bake.IsReady() then return nil end
	traceData.start, traceData.endpos = origin + dir * 16, origin + dir * 80000
	traceData.filter = nil
	local tr = util.TraceLine( traceData )
	if usableTrace( tr ) and ( not clipZ or ( invert and tr.HitPos.z >= clipZ )
		or ( not invert and tr.HitPos.z <= clipZ ) ) then
		return tr.HitPos + tr.HitNormal * 2, tr.HitNormal
	end
	return nil
end

local function emitFan( points, r, g, b, a )
	for i = 2, #points - 1 do
		mesh.Position( points[1] )
		mesh.Color( r, g, b, a )
		mesh.TexCoord( 0, 0, 0 )
		mesh.AdvanceVertex()

		mesh.Position( points[i] )
		mesh.Color( r, g, b, a )
		mesh.TexCoord( 0, 0, 0 )
		mesh.AdvanceVertex()

		mesh.Position( points[i + 1] )
		mesh.Color( r, g, b, a )
		mesh.TexCoord( 0, 0, 0 )
		mesh.AdvanceVertex()
	end
end

local function buildRing( origin, forward, right, scale )
	local points = {}

	for i = 1, #SHAPE do
		local shape = SHAPE[i]
		points[i] = origin + forward * ( shape[1] * scale ) + right * ( shape[2] * scale )
	end

	return points
end

function Marker.Draw3D()
	local ply = LocalPlayer()
	if not IsValid( ply ) then return end

	local vehicle = ply:GetVehicle()
	local body = IsValid( vehicle ) and vehicle or ply

	if IsValid( vehicle ) then
		for _ = 1, 4 do
			local parent = body:GetParent()
			if not IsValid( parent ) then break end
			body = parent
		end
	end

	local yaw

	if IsValid( vehicle ) then
		local velocity = body:GetVelocity()
		velocity.z = 0

		if velocity:LengthSqr() > 625 then
			yaw = velocity:Angle().yaw
			lastVehicleYaw = yaw
		else
			yaw = lastVehicleYaw or body:GetAngles().yaw
		end
	else
		lastVehicleYaw = nil
		yaw = ply:EyeAngles().yaw
	end
	local ground, normal = groundSample( body:GetPos(), body )

	local origin = ground + normal * LIFT

	local flat = Angle( 0, yaw, 0 ):Forward()
	local right = normal:Cross( flat )

	if right:LengthSqr() < 0.001 then
		right = Vector( 0, 1, 0 )
	else
		right:Normalize()
	end

	local forward = right:Cross( normal )
	forward:Normalize()

	local scale = DM.Config.Get( "dm_cl_marker_scale" )
	local col = DM.Themes.GetActive().ui.player

	local outline = buildRing( origin - normal * 0.4, forward, right, scale * 1.26 )
	local arrow = buildRing( origin, forward, right, scale )

	render.SetMaterial( DM.Assets.Marker )

	mesh.Begin( MATERIAL_TRIANGLES, ( #SHAPE - 2 ) * 2 )
		emitFan( outline, 8, 10, 14, 235 )
		emitFan( arrow, col.r, col.g, col.b, 255 )
	mesh.End()
end

