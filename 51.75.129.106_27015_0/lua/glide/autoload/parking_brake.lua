-- oink.industries
-- lua source: lua/glide/autoload/parking_brake.lua
if not Glide then return end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile( "glide_extra_details/core.lua" )
end

include( "glide_extra_details/core.lua" )

local ED = Glide.ExtraDetails

local ACTION_PBRAKE = "parking_brake"
local SOUND_TOGGLE = "vehicles/handbrake_parking.wav"
local SOUND_ALARM = "vehicles/handbrake_alarm.wav"
local ICON = "glide/extensions/icons/parking_brake.png"
local NW_PBRAKE = "glide_parking_brake"

local DOUBLE_TAP_WINDOW = 0.30
local ALARM_SPEED = 35
local REST_SPEED = 4
local REST_ANGSPEED = 10

local ALLOWED_TYPE = {
    [Glide.VEHICLE_TYPE.CAR] = true,
    [Glide.VEHICLE_TYPE.MOTORCYCLE] = true
}

Glide.AddInputAction( "general_controls", ACTION_PBRAKE, KEY_SPACE )

local CVAR_ENABLED = ED.ServerConVar( "glide_extension_parking_brake", "1", "Enables parking brake extension for Glide.", 0, 1, true )
local CVAR_ROUGH_DRIVING = ED.ServerConVar( "glide_extension_parking_brake_rough_driving", "1", "The brake drags when driving with it on (0/1).", 0, 1 )
local CVAR_DRIVE_RESIST = ED.ServerConVar( "glide_extension_parking_brake_drive_resist", "0.27", "How hard it drags when driving with it on (0..1).", 0, 1 )
local CVAR_ALARM = ED.ServerConVar( "glide_extension_parking_brake_alarm", "1", "Warning sound while driving with the parking brake on (0/1).", 0, 1 )
local CVAR_GROUND_DIST = ED.ServerConVar( "glide_extension_parking_brake_ground_dist", "20", "How far below the chassis counts as on the ground (for vehicles without wheel info).", 5, 250 )
local CVAR_IMPACT_COOLDOWN = ED.ServerConVar( "glide_extension_parking_brake_impact_cooldown", "1.0", "After something moves the parked vehicle, wait this long before putting it to rest again.", 0, 5 )

local function Allowed( ent )
    return ED.IsGlideVehicle( ent ) and ALLOWED_TYPE[ent.VehicleType] == true
end

local function IsBrakeOn( ent )
    return ent:GetNWBool( NW_PBRAKE, false )
end

