-- oink.industries
-- lua source: lua/glide/autoload/rotor_wash.lua
if not Glide then return end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile( "glide_extra_details/core.lua" )
end

include( "glide_extra_details/core.lua" )

local ED = Glide.ExtraDetails

local CVAR_ENABLED = ED.ServerConVar( "glide_extension_rotorwash", "1", "Helicopter rotor wash pushes light props around.", 0, 1, true )
local CVAR_RADIUS = ED.ServerConVar( "glide_extension_rotorwash_radius", "400", "Radius of the rotor wash on the ground.", 100, 1500 )
local CVAR_MAXMASS = ED.ServerConVar( "glide_extension_rotorwash_maxmass", "90", "Heaviest prop it pushes.", 1, 2000 )
local CVAR_FORCE = ED.ServerConVar( "glide_extension_rotorwash_force", "600", "Prop push force.", 0, 8000 )
local CVAR_WIND = ED.ServerConVar( "glide_extension_rotorwash_wind", "300", "Wind strength while a helicopter hovers low (ropes, swaying props; map-wide).", 0, 1000 )
local CVAR_RATE = ED.ServerConVar( "glide_extension_rotorwash_rate", "0.10", "Update interval (seconds).", 0.02, 1 )
local CVAR_SHAKE = ED.ServerConVar( "glide_extension_rotorwash_shake", "1", "Screens shake a little near a low helicopter.", 0, 1 )

local HEIGHT_FACTOR = 3 -- reaches the ground from up to radius * this

