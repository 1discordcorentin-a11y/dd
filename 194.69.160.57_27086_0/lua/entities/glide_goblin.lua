-- oink.industries
-- lua source: lua/entities/glide_goblin.lua
AddCSLuaFile()

if not Glide then
    ENT.Type = "anim"
    ENT.Base = "base_anim"
    ENT.Spawnable = false

    return
end

ENT.GlideCategory = "GoblinGlider"

ENT.Type = "anim"
ENT.Base = "base_glide_heli"
ENT.PrintName = "Goblin Glider"
ENT.IconOverride = "materials/entities/glide_goblin.png"

ENT.MaxChassisHealth = 1000

ENT.MainRotorOffset = Vector( 0, 0, 0 )
ENT.TailRotorOffset = Vector( -20, 0, -6 )

DEFINE_BASECLASS( "base_glide_heli" )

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
    ENT.CameraOffset = Vector( -230, 0, 75 )

    ENT.StartSound = "glide/aircraft/start_4.wav"
    ENT.RotorBeatInterval = -1

    ENT.ExhaustPositions = {
        Vector( -21, 0, -7 )
    }

    ENT.CrosshairInfo = {
        { traceOrigin = Vector( 31, 0, -12.5 ) },
        { traceOrigin = Vector( 35, 0, -14 ), iconType = "square" }
    }

    local CANONS = {
        Vector( 31, 13.5, -12.5 ),
        Vector( 31, -13.5, -12.5 )
    }

    function ENT:OnUpdateMisc()
        BaseClass.OnUpdateMisc( self )

        if self:GetFiringGun() then
            if not self.goblinGun then
                self.goblinGun = CreateSound( self, ")glide/weapons/mg_shoot_loop.wav" )
                self.goblinGun:SetSoundLevel( 90 )
                self.goblinGun:PlayEx( 0.8, 105 )
            end

            local t = RealTime()

            if t > ( self.goblinFlash or 0 ) then
                self.goblinFlash = t + 0.05

                local eff = EffectData()
                eff:SetEntity( self )
                eff:SetScale( 0.6 )

                for _, pos in ipairs( CANONS ) do
                    eff:SetOrigin( self:LocalToWorld( pos ) )
                    eff:SetNormal( self:GetForward() )
                    eff:SetAngles( self:GetAngles() )
                    util.Effect( "MuzzleEffect", eff, true, true )
                end
            end

        elseif self.goblinGun then
            self.goblinGun:Stop()
            self.goblinGun = nil
            self:EmitSound( ")glide/weapons/mg_shoot_stop.wav", 90, 105, 0.8 )
        end
    end

    function ENT:OnDeactivateMisc()
        BaseClass.OnDeactivateMisc( self )

        if self.goblinGun then
            self.goblinGun:Stop()
            self.goblinGun = nil
        end
    end

    local POSE_DATA = {
        ["ValveBiped.Bip01_L_Thigh"] = Angle( -24, -25, 0 ),
        ["ValveBiped.Bip01_R_Thigh"] = Angle( 24, -25, 0 ),
        ["ValveBiped.Bip01_L_Calf"] = Angle( 0, 45, 0 ),
        ["ValveBiped.Bip01_R_Calf"] = Angle( 0, 45, 0 ),
        ["ValveBiped.Bip01_L_Foot"] = Angle( 10, -90, 0 ),
        ["ValveBiped.Bip01_R_Foot"] = Angle( -12, -60, 0 ),
        ["ValveBiped.Bip01_Spine2"] = Angle( 0, 15, 0 ),
        ["ValveBiped.Bip01_Neck1"] = Angle( 0, -10, 0 ),
        ["ValveBiped.Bip01_L_UpperArm"] = Angle( -40, -10, 0 ),
        ["ValveBiped.Bip01_R_UpperArm"] = Angle( 40, -10, 0 ),
        ["ValveBiped.Bip01_L_Forearm"] = Angle( 0, -35, 0 ),
        ["ValveBiped.Bip01_R_Forearm"] = Angle( 0, -35, 0 )
    }

    local Clamp = math.Clamp
    local ExpDecay = Glide.ExpDecay
    local NormalizeAngle = math.NormalizeAngle
    local sin = math.sin

    function ENT:SuivreMouvement()
        local t = CurTime()
        if self.goblinT == t then return end

        local dt = t - ( self.goblinT or t )
        self.goblinT = t
        if dt <= 0 or dt > 0.5 then return end

        local lacet = self:GetAngles().y
        local vitLacet = NormalizeAngle( lacet - ( self.goblinLacet or lacet ) ) / dt
        self.goblinLacet = lacet

        local vel = self:WorldToLocal( self:GetPos() + self:GetVelocity() )

        self.goblinVirage = ExpDecay( self.goblinVirage or 0, Clamp( -vitLacet / 80, -1, 1 ), 5, dt )
        self.goblinAvance = ExpDecay( self.goblinAvance or 0, Clamp( vel[1] / 1600, -0.4, 1 ), 3, dt )
        self.goblinMontee = ExpDecay( self.goblinMontee or 0, Clamp( vel[3] / 500, -1, 1 ), 3, dt )
    end

    function ENT:GetSeatBoneManipulations()
        self:SuivreMouvement()

        local virage = self.goblinVirage or 0
        local avance = self.goblinAvance or 0
        local montee = self.goblinMontee or 0
        local respire = sin( CurTime() * 1.6 ) * ( 1 - Clamp( avance, 0, 1 ) )

        local p = POSE_DATA
        p["ValveBiped.Bip01_Spine2"] = Angle( virage * 16 + respire * 1.5, 15 + avance * 18 - montee * 6, 0 )
        p["ValveBiped.Bip01_Neck1"] = Angle( virage * 6, -10 - avance * 16 + montee * 4, 0 )
        p["ValveBiped.Bip01_L_UpperArm"] = Angle( -40 - virage * 22 + respire * 3, -10 - avance * 20 + montee * 15, 0 )
        p["ValveBiped.Bip01_R_UpperArm"] = Angle( 40 - virage * 22 - respire * 3, -10 - avance * 20 + montee * 15, 0 )
        p["ValveBiped.Bip01_L_Forearm"] = Angle( 0, -35 + avance * 15, 0 )
        p["ValveBiped.Bip01_R_Forearm"] = Angle( 0, -35 + avance * 15, 0 )

        return p
    end

    local HELICES = {
        { "helice_g", 1 },
        { "helice_d", -1 },
        { "helice_g2", -1.4 },
        { "helice_d2", 1.4 }
    }

    function ENT:OnUpdateAnimations()
        if not self.goblinHelices then
            self.goblinHelices = {}

            for i, h in ipairs( HELICES ) do
                self.goblinHelices[i] = { self:LookupBone( h[1] ), h[2] }
            end

            self.goblinRotation = 0
        end

        self:SuivreMouvement()

        local power = Clamp( self:GetPower(), 0, 1.2 )
        self.goblinRegime = ExpDecay( self.goblinRegime or 0, power, 1.5, FrameTime() )
        self.goblinRotation = ( self.goblinRotation + self.goblinRegime * 1600 * FrameTime() ) % 1800

        for _, h in ipairs( self.goblinHelices ) do
            if h[1] then
                self:ManipulateBoneAngles( h[1], Angle( 0, self.goblinRotation * h[2], 0 ), false )
            end
        end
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

    local GetVolume = Glide.Config.GetVolume

    function ENT:OnUpdateSounds()
        local sounds = self.sounds

        for _, snd in pairs( sounds ) do
            if not snd:IsPlaying() then
                snd:PlayEx( 0, 1 )
            end
        end

        local vol = GetVolume( "aircraftVolume" )
        local power = Clamp( self:GetPower(), 0, 1.2 )
        local vitesse = Clamp( self:GetVelocity():Length() / 2000, 0, 1 )

        sounds.jet:ChangeVolume( Clamp( power, 0, 1 ) * 0.35 * vol )
        sounds.jet:ChangePitch( 70 + Clamp( power, 0, 1 ) * 30 + vitesse * 20 )

        sounds.exhaust:ChangeVolume( Clamp( power - 0.2, 0, 1 ) * ( 0.25 + vitesse * 0.5 ) * vol )
        sounds.exhaust:ChangePitch( 85 + vitesse * 30 )

        sounds.thrust:ChangeVolume( Clamp( power - 0.9, 0, 0.3 ) * 2 * vol )
        sounds.thrust:ChangePitch( 100 )
    end

    local Effect = util.Effect
    local EffectData = EffectData

    function ENT:OnUpdateParticles()
        local power = self:GetPower()
        local eff

        if power > 0.3 then
            eff = EffectData()
            eff:SetEntity( self )
            eff:SetAngles( self:GetForward():Angle() )
            eff:SetScale( 0.22 )
            eff:SetRadius( 0.5 )
            eff:SetMagnitude( Clamp( ( power - 0.3 ) / 0.8, 0.2, 1 ) )

            for _, pos in ipairs( self.ExhaustPositions ) do
                eff:SetOrigin( self:LocalToWorld( pos ) )
                Effect( "glide_afterburner_flame", eff, true )
            end
        end

        local health = self:GetEngineHealth()
        if health > 0.5 then return end

        local velocity = self:GetVelocity()
        local normal = -self:GetForward()

        health = Clamp( health * 255, 0, 255 )

        for _, pos in ipairs( self.ExhaustPositions ) do
            eff = EffectData()
            eff:SetOrigin( self:LocalToWorld( pos ) )
            eff:SetNormal( normal )
            eff:SetColor( health )
            eff:SetMagnitude( power * 1000 )
            eff:SetStart( velocity )
            eff:SetScale( 0.5 )
            Effect( "glide_damaged_exhaust", eff, true, true )
        end
    end
