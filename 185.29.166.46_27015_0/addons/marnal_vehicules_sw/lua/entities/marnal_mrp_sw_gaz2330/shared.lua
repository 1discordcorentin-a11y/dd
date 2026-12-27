-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_gaz2330/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local colCrosshair = Color(255,255,255,255)
if SERVER then AddCSLuaFile("sh_gaz_effects.lua") end
include("sh_gaz_effects.lua")

local shotDamage = 35

ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
local MARNAL_MATERIAL_1 = Material("lvs/weapons/horn.png")
local MARNAL_MATERIAL_2 = Material("marnal/vehicules/mrp/icons/smoke_launcher")
local MARNAL_MATERIAL_3 = Material("lvs/weapons/tank_noturret.png")
local MARNAL_MATERIAL_4 = Material("marnal_mrp/vehicles/icons/binocular.png")
local MARNAL_MATERIAL_5 = Material( "marnal/vehicules/new/dbbc1101/m_binoculars_russian" )
local MARNAL_MATERIAL_6 = Material( "marnal/vehicules/ui/e88a95de/m_traverse_body" )
local MARNAL_MATERIAL_7 = Material( "marnal/vehicules/ui/e88a95de/m_traverse_turret" )
local MARNAL_MATERIAL_8 = Material( "marnal/vehicules/ui/e88a95de/m_traverse_view" )
local MARNAL_MATERIAL_9 = Material("marnal/vehicules/mrp/icons/pkm")
local MARNAL_MATERIAL_10 = Material("marnal/vehicules/mrp/icons/kord")
local MARNAL_MATERIAL_11 = Material("marnal/vehicules/mrp/icons/vog30")
local MARNAL_MATERIAL_12 = Material( "marnal/vehicules/sights/10dbb092/m_10" )
local MARNAL_MATERIAL_13 = Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
local MARNAL_MATERIAL_14 = Material("lvs/weapons/light.png")
local MARNAL_MATERIAL_15 = Material( "marnal/vehicules/sights/10dbb092/m_24" )
local MARNAL_MATERIAL_16 = Material( "marnal/vehicules/sights/10dbb092/m_24_flir" )
local MARNAL_MATERIAL_17 = Material("marnal/vehicules/mrp/icons/kornet")
local MARNAL_MATERIAL_18 = Material( "marnal/vehicules/new/dbbc1101/m_sight_arbalet" )
local MARNAL_MATERIAL_19 = Material("marnal/vehicules/mrp/icons/nsvt")

ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "[LVS] GAZ-2330 (Multivariante)"

ENT.Category = "Véhicules russes"

ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/gaz2330_rws_8_multi.mdl"

ENT.AITEAM = 1

--damage system
ENT.DSArmorIgnoreForce = 500

ENT.MaxVelocity = 1170
ENT.MaxVelocityReverse = 305
ENT.MaxHealth = 1000

ENT.EngineCurve = 0.25
ENT.EngineTorque = 100
ENT.EngineIdleRPM = 1500
ENT.EngineMaxRPM = 3000

ENT.TransGears = 5
ENT.TransGearsReverse = 1

ENT.Loadouts = 6

local DefMats = {}
local DefClrs = {}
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
local DoXRay = false
local function XRayMat()
	for k,v in ents.Iterator() do					
		if string.sub( (v:GetModel() or "" ), -3) == "mdl" then						
			local color = v:GetColor()
			local r, g, b, a = color.r, color.g, color.b, color.a
			if (a > 0) then								
				local entmat = v:GetMaterial()					
				if v:IsNPC() or v:IsPlayer() then								
					if not (r == 255 and g == 255 and b == 255 and a == 255) then
						DefClrs[ v ] = Color( r, g, b, a )
						v:SetColor(Color(255,255,255,255))
					end									
					if entmat ~= "marnal/vehicules/mrp/xray/living" then
						DefMats[ v ] = entmat
						v:SetMaterial( "marnal/vehicules/mrp/xray/living" )
					end
					
				else
					if not (r == 255 and g == 255 and b == 255 and a == 255) then
						DefClrs[ v ] = Color( r, g, b, a )
						v:SetColor(Color(255,255,255,255))
					end									
					if entmat ~= "marnal/vehicules/mrp/xray/living" then
						DefMats[ v ] = entmat
						v:SetMaterial( "marnal/vehicules/mrp/xray/living" )
					end					
				end
			end							
		end					
	end							
end		
local function XRayFX() 
	DrawColorModify( ColorTab ) 
	DrawBloom(0,1,1,1,0,0,0,0,0 )
	DrawMotionBlur(FrameTime() * 50, 0.5, 0.05)
	DrawBokehDOF( 0.15, 1, 12 )
end


local function restoreThermalMaterials()
	for entity, material in pairs(DefMats) do
		if IsValid(entity) then entity:SetMaterial(MarnalPackChemins.Material(material)) end
	end
	for entity, color in pairs(DefClrs) do
		if IsValid(entity) then entity:SetColor(color) end
	end
	DefMats, DefClrs = {}, {}
end

