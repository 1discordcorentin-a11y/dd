-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_brdm_rp_dobruja_digger/shared.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
-- Sight overlays: loaded once instead of Material() twice per zoomed HudPaint frame.
local SIGHT_HALO = Material( "marnal/vehicules/mrp/lvs/halo" )
local SIGHT_BINOCULARS = Material( "marnal/vehicules/mrp/lvs/binoculars_soviet" )
local SIGHT_BRDM = Material( "marnal/vehicules/mrp/lvs/brdm_sight" )
ENT.VehicleCategory = "Véhicules russes"
ENT.VehicleSubCategory = "Véhicules"
ENT.SubCategory = "Véhicules"
ENT.Base = "lvs_base_wheeldrive"

ENT.PrintName = "БРДМ-2 (ГАЗ-41 «Бардак»)"

ENT.Category = "Véhicules russes"

list.Set( "ContentCategoryIcons", "[LVS] DobruJa Development", "marnal_mrp/vehicles/icon/dobruja.png" )

list.Set( "ContentCategoryIcons", "[LVS] - DobruJa Development", "marnal_mrp/vehicles/icon/dobruja.png" )
list.Set( "ContentCategoryIcons", "[LVS] - DobruJa Development - [СССР]", "marnal_mrp/vehicles/icon/ussr.png" )


ENT.Spawnable			= true
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/4e1a0a303e6ec3b813b6fdbd.mdl"
ENT.MDL_DESTROYED = "models/marnal/vehicules/mrp/7ae2ab598c7c78cadcd1ae33.mdl"

ENT.GibModels = {
	"models/gibs/manhack_gib01.mdl",
	"models/gibs/manhack_gib02.mdl",
	"models/gibs/manhack_gib03.mdl",
	"models/gibs/manhack_gib04.mdl",
	"models/props_c17/canisterchunk01a.mdl",
	"models/props_c17/canisterchunk01d.mdl",
}

ENT.AITEAM = 1

ENT.MaxHealth = 1500
ENT.MaxHealthEngine = 450
ENT.MaxHealthFuelTank = 250

ENT.DSArmorIgnoreForce = 200
ENT.CannonArmorPenetration = 3900
ENT.CannonArmorPenetration1km = 900
ENT.FrontArmor = 1200
ENT.SideArmor = 500
ENT.TurretArmor = 800

ENT.MaxVelocity = 1170
ENT.MaxVelocityReverse = 305
ENT.SpawnNormalOffset = 40

ENT.PhysicsMass = 1500

ENT.PhysicsWeightScale = 1.5
ENT.PhysicsDampingSpeed = 1000
ENT.PhysicsInertia = Vector(6000,6000,500)

ENT.WheelPhysicsMass = 100
ENT.WheelPhysicsInertia = Vector(60,48,60)

ENT.EngineCurve = 0.9
ENT.EngineCurveBoostLow = 1
ENT.EngineIdleRPM = 400
ENT.EngineMaxRPM = 2500
ENT.EngineTorque = 50
ENT.ThrottleRate = 3.05
ENT.BrakeRate = 0.5

ENT.SteerSpeed = 3.0
ENT.SteerReturnSpeed = 8.1

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ENT.TransGears = 4
ENT.TransGearsReverse = 1
ENT.TransShiftSpeed = 1.0
ENT.TransShiftTorqueFactor = 0.5
ENT.TransMinGearHoldTime = 1.5

ENT.WheelBrakeLockupRPM = 3
ENT.WheelBrakeApplySound = "LVS.Brake.Apply"
ENT.WheelBrakeReleaseSound = "LVS.Brake.Release"

ENT.EngineSounds = {
	{
		sound = "lvs/vehicles/brdm/mzkt_idle.wav",
		sound_int = "lvs/vehicles/maz/maz_idle.wav",
		Volume = 1.0,
		Pitch = 80,
		PitchMul = 30,
		SoundLevel = 90,
		SoundType = LVS.SOUNDTYPE_IDLE_ONLY,
	},
	{
		sound = "lvs/vehicles/brdm/mzkt_high.wav",
		sound_int = "lvs/vehicles/maz/maz_high.wav",
		Volume = 1.0,
		Pitch = 60,
		PitchMul = 50,
		SoundLevel = 90,
		SoundType = LVS.SOUNDTYPE_REV_UP,
	},
	{
		sound = "lvs/vehicles/brdm/mzkt_low.wav",
		sound_int = "lvs/vehicles/maz/maz_low.wav",
		Volume = 1.0,
		Pitch = 60,
		PitchMul = 50,
		SoundLevel = 90,
		SoundType = LVS.SOUNDTYPE_REV_DOWN,
	},
}

