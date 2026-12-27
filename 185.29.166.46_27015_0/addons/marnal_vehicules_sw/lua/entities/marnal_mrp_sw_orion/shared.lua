-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_orion/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local colCrosshair = Color(255,255,255,255)
local trtab = {}
ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Drones"
ENT.SubCategory = "Drones"
ENT.Base = "lvs_base_fighterplane"

ENT.PrintName = "[LVS] ORION"

ENT.Category = "Véhicules russes"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/cc249efb1843fadd8a623c25.mdl"

ENT.AITEAM = 1

ENT.LVSUAV = true
ENT.CatapultLaunchable = false

ENT.MaxVelocity = 2000
ENT.MaxPerfVelocity = 1000
ENT.MaxThrust = 1000

ENT.TurnRatePitch = 1
ENT.TurnRateYaw = 1
ENT.TurnRateRoll = 1

ENT.ForceLinearMultiplier = 1

ENT.ForceAngleMultiplier = 1
ENT.ForceAngleDampingMultiplier = 1

ENT.MaxSlipAnglePitch = 8
ENT.MaxSlipAngleYaw = 4

ENT.MaxHealth = 1500
ENT.MaxHealthFuelTank = 50

ENT.FlyByAdvance = 1.3
ENT.FlyBySound = "lvs/vehicles/cessna/flyby.wav" 
ENT.DeathSound = "lvs/vehicles/generic/crash.wav"

local ColorTab = 
{
	[ "$pp_colour_addr" ] 		= -.3,
	[ "$pp_colour_addg" ] 		= -.4,
	[ "$pp_colour_addb" ] 		= -.4,
	[ "$pp_colour_brightness" ] 	= .1,
	[ "$pp_colour_contrast" ] 	= 1,
	[ "$pp_colour_colour" ] 	= 0,
	[ "$pp_colour_mulr" ] 		= 0,
	[ "$pp_colour_mulg" ] 		= 0,
	[ "$pp_colour_mulb" ] 		= 0,
}	
local colBlack = Color( 0, 0, 0, 255 )
local pairs = pairs
local string = string
local render = render
local function XRayFX() 
	DrawColorModify( ColorTab ) 
	DrawBloom(0,1,1,1,0,0,0,0,0 )
	DrawMotionBlur(FrameTime() * 50, 0.5, 0.05)
	DrawBokehDOF( 0.15, 1, 12 )
end

ENT.TrackPos = Vector(0,0,0)
ENT.TrackEnt = nil
ENT.TrackType = false

ENT.Loadouts = 3

ENT.Pylons = {
	Vector(3,76,36),
	Vector(3,-76,36),
	Vector(11,8.6,32),
	Vector(11,-8.6,32),
}

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "FuelTank" )
	self:AddDT( "Int", "Loadout" , { KeyName = "loadout",	Edit = { type = "Int",	order = 3, min = 1, max = self.Loadouts, category = "Weapons"} } )
	self:AddDT( "Bool", "FLIR" )
	self:AddDT( "Bool", "Tracking")
end