function ENT:OnSetupDataTables()
	local suffix = self:GetClass() .. "-" .. self:EntIndex()
	self.MarnalThermalExit = "marnal/vehicles/thermal-exit-" .. suffix
	self.MarnalThermalRender = "marnal/vehicles/thermal-render-" .. suffix
	self.MarnalThermalEffects = "marnal/vehicles/thermal-effects-" .. suffix
	self:CallOnRemove("marnal/vehicles/thermal-cleanup", function(entity)
		hook.Remove("LVS.PlayerLeaveVehicle", entity.MarnalThermalExit)
		hook.Remove("RenderScene", entity.MarnalThermalRender)
		hook.Remove("RenderScreenspaceEffects", entity.MarnalThermalEffects)
		if DoXRay then restoreThermalMaterials() DoXRay = false end
	end)

	if self.GazFixedLoadout then
		self:AddDT( "Int", "Loadout" )
	else
		self:AddDT( "Int", "Loadout" , { KeyName = "loadout",	Edit = { type = "Int",	order = 3, min = 1, max = self.Loadouts, category = "Weapons"} } )
	end
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Bool", "FLIR" )
	self:AddDT( "Bool", "Hatch" )
	hook.Add( "LVS.PlayerLeaveVehicle", self.MarnalThermalExit, function( ply, veh )
		if veh == self then
			hook.Remove( "RenderScene", self.MarnalThermalRender )
			hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
			DoXRay = false
			for ent,mat in pairs( DefMats ) do
				if ent:IsValid() then
					ent:SetMaterial( MarnalPackChemins.Material(mat) )
				end
			end			
			for ent,clr in pairs( DefClrs ) do
				if ent:IsValid() then
					ent:SetRenderMode(RENDERMODE_TRANSALPHA)
					ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
				end
			end			
			if next( DefMats ) then DefMats = {} end
			if next( DefClrs ) then DefClrs = {} end
		end
	end )
end

