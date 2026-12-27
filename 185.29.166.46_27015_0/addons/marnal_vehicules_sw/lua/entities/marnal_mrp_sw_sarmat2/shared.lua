-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_sarmat2/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local colCrosshair = Color(255,255,255,255)
ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] Sarmat 2"

ENT.Category = "Véhicules russes"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/231036d8f43df64c5714a8cb.mdl"

ENT.AITEAM = 1

ENT.MaxVelocity = 1280
ENT.MaxVelocityReverse = 345
ENT.MaxHealth = 1000

ENT.EngineCurve = 0.25
ENT.EngineTorque = 70
ENT.EngineIdleRPM = 1000
ENT.EngineMaxRPM = 2500

ENT.TransGears = 5
ENT.TransGearsReverse = 1

ENT.Loadouts = 5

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
	self:AddDT( "Int", "Loadout" , { KeyName = "loadout",	Edit = { type = "Int",	order = 3, min = 1, max = self.Loadouts, category = "Weapons"} } )
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Bool", "Hatch" )
	self:AddDT( "Bool", "FLIR" )
end

function ENT:InitWeapons()
	local loadout = self:GetNWInt("Loadout")

	if loadout == 1 then
		local weapon = {}
		weapon.Icon = Material("lvs/weapons/tank_noturret.png")
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( weapon, 3)

		local weapon = {}
		weapon.Icon = Material("marnal_mrp/vehicles/icons/binocular.png")
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 110*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 110*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		weapon.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_binoculars_russian" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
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
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
					local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
					self.curZoomCom = self.curZoomCom and math.Clamp(self.curZoomCom + (zOut - zIn) * FrameTime() * 150,10,90) or 0
	
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = self.curZoomCom
					view.drawviewer = true
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = 90
					view.drawviewer = true
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, angles, fov, pod )
			end
		end
		weapon.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( weapon, 3 )
	elseif loadout == 2 then
		local weapon = {}
		weapon.Icon = Material("lvs/weapons/tank_noturret.png")
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local ID = self:LookupAttachment( "view_gshg" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos
					view.angles = Attachment.Ang
					view.fov = 60
					view.drawviewer = true
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = 90
					view.drawviewer = true
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, angles, fov, pod )
			end
		end
		weapon.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( weapon, 3)

		local gshg = {}
		gshg.Icon = Material("lvs/weapons/mg.png")
		gshg.Ammo = 1000
		gshg.Delay = 0.01
		gshg.HeatRateUp = 0.25
		gshg.HeatRateDown = 0.25
		gshg.Attack = function( ent )
			local ID = self:LookupAttachment( "muzzle_gshg" )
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
			self:ResetSequence("fire")
			local PhysObj = self:GetPhysicsObject()
			if IsValid( PhysObj ) then
				PhysObj:ApplyForceOffset( -Attachment.Ang:Forward() * 500, Attachment.Pos )
			end
	
			ent:TakeAmmo( 1 )
		end
		gshg.StartAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDTurretGShG ) then return end
			base.SNDTurretGShG:Play()
		end
		gshg.FinishAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDTurretGShG ) then return end
			base.SNDTurretGShG:Stop()
			
			if not IsValid( base.SNDTurretGShGStop ) then return end
			base.SNDTurretGShGStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		end
		gshg.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 110*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 110*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		gshg.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = base:LookupAttachment( "muzzle_gshg" )
			local Attachment = base:GetAttachment( ID )
			if not Attachment then MarnalWS.StopXRay() return end
	
			local tr = util.TraceLine( {
				start = Attachment.Pos,
				endpos = Attachment.Pos + Attachment.Ang:Forward() * 500000,
				filter = base:GetCrosshairFilterEnts()
			} )
	
			local Crosshair = tr.HitPos:ToScreen()
			if not self:GetGunnerSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					base:PaintCrosshairCenter( Crosshair, Color(255,0,0,255) )	
					base:PaintCrosshairOuter( Crosshair, Color(255,0,0,255) )					
				else					
					base:PaintCrosshairCenter( Crosshair, colCrosshair )
				end
			else				
				base:PaintCrosshairCenter( Crosshair, colCrosshair )
			end
			base:LVSPaintHitMarker( Crosshair )
	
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
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		gshg.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local ID = self:LookupAttachment( "view_gshg" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos
					view.angles = Attachment.Ang
					view.fov = 60
					view.drawviewer = true
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = 90
					view.drawviewer = true
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, angles, fov, pod )
			end
		end
		gshg.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( gshg, 3 )

		local weapon = {}
		weapon.Icon = Material("marnal_mrp/vehicles/icons/binocular.png")
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()

			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 110*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 110*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		weapon.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_binoculars_russian" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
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
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
					local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
					self.curZoomCom = self.curZoomCom and math.Clamp(self.curZoomCom + (zOut - zIn) * FrameTime() * 150,10,90) or 0
	
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = self.curZoomCom
					view.drawviewer = true
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = 90
					view.drawviewer = true
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, angles, fov, pod )
			end
		end
		weapon.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( weapon, 3 )
	elseif loadout == 3 then
		local weapon = {}
		weapon.Icon = Material("lvs/weapons/tank_noturret.png")
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( weapon, 3)

		local kord = {}
		kord.Icon = Material("marnal/vehicules/mrp/icons/kord")
		kord.Ammo = 150
		kord.Delay = 0.1
		kord.HeatRateUp = 0.1
		kord.HeatRateDown = 0.1
		kord.Attack = function( ent )
			local ID = self:LookupAttachment( "muzzle_kord" )
			local Attachment = self:GetAttachment( ID )
	
			if not Attachment then return end
	
			local bullet = {}
			bullet.Src 	= Attachment.Pos
			bullet.Dir 	= Attachment.Ang:Forward()
			bullet.Spread 	= Vector(0.015,0.015,0.015)
			bullet.TracerName = "lvs_tracer_yellow"
			bullet.Force	= 3400
			bullet.HullSize = 15
			bullet.Damage	= 60
			bullet.Velocity = 40000
			bullet.Attacker 	= ent:GetDriver()
			ent:LVSFireBullet( bullet )
	
			MarnalWS.Muzzle(Attachment.Pos,Attachment.Ang,nil)
			local PhysObj = self:GetPhysicsObject()
			if IsValid( PhysObj ) then
				PhysObj:ApplyForceOffset( -Attachment.Ang:Forward() * 2500, Attachment.Pos )
			end
	
			ent:TakeAmmo( 1 )
		end
		kord.StartAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDTurretKord ) then return end
			base.SNDTurretKord:Play()
		end
		kord.FinishAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDTurretKord ) then return end
			base.SNDTurretKord:Stop()
			
			if not IsValid( base.SNDTurretKordStop ) then return end
			base.SNDTurretKordStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		end
		kord.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 110*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 110*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		kord.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = base:LookupAttachment( "muzzle_kord" )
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
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		kord.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local ID = self:LookupAttachment( "view_kord" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos
					view.angles = Attachment.Ang
					view.fov = 60
					view.drawviewer = true
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = 90
					view.drawviewer = true
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, angles, fov, pod )
			end
		end
		kord.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( kord, 3 )

		local weapon = {}
		weapon.Icon = Material("marnal_mrp/vehicles/icons/binocular.png")
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 110*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 110*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		weapon.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_binoculars_russian" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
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
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
					local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
					self.curZoomCom = self.curZoomCom and math.Clamp(self.curZoomCom + (zOut - zIn) * FrameTime() * 150,10,90) or 0
	
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = self.curZoomCom
					view.drawviewer = true
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = 90
					view.drawviewer = true
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, angles, fov, pod )
			end
		end
		weapon.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( weapon, 3 )
	elseif loadout == 4 then
		local weapon = {}
		weapon.Icon = Material("lvs/weapons/tank_noturret.png")
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( weapon, 3)

		local ags = {}
		ags.Icon = Material("marnal/vehicules/mrp/icons/vog30")
		ags.Ammo = 100
		ags.Delay = 0.135
		ags.HeatRateUp = 0.3
		ags.HeatRateDown = 0.3
		ags.Attack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
			local ID = base:LookupAttachment( "muzzle_ags" )
			local Muzzle = base:GetAttachment( ID )
			if not Muzzle then return end
			if not IsValid( ent ) then return end
	
			local pos = Muzzle.Pos 
			local ang = Muzzle.Ang:Forward()
			
			MarnalWS.FireShell(self, ent, {
				kind = "shell",
				pos = pos,
				ang = Muzzle.Ang+Angle(math.Rand(-1,1),math.Rand(-1,1),math.Rand(-1,1)),
				damage = 750,
				radius = 400,
				speed = 3000,
			})
			self.SNDTurretAgs:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

			MarnalWS.Muzzle(Muzzle.Pos,Muzzle.Ang,nil)
			local PhysObj = self:GetPhysicsObject()
			if IsValid( PhysObj ) then
				PhysObj:ApplyForceOffset( -Muzzle.Ang:Forward() * 10000, Muzzle.Pos )
			end

			ent:TakeAmmo( 1 )
		end
		ags.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 110*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 110*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		ags.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = base:LookupAttachment( "muzzle_ags" )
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
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/sights/10dbb092/m_10" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
					if self:GetHP() < (self:GetMaxHP()/2) then
						surface.SetDrawColor( 55, 55, 55, 255 )
						surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
						surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
					end		
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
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
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		ags.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local ID = self:LookupAttachment( "view_ags" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos-Attachment.Ang:Right()*3.75+Attachment.Ang:Up()*4+Attachment.Ang:Forward()*15
					view.angles = Attachment.Ang
					view.fov = 60
					view.drawviewer = true
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = 90
					view.drawviewer = true
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, angles, fov, pod )
			end
		end
		ags.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( ags, 3 )

		local weapon = {}
		weapon.Icon = Material("marnal_mrp/vehicles/icons/binocular.png")
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 110*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 110*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		weapon.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_binoculars_russian" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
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
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
					local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
					self.curZoomCom = self.curZoomCom and math.Clamp(self.curZoomCom + (zOut - zIn) * FrameTime() * 150,10,90) or 0
	
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = self.curZoomCom
					view.drawviewer = true
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.fov = 90
					view.drawviewer = true
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, angles, fov, pod )
			end
		end
		weapon.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( weapon, 3 )
	elseif loadout == 5 then
		local weapon = {}
		weapon.Icon = Material("lvs/weapons/tank_noturret.png")
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.HudPaint = function( ent, X, Y, ply )
			MarnalWS.StopXRay()
		end
		weapon.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( weapon, 3)

		local flir = {}
		flir.Icon = Material("lvs/weapons/light.png")
		flir.Ammo = -1
		flir.Delay = 0
		flir.HeatRateUp = 0
		flir.HeatRateDown = 0
		flir.UseableByAI = false
		flir.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 110*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 110*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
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
	
			local ID = base:LookupAttachment( "muzzle_atgm" )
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
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_metis" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
					if self:GetHP() < (self:GetMaxHP()/2) then
						surface.SetDrawColor( 55, 55, 55, 255 )
						surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
						surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
					end
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
	
					if IsValid(ent:GetDriverSeat():GetDriver()) then
						if not ent:GetDriverSeat():GetThirdPersonMode() then	
							if self:GetFLIR() and not (self:GetHP() < (self:GetMaxHP()/2)) then		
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
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		flir.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
					local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
					self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 150,20,90) or 0

					local ID = self:LookupAttachment( "view_atgm" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos-Attachment.Ang:Right()*3.75+Attachment.Ang:Up()*4+Attachment.Ang:Forward()*15
					view.angles = Attachment.Ang
					view.fov = self.curZoom
					view.drawviewer = true
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25-Attachment.Ang:Forward()*7
					view.fov = 90
					view.drawviewer = true
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, angles, fov, pod )
			end
		end
		flir.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( flir, 3 )
	
		local metis = {}
		metis.Icon = Material("marnal/vehicules/mrp/icons/kornet")
		metis.Ammo = 5
		metis.Delay = 5
		metis.HeatRateUp = 0
		metis.HeatRateDown = 0.1
		metis.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 110*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 110*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		metis.Attack = function( ent )
			if IsValid(self:GetNWEntity("Missile")) then return end
			self.SNDTurretATGM:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
					
			local ID = self:LookupAttachment( "muzzle_atgm" )
			local Muzzle = self:GetAttachment( ID )
			if not Muzzle then return end
	
			local Driver = ent:GetDriver()
			local TargetDir = Muzzle.Ang:Forward()
			local tr = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = (Muzzle.Pos + TargetDir  * 999999),
				filter = ent
			} )
			local projectile = MarnalWS.Launch(self, ent, {
				kind = "missile",
				pos = Muzzle.Pos+Muzzle.Ang:Forward()*50,
				ang = Muzzle.Ang,
				damage = 300,
				radius = 70,
				speed = 1400,
				target = tr.Entity,
				beam = "view_atgm",
			})
			if IsValid(projectile) == false then return end
			self:SetNWEntity("Missile",projectile)

			local Wire = constraint.Rope(self,projectile,0,0,self:WorldToLocal(Muzzle.Pos),Vector(0,0,0),20000,0,0.5,0.1)
			self:SetNWEntity("Wire",Wire)
			self:SetNWEntity("Missile",projectile)

			ent:TakeAmmo(1)
		end
		metis.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = base:LookupAttachment( "muzzle_atgm" )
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
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_metis" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
					if self:GetHP() < (self:GetMaxHP()/2) then
						surface.SetDrawColor( 55, 55, 55, 255 )
						surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
						surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
					end
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
	
					if IsValid(ent:GetDriverSeat():GetDriver()) then
						if not ent:GetDriverSeat():GetThirdPersonMode() then	
							if self:GetFLIR() and not (self:GetHP() < (self:GetMaxHP()/2)) then		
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
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		metis.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
					local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
					self.curZoom = self.curZoom and math.Clamp(self.curZoom + (zOut - zIn) * FrameTime() * 150,20,90) or 0

					local ID = self:LookupAttachment( "view_atgm" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos-Attachment.Ang:Right()*3.75+Attachment.Ang:Up()*4+Attachment.Ang:Forward()*15
					view.angles = Attachment.Ang
					view.fov = self.curZoom
					view.drawviewer = true
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25-Attachment.Ang:Forward()*7
					view.fov = 90
					view.drawviewer = true
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, angles, fov, pod )
			end
		end
		metis.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( metis, 3 )

		local weapon = {}
		weapon.Icon = Material("marnal_mrp/vehicles/icons/binocular.png")
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 110*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 110*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		weapon.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_binoculars_russian" )
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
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
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )

			MarnalWS.StopXRay()
		end
		weapon.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
					local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
					self.curZoomCom = self.curZoomCom and math.Clamp(self.curZoomCom + (zOut - zIn) * FrameTime() * 150,10,90) or 0
	
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25-Attachment.Ang:Forward()*7
					view.fov = self.curZoomCom
					view.drawviewer = true
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25-Attachment.Ang:Forward()*7
					view.fov = 90
					view.drawviewer = true
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, angles, fov, pod )
			end
		end
		weapon.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( weapon, 3 )
	end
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
			{ pos = Vector(80,26.6,36.2), colorA = 150 },
			{ pos = Vector(80,-26.6,36.2), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(80,26.6,36.2), colorA = 150 },
			{ pos = Vector(80,-26.6,36.2), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(80,26.6,36.2), colorA = 150 },
			{ pos = Vector(80,-26.6,36.2), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(80,26.6,36.2), colorA = 150 },
			{ pos = Vector(80,-26.6,36.2), colorA = 150 },
		},
	},
	{
		Trigger = "brake",
		Sprites = {
			{ pos = Vector(-88,33.55,38.5), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-88,-33.55,38.5), colorG = 0, colorB = 0, colorA = 150 },
		}
	},
}

function ENT:OnRemoved()
	MarnalWS.StopXRay(self)
end
ENT.SteerSpeed = 3.65
ENT.SteerReturnSpeed = 9.0
ENT.FastSteerActiveVelocity = 600
ENT.FastSteerAngleClamp = 13
ENT.ThrottleRate = 3.7
ENT.MarnalDrivingCategory = "Véhicule léger de reconnaissance"