function ENT:InitWeapons()
	local loadout = self:GetNWInt("Loadout")

	local flir = {}
	flir.Icon = Material("marnal_mrp/vehicles/icons/flir.png")
	flir.Ammo = -1
	flir.Delay = 0
	flir.HeatRateUp = 0
	flir.HeatRateDown = 0
	flir.UseableByAI = false
	flir.StartAttack = function( ent )
		if self:GetFLIR() then
			self:SetFLIR(false)
			self:EmitSound("sw/misc/switch_off.mp3")
			self:EmitSound("sw/misc/nv_off.wav")
		else
			self:SetFLIR(true)
			self:EmitSound("sw/misc/switch_on.mp3")
			self:EmitSound("sw/misc/nv_on.wav")			
		end
	end
	flir.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = self:LookupAttachment( "view" )
		local Attachment = self:GetAttachment( ID )
		if self.OldTrack ~= self:GetTracking() then
			if self:GetTracking() then
				local TargetDir = Attachment.Ang:Forward()
				local tr = util.TraceLine( {
					start = Attachment.Pos,
					endpos = (Attachment.Pos + TargetDir * 999999),
				} )
				
				if IsValid(tr.Entity) then
					self.TrackEnt = tr.Entity
					self.TrackType = true
				else
					self.TrackType = false
					self.TrackPos = tr.HitPos
				end
			end	
			self.OldTrack = self:GetTracking()
		end
		local TurretAng = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		TurretAng:Normalize()
		local Yaw = TurretAng.y
		local Pitch = math.Clamp( TurretAng.p,-5,90 )

		if self:GetTracking() then
			if self.TrackType == true and IsValid(self.TrackEnt) then
				local Pos = self.TrackEnt:LocalToWorld(self.TrackEnt:OBBCenter())
				local CamPos = Attachment.Pos
				local Ang = self:WorldToLocalAngles((Pos - CamPos):Angle())
				Ang.y = Ang.y
				local YawT = Ang.y
				local PitchT = math.Clamp( Ang.p,-5,90 )
				self:SetPoseParameter("yaw",YawT)
				self:SetPoseParameter("pitch",-PitchT)
				self.TrackPos = self.TrackEnt:LocalToWorld(self.TrackEnt:OBBCenter())
				self:SetNWVector("TrackPos",self.TrackPos)
			else
				self.TrackType = false
				local Pos = self.TrackPos
				local CamPos = Attachment.Pos
				local Ang = self:WorldToLocalAngles((Pos - CamPos):Angle())
				Ang.y = Ang.y
				local YawT = Ang.y
				local PitchT = math.Clamp( Ang.p,-5,90 )
				self:SetPoseParameter("yaw",YawT)
				self:SetPoseParameter("pitch",-PitchT)
				self:SetNWVector("TrackPos",self.TrackPos)
			end
		else
			self:SetNWVector("TrackPos",1)
			self:SetPoseParameter("yaw",Yaw)
			self:SetPoseParameter("pitch",-Pitch)
		end
	end
	flir.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		local pod = self:GetDriverSeat()
		local ID = self:LookupAttachment( "view" )
		local Attachment = self:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end
		if pod:GetThirdPersonMode() then
			trtab.start = Attachment.Pos
			trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
			trtab.filter = self
			local tr = util.TraceLine(trtab)
			local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
			if tr.HitSky then
				range = "-"
			else
				range = range.."м"
			end
			surface.SetTextColor( 255, 255, 255, 255 )
			surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.75) )
			surface.SetFont("sw_hud")
			surface.DrawText( "Дистанция: "..range )

			surface.SetTextColor( 255, 255, 255,255 )
			surface.SetTextPos( (X*0.165), (Y/2) )
			surface.DrawText( "X: "..math.Round(((math.ceil(100*tr.HitPos.x))/100)/1))  
			surface.SetTextPos( (X*0.165), (Y/2) + 16)
			surface.DrawText( "Y: "..math.Round(((math.ceil(100*tr.HitPos.y))/100)/1))
			surface.SetTextPos( (X*0.165), (Y/2) + 32)
			surface.DrawText( "Z: "..math.Round(((math.ceil(100*tr.HitPos.z))/100)/1))

			local startpos =  Attachment.Pos
			local TracePlane = util.TraceLine( {
				start = startpos,
				endpos = (startpos + Attachment.Ang:Forward() * 90000),
			} )
			local HitPlane = TracePlane.HitPos:ToScreen()
			surface.SetDrawColor( 255, 255, 255, 255 )		
			surface.DrawLine( HitPlane.x+20, HitPlane.y, HitPlane.x-20,HitPlane.y )
			surface.DrawLine( HitPlane.x, HitPlane.y+20, HitPlane.x,HitPlane.y-20 )
		
			surface.DrawLine( X, Y*0.5, X-X*0.425,Y*0.5 )
			surface.DrawLine( X*0.5, Y, X*0.5,Y-Y*0.36 )
		
			surface.DrawLine( X*0.5,Y*0.36, X*0.5,-Y )
			surface.DrawLine( X*0.425,Y*0.5, -X,Y*0.5 )

			if isvector(self:GetNWVector("TrackPos")) then
				local HitTarget = self:GetNWVector("TrackPos"):ToScreen()
				surface.SetDrawColor( 255, 255, 255, 255 )
		
				surface.DrawLine( HitTarget.x-50, HitTarget.y+150, HitTarget.x-150,HitTarget.y+150 )
				surface.DrawLine( HitTarget.x-150, HitTarget.y+150, HitTarget.x-150,HitTarget.y+50 )
		
				surface.DrawLine( HitTarget.x+150, HitTarget.y+150, HitTarget.x+50,HitTarget.y+150 )
				surface.DrawLine( HitTarget.x+150, HitTarget.y+150, HitTarget.x+150,HitTarget.y+50 )
		
				surface.DrawLine( HitTarget.x+50, HitTarget.y-150, HitTarget.x+150,HitTarget.y-150 )
				surface.DrawLine( HitTarget.x+150, HitTarget.y-150, HitTarget.x+150,HitTarget.y-50 )
		
				surface.DrawLine( HitTarget.x-150, HitTarget.y-150, HitTarget.x-50,HitTarget.y-150 )
				surface.DrawLine( HitTarget.x-150, HitTarget.y-150, HitTarget.x-150,HitTarget.y-50 )
			end
			
			if IsValid(ent:GetDriverSeat():GetDriver()) then
				if self:GetFLIR() then	
					MarnalWS.StartXRay(self, XRayFX)
				else
					MarnalWS.StopXRay()
				end
			end

			local ang = Attachment.Ang.y

			local ComAngSN = 0.55 * math.sin(math.rad(ang))
			local ComAngCN = 1 * math.cos(math.rad(ang))
			local ComAngSE = 0.55 * math.sin(math.rad(ang-270))
			local ComAngCE = 1 * math.cos(math.rad(ang-270))
			local ComAngSW = 0.55 * math.sin(math.rad(ang-90))
			local ComAngCW = 1 * math.cos(math.rad(ang-90))
			local ComAngSS = 0.55 * math.sin(math.rad(ang-180))
			local ComAngCS = 1 * math.cos(math.rad(ang-180))

			surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSN*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCN*(ScrW()/ScrH())) )
			surface.DrawText( "N" )  
			surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSE*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCE*(ScrW()/ScrH())) )
			surface.DrawText( "E" )  
			surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSW*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCW*(ScrW()/ScrH())) )
			surface.DrawText( "W" )  
			surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSS*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCS*(ScrW()/ScrH())) )
			surface.DrawText( "S" )  
		else
			MarnalWS.StopXRay()

			if isvector(self:GetNWVector("TrackPos")) then
				local tr = util.TraceLine( {
					start = Attachment.Pos,
					endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
					filter = base:GetCrosshairFilterEnts()
				} )
				local HitTarget = self:GetNWVector("TrackPos"):ToScreen()
				local HitCam = tr.HitPos:ToScreen()
				surface.SetDrawColor( 255, 255, 255, 255 )
				base:PaintCrosshairSquare( HitTarget, colCrosshair )
				base:PaintCrosshairCenter( HitCam, colCrosshair )
			end
		end
	end
	flir.CalcView = function( ent, ply, pos, angles, fov, pod )
		local ID = self:LookupAttachment( "view" )
		local Attachment = self:GetAttachment( ID )
		if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
		local view = {}
		if not pod:GetThirdPersonMode() then
			view.origin = self:LocalToWorld(Vector(135,0,36))
			view.angles = self:GetAngles()
			view.fov = 90
			view.drawviewer = false
		else
			local zIn = ply:lvsKeyDown( "+ZOOM" ) and 1 or 0
			local zOut = ply:lvsKeyDown( "-ZOOM" ) and 1 or 0
			self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 90,10,90) or 0

			view.origin = Attachment.Pos
			view.angles = Attachment.Ang
			view.fov = self.curZoom
			view.drawviewer = false
		end
		return view
	end
	self:AddWeapon( flir )

	local track = {}
	track.Icon = Material("marnal_mrp/vehicles/icons/tracking.png")
	track.Ammo = -1
	track.Delay = 0
	track.HeatRateUp = 0
	track.HeatRateDown = 0
	track.UseableByAI = false
	track.StartAttack = function( ent )
		if self:GetTracking() then
			self:SetTracking(false)
		else
			self:SetTracking(true)		
		end
	end
	track.OnThink = function( ent, active )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = self:LookupAttachment( "view" )
		local Attachment = self:GetAttachment( ID )
		if self.OldTrack ~= self:GetTracking() then
			if self:GetTracking() then
				local TargetDir = Attachment.Ang:Forward()
				local tr = util.TraceLine( {
					start = Attachment.Pos,
					endpos = (Attachment.Pos + TargetDir * 999999),
				} )
				
				if IsValid(tr.Entity) then
					self.TrackEnt = tr.Entity
					self.TrackType = true
				else
					self.TrackType = false
					self.TrackPos = tr.HitPos
				end
			end	
			self.OldTrack = self:GetTracking()
		end
		local TurretAng = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		TurretAng:Normalize()
		local Yaw = TurretAng.y
		local Pitch = math.Clamp( TurretAng.p,-5,90 )

		if self:GetTracking() then
			if self.TrackType == true and IsValid(self.TrackEnt) then
				local Pos = self.TrackEnt:LocalToWorld(self.TrackEnt:OBBCenter())
				local CamPos = Attachment.Pos
				local Ang = self:WorldToLocalAngles((Pos - CamPos):Angle())
				Ang.y = Ang.y
				local YawT = Ang.y
				local PitchT = math.Clamp( Ang.p,-5,90 )
				self:SetPoseParameter("yaw",YawT)
				self:SetPoseParameter("pitch",-PitchT)
				self.TrackPos = self.TrackEnt:LocalToWorld(self.TrackEnt:OBBCenter())
				self:SetNWVector("TrackPos",self.TrackPos)
			else
				self.TrackType = false
				local Pos = self.TrackPos
				local CamPos = Attachment.Pos
				local Ang = self:WorldToLocalAngles((Pos - CamPos):Angle())
				Ang.y = Ang.y
				local YawT = Ang.y
				local PitchT = math.Clamp( Ang.p,-5,90 )
				self:SetPoseParameter("yaw",YawT)
				self:SetPoseParameter("pitch",-PitchT)
				self:SetNWVector("TrackPos",self.TrackPos)
			end
		else
			self:SetNWVector("TrackPos",1)
			self:SetPoseParameter("yaw",Yaw)
			self:SetPoseParameter("pitch",-Pitch)
		end
	end
	track.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		local pod = self:GetDriverSeat()
		local ID = self:LookupAttachment( "view" )
		local Attachment = self:GetAttachment( ID )
		if Attachment then
			if pod:GetThirdPersonMode() then
				trtab.start = Attachment.Pos
				trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."м"
				end
				surface.SetTextColor( 255, 255, 255, 255 )
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.75) )
				surface.SetFont("sw_hud")
				surface.DrawText( "Дистанция: "..range )

				surface.SetTextColor( 255, 255, 255,255 )
				surface.SetTextPos( (X*0.165), (Y/2) )
				surface.DrawText( "X: "..math.Round(((math.ceil(100*tr.HitPos.x))/100)/1))  
				surface.SetTextPos( (X*0.165), (Y/2) + 16)
				surface.DrawText( "Y: "..math.Round(((math.ceil(100*tr.HitPos.y))/100)/1))
				surface.SetTextPos( (X*0.165), (Y/2) + 32)
				surface.DrawText( "Z: "..math.Round(((math.ceil(100*tr.HitPos.z))/100)/1))

				local startpos =  Attachment.Pos
				local TracePlane = util.TraceLine( {
					start = startpos,
					endpos = (startpos + Attachment.Ang:Forward() * 90000),
				} )
				local HitPlane = TracePlane.HitPos:ToScreen()
				surface.SetDrawColor( 255, 255, 255, 255 )		
				surface.DrawLine( HitPlane.x+20, HitPlane.y, HitPlane.x-20,HitPlane.y )
				surface.DrawLine( HitPlane.x, HitPlane.y+20, HitPlane.x,HitPlane.y-20 )
			
				surface.DrawLine( X, Y*0.5, X-X*0.425,Y*0.5 )
				surface.DrawLine( X*0.5, Y, X*0.5,Y-Y*0.36 )
			
				surface.DrawLine( X*0.5,Y*0.36, X*0.5,-Y )
				surface.DrawLine( X*0.425,Y*0.5, -X,Y*0.5 )

				if isvector(self:GetNWVector("TrackPos")) then
					local HitTarget = self:GetNWVector("TrackPos"):ToScreen()
					surface.SetDrawColor( 255, 255, 255, 255 )
			
					surface.DrawLine( HitTarget.x-50, HitTarget.y+150, HitTarget.x-150,HitTarget.y+150 )
					surface.DrawLine( HitTarget.x-150, HitTarget.y+150, HitTarget.x-150,HitTarget.y+50 )
			
					surface.DrawLine( HitTarget.x+150, HitTarget.y+150, HitTarget.x+50,HitTarget.y+150 )
					surface.DrawLine( HitTarget.x+150, HitTarget.y+150, HitTarget.x+150,HitTarget.y+50 )
			
					surface.DrawLine( HitTarget.x+50, HitTarget.y-150, HitTarget.x+150,HitTarget.y-150 )
					surface.DrawLine( HitTarget.x+150, HitTarget.y-150, HitTarget.x+150,HitTarget.y-50 )
			
					surface.DrawLine( HitTarget.x-150, HitTarget.y-150, HitTarget.x-50,HitTarget.y-150 )
					surface.DrawLine( HitTarget.x-150, HitTarget.y-150, HitTarget.x-150,HitTarget.y-50 )
				end
				
				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if self:GetFLIR() then	
						MarnalWS.StartXRay(self, XRayFX)
					else
						MarnalWS.StopXRay()
					end
				end

				local ang = Attachment.Ang.y

				local ComAngSN = 0.55 * math.sin(math.rad(ang))
				local ComAngCN = 1 * math.cos(math.rad(ang))
				local ComAngSE = 0.55 * math.sin(math.rad(ang-270))
				local ComAngCE = 1 * math.cos(math.rad(ang-270))
				local ComAngSW = 0.55 * math.sin(math.rad(ang-90))
				local ComAngCW = 1 * math.cos(math.rad(ang-90))
				local ComAngSS = 0.55 * math.sin(math.rad(ang-180))
				local ComAngCS = 1 * math.cos(math.rad(ang-180))

				surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSN*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCN*(ScrW()/ScrH())) )
				surface.DrawText( "N" )  
				surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSE*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCE*(ScrW()/ScrH())) )
				surface.DrawText( "E" )  
				surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSW*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCW*(ScrW()/ScrH())) )
				surface.DrawText( "W" )  
				surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSS*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCS*(ScrW()/ScrH())) )
				surface.DrawText( "S" )  
			else
				MarnalWS.StopXRay()

				if isvector(self:GetNWVector("TrackPos")) then
					local tr = util.TraceLine( {
						start = Attachment.Pos,
						endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
						filter = base:GetCrosshairFilterEnts()
					} )
					local HitTarget = self:GetNWVector("TrackPos"):ToScreen()
					local HitCam = tr.HitPos:ToScreen()
					surface.SetDrawColor( 255, 255, 255, 255 )
					base:PaintCrosshairSquare( HitTarget, colCrosshair )
					base:PaintCrosshairCenter( HitCam, colCrosshair )
				end
			end
		end
	end
	track.CalcView = function( ent, ply, pos, angles, fov, pod )
		local ID = self:LookupAttachment( "view" )
		local Attachment = self:GetAttachment( ID )
		if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
		local view = {}
		if not pod:GetThirdPersonMode() then
			view.origin = self:LocalToWorld(Vector(135,0,36))
			view.angles = self:GetAngles()
			view.fov = 90
			view.drawviewer = false
		else
			local zIn = ply:lvsKeyDown( "+ZOOM" ) and 1 or 0
			local zOut = ply:lvsKeyDown( "-ZOOM" ) and 1 or 0
			self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 90,10,90) or 0

			view.origin = Attachment.Pos
			view.angles = Attachment.Ang
			view.fov = self.curZoom
			view.drawviewer = false
		end
		return view
	end
	self:AddWeapon( track )

	if loadout == 1 then
		local atgm = {}
		atgm.Icon = Material("marnal/vehicules/mrp/icons/kornet")
		atgm.Ammo = 2
		atgm.Delay = 0.25
		atgm.HeatRateUp = 0
		atgm.HeatRateDown = 0
		atgm.Attack = function( ent )
			if ent:GetAI() or IsValid(self:GetNWEntity("Missile")) then return end

			local ID = self:LookupAttachment( "view" )
			local Attachment = self:GetAttachment( ID )
			local Driver = ent:GetDriver()
			local TargetDir = Attachment.Ang:Forward()
			local tr = util.TraceLine( {
				start = Attachment.Pos,
				endpos = (Attachment.Pos + TargetDir  * 999999),
				filter = ent
			} )
	
			local fS = {
				Vector(20,76,31.35),
				Vector(20,-76,31.35),
			}
			self.NumSec = self.NumSec and self.NumSec + 1 or 1
			if self.NumSec > 2 then self.NumSec = 1 end
			local Pos = self:LocalToWorld(fS[self.NumSec])

			local mis = MarnalWS.Launch(self, ent, {
				kind = "missile",
				pos = Pos,
				ang = self:GetAngles(),
				damage = 300,
				radius = 70,
				speed = 1570,
			})
			if IsValid(mis) == false then return end
			if not IsValid( self ) or not IsValid( self.SNDMis ) then return end
			self.SNDMis:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
			mis:GetPhysicsObject():AddVelocity(self:GetPhysicsObject():GetVelocity())
			mis:GetPhysicsObject():AddVelocity(mis:GetForward()*1000)
			MarnalWS.Delay(self, 0.25,function()
				if IsValid(mis) then
					MarnalWS.SetBeam(mis, self, "view")
					MarnalWS.SetTarget(mis, tr.Entity)
					self:SetNWEntity("Missile",mis)
				end
			end)

			ent:TakeAmmo( 1 )
		end
		atgm.OnThink = function( ent, active )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = self:LookupAttachment( "view" )
			local Attachment = self:GetAttachment( ID )
			if self.OldTrack ~= self:GetTracking() then
				if self:GetTracking() then
					local TargetDir = Attachment.Ang:Forward()
					local tr = util.TraceLine( {
						start = Attachment.Pos,
						endpos = (Attachment.Pos + TargetDir * 999999),
					} )
					
					if IsValid(tr.Entity) then
						self.TrackEnt = tr.Entity
						self.TrackType = true
					else
						self.TrackType = false
						self.TrackPos = tr.HitPos
					end
				end	
				self.OldTrack = self:GetTracking()
			end
			local TurretAng = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			TurretAng:Normalize()
			local Yaw = TurretAng.y
			local Pitch = math.Clamp( TurretAng.p,-5,90 )
	
			if self:GetTracking() then
				if self.TrackType == true and IsValid(self.TrackEnt) then
					local Pos = self.TrackEnt:LocalToWorld(self.TrackEnt:OBBCenter())
					local CamPos = Attachment.Pos
					local Ang = self:WorldToLocalAngles((Pos - CamPos):Angle())
					Ang.y = Ang.y
					local YawT = Ang.y
					local PitchT = math.Clamp( Ang.p,-5,90 )
					self:SetPoseParameter("yaw",YawT)
					self:SetPoseParameter("pitch",-PitchT)
					self.TrackPos = self.TrackEnt:LocalToWorld(self.TrackEnt:OBBCenter())
					self:SetNWVector("TrackPos",self.TrackPos)
				else
					self.TrackType = false
					local Pos = self.TrackPos
					local CamPos = Attachment.Pos
					local Ang = self:WorldToLocalAngles((Pos - CamPos):Angle())
					Ang.y = Ang.y
					local YawT = Ang.y
					local PitchT = math.Clamp( Ang.p,-5,90 )
					self:SetPoseParameter("yaw",YawT)
					self:SetPoseParameter("pitch",-PitchT)
					self:SetNWVector("TrackPos",self.TrackPos)
				end
			else
				self:SetNWVector("TrackPos",1)
				self:SetPoseParameter("yaw",Yaw)
				self:SetPoseParameter("pitch",-Pitch)
			end
		end
		atgm.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			local pod = self:GetDriverSeat()
			local ID = self:LookupAttachment( "view" )
			local Attachment = self:GetAttachment( ID )
			if Attachment then
				if pod:GetThirdPersonMode() then
					trtab.start = Attachment.Pos
					trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
					trtab.filter = self
					local tr = util.TraceLine(trtab)
					local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
					if tr.HitSky then
						range = "-"
					else
						range = range.."м"
					end
					surface.SetTextColor( 255, 255, 255, 255 )
					surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.75) )
					surface.SetFont("sw_hud")
					surface.DrawText( "Дистанция: "..range )
	
					surface.SetTextColor( 255, 255, 255,255 )
					surface.SetTextPos( (X*0.165), (Y/2) )
					surface.DrawText( "X: "..math.Round(((math.ceil(100*tr.HitPos.x))/100)/1))  
					surface.SetTextPos( (X*0.165), (Y/2) + 16)
					surface.DrawText( "Y: "..math.Round(((math.ceil(100*tr.HitPos.y))/100)/1))
					surface.SetTextPos( (X*0.165), (Y/2) + 32)
					surface.DrawText( "Z: "..math.Round(((math.ceil(100*tr.HitPos.z))/100)/1))
	
					local startpos =  Attachment.Pos
					local TracePlane = util.TraceLine( {
						start = startpos,
						endpos = (startpos + Attachment.Ang:Forward() * 90000),
					} )
					local HitPlane = TracePlane.HitPos:ToScreen()
					surface.SetDrawColor( 255, 255, 255, 255 )		
					surface.DrawLine( HitPlane.x+20, HitPlane.y, HitPlane.x-20,HitPlane.y )
					surface.DrawLine( HitPlane.x, HitPlane.y+20, HitPlane.x,HitPlane.y-20 )
				
					surface.DrawLine( X, Y*0.5, X-X*0.425,Y*0.5 )
					surface.DrawLine( X*0.5, Y, X*0.5,Y-Y*0.36 )
				
					surface.DrawLine( X*0.5,Y*0.36, X*0.5,-Y )
					surface.DrawLine( X*0.425,Y*0.5, -X,Y*0.5 )
	
					if isvector(self:GetNWVector("TrackPos")) then
						local HitTarget = self:GetNWVector("TrackPos"):ToScreen()
						surface.SetDrawColor( 255, 255, 255, 255 )
				
						surface.DrawLine( HitTarget.x-50, HitTarget.y+150, HitTarget.x-150,HitTarget.y+150 )
						surface.DrawLine( HitTarget.x-150, HitTarget.y+150, HitTarget.x-150,HitTarget.y+50 )
				
						surface.DrawLine( HitTarget.x+150, HitTarget.y+150, HitTarget.x+50,HitTarget.y+150 )
						surface.DrawLine( HitTarget.x+150, HitTarget.y+150, HitTarget.x+150,HitTarget.y+50 )
				
						surface.DrawLine( HitTarget.x+50, HitTarget.y-150, HitTarget.x+150,HitTarget.y-150 )
						surface.DrawLine( HitTarget.x+150, HitTarget.y-150, HitTarget.x+150,HitTarget.y-50 )
				
						surface.DrawLine( HitTarget.x-150, HitTarget.y-150, HitTarget.x-50,HitTarget.y-150 )
						surface.DrawLine( HitTarget.x-150, HitTarget.y-150, HitTarget.x-150,HitTarget.y-50 )
					end
					
					if IsValid(ent:GetDriverSeat():GetDriver()) then
						if self:GetFLIR() then	
							MarnalWS.StartXRay(self, XRayFX)
						else
							MarnalWS.StopXRay()
						end
					end
	
					local ang = Attachment.Ang.y
	
					local ComAngSN = 0.55 * math.sin(math.rad(ang))
					local ComAngCN = 1 * math.cos(math.rad(ang))
					local ComAngSE = 0.55 * math.sin(math.rad(ang-270))
					local ComAngCE = 1 * math.cos(math.rad(ang-270))
					local ComAngSW = 0.55 * math.sin(math.rad(ang-90))
					local ComAngCW = 1 * math.cos(math.rad(ang-90))
					local ComAngSS = 0.55 * math.sin(math.rad(ang-180))
					local ComAngCS = 1 * math.cos(math.rad(ang-180))
	
					surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSN*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCN*(ScrW()/ScrH())) )
					surface.DrawText( "N" )  
					surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSE*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCE*(ScrW()/ScrH())) )
					surface.DrawText( "E" )  
					surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSW*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCW*(ScrW()/ScrH())) )
					surface.DrawText( "W" )  
					surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSS*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCS*(ScrW()/ScrH())) )
					surface.DrawText( "S" )  
				else
					MarnalWS.StopXRay()
	
					if isvector(self:GetNWVector("TrackPos")) then
						local tr = util.TraceLine( {
							start = Attachment.Pos,
							endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
							filter = base:GetCrosshairFilterEnts()
						} )
						local HitTarget = self:GetNWVector("TrackPos"):ToScreen()
						local HitCam = tr.HitPos:ToScreen()
						surface.SetDrawColor( 255, 255, 255, 255 )
						base:PaintCrosshairSquare( HitTarget, colCrosshair )
						base:PaintCrosshairCenter( HitCam, colCrosshair )
					end
				end
			end
		end
		atgm.CalcView = function( ent, ply, pos, angles, fov, pod )
			local ID = self:LookupAttachment( "view" )
			local Attachment = self:GetAttachment( ID )
			if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
			local view = {}
			if not pod:GetThirdPersonMode() then
				view.origin = self:LocalToWorld(Vector(135,0,36))
				view.angles = self:GetAngles()
				view.fov = 90
				view.drawviewer = false
			else
				local zIn = ply:lvsKeyDown( "+ZOOM" ) and 1 or 0
				local zOut = ply:lvsKeyDown( "-ZOOM" ) and 1 or 0
				self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 90,10,90) or 0
	
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.curZoom
				view.drawviewer = false
			end
			return view
		end
		self:AddWeapon( atgm )
	elseif loadout >= 2 then
		local bmb = {}
		bmb.Icon = Material("lvs/weapons/bomb.png")
		bmb.Ammo = 4
		bmb.Delay = 0.25
		bmb.HeatRateUp = 0
		bmb.HeatRateDown = 0
		bmb.Attack = function( ent )
			if ent:GetAI() or IsValid(self:GetNWEntity("Missile")) then return end
			local ammo = ent:GetAmmo()
			ent:TakeAmmo( 1 )
			if istable( self.Bombs ) then

				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				local Driver = ent:GetDriver()
				local TargetDir = Attachment.Ang:Forward()
				local tr = util.TraceLine( {
					start = Attachment.Pos,
					endpos = (Attachment.Pos + TargetDir  * 999999),
					filter = ent
				} )

				local oldbmb = self.Bombs[ammo]
				table.remove(self.Bombs,ammo + 1)
				if !IsValid(oldbmb) then return end
				local bmb = MarnalWS.Launch(self, ent, {
					kind = oldbmb.MarnalKind,
					pos = oldbmb:GetPos(), ang = oldbmb:GetAngles(),
					damage = oldbmb.MarnalDamage, radius = oldbmb.MarnalRadius,
					speed = oldbmb.MarnalKind == "bomb" and 0 or 4000,
					target = tr.Entity, beam = oldbmb.MarnalKind == "missile" and "view" or nil,
				})
				if IsValid(bmb) == false then return end
				oldbmb:Remove()
			end
		end
		bmb.OnThink = function( ent, active )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = self:LookupAttachment( "view" )
			local Attachment = self:GetAttachment( ID )
			if self.OldTrack ~= self:GetTracking() then
				if self:GetTracking() then
					local TargetDir = Attachment.Ang:Forward()
					local tr = util.TraceLine( {
						start = Attachment.Pos,
						endpos = (Attachment.Pos + TargetDir * 999999),
					} )
					
					if IsValid(tr.Entity) then
						self.TrackEnt = tr.Entity
						self.TrackType = true
					else
						self.TrackType = false
						self.TrackPos = tr.HitPos
					end
				end	
				self.OldTrack = self:GetTracking()
			end
			local TurretAng = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			TurretAng:Normalize()
			local Yaw = TurretAng.y
			local Pitch = math.Clamp( TurretAng.p,-5,90 )
	
			if self:GetTracking() then
				if self.TrackType == true and IsValid(self.TrackEnt) then
					local Pos = self.TrackEnt:LocalToWorld(self.TrackEnt:OBBCenter())
					local CamPos = Attachment.Pos
					local Ang = self:WorldToLocalAngles((Pos - CamPos):Angle())
					Ang.y = Ang.y
					local YawT = Ang.y
					local PitchT = math.Clamp( Ang.p,-5,90 )
					self:SetPoseParameter("yaw",YawT)
					self:SetPoseParameter("pitch",-PitchT)
					self.TrackPos = self.TrackEnt:LocalToWorld(self.TrackEnt:OBBCenter())
					self:SetNWVector("TrackPos",self.TrackPos)
				else
					self.TrackType = false
					local Pos = self.TrackPos
					local CamPos = Attachment.Pos
					local Ang = self:WorldToLocalAngles((Pos - CamPos):Angle())
					Ang.y = Ang.y
					local YawT = Ang.y
					local PitchT = math.Clamp( Ang.p,-5,90 )
					self:SetPoseParameter("yaw",YawT)
					self:SetPoseParameter("pitch",-PitchT)
					self:SetNWVector("TrackPos",self.TrackPos)
				end
			else
				self:SetNWVector("TrackPos",1)
				self:SetPoseParameter("yaw",Yaw)
				self:SetPoseParameter("pitch",-Pitch)
			end
		end
		bmb.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			local pod = self:GetDriverSeat()
			local ID = self:LookupAttachment( "view" )
			local Attachment = self:GetAttachment( ID )
			if Attachment then
				if pod:GetThirdPersonMode() then
					trtab.start = Attachment.Pos
					trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
					trtab.filter = self
					local tr = util.TraceLine(trtab)
					local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
					if tr.HitSky then
						range = "-"
					else
						range = range.."м"
					end
					surface.SetTextColor( 255, 255, 255, 255 )
					surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.75) )
					surface.SetFont("sw_hud")
					surface.DrawText( "Дистанция: "..range )
	
					surface.SetTextColor( 255, 255, 255,255 )
					surface.SetTextPos( (X*0.165), (Y/2) )
					surface.DrawText( "X: "..math.Round(((math.ceil(100*tr.HitPos.x))/100)/1))  
					surface.SetTextPos( (X*0.165), (Y/2) + 16)
					surface.DrawText( "Y: "..math.Round(((math.ceil(100*tr.HitPos.y))/100)/1))
					surface.SetTextPos( (X*0.165), (Y/2) + 32)
					surface.DrawText( "Z: "..math.Round(((math.ceil(100*tr.HitPos.z))/100)/1))
	
					local startpos =  Attachment.Pos
					local TracePlane = util.TraceLine( {
						start = startpos,
						endpos = (startpos + Attachment.Ang:Forward() * 90000),
					} )
					local HitPlane = TracePlane.HitPos:ToScreen()
					surface.SetDrawColor( 255, 255, 255, 255 )		
					surface.DrawLine( HitPlane.x+20, HitPlane.y, HitPlane.x-20,HitPlane.y )
					surface.DrawLine( HitPlane.x, HitPlane.y+20, HitPlane.x,HitPlane.y-20 )
				
					surface.DrawLine( X, Y*0.5, X-X*0.425,Y*0.5 )
					surface.DrawLine( X*0.5, Y, X*0.5,Y-Y*0.36 )
				
					surface.DrawLine( X*0.5,Y*0.36, X*0.5,-Y )
					surface.DrawLine( X*0.425,Y*0.5, -X,Y*0.5 )
	
					if isvector(self:GetNWVector("TrackPos")) then
						local HitTarget = self:GetNWVector("TrackPos"):ToScreen()
						surface.SetDrawColor( 255, 255, 255, 255 )
				
						surface.DrawLine( HitTarget.x-50, HitTarget.y+150, HitTarget.x-150,HitTarget.y+150 )
						surface.DrawLine( HitTarget.x-150, HitTarget.y+150, HitTarget.x-150,HitTarget.y+50 )
				
						surface.DrawLine( HitTarget.x+150, HitTarget.y+150, HitTarget.x+50,HitTarget.y+150 )
						surface.DrawLine( HitTarget.x+150, HitTarget.y+150, HitTarget.x+150,HitTarget.y+50 )
				
						surface.DrawLine( HitTarget.x+50, HitTarget.y-150, HitTarget.x+150,HitTarget.y-150 )
						surface.DrawLine( HitTarget.x+150, HitTarget.y-150, HitTarget.x+150,HitTarget.y-50 )
				
						surface.DrawLine( HitTarget.x-150, HitTarget.y-150, HitTarget.x-50,HitTarget.y-150 )
						surface.DrawLine( HitTarget.x-150, HitTarget.y-150, HitTarget.x-150,HitTarget.y-50 )
					end
					
					if IsValid(ent:GetDriverSeat():GetDriver()) then
						if self:GetFLIR() then	
							MarnalWS.StartXRay(self, XRayFX)
						else
							MarnalWS.StopXRay()
						end
					end
	
					local ang = Attachment.Ang.y
	
					local ComAngSN = 0.55 * math.sin(math.rad(ang))
					local ComAngCN = 1 * math.cos(math.rad(ang))
					local ComAngSE = 0.55 * math.sin(math.rad(ang-270))
					local ComAngCE = 1 * math.cos(math.rad(ang-270))
					local ComAngSW = 0.55 * math.sin(math.rad(ang-90))
					local ComAngCW = 1 * math.cos(math.rad(ang-90))
					local ComAngSS = 0.55 * math.sin(math.rad(ang-180))
					local ComAngCS = 1 * math.cos(math.rad(ang-180))
	
					surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSN*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCN*(ScrW()/ScrH())) )
					surface.DrawText( "N" )  
					surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSE*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCE*(ScrW()/ScrH())) )
					surface.DrawText( "E" )  
					surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSW*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCW*(ScrW()/ScrH())) )
					surface.DrawText( "W" )  
					surface.SetTextPos( HitPlane.x+(ScrW()/2)*(ComAngSS*(ScrH()/ScrW())), HitPlane.y-150*(ComAngCS*(ScrW()/ScrH())) )
					surface.DrawText( "S" )  
				else
					MarnalWS.StopXRay()
	
					if isvector(self:GetNWVector("TrackPos")) then
						local tr = util.TraceLine( {
							start = Attachment.Pos,
							endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
							filter = base:GetCrosshairFilterEnts()
						} )
						local HitTarget = self:GetNWVector("TrackPos"):ToScreen()
						local HitCam = tr.HitPos:ToScreen()
						surface.SetDrawColor( 255, 255, 255, 255 )
						base:PaintCrosshairSquare( HitTarget, colCrosshair )
						base:PaintCrosshairCenter( HitCam, colCrosshair )
					end
				end
			end
		end
		bmb.CalcView = function( ent, ply, pos, angles, fov, pod )
			local ID = self:LookupAttachment( "view" )
			local Attachment = self:GetAttachment( ID )
			if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
			local view = {}
			if not pod:GetThirdPersonMode() then
				view.origin = self:LocalToWorld(Vector(135,0,36))
				view.angles = self:GetAngles()
				view.fov = 90
				view.drawviewer = false
			else
				local zIn = ply:lvsKeyDown( "+ZOOM" ) and 1 or 0
				local zOut = ply:lvsKeyDown( "-ZOOM" ) and 1 or 0
				self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 90,10,90) or 0
	
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.curZoom
				view.drawviewer = false
			end
			return view
		end
		self:AddWeapon( bmb )
	end
