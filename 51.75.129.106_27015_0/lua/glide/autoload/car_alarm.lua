-- oink.industries
-- lua source: lua/glide/autoload/car_alarm.lua
--[[
    for other addons, Glide.ExtraDetails.Alarm:
        .Trigger( vehicle, cause )  -- server
        .Stop( vehicle )            -- server
        .IsActive( vehicle )        -- server

    hook: GlideExtraDetails_AlarmTriggered( vehicle, cause )
]]

if not Glide then return end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile( "glide_extra_details/core.lua" )
end

include( "glide_extra_details/core.lua" )

local ED = Glide.ExtraDetails

ED.Alarm = ED.Alarm or {}

local Alarm = ED.Alarm

local CVAR_ENABLED = ED.ServerConVar( "glide_extension_car_alarm", "1", "Locked cars have alarms.", 0, 1, true )
local CVAR_DURATION = ED.ServerConVar( "glide_extension_car_alarm_duration", "20", "How long an alarm goes for (seconds).", 3, 120 )
local CVAR_MODE = ED.ServerConVar( "glide_extension_car_alarm_mode", "1", "When the alarm is on: 0 any empty car, 1 locked, 2 parking brake on, 3 locked or parking brake on.", 0, 3 )

local SOUNDS = {
    "vehicles/car_alarm/car_alarm.wav",
    "vehicles/car_alarm/car_alarm2.wav",
    "vehicles/car_alarm/car_alarm3.wav",
    "vehicles/car_alarm/car_alarm4.wav"
}

local BUMP_DAMAGE = 12 -- crash damage below this is just a bump

if SERVER then
    local active = {}

    local function ModeAllows( vehicle )
        local mode = CVAR_MODE:GetInt()
        if mode == 0 then return true end

        local locked = vehicle.GetIsLocked and vehicle:GetIsLocked()
        local parked = vehicle:GetNWBool( "glide_parking_brake", false )

        if mode == 1 then return locked end
        if mode == 2 then return parked end

        return locked or parked
    end

    local function Armed( vehicle )
        if not CVAR_ENABLED:GetBool() then return false end
        if not ED.IsCar( vehicle ) or vehicle.hasExploded then return false end
        if not ED.IsEmpty( vehicle ) then return false end

        return ModeAllows( vehicle ) == true
    end

    local function StartSound( vehicle, a )
        a.sound = CreateSound( vehicle, a.snd )
        a.sound:SetSoundLevel( 85 )
        a.sound:Play()
    end

    function Alarm.Stop( vehicle )
        local a = active[vehicle]
        if not a then return end

        active[vehicle] = nil

        if a.sound then a.sound:FadeOut( 0.3 ) end

        if IsValid( vehicle ) and vehicle.SetTurnSignalState then
            vehicle:SetTurnSignalState( a.prevSignal or 0 )
        end
    end

    function Alarm.Trigger( vehicle, cause )
        if not Armed( vehicle ) then return false end

        local a = active[vehicle]
        local untilTime = CurTime() + CVAR_DURATION:GetFloat()

        if a then
            a.untilTime = untilTime
            return true
        end

        -- each car keeps the same alarm sound
        vehicle.EDAlarmSound = vehicle.EDAlarmSound or math.random( 1, #SOUNDS )

        a = {
            snd = SOUNDS[vehicle.EDAlarmSound],
            untilTime = untilTime,
            prevSignal = vehicle.GetTurnSignalState and vehicle:GetTurnSignalState() or 0
        }

        active[vehicle] = a
        StartSound( vehicle, a )

        if vehicle.SetTurnSignalState then
            vehicle:SetTurnSignalState( 3 )
        end

        hook.Run( "GlideExtraDetails_AlarmTriggered", vehicle, cause )

        return true
    end

    function Alarm.IsActive( vehicle )
        return active[vehicle] ~= nil
    end

    timer.Create( "GlideExtraDetails.Alarm", 0.25, 0, function()
        local now = CurTime()

        for vehicle, a in pairs( active ) do
            if not IsValid( vehicle ) then
                if a.sound then a.sound:Stop() end
                active[vehicle] = nil

            elseif now > a.untilTime or not ED.IsEmpty( vehicle ) or not CVAR_ENABLED:GetBool() or not ModeAllows( vehicle ) then
                Alarm.Stop( vehicle )
            end
        end
    end )

    hook.Add( "EntityTakeDamage", "GlideExtraDetails.Alarm", function( ent, dmginfo )
        if not ED.IsCar( ent ) or ( dmginfo:GetDamage() or 0 ) <= 0 then return end

        local attacker = dmginfo:GetAttacker()

        if dmginfo:IsDamageType( DMG_CRUSH ) then
            -- driving into a wall isn't a break-in
            if not IsValid( attacker ) or attacker == game.GetWorld() then return end
            if dmginfo:GetDamage() < BUMP_DAMAGE then return end
        end

        Alarm.Trigger( ent, "damage" )
    end, HOOK_LOW )

    hook.Add( "GlideExtraDetails_GlassStateChanged", "GlideExtraDetails.Alarm", function( vehicle, state, old )
        if state > old then Alarm.Trigger( vehicle, "glass" ) end
    end )

    hook.Add( "GlideExtraDetails_LightBroken", "GlideExtraDetails.Alarm", function( vehicle )
        Alarm.Trigger( vehicle, "light" )
    end )

    hook.Add( "GlideExtraDetails_SirenBroken", "GlideExtraDetails.Alarm", function( vehicle )
        Alarm.Trigger( vehicle, "siren" )
    end )

    hook.Add( "Glide_CanEnterLockedVehicle", "GlideExtraDetails.Alarm", function( ply, vehicle )
        if not CVAR_ENABLED:GetBool() then return end
        if Glide.CanLockVehicle and Glide.CanLockVehicle( ply, vehicle ) then return end

        Alarm.Trigger( vehicle, "break_in" )
    end )

    hook.Add( "Glide_OnEnterVehicle", "GlideExtraDetails.Alarm", function( _, vehicle )
        Alarm.Stop( vehicle )
    end )

    hook.Add( "EntityRemoved", "GlideExtraDetails.Alarm", function( ent )
        if active[ent] then Alarm.Stop( ent ) end
    end )
end

if CLIENT then
    local L = Glide.GetLanguageText

    list.Set( "GlideConfigExtensions", "#glide.extension.car_alarm", function( config, panel )
        if not ED.AdminOnly( panel ) then return end

        ED.Toggle( config, panel, L"misc.car_alarm.enabled", CVAR_ENABLED )
        -- combo rows in order, and the mode each one sets
        local modes = { 1, 2, 3, 0 }
        local current = 1

        for i, m in ipairs( modes ) do
            if m == CVAR_MODE:GetInt() then current = i end
        end

        StyledTheme.CreateFormCombo( panel, L"misc.car_alarm.mode", {
            L"misc.car_alarm.mode_locked",
            L"misc.car_alarm.mode_parked",
            L"misc.car_alarm.mode_locked_parked",
            L"misc.car_alarm.mode_always"
        }, current, function( index )
            ED.SetServerConVar( "glide_extension_car_alarm_mode", modes[index] or 1 )
        end )
        ED.Slider( config, panel, L"misc.car_alarm.duration", CVAR_DURATION, 3, 120 )
    end )
end

