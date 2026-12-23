-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/area13_core/cl_init.lua
include("shared.lua")

ENT.Lats = 32
ENT.Color = Color(0,217,255)
ENT.Temp = 500
ENT.SoundPlaying = false

function ENT:Draw()
    self.Temp = Lerp(FrameTime(), self.Temp, self:GetTemp())

    local r = self:OBBMaxs().x

    local temp = math.Remap(self.Temp, 500, 800, 0, 1)

    self.Color = HSVToColor(0, 1, temp)

    self.Lats = (r / 400) + 12

    render.SuppressEngineLighting(true)
    render.OverrideDepthEnable(true, true)
        render.SetColorMaterial()

        render.DrawSphere(self:GetPos(), r, self.Lats, self.Lats, self.Color)
        render.OverrideDepthEnable(false, false)
    render.SuppressEngineLighting(false)
end

function ENT:Think()
    local dlight = DynamicLight( self:EntIndex(), false)
    if ( dlight ) then
        dlight.pos = self:LocalToWorld(Vector(0,0,300))
        dlight.r = self.Color.r
        dlight.g = self.Color.g
        dlight.b = self.Color.b
        dlight.brightness = 8
        dlight.decay = 0
        dlight.size = 1300
        dlight.dietime = CurTime()+0.1
    end

    if self:GetCoreHealth() <= 2 and self:GetCoreHealth() != 0 then
        if math.Round(CurTime()%4) == 1 then
            if !self.SoundPlaying then
                self:StopSound("a13_reactor_alarm")
                self:EmitSound("a13_reactor_alarm", 80, 100, 0.35)
                self.SoundPlaying = true
            end
        else
            self.SoundPlaying = false
        end
    else
        if self.SoundPlaying then
            self:StopSound("a13_reactor_alarm")
            self.SoundPlaying = false
        end
    end
end

function ENT:Initialize()
    
end