end

function ENT:OnRemoved()
	MarnalWS.StopXRay(self)
end

ENT.EngineSounds = {
	{
		sound = "^lvs/vehicles/cessna/rpm_1.wav",
		Pitch = 155,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 300,
		FadeIn = 0,
		FadeOut = 0.15,
		FadeSpeed = 1.5,
		UseDoppler = false,
	},
	{
		sound = "^lvs/vehicles/cessna/rpm_2.wav",
		Pitch = 105,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 320,
		FadeIn = 0.15,
		FadeOut = 0.25,
		FadeSpeed = 1.5,
		UseDoppler = true,
	},
	{
		sound = "^lvs/vehicles/cessna/rpm_3.wav",
		Pitch = 130,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 110,
		FadeIn = 0.25,
		FadeOut = 0.4,
		FadeSpeed = 1.5,
		UseDoppler = true,
	},
	{
		sound = "^lvs/vehicles/cessna/rpm_4.wav",
		Pitch = 105,
		PitchMin = 0,
		PitchMax = 255,
		PitchMul = 60,
		FadeIn = 0.4,
		FadeOut = 1,
		FadeSpeed = 1.5,
		UseDoppler = true,
	},
}

ENT.ExhaustPositions = {
	{
		pos = Vector(-108,-15,34.65),
		ang = Angle(0,0,90),
	},
}

