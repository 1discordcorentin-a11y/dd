-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_jaguar/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local colCrosshair = Color(255,255,255,255)
local trtab = {}
ENT.VehicleCategory = "VÃ©hicules franÃ§ais"
ENT.VehicleSubCategory = "VÃ©hicules"
ENT.SubCategory = "VÃ©hicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] EBRC Jaguar"

ENT.Category = "VÃ©hicules franÃ§ais"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/c355fe9ac1e3efdfed63bcc4.mdl"

ENT.MaxHealthEngine = 350
ENT.MaxHealthFuelTank = 250
ENT.DSArmorIgnoreForce = 1500
ENT.ProjectileVelocityArmorPiercing = 30000
ENT.ProjectileVelocityHighExplosive = 24000

ENT.AITEAM = 2

ENT.MaxVelocity = 1080
ENT.MaxVelocityReverse = 285
ENT.MaxHealth = 1500

ENT.EngineCurve = 0.35
ENT.EngineTorque = 250
ENT.EngineIdleRPM = 1500
ENT.EngineMaxRPM = 3000

ENT.TransGears = 6
ENT.TransGearsReverse = 3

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
	self:AddDT( "Bool", "FLIR" )
	self:AddDT( "Bool", "Launcher" )
	self:AddDT( "Bool", "COMFLIR" )
	self:AddDT( "Bool", "UseHighExplosive" )
	self:AddDT( "Bool", "TurretDestroyed" )

	self:AddDT( "Entity", "ClosestEnt" )
	self:AddDT( "Float", "ClosestDist" )
	self:AddDT( "Bool", "IsLocked" )
	self:AddDT( "Int", "LockTimer" )
	self:AddDT( "Int", "SeekerAngle" )
	self:AddDT( "Int", "SeekerDist" )

end
function ENT:GunnerInRange( Dir )
	return self:AngleBetweenNormal( self:GetForward(), Dir ) < 30