if SERVER then
    local helis = {}

    local function IsHeli( ent )
        return ED.IsGlideVehicle( ent ) and ent.VehicleType == Glide.VEHICLE_TYPE.HELICOPTER
    end

    local function RotorPower( heli )
        if heli.hasExploded then return 0 end

        local power = heli.GetPower and heli:GetPower() or 0

        if not IsValid( heli.rotorWash ) and power < 0.3 then return 0 end

        return math.Clamp( power, 0, 1 )
    end

    local function GroundBelow( heli, radius )
        local offset = heli.MainRotorOffset
        local rotorPos = isvector( offset ) and heli:LocalToWorld( offset ) or heli:WorldSpaceCenter()
        local reach = radius * HEIGHT_FACTOR

        local tr = util.TraceLine( {
            start = rotorPos,
            endpos = rotorPos - Vector( 0, 0, reach ),
            filter = function( ent ) return ED.VehicleOf( ent ) ~= heli end,
            mask = MASK_SOLID_BRUSHONLY + MASK_WATER
        } )

        if not tr.Hit then return nil, 0 end

        return tr.HitPos, ( 1 - tr.Fraction ) ^ 1.5
    end

    local function Push( phys, dir, force, frac, massScale )
        phys:Wake()
        phys:ApplyForceCenter( ( dir * force + Vector( 0, 0, force * 0.05 ) ) * frac * massScale )
        phys:AddAngleVelocity( VectorRand() * ( 15 * frac * massScale ) )
    end

    local function PushOne( e, ground, radius, maxMass, force )
        if not IsValid( e ) or e:IsPlayer() or e:IsNPC() or e:IsNextBot() or e:IsVehicle() then return end
        if ED.VehicleOf( e ) then return end

        local center = e:WorldSpaceCenter()
        local frac = 1 - center:Distance( ground ) / radius
        if frac <= 0 then return end

        local dir = center - ground
        dir.z = 0

        if dir:LengthSqr() < 1 then
            dir = VectorRand()
            dir.z = 0
        end

        dir:Normalize()

        local count = e:GetPhysicsObjectCount()

        if e:GetClass() == "prop_ragdoll" and count > 1 then
            for i = 0, count - 1 do
                local phys = e:GetPhysicsObjectNum( i )

                if IsValid( phys ) and phys:IsMoveable() then
                    Push( phys, dir, force, frac, math.Clamp( 1 - phys:GetMass() / maxMass, 0.05, 1 ) )
                end
            end

            return
        end

        local phys = e:GetPhysicsObject()
        if not IsValid( phys ) or not phys:IsMoveable() then return end

        local mass = phys:GetMass()

        if mass > 0 and mass <= maxMass then
            Push( phys, dir, force, frac, math.Clamp( 1 - mass / maxMass, 0.05, 1 ) )
        end
    end

    local function PushAround( ground, radius, maxMass, force )
        for _, e in ipairs( ents.FindInSphere( ground, radius ) ) do
            PushOne( e, ground, radius, maxMass, force )
        end
    end

    -- source only has one wind for the whole map, so this uses the map's env_wind or makes one
    local windEnt, windOwned, windOriginal
    local windLevel = 0

    local function GetWind()
        if IsValid( windEnt ) then return windEnt end

        local existing = ents.FindByClass( "env_wind" )[1]

        if IsValid( existing ) then
            windEnt, windOwned = existing, false

            local kv = existing:GetKeyValues() or {}

            windOriginal = {
                minwind = kv.minwind or 0, maxwind = kv.maxwind or 0,
                mingust = kv.mingust or 0, maxgust = kv.maxgust or 0
            }

            return windEnt
        end

        local wind = ents.Create( "env_wind" )
        if not IsValid( wind ) then return end

        wind:SetPos( vector_origin )
        wind:SetAngles( Angle( 0, math.random( 0, 360 ), 0 ) )

        for k, v in pairs( { minwind = 0, maxwind = 0, mingust = 0, maxgust = 0, mingustdelay = 0.2, maxgustdelay = 0.6, gustduration = 0.2, gustdirchange = 10 } ) do
            wind:SetKeyValue( k, tostring( v ) )
        end

        wind:Spawn()
        wind:Activate()

        windEnt, windOwned, windOriginal = wind, true, { minwind = 0, maxwind = 0, mingust = 0, maxgust = 0 }

        return windEnt
    end

    local function SetWind( strength )
        -- keyvalues are networked, skip tiny changes
        if math.abs( strength - windLevel ) < 5 and not ( strength == 0 and windLevel > 0 ) then return end
        windLevel = strength

        local wind = GetWind()
        if not wind then return end

        local o = windOriginal

        wind:SetKeyValue( "minwind", tostring( math.max( tonumber( o.minwind ) or 0, strength * 0.6 ) ) )
        wind:SetKeyValue( "maxwind", tostring( math.max( tonumber( o.maxwind ) or 0, strength ) ) )
        wind:SetKeyValue( "mingust", tostring( math.max( tonumber( o.mingust ) or 0, strength * 0.2 ) ) )
        wind:SetKeyValue( "maxgust", tostring( math.max( tonumber( o.maxgust ) or 0, strength * 0.35 ) ) )
    end

    local function Track( ent )
        if IsHeli( ent ) then helis[ent] = true end
    end

    hook.Add( "OnEntityCreated", "Glide.Extension.RotorWash.TrackHelis", function( ent )
        timer.Simple( 0, function()
            if IsValid( ent ) then Track( ent ) end
        end )
    end )

    for _, ent in ipairs( ents.GetAll() ) do Track( ent ) end

    hook.Add( "EntityRemoved", "Glide.Extension.RotorWash.Cleanup", function( ent )
        helis[ent] = nil
    end )

    local function WashFrom( heli, radius, maxMass, force, rate )
        local power = RotorPower( heli )
        if power <= 0 then return 0 end

        local ground, reach = GroundBelow( heli, radius )
        if not ground or reach <= 0 then return 0 end

        local strength = power * reach

        PushAround( ground, radius, maxMass, force * strength )

        if CVAR_SHAKE:GetBool() then
            util.ScreenShake( ground, 1.5 * strength, 8, rate * 1.6, radius * 1.25 )
        end

        return strength
    end

    local nextUpdate = 0

    hook.Add( "Think", "Glide.Extension.RotorWash.ServerPush", function()
        local now = CurTime()
        if now < nextUpdate then return end

        local rate = math.Clamp( CVAR_RATE:GetFloat(), 0.02, 1 )
        nextUpdate = now + rate

        if not CVAR_ENABLED:GetBool() then
            if windLevel > 0 then SetWind( 0 ) end
            return
        end

        local radius = CVAR_RADIUS:GetFloat()
        local maxMass = CVAR_MAXMASS:GetFloat()
        local force = CVAR_FORCE:GetFloat()
        local strongest = 0

        for heli in pairs( helis ) do
            if IsValid( heli ) then
                strongest = math.max( strongest, WashFrom( heli, radius, maxMass, force, rate ) )
            else
                helis[heli] = nil
            end
        end

        SetWind( CVAR_WIND:GetFloat() * strongest )
    end )
end

if CLIENT then
    local L = Glide.GetLanguageText

    list.Set( "GlideConfigExtensions", "#glide.extension.rotorwash", function( config, panel )
        if not ED.AdminOnly( panel ) then return end

        ED.Toggle( config, panel, L"misc.rotorwash.enabled", CVAR_ENABLED )
        ED.Slider( config, panel, L"misc.rotorwash.radius", CVAR_RADIUS, 100, 1500 )
        ED.Slider( config, panel, L"misc.rotorwash.force", CVAR_FORCE, 0, 8000 )
        ED.Slider( config, panel, L"misc.rotorwash.max_mass", CVAR_MAXMASS, 1, 2000 )
        ED.Slider( config, panel, L"misc.rotorwash.wind", CVAR_WIND, 0, 1000 )
        ED.Toggle( config, panel, L"misc.rotorwash.shake", CVAR_SHAKE )

        local label = StyledTheme.CreateFormLabel( panel, L"settings.rotorwash.client_wind" )
        label:SetContentAlignment( 5 )
    end )
end

