-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_k4386_armed/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local colCrosshair = Color(255,255,255,255)
local trtab = {}
ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] K-4386 BM-30D"

ENT.Category = "Véhicules russes"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/95015c4aa4cd8d3aa343053f.mdl"

ENT.AITEAM = 1

--damage system
ENT.DSArmorIgnoreForce = 500

ENT.MaxVelocity = 1080
ENT.MaxVelocityReverse = 285
ENT.MaxHealth = 1000

ENT.EngineCurve = 0.25
ENT.EngineTorque = 86
ENT.EngineIdleRPM = 1000
ENT.EngineMaxRPM = 2500

ENT.TransGears = 5
ENT.TransGearsReverse = 1

ENT.HornSound = "lvs/horn2.wav"
ENT.HornPos = Vector(123.5,0,56.4)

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

function ENT:OnSetupDataTables()
	self:AddDT( "Bool", "FLIR" )
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Bool", "UseHighExplosive" )
	self:AddDT( "Bool", "TurretDestroyed" )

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
			self:EmitSound("sw/misc/switch_on.mp3")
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

		local AimRate = 50
		if self:GetTurretDestroyed() then
			AimRate = AimRate*0.25
		end

		local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, AimRate*FrameTime() ), -10, 60 )
		local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, AimRate*FrameTime() )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		base:SetPoseParameter("yaw", Yaw )
		self:SetNWFloat("TurretYaw",base:GetPoseParameter("yaw"))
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
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_2a42" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
				if self:GetTurretDestroyed() then
					surface.SetDrawColor( 55, 55, 55, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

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
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.85) )
				surface.SetFont("sw_hud")
				surface.DrawText( "Дистанция: "..range )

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

		local X = ScrW()/2
		local Y = ScrH()/2
		local body_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_body" )
		local turret_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_turret" )
		local view_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_view" )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
		surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:GetNWFloat("TurretYaw") )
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
				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = ply:EyeAngles()
				return view	
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end
	end
	self:AddWeapon( flir, 2 )

	local pkt = {}
	pkt.Icon = Material("marnal/vehicules/mrp/icons/pkt")
	pkt.Ammo = 2000
	pkt.Delay = 0.06
	pkt.HeatRateUp = 0.25
	pkt.HeatRateDown = 0.25
	pkt.Attack = function( ent )
		local ID = self:LookupAttachment( "coax_muzzle" )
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
	pkt.StartAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDTurretMG ) then return end
		base.SNDTurretMG:Play()
	end
	pkt.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDTurretMG ) then return end
		base.SNDTurretMG:Stop()

		if not IsValid( base.SNDTurretMGStop ) then return end
		base.SNDTurretMGStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	end
	pkt.OnThink = function( ent, active )
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local AimRate = 50
		if self:GetTurretDestroyed() then
			AimRate = AimRate*0.25
		end

		local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, AimRate*FrameTime() ), -10, 60 )
		local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, AimRate*FrameTime() )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		base:SetPoseParameter("yaw", Yaw )
		self:SetNWFloat("TurretYaw",base:GetPoseParameter("yaw"))
		base:SetPoseParameter("pitch", Pitch )
	end
	pkt.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "coax_muzzle" )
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
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_2a42" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
				if self:GetTurretDestroyed() then
					surface.SetDrawColor( 55, 55, 55, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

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
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.85) )
				surface.SetFont("sw_hud")
				surface.DrawText( "Дистанция: "..range )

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

		local X = ScrW()/2
		local Y = ScrH()/2
		local body_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_body" )
		local turret_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_turret" )
		local view_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_view" )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
		surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:GetNWFloat("TurretYaw") )
		surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles( ply:EyeAngles()).y )
	end
	pkt.CalcView = function( ent, ply, pos, angles, fov, pod )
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
				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = ply:EyeAngles()
				return view	
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end
	end
	self:AddWeapon( pkt, 2 )

	local cannon = {}
	cannon.Icon = true
	cannon.Ammo = 300
	cannon.Delay = 0.3
	cannon.HeatRateUp = 0.15
	cannon.HeatRateDown = 0.15
	cannon.Attack = function( ent )
		local ID = self:LookupAttachment( "muzzle" )
		local Attachment = self:GetAttachment( ID )

		if not Attachment then return end

		local bullet = {}
		bullet.Src 	= Attachment.Pos
		bullet.Dir 	= Attachment.Ang:Forward()
		bullet.Spread 	= Vector(0.02,0.02,0.02)

		if self:GetUseHighExplosive() then
			bullet.TracerName = "lvs_tracer_yellow"
			bullet.Force	= 150
			bullet.HullSize = 3
			bullet.Damage	= 150
			bullet.SplashDamage = 300
			bullet.SplashDamageRadius = 300
			bullet.SplashDamageType = DMG_BLAST
			bullet.Velocity = 27700
		else
			bullet.TracerName = "lvs_tracer_white"
			bullet.Force	= 8200
			bullet.HullSize 	= 0
			bullet.Damage	= 75
			bullet.Velocity = 27700
		end

		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		if IsValid(self) then
			local ID = self:LookupAttachment( "muzzle" )
			local Attachment = self:GetAttachment( ID )

			local Shell = ents.Create( "lvs_item_shell" )	
			if not IsValid( Shell ) then return end
			
			Shell.LifeTime = 2
			Shell:SetPos( Attachment.Pos + Attachment.Ang:Right()*5 - Attachment.Ang:Forward()*115 )
			Shell:SetAngles( Attachment.Ang+Angle(math.Rand(-2,2),90+math.Rand(-2,2),0) )
			Shell:SetModelScale(0.25)
			Shell:Spawn()
			Shell:Activate()
			Shell:SetOwner( self )
			Shell:SetCollisionGroup(1)
			
			local PhysObj = Shell:GetPhysicsObject()
			
			if not IsValid( PhysObj ) then return end
			
			PhysObj:ApplyForceCenter( Shell:GetRight() * 100 )
			PhysObj:AddVelocity(self:GetPhysicsObject():GetVelocity())				
		end

		MarnalWS.Muzzle(Attachment.Pos,Attachment.Ang,nil)
		util.ScreenShake( Attachment.Pos, 1, 10, 1, 350, true, nil )

		self:ResetSequence("fire")

		local PhysObj = self:GetPhysicsObject()
		if IsValid( PhysObj ) then
			PhysObj:ApplyForceOffset( -Attachment.Ang:Forward() * 5000, Attachment.Pos )
		end

		ent:TakeAmmo( 1 )
	end
	cannon.StartAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDBelt ) then return end
		base.SNDBelt:Play()
		if not IsValid( base ) or not IsValid( base.SNDTurret ) then return end
		base.SNDTurret:Play()
	end
	cannon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) or not IsValid( base.SNDBelt ) then return end
		base.SNDBelt:Stop()
		if not IsValid( base ) or not IsValid( base.SNDTurret ) then return end
		base.SNDTurret:Stop()
		
		if not IsValid( base.SNDTurretStop ) then return end
		base.SNDTurretStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	end
	cannon.OnThink = function( ent, active )
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ply = ent:GetDriver()
		if IsValid( ply ) then
			local SwitchType = ply:lvsKeyDown( "CAR_SWAP_AMMO" )
			if ent._oldSwitchType ~= SwitchType then
				ent._oldSwitchType = SwitchType
	
				if SwitchType then			
					if not self:GetUseHighExplosive() then
						self:SetUseHighExplosive( true )
						ent:SetHeat( 1 )
						ent:SetOverheated( true )

						if not IsValid( base.SNDRld ) then return end
						base.SNDRld:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
					else
						self:SetUseHighExplosive( false )
						ent:SetHeat( 1 )
						ent:SetOverheated( true )
						
						if not IsValid( base.SNDRld ) then return end
						base.SNDRld:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
					end
				end
			end
		end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local AimRate = 50
		if self:GetTurretDestroyed() then
			AimRate = AimRate*0.25
		end

		local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, AimRate*FrameTime() ), -10, 60 )
		local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, AimRate*FrameTime() )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		base:SetPoseParameter("yaw", Yaw )
		self:SetNWFloat("TurretYaw",base:GetPoseParameter("yaw"))
		base:SetPoseParameter("pitch", Pitch )
	end
	cannon.HudPaint = function( ent, X, Y, ply )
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
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_2a42" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
				if self:GetTurretDestroyed() then
					surface.SetDrawColor( 55, 55, 55, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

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
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.85) )
				surface.SetFont("sw_hud")
				surface.DrawText( "Дистанция: "..range )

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

		local X = ScrW()/2
		local Y = ScrH()/2
		local body_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_body" )
		local turret_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_turret" )
		local view_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_view" )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
		surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:GetNWFloat("TurretYaw") )
		surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles( ply:EyeAngles()).y )
	end
	cannon.CalcView = function( ent, ply, pos, angles, fov, pod )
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
				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = ply:EyeAngles()
				return view	
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end
	end
	self:AddWeapon( cannon, 2 )
	
	local smoke = {}
	smoke.Icon = Material("marnal/vehicules/mrp/icons/smoke_launcher")
	smoke.Ammo = 6
	smoke.Delay = 0.5
	smoke.HeatRateUp = 0
	smoke.HeatRateDown = 0
	smoke.Attack = function( ent )
		ent:TakeAmmo( 1 )

		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1

		if ent._MuzzleID > 6 then
			ent._MuzzleID = 1
		end

		local ID = self:LookupAttachment( "smoke_"..ent._MuzzleID )

		local Muzzle = self:GetAttachment( ID )

		if not Muzzle then return end

		local Pos = Muzzle.Pos
		local Dir =  Muzzle.Ang:Forward()

		if not IsValid( self.SNDSmoke1 ) then return end
		self.SNDSmoke1:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Pos )
		grenade:SetAngles( Muzzle.Ang )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Dir * 750 ) 

		if IsValid( grenade.TrailEntity ) then
			grenade.TrailEntity:Remove()
		end
		MarnalWS.Delay(self, 1,function()
			if IsValid(grenade) then
				grenade:Enable()
				grenade:SetNoDraw(true)
				grenade:SetMoveType( MOVETYPE_NONE )
			end
		end)

		ent:TakeAmmo( 1 )

		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1

		if ent._MuzzleID > 6 then
			ent._MuzzleID = 1
		end

		local ID = self:LookupAttachment( "smoke_"..ent._MuzzleID )

		local Muzzle = self:GetAttachment( ID )

		if not Muzzle then return end

		local Pos = Muzzle.Pos
		local Dir =  Muzzle.Ang:Forward()

		if not IsValid( self.SNDSmoke1 ) then return end
		self.SNDSmoke1:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Pos )
		grenade:SetAngles( Muzzle.Ang )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Dir * 750 ) 

		if IsValid( grenade.TrailEntity ) then
			grenade.TrailEntity:Remove()
		end
		MarnalWS.Delay(self, 1,function()
			if IsValid(grenade) then
				grenade:Enable()
				grenade:SetNoDraw(true)
				grenade:SetMoveType( MOVETYPE_NONE )
			end
		end)
	end
	smoke.HudPaint = function( ent, X, Y, ply )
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
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_2a42" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
				if self:GetTurretDestroyed() then
					surface.SetDrawColor( 55, 55, 55, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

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
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.85) )
				surface.SetFont("sw_hud")
				surface.DrawText( "Дистанция: "..range )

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

		local X = ScrW()/2
		local Y = ScrH()/2
		local body_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_body" )
		local turret_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_turret" )
		local view_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_view" )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
		surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:GetNWFloat("TurretYaw") )
		surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles( ply:EyeAngles()).y )
	end
	smoke.OnThink = function( ent, active )
		if not active then return end
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
		Angles:Normalize()

		local AimRate = 50
		if self:GetTurretDestroyed() then
			AimRate = AimRate*0.25
		end

		local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, AimRate*FrameTime() ), -10, 60 )
		local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, AimRate*FrameTime() )

		if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
		base:SetPoseParameter("yaw", Yaw )
		self:SetNWFloat("TurretYaw",base:GetPoseParameter("yaw"))
		base:SetPoseParameter("pitch", Pitch )
	end
	smoke.CalcView = function( ent, ply, pos, angles, fov, pod )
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
				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = ply:EyeAngles()
				return view	
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end
	end
	self:AddWeapon( smoke, 2 )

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
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_2a42" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
				if self:GetTurretDestroyed() then
					surface.SetDrawColor( 55, 55, 55, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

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
				surface.SetTextPos( (ScrW()*0.465), (ScrH()/1.85) )
				surface.SetFont("sw_hud")
				surface.DrawText( "Дистанция: "..range )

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

		local X = ScrW()/2
		local Y = ScrH()/2
		local body_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_body" )
		local turret_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_turret" )
		local view_mat = MarnalWS.Material( "marnal/vehicules/ui/e88a95de/m_traverse_view" )
		surface.SetDrawColor( 255, 255, 255, 255 )
		surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
		surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
		surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:GetNWFloat("TurretYaw") )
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
				local ID = self:LookupAttachment( "view" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = ply:EyeAngles()
				return view	
			end
		else
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end
	end
	self:AddWeapon( weapon, 2)
end

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/222/eng_idle_loop.wav",
		Volume = 0.5,
		Pitch = 65,
		PitchMul = 25,
		SoundLevel = 75,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/222/eng_loop.wav",
		Volume = 1,
		Pitch = 50,
		PitchMul = 100,
		SoundLevel = 75,
		UseDoppler = true,
	},
}

