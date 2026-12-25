-- oink.industries
-- lua source: lua/entities/glide_av8b_harrier_ii_naki_mgs2.lua
AddCSLuaFile()

if not Glide then return end

ENT.GlideCategory = "AV8B_Harrier_Pack"

ENT.Type = "anim"
ENT.Author = "Nakkitsunami"
ENT.Base = "base_glide_plane_vtol"
ENT.PrintName = "MGS2: Sons of Liberty"

ENT.MaxChassisHealth = 1500
ENT.VTOLTransitionTime = 2

DEFINE_BASECLASS( "base_glide_plane_vtol" )

function ENT:SetupDataTables()
    BaseClass.SetupDataTables( self )

    self:NetworkVar( "Bool", "FiringGun" )
end

if CLIENT then
    ENT.CameraOffset = Vector( -500, 0, 75 )
	
    ENT.StartSound = "glide/aircraft/start_4.wav"
    ENT.DistantSoundPath = "glide/aircraft/jet_stream.wav"

    ENT.PropSoundPath = "glide/aircraft/thrust_b11.wav"
    ENT.PropSoundVolume = 0.5
    ENT.PropSoundLevel = 90
    ENT.PropSoundMinPitch = 80
    ENT.PropSoundMaxPitch = 120

    ENT.EngineSoundPath = "glide/aircraft/jet_shamal_wind.wav"
    ENT.EngineSoundLevel = 90
    ENT.EngineSoundVolume = 0.4
    ENT.EngineSoundMinPitch = 103
    ENT.EngineSoundMaxPitch = 132

    ENT.ExhaustSoundPath = "glide/aircraft/distant_laser.wav"
    ENT.ExhaustSoundLevel = 90
    ENT.ExhaustSoundVolume = 0.5
    ENT.ExhaustSoundMinPitch = 55
    ENT.ExhaustSoundMaxPitch = 60

    ENT.ThrustSound = "glide/aircraft/thrust.wav"
    ENT.ThrustSoundMinPitch = 90
    ENT.ThrustSoundMaxPitch = 100
    ENT.ThrustSoundLowVolume = 0.3
    ENT.ThrustSoundHighVolume = 0.4

    ENT.StrobeLights = {
        { offset = Vector( -46.3, 179.6, 55.7-75 ), blinkTime = 0 },
        { offset = Vector( -46.3, -179.6, 55.7-75 ), blinkTime = 0.2 },
        { offset = Vector( -281.9, 0, 92.6-75 ), blinkTime = 0.4 },
    }

    function ENT:OnActivateMisc()
        BaseClass.OnActivateMisc( self )
		self:SetSequence( "landing_gear_down_idle" )
		self.hugeMetalFan = self:LookupBone( "huge_metal_fan" )
		self.nozzleFront = self:LookupBone( "nozzle_front" )
		self.nozzleBack = self:LookupBone( "nozzle_back" )
		
		self.wheel_front_bone = self:LookupBone( "wheel_front" )
		self.wheel_left_bone = self:LookupBone( "wheel_left" )
		self.wheel_right_bone = self:LookupBone( "wheel_right" )
		self.wheel_middle_bone = self:LookupBone( "wheel_middle" )
		
		self.get_wheels = self.wheels
		if not self.get_wheels then return end
		local wheel_positions = {
			front = Vector( 102.5, 0, -70 ),
			left = Vector( -53.9, 103.1, -57 ),
			right = Vector( -53.9, -103.1, -57 ),
			middle = Vector( -34.6, 0, -58 ),
		}

		self.airbrake_in = 0
		
		local accepted_distance = 50
		
		for k, v in pairs(self.get_wheels) do
			if IsValid(v) then
				if not self.wheel_front then
					if v:GetPos():Distance(self:LocalToWorld(wheel_positions.front)) < accepted_distance then
						self.wheel_front = v
					end
				end
				if not self.wheel_left then
					if v:GetPos():Distance(self:LocalToWorld(wheel_positions.left)) < accepted_distance then
						self.wheel_left = v
					end
				end
				if not self.wheel_right then
					if v:GetPos():Distance(self:LocalToWorld(wheel_positions.right)) < accepted_distance then
						self.wheel_right = v
					end
				end
				if not self.wheel_middle then
					if v:GetPos():Distance(self:LocalToWorld(wheel_positions.middle)) < accepted_distance then
						self.wheel_middle = v
					end
				end
			end
		end
    end

    ENT.ExhaustPositions = { Vector(), Vector(), Vector(), Vector() }

    local metal_fan_ang = Angle()
	local fan_ct = 0
	local spin_mult = 0
	local last_elevator = 0
	local front_suspension_height = 0
    local ExpDecay = Glide.ExpDecay
	
    function ENT:OnUpdateAnimations()
		self.airbrake_in = ExpDecay( self.airbrake_in, self:GetThrottle() < 0 and 1 or 0, 6, FrameTime() )
		
		local elevator = self:GetElevator() * 20
		local rudder = self:GetRudder() * 30
		local roll = self:GetAileron() * 20
        local vtol = self:GetVerticalFlight()
		local airbrake = Lerp(vtol,math.Clamp(self.airbrake_in * 45,0.5,45),-45)
		
		self:SetPoseParameter( "elevator_range", elevator )
		self:SetPoseParameter( "rudder_range", rudder )
		self:SetPoseParameter( "roll_range", roll )
		self:SetPoseParameter( "vtol_range", vtol * 82 )
		self:SetPoseParameter( "air_brake_range", airbrake )
		
		local delta = CurTime() - fan_ct
		fan_ct = CurTime()
		
		spin_mult = spin_mult + (self:IsEngineOn() and 0.3 or -0.1) * delta
		spin_mult = math.Clamp(spin_mult,0,1)
		
		metal_fan_ang[1] = metal_fan_ang[1] - 3600 * delta * spin_mult
		
		self:ManipulateBoneAngles( self.hugeMetalFan, metal_fan_ang )
		
		local front_suspension_height = math.Clamp(self:GetWheelOffset( 1 ) + 28,0,8)
		local middle_suspension_height = math.Clamp(self:GetWheelOffset( 2 ) + 24,0,4)
		local left_suspension_height = math.Clamp(self:GetWheelOffset( 3 ) + 28,0,8)
		local right_suspension_height = math.Clamp(self:GetWheelOffset( 4 ) + 28,0,8)
		
		self:SetPoseParameter("suspension_range_front", front_suspension_height)
		
		self:SetPoseParameter("suspension_range_middle", middle_suspension_height)
		
		self:SetPoseParameter("suspension_range_left", left_suspension_height)
		self:SetPoseParameter("suspension_range_right", right_suspension_height)
		
		local wheel_front_roll = self:GetWheelSpin( 1 )
		local wheel_middle_roll = self:GetWheelSpin( 2 )
		local wheel_left_roll = self:GetWheelSpin( 3 )
		local wheel_right_roll = self:GetWheelSpin( 4 )
		
		self:ManipulateBoneAngles( self.wheel_front_bone, Angle( 0, 0, -wheel_front_roll - 30 * front_suspension_height / 8 ) )
		self:ManipulateBoneAngles( self.wheel_left_bone, Angle( 0, 0, -wheel_left_roll*25/18 ) )
		self:ManipulateBoneAngles( self.wheel_right_bone, Angle( 0, 0, -wheel_right_roll*25/18 ) )
		self:ManipulateBoneAngles( self.wheel_middle_bone, Angle( 0, 0, -wheel_middle_roll ) )
		
        -- Update exhaust/engine fire offsets using the position of the "engine" bones
        local m = self:GetBoneMatrix( self.nozzleFront )
        if not m then return end
		
        local ang = m:GetAngles()
		
        local exhaustPositions = self.ExhaustPositions
		
        local up = ang:Up()
        local rt = ang:Right()
        local fw = ang:Forward()
		
        exhaustPositions[1] = self:WorldToLocal( m:GetTranslation() + fw * 43 + rt * 1.5 + up * -20 )
        exhaustPositions[2] = self:WorldToLocal( m:GetTranslation() - fw * 43 + rt * 1.5 + up * -20 )
		
		m = self:GetBoneMatrix( self.nozzleBack )
        
        ang = m:GetAngles()
		
        up = ang:Up()
        rt = ang:Right()
        fw = ang:Forward()
		
        exhaustPositions[3] = self:WorldToLocal( m:GetTranslation() + fw * 35 + rt * 0 + up * -10 )
        exhaustPositions[4] = self:WorldToLocal( m:GetTranslation() - fw * 35 + rt * 0 + up * -10 )
    end
	
	function ENT:OnUpdateMisc()
        BaseClass.OnUpdateMisc( self )

        local sounds = self.sounds

        if self:GetFiringGun() then
            if not sounds.gunFire then
                local gunFire = self:CreateLoopingSound( "gunFire", ")glide/weapons/mg_shoot_loop.wav", 95, self )
                gunFire:PlayEx( 1.0, 100 )
            end

        elseif sounds.gunFire then
            sounds.gunFire:Stop()
            sounds.gunFire = nil

            self:EmitSound( ")glide/weapons/mg_shoot_stop.wav", 95, 100, 1.0 )
        end
    end
	
	local Effect = util.Effect
    local EffectData = EffectData
	
    --- Override the base class `OnUpdateParticles` function.
    function ENT:OnUpdateParticles()
        local power = self:GetPower()
        local eff
		
		local m = self:GetBoneMatrix( self.nozzleFront )
		if not m then return end
		local _, to_ang = LocalToWorld(Vector(),Angle(-85,90,90),Vector(),m:GetAngles())
		
		--[[
		if power > 0.25 then
			for _, pos in ipairs( self.ExhaustPositions ) do
				
			end
		end
		--]]
			
        local health = self:GetEngineHealth()
        if health > 0.5 then return end

        local velocity = self:GetVelocity()
        local normal = -to_ang:Forward()

        health = math.Clamp( health * 255, 0, 255 )

        for _, pos in ipairs( self.ExhaustPositions ) do
            eff = EffectData()
            eff:SetOrigin( self:LocalToWorld( pos ) )
            eff:SetNormal( normal )
            eff:SetColor( health )
            eff:SetStart( velocity )
            eff:SetScale( 0.8 )
            Effect( "glide_damaged_exhaust", eff, true, true )
        end
    end
