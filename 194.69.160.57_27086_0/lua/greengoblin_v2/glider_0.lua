-- oink.industries
-- lua source: lua/greengoblin_v2/glider.lua
local Clamp = math.Clamp
local NormalizeAngle = math.NormalizeAngle
local sin = math.sin

local SOUND_GUN_LOOP = ")glide/weapons/mg_shoot_loop.wav"
local SOUND_GUN_STOP = ")glide/weapons/mg_shoot_stop.wav"
local ROCKET_MODEL = "models/greengoblin_v2/rocket.mdl"

local BASE_POSE = {
    ["ValveBiped.Bip01_L_Calf"] = Angle( 0, 45, 0 ),
    ["ValveBiped.Bip01_R_Calf"] = Angle( 0, 45, 0 ),
    ["ValveBiped.Bip01_L_Foot"] = Angle( 10, -90, 0 ),
    ["ValveBiped.Bip01_R_Foot"] = Angle( -12, -60, 0 )
}

local MOVING_BONES = {
    "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_Spine2",
    "ValveBiped.Bip01_Neck1", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_R_UpperArm",
    "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_R_Forearm"
}

--- Fills a Glide entity table with the shared Goblin glider behaviour.
-- @tparam table ENT Entity table being registered.
-- @tparam table cfg Model, seat, guns, rockets, exhausts and camera of this glider.
return function( ENT, cfg )
    local BaseClass = baseclass.Get( "base_glide_heli" )

    ENT.Type = "anim"
    ENT.Base = "base_glide_heli"
    ENT.MaxChassisHealth = 1000
    ENT.GliderConfig = cfg
    ENT.MainRotorOffset = Vector( 0, 0, 0 )
    ENT.TailRotorOffset = Vector( -20, 0, -6 )

    function ENT:SetupDataTables()
        BaseClass.SetupDataTables( self )

        self:NetworkVar( "Bool", "FiringGun" )
    end

    function ENT:GetFirstPersonOffset( _seatIndex, localEyePos )
        localEyePos[3] = localEyePos[3] + 45
        return localEyePos
    end

    function ENT:GetPlayerSitSequence( _seatIndex )
        return "drive_pd"
    end

    if CLIENT then
        local ExpDecay = Glide.ExpDecay
        local GetVolume = Glide.Config.GetVolume
        local spread = cfg.legSpread

        ENT.CameraOffset = cfg.camera
        ENT.StartSound = "glide/aircraft/start_4.wav"
        ENT.RotorBeatInterval = -1
        ENT.ExhaustPositions = cfg.exhausts

        ENT.CrosshairInfo = {
            { traceOrigin = Vector( cfg.guns[1][1], 0, cfg.guns[1][3] ) },
            { traceOrigin = Vector( cfg.rockets[1][1], 0, cfg.rockets[1][3] ), iconType = "square" }
        }

        function ENT:OnUpdateMisc()
            BaseClass.OnUpdateMisc( self )

            if self:GetFiringGun() then
                if not self.gunSound then
                    self.gunSound = CreateSound( self, SOUND_GUN_LOOP )
                    self.gunSound:SetSoundLevel( 90 )
                    self.gunSound:PlayEx( 0.8, 105 )
                end

                local t = RealTime()
                if t < ( self.nextGunFlash or 0 ) then return end

                self.nextGunFlash = t + 0.05

                local eff = EffectData()
                eff:SetEntity( self )
                eff:SetScale( 0.6 )
                eff:SetNormal( self:GetForward() )
                eff:SetAngles( self:GetAngles() )

                for _, pos in ipairs( cfg.guns ) do
                    eff:SetOrigin( self:LocalToWorld( pos ) )
                    util.Effect( "MuzzleEffect", eff, true, true )
                end

            elseif self.gunSound then
                self.gunSound:Stop()
                self.gunSound = nil
                self:EmitSound( SOUND_GUN_STOP, 90, 105, 0.8 )
            end
        end

        function ENT:OnDeactivateMisc()
            BaseClass.OnDeactivateMisc( self )

            if self.gunSound then
                self.gunSound:Stop()
                self.gunSound = nil
            end
        end

        function ENT:GetSeatBoneManipulations()
            local t = CurTime()

            if self.motionTime ~= t then
                local dt = t - ( self.motionTime or t )
                self.motionTime = t

                if dt > 0 and dt < 0.5 then
                    local yaw = self:GetAngles().y
                    local yawSpeed = NormalizeAngle( yaw - ( self.lastYaw or yaw ) ) / dt
                    local vel = self:WorldToLocal( self:GetPos() + self:GetVelocity() )

                    self.lastYaw = yaw
                    self.leanTurn = ExpDecay( self.leanTurn or 0, Clamp( -yawSpeed / 80, -1, 1 ), 5, dt )
                    self.leanForward = ExpDecay( self.leanForward or 0, Clamp( vel[1] / 1600, -0.4, 1 ), 3, dt )
                    self.leanClimb = ExpDecay( self.leanClimb or 0, Clamp( vel[3] / 500, -1, 1 ), 3, dt )
                end
            end

            local turn = self.leanTurn or 0
            local forward = self.leanForward or 0
            local climb = self.leanClimb or 0
            local breath = sin( t * 1.6 ) * ( 1 - Clamp( forward, 0, 1 ) )

            local pose = self.pilotPose

            if not pose then
                pose = table.Copy( BASE_POSE )

                for _, name in ipairs( MOVING_BONES ) do
                    pose[name] = Angle()
                end

                self.pilotPose = pose
            end

            pose["ValveBiped.Bip01_L_Thigh"]:SetUnpacked( -spread, -25, 0 )
            pose["ValveBiped.Bip01_R_Thigh"]:SetUnpacked( spread, -25, 0 )
            pose["ValveBiped.Bip01_Spine2"]:SetUnpacked( turn * 16 + breath * 1.5, 15 + forward * 18 - climb * 6, 0 )
            pose["ValveBiped.Bip01_Neck1"]:SetUnpacked( turn * 6, -10 - forward * 16 + climb * 4, 0 )
            pose["ValveBiped.Bip01_L_UpperArm"]:SetUnpacked( -40 - turn * 22 + breath * 3, -10 - forward * 20 + climb * 15, 0 )
            pose["ValveBiped.Bip01_R_UpperArm"]:SetUnpacked( 40 - turn * 22 - breath * 3, -10 - forward * 20 + climb * 15, 0 )
            pose["ValveBiped.Bip01_L_Forearm"]:SetUnpacked( 0, -35 + forward * 15, 0 )
            pose["ValveBiped.Bip01_R_Forearm"]:SetUnpacked( 0, -35 + forward * 15, 0 )

            return pose
        end

        function ENT:AllowFirstPersonMuffledSound()
            return false
        end

        function ENT:AllowWindSound()
            return true, 0.6
        end

        function ENT:OnTurnOff()
            self:EmitSound( "glide/aircraft/engine_fail_2.wav", 70, 110, 0.4 )
        end

        function ENT:OnActivateSounds()
            self:CreateLoopingSound( "thrust", "glide/aircraft/thrust.wav", 80 )
            self:CreateLoopingSound( "jet", "glide/helicopters/jet_2.wav", 72 )
            self:CreateLoopingSound( "exhaust", "glide/aircraft/exhaust_jet.wav", 78 )
        end

        function ENT:OnUpdateSounds()
            local sounds = self.sounds

            for _, snd in pairs( sounds ) do
                if not snd:IsPlaying() then
                    snd:PlayEx( 0, 1 )
                end
            end

            local vol = GetVolume( "aircraftVolume" )
            local power = Clamp( self:GetPower(), 0, 1.2 )
            local speed = Clamp( self:GetVelocity():Length() / 2000, 0, 1 )

            sounds.jet:ChangeVolume( Clamp( power, 0, 1 ) * 0.35 * vol )
            sounds.jet:ChangePitch( 70 + Clamp( power, 0, 1 ) * 30 + speed * 20 )

            sounds.exhaust:ChangeVolume( Clamp( power - 0.2, 0, 1 ) * ( 0.25 + speed * 0.5 ) * vol )
            sounds.exhaust:ChangePitch( 85 + speed * 30 )

            sounds.thrust:ChangeVolume( Clamp( power - 0.9, 0, 0.3 ) * 2 * vol )
            sounds.thrust:ChangePitch( 100 )
        end

        function ENT:OnUpdateParticles()
            local power = self:GetPower()
            local eff

            if power > 0.3 then
                eff = EffectData()
                eff:SetEntity( self )
                eff:SetAngles( self:GetForward():Angle() )
                eff:SetScale( cfg.flameScale )
                eff:SetRadius( 0.5 )
                eff:SetMagnitude( Clamp( ( power - 0.3 ) / 0.8, 0.2, 1 ) )

                for _, pos in ipairs( self.ExhaustPositions ) do
                    eff:SetOrigin( self:LocalToWorld( pos ) )
                    util.Effect( "glide_afterburner_flame", eff, true )
                end
            end

            local health = self:GetEngineHealth()
            if health > 0.5 then return end

            local velocity = self:GetVelocity()
            local normal = -self:GetForward()

            for _, pos in ipairs( self.ExhaustPositions ) do
                eff = EffectData()
                eff:SetOrigin( self:LocalToWorld( pos ) )
                eff:SetNormal( normal )
                eff:SetColor( Clamp( health * 255, 0, 255 ) )
                eff:SetMagnitude( power * 1000 )
                eff:SetStart( velocity )
                eff:SetScale( 0.5 )
                util.Effect( "glide_damaged_exhaust", eff, true, true )
            end
        end
    end

    if SERVER then
        ENT.ChassisMass = cfg.mass
        ENT.ChassisModel = cfg.model
        ENT.IsHeavyVehicle = false
        ENT.ExplosionRadius = 400

        ENT.MainRotorModel = ""
        ENT.MainRotorFastModel = ""
        ENT.TailRotorModel = ""
        ENT.TailRotorFastModel = ""

        ENT.AngularDrag = Vector( -10, -9, -4 )

        ENT.HelicopterParams = {
            turbulanceForce = 25,
            pushUpForce = 260,
            pitchForce = 520,
            yawForce = 260,
            rollForce = 650,
            pushForwardForce = 480,
            maxSpeed = 2600,
            uprightForce = 1200
        }

        function ENT:OnPostInitialize()
            BaseClass.OnPostInitialize( self )

            local phys = self:GetPhysicsObject()
            if not IsValid( phys ) then return end

            local inertia = Vector( 181, 346, 182 ) * ( cfg.mass / 250 )
            phys:SetInertia( inertia )
        end

        function ENT:OnTakeDamage( dmginfo )
            local inflictor = dmginfo:GetInflictor()

            if IsValid( inflictor ) and inflictor ~= self and inflictor:GetOwner() == self then
                return
            end

            BaseClass.OnTakeDamage( self, dmginfo )
        end

        function ENT:CreateFeatures()
            self:CreateSeat( cfg.seat, Angle( 0, 270, 0 ), Vector( 0, 90, 0 ), true )
            self.powerResponse = 0.8

            self:CreateWeapon( "base", {
                FireDelay = 0.07,
                Spread = 0.6,
                Damage = 18,
                TracerScale = 0.6,
                ProjectileOffsets = cfg.guns
            } )

            self:CreateWeapon( "homing_launcher", {
                AmmoType = "missile",
                MaxAmmo = 4,
                FireDelay = 0.8,
                ReloadDelay = 5,
                MissileModel = ROCKET_MODEL,
                MissileModelScale = 2.5,
                ProjectileOffsets = cfg.rockets
            } )
        end

        function ENT:OnWeaponFire( _weapon, slotIndex )
            if self:WaterLevel() > 2 then
                return false
            end

            if slotIndex == 1 then
                self:SetFiringGun( true )

                timer.Create( "goblin_glider_gun_" .. self:EntIndex(), 0.2, 1, function()
                    if IsValid( self ) then
                        self:SetFiringGun( false )
                    end
                end )
            else
                self:SetFiringGun( false )
            end

            return true
        end

        function ENT:OnWeaponStop()
            self:SetFiringGun( false )
        end

        function ENT:OnDriverExit()
            self:SetFiringGun( false )
            self:TurnOff()
        end

        function ENT:GetSpawnColor()
            return color_white
        end

        function ENT:OnSimulatePhysics( phys, dt, outLin, outAng, selfTbl )
            BaseClass.OnSimulatePhysics( self, phys, dt, outLin, outAng, selfTbl )

            if not self:IsEngineOn() or self:GetPower() < 0.3 or selfTbl.altitude < 25 then return end
            if math.abs( selfTbl.inputRoll or 0 ) > 0.1 then return end

            local target = ( selfTbl.inputYaw or 0 ) * 28
            outAng[1] = outAng[1] + ( target - self:GetAngles().r ) * 40 * phys:GetMass()
        end
    end
end