ENT.ExhaustPositions = {
	{
		pos = Vector(-112.5,32.74,63.74),
		ang = Angle(20,160,0),
	},
	{
		pos = Vector(-112.5,-32.74,63.74),
		ang = Angle(20,200,0),
	},
}

ENT.Lights = {
	{
		Trigger = "main",
		SubMaterialID = 8,
		SubMaterialBrightness = 20,
		Sprites = {
			{ pos = Vector(115.13,26.7,60.67), colorB = 200, colorA = 150 },
			{ pos = Vector(115.13,-26.7,60.67), colorB = 200, colorA = 150 },
			{ pos = Vector(-109.85,40.28,66.15), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-109.85,-40.28,66.15), colorG = 0, colorB = 0, colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(115.13,26.7,60.67), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(115.13,-26.7,60.67), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "main",
		SubMaterialID = 14,
	},
	{
		Trigger = "high",
		SubMaterialID = 12,

		Sprites = {
			{ pos = Vector(111.68,35.58,59.94), colorB = 200, colorA = 150 },
			{ pos = Vector(111.68,-35.58,59.94), colorB = 200, colorA = 150 },
		},
		ProjectedTextures = {
			{ pos = Vector(111.68,35.58,59.94), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
			{ pos = Vector(111.68,-35.58,59.94), ang = Angle(0,0,0), colorB = 200, colorA = 150, shadows = true },
		},
	},
	{
		Trigger = "brake",
		Sprites = {
			{ pos = Vector(-109.85,-40.28,64.2), colorG = 0, colorB = 0, colorA = 150 },
			{ pos = Vector(-109.85,40.28,64.2), colorG = 0, colorB = 0, colorA = 150 },
		}
	},
	{
		Trigger = "fog",
		SubMaterialID = 10,
		Sprites = {
			{ pos = Vector(115.23,31.54,57.15), colorB = 200, colorA = 150 },
			{ pos = Vector(115.23,-31.54,57.15), colorB = 200, colorA = 150 },
		},
	},
	{
		Trigger = "turnright",
		SubMaterialID = 9,
		Sprites = {
			{ width = 35, height = 35, pos = Vector(115.19,-31.44,58.33), colorG = 100, colorB = 0, colorA = 150 },
		},
	},
	{
		Trigger = "turnleft",
		SubMaterialID = 11,
		Sprites = {
			{ width = 35, height = 35, pos = Vector(115.19,31.44,58.33), colorG = 100, colorB = 0, colorA = 50 },
		},
	},
	{
		Trigger = "main+brake", 
		SubMaterialID = 14,
		Sprites = {
			{  pos = Vector(115.19,-31.44,56.33), width = 35, height = 35, colorB = 200, colorA = 150 },
			{  pos = Vector(115.19,31.44,56.33), width = 35, height = 35, colorB = 200, colorA = 150 },
		},
	},
}

function ENT:OnSetupDataTables()
	self:AddDT( "Entity", "CommSeat" )
	self:AddDT( "Entity", "GunnerSeat" )
	self:AddDT( "Bool", "Hatch" )
	self:AddDT( "Int", "DoorMode" )
end

function ENT:InitWeapons()
	local COLOR_WHITE = Color(255,255,255,255)
	
	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/car_horn.png")
	weapon.Ammo = -1
	weapon.Delay = 0.5
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.Attack = function( ent ) end
	weapon.StartAttack = function( ent )
		if not IsValid( ent.BrdmSND ) then return end
		ent.BrdmSND:Play()
	end
	weapon.FinishAttack = function( ent )
		if not IsValid( ent.BrdmSND ) then return end
		ent.BrdmSND:Stop()
	end
	weapon.OnSelect = function( ent )
		if ent.SetTurretEnabled then
			ent:SetTurretEnabled( false )
		end
	end
	weapon.OnDeselect = function( ent )
		if ent.SetTurretEnabled then
			ent:SetTurretEnabled( true )
		end
	end
	weapon.OnThink = function( ent, active )
		ent:SetHeat( self.WEAPONS[1][ 1 ]._CurHeat or 0 )
	end
	self:AddWeapon( weapon, 1 )

    local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/driver_clop_hatch.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.OnThink = function( ent )
		local DoorMode = self:GetDoorMode()
		local TargetValue = DoorMode >= 1 and 1 or 0
		self.SDsm = isnumber( self.SDsm ) and (self.SDsm + math.Clamp((TargetValue - self.SDsm) * 5,-1,2) * FrameTime() ) or 0
		self:SetPoseParameter("hatch1", self.SDsm )
		self:SetPoseParameter("hatch2", self.SDsm )
	end

	weapon.StartAttack = function( ent )
		local T = CurTime()

		if (ent.NextDoor or 0) > T then return end

		local DoorMode = ent:GetDoorMode() + 1

		ent:SetDoorMode( DoorMode )
			
		if DoorMode == 1 then
			ent:EmitSound("lvs/vehicles/brdm/driver_clop.wav", 60, 80)
		end
			
		if DoorMode == 2 then
			ent:SetDoorMode( 0 )
			ent:EmitSound("lvs/vehicles/brdm/driver_clop.wav", 60, 80)
		end
	end
	self:AddWeapon( weapon )

	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/driver_visor_dobruja.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.OnSelect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base.CupolaHatch ) then return end
		if not IsValid( base ) then return end
		base.CupolaHatch:Open()
		base:EmitSound("lvs/vehicles/brdm/triplex_see_on.wav")
	end
	weapon.OnDeselect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base.CupolaHatch ) then return end
		if not IsValid( base ) then return end
		base.CupolaHatch:Close()
		base:EmitSound("lvs/vehicles/brdm/triplex_see_off.wav")
	end
	self:AddWeapon( weapon )

	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/hatch_open_dobruja.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.OnSelect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base.DriverHatch ) then return end
		if not IsValid( base ) then return end
		base.DriverHatch:Open()
		base.CupolaHatch:Open()
	end
	weapon.OnDeselect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base.DriverHatch ) then return end
		if not IsValid( base ) then return end
		base.DriverHatch:Close()
		base.CupolaHatch:Open()
	end
	self:AddWeapon( weapon )

	self:AddGunnerWeapons()
	self:AddCommWeapons()
