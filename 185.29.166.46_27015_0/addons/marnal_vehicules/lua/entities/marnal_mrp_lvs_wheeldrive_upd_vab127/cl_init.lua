-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_wheeldrive_upd_vab127/cl_init.lua
include("shared.lua")
include("sh_turret.lua")
include("cl_attached_playermodels.lua")

local GearIDtoPose = {
	[-1] = 0,
	[1] = 1,
}

-- os.date only changes once per second: format it once per second, not 3x per frame per vehicle.
local clockTime, clockHour, clockMin, clockSec
local function clock()
	local now = os.time()
	if now ~= clockTime then
		clockTime = now
		clockHour, clockMin, clockSec = os.date( "%H", now ), os.date( "%M", now ), os.date( "%S", now )
	end
	return clockHour, clockMin, clockSec
end

function ENT:UpdatePoseParameters( steer, speed_kmh, engine_rpm, throttle, brake, handbrake, clutch, gear, temperature, fuel, oil, ammeter )
	self:SetPoseParameter( "vehicle_steer", steer )
	self:SetPoseParameter( "tacho_gauge", engine_rpm / 6000 )
	self:SetPoseParameter( "temp_gauge", temperature )
	self:SetPoseParameter( "fuel_gauge", fuel )
	self:SetPoseParameter( "amp_gauge", ammeter )
	self:SetPoseParameter( "oil_gauge", oil )
	self:SetPoseParameter( "vehicle_gauge", speed_kmh / 120 )
	self:SetPoseParameter( "throttle_pedal", throttle )
	self:SetPoseParameter( "brake_pedal", brake )
	self:SetPoseParameter( "handbrake_pedal", handbrake )
	self:SetPoseParameter( "clutch_pedal", clutch )

	self:SetPoseParameter( "gear",  self:QuickLerp( "gear", (GearIDtoPose[ gear ] or 1) ) )

	local hours, min, sec = clock()

	self:SetPoseParameter( "hour", hours + min / 60 )
	self:SetPoseParameter( "minute", min + sec / 60 )
	self:SetPoseParameter( "second", sec )
end

function ENT:CalcViewPassenger( ply, pos, angles, fov, pod )

	if pod ~= self:GetGunnerSeat() then
		return LVS:CalcView( self, ply, pos, angles, fov, pod )
	end

	if pod:GetThirdPersonMode() then
		local view = {}
		view.fov = fov
		view.drawviewer = true

		local mn = self:OBBMins()
		local mx = self:OBBMaxs()
		local radius = ( mn - mx ):Length()
		local radius = radius + radius * pod:GetCameraDistance()

		local clamped_angles = pod:WorldToLocalAngles( angles )
		clamped_angles.p = math.max( clamped_angles.p, -20 )
		clamped_angles = pod:LocalToWorldAngles( clamped_angles )

		local StartPos = pos
		local EndPos = StartPos - clamped_angles:Forward() * radius + clamped_angles:Up() * (radius * pod:GetCameraHeight())

		local WallOffset = 4

		local tr = util.TraceHull( {
			start = StartPos,
			endpos = EndPos,
			filter = function( e )
				local c = e:GetClass()
				local collide = not c:StartWith( "prop_physics" ) and not c:StartWith( "prop_dynamic" ) and not c:StartWith( "prop_ragdoll" ) and not e:IsVehicle() and not c:StartWith( "gmod_" ) and not c:StartWith( "lvs_" ) and not c:StartWith( "player" ) and not e.LVS

				return collide
			end,
			mins = Vector( -WallOffset, -WallOffset, -WallOffset ),
			maxs = Vector( WallOffset, WallOffset, WallOffset ),
		} )

		view.angles = angles + Angle(5,0,0)
		view.origin = tr.HitPos + pod:GetUp() * 65

		if tr.Hit and  not tr.StartSolid then
			view.origin = view.origin + tr.HitNormal * WallOffset
		end

		return view
	end

	local ZoomAttach = self:GetAttachment( self:LookupAttachment( "zoom" ) )
	local EyeAttach = self:GetAttachment( self:LookupAttachment( "eye" ) )

	if ZoomAttach and EyeAttach then
		local ZOOM = ply:lvsKeyDown( "ZOOM" )

		local TargetZoom = ZOOM and 1 or 0

		pod.smZoom = pod.smZoom and (pod.smZoom + (TargetZoom - pod.smZoom) * RealFrameTime() * 12) or 0

		local Zoom = pod.smZoom
		local invZoom = 1 - Zoom

		pos = ZoomAttach.Pos * Zoom + EyeAttach.Pos * invZoom
	end

	return LVS:CalcView( self, ply, pos, angles, fov, pod )
end