end

if SERVER then
    ENT.ChassisMass = 250
    ENT.ChassisModel = "models/fritas/glider.mdl"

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

        if IsValid( phys ) then
            local inertie = phys:GetInertia()
            inertie[2] = inertie[2] * 4
            phys:SetInertia( inertie )
        end
    end

    function ENT:OnTakeDamage( dmginfo )
        local inflictor = dmginfo:GetInflictor()

        if IsValid( inflictor ) and inflictor ~= self and inflictor:GetOwner() == self then
            return
        end

        BaseClass.OnTakeDamage( self, dmginfo )
    end

    function ENT:CreateFeatures()
        self:CreateSeat( Vector( 8.5, 0, -21 ), Angle( 0, 270, 0 ), Vector( 0, 90, 0 ), true )
        self.powerResponse = 0.8

        self:CreateWeapon( "base", {
            FireDelay = 0.07,
            Spread = 0.6,
            Damage = 18,
            TracerScale = 0.6,
            ProjectileOffsets = {
                Vector( 31, 13.5, -12.5 ),
                Vector( 31, -13.5, -12.5 )
            }
        } )

        self:CreateWeapon( "homing_launcher", {
            AmmoType = "missile",
            MaxAmmo = 4,
            FireDelay = 0.8,
            ReloadDelay = 5,
            MissileModelScale = 0.6,
            ProjectileOffsets = {
                Vector( 35, 32, -14 ),
                Vector( 35, -32, -14 )
            }
        } )
    end

    function ENT:OnWeaponFire( _weapon, slotIndex )
        if self:WaterLevel() > 2 then
            return false
        end

        if slotIndex == 1 then
            self:SetFiringGun( true )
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
        return Color( 255, 255, 255, 255 )
    end

    function ENT:OnSimulatePhysics( phys, dt, outLin, outAng, selfTbl )
        BaseClass.OnSimulatePhysics( self, phys, dt, outLin, outAng, selfTbl )

        if not self:IsEngineOn() or self:GetPower() < 0.3 or selfTbl.altitude < 25 then return end
        if math.abs( selfTbl.inputRoll or 0 ) > 0.1 then return end

        local cible = ( selfTbl.inputYaw or 0 ) * 28
        local roulis = self:GetAngles().r
        outAng[1] = outAng[1] + ( cible - roulis ) * 40 * phys:GetMass()
    end
end