end
function ENT:InitWeapons()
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
	flir.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
			
			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )

			base:LVSPaintHitMarker( MuzzlePos2D )
		end

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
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
	end
	self:AddWeapon( flir, 2 )

	local cannon = {}
	cannon.Icon = true
	cannon.Clip = 80
	cannon.Ammo = 320
	cannon.Delay = 0.3
	cannon.ReloadSpeed = 7
	cannon.OnReload = function( ent )
		local base = ent:GetVehicle()
		base.SNDRld:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	end
	cannon.Attack = function( ent )
		local ID = self:LookupAttachment( "muzzle" )
		local Attachment = self:GetAttachment( ID )

		if not Attachment then return end

		local bullet = {}
		bullet.Src 	= Attachment.Pos
		bullet.Dir 	= Attachment.Ang:Forward()
		bullet.Spread = Vector(0.01,0.01,0.01)
		bullet.EnableBallistics = true

		if self:GetUseHighExplosive() then
			bullet.TracerName = "lvs_tracer_yellow"	
			bullet.Force = 9000
			bullet.Damage = 225
			bullet.HullSize = 3
			bullet.SplashDamage = 125
			bullet.SplashDamageRadius = 300
			bullet.Velocity = 24000
		else
			bullet.TracerName = "lvs_tracer_white"	
			bullet.Force = 14000
			bullet.Damage = 200
			bullet.HullSize = 1
			bullet.Velocity = 30000
		end
		
		bullet.Attacker = ent:GetDriver()
		ent:LVSFireBullet( bullet )

		if not IsValid( self.SNDTurret ) then return end
		self.SNDTurret:PlayOnce( 75 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		self:ResetSequence("fire")
		local PhysObj = self:GetPhysicsObject()
		if IsValid( PhysObj ) then
			PhysObj:ApplyForceOffset( -Attachment.Ang:Forward() * 15000, Attachment.Pos )
		end

		MarnalWS.Muzzle(Attachment.Pos,Attachment.Ang,nil)
		util.ScreenShake( Attachment.Pos, 1, 10, 1, 350, true, nil )

		ent:TakeAmmo( 1 )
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
						base:TurretUpdateBallistics( base.ProjectileVelocityHighExplosive, "muzzle" )

						if not IsValid( base.SNDRld ) then return end
						base.SNDRld:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
					else
						self:SetUseHighExplosive( false )
						ent:SetHeat( 1 )
						ent:SetOverheated( true )
						base:TurretUpdateBallistics( base.ProjectileVelocityArmorPiercing, "muzzle" )
						
						if not IsValid( base.SNDRld ) then return end
						base.SNDRld:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
					end
				end
			end
		end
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
	end
	cannon.OnSelect = function( ent )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		if base:GetUseHighExplosive() then
			base:TurretUpdateBallistics( base.ProjectileVelocityHighExplosive, "muzzle" )
		else
			base:TurretUpdateBallistics( base.ProjectileVelocityArmorPiercing, "muzzle" )
		end
	end
	self:AddWeapon( cannon, 2 )

	local smoke = {}
	smoke.Icon = Material("marnal/vehicules/mrp/icons/smoke_launcher")
	smoke.Ammo = 8
	smoke.Delay = 0.5
	smoke.HeatRateUp = 0
	smoke.HeatRateDown = 1
	smoke.Attack = function( ent )
		ent:TakeAmmo( 1 )

		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1

		if ent._MuzzleID > 2 then
			ent._MuzzleID = 1
		end

		local ID = self:LookupAttachment( "smoke_"..ent._MuzzleID )

		local Muzzle = self:GetAttachment( ID )

		if not Muzzle then return end

		local Pos = Muzzle.Pos
		local Dir =  Muzzle.Ang:Forward()
		local Dir2 =  Muzzle.Ang:Up()

		if not IsValid( self.SNDSmoke1 ) then return end
		self.SNDSmoke1:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Pos )
		grenade:SetAngles( Muzzle.Ang )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Dir * 750 ) 
		grenade:GetPhysicsObject():AddVelocity( Dir2 * 375 ) 
		grenade:GetPhysicsObject():AddVelocity(self:GetPhysicsObject():GetVelocity())
		grenade:SetCollisionGroup(20)

		if IsValid( grenade.TrailEntity ) then
			grenade.TrailEntity:Remove()
		end
		MarnalWS.Delay(self, 0.75,function()
			if IsValid(grenade) then
				grenade:Enable()
				grenade:SetNoDraw(true)
				grenade:SetMoveType( MOVETYPE_NONE )
			end
		end)

		ent:TakeAmmo( 1 )

		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1

		if ent._MuzzleID > 2 then
			ent._MuzzleID = 1
		end

		local ID = self:LookupAttachment( "smoke_"..ent._MuzzleID )

		local Muzzle = self:GetAttachment( ID )

		if not Muzzle then return end

		local Pos = Muzzle.Pos
		local Dir =  Muzzle.Ang:Forward()
		local Dir2 =  Muzzle.Ang:Right()

		if not IsValid( self.SNDSmoke2 ) then return end
		self.SNDSmoke2:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

		local grenade = ents.Create( "lvs_item_smoke" )
		if not IsValid( grenade ) then return end
		grenade:SetPos( Pos )
		grenade:SetAngles( Muzzle.Ang )
		grenade:Spawn()
		grenade:Activate()
		grenade:GetPhysicsObject():SetVelocity( Dir * 750 ) 
		grenade:GetPhysicsObject():AddVelocity( Dir2 * 375 ) 
		grenade:GetPhysicsObject():AddVelocity(self:GetPhysicsObject():GetVelocity())
		grenade:SetCollisionGroup(20)

		if IsValid( grenade.TrailEntity ) then
			grenade.TrailEntity:Remove()
		end
		MarnalWS.Delay(self, 0.75,function()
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

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
			
			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )

			base:LVSPaintHitMarker( MuzzlePos2D )
		end

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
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
	end
	self:AddWeapon( smoke, 2 )

	local weapon = {}
	weapon.Icon = Material("lvs/weapons/tank_noturret.png")
	weapon.Ammo = -1
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
			
			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )

			base:LVSPaintHitMarker( MuzzlePos2D )
		end

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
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
	end
	weapon.OnSelect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		if base.SetTurretEnabled then
			base:SetTurretEnabled( false )
		end
		base:TurretUpdateBallistics( base.ProjectileVelocityATGM, "muzzle_1" )
	end
	weapon.OnDeselect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		if base.SetTurretEnabled then
			base:SetTurretEnabled( true )
		end
	end
	self:AddWeapon( weapon, 2 )

	local comflir = {}
	comflir.Icon = Material("marnal_mrp/vehicles/icons/flir.png")
	comflir.Ammo = -1
	comflir.Delay = 0
	comflir.HeatRateUp = 0
	comflir.HeatRateDown = 1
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

		local base = ent:GetVehicle()

		local Launcher = math.Clamp( math.ApproachAngle( base:GetPoseParameter("fold"), (base:GetLauncher() and 1 or 0), FrameTime()*1 ), 0, 1 )
		base:SetPoseParameter("fold",Launcher )

		if not IsValid( base ) then return end

		local pod = base:GetCommanderSeat()

		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end

		local Ang = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,base:GetTurretYaw(),0)
		Ang:Normalize()
		
		base:SetPoseParameter("com_yaw", Ang.y )
		base:SetPoseParameter("com_pitch", -Ang.p )
	end
	comflir.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_mg" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
			
			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )

			base:LVSPaintHitMarker( MuzzlePos2D )
		end

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_rws" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				
				trtab.start = Muzzle.Pos
				trtab.endpos = (Muzzle.Pos + Muzzle.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 255, 0, 0, 255 )
				surface.SetTextPos( (ScrW()*0.340), (ScrH()/1.68) )
				surface.SetFont("sw_digital")
				surface.DrawText( "DISTANCE: "..range )

				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetCOMFLIR() and self:GetEngineActive() and not self:GetTurretDestroyed() then		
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
				self.curZoomCom = self.curZoomCom and math.Clamp(self.curZoomCom + (zOut - zIn) * FrameTime() * 150,10,90) or 0

				local ID = self:LookupAttachment( "view_com" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.curZoomCom
				return view
			else
				local ID = self:LookupAttachment( "view_com" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				return view
			end
		else
			return self:LVSCalcView( ply, pos, angles, fov, pod )
		end
	end
	self:AddWeapon( comflir, 3 )

	local m240 = {}
	m240.Icon = Material("marnal/vehicules/mrp/icons/m240")
	m240.Ammo = 1000
	m240.Delay = 0.05
	m240.HeatRateUp = 0.15
	m240.HeatRateDown = 0.15
	m240.Attack = function( ent )
		local ID = self:LookupAttachment( "muzzle_mg" )
		local Attachment = self:GetAttachment( ID )

		if not Attachment then return end

		local bullet = {}
		bullet.Src 	= Attachment.Pos
		bullet.Dir 	= Attachment.Ang:Forward()
		bullet.Spread 	= Vector(0.005,0.005,0.005)
		bullet.TracerName = "lvs_tracer_yellow"
		bullet.Force	= 1300
		bullet.HullSize = 0
		bullet.Damage	= 35
		bullet.Velocity = 17600
		bullet.EnableBallistics = true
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

		if not IsValid( base ) or not IsValid( base.SNDTurretMGstop ) then return end
		base.SNDTurretMGstop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
	end
	m240.OnThink = function( ent, active )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local pod = base:GetCommanderSeat()

		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end

		local Ang = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,base:GetTurretYaw(),0)
		Ang:Normalize()
		
		base:SetPoseParameter("com_yaw", Ang.y )
		base:SetPoseParameter("com_pitch", -Ang.p )
	end
	m240.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_mg" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
			
			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )

			base:LVSPaintHitMarker( MuzzlePos2D )
		end

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_rws" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				
				trtab.start = Muzzle.Pos
				trtab.endpos = (Muzzle.Pos + Muzzle.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 255, 0, 0, 255 )
				surface.SetTextPos( (ScrW()*0.340), (ScrH()/1.68) )
				surface.SetFont("sw_digital")
				surface.DrawText( "DISTANCE: "..range )

				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						if self:GetCOMFLIR() and self:GetEngineActive() and not self:GetTurretDestroyed() then		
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
	m240.CalcView = function( ent, ply, pos, angles, fov, pod )
		if not pod:GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
				local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
				self.curZoomCom = self.curZoomCom and math.Clamp(self.curZoomCom + (zOut - zIn) * FrameTime() * 150,10,90) or 0

				local ID = self:LookupAttachment( "view_com" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.curZoomCom
				return view
			else
				local ID = self:LookupAttachment( "view_com" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				return view
			end
		else
			return self:LVSCalcView( ply, pos, angles, fov, pod )
		end
	end
	self:AddWeapon( m240, 3 )

	local akeron = {}
	akeron.Icon = Material("marnal/vehicules/mrp/icons/bgm71")
	akeron.Ammo = 6
	akeron.Delay = 5
	akeron.HeatRateUp = 0
	akeron.HeatRateDown = 1
	akeron.OnOverheat = function( ent )
		local base = ent:GetVehicle()
		base.SNDATGMRld:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		MarnalWS.Delay(self, 10,function()
			if IsValid(self) then
				self:SetNWBool("LastMis",false)
				ent:SetOverheated( false )
				ent:SetHeat( 0 )
				base.SNDATGMRldEnd:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
			end
		end)
	end
	akeron.Attack = function( ent )
		if self:GetIsLocked() and IsValid(self:GetClosestEnt()) then		
			self._MuzzleID = self._MuzzleID and self._MuzzleID + 1 or 1
			if self._MuzzleID > 2 then
				self._MuzzleID = 1
			end
			if self._MuzzleID == 2 then
				self:SetNWBool("LastMis",true)
			end
			local ID = self:LookupAttachment( "missile_"..self._MuzzleID )
			local Muzzle = self:GetAttachment( ID )
			if not Muzzle then return end
				
			local projectile = MarnalWS.Launch(self, ent, {
				kind = "missile",
				pos = Muzzle.Pos,
				ang = Muzzle.Ang,
				damage = 300,
				radius = 70,
				speed = 1005,
				target = self:GetClosestEnt(),
			})
			if IsValid(projectile) == false then return end
			self:SetIsLocked(false)
			if self.TrackSND then
				self.TrackSND:Stop()
			end
			if self.LockSND then
				self.LockSND:Stop()
			end

			if not IsValid( self.SNDTurretMis ) then return end
			self.SNDTurretMis:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

			MarnalWS.Muzzle(Muzzle.Pos,Muzzle.Ang,self)
			ent:TakeAmmo( 1 )	
		end
	end
	akeron.OnSelect = function( ent )
		local base = ent:GetVehicle()
		base:SetLauncher(true)
	end
	akeron.OnDeselect = function( ent, old, new )
		local base = ent:GetVehicle()
		base:SetLauncher(false)
	end
	akeron.OnThink = function( ent, active )
		if IsValid(ent) then
			if self:GetNWBool("LastMis") == true then
				ent:SetHeat( 1 )
				ent:SetOverheated( true )
			end
		end

		if not active then 
			self:SetIsLocked(false)
			if self.TrackSND then
				self.TrackSND:Stop()
			end
			if self.LockSND then
				self.LockSND:Stop()
			end
			return
		end

		self:Seeker()

		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local pod = base:GetCommanderSeat()

		if not base:GetAI() and (not IsValid( pod ) or not IsValid( pod:GetDriver() )) then return end

		local Ang = base:WorldToLocalAngles( ent:GetAimVector():Angle() ) - Angle(0,base:GetTurretYaw(),0)
		Ang:Normalize()
		
		base:SetPoseParameter("com_yaw", Ang.y )
		base:SetPoseParameter("com_pitch", -Ang.p )
	end
	akeron.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()

		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_mg" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
			
			base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )

			base:LVSPaintHitMarker( MuzzlePos2D )
		end

		if not ent:GetDriverSeat():GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_rws" )
				local X = ScrW() * 0.5
				local Y = ScrH() * 0.5
				surface.SetDrawColor( 255, 255, 255, 255 )
				surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
				surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				
				trtab.start = Muzzle.Pos
				trtab.endpos = (Muzzle.Pos + Muzzle.Ang:Forward() * 900000)
				trtab.filter = self
				local tr = util.TraceLine(trtab)
				local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
				if tr.HitSky then
					range = "-"
				else
					range = range.."m"
				end
				surface.SetTextColor( 255, 0, 0, 255 )
				surface.SetTextPos( (ScrW()*0.340), (ScrH()/1.68) )
				surface.SetFont("sw_digital")
				surface.DrawText( "DISTANCE: "..range )

				if IsValid(ent:GetDriverSeat():GetDriver()) then
					if not ent:GetDriverSeat():GetThirdPersonMode() then	
						surface.SetDrawColor( 255, 255, 255, 255 )
						-- Box
						surface.DrawLine( ScrW()/2.57, ScrH()/2.45, ScrW()/1.62, ScrH()/2.45 ) --Top Line
						surface.DrawLine( ScrW()/2.57, ScrH()/1.6875, ScrW()/1.62, ScrH()/1.6875 ) -- Bottom Line
						surface.DrawLine( ScrW()/2.57, ScrH()/1.6875, ScrW()/2.57, ScrH()/2.45 ) -- Left Line
						surface.DrawLine( ScrW()/1.62, ScrH()/1.6875, ScrW()/1.62, ScrH()/2.45 ) -- Right Line

						if IsValid(self:GetClosestEnt()) then
							local pos = ( self:GetClosestEnt():LocalToWorld(self:GetClosestEnt():OBBCenter()) ):ToScreen()
							surface.DrawLine( 0, pos.y, ScrW(), pos.y ) 
							surface.DrawLine( pos.x, 0, pos.x, ScrH() ) 
							
							local pos = ( self:GetClosestEnt():LocalToWorld(self:GetClosestEnt():OBBCenter()) ):ToScreen()
							local tly = ScrH()/250
							local tly2 = ScrH()/200
							local tlx = ScrW()/153.6
							local tlx2 = ScrW()/307.2
							surface.SetDrawColor( 255, 255, 255, 255 )
							-- Top left
							surface.DrawLine( pos.x-tlx, (pos.y-tly2)-tly, pos.x-tlx2, (pos.y-tly2)-tly ) -- horizontal line
							surface.DrawLine( pos.x-tlx, (pos.y-tly2)-tly, pos.x-tlx, (pos.y-tly2)+tly ) -- vertical line	
							-- Bottom right
							surface.DrawLine( pos.x+tlx, (pos.y+tly2)+tly, pos.x+tlx2, (pos.y+tly2)+tly ) -- horizontal line
							surface.DrawLine( pos.x+tlx, (pos.y+tly2)+tly, pos.x+tlx, (pos.y+tly2)-tly ) -- vertical line
							-- Bottom left
							surface.DrawLine( pos.x-tlx, (pos.y+tly2)+tly, pos.x-tlx2, (pos.y+tly2)+tly ) -- horizontal line
							surface.DrawLine( pos.x-tlx, (pos.y+tly2)+tly, pos.x-tlx, (pos.y+tly2)-tly ) -- vertical line
							-- Top Right
							surface.DrawLine( pos.x+tlx, (pos.y-tly2)-tly, pos.x+tlx2, (pos.y-tly2)-tly ) -- horizontal line
							surface.DrawLine( pos.x+tlx, (pos.y-tly2)-tly, pos.x+tlx, (pos.y-tly2)+tly ) -- vertical line
						end

						if self:GetCOMFLIR() and self:GetEngineActive() and not self:GetTurretDestroyed() then		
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
	akeron.CalcView = function( ent, ply, pos, angles, fov, pod )
		if not pod:GetThirdPersonMode() then
			if ply:lvsKeyDown("ZOOM") then
				local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
				local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
				self.curZoomCom = self.curZoomCom and math.Clamp(self.curZoomCom + (zOut - zIn) * FrameTime() * 150,10,90) or 0

				local ID = self:LookupAttachment( "view_com" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				view.angles = Attachment.Ang
				view.fov = self.curZoomCom
				return view
			else
				local ID = self:LookupAttachment( "view_com" )
				local Attachment = self:GetAttachment( ID )
				if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
				local view = {}
				view.origin = Attachment.Pos
				return view
			end
		else
			return self:LVSCalcView( ply, pos, angles, fov, pod )
		end
	end
	self:AddWeapon( akeron, 3 )
end
function ENT:OnRemoved()
	MarnalWS.StopXRay(self)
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
			{ pos = Vector(116,44.4,61), colorA = 150 },
			{ pos = Vector(116,-44.4,61), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(116,44.4,61), colorA = 150 },
			{ pos = Vector(116,-44.4,61), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(111.7,51.8,62), colorA = 150 },
			{ pos = Vector(111.7,-51.8,62), colorA = 150 },
			{ pos = Vector(116,44.4,61), colorA = 150 },
			{ pos = Vector(116,-44.4,61), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(111.7,51.8,62), colorA = 150 },
			{ pos = Vector(111.7,-51.8,62), colorA = 150 },
			{ pos = Vector(116,44.4,61), colorA = 150 },
			{ pos = Vector(116,-44.4,61), colorA = 150 },
		},
	},
	{
		Trigger = "brake",
		SubMaterialID = 2,
		Sprites = {
			{ pos = Vector(-140,-40.7,55), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-140,40.7,55), colorG = 0, colorB = 0, colorA = 150 },
		}
	},
}
ENT.SteerSpeed = 2.7
ENT.SteerReturnSpeed = 7.8
ENT.FastSteerActiveVelocity = 515
ENT.FastSteerAngleClamp = 10
ENT.ThrottleRate = 2.7
ENT.MarnalDrivingCategory = "VÃ©hicule de cavalerie blindÃ©"

-- Jaguar parity, 29 November 2026.
ENT.MarnalParityKind = "jaguar"
include("marnal_vehicle_parity/sh_jaguar.lua")

