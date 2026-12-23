-- oink.industries
-- lua source: addons/darkrp-city-worker/lua/entities/cityworker_eau/cl_init.lua
include( "shared.lua" )

function ENT:Initialize()
    self.emitter = ParticleEmitter( self:GetPos() )

    self.nextEmit = 0
    self:StartLoopingSound("ambient/water/water_flow_loop1.wav" )
    --self.sound = CreateSound( self, "ambient/water/water_flow_loop1.wav" )
    --self.sound:SetSoundLevel( 60 )
    --self.sound:Play()
end

function ENT:OnRemove()
    self:StopLoopingSound(0)
    --if IsValid( self.sound ) then
    --    self.sound:Stop()
    --end
end

function ENT:Think()


        if LocalPlayer():GetPos():Distance( self:GetPos() ) <= 1024 then
            if CurTime() > self.nextEmit then
                --local v = Vector( 0, 70, 550 )
                local v = Vector( 0, 250, 0 )
                v:Rotate( self:GetAngles() )

                -- 2 ^ math.random( 0, 2 ) because we want only 1, 2, and 4 lmao
                local water = self.emitter:Add( "effects/splash"..2 ^ math.random( 0, 2 ), self:LocalToWorld( Vector( 0, 0, 1 ) ) ) --self:LocalToWorld( Vector( 0, 0, 35 )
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


    self:DrawModel()
end
