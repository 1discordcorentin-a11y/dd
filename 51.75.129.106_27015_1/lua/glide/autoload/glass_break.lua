-- oink.industries
-- lua source: lua/glide/autoload/glass_break.lua
--[[
    for other addons, Glide.ExtraDetails.Glass:
        .Trace( vehicle, startPos, endPos ) -> fraction, pos, normal
        .Hit( vehicle, pos, normal, attacker )  -- server, one bullet's worth
        .Shatter( vehicle, pos )                -- server
        .ShotFromInside( vehicle, eyePos, exitPos, dir, shooter )
        .GetState( vehicle ) -> 0 intact, 1 cracked, 2 shattered

    hook: GlideExtraDetails_GlassStateChanged( vehicle, newState, oldState )
]]

if not Glide then return end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile( "glide_extra_details/core.lua" )
    AddCSLuaFile( "glide_extra_details/glass_mesh.lua" )
end

include( "glide_extra_details/core.lua" )
include( "glide_extra_details/glass_mesh.lua" )

local ED = Glide.ExtraDetails
local GM = ED.GlassMesh

ED.Glass = ED.Glass or {}

local Glass = ED.Glass

game.AddParticles( "particles/glide_glass_shatter.pcf" )
PrecacheParticleSystem( "impact_glass" )

local NET_FX = "GlideGlass_ShatterFX"
local NET_HOLE = "GlideGlass_Hole"

if SERVER then
    util.AddNetworkString( NET_FX )
    util.AddNetworkString( NET_HOLE )
end

local CRACK_SOUND = "vehicles/glass_crack"
local BREAK_SOUND = "vehicles/glass_break"
local CRACK_SOUND_COUNT = 5
local BREAK_SOUND_COUNT = 9

local NW_BROKEN = "glide_glass_broken" -- kept for addons that read the old one
local NW_STATE = "glide_glass_state"

local CVAR_ENABLED = ED.ServerConVar( "glide_extension_glass_damage", "1", "Enables glass cracking/breaking on vehicles.", 0, 1, true )
local CVAR_CRACK = ED.ServerConVar( "glide_extension_glass_crack_damage", "45", "Explosion/crash damage (added up) that cracks the glass.", 0, 50000 )
local CVAR_BREAK = ED.ServerConVar( "glide_extension_glass_break_damage", "120", "Explosion/crash damage (added up) that shatters the glass.", 0, 50000 )
local CVAR_HITS = ED.ServerConVar( "glide_extension_glass_bullet_hits", "2", "Bullets hitting the glass needed to shatter it (the first one cracks it).", 1, 20 )
local CVAR_SOUNDLEVEL = ED.ServerConVar( "glide_extension_glass_soundlevel", "70", "Sound level for glass crack/break.", 50, 140 )
local CVAR_REPAIR_SCALE = ED.ServerConVar( "glide_extension_glass_repair_scale", "1", "How fast repair tools fix the glass (x).", 0, 10 )
local CVAR_HOLE_SCALE = ED.ServerConVar( "glide_extension_glass_hole_scale", "1.5", "Size of the bullet holes in glass (x).", 0.25, 4 )

function Glass.GetState( vehicle )
    return IsValid( vehicle ) and vehicle:GetNW2Int( NW_STATE, 0 ) or 0
end

Glass.Trace = GM.Trace