end

if SERVER then
    ENT.ChassisMass = 6340 -- 10000
    ENT.ChassisModel = "models/naki/vehicles/glide_av8b_harrier_ii.mdl"
    ENT.SpawnPositionOffset = Vector( 0, 0, 25 )
	ENT.SpawnAngleOffset = Angle( -5, 90, 0 )
    ENT.HasLandingGear = true
	
	ENT.CountermeasureCount = 0
	
	function ENT:GetSpawnColor()
        return Color( 255, 255, 255, 255 )
    end
	
	function ENT:OnLandingGearStateChange( _state )
		if _state == 1 or _state == 2 then
			self:SetSequence( "landing_gear_up" )
		elseif _state == 3 or _state == 0 then
			self:SetSequence( "landing_gear_down" )
		end
	end

    ENT.AngularDrag = Vector( -20, -18, -30 )

    ENT.ReverseTorque = 4000
    ENT.MaxReverseSpeed = -300

    ENT.HelicopterParams = {
        pushUpForce = 300,
        pitchForce = 1200,
        yawForce = 1800,
        rollForce = 1000,
        maxPitch = 55,
        maxRoll = 45,
        maxForwardDrag = 1000,
        pushForwardForce = 0,
        uprightForce = 1000
    }

    ENT.PlaneParams = {
        liftAngularDrag = Vector( -40, -45, -40 ), -- (Roll, pitch, yaw)
        liftForwardDrag = 0.1,
        liftSideDrag = 3,

        liftFactor = 0.2,
        maxSpeed = 2800,
        liftSpeed = 1800,
        controlSpeed = 1000,
		
        engineForce = 250,
        alignForce = 300,
		
        pitchForce = 3000,
        yawForce = 2000,
        rollForce = 6000
    }

    function ENT:CreateFeatures()
        self:CreateSeat( Vector( 175.8, 0, -16.5 ), nil, Vector( 200, 75, -75 ), true )
		self:CreateSeat( Vector( 130.6, 0, -4.5 ), nil, Vector( 160, 75, -75 ), true )
		
		self:SetBodygroup( 1, 1 ) -- tav8b variant
		self:SetBodygroup( 2, 0 ) -- gun pods on/off
		self:SetBodygroup( 3, 1 ) -- flares on/off
		self:SetBodygroup( 4, 0 ) -- wing mounts default/light/off
		self:SetBodygroup( 5, 1 ) -- inside load fuel/off
		self:SetBodygroup( 6, 0 ) -- middle load amraams/off
		self:SetBodygroup( 7, 0 ) -- outside load amraams/off
		self:SetSkin(2)
		
		self:CreateWeapon( "explosive_cannon", {
			FireDelay = 0.08,
			ProjectileOffsets = {
				Vector( 98, 24, 29-75 )
			}
		} )
		
		local missileOffsets = {
			Vector( 30, 128, 35-75 ),
			Vector( 30, -128, 35-75 ),
			Vector( 15, 159, 37-75 ),
			Vector( 15, -159, 37-75 ),
		}

		self:CreateWeapon( "homing_launcher", {
			MaxAmmo = 2,
			AmmoType = "missile",
			AmmoTypeShareCapacity = true,
			FireDelay = 1.0,
			ReloadDelay = 4.0,
			ProjectileOffsets = missileOffsets
		} )

		self:CreateWeapon( "missile_launcher", {
			MaxAmmo = 2,
			AmmoType = "missile",
			AmmoTypeShareCapacity = true,
			FireDelay = 1.0,
			ReloadDelay = 4.0,
			ProjectileOffsets = missileOffsets
		} )
		
        local wheelParams = {
            suspensionLength = 8+20,
            springStrength = 8000,
            springDamper = 30000,
            brakePower = 7000,
            sideTractionMultiplier = 850
        }

        -- Front
        wheelParams.steerMultiplier = 1
        self:CreateWheel( Vector( 102.4, 0, 4.4+20+wheelParams.suspensionLength-20-75 ), wheelParams )
		
        wheelParams.steerMultiplier = 0
        
		-- Middle
		wheelParams.suspensionLength = 4+20
		self:CreateWheel( Vector( -34.6, 0, 17+20+wheelParams.suspensionLength-20-75 ), wheelParams )
		
		wheelParams = {
            suspensionLength = 8+20,
            springStrength = 4000,
            springDamper = 20000,
            brakePower = 7000,
            sideTractionMultiplier = 850
        }
		-- Left
        self:CreateWheel( Vector( -53.9, 103.1, 18.2+20+wheelParams.suspensionLength-20-75 ), wheelParams )
		
		-- Right
        self:CreateWheel( Vector( -53.9, -103.1, 18.2+20+wheelParams.suspensionLength-20-75 ), wheelParams )
        
        self:ChangeWheelRadius( 25/2 )

        for _, w in ipairs( self.wheels ) do
            Glide.HideEntity( w, true )
        end
    end
	
    function ENT:OnWeaponStart( _, slotIndex )
        if slotIndex == 1 then
            self:SetFiringGun( true )
        end
    end

    function ENT:OnWeaponStop()
        self:SetFiringGun( false )
    end
end
