-- oink.industries
-- lua source: lua/glide/autoload/breakable_lights.lua
--[[
    lamps are worked out from ENT.LightSprites and ENT.Headlights, sirens from
    ENT.SirenLights (the ones with an offset). those only exist clientside, so
    the first client to see a vehicle class sends the layout to the server.

    sprites/headlights within 14 units of each other count as one lamp, so keep
    a lamp's parts close together. siren lights at the same spot (a few units)
    are one siren light. bodygroup-only siren lights can't be hit, they go dark
    when the siren dies.

    the "on" bodygroups (ENT.LightBodygroups) are matched to the lamps by where
    their geometry is (or by light type if that doesn't work out): one goes dark
    once every lamp it covers is broken.

    hooks: GlideExtraDetails_LightBroken( vehicle, lampIndex, attacker )
           GlideExtraDetails_SirenBroken( vehicle, sirenIndex, attacker )
]]

if not Glide then return end

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile( "glide_extra_details/core.lua" )
end

include( "glide_extra_details/core.lua" )

local ED = Glide.ExtraDetails

ED.Lights = ED.Lights or {}

local Lights = ED.Lights

local NW_BROKEN = "glide_ed_lights"
local NW_SIRENS = "glide_ed_sirens"
local NET_LAYOUT = "GlideExtraDetails_LightLayout"
local NET_ASK = "GlideExtraDetails_LightLayoutAsk"

local SOUND_BASE = "vehicles/glass_headlight"
local SOUND_COUNT = 4

local MERGE_DIST = 14
local SIREN_MERGE_DIST = 3
local HIT_PAD = 5
local CRASH_PAD = 16 -- (crashes hit a bumper, not the lamp itself)
local MAX_LAMPS = 30

local CVAR_ENABLED = ED.ServerConVar( "glide_extension_breakable_lights", "1", "Vehicle lights can be shot out.", 0, 1, true )
local CVAR_CRASH = ED.ServerConVar( "glide_extension_breakable_lights_crash", "1", "Hard crashes break the lights they hit.", 0, 1 )
local CVAR_SIRENS = ED.ServerConVar( "glide_extension_breakable_sirens", "1", "Siren lights can be shot out, and the siren dies once enough are.", 0, 1, true )
local CVAR_SIRENS_CRASH = ED.ServerConVar( "glide_extension_breakable_sirens_crash", "1", "Hard crashes break the siren lights they hit.", 0, 1 )
local CVAR_SIRENS_SOUND = ED.ServerConVar( "glide_extension_breakable_sirens_sound", "1", "A damaged siren sounds broken (off pitch, wobbling).", 0, 1 )
local CVAR_SIRENS_MAX = ED.ServerConVar( "glide_extension_breakable_sirens_max", "3", "Broken siren lights that kill the whole siren (0 = all of them).", 0, 30 )

Lights.cvarEnabled = CVAR_ENABLED
Lights.cvarCrash = CVAR_CRASH

if SERVER then
    util.AddNetworkString( NET_LAYOUT )
    util.AddNetworkString( NET_ASK )
end

-- class -> { { center, radius, sprites = { indices }, heads = { indices } }, ... }
local layouts = Lights.layouts or {}
Lights.layouts = layouts

-- class -> { { center, radius, entries = { SirenLights indices } }, ... }
local sirenLayouts = Lights.sirenLayouts or {}
Lights.sirenLayouts = sirenLayouts

-- light types a lamp has (to match glide's light bodygroups when their geometry can't be used)
local TYPE_BITS = { headlight = 1, brake = 2, taillight = 4, reverse = 8, signal_left = 16, signal_right = 32 }

-- glide's LightBodygroups types -> the lamp types they light up
local BODYGROUP_TYPES = {
    headlight = 1, brake = 2, brake_or_taillight = 2 + 4, reverse = 8, signal_left = 16, signal_right = 32
}

local function BuildLamps( sprites, heads )
    local lamps = {}

    local function Add( pos, kind, index, typeBit )
        for _, lamp in ipairs( lamps ) do
            if lamp.center:Distance( pos ) <= MERGE_DIST then
                lamp.points[#lamp.points + 1] = pos
                lamp[kind][#lamp[kind] + 1] = index
                lamp.types = bit.bor( lamp.types, typeBit or 0 )

                local sum = Vector()
                for _, p in ipairs( lamp.points ) do sum = sum + p end
                lamp.center = sum / #lamp.points

                return
            end
        end

        if #lamps >= MAX_LAMPS then return end

        lamps[#lamps + 1] = { center = Vector( pos ), points = { Vector( pos ) }, sprites = {}, heads = {}, types = typeBit or 0 }
        lamps[#lamps][kind][1] = index
    end

    for i, s in ipairs( sprites or {} ) do
        if isvector( s.offset ) then Add( s.offset, "sprites", i, TYPE_BITS[s.type] ) end
    end

    for i, h in ipairs( heads or {} ) do
        if isvector( h.offset ) then Add( h.offset, "heads", i, TYPE_BITS.headlight ) end
    end

    for _, lamp in ipairs( lamps ) do
        local r = 0
        for _, p in ipairs( lamp.points ) do r = math.max( r, p:Distance( lamp.center ) ) end
        lamp.radius = r + 4
        lamp.points = nil
    end

    return lamps
end

local function BuildSirens( list )
    local sirens = {}

    for i, v in ipairs( list or {} ) do
        if isvector( v.offset ) then
            local found

            for _, sr in ipairs( sirens ) do
                if sr.center:Distance( v.offset ) <= SIREN_MERGE_DIST then found = sr break end
            end

            if found then
                found.entries[#found.entries + 1] = i
            elseif #sirens < MAX_LAMPS then
                sirens[#sirens + 1] = { center = Vector( v.offset ), radius = 4, entries = { i } }
            end
        end
    end

    return sirens
end

local function LampAt( lamps, localPos, mask )
    local best, bestD

    for i, lamp in ipairs( lamps ) do
        local d = lamp.center:Distance( localPos )

        if d <= lamp.radius + HIT_PAD and bit.band( mask, bit.lshift( 1, i - 1 ) ) == 0 and ( not bestD or d < bestD ) then
            best, bestD = i, d
        end
    end

    return best
end

local function LampsOf( vehicle )
    return layouts[vehicle:GetClass()]
end

local function BrokenMask( vehicle )
    return vehicle:GetNW2Int( NW_BROKEN, 0 )
end

local function SirenMask( vehicle )
    return vehicle:GetNW2Int( NW_SIRENS, 0 )
end

local function IsSet( mask, i )
    return bit.band( mask, bit.lshift( 1, i - 1 ) ) ~= 0
end

local function BreakEffect( pos, normal )
    local fx = EffectData()
    fx:SetOrigin( pos )
    fx:SetNormal( normal )
    fx:SetScale( 0.6 )

    local rf = RecipientFilter()
    rf:AddPVS( pos )

    util.Effect( "GlassImpact", fx, true, rf )
    sound.Play( ED.RandomFile( SOUND_BASE, SOUND_COUNT ), pos, 75, math.random( 95, 105 ), 1 )
end

if SERVER then
    -- light bodygroups: which lamps each one's geometry covers (per model)
    local coverCache = {}

    local function Coverage( vehicle )
        local list = vehicle.LightBodygroups
        local lamps = LampsOf( vehicle )
        if not istable( list ) or #list == 0 or not lamps or not ED.GlassMesh then return end

        local key = vehicle:GetModel() .. "|" .. vehicle:GetClass()
        if coverCache[key] ~= nil then return coverCache[key] end

        local cover = {}

        for _, l in ipairs( list ) do
            local bg, sub = l.bodyGroupId, l.subModelId

            if isnumber( bg ) and isnumber( sub ) and sub > 0 then
                cover[bg] = cover[bg] or {}

                -- where its geometry is
                local points = ED.GlassMesh.PartPoints( vehicle, bg, sub )

                for i, lamp in ipairs( points and lamps or {} ) do
                    local reach = ( lamp.radius + 8 ) ^ 2

                    for _, p in ipairs( points ) do
                        if p:DistToSqr( lamp.center ) <= reach then
                            cover[bg][i] = true
                            break
                        end
                    end
                end

                -- geometry not usable: the lamps of its light type
                if not next( cover[bg] ) then
                    local want = BODYGROUP_TYPES[l.type] or 0

                    for i, lamp in ipairs( lamps ) do
                        if bit.band( lamp.types or 0, want ) ~= 0 then cover[bg][i] = true end
                    end
                end
            end
        end

        coverCache[key] = cover

        return cover
    end

    local function WrapBodygroups( vehicle )
        if vehicle.EDLightBGWrapped or not isfunction( vehicle.UpdateLightBodygroups ) then return end
        vehicle.EDLightBGWrapped = true

        local original = vehicle.UpdateLightBodygroups

        vehicle.UpdateLightBodygroups = function( self, ... )
            original( self, ... )

            for bg in pairs( self.EDDarkBodygroups or {} ) do
                if self:GetBodygroup( bg ) ~= 0 then self:SetBodygroup( bg, 0 ) end
            end
        end
    end

    -- the "on" bodygroups whose lamps are all broken stay off
    local function UpdateDarkBodygroups( vehicle )
        local cover = Coverage( vehicle )
        local mask = BrokenMask( vehicle )
        local dark = {}

        for bg, lampSet in pairs( cover or {} ) do
            local any, all = false, true

            for i in pairs( lampSet ) do
                any = true
                if not IsSet( mask, i ) then all = false break end
            end

            if any and all then dark[bg] = true end
        end

        -- lit again (repaired): glide sets them again next time it updates
        local last = vehicle.lastBodygroups

        for bg in pairs( vehicle.EDDarkBodygroups or {} ) do
            if not dark[bg] and istable( last ) then last[bg] = nil end
        end

        vehicle.EDDarkBodygroups = next( dark ) and dark or nil

        if vehicle.EDDarkBodygroups then
            WrapBodygroups( vehicle )

            for bg in pairs( dark ) do
                if vehicle:GetBodygroup( bg ) ~= 0 then vehicle:SetBodygroup( bg, 0 ) end
            end
        end
    end

    local function SetMask( vehicle, mask )
        vehicle:SetNW2Int( NW_BROKEN, mask )
        ED.StoreDupe( vehicle )
        UpdateDarkBodygroups( vehicle )
    end

    -- no layout yet, ask whoever hit it
    local asked = {}

    local function AskForLayout( vehicle, ply )
        local class = vehicle:GetClass()
        if not IsValid( ply ) or not ply:IsPlayer() then return end
        if ( asked[class] or 0 ) > CurTime() then return end

        asked[class] = CurTime() + 2

        net.Start( NET_ASK )
        net.WriteString( class )
        net.Send( ply )
    end

    local function SetSirenMask( vehicle, mask )
        vehicle:SetNW2Int( NW_SIRENS, mask )
        ED.StoreDupe( vehicle )
    end

    -- break the lamp/siren light at pos (the closest one), or with crash, every one near it
    function Lights.HitAt( vehicle, pos, normal, attacker, crash )
        local doLights = CVAR_ENABLED:GetBool() and ( not crash or CVAR_CRASH:GetBool() )
        local doSirens = CVAR_SIRENS:GetBool() and ( not crash or CVAR_SIRENS_CRASH:GetBool() )
        if not doLights and not doSirens then return false end

        local lamps = LampsOf( vehicle )

        if not lamps then
            AskForLayout( vehicle, attacker )
            return false
        end

        local localPos = vehicle:WorldToLocal( pos )
        local pad = crash and CRASH_PAD or HIT_PAD
        local hits = {}

        local function Collect( list, mask, kind )
            for i, lamp in ipairs( list or {} ) do
                local d = lamp.center:Distance( localPos )

                if d <= lamp.radius + pad and not IsSet( mask, i ) then
                    hits[#hits + 1] = { kind = kind, i = i, d = d, center = lamp.center }
                end
            end
        end

        if doLights then Collect( lamps, BrokenMask( vehicle ), "light" ) end
        if doSirens then Collect( sirenLayouts[vehicle:GetClass()], SirenMask( vehicle ), "siren" ) end

        if #hits == 0 then return false end

        table.sort( hits, function( x, y ) return x.d < y.d end )
        if not crash then hits = { hits[1] } end

        local lightMask, sirenMask = BrokenMask( vehicle ), SirenMask( vehicle )

        for _, h in ipairs( hits ) do
            if h.kind == "light" then
                lightMask = bit.bor( lightMask, bit.lshift( 1, h.i - 1 ) )
            else
                sirenMask = bit.bor( sirenMask, bit.lshift( 1, h.i - 1 ) )
            end

            BreakEffect( vehicle:LocalToWorld( h.center ), normal )
        end

        -- enough siren lights gone: the whole siren with them
        local sirens = sirenLayouts[vehicle:GetClass()] or {}
        local limit = CVAR_SIRENS_MAX:GetInt()

        if limit > 0 and #sirens > 0 then
            local broken = 0

            for i = 1, #sirens do
                if IsSet( sirenMask, i ) then broken = broken + 1 end
            end

            if broken >= limit then sirenMask = bit.lshift( 1, #sirens ) - 1 end
        end

        if lightMask ~= BrokenMask( vehicle ) then SetMask( vehicle, lightMask ) end
        if sirenMask ~= SirenMask( vehicle ) then SetSirenMask( vehicle, sirenMask ) end

        for _, h in ipairs( hits ) do
            hook.Run( h.kind == "light" and "GlideExtraDetails_LightBroken" or "GlideExtraDetails_SirenBroken", vehicle, h.i, attacker )
        end

        return true
    end

    -- first layout per class wins, positions have to be on the vehicle
    local received = {}

    net.Receive( NET_LAYOUT, function( _, ply )
        local now = CurTime()
        received[ply] = received[ply] or { count = 0, reset = now + 60 }

        local r = received[ply]
        if now > r.reset then r.count, r.reset = 0, now + 60 end

        r.count = r.count + 1
        if r.count > 30 then return end

        local class = net.ReadString()
        if layouts[class] then return end

        local ref = ents.FindByClass( class )[1]
        if not ED.IsGlideVehicle( ref ) then return end

        local mins, maxs = ref:OBBMins() - Vector( 30, 30, 30 ), ref:OBBMaxs() + Vector( 30, 30, 30 )

        local function ReadList( withTypes )
            local list = {}

            for i = 1, net.ReadUInt( 5 ) do
                local center = net.ReadVector()
                local radius = net.ReadFloat()
                local types = withTypes and net.ReadUInt( 8 ) or nil

                if not center:WithinAABox( mins, maxs ) or radius < 0 or radius > 60 then return end

                list[i] = { center = center, radius = radius, types = types }
            end

            return list
        end

        local lamps = ReadList( true )
        local sirens = lamps and ReadList( false )
        if not sirens or #lamps + #sirens < 1 then return end

        layouts[class] = lamps
        sirenLayouts[class] = sirens
    end )

    ED.OnRepair( "lights", function( vehicle )
        if BrokenMask( vehicle ) ~= 0 then SetMask( vehicle, 0 ) end
        if SirenMask( vehicle ) ~= 0 then SetSirenMask( vehicle, 0 ) end
    end )

    ED.OnDupe( "lights", function( vehicle )
        local lights, sirens = BrokenMask( vehicle ), SirenMask( vehicle )
        if lights == 0 and sirens == 0 then return end

        return { lights = lights, sirens = sirens }
    end, function( vehicle, data )
        if isnumber( data ) then data = { lights = data } end -- (older dupes)
        if not istable( data ) then return end

        if isnumber( data.lights ) then SetMask( vehicle, data.lights ) end
        if isnumber( data.sirens ) then SetSirenMask( vehicle, data.sirens ) end
    end )

    hook.Add( "EntityTakeDamage", "GlideExtraDetails.Lights", function( ent, dmginfo )
        if not ED.IsGlideVehicle( ent ) then return end
        if ( dmginfo:GetDamage() or 0 ) <= 0 then return end

        local force = dmginfo:GetDamageForce()
        local normal = force:LengthSqr() > 1 and -force:GetNormalized() or Vector( 0, 0, 1 )

        if dmginfo:IsDamageType( DMG_CLUB ) or dmginfo:IsDamageType( DMG_SLASH ) then
            Lights.HitAt( ent, dmginfo:GetDamagePosition(), normal, dmginfo:GetAttacker() )

        -- glide only deals crash damage on hard hits, at the spot it hit
        elseif dmginfo:IsDamageType( DMG_CRUSH ) and ( CVAR_CRASH:GetBool() or CVAR_SIRENS_CRASH:GetBool() ) then
            local pos = dmginfo:GetDamagePosition()

            -- (no position given: nothing to go on)
            if pos and ( pos[1] ~= 0 or pos[2] ~= 0 or pos[3] ~= 0 ) then
                Lights.HitAt( ent, pos, normal, dmginfo:GetAttacker(), true )
            end
        end
    end, HOOK_LOW )
end

-- called from glass_break.lua's bullet callback
function Lights.OnBullet( vehicle, tr, attacker )
    if not CVAR_ENABLED:GetBool() and not CVAR_SIRENS:GetBool() then return false end

    if SERVER then
        return Lights.HitAt( vehicle, tr.HitPos, tr.HitNormal, attacker )
    end

    -- client only needs to know so it can skip the metal impact, the server does the rest
    local lamps = LampsOf( vehicle )
    if not lamps then return false end

    local localPos = vehicle:WorldToLocal( tr.HitPos )

    if CVAR_ENABLED:GetBool() and LampAt( lamps, localPos, BrokenMask( vehicle ) ) then return true end

    local sirens = sirenLayouts[vehicle:GetClass()]
    return CVAR_SIRENS:GetBool() and sirens ~= nil and LampAt( sirens, localPos, SirenMask( vehicle ) ) ~= nil
end

if CLIENT then
    local sent = {}
    local tracked = {}

    local function Originals( vehicle )
        local o = vehicle.EDLightOrig

        if not o then
            o = { sprites = vehicle.LightSprites, heads = vehicle.Headlights, sirens = vehicle.SirenLights }
            vehicle.EDLightOrig = o
        end

        return o
    end

    local function Setup( vehicle )
        if not ED.IsGlideVehicle( vehicle ) then return end

        local class = vehicle:GetClass()
        local o = Originals( vehicle )

        if not layouts[class] then
            layouts[class] = BuildLamps( o.sprites, o.heads )
            sirenLayouts[class] = BuildSirens( o.sirens )
        end

        tracked[vehicle] = true

        local lamps, sirens = layouts[class], sirenLayouts[class] or {}

        if not sent[class] and #lamps + #sirens > 0 then
            sent[class] = true

            net.Start( NET_LAYOUT )
            net.WriteString( class )

            for k, list in ipairs( { lamps, sirens } ) do
                net.WriteUInt( #list, 5 )

                for _, lamp in ipairs( list ) do
                    net.WriteVector( lamp.center )
                    net.WriteFloat( lamp.radius )
                    if k == 1 then net.WriteUInt( lamp.types or 0, 8 ) end
                end
            end

            net.SendToServer()
        end
    end

    net.Receive( NET_ASK, function()
        local class = net.ReadString()
        sent[class] = nil

        for vehicle in pairs( tracked ) do
            if IsValid( vehicle ) and vehicle:GetClass() == class then
                Setup( vehicle )
                return
            end
        end
    end )

    hook.Add( "OnEntityCreated", "GlideExtraDetails.Lights", function( ent )
        timer.Simple( 0.2, function()
            if IsValid( ent ) then Setup( ent ) end
        end )
    end )

    hook.Add( "InitPostEntity", "GlideExtraDetails.Lights", function()
        for _, ent in ipairs( ents.GetAll() ) do Setup( ent ) end
    end )

    local function Apply( vehicle, mask )
        local o = Originals( vehicle )
        local lamps = layouts[vehicle:GetClass()]
        if not lamps then return end

        -- glide reads these from the entity table directly, so put the originals
        -- back instead of clearing them
        if mask == 0 then
            vehicle.LightSprites = o.sprites or {}
            vehicle.Headlights = o.heads or {}
        else
            local skipSprite, skipHead = {}, {}

            for i, lamp in ipairs( lamps ) do
                if bit.band( mask, bit.lshift( 1, i - 1 ) ) ~= 0 then
                    for _, s in ipairs( lamp.sprites ) do skipSprite[s] = true end
                    for _, h in ipairs( lamp.heads ) do skipHead[h] = true end
                end
            end

            local sprites, heads = {}, {}

            for i, s in ipairs( o.sprites or {} ) do
                if not skipSprite[i] then sprites[#sprites + 1] = s end
            end

            for i, h in ipairs( o.heads or {} ) do
                if not skipHead[i] then heads[#heads + 1] = h end
            end

            vehicle.LightSprites = sprites
            vehicle.Headlights = heads
        end

        -- makes glide rebuild the projected headlights
        vehicle.headlightState = -1
    end

    -- broken siren lights are left out, and once enough are broken the siren dies until repaired
    local damagedSirens = {}

    local function WrapSirenState( vehicle )
        if vehicle.EDSirenWrapped or not isfunction( vehicle.GetSirenState ) then return end
        vehicle.EDSirenWrapped = true

        local original = vehicle.GetSirenState

        vehicle.GetSirenState = function( self, ... )
            if self.EDSirenDead then return 0 end
            return original( self, ... )
        end
    end

    local function ApplySirens( vehicle, mask )
        local o = Originals( vehicle )
        local sirens = sirenLayouts[vehicle:GetClass()]
        if not sirens or #sirens == 0 then return end

        WrapSirenState( vehicle )

        if mask == 0 then
            vehicle.SirenLights = o.sirens or {}
            vehicle.EDSirenDead, vehicle.EDSirenDamage = nil, nil
            damagedSirens[vehicle] = nil

            local snd = vehicle.sounds and vehicle.sounds.siren
            if snd then snd:ChangePitch( 100, 0 ) end

            return
        end

        local skip, broken = {}, 0

        for i, sr in ipairs( sirens ) do
            if IsSet( mask, i ) then
                broken = broken + 1
                for _, e in ipairs( sr.entries ) do skip[e] = true end
            end
        end

        local list = {}

        for i, v in ipairs( o.sirens or {} ) do
            if skip[i] then
                -- (a broken one could have been lit right then)
                if v.bodygroup then vehicle:SetBodygroup( v.bodygroup, 0 ) end
            else
                list[#list + 1] = v
            end
        end

        vehicle.SirenLights = list
        local limit = CVAR_SIRENS_MAX:GetInt()
        vehicle.EDSirenDamage = broken / ( limit > 0 and math.min( limit, #sirens ) or #sirens )
        vehicle.EDSirenDead = broken >= #sirens
        damagedSirens[vehicle] = not vehicle.EDSirenDead or nil
    end

    -- the broken siren sound (glide only ever sets its volume, so the pitch is ours)
    hook.Add( "Think", "GlideExtraDetails.Sirens", function()
        local t = RealTime()

        for vehicle in pairs( damagedSirens ) do
            if not IsValid( vehicle ) then
                damagedSirens[vehicle] = nil
            else
                local snd = vehicle.sounds and vehicle.sounds.siren

                if snd then
                    local f = CVAR_SIRENS_SOUND:GetBool() and vehicle.EDSirenDamage or 0
                    local wobble = math.sin( t * ( 5 + 9 * f ) ) + math.sin( t * 2.3 ) * 0.5

                    snd:ChangePitch( math.Clamp( 100 - 16 * f + wobble * 9 * f, 50, 120 ), 0 )
                end
            end
        end
    end )

    local nextCheck = 0

    hook.Add( "Think", "GlideExtraDetails.Lights", function()
        local now = RealTime()
        if now < nextCheck then return end
        nextCheck = now + 0.2

        for vehicle in pairs( tracked ) do
            if not IsValid( vehicle ) then
                tracked[vehicle] = nil
            else
                local mask = BrokenMask( vehicle )

                if mask ~= ( vehicle.EDLightMask or 0 ) then
                    vehicle.EDLightMask = mask
                    Apply( vehicle, mask )
                end

                local sirenMask = SirenMask( vehicle )

                if sirenMask ~= ( vehicle.EDSirenMask or 0 ) then
                    vehicle.EDSirenMask = sirenMask
                    ApplySirens( vehicle, sirenMask )
                end
            end
        end
    end )

    local L = Glide.GetLanguageText

    list.Set( "GlideConfigExtensions", "#glide.extension.breakable_sirens", function( config, panel )
        if not ED.AdminOnly( panel ) then return end

        ED.Toggle( config, panel, L"misc.breakable_sirens.enabled", CVAR_SIRENS )
        ED.Toggle( config, panel, L"misc.breakable_sirens.crash", CVAR_SIRENS_CRASH )
        ED.Toggle( config, panel, L"misc.breakable_sirens.sound", CVAR_SIRENS_SOUND )
        ED.Slider( config, panel, L"misc.breakable_sirens.max", CVAR_SIRENS_MAX, 0, 10 )
    end )
end