end

function ENT:AddCommWeapons()
	local COLOR_WHITE = Color(255,255,255,255)

    local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/binoculars_dobruja.png")
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment( "pcam_zoom" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local Start = Muzzle.Pos

			local traceTurret = util.TraceLine( {
				start = Start,
				endpos = Start + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
			base:LVSPaintHitMarker( MuzzlePos2D )
		end
		
		local isZooming = ply:lvsKeyDown("ZOOM")
		
		if isZooming and not ent._binocularsZoomed then
			ent._binocularsZoomed = true
			base:EmitSound("lvs/vehicles/brdm/binoculars_on.wav")
		elseif not isZooming and ent._binocularsZoomed then
			ent._binocularsZoomed = false
			base:EmitSound("lvs/vehicles/brdm/binoculars_off.wav")
		end
		
		if not self:GetCommSeat():GetThirdPersonMode() and isZooming then
			if Muzzle then
				local traceTurret = util.TraceLine( {
					start = Muzzle.Pos,
					endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
					filter = ent:GetCrosshairFilterEnts()
				} )

				local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

				if (MuzzlePos2D.x > -X and MuzzlePos2D.x < X * 2) and (MuzzlePos2D.y > -Y and MuzzlePos2D.y < Y * 2) then
					local black = SIGHT_HALO
					local scope = SIGHT_BINOCULARS
					surface.SetMaterial( MarnalPackChemins.Material(black) )
					surface.SetDrawColor( 0, 0, 0, 255 )
					surface.DrawTexturedRect( MuzzlePos2D.x - 28160, MuzzlePos2D.y - 15840, 56320, 31680 )
				
					surface.SetMaterial( MarnalPackChemins.Material(scope) )
					surface.SetDrawColor( 0, 0, 0, 255 )
					surface.DrawTexturedRect( MuzzlePos2D.x - 600, MuzzlePos2D.y - 600, 1200, 1200 )
				else
					surface.SetDrawColor( 0, 0, 0, 255 )
					surface.DrawRect( 0, 0, X, Y )
				end
			end
		end
	end
	self:AddWeapon( weapon, 2 )
	
    local weapon = {}
    weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/radio.png")
    weapon.Ammo = -1
    weapon.Delay = 0.5
    weapon.HeatRateUp = 0
    weapon.HeatRateDown = 0
    weapon.UseableByAI = false
    weapon.Attack = function( ent ) end
    weapon.StartAttack = function( ent )
    local base = ent:GetVehicle()
    if not IsValid( base ) then return end
    if not IsValid( ent.RadioSND ) then
        ent.RadioSND = base:AddSoundEmitter( Vector(63.4893,-29.2239,61.0516), "lvs/vehicles/brdm/radio_loop.wav" )
        ent.RadioSND:SetSoundLevel( 30 )
        ent.RadioSND:SetParent( base )
    end
    ent.RadioSND:Play()
    end
    weapon.FinishAttack = function( ent )
        if not IsValid( ent.RadioSND ) then return end
        ent.RadioSND:Stop()
    end
    weapon.OnThink = function( ent, active )
        ent:SetHeat( 0 )
    end
    weapon.HudPaint = function( ent, X, Y, ply )
    local base = ent:GetVehicle()
    if not IsValid( base ) then return end
    local ID = base:LookupAttachment( "pcam_zoom" )

    local Muzzle = base:GetAttachment( ID )

    if Muzzle then
        local Start = Muzzle.Pos

        local traceTurret = util.TraceLine( {
            start = Start,
            endpos = Start + Muzzle.Ang:Forward() * 50000,
            filter = base:GetCrosshairFilterEnts()
        } )

        local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
        base:LVSPaintHitMarker( MuzzlePos2D )
    end
    
    local isZooming = ply:lvsKeyDown("ZOOM")
    
    if isZooming and not ent._binocularsZoomed then
        ent._binocularsZoomed = true
        base:EmitSound("lvs/vehicles/brdm/binoculars_on.wav")
    elseif not isZooming and ent._binocularsZoomed then
        ent._binocularsZoomed = false
        base:EmitSound("lvs/vehicles/brdm/binoculars_off.wav")
    end
    
    if not self:GetCommSeat():GetThirdPersonMode() and isZooming then
        if Muzzle then
            local traceTurret = util.TraceLine( {
                start = Muzzle.Pos,
                endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
                filter = ent:GetCrosshairFilterEnts()
            } )

            local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

            if (MuzzlePos2D.x > -X and MuzzlePos2D.x < X * 2) and (MuzzlePos2D.y > -Y and MuzzlePos2D.y < Y * 2) then
                local black = SIGHT_HALO
                local scope = SIGHT_BINOCULARS
                surface.SetMaterial( MarnalPackChemins.Material(black) )
                surface.SetDrawColor( 0, 0, 0, 255 )
                surface.DrawTexturedRect( MuzzlePos2D.x - 28160, MuzzlePos2D.y - 15840, 56320, 31680 )
            
                surface.SetMaterial( MarnalPackChemins.Material(scope) )
                surface.SetDrawColor( 0, 0, 0, 255 )
                surface.DrawTexturedRect( MuzzlePos2D.x - 600, MuzzlePos2D.y - 600, 1200, 1200 )
            else
                surface.SetDrawColor( 0, 0, 0, 255 )
                surface.DrawRect( 0, 0, X, Y )
            end
        end
    end
    end
    self:AddWeapon( weapon, 2 )

	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/hatch_open_dobruja.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.UseableByAI = false
	weapon.OnSelect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base.DriverHatch ) then return end
		if not IsValid( base ) then return end
		base.CommHatch:Open()
	end
	weapon.OnDeselect = function( ent, old, new  )
		local base = ent:GetVehicle()
		if not IsValid( base.DriverHatch ) then return end
		if not IsValid( base ) then return end
		base.CommHatch:Close()
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment( "pcam_zoom" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local Start = Muzzle.Pos

			local traceTurret = util.TraceLine( {
				start = Start,
				endpos = Start + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
--			base:ZoomFov = 30
			base:LVSPaintHitMarker( MuzzlePos2D )
		end
		
		local isZooming = ply:lvsKeyDown("ZOOM")
		
		if isZooming and not ent._binocularsZoomed then
			ent._binocularsZoomed = true
			base:EmitSound("lvs/vehicles/brdm/binoculars_on.wav")
		elseif not isZooming and ent._binocularsZoomed then
			ent._binocularsZoomed = false
			base:EmitSound("lvs/vehicles/brdm/binoculars_off.wav")
		end

		if not self:GetCommSeat():GetThirdPersonMode() and ply:lvsKeyDown("ZOOM") then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			if (MuzzlePos2D.x > -X and MuzzlePos2D.x < X * 2) and (MuzzlePos2D.y > -Y and MuzzlePos2D.y < Y * 2) then
				local black = SIGHT_HALO
				local scope = SIGHT_BINOCULARS
				surface.SetMaterial( MarnalPackChemins.Material(black) )
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawTexturedRect( MuzzlePos2D.x - 28160, MuzzlePos2D.y - 15840, 56320, 31680 )
			
				surface.SetMaterial( MarnalPackChemins.Material(scope) )
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawTexturedRect( MuzzlePos2D.x - 600, MuzzlePos2D.y - 600, 1200, 1200 )
			else
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawRect( 0, 0, X, Y )
			end
		end
	end
	self:AddWeapon( weapon, 2 )
end

function ENT:AddGunnerWeapons()
	local COLOR_WHITE = Color(255,255,255,255)

	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/vladimirov_htmg.png")
	weapon.Ammo = 500
	weapon.Clip = 50
    weapon.ReloadSpeed = 3
	weapon.Delay = 0.1
	weapon.HeatRateUp = 0.2
	weapon.HeatRateDown = 0.25
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread 	= Vector(0.015,0.015,0.015)
		bullet.TracerName = "lvs_tracer_yellow_small"
		bullet.EnableBallistics = true
		bullet.HullSize 	= 0
		bullet.Damage	= 75
		bullet.Force	= base.CannonArmorPenetration
		bullet.Force1km	= base.CannonArmorPenetration1km
		bullet.Velocity = 30000
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )
		
        local PhysObj = base:GetPhysicsObject()
        if IsValid( PhysObj ) then
            PhysObj:ApplyForceOffset( -bullet.Dir * 15000, bullet.Src )
        end

		ent:TakeAmmo( 1 )
	end
    weapon.StartAttack = function( ent )
        local base = ent:GetVehicle()
        if not IsValid( base ) then return end
        if not IsValid( base.SNDTurret ) then return end
        base.SNDTurret:Play()
    end

    weapon.FinishAttack = function( ent )
        local base = ent:GetVehicle()
        if not IsValid( base ) then return end
        if not IsValid( base.SNDTurret ) then return end
        base.SNDTurret:Stop()
        base:EmitSound("lvs/vehicles/brdm/kpvt_lastshot.wav")
    end
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/vehicles/brdm/kpvt_reload.wav") end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "muzzle" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()

			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			base:LVSPaintHitMarker( MuzzlePos2D )
		if not self:GetGunnerSeat():GetThirdPersonMode() and ply:lvsKeyDown("ZOOM") then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			if (MuzzlePos2D.x > -X and MuzzlePos2D.x < X * 2) and (MuzzlePos2D.y > -Y and MuzzlePos2D.y < Y * 2) then
				local black = SIGHT_HALO
				local scope = SIGHT_BRDM
				surface.SetMaterial( MarnalPackChemins.Material(black) )
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawTexturedRect( MuzzlePos2D.x - 28160, MuzzlePos2D.y - 15840, 56320, 31680 )
			
				surface.SetMaterial( MarnalPackChemins.Material(scope) )
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawTexturedRect( MuzzlePos2D.x - 600, MuzzlePos2D.y - 600, 1200, 1200 )
			else
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawRect( 0, 0, X, Y )
			end
		end
	end
	end
	weapon.OnOverheat = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		base:EmitSound("lvs/vehicles/brdm/kpvt_reload.wav")
	end
	self:AddWeapon( weapon, 3 )

	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/kalashnikov_tmg.png")
	weapon.Ammo = 2500
	weapon.Clip = 250
    weapon.ReloadSpeed = 3
	weapon.Delay = 0.1
	weapon.HeatRateUp = 0.1
	weapon.HeatRateDown = 0.20
	weapon.Attack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		local ID = base:LookupAttachment( "muzzle_coax" )

		local Muzzle = base:GetAttachment( ID )

		if not Muzzle then return end

		local bullet = {}
		bullet.Src 	= Muzzle.Pos
		bullet.Dir 	= Muzzle.Ang:Forward()
		bullet.Spread 	= Vector(0.015,0.015,0.015)
		bullet.TracerName = "lvs_tracer_yellow_small"
		bullet.EnableBallistics = true
		bullet.HullSize 	= 0
		bullet.Damage	= 25
		bullet.Force	= 80
		bullet.Velocity = 30000
		bullet.Attacker 	= ent:GetDriver()
		ent:LVSFireBullet( bullet )

		local effectdata = EffectData()
		effectdata:SetOrigin( bullet.Src )
		effectdata:SetNormal( bullet.Dir )
		effectdata:SetEntity( ent )
		util.Effect( "lvs_muzzle", effectdata )
		
        local PhysObj = base:GetPhysicsObject()
        if IsValid( PhysObj ) then
            PhysObj:ApplyForceOffset( -bullet.Dir * 5000, bullet.Src )
        end

		ent:TakeAmmo( 1 )
	end
	weapon.StartAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		if not IsValid( base.SNDTurretMG ) then return end
		base.SNDTurretMG:Play()
	end
	weapon.FinishAttack = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		if not IsValid( base.SNDTurretMG ) then return end
		base.SNDTurretMG:Stop()
		base:EmitSound("lvs/vehicles/brdm/pkt_lastshot.wav")
	end
	weapon.OnOverheat = function( ent ) ent:EmitSound("lvs/vehicles/brdm/mg_reload.wav") end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "muzzle" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()

			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			base:LVSPaintHitMarker( MuzzlePos2D )
		if not self:GetGunnerSeat():GetThirdPersonMode() and ply:lvsKeyDown("ZOOM") then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			if (MuzzlePos2D.x > -X and MuzzlePos2D.x < X * 2) and (MuzzlePos2D.y > -Y and MuzzlePos2D.y < Y * 2) then
				local black = SIGHT_HALO
				local scope = SIGHT_BRDM
				surface.SetMaterial( MarnalPackChemins.Material(black) )
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawTexturedRect( MuzzlePos2D.x - 28160, MuzzlePos2D.y - 15840, 56320, 31680 )
			
				surface.SetMaterial( MarnalPackChemins.Material(scope) )
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawTexturedRect( MuzzlePos2D.x - 600, MuzzlePos2D.y - 600, 1200, 1200 )
			else
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawRect( 0, 0, X, Y )
			end
		end
	end
	end
	weapon.OnOverheat = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		base:EmitSound("lvs/vehicles/brdm/mg_reload.wav")
	end
	self:AddWeapon( weapon, 3 )
	
	local flir = {}
	flir.Icon = Material("marnal_mrp/vehicles/lvs/weapons/tkn_1s_dobruja.png")
	flir.Ammo = -1
	flir.Delay = 0
	flir.HeatRateUp = 0
	flir.HeatRateDown = 0
	flir.UseableByAI = false
	flir.StartAttack = function( ent )
		local current = self:GetNWBool("FLIR", false)
		if current then
			self:SetNWBool("FLIR", false)
			self:EmitSound("lvs/vehicles/brdm/switch_off.mp3")
			self:EmitSound("lvs/vehicles/brdm/nv_off.wav")
		else
			self:SetNWBool("FLIR", true)
			self:EmitSound("lvs/vehicles/brdm/switch_on.mp3")
			self:EmitSound("lvs/vehicles/brdm/nv_on.wav")
		end
	end
	flir.OnThink = function( ent, active )
	end
flir.HudPaint = function( ent, X, Y, ply )
    local base = ent:GetVehicle()
    if not IsValid( base ) then return end

    local ID = base:LookupAttachment( "muzzle_coax" )
    local Muzzle = base:GetAttachment( ID )

    if Muzzle then
        local Start = Muzzle.Pos
        local traceTurret = util.TraceLine( {
            start = Start,
            endpos = Start + Muzzle.Ang:Forward() * 50000,
            filter = base:GetCrosshairFilterEnts()
        } )

        local MuzzlePos2D = traceTurret.HitPos:ToScreen() 
        base:PaintCrosshairCenter( MuzzlePos2D, COLOR_WHITE )
        base:LVSPaintHitMarker( MuzzlePos2D )
    end

    local ID2 = base:LookupAttachment( "muzzle" )
    local Muzzle2 = base:GetAttachment( ID2 )

    if Muzzle2 then
        local traceTurret2 = util.TraceLine( {
            start = Muzzle2.Pos,
            endpos = Muzzle2.Pos + Muzzle2.Ang:Forward() * 50000,
            filter = base:GetCrosshairFilterEnts()
        } )

        local MuzzlePos2D2 = traceTurret2.HitPos:ToScreen() 

        base:LVSPaintHitMarker( MuzzlePos2D2 )

        if not base:GetGunnerSeat():GetThirdPersonMode() and ply:lvsKeyDown("ZOOM") then
            local traceTurret3 = util.TraceLine( {
                start = Muzzle2.Pos,
                endpos = Muzzle2.Pos + Muzzle2.Ang:Forward() * 50000,
                filter = ent:GetCrosshairFilterEnts()
            } )

            local MuzzlePos2D3 = traceTurret3.HitPos:ToScreen() 

            if (MuzzlePos2D3.x > -X and MuzzlePos2D3.x < X * 2) and (MuzzlePos2D3.y > -Y and MuzzlePos2D3.y < Y * 2) then
                local black = SIGHT_HALO
                local scope = SIGHT_BRDM
                surface.SetMaterial( MarnalPackChemins.Material(black) )
                surface.SetDrawColor( 0, 0, 0, 255 )
                surface.DrawTexturedRect( MuzzlePos2D3.x - 28160, MuzzlePos2D3.y - 15840, 56320, 31680 )
            
                surface.SetMaterial( MarnalPackChemins.Material(scope) )
                surface.SetDrawColor( 0, 0, 0, 255 )
                surface.DrawTexturedRect( MuzzlePos2D3.x - 600, MuzzlePos2D3.y - 600, 1200, 1200 )
            else
                surface.SetDrawColor( 0, 0, 0, 255 )
                surface.DrawRect( 0, 0, X, Y )
            end
        end
    end
    end
	self:AddWeapon(flir, 3)

	local weapon = {}
	weapon.Icon = Material("marnal_mrp/vehicles/lvs/weapons/no_turn_dobruja.png")
	weapon.Ammo = -1
	weapon.Delay = 0
	weapon.HeatRateUp = 0
	weapon.HeatRateDown = 0
	weapon.OnSelect = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		if base.SetTurretEnabled then
			base:SetTurretEnabled( false )
		end
	end
	weapon.OnDeselect = function( ent )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end

		if base.SetTurretEnabled then
			base:SetTurretEnabled( true )
		end
	end
	weapon.HudPaint = function( ent, X, Y, ply )
		local base = ent:GetVehicle()
		if not IsValid( base ) then return end
		local ID = base:LookupAttachment(  "muzzle" )

		local Muzzle = base:GetAttachment( ID )

		if Muzzle then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = base:GetCrosshairFilterEnts()

			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			base:LVSPaintHitMarker( MuzzlePos2D )
		if not self:GetGunnerSeat():GetThirdPersonMode() and ply:lvsKeyDown("ZOOM") then
			local traceTurret = util.TraceLine( {
				start = Muzzle.Pos,
				endpos = Muzzle.Pos + Muzzle.Ang:Forward() * 50000,
				filter = ent:GetCrosshairFilterEnts()
			} )

			local MuzzlePos2D = traceTurret.HitPos:ToScreen() 

			if (MuzzlePos2D.x > -X and MuzzlePos2D.x < X * 2) and (MuzzlePos2D.y > -Y and MuzzlePos2D.y < Y * 2) then
				local black = SIGHT_HALO
				local scope = SIGHT_BRDM
				surface.SetMaterial( MarnalPackChemins.Material(black) )
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawTexturedRect( MuzzlePos2D.x - 28160, MuzzlePos2D.y - 15840, 56320, 31680 )
			
				surface.SetMaterial( MarnalPackChemins.Material(scope) )
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawTexturedRect( MuzzlePos2D.x - 600, MuzzlePos2D.y - 600, 1200, 1200 )
			else
				surface.SetDrawColor( 0, 0, 0, 255 )
				surface.DrawRect( 0, 0, X, Y )
			end
		end
	end
	end
	self:AddWeapon( weapon, 3 )
end
ENT.FastSteerActiveVelocity = 540
ENT.FastSteerAngleClamp = 11
ENT.MarnalDrivingCategory = "Véhicule léger blindé"