ENT.Lights = {
	{
		Trigger = "main",
		Sprites = {
			{ pos = Vector(114.9,37.6,59.25), colorA = 150 },
			{ pos = Vector(114.9,-37.6,59.25), colorA = 150 },

		},
		ProjectedTextures = {
			{ pos = Vector(114.9,37.6,59.25), colorA = 150 },
			{ pos = Vector(114.9,-37.6,59.25), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(119.2,30,58.5), colorA = 150 },
			{ pos = Vector(119.2,-30,58.5), colorA = 150 },
			{ pos = Vector(121.1,34.33,40.5), colorA = 150 },
			{ pos = Vector(121.1,-34.33,40.5), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(119.2,30,58.5), colorA = 150 },
			{ pos = Vector(119.2,-30,58.5), colorA = 150 },
			{ pos = Vector(121.1,34.33,40.5), colorA = 150 },
			{ pos = Vector(121.1,-34.33,40.5), colorA = 150 },
		},
	},
	{
		Trigger = "main+high",
		Sprites = {
			{ pos = Vector(121.1,34.33,40.5), colorA = 150 },
			{ pos = Vector(121.1,-34.33,40.5), colorA = 150 },
			{ pos = Vector(114.9,37.6,59.25), colorA = 150 },
			{ pos = Vector(114.9,-37.6,59.25), colorA = 150 },
			{ pos = Vector(119.2,30,58.5), colorA = 150 },
			{ pos = Vector(119.2,-30,58.5), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(121.1,34.33,40.5), colorA = 150 },
			{ pos = Vector(121.1,-34.33,40.5), colorA = 150 },
			{ pos = Vector(114.9,37.6,59.25), colorA = 150 },
			{ pos = Vector(114.9,-37.6,59.25), colorA = 150 },
			{ pos = Vector(119.2,30,58.5), colorA = 150 },
			{ pos = Vector(119.2,-30,58.5), colorA = 150 },
		},
	},
}
function ENT:OnRemoved()
	MarnalWS.StopXRay(self)
end
ENT.SteerSpeed = 3.0
ENT.SteerReturnSpeed = 8.1
ENT.FastSteerActiveVelocity = 540
ENT.FastSteerAngleClamp = 11
ENT.ThrottleRate = 3.05
ENT.MarnalDrivingCategory = "Véhicule léger blindé"

