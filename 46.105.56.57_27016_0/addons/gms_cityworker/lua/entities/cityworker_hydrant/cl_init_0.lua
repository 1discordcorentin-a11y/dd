-- oink.industries
-- lua source: addons/gms_cityworker/lua/entities/cityworker_hydrant/cl_init.lua
include( "shared.lua" )

function ENT:Initialize()
    self.emitter = ParticleEmitter( self:GetPos() )

    self.nextEmit = 0

    self.sound = CreateSound( self, "ambient/water/water_flow_loop1.wav" )
    self.sound:SetSoundLevel( 60 )
    --self.sound:Play()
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

function ENT:Think()
    if self:GetLeaking() then
        if not self.sound:IsPlaying() then
            self.sound:Play()
        end

        if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) > 2048 * 2048 then
            self:SetNextClientThink( CurTime() + 0.25 ) -- SUNSET PERF 22/12/2026
            return true
        else
            if CurTime() > self.nextEmit then
                local v = Vector( 0, 70, 550 )
                v:Rotate( self:GetAngles() )

                -- 2 ^ math.random( 0, 2 ) because we want only 1, 2, and 4 lmao
                local water = self.emitter:Add( "effects/splash"..2 ^ math.random( 0, 2 ), self:LocalToWorld( Vector( 0, 0, 35 ) ) )
                water:SetVelocity( v )
                water:SetDieTime( 2 )
                water:SetStartAlpha( 200 )
                water:SetEndAlpha( 50 )
                water:SetAngles( AngleRand() )
                water:SetStartSize( 10 )
                water:SetEndSize( 50 )
                water:SetGravity( Vector( 0, 0, -600 ) )
                water:SetColor( 255, 255, 255 )
                water:SetAirResistance( 0 )

                self.nextEmit = CurTime() + 0.02
            end
        end
    else
        if self.sound:IsPlaying() then
            self.sound:Stop()
        end

        -- SUNSET PERF 22/12/2026 : borne fermee (presque toujours) : 4 fois par seconde au lieu de chaque image
        self:SetNextClientThink( CurTime() + 0.25 )
        return true
    end

    -- SUNSET PERF 29/10/2026 : capture du 28/10 : Think 0,044 ms/image + Draw 0,034 ms/image pour 3 bouches.
    -- Ici on est hors rendu : ce DrawModel relancait ENT:Draw a chaque image (12 967 Draw pour 11 196 Think)
    -- pour un dessin aussitot recouvert par la scene. L'hydrant est dessine par son ENT:Draw normal.
end