function ENT:InitWeapons()
	local loadout = self.GazFixedLoadout or self:GetNWInt("Loadout")

	local weapon = {}
	weapon.Icon = MARNAL_MATERIAL_1
	weapon.Ammo = -1
	weapon.Delay = 0.5
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.Attack = function( ent ) end
	weapon.StartAttack = function( ent )
		if not IsValid( ent.HornSND ) then return end
		ent.HornSND:Play()
	end
	weapon.FinishAttack = function( ent )
		if not IsValid( ent.HornSND ) then return end
		ent.HornSND:Stop()
	end
	self:AddWeapon( weapon )

	local smoke = {}
	smoke.Icon = MARNAL_MATERIAL_2
	smoke.Ammo = 4
	smoke.Delay = 0.5
	smoke.HeatRateUp = 0
	smoke.HeatRateDown = 0
	smoke.Attack = function( ent )
		ent:TakeAmmo( 1 )

		ent._MuzzleID = ent._MuzzleID and ent._MuzzleID + 1 or 1

		if ent._MuzzleID > 4 then
			ent._MuzzleID = 1
		end

		local ID = self:LookupAttachment( "smoke_"..ent._MuzzleID )

		local Muzzle = self:GetAttachment( ID )

		if not Muzzle then return end

		local Pos = Muzzle.Pos
		local Dir =  Muzzle.Ang:Forward()

		if not IsValid( self.SNDSmoke ) then return end
		self.SNDSmoke:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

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

		if ent._MuzzleID > 4 then
			ent._MuzzleID = 1
		end

		local ID = self:LookupAttachment( "smoke_"..ent._MuzzleID )

		local Muzzle = self:GetAttachment( ID )

		if not Muzzle then return end

		local Pos = Muzzle.Pos
		local Dir =  Muzzle.Ang:Forward()

		if not IsValid( self.SNDSmoke ) then return end
		self.SNDSmoke:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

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
	self:AddWeapon( smoke )

	if loadout == 1 then
		local weapon = {}
		weapon.Icon = MARNAL_MATERIAL_3
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( weapon, 3)

		local weapon = {}
		weapon.Icon = MARNAL_MATERIAL_4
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
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		weapon.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MARNAL_MATERIAL_5
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
			end

			local ID = self:LookupAttachment( "turret" )
			local Turret = self:GetAttachment( ID )
			if not Turret then return end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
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
		weapon.Icon = MARNAL_MATERIAL_3
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( weapon, 3)

		local pkp = {}
		pkp.Icon = MARNAL_MATERIAL_9
		pkp.Ammo = 250
		pkp.Delay = 0.08
		pkp.HeatRateUp = 0.25
		pkp.HeatRateDown = 0.25
		pkp.Attack = function( ent )
			local ID = self:LookupAttachment( "muzzle_pkp" )
			local Attachment = self:GetAttachment( ID )
	
			if not Attachment then return end
	
			local bullet = {}
			bullet.Src 	= Attachment.Pos
			bullet.Dir 	= Attachment.Ang:Forward()
			bullet.Spread 	= Vector(0.015,0.015,0.015)
			bullet.EnableBallistics = true
			bullet.TracerName = "lvs_tracer_autocannon"
			bullet.Force	= 1300
			bullet.HullSize = 0
			bullet.Damage	= shotDamage
			bullet.Velocity = 30000
			bullet.Attacker 	= ent:GetDriver()
			ent:LVSFireBullet( bullet )
	
			self:GazWeaponVisual(ent, Attachment, 2)
	
			ent:TakeAmmo( 1 )
		end
		pkp.StartAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDTurretPkp ) then return end
			base.SNDTurretPkp:Play()
		end
		pkp.FinishAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDTurretPkp ) then return end
			base.SNDTurretPkp:Stop()
			
			if not IsValid( base.SNDTurretPkpStop ) then return end
			base.SNDTurretPkpStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		end
		pkp.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		pkp.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = base:LookupAttachment( "muzzle_pkp" )
			local Attachment = base:GetAttachment( ID )
			if not Attachment then return end
	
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
			if not Turret then return end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
			surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		pkp.OnSelect = function( ent )
			self:SetHatch(true)
		end
		pkp.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local ID = self:LookupAttachment( "view_pkp" )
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
		self:AddWeapon( pkp, 3 )

		local weapon = {}
		weapon.Icon = MARNAL_MATERIAL_4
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
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		weapon.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MARNAL_MATERIAL_5
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
			end

			local ID = self:LookupAttachment( "turret" )
			local Turret = self:GetAttachment( ID )
			if not Turret then return end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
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
		weapon.Icon = MARNAL_MATERIAL_3
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( weapon, 3)

		local kord = {}
		kord.Icon = MARNAL_MATERIAL_10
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
			bullet.EnableBallistics = true
			bullet.TracerName = "lvs_tracer_autocannon"
			bullet.Force	= 3400
			bullet.HullSize = 15
			bullet.Damage	= shotDamage
			bullet.Velocity = 40000
			bullet.Attacker 	= ent:GetDriver()
			ent:LVSFireBullet( bullet )

			self:GazWeaponVisual(ent, Attachment, 3)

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
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		kord.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = base:LookupAttachment( "muzzle_kord" )
			local Attachment = base:GetAttachment( ID )
			if not Attachment then return end
	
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
			if not Turret then return end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
			surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		kord.OnSelect = function( ent )
			self:SetHatch(true)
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
		self:AddWeapon( kord, 3 )

		local weapon = {}
		weapon.Icon = MARNAL_MATERIAL_4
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
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		weapon.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MARNAL_MATERIAL_5
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
			end

			local ID = self:LookupAttachment( "turret" )
			local Turret = self:GetAttachment( ID )
			if not Turret then return end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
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
		weapon.Icon = MARNAL_MATERIAL_3
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( weapon, 3)

		local ags = {}
		ags.Icon = MARNAL_MATERIAL_11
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
				damage = shotDamage,
				directDamage = 0,
				tracer = "lvs_tracer_autocannon",
				radius = 400,
				speed = 3000,
			})
			self.SNDTurretAgs:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )

			self:GazWeaponVisual(ent, Muzzle, 4)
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
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		ags.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = base:LookupAttachment( "muzzle_ags" )
			local Attachment = base:GetAttachment( ID )
			if not Attachment then return end
	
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
					local zoom_mat = MARNAL_MATERIAL_12
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					local broken_mat = MARNAL_MATERIAL_13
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
			if not Turret then return end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
			surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		ags.OnSelect = function( ent )
			self:SetHatch(true)
		end
		ags.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local ID = self:LookupAttachment( "view_ags" )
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
		self:AddWeapon( ags, 3 )

		local weapon = {}
		weapon.Icon = MARNAL_MATERIAL_4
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
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		weapon.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MARNAL_MATERIAL_5
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
			end

			local ID = self:LookupAttachment( "turret" )
			local Turret = self:GetAttachment( ID )
			if not Turret then return end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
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
		weapon.Icon = MARNAL_MATERIAL_3
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.HudPaint = function( ent, X, Y, ply )
			hook.Remove( "RenderScene", self.MarnalThermalRender )
			hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
			DoXRay = false
			for ent,mat in pairs( DefMats ) do
				if ent:IsValid() then
					ent:SetMaterial( MarnalPackChemins.Material(mat) )
				end
			end			
			for ent,clr in pairs( DefClrs ) do
				if ent:IsValid() then
					ent:SetRenderMode(RENDERMODE_TRANSALPHA)
					ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
				end
			end			
			if next( DefMats ) then DefMats = {} end
			if next( DefClrs ) then DefClrs = {} end
		end
		weapon.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( weapon, 3)

		local flir = {}
		flir.Icon = MARNAL_MATERIAL_14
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
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -10, 15 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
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
			if not Attachment then return end
	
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
					local zoom_mat = MARNAL_MATERIAL_15
					local zoom_mat2 = MARNAL_MATERIAL_16
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					local broken_mat = MARNAL_MATERIAL_13
					if self:GetHP() < (self:GetMaxHP()/2) then
						surface.SetDrawColor( 55, 55, 55, 255 )
						surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
						surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
					end
					surface.SetDrawColor( 255, 255, 255, 255 )
					if self:GetFLIR() then
						surface.SetMaterial( MarnalPackChemins.Material(zoom_mat2) ) 
					else
						surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					end
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
	
					if IsValid(ent:GetDriverSeat():GetDriver()) then
						if not ent:GetDriverSeat():GetThirdPersonMode() then	
							if self:GetFLIR() and not (self:GetHP() < (self:GetMaxHP()/2)) then		
								hook.Add( "RenderScene", self.MarnalThermalRender, XRayMat )
								hook.Add( "RenderScreenspaceEffects", self.MarnalThermalEffects, XRayFX )
						
								DoXRay = true
							else
								hook.Remove( "RenderScene", self.MarnalThermalRender )
								hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
								DoXRay = false
								for ent,mat in pairs( DefMats ) do
									if ent:IsValid() then
										ent:SetMaterial( MarnalPackChemins.Material(mat) )
									end
								end				
								for ent,clr in pairs( DefClrs ) do
									if ent:IsValid() then
										ent:SetRenderMode(RENDERMODE_TRANSALPHA)
										ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
									end
								end
								if next( DefMats ) then DefMats = {} end
								if next( DefClrs ) then DefClrs = {} end
							end
						else
							hook.Remove( "RenderScene", self.MarnalThermalRender )
							hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
							DoXRay = false
							for ent,mat in pairs( DefMats ) do
								if ent:IsValid() then
									ent:SetMaterial( MarnalPackChemins.Material(mat) )
								end
							end			
							for ent,clr in pairs( DefClrs ) do
								if ent:IsValid() then
									ent:SetRenderMode(RENDERMODE_TRANSALPHA)
									ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
								end
							end			
							if next( DefMats ) then DefMats = {} end
							if next( DefClrs ) then DefClrs = {} end
						end
					end
				else
					hook.Remove( "RenderScene", self.MarnalThermalRender )
					hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
					DoXRay = false
					for ent,mat in pairs( DefMats ) do
						if ent:IsValid() then
							ent:SetMaterial( MarnalPackChemins.Material(mat) )
						end
					end			
					for ent,clr in pairs( DefClrs ) do
						if ent:IsValid() then
							ent:SetRenderMode(RENDERMODE_TRANSALPHA)
							ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
						end
					end			
					if next( DefMats ) then DefMats = {} end
					if next( DefClrs ) then DefClrs = {} end
				end
			else
				hook.Remove( "RenderScene", self.MarnalThermalRender )
				hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
				DoXRay = false
				for ent,mat in pairs( DefMats ) do
					if ent:IsValid() then
						ent:SetMaterial( MarnalPackChemins.Material(mat) )
					end
				end			
				for ent,clr in pairs( DefClrs ) do
					if ent:IsValid() then
						ent:SetRenderMode(RENDERMODE_TRANSALPHA)
						ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
					end
				end			
				if next( DefMats ) then DefMats = {} end
				if next( DefClrs ) then DefClrs = {} end
			end
	
			local ID = self:LookupAttachment( "turret" )
			local Turret = self:GetAttachment( ID )
			if not Turret then return end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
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
					self.curZoomATGM = self.curZoomATGM and math.Clamp(self.curZoomATGM + (zOut - zIn) * FrameTime() * 150,10,90) or 0

					local ID = self:LookupAttachment( "view_kornet" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos
					view.angles = Attachment.Ang
					view.fov = self.curZoomATGM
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
		flir.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( flir, 3 )
	
		local kornet = {}
		kornet.Icon = MARNAL_MATERIAL_17
		kornet.Ammo = 10
		kornet.Delay = 5
		kornet.HeatRateUp = 0
		kornet.HeatRateDown = 0.1
		kornet.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -10, 15 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		kornet.Attack = function( ent )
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
				damage = shotDamage,
				radius = 70,
				speed = 1570,
				target = tr.Entity,
				beam = "view_kornet",
			})
			if IsValid(projectile) == false then return end
			self:SetNWEntity("Missile",projectile)
			self:GazWeaponVisual(ent, Muzzle, 5)
	
			ent:TakeAmmo(1)
		end
		kornet.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = base:LookupAttachment( "muzzle_atgm" )
			local Attachment = base:GetAttachment( ID )
			if not Attachment then return end
	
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
					local zoom_mat = MARNAL_MATERIAL_15
					local zoom_mat2 = MARNAL_MATERIAL_16
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					local broken_mat = MARNAL_MATERIAL_13
					if self:GetHP() < (self:GetMaxHP()/2) then
						surface.SetDrawColor( 55, 55, 55, 255 )
						surface.SetMaterial( MarnalPackChemins.Material(broken_mat) ) 
						surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
					end
					surface.SetDrawColor( 255, 255, 255, 255 )
					if self:GetFLIR() then
						surface.SetMaterial( MarnalPackChemins.Material(zoom_mat2) ) 
					else
						surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					end
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
	
					if IsValid(ent:GetDriverSeat():GetDriver()) then
						if not ent:GetDriverSeat():GetThirdPersonMode() then	
							if self:GetFLIR() and not (self:GetHP() < (self:GetMaxHP()/2)) then		
								hook.Add( "RenderScene", self.MarnalThermalRender, XRayMat )
								hook.Add( "RenderScreenspaceEffects", self.MarnalThermalEffects, XRayFX )
						
								DoXRay = true
							else
								hook.Remove( "RenderScene", self.MarnalThermalRender )
								hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
								DoXRay = false
								for ent,mat in pairs( DefMats ) do
									if ent:IsValid() then
										ent:SetMaterial( MarnalPackChemins.Material(mat) )
									end
								end				
								for ent,clr in pairs( DefClrs ) do
									if ent:IsValid() then
										ent:SetRenderMode(RENDERMODE_TRANSALPHA)
										ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
									end
								end
								if next( DefMats ) then DefMats = {} end
								if next( DefClrs ) then DefClrs = {} end
							end
						else
							hook.Remove( "RenderScene", self.MarnalThermalRender )
							hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
							DoXRay = false
							for ent,mat in pairs( DefMats ) do
								if ent:IsValid() then
									ent:SetMaterial( MarnalPackChemins.Material(mat) )
								end
							end			
							for ent,clr in pairs( DefClrs ) do
								if ent:IsValid() then
									ent:SetRenderMode(RENDERMODE_TRANSALPHA)
									ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
								end
							end			
							if next( DefMats ) then DefMats = {} end
							if next( DefClrs ) then DefClrs = {} end
						end
					end
				else
					hook.Remove( "RenderScene", self.MarnalThermalRender )
					hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
					DoXRay = false
					for ent,mat in pairs( DefMats ) do
						if ent:IsValid() then
							ent:SetMaterial( MarnalPackChemins.Material(mat) )
						end
					end			
					for ent,clr in pairs( DefClrs ) do
						if ent:IsValid() then
							ent:SetRenderMode(RENDERMODE_TRANSALPHA)
							ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
						end
					end			
					if next( DefMats ) then DefMats = {} end
					if next( DefClrs ) then DefClrs = {} end
				end
			else
				hook.Remove( "RenderScene", self.MarnalThermalRender )
				hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
				DoXRay = false
				for ent,mat in pairs( DefMats ) do
					if ent:IsValid() then
						ent:SetMaterial( MarnalPackChemins.Material(mat) )
					end
				end			
				for ent,clr in pairs( DefClrs ) do
					if ent:IsValid() then
						ent:SetRenderMode(RENDERMODE_TRANSALPHA)
						ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
					end
				end			
				if next( DefMats ) then DefMats = {} end
				if next( DefClrs ) then DefClrs = {} end
			end
	
			local ID = self:LookupAttachment( "turret" )
			local Turret = self:GetAttachment( ID )
			if not Turret then return end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
			surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		kornet.CalcView = function( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
			   if ply:lvsKeyDown("ZOOM") then
					local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
					local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
					self.curZoomATGM = self.curZoomATGM and math.Clamp(self.curZoomATGM + (zOut - zIn) * FrameTime() * 150,10,90) or 0

					local ID = self:LookupAttachment( "view_kornet" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos
					view.angles = Attachment.Ang
					view.fov = self.curZoomATGM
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
		kornet.OnSelect = function( ent )
			self:SetHatch(true)
		end
		self:AddWeapon( kornet, 3 )

		local weapon = {}
		weapon.Icon = MARNAL_MATERIAL_4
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
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -20, 40 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		weapon.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MARNAL_MATERIAL_5
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
			end

			local ID = self:LookupAttachment( "turret" )
			local Turret = self:GetAttachment( ID )
			if not Turret then return end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
			surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )

			hook.Remove( "RenderScene", self.MarnalThermalRender )
			hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
			DoXRay = false
			for ent,mat in pairs( DefMats ) do
				if ent:IsValid() then
					ent:SetMaterial( MarnalPackChemins.Material(mat) )
				end
			end			
			for ent,clr in pairs( DefClrs ) do
				if ent:IsValid() then
					ent:SetRenderMode(RENDERMODE_TRANSALPHA)
					ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
				end
			end			
			if next( DefMats ) then DefMats = {} end
			if next( DefClrs ) then DefClrs = {} end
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
	elseif loadout == 6 then
		local weapon = {}
		weapon.Icon = MARNAL_MATERIAL_3
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.HudPaint = function( ent, X, Y, ply )
			hook.Remove( "RenderScene", self.MarnalThermalRender )
			hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
			DoXRay = false
			for ent,mat in pairs( DefMats ) do
				if ent:IsValid() then
					ent:SetMaterial( MarnalPackChemins.Material(mat) )
				end
			end			
			for ent,clr in pairs( DefClrs ) do
				if ent:IsValid() then
					ent:SetRenderMode(RENDERMODE_TRANSALPHA)
					ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
				end
			end			
			if next( DefMats ) then DefMats = {} end
			if next( DefClrs ) then DefClrs = {} end
		end
		weapon.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( weapon, 3)

		local function rwsView( ent, ply, pos, angles, fov, pod )
			if not pod:GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local sight = self:GetAttachment( self:LookupAttachment("view_rws") )
					if sight then
						local zIn = ply:KeyDown( IN_FORWARD ) and 1 or 0
						local zOut = ply:KeyDown( IN_BACK ) and 1 or 0
						if self.curZoomRWS then
							self.curZoomRWS = math.Clamp( self.curZoomRWS + (zOut - zIn) * FrameTime() * 150, 10, 90 )
						elseif self.GazFixedLoadout == 6 then
							self.curZoomRWS = math.Clamp( fov, 10, 90 )
						else
							self.curZoomRWS = 0
						end
						return { origin = sight.Pos, angles = sight.Ang, fov = self.curZoomRWS, drawviewer = true }
					end
				elseif self.GazFixedLoadout == 6 then
					local muzzle = self:GetAttachment( self:LookupAttachment("muzzle_rws") )
					if muzzle then
						local aim = muzzle.Ang
						local eye = muzzle.Pos - aim:Forward() * 42 - aim:Right() * 8 + aim:Up() * 5
						return { origin = eye, angles = aim, fov = fov, znear = 0.5, drawviewer = true }
					end
				end
			end
			return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
		end

		local flir = {}
		flir.Icon = MARNAL_MATERIAL_14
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
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -20, 50 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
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
	
			local ID = base:LookupAttachment( "muzzle_rws" )
			local Attachment = base:GetAttachment( ID )
			if not Attachment then return end
	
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
					local zoom_mat = MARNAL_MATERIAL_18
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					local broken_mat = MARNAL_MATERIAL_13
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
							if self:GetFLIR() and not (self:GetHP() < (self:GetMaxHP()/2)) and self:GetEngineActive() then		
								hook.Add( "RenderScene", self.MarnalThermalRender, XRayMat )
								hook.Add( "RenderScreenspaceEffects", self.MarnalThermalEffects, XRayFX )
						
								DoXRay = true
							else
								hook.Remove( "RenderScene", self.MarnalThermalRender )
								hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
								DoXRay = false
								for ent,mat in pairs( DefMats ) do
									if ent:IsValid() then
										ent:SetMaterial( MarnalPackChemins.Material(mat) )
									end
								end				
								for ent,clr in pairs( DefClrs ) do
									if ent:IsValid() then
										ent:SetRenderMode(RENDERMODE_TRANSALPHA)
										ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
									end
								end
								if next( DefMats ) then DefMats = {} end
								if next( DefClrs ) then DefClrs = {} end
							end
						else
							hook.Remove( "RenderScene", self.MarnalThermalRender )
							hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
							DoXRay = false
							for ent,mat in pairs( DefMats ) do
								if ent:IsValid() then
									ent:SetMaterial( MarnalPackChemins.Material(mat) )
								end
							end			
							for ent,clr in pairs( DefClrs ) do
								if ent:IsValid() then
									ent:SetRenderMode(RENDERMODE_TRANSALPHA)
									ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
								end
							end			
							if next( DefMats ) then DefMats = {} end
							if next( DefClrs ) then DefClrs = {} end
						end
					end
				else
					hook.Remove( "RenderScene", self.MarnalThermalRender )
					hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
					DoXRay = false
					for ent,mat in pairs( DefMats ) do
						if ent:IsValid() then
							ent:SetMaterial( MarnalPackChemins.Material(mat) )
						end
					end			
					for ent,clr in pairs( DefClrs ) do
						if ent:IsValid() then
							ent:SetRenderMode(RENDERMODE_TRANSALPHA)
							ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
						end
					end			
					if next( DefMats ) then DefMats = {} end
					if next( DefClrs ) then DefClrs = {} end
				end
			else
				hook.Remove( "RenderScene", self.MarnalThermalRender )
				hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
				DoXRay = false
				for ent,mat in pairs( DefMats ) do
					if ent:IsValid() then
						ent:SetMaterial( MarnalPackChemins.Material(mat) )
					end
				end			
				for ent,clr in pairs( DefClrs ) do
					if ent:IsValid() then
						ent:SetRenderMode(RENDERMODE_TRANSALPHA)
						ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
					end
				end			
				if next( DefMats ) then DefMats = {} end
				if next( DefClrs ) then DefClrs = {} end
			end
	
			local heading = self:WorldToLocalAngles( Attachment.Ang ).y
			if self.GazFixedLoadout ~= 6 then
				local turret = self:GetAttachment( self:LookupAttachment("turret") )
				if turret then heading = self:WorldToLocalAngles( turret.Ang ).y + 90 end
			end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
			surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, heading )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		flir.CalcView = rwsView
		flir.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( flir, 3 )

		local kord = {}
		kord.Icon = MARNAL_MATERIAL_19
		kord.Ammo = 450
		kord.Delay = 0.1
		kord.HeatRateUp = 0.1
		kord.HeatRateDown = 0.1
		kord.Attack = function( ent )
			local ID = self:LookupAttachment( "muzzle_rws" )
			local Attachment = self:GetAttachment( ID )
	
			if not Attachment then return end
	
			local bullet = {}
			bullet.Src 	= Attachment.Pos
			bullet.Dir 	= Attachment.Ang:Forward()
			bullet.Spread 	= Vector(0.015,0.015,0.015)
			bullet.EnableBallistics = true
			bullet.TracerName = "lvs_tracer_autocannon"
			bullet.Force	= 3400
			bullet.HullSize = 15
			bullet.Damage	= shotDamage
			bullet.Velocity = 40000
			bullet.Attacker 	= ent:GetDriver()
			ent:LVSFireBullet( bullet )
	
			self:GazWeaponVisual(ent, Attachment, 6)
	
			ent:TakeAmmo( 1 )
		end
		kord.StartAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDTurretRWS ) then return end
			base.SNDTurretRWS:Play()
		end
		kord.FinishAttack = function( ent )
			local base = ent:GetVehicle()
			if not IsValid( base ) or not IsValid( base.SNDTurretRWS ) then return end
			base.SNDTurretRWS:Stop()

			if not IsValid( base.SNDTurretRWSStop ) then return end
			base.SNDTurretRWSStop:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		end
		kord.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -20, 50 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		kord.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = base:LookupAttachment( "muzzle_rws" )
			local Attachment = base:GetAttachment( ID )
			if not Attachment then return end
	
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
					local zoom_mat = MARNAL_MATERIAL_18
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					local broken_mat = MARNAL_MATERIAL_13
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
							if self:GetFLIR() and not (self:GetHP() < (self:GetMaxHP()/2)) and self:GetEngineActive() then		
								hook.Add( "RenderScene", self.MarnalThermalRender, XRayMat )
								hook.Add( "RenderScreenspaceEffects", self.MarnalThermalEffects, XRayFX )
						
								DoXRay = true
							else
								hook.Remove( "RenderScene", self.MarnalThermalRender )
								hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
								DoXRay = false
								for ent,mat in pairs( DefMats ) do
									if ent:IsValid() then
										ent:SetMaterial( MarnalPackChemins.Material(mat) )
									end
								end				
								for ent,clr in pairs( DefClrs ) do
									if ent:IsValid() then
										ent:SetRenderMode(RENDERMODE_TRANSALPHA)
										ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
									end
								end
								if next( DefMats ) then DefMats = {} end
								if next( DefClrs ) then DefClrs = {} end
							end
						else
							hook.Remove( "RenderScene", self.MarnalThermalRender )
							hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
							DoXRay = false
							for ent,mat in pairs( DefMats ) do
								if ent:IsValid() then
									ent:SetMaterial( MarnalPackChemins.Material(mat) )
								end
							end			
							for ent,clr in pairs( DefClrs ) do
								if ent:IsValid() then
									ent:SetRenderMode(RENDERMODE_TRANSALPHA)
									ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
								end
							end			
							if next( DefMats ) then DefMats = {} end
							if next( DefClrs ) then DefClrs = {} end
						end
					end
				else
					hook.Remove( "RenderScene", self.MarnalThermalRender )
					hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
					DoXRay = false
					for ent,mat in pairs( DefMats ) do
						if ent:IsValid() then
							ent:SetMaterial( MarnalPackChemins.Material(mat) )
						end
					end			
					for ent,clr in pairs( DefClrs ) do
						if ent:IsValid() then
							ent:SetRenderMode(RENDERMODE_TRANSALPHA)
							ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
						end
					end			
					if next( DefMats ) then DefMats = {} end
					if next( DefClrs ) then DefClrs = {} end
				end
			else
				hook.Remove( "RenderScene", self.MarnalThermalRender )
				hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
				DoXRay = false
				for ent,mat in pairs( DefMats ) do
					if ent:IsValid() then
						ent:SetMaterial( MarnalPackChemins.Material(mat) )
					end
				end			
				for ent,clr in pairs( DefClrs ) do
					if ent:IsValid() then
						ent:SetRenderMode(RENDERMODE_TRANSALPHA)
						ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
					end
				end			
				if next( DefMats ) then DefMats = {} end
				if next( DefClrs ) then DefClrs = {} end
			end
	
			local heading = self:WorldToLocalAngles( Attachment.Ang ).y
			if self.GazFixedLoadout ~= 6 then
				local turret = self:GetAttachment( self:LookupAttachment("turret") )
				if turret then heading = self:WorldToLocalAngles( turret.Ang ).y + 90 end
			end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
			surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, heading )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		kord.CalcView = rwsView
		kord.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( kord, 3 )

		local smoke = {}
		smoke.Icon = MARNAL_MATERIAL_2
		smoke.Ammo = self.GazSmokeCapacity
		smoke._CurAmmo = self:GetGazSmokeAmmo()
		smoke.Delay = 0.9
		smoke.HeatRateUp = 0
		smoke.HeatRateDown = 0
		smoke.UseableByAI = false
		smoke.Attack = function( ent )
			self:FireGazSmoke(ent)
		end
		smoke.OnThink = function( ent, active )
			if not active then return end
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local Angles = base:WorldToLocalAngles( ent:GetAimVector():Angle() )
			Angles:Normalize()
	
			local Pitch = math.Clamp( math.ApproachAngle( base:GetPoseParameter("pitch"), -Angles.p, 70*FrameTime() ), -10, 15 )
			local Yaw = math.ApproachAngle( base:GetPoseParameter("yaw"), Angles.y, 70*FrameTime() )
	
			if IsValid(ent:GetDriver()) and ent:GetDriver():lvsKeyDown("FREELOOK") then return end
			base:SetPoseParameter("yaw", Yaw )
			base:SetPoseParameter("pitch", Pitch )
		end
		smoke.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			local ID = base:LookupAttachment( "muzzle_rws" )
			local Attachment = base:GetAttachment( ID )
			if not Attachment then return end
	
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
					local zoom_mat = MARNAL_MATERIAL_18
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					local broken_mat = MARNAL_MATERIAL_13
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
							if self:GetFLIR() and self:GetEngineActive() and not (self:GetHP() < (self:GetMaxHP()/2)) then		
								hook.Add( "RenderScene", self.MarnalThermalRender, XRayMat )
								hook.Add( "RenderScreenspaceEffects", self.MarnalThermalEffects, XRayFX )
						
								DoXRay = true
							else
								hook.Remove( "RenderScene", self.MarnalThermalRender )
								hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
								DoXRay = false
								for ent,mat in pairs( DefMats ) do
									if ent:IsValid() then
										ent:SetMaterial( MarnalPackChemins.Material(mat) )
									end
								end				
								for ent,clr in pairs( DefClrs ) do
									if ent:IsValid() then
										ent:SetRenderMode(RENDERMODE_TRANSALPHA)
										ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
									end
								end
								if next( DefMats ) then DefMats = {} end
								if next( DefClrs ) then DefClrs = {} end
							end
						else
							hook.Remove( "RenderScene", self.MarnalThermalRender )
							hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
							DoXRay = false
							for ent,mat in pairs( DefMats ) do
								if ent:IsValid() then
									ent:SetMaterial( MarnalPackChemins.Material(mat) )
								end
							end			
							for ent,clr in pairs( DefClrs ) do
								if ent:IsValid() then
									ent:SetRenderMode(RENDERMODE_TRANSALPHA)
									ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
								end
							end			
							if next( DefMats ) then DefMats = {} end
							if next( DefClrs ) then DefClrs = {} end
						end
					end
				else
					hook.Remove( "RenderScene", self.MarnalThermalRender )
					hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
					DoXRay = false
					for ent,mat in pairs( DefMats ) do
						if ent:IsValid() then
							ent:SetMaterial( MarnalPackChemins.Material(mat) )
						end
					end			
					for ent,clr in pairs( DefClrs ) do
						if ent:IsValid() then
							ent:SetRenderMode(RENDERMODE_TRANSALPHA)
							ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
						end
					end			
					if next( DefMats ) then DefMats = {} end
					if next( DefClrs ) then DefClrs = {} end
				end
			else
				hook.Remove( "RenderScene", self.MarnalThermalRender )
				hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
				DoXRay = false
				for ent,mat in pairs( DefMats ) do
					if ent:IsValid() then
						ent:SetMaterial( MarnalPackChemins.Material(mat) )
					end
				end			
				for ent,clr in pairs( DefClrs ) do
					if ent:IsValid() then
						ent:SetRenderMode(RENDERMODE_TRANSALPHA)
						ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
					end
				end			
				if next( DefMats ) then DefMats = {} end
				if next( DefClrs ) then DefClrs = {} end
			end
	
			local heading = self:WorldToLocalAngles( Attachment.Ang ).y
			if self.GazFixedLoadout ~= 6 then
				local turret = self:GetAttachment( self:LookupAttachment("turret") )
				if turret then heading = self:WorldToLocalAngles( turret.Ang ).y + 90 end
			end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
			surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, heading )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )
		end
		smoke.CalcView = rwsView
		smoke.OnSelect = function( ent )
			self:SetHatch(false)
		end
		self:AddWeapon( smoke, 3 )

		local weapon = {}
		weapon.Icon = MARNAL_MATERIAL_4
		weapon.Ammo = -1
		weapon.Delay = 0
		weapon.HeatRateUp = 0
		weapon.HeatRateDown = 0
		weapon.HudPaint = function( ent, X, Y, ply )
			local base = ent:GetVehicle()
			if not IsValid( base ) then return end
	
			if not ent:GetDriverSeat():GetThirdPersonMode() then
				if ply:lvsKeyDown("ZOOM") then
					local zoom_mat = MARNAL_MATERIAL_5
					local X = ScrW() * 0.5
					local Y = ScrH() * 0.5
					surface.SetDrawColor( 255, 255, 255, 255 )
					surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) ) 
					surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
				end
			end

			local ID = self:LookupAttachment( "turret" )
			local Turret = self:GetAttachment( ID )
			if not Turret then return end
			local X = ScrW()/2
			local Y = ScrH()/2
			local body_mat = MARNAL_MATERIAL_6
			local turret_mat = MARNAL_MATERIAL_7
			local view_mat = MARNAL_MATERIAL_8
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( MarnalPackChemins.Material(body_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, 0 )
			surface.SetMaterial( MarnalPackChemins.Material(turret_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, self:WorldToLocalAngles(Turret.Ang).y+90 )
			surface.SetMaterial( MarnalPackChemins.Material(view_mat) ) 
			surface.DrawTexturedRectRotated( X, Y*1.9, ScrW()*0.085, ScrH()*0.15, ent:GetVehicle():WorldToLocalAngles( ent:GetAimVector():Angle()).y )

			hook.Remove( "RenderScene", self.MarnalThermalRender )
			hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
			DoXRay = false
			for ent,mat in pairs( DefMats ) do
				if ent:IsValid() then
					ent:SetMaterial( MarnalPackChemins.Material(mat) )
				end
			end			
			for ent,clr in pairs( DefClrs ) do
				if ent:IsValid() then
					ent:SetRenderMode(RENDERMODE_TRANSALPHA)
					ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
				end
			end			
			if next( DefMats ) then DefMats = {} end
			if next( DefClrs ) then DefClrs = {} end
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
					return view	
				else
					local ID = self:LookupAttachment( "turret" )
					local Attachment = self:GetAttachment( ID )
					if not Attachment then return self:LVSCalcView( ply, pos, angles, fov, pod ) end
					local view = {}
					view.origin = Attachment.Pos+Attachment.Ang:Up()*25
					view.angles = ply:EyeAngles()
					return view	
				end
			else
				return self:LVSCalcView( ply, pos, ply:EyeAngles(), fov, pod )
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
			{ pos = Vector(102.4,30.85,47.8), colorA = 150 },
			{ pos = Vector(102.4,-30.85,47.8), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(102.4,30.85,47.8), colorA = 150 },
			{ pos = Vector(102.4,-30.85,47.8), colorA = 150 },
		},
	},
	{
		Trigger = "high",
		Sprites = {
			{ pos = Vector(98.7,39.8,49.65), colorA = 150 },
			{ pos = Vector(98.7,-39.8,49.65), colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(98.7,39.8,49.65), colorA = 150 },
			{ pos = Vector(98.7,-39.8,49.65), colorA = 150 },
		},
	},
	{
		Trigger = "brake",
		SubMaterialID = 2,
		Sprites = {
			{ pos = Vector(52.3,-42,51.6), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-105.3,-42,32.9), colorG = 0, colorB = 0, colorA = 150 },
		}
	},
	{
		Trigger = "turnright",
		Sprites = {
			{ pos = Vector(98.7,-39.8,51), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(52.3,-49.45,51.6), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-105.3,-44.65,32.9), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		Sprites = {
			{ pos = Vector(98.7,39.8,51), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(52.3,49.45,51.6), colorG = 150, colorB = 0, colorA = 150 },
			{ pos = Vector(-105.3,44.65,32.9), colorG = 150, colorB = 0, colorA = 150 },
		},
	},
}

function ENT:OnRemoved()
	hook.Remove( "RenderScene", self.MarnalThermalRender )
	hook.Remove( "RenderScreenspaceEffects", self.MarnalThermalEffects )
	DoXRay = false
	for ent,mat in pairs( DefMats ) do
		if ent:IsValid() then
			ent:SetMaterial( MarnalPackChemins.Material(mat) )
		end
	end			
	for ent,clr in pairs( DefClrs ) do
		if ent:IsValid() then
			ent:SetRenderMode(RENDERMODE_TRANSALPHA)
			ent:SetColor(Color(clr.r, clr.g, clr.b, clr.a))
		end
	end			
	if next( DefMats ) then DefMats = {} end
	if next( DefClrs ) then DefClrs = {} end
end
ENT.SteerSpeed = 3.0
ENT.SteerReturnSpeed = 8.1
ENT.FastSteerActiveVelocity = 540
ENT.FastSteerAngleClamp = 11
ENT.ThrottleRate = 3.05
ENT.MarnalDrivingCategory = "Véhicule léger blindé"

