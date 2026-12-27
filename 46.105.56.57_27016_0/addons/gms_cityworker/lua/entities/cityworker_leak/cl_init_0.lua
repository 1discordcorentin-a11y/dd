-- oink.industries
-- lua source: addons/gms_cityworker/lua/entities/cityworker_leak/cl_init.lua
include( "shared.lua" )

function ENT:Initialize()
    self.emitter = ParticleEmitter( self:GetPos() )
    self.color = HSVToColor( math.random( 0, 360 ), math.Rand( 0.2, 0.6 ), math.Rand( 0, 0.3 ) )

    self.nextEmit = 0

    self.sound = CreateSound( self, "ambient/gas/steam2.wav")
    self.sound:SetSoundLevel( 53 )
    self.sound:Play()
end

function ENT:OnRemove()
    -- SUNSET 22/12/2026 : IsValid( self.sound ) est toujours faux (pas une entite) : la boucle n'etait jamais coupee
    if self.sound then self.sound:Stop() end

    -- et l'emetteur jamais ferme. Une image plus tard : pendant une mise a jour complete, l'entite survit et s'en sert
    local ent, emitter = self, self.emitter
    timer.Simple( 0, function()
        if IsValid( ent ) and ent.emitter == emitter then return end
        if IsValid( emitter ) then emitter:Finish() end
    end )
end

-- SUNSET PERF 22/12/2026 : noms prets (avant : recolles a chaque particule)
local SMOKE = {}
for i = 1, 16 do SMOKE[i] = "particle/smokesprites_00"..( i < 10 and "0"..i or i ) end

function ENT:Think()
    if not self.sound:IsPlaying() then self.sound:Play() end -- coupe par OnRemove pendant une mise a jour complete

    -- SUNSET PERF 22/12/2026 : loin, on ne regarde plus que 4 fois par seconde
    if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) > 1024 * 1024 then
        self:SetNextClientThink( CurTime() + 0.25 )
        return true
    end

    if CurTime() > self.nextEmit then
        local smokemat = SMOKE[math.random( 1, 16 )]

        local v = Vector( 0, 250, 0 )
        v:Rotate( self:GetAngles() )

        local smoke = self.emitter:Add( smokemat, self:LocalToWorld( Vector( 0, 0, 1 ) ) )
        smoke:SetVelocity( v )
        smoke:SetDieTime( 0.5 )
        smoke:SetStartAlpha( self.color.a )
        smoke:SetEndAlpha( 0 )
        smoke:SetAngles( AngleRand() )
        smoke:SetStartSize( math.Rand( 4, 6 ) )
        smoke:SetEndSize( math.Rand( 10, 13 ) )
        smoke:SetGravity( Vector( 0, 0, 10 ) )
        smoke:SetColor( self.color.r, self.color.g, self.color.b )
        smoke:SetAirResistance( 50 )

        self.nextEmit = CurTime() + 0.01
    end
end
