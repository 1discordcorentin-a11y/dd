-- oink.industries
-- lua source: lua/effects/glide_nitrous.lua
AddCSLuaFile( "glide_nitrous.lua" )

local CurTime = CurTime
local clmp = math.Clamp

function EFFECT:Init( data )
    local origin = data:GetOrigin()
    local endpos = data:GetStart()
    local scale = data:GetScale()
    local ent = data:GetEntity()

    local dir = endpos - origin
    dir:Normalize()

    local velocity = Vector()

    if IsValid( ent ) then
        velocity = ent:GetVelocity()
    end

    local len = clmp( velocity:LengthSqr() / 50000, 1, math.random(15, 50) ) --origin:Distance( endpos )

    self.lifeTime = CurTime() + 0.3
    self.traceStart = origin - dir * 25
    self.traceEnd = endpos + dir * len
    self.traceWidth = scale * 15

    if data:GetFlags() == 1 then
        self.hitSize = scale * 50
    end

    self.traceColor = Color(
        data:GetRadius(),
        data:GetHitBox(),
        data:GetMaterialIndex()
    )

    self:SetRenderBoundsWS( origin, endpos )

    local emitter = ParticleEmitter( origin, false )
    if not IsValid( emitter ) then return end

    self:Flash( emitter, origin, endpos, scale, velocity, self.traceColor )

    emitter:Finish()
end

function EFFECT:Think()
    return CurTime() < self.lifeTime
end

local TRACE_MATERIAL = Material( "effects/laser_tracer" )
local SMOKE_COLOR = Color( 40, 40, 40 )

local SetMaterial = render.SetMaterial
local DrawBeam = render.DrawBeam

function EFFECT:Render()
    local anim = ( self.lifeTime - CurTime() ) / 0.3
    SetMaterial( TRACE_MATERIAL )

    -- Note from aux:
    -- So, when using nitrous on side-exhaust vehicles (such as the Viper), when you go fast you are able to see double nitrous beams; this function is responsible for it.
    -- Setting it to 0.99 fixes this issue and keeps a single beam showing, but it doesn't look at satisfying as 0.9 on rear-exhaust cars,
    -- so test both and lmk which one's better iyo :^)
    if anim > 0.99 then
        DrawBeam( self.traceStart, self.traceEnd, self.traceWidth, 1, 0, self.traceColor )
    end
    
    SMOKE_COLOR.a = 100 * anim
    DrawBeam( self.traceStart, self.traceEnd, self.traceWidth * 6, 1, 0, SMOKE_COLOR )
end

local FLAME_MATERIAL = "glide_nitrous/flamelet"
local HIT_MATERIAL = "sprites/light_glow02_add"

local RandomInt = math.random
local RandomFloat = math.Rand

function EFFECT:Flash( emitter, origin, endpos, scale, velocity, color )
    if self.hitSize then
        local p = emitter:Add( HIT_MATERIAL, endpos )

        if p then
            p:SetVelocity( VectorRand() )
            p:SetAirResistance( 600 )

            local size = RandomFloat( 0.8, 1.1 ) * self.hitSize

            p:SetStartAlpha( 255 )
            p:SetEndAlpha( 255 )
            p:SetStartSize( size )
            p:SetEndSize( size )
            p:SetRoll( RandomFloat( -1, 1 ) )

            p:SetColor( 255, 206, 116 )
            p:SetLighting( false )
            p:SetDieTime( FrameTime() * 3 )
        end
    end

    for _ = 1, 2 do
        p = emitter:Add( FLAME_MATERIAL .. RandomInt( 5 ), origin )

        if p then
            p:SetVelocity( velocity )
            p:SetAirResistance( 600 )

            local size = RandomFloat( 8, 12 ) * scale

            p:SetStartAlpha( 255 )
            p:SetEndAlpha( 255 )
            p:SetStartSize( size )
            p:SetEndSize( size )
            p:SetRoll( RandomFloat( -1, 1 ) )

            p:SetColor( color.r, color.g, color.b )
            p:SetLighting( false )
            p:SetDieTime( FrameTime() * 3 )
        end
    end
end

