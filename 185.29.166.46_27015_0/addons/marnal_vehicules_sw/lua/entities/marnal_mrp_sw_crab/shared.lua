-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_crab/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local colCrosshair = Color(255,255,255,255)
local trtab = {}
ENT.VehicleCategory = "Véhicules français"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] Panhard Crab"

ENT.Category = "Véhicules français"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/4fb451b6bc104710564a2cab.mdl"

ENT.AITEAM = 2

ENT.MaxVelocity = 1080
ENT.MaxVelocityReverse = 285
ENT.MaxHealth = 1000

ENT.EngineCurve = 0.25
ENT.EngineTorque = 86
ENT.EngineIdleRPM = 1000
ENT.EngineMaxRPM = 2500

ENT.TransGears = 5
ENT.TransGearsReverse = 1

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
	DrawSobel( 0.25 )
	DrawMotionBlur(FrameTime() * 30, 0.5, 0.05)
	DrawBokehDOF( 0.75, 1, 5 )
end

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "CommanderSeat" )
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Bool", "TurretDestroyed" )
	self:AddDT( "Bool", "UseHighExplosive" )
	self:AddDT( "Bool", "FLIR" )
	self:AddDT( "Bool", "COMFLIR" )
end

function ENT:InitWeapons()
	local flir = {}
	flir.Icon = Material("lvs/weapons/light.png")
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
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local AimRate = 70
		if self:GetTurretDestroyed() then
			AimRate = AimRate*0.25
		end

		local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, AimRate*FrameTime() ), -10, 35 )
		local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, AimRate*FrameTime() )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		base:SetPoseParameter("yaw", Yaw )
		base:SetPoseParameter("pitch", Pitch )
	end
	flir.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairCenter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_m242_ap" )
				local zoom_mat2 = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_m242_he" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
				if not self:GetTurretDestroyed() then
					if self:GetEngineActive() then
						if self:GetFLIR() then
							local noise_mat = MarnalWS.Material( "marnal/vehicules/ws/shared/m_noise" )
							surface.SetDrawColor( 255, 255, 255, 255 )
							surface.SetMaterial( MarnalPackChemins.Material(noise_mat) ) 
							surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
						end
					end	
				end
				if self:GetTurretDestroyed() then
					surface.SetDrawColor( 55, 55, 55, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
				surface.SetDrawColor( 255, 255, 255, 255 )
				if self:GetUseHighExplosive() then
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat2) ) 
				else
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				end
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

				trtab.start = Attachment.Pos
				trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 0, 255, 0, 255 )
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.25) )
				surface.SetFont("sw_digital")
				surface.DrawText( "DISTANCE: "..range )

				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetFLIR() and self:GetEngineActive() and not self:GetTurretDestroyed() then		
							MarnalWS.StartXRay(self, XRayFX)
						else
							MarnalWS.StopXRay()
						end
					else
						MarnalWS.StopXRay()
					end
				end
			else
				MarnalWS.StopXRay()
			end
		else
			MarnalWS.StopXRay()
		end

		local ID = self:LookupAttachment( "turret" )
		local Turret = self:GetAttachment( ID )
		if not Turret then MarnalWS.StopXRay() return end
		local X = ScrW()/2
		local Y = ScrH()/2
		local body_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_body" )
		local turret_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_turret" )
		local view_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_view" )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
		surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y )
		surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles( ply:EyeAngles()).y )
	end
	flir.CalcView = function( ent, ply, pos, angles, fov, pod )
		if not pod:GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
				local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
				self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 150,40,90) or 0

				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.curZoom
				return view	
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end
	end
	self:AddWeapon( flir, 2 )

	local m240 = {}
	m240.Icon = Material("marnal/vehicules/mrp/icons/m240")
	m240.Ammo = 1000
	m240.Delay = 0.06
	m240.HeatRateUp = 0.25
	m240.HeatRateDown = 0.25
	m240.Attack = function( ent )
		local ID = self:LookupAttachment( "muzzle_coax" )
		local Attachment = self:GetAttachment( ID )

		if not Attachment then return end

		local bullet = {}
		bullet.Src 	= Attachment.Pos
		bullet.Dir 	= Attachment.Ang:Forward()
		bullet.Spread 	= Vector(0.015,0.015,0.015)
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.Force	= 1300
		bullet.HullSize = 0
		bullet.Damage	= 35
		bullet.Velocity = 30000
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		MarnalWS.Muzzle(Attachment.Pos,Attachment.Ang,nil)

		ent:TakeAmmo( 1 )
	end
	m240.StartAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDTurretMG ) then return end
		base.SNDTurretMG:Play()
	end
	m240.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDTurretMG ) then return end
		base.SNDTurretMG:Stop()

		if not IsValid( base.SNDTurreMGStop ) then return end
		base.SNDTurreMGStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	end
	m240.OnThink = function( ent, active )
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local AimRate = 70
		if self:GetTurretDestroyed() then
			AimRate = AimRate*0.25
		end

		local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, AimRate*FrameTime() ), -10, 35 )
		local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, AimRate*FrameTime() )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		base:SetPoseParameter("yaw", Yaw )
		base:SetPoseParameter("pitch", Pitch )
	end
	m240.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairCenter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_m242_ap" )
				local zoom_mat2 = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_m242_he" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
				if not self:GetTurretDestroyed() then
					if self:GetEngineActive() then
						if self:GetFLIR() then
							local noise_mat = MarnalWS.Material( "marnal/vehicules/ws/shared/m_noise" )
							surface.SetDrawColor( 255, 255, 255, 255 )
							surface.SetMaterial( MarnalPackChemins.Material(noise_mat) ) 
							surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
						end
					end	
				end
				if self:GetTurretDestroyed() then
					surface.SetDrawColor( 55, 55, 55, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
				surface.SetDrawColor( 255, 255, 255, 255 )
				if self:GetUseHighExplosive() then
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat2) ) 
				else
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				end
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

				trtab.start = Attachment.Pos
				trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 0, 255, 0, 255 )
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.25) )
				surface.SetFont("sw_digital")
				surface.DrawText( "DISTANCE: "..range )

				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetFLIR() and self:GetEngineActive() and not self:GetTurretDestroyed() then		
							MarnalWS.StartXRay(self, XRayFX)
						else
							MarnalWS.StopXRay()
						end
					else
						MarnalWS.StopXRay()
					end
				end
			else
				MarnalWS.StopXRay()
			end
		else
			MarnalWS.StopXRay()
		end

		local ID = self:LookupAttachment( "turret" )
		local Turret = self:GetAttachment( ID )
		if not Turret then MarnalWS.StopXRay() return end
		local X = ScrW()/2
		local Y = ScrH()/2
		local body_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_body" )
		local turret_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_turret" )
		local view_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_view" )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
		surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y )
		surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles( ply:EyeAngles()).y )
	end
	m240.CalcView = function( ent, ply, pos, angles, fov, pod )
		if not pod:GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
				local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
				self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 150,40,90) or 0

				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.curZoom
				return view	
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end
	end
	self:AddWeapon( m240, 2 )

	local m242 = {}
	m242.Icon = true
	m242.Ammo = 500
	m242.Delay = 0.3
	m242.HeatRateUp = 0.15
	m242.HeatRateDown = 0.15
	m242.Attack = function( ent )
		local ID = self:LookupAttachment( "muzzle" )
		local Attachment = self:GetAttachment( ID )

		if not Attachment then return end

		local bullet = {}
		bullet.Src 	= Attachment.Pos
		bullet.Dir 	= Attachment.Ang:Forward()
		bullet.Spread 	= Vector(0.02,0.02,0.02)

		if self:GetUseHighExplosive() then
			bullet.TracerName = "lvs_tracer_green"
			bullet.Force	= 150
			bullet.HullSize = 3
			bullet.Damage	= 150
			bullet.SplashDamage = 300
			bullet.SplashDamageRadius = 300
			bullet.SplashDamageType = DMG_BLAST
			bullet.Velocity = 27700
		else
			bullet.TracerName = "lvs_tracer_red"
			bullet.Force	= 8200
			bullet.HullSize 	= 0
			bullet.Damage	= 75
			bullet.Velocity = 27700
		end

		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		MarnalWS.Muzzle(Attachment.Pos,Attachment.Ang,nil)
		util.ScreenShake( Attachment.Pos, 1, 10, 1, 350, true, nil )

		self:ResetSequence("fire")

		if not IsValid( self.SNDTurret ) then return end
		self.SNDTurret:PlayOnce( 100 + math.cos( CurTime() + ent:EntIndex() * 1337 ) * 1 + math.Rand(-1,1), 1 )

		ent:TakeAmmo( 1 )
	end
	m242.OnThink = function( ent, active )
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ply = ent:GetDriver()
		if IsValid( ply ) then
			local SwitchType = ply:lvsKeyDown( "CAR_SWAP_AMMO" )
			if ent._oldSwitchType ~= SwitchType then
				ent._oldSwitchType = SwitchType
	
				if SwitchType then			
					self:SetUseHighExplosive( not self:GetUseHighExplosive() )
					ent:SetHeat( 1 )
					ent:SetOverheated( true )
					if not IsValid( base.SNDRld ) then return end
					base.SNDRld:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
				end
			end
		end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local AimRate = 70
		if self:GetTurretDestroyed() then
			AimRate = AimRate*0.25
		end

		local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, AimRate*FrameTime() ), -10, 35 )
		local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, AimRate*FrameTime() )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		base:SetPoseParameter("yaw", Yaw )
		base:SetPoseParameter("pitch", Pitch )
	end
	m242.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairCenter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_m242_ap" )
				local zoom_mat2 = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_m242_he" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
				if not self:GetTurretDestroyed() then
					if self:GetEngineActive() then
						if self:GetFLIR() then
							local noise_mat = MarnalWS.Material( "marnal/vehicules/ws/shared/m_noise" )
							surface.SetDrawColor( 255, 255, 255, 255 )
							surface.SetMaterial( MarnalPackChemins.Material(noise_mat) ) 
							surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
						end
					end	
				end
				if self:GetTurretDestroyed() then
					surface.SetDrawColor( 55, 55, 55, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
				surface.SetDrawColor( 255, 255, 255, 255 )
				if self:GetUseHighExplosive() then
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat2) ) 
				else
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				end
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

				trtab.start = Attachment.Pos
				trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 0, 255, 0, 255 )
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.25) )
				surface.SetFont("sw_digital")
				surface.DrawText( "DISTANCE: "..range )

				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetFLIR() and self:GetEngineActive() and not self:GetTurretDestroyed() then		
							MarnalWS.StartXRay(self, XRayFX)
						else
							MarnalWS.StopXRay()
						end
					else
						MarnalWS.StopXRay()
					end
				end
			else
				MarnalWS.StopXRay()
			end
		else
			MarnalWS.StopXRay()
		end

		local ID = self:LookupAttachment( "turret" )
		local Turret = self:GetAttachment( ID )
		if not Turret then MarnalWS.StopXRay() return end
		local X = ScrW()/2
		local Y = ScrH()/2
		local body_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_body" )
		local turret_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_turret" )
		local view_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_view" )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
		surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y )
		surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles( ply:EyeAngles()).y )
	end
	m242.CalcView = function( ent, ply, pos, angles, fov, pod )
		if not pod:GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
				local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
				self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 150,40,90) or 0

				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.curZoom
				return view	
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end
	end
	self:AddWeapon( m242, 2 )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/tank_noturret.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairCenter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_m242_ap" )
				local zoom_mat2 = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_m242_he" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
				if not self:GetTurretDestroyed() then
					if self:GetEngineActive() then
						if self:GetFLIR() then
							local noise_mat = MarnalWS.Material( "marnal/vehicules/ws/shared/m_noise" )
							surface.SetDrawColor( 255, 255, 255, 255 )
							surface.SetMaterial( MarnalPackChemins.Material(noise_mat) ) 
							surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
						end
					end	
				end
				if self:GetTurretDestroyed() then
					surface.SetDrawColor( 55, 55, 55, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
				surface.SetDrawColor( 255, 255, 255, 255 )
				if self:GetUseHighExplosive() then
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat2) ) 
				else
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				end
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

				trtab.start = Attachment.Pos
				trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 0, 255, 0, 255 )
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.25) )
				surface.SetFont("sw_digital")
				surface.DrawText( "DISTANCE: "..range )

				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetFLIR() and self:GetEngineActive() and not self:GetTurretDestroyed() then		
							MarnalWS.StartXRay(self, XRayFX)
						else
							MarnalWS.StopXRay()
						end
					else
						MarnalWS.StopXRay()
					end
				end
			else
				MarnalWS.StopXRay()
			end
		else
			MarnalWS.StopXRay()
		end

		local ID = self:LookupAttachment( "turret" )
		local Turret = self:GetAttachment( ID )
		if not Turret then MarnalWS.StopXRay() return end
		local X = ScrW()/2
		local Y = ScrH()/2
		local body_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_body" )
		local turret_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_turret" )
		local view_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_view" )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
		surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y )
		surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles( ply:EyeAngles()).y )
	end
	weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
		if not pod:GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
				local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
				self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 150,40,90) or 0

				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.curZoom
				return view	
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end
	end
	self:AddWeapon( weapon, 2 )

	local comflir = {}
	comflir.Icon = Material("lvs/weapons/light.png")
	comflir.Ammo = -1
	comflir.Delay = 0
	comflir.HeatRateUp = 0
	comflir.HeatRateDown = 0
	comflir.UseableByAI = false
	comflir.StartAttack = function( ent )
		if self:GetCOMFLIR() then
			self:SetCOMFLIR(false)
			self:EmitSound("sw/misc/switch_off.mp3")
			self:EmitSound("sw/misc/nv_off.wav")
		else
			self:SetCOMFLIR(true)
			self:EmitSound("sw/misc/switch_on.mp3")
			self:EmitSound("sw/misc/nv_on.wav")			
		end
	end
	comflir.OnThink = function( ent, active )
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local AimRate = 80

		
		local YawC = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 50*FrameTime() )

		local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("cam_pitch"), -Angles.p, AimRate*FrameTime() ), -25, 90 )
		local Yaw = math.ApproachAngle( base:GetPoseParameter("cam_yaw"), Angles.y-YawC, AimRate*FrameTime() )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		base:SetPoseParameter("cam_yaw", Yaw )
		base:SetPoseParameter("cam_pitch", Pitch )
	end
	comflir.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "view_com" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairCenter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_bradley_com" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				if not self:GetTurretDestroyed() then
					if self:GetEngineActive() then
						if self:GetCOMFLIR() then
							local noise_mat = MarnalWS.Material( "marnal/vehicules/ws/shared/m_noise" )
							surface.SetDrawColor( 255, 255, 255, 255 )
							surface.SetMaterial( MarnalPackChemins.Material(noise_mat) ) 
							surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
						end
					end	
				end

				trtab.start = Attachment.Pos
				trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 0, 255, 0, 255 )
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.25) )
				surface.SetFont("sw_digital")
				surface.DrawText( "DISTANCE: "..range )

				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetCOMFLIR() then	
							MarnalWS.StartXRay(self, XRayFX)
						else
							MarnalWS.StopXRay()
						end
					else
						MarnalWS.StopXRay()
					end
				end
			else
				MarnalWS.StopXRay()
			end
		else
			MarnalWS.StopXRay()
		end
	end
	comflir.CalcView = function( ent, ply, pos, angles, fov, pod )
		if not pod:GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
				local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
				self.ComZoom = self.ComZoom and math.Clamp(self.ComZoom + (zOut - zIn) * FrameTime() * 150,10,90) or 0

				local ID = self:LookupAttachment( "view_com" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.ComZoom
				return view	
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end
	end
	self:AddWeapon( comflir, 3 )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/tank_noturret.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "view_com" )
		local Attachment = base:GetAttachment( ID )
		if not Attachment then MarnalWS.StopXRay() return end

		local tr = util.TraceLine( {
			start = Attachment.Pos,
			endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
			filter = base:GetCrosshairFilterEnts()
		} )

		local Crosshair = tr.HitPos:ToScreen() 
		base:PaintCrosshairCenter( Crosshair, colCrosshair )
		base:LVSPaintHitMarker( Crosshair )

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_bradley_com" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				if not self:GetTurretDestroyed() then
					if self:GetEngineActive() then
						if self:GetCOMFLIR() then
							local noise_mat = MarnalWS.Material( "marnal/vehicules/ws/shared/m_noise" )
							surface.SetDrawColor( 255, 255, 255, 255 )
							surface.SetMaterial( MarnalPackChemins.Material(noise_mat) ) 
							surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
						end
					end	
				end

				trtab.start = Attachment.Pos
				trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 0, 255, 0, 255 )
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.25) )
				surface.SetFont("sw_digital")
				surface.DrawText( "DISTANCE: "..range )

				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetCOMFLIR() then	
							MarnalWS.StartXRay(self, XRayFX)
						else
							MarnalWS.StopXRay()
						end
					else
						MarnalWS.StopXRay()
					end
				end
			else
				MarnalWS.StopXRay()
			end
		else
			MarnalWS.StopXRay()
		end
	end
	weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
		if not pod:GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
				local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
				self.ComZoom = self.ComZoom and math.Clamp(self.ComZoom + (zOut - zIn) * FrameTime() * 150,10,90) or 0

				local ID = self:LookupAttachment( "view_com" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.ComZoom
				return view	
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end
	end
	self:AddWeapon( weapon, 3 )
end

function ENT:OnRemoved()
	MarnalWS.StopXRay(self)
end

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/222/eng_idle_loop.wav",
		Volume = 0.5,
		Pitch = 45,
		PitchMul = 15,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/222/eng_loop.wav",
		Volume = 1,
		Pitch = 40,
		PitchMul = 50,
		SoundLevel = 75,
		UseDoppler = true,
	},
}
ENT.Lights = {
	{
		Trigger = "main",
		Sprites = {
			{ pos = Vector(85,31.25,40.6), colorA = 150 },
			{ pos = Vector(85,-31.25,40.6), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(85,31.25,40.6), colorA = 150 },
			{ pos = Vector(85,-31.25,40.6), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(85,36,41), colorA = 150 },
			{ pos = Vector(85,-36,41), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(85,36,41), colorA = 150 },
			{ pos = Vector(85,-36,41), colorA = 150 },
		},
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ pos = Vector(41.8,-45.25,41.15), colorG = 150, colorB = 0, colorA = 150 },	
			{ pos = Vector(-81.2,-37.5,43), colorG = 150, colorB = 0, colorA = 150 },	
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ pos = Vector(41.8,45.25,41.15), colorG = 150, colorB = 0, colorA = 150 },	
			{ pos = Vector(-81.2,37.5,43), colorG = 150, colorB = 0, colorA = 150 },	
		},
	},
	{
		Trigger = "brake",
		SubMaterialID = 2,
		Sprites = {
			{ pos = Vector(-81.2,-37.5,40.85), colorG = 0, colorB = 0, colorA = 150 },	
			{ pos = Vector(-81.2,37.5,40.85), colorG = 0, colorB = 0, colorA = 150 },	
			{ pos = Vector(-81.2,-28.65,42), colorG = 0, colorB = 0, colorA = 150 },	
			{ pos = Vector(-81.2,28.65,42), colorG = 0, colorB = 0, colorA = 150 },	
		}
	},
}
ENT.SteerSpeed = 2.7
ENT.SteerReturnSpeed = 7.8
ENT.FastSteerActiveVelocity = 515
ENT.FastSteerAngleClamp = 10
ENT.ThrottleRate = 2.7
ENT.MarnalDrivingCategory = "Véhicule de cavalerie blindé"