-- server only, sent to everyone (the shooter's own prediction would skip it)
local function HitEffect( pos, normal )
    if not SERVER then return end

    local fx = EffectData()
    fx:SetOrigin( pos )
    fx:SetNormal( normal )
    fx:SetScale( 1 )

    local rf = RecipientFilter()
    rf:AddPVS( pos )

    util.Effect( "GlassImpact", fx, true, rf )
    sound.Play( "Glass.BulletImpact", pos, 75, math.random( 95, 105 ), 1 )
end

if SERVER then
    local function Meta( ent )
        local g = ent.EDGlass
        if g ~= nil then return g end

        local mats, rootBase = GM.DetectGlassSubmaterials( ent )

        if not mats then
            ent.EDGlass = false
            return false
        end

        g = { mats = mats, rootBase = rootBase, dmg = 0, state = 0, nextHit = 0 }
        ent.EDGlass = g

        ent:SetNW2Bool( NW_BROKEN, false )
        ent:SetNW2Int( NW_STATE, 0 )

        return g
    end

    local function PlaySound( ent, path )
        ent.EDGlassSounds = ent.EDGlassSounds or {}

        local p = ent.EDGlassSounds[path]

        if not p then
            p = CreateSound( ent, path )
            ent.EDGlassSounds[path] = p
        end

        p:Stop()
        p:SetSoundLevel( CVAR_SOUNDLEVEL:GetInt() )
        p:Play()
    end

    local function SendShatterFX( ent, hitPos )
        local maxs = ent:OBBMaxs()

        net.Start( NET_FX )
        net.WriteEntity( ent )
        net.WriteVector( Vector( maxs.x * 0.25, 0, maxs.z * 0.45 ) )
        net.WriteAngle( Angle() )
        net.WriteBool( hitPos ~= nil )

        if hitPos then
            net.WriteVector( ent:WorldToLocal( hitPos ) )
        end

        net.SendPVS( ent:GetPos() )
    end

    local function ApplyState( ent, newState, hitPos )
        local g = Meta( ent )
        if not g or g.state == newState then return end

        local old = g.state
        g.state = newState

        ent:SetNW2Bool( NW_BROKEN, newState == 2 )
        ent:SetNW2Int( NW_STATE, newState )

        for _, mat in ipairs( g.mats ) do
            ent:SetSubMaterial( mat.idx, newState == 0 and mat.orig or GM.PickReplacement( newState, mat.base, g.rootBase ) )
        end

        ED.StoreDupe( ent )

        if newState < old then return end

        -- next tick, outside of prediction so the shooter gets it too
        timer.Simple( 0, function()
            if not IsValid( ent ) then return end

            if newState == 1 then
                PlaySound( ent, ED.RandomFile( CRACK_SOUND, CRACK_SOUND_COUNT ) )
            else
                PlaySound( ent, ED.RandomFile( BREAK_SOUND, BREAK_SOUND_COUNT ) )
                SendShatterFX( ent, hitPos )
            end

            hook.Run( "GlideExtraDetails_GlassStateChanged", ent, newState, old )
        end )
    end

    local function UpdateState( ent, hitPos )
        local g = Meta( ent )
        if not g then return end

        local crack, brk = CVAR_CRACK:GetFloat(), CVAR_BREAK:GetFloat()

        if brk > 0 and g.dmg >= brk then
            ApplyState( ent, 2, hitPos )
        elseif crack > 0 and g.dmg >= crack then
            ApplyState( ent, 1, hitPos )
        else
            ApplyState( ent, 0 )
        end
    end

    function Glass.AddDamage( ent, amount )
        if not CVAR_ENABLED:GetBool() then return end

        local g = Meta( ent )
        if not g then return end

        g.dmg = g.dmg + amount
        UpdateState( ent )
    end

    function Glass.Hit( ent, pos, normal, attacker )
        if not CVAR_ENABLED:GetBool() then return end

        local g = Meta( ent )
        if not g or g.state == 2 then return end

        -- a shotgun blast is one hit
        local now = CurTime()
        if now < g.nextHit then return end
        g.nextHit = now + 0.1

        local brk = math.max( CVAR_BREAK:GetFloat(), 1 )
        local step = brk / math.max( CVAR_HITS:GetInt(), 1 )

        -- first hit always cracks, last one always shatters
        g.dmg = math.max( g.dmg + step, CVAR_CRACK:GetFloat() )

        if g.dmg > brk - 0.01 then g.dmg = brk end

        g.lastAttacker = attacker

        UpdateState( ent, pos )

        if g.state == 1 and pos then
            net.Start( NET_HOLE )
            net.WriteEntity( ent )
            net.WriteVector( ent:WorldToLocal( pos ) )
            net.WriteNormal( ent:WorldToLocalAngles( normal:Angle() ):Forward() )
            net.WriteUInt( math.random( 1, 5 ), 3 )
            net.SendPVS( pos )
        end
    end

    function Glass.Shatter( ent, pos )
        if not CVAR_ENABLED:GetBool() then return false end

        local g = Meta( ent )
        if not g then return false end

        g.dmg = math.max( g.dmg, CVAR_CRACK:GetFloat(), CVAR_BREAK:GetFloat() )
        UpdateState( ent, pos )

        return true
    end

    function Glass.SetDamage( ent, dmg )
        local g = Meta( ent )
        if not g then return end

        g.dmg = math.max( dmg, 0 )
        UpdateState( ent )
    end

    ED.OnRepair( "glass", function( ent, full, points )
        local g = ent.EDGlass
        if not g then return end

        if full then
            Glass.SetDamage( ent, 0 )
        else
            Glass.SetDamage( ent, g.dmg - points * math.max( CVAR_REPAIR_SCALE:GetFloat(), 0 ) )
        end
    end )

    ED.OnDupe( "glass", function( ent )
        local g = ent.EDGlass
        return g and g.dmg or nil
    end, function( ent, dmg )
        if isnumber( dmg ) then Glass.SetDamage( ent, dmg ) end
    end )

    -- not PostEntityTakeDamage, glide vehicles never report damage as taken
    hook.Add( "EntityTakeDamage", "Glide.GlassDamage", function( ent, dmginfo )
        if not CVAR_ENABLED:GetBool() then return end
        if not ED.IsGlideVehicle( ent ) then return end

        local amount = dmginfo:GetDamage() or 0
        if amount <= 0 then return end

        if dmginfo:IsDamageType( DMG_BLAST ) or dmginfo:IsDamageType( DMG_CRUSH ) then
            Glass.AddDamage( ent, amount )
            return
        end

        -- melee and kicks only count on the glass itself
        if dmginfo:IsDamageType( DMG_CLUB ) or dmginfo:IsDamageType( DMG_SLASH ) then
            local pos = dmginfo:GetDamagePosition()
            local dir = dmginfo:GetDamageForce()

            if dir:LengthSqr() < 1 then
                local attacker = dmginfo:GetAttacker()
                dir = IsValid( attacker ) and ( pos - attacker:WorldSpaceCenter() ) or Vector( 0, 0, -1 )
            end

            dir:Normalize()

            local _, hitPos, normal = GM.Trace( ent, pos - dir * 30, pos + dir * 30 )

            if hitPos and Glass.GetState( ent ) < 2 then
                Glass.Hit( ent, hitPos, normal, dmginfo:GetAttacker() )
                HitEffect( hitPos, normal )
            end

            return
        end

        if dmginfo:IsBulletDamage() and GM.unavailable then
            Glass.AddDamage( ent, amount )
        end
    end, HOOK_LOW )

    -- seatbelt extension: thrown out in a crash goes through the windshield.
    -- the vehicle has already stopped by then, so use the speed glide throws them with
    hook.Add( "Glide_CanRagdollPlayer", "Glide.GlassDamage.Seatbelt", function( ply, velocity )
        ply.EDGlassThrowSpeed = isvector( velocity ) and velocity:Length() or 0
    end )

    hook.Add( "Glide_PrePlayerRagdoll", "Glide.GlassDamage.Seatbelt", function( ply )
        local speed = ply.EDGlassThrowSpeed or 0
        ply.EDGlassThrowSpeed = nil

        local vehicle = ply:GlideGetVehicle()
        if not ED.IsGlideVehicle( vehicle ) or not istable( vehicle.seatbelts ) then return end
        if vehicle.VehicleType == Glide.VEHICLE_TYPE.MOTORCYCLE then return end
        if math.max( speed, vehicle:GetVelocity():Length() ) < 200 then return end

        Glass.Shatter( vehicle, ply:EyePos() )
    end )

    hook.Add( "EntityRemoved", "Glide.GlassDamage.Cleanup", function( ent )
        if ent.EDGlassSounds then
            for _, p in pairs( ent.EDGlassSounds ) do p:Stop() end
            ent.EDGlassSounds = nil
        end
    end )
end

-- returns hit, onVehicle. the whole bullet path counts since bike windshields stick out above the body
local function OnBulletHit( attacker, tr, candidate )
    local hitVehicle = ED.VehicleOf( tr.Entity )
    local vehicle = hitVehicle or ( IsValid( candidate ) and candidate )
    if not vehicle then return false end

    if hitVehicle and ED.Lights and ED.Lights.OnBullet and ED.Lights.OnBullet( vehicle, tr, attacker ) then
        return true, true
    end

    local dir = tr.Normal
    local startPos = isvector( tr.StartPos ) and tr.StartPos or tr.HitPos - dir * 2000
    local endPos = hitVehicle and tr.HitPos + dir * 40 or tr.HitPos

    local _, pos, normal = GM.Trace( vehicle, startPos, endPos )
    if not pos then return false end

    if Glass.GetState( vehicle ) < 2 and SERVER then
        Glass.Hit( vehicle, pos, normal, attacker )
        HitEffect( pos, normal )
    end

    return true, hitVehicle ~= nil
end

local HULL = Vector( 24, 24, 24 )

local function HeadedForVehicle( shooter, data )
    local src, dir = data.Src, data.Dir
    if not isvector( src ) or not isvector( dir ) then return end

    local tr = util.TraceHull( {
        start = src,
        endpos = src + dir:GetNormalized() * math.min( data.Distance or 56756, 16000 ),
        mins = -HULL,
        maxs = HULL,
        filter = shooter,
        mask = MASK_SHOT_HULL
    } )

    return ED.VehicleOf( tr.Entity )
end

hook.Add( "EntityFireBullets", "Glide.GlassDamage.Bullets", function( shooter, data )
    if not CVAR_ENABLED:GetBool() then return end
    if data.GlideEDGlass then return end

    local candidate = HeadedForVehicle( shooter, data )
    if not candidate then return end

    local original = data.Callback

    data.Callback = function( attacker, tr, dmginfo )
        local r

        if original then r = original( attacker, tr, dmginfo ) end

        local hit, onVehicle = OnBulletHit( attacker, tr, candidate )

        -- drop the engine's metal impact, we did a glass one
        if hit and onVehicle then
            r = istable( r ) and r or {}
            r.effects = false
        end

        return r
    end

    data.GlideEDGlass = true
end )

-- data changes only stick if a hook returns true
hook.Add( "EntityFireBullets", "Glide.GlassDamage.BulletsApply", function( _, data )
    if data.GlideEDGlass then return true end
end, HOOK_LOW )

-- for road rage: shots from inside start outside the vehicle, so they'd miss its own windows
function Glass.ShotFromInside( vehicle, eyePos, exitPos, dir, shooter )
    if not CVAR_ENABLED:GetBool() or not ED.IsGlideVehicle( vehicle ) then return false end

    local _, pos, normal = GM.Trace( vehicle, eyePos, exitPos + dir * 6 )
    if not pos then return false end

    if Glass.GetState( vehicle ) < 2 and SERVER then
        Glass.Hit( vehicle, pos, normal, shooter )
        HitEffect( pos, normal )
    end

    return true
end

if CLIENT then
    net.Receive( NET_FX, function()
        local ent = net.ReadEntity()
        local localPos = net.ReadVector()
        local localAng = net.ReadAngle()
        local hasHit = net.ReadBool()
        local hitLocal = hasHit and net.ReadVector()

        if not IsValid( ent ) then return end

        ParticleEffect( "impact_glass", ent:LocalToWorld( localPos ), ent:LocalToWorldAngles( localAng ), ent )

        if hitLocal then
            ParticleEffect( "impact_glass", ent:LocalToWorld( hitLocal ), ent:LocalToWorldAngles( localAng ), ent )
        end
    end )

    -- our own bullet holes (materials/vehicles/glass/holes/shot*.vmt), drawn by us
    -- so they can go away with the glass. hl2's are a blend mode that doesn't work here
    local MAX_HOLES = 24
    local HOLE_FOLDER = "vehicles/glass/holes/shot"
    local holes = {}
    local holeMats

    local function HoleMaterials()
        if holeMats then return holeMats end

        holeMats = {}

        for i = 1, 5 do
            if file.Exists( "materials/" .. HOLE_FOLDER .. i .. ".vmt", "GAME" ) then
                local m = Material( HOLE_FOLDER .. i )
                if not m:IsError() then holeMats[#holeMats + 1] = m end
            end
        end

        return holeMats
    end

    net.Receive( NET_HOLE, function()
        local ent = net.ReadEntity()
        local localPos = net.ReadVector()
        local localNormal = net.ReadNormal()
        local variant = net.ReadUInt( 3 )

        if not IsValid( ent ) then return end

        local list = holes[ent] or {}
        holes[ent] = list

        list[#list + 1] = { pos = localPos, normal = localNormal, mat = math.Clamp( variant, 1, 5 ), size = math.Rand( 7, 10 ), rot = math.Rand( 0, 360 ) }

        if #list > MAX_HOLES then table.remove( list, 1 ) end
    end )

    local color = Color( 255, 255, 255 )

    hook.Add( "PostDrawTranslucentRenderables", "Glide.GlassDamage.Holes", function( depth, skybox )
        if depth or skybox then return end

        local holeScale = CVAR_HOLE_SCALE:GetFloat()

        for ent, list in pairs( holes ) do
            if not IsValid( ent ) or Glass.GetState( ent ) ~= 1 then
                holes[ent] = nil
            elseif not ent:IsDormant() then
                local origin = ent:GetPos()

                local mats = HoleMaterials()

                for _, h in ipairs( list ) do
                    local mat = #mats > 0 and mats[( h.mat - 1 ) % #mats + 1]

                    if mat then
                        local pos = ent:LocalToWorld( h.pos )
                        local normal = ent:LocalToWorld( h.normal ) - origin

                        local light = render.GetLightColor( pos )
                        color.r = math.Clamp( light[1] * 255 + 40, 0, 255 )
                        color.g = math.Clamp( light[2] * 255 + 40, 0, 255 )
                        color.b = math.Clamp( light[3] * 255 + 40, 0, 255 )

                        local size = h.size * holeScale

                        render.SetMaterial( mat )
                        render.DrawQuadEasy( pos + normal * 0.15, normal, size, size, color, h.rot )
                    end
                end
            end
        end
    end )

    -- broken glass: no muffling and wind noise
    local function WrapVehicle( ent )
        if not ED.IsGlideVehicle( ent ) or ent.EDGlassWrapped then return end
        ent.EDGlassWrapped = true

        local muffled = ent.AllowFirstPersonMuffledSound

        if isfunction( muffled ) then
            ent.AllowFirstPersonMuffledSound = function( self, ... )
                if Glass.GetState( self ) == 2 then return false end
                return muffled( self, ... )
            end
        end

        local wind = ent.AllowWindSound

        if isfunction( wind ) then
            ent.AllowWindSound = function( self, ... )
                local allow, volume = wind( self, ... )

                if Glass.GetState( self ) == 2 then
                    return true, math.max( tonumber( volume ) or 0, 0.6 )
                end

                return allow, volume
            end
        end
    end

    hook.Add( "OnEntityCreated", "Glide.GlassDamage.Wrap", function( ent )
        timer.Simple( 0, function()
            if IsValid( ent ) then WrapVehicle( ent ) end
        end )
    end )

    -- glide only checks those two on enter or camera switch, so poke it when the glass changes
    local lastVehicle, lastState

    hook.Add( "Think", "Glide.GlassDamage.Cabin", function()
        local vehicle = Glide.currentVehicle

        if not IsValid( vehicle ) then
            lastVehicle, lastState = nil, nil
            return
        end

        local state = Glass.GetState( vehicle )

        if vehicle ~= lastVehicle then
            lastVehicle, lastState = vehicle, state
            return
        end

        if ( state == 2 ) == ( lastState == 2 ) then
            lastState = state
            return
        end

        lastState = state
        WrapVehicle( vehicle )

        local cam = Glide.Camera

        if cam and cam.isActive and cam.SetFirstPerson then
            cam:SetFirstPerson( cam.isInFirstPerson )
        end

        if state == 2 and not Glide.windSound then
            local hooks = hook.GetTable().Glide_OnLocalEnterVehicle
            local start = hooks and hooks["Glide.WindNoise"]

            if start then start( vehicle, Glide.currentSeatIndex or 1 ) end
        end
    end )

    local L = Glide.GetLanguageText

    list.Set( "GlideConfigExtensions", "#glide.extension.glass_breaking", function( config, panel )
        if not ED.AdminOnly( panel ) then return end

        ED.Toggle( config, panel, L"misc.glass_breaking.enabled", CVAR_ENABLED )
        ED.Slider( config, panel, L"misc.glass_breaking.bullet_hits", CVAR_HITS, 1, 10 )
        ED.Slider( config, panel, L"misc.glass_breaking.crack_damage", CVAR_CRACK, 0, 1000 )
        ED.Slider( config, panel, L"misc.glass_breaking.break_damage", CVAR_BREAK, 0, 1000 )
        ED.Slider( config, panel, L"misc.glass_breaking.sound_level", CVAR_SOUNDLEVEL, 50, 140 )
        ED.Slider( config, panel, L"misc.glass_breaking.hole_scale", CVAR_HOLE_SCALE, 0.25, 4, 2 )

        if ED.Lights and ED.Lights.cvarEnabled then
            ED.Toggle( config, panel, L"misc.glass_breaking.lights", ED.Lights.cvarEnabled )
            ED.Toggle( config, panel, L"misc.glass_breaking.lights_crash", ED.Lights.cvarCrash )
        end
    end )
end