if SERVER then
    local function IsGrounded( ent, selfTbl )
        local count = selfTbl and selfTbl.groundedCount

        if isnumber( count ) then
            return count >= math.min( 2, #( selfTbl.wheels or {} ) )
        end

        local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
        local z = mins.z + 4
        local dist = CVAR_GROUND_DIST:GetFloat()

        for _, lp in ipairs( { Vector( 0, 0, z ), Vector( mins.x, mins.y, z ), Vector( maxs.x, maxs.y, z ) } ) do
            local start = ent:LocalToWorld( lp )
            local tr = util.TraceLine( { start = start, endpos = start - Vector( 0, 0, dist ), filter = ent, mask = MASK_SOLID } )

            if tr.Hit and tr.HitNormal.z > 0.55 then return true end
        end

        return false
    end

    local function SetBrake( ent, state )
        ent:SetNWBool( NW_PBRAKE, state == true )
        ent:EmitSound( SOUND_TOGGLE, 70, 100, 1, CHAN_AUTO )
        ent.EDPBNoRestUntil = 0
    end

    -- only when it changes, SetInputBool wakes the physics
    local function HoldHandbrake( ent, hold )
        local bools = ent.inputBools and ent.inputBools[1]
        local current = bools and bools.handbrake == true

        if current ~= hold and ent.SetInputBool then
            ent:SetInputBool( 1, "handbrake", hold )
        end
    end

    local function Park( ent, selfTbl )
        HoldHandbrake( ent, true )

        local phys = ent:GetPhysicsObject()
        if not IsValid( phys ) or phys:IsAsleep() then return end

        if ent:IsPlayerHolding() then
            ent.EDPBNoRestUntil = CurTime() + CVAR_IMPACT_COOLDOWN:GetFloat()
            return
        end

        if CurTime() < ( ent.EDPBNoRestUntil or 0 ) then return end

        if phys:GetVelocity():Length() > REST_SPEED or phys:GetAngleVelocity():Length() > REST_ANGSPEED then
            return
        end

        if not IsGrounded( ent, selfTbl ) then return end

        -- asleep it won't creep down slopes, and anything hitting it still wakes it
        phys:Sleep()
    end

    local function Drag( ent, selfTbl, dt )
        if not CVAR_ROUGH_DRIVING:GetBool() then return end

        local strength = math.Clamp( CVAR_DRIVE_RESIST:GetFloat(), 0, 1 )
        if strength <= 0 or not IsGrounded( ent, selfTbl ) then return end

        local phys = ent:GetPhysicsObject()
        if not IsValid( phys ) then return end

        -- only along the car, so steering and falling feel the same
        local forward = ent:GetForward()
        local speed = phys:GetVelocity():Dot( forward )
        local slow = math.Clamp( strength * 6.5 * dt, 0, 1 )

        phys:ApplyForceCenter( forward * ( -speed * slow * phys:GetMass() ) )
    end

    local function OnSeatInput( self, seatIndex, action, pressed )
        if action ~= ACTION_PBRAKE then return end
        if not pressed or seatIndex ~= 1 or not CVAR_ENABLED:GetBool() then return true end

        local now = CurTime()
        local last = self.EDPBLastTap or 0
        self.EDPBLastTap = now

        if now - last <= DOUBLE_TAP_WINDOW then
            self.EDPBLastTap = 0
            SetBrake( self, not IsBrakeOn( self ) )
        end

        return true
    end

    local function OnPostThink( self, dt, selfTbl )
        if not CVAR_ENABLED:GetBool() or not IsBrakeOn( self ) then
            if self.EDPBHolding then
                self.EDPBHolding = nil
                if not IsValid( self:GetDriver() ) then HoldHandbrake( self, false ) end
            end

            return
        end

        if IsValid( self:GetDriver() ) then
            Drag( self, selfTbl, dt )
        else
            self.EDPBHolding = true
            Park( self, selfTbl )
        end
    end

    local function OnDriverEnter( self )
        if self.EDPBHolding then
            self.EDPBHolding = nil
            HoldHandbrake( self, false )
        end
    end

    local function Wrap( ent, name, after )
        local original = ent[name]

        ent[name] = function( self, ... )
            local a, b, c, d

            if original then a, b, c, d = original( self, ... ) end

            after( self, ... )

            return a, b, c, d
        end
    end

    local function Setup( ent )
        if not Allowed( ent ) or ent.EDPBWrapped then return end
        ent.EDPBWrapped = true

        local originalInput = ent.OnSeatInput

        ent.OnSeatInput = function( self, seatIndex, action, pressed, ... )
            if action == ACTION_PBRAKE then
                return OnSeatInput( self, seatIndex, action, pressed )
            end

            if originalInput then
                return originalInput( self, seatIndex, action, pressed, ... )
            end
        end

        Wrap( ent, "OnPostThink", OnPostThink )
        Wrap( ent, "OnDriverEnter", OnDriverEnter )

        if ent:GetNWBool( NW_PBRAKE, nil ) == nil then
            ent:SetNWBool( NW_PBRAKE, false )
        end
    end

    hook.Add( "OnEntityCreated", "Glide.Extension.ParkingBrake", function( ent )
        timer.Simple( 0, function()
            if IsValid( ent ) then Setup( ent ) end
        end )
    end )

    for _, ent in ipairs( ents.GetAll() ) do
        Setup( ent )
    end

    ED.OnDupe( "parking_brake", function( ent )
        return Allowed( ent ) and IsBrakeOn( ent ) or nil
    end, function( ent, on )
        if on == true and Allowed( ent ) then ent:SetNWBool( NW_PBRAKE, true ) end
    end )
end

if CLIENT then
    local L = Glide.GetLanguageText

    local alarm

    hook.Add( "Think", "Glide.Extension.ParkingBrake.Alarm", function()
        local vehicle = Glide.currentVehicle
        local want = CVAR_ENABLED:GetBool() and CVAR_ALARM:GetBool() and IsValid( vehicle ) and Allowed( vehicle )
            and IsBrakeOn( vehicle ) and vehicle:GetVelocity():Length() > ALARM_SPEED

        if want then
            if not alarm then
                alarm = CreateSound( LocalPlayer(), SOUND_ALARM )
                alarm:SetSoundLevel( 0 )
                alarm:PlayEx( 0.6, 100 )
            end
        elseif alarm then
            alarm:FadeOut( 0.2 )
            alarm = nil
        end
    end )

    local colorOn = Color( 255, 60, 40 )
    local colorOff = Color( 60, 60, 60 )

    local function SeatbeltIconShown( vehicle )
        local cvar = GetConVar( "glide_extension_seatbelt" )
        return cvar and cvar:GetBool() and vehicle.VehicleType == Glide.VEHICLE_TYPE.CAR
    end

    local function DrawIcon( self, screenW, screenH )
        if not CVAR_ENABLED:GetBool() or not Glide.Config.showHUD then return end

        local size = math.floor( screenH * 0.3 )
        local x = screenW - size - ( self.EDPlayerListWidth or 0 ) - math.floor( screenH * 0.01 )
        local y = screenH - size - math.floor( screenH * 0.03 )
        local iconSize = size * 0.11
        local slot = SeatbeltIconShown( self ) and 3 or 2

        Glide.DrawIcon( x + size - iconSize * slot, y + size - iconSize * 0.5, ICON, iconSize, IsBrakeOn( self ) and colorOn or colorOff )
    end

    local function SetupHUD( ent )
        if not Allowed( ent ) or ent.EDPBHudWrapped then return end
        if not isfunction( ent.DrawVehicleHUD ) then return end

        ent.EDPBHudWrapped = true

        -- the hud shifts with the passenger list's width
        local list = ent.DrawPlayerListHUD

        if isfunction( list ) then
            ent.DrawPlayerListHUD = function( self, ... )
                local w = list( self, ... )
                self.EDPlayerListWidth = w
                return w
            end
        end

        local draw = ent.DrawVehicleHUD

        ent.DrawVehicleHUD = function( self, screenW, screenH, ... )
            local a, b, c = draw( self, screenW, screenH, ... )
            DrawIcon( self, screenW, screenH )
            return a, b, c
        end
    end

    hook.Add( "OnEntityCreated", "Glide.Extension.ParkingBrake.HUD", function( ent )
        timer.Simple( 0.2, function()
            if IsValid( ent ) then SetupHUD( ent ) end
        end )
    end )

    list.Set( "GlideConfigExtensions", "#glide.extension.parking_brake", function( config, panel )
        if not ED.AdminOnly( panel ) then return end

        ED.Toggle( config, panel, L"misc.parking_brake.enabled", CVAR_ENABLED )
        ED.Toggle( config, panel, L"misc.parking_brake.alarm", CVAR_ALARM )
        ED.Toggle( config, panel, L"misc.parking_brake.rough_driving", CVAR_ROUGH_DRIVING )
        ED.Slider( config, panel, L"misc.parking_brake.resist_strength", CVAR_DRIVE_RESIST, 0, 1, 2 )

        local label = StyledTheme.CreateFormLabel( panel, L"settings.parking_brake.resistance_help" )
        label:SetContentAlignment( 5 )
    end )
end

