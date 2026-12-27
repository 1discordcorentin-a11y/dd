-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_mi17md/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")

LVS:AddHudEditor( "Fuel", ScrW() - 680, ScrH() - 85,  220, 75, 220, 75, "Fuel",
    function( self, vehicle, X, Y, W, H, ScrX, ScrY, ply )
        if not vehicle.LVSHudPaintFuelText then return end

        vehicle:LVSHudPaintFuelText( X, Y, W, H, ScrX, ScrY, ply )
    end
)
function ENT:LVSHudPaintFuelText( X, Y, W, H, ScrX, ScrY, ply )
    local tank = self:GetFuelTank()
    if not IsValid(tank) then return end
    local Fuel = tank:GetFuel()
    local hX = X + W - H * 0.5
    local hY = Y + H * 0.25 + H * 0.25

    surface.SetMaterial( MarnalPackChemins.Material(MarnalWS.Material( "marnal_mrp/vehicles/icons/fuel.png" )) )
    surface.SetDrawColor( 0, 0, 0, 200 )
    surface.DrawTexturedRectRotated( hX + 4, hY + 1, H * 0.4, H * 0.4, 0 )
    surface.SetDrawColor( color_white )
    surface.DrawTexturedRectRotated( hX + 2, hY - 1, H * 0.4, H * 0.4, 0 )

    self:LVSDrawCircle( hX, hY, H * 0.35, Fuel )
    draw.DrawText( math.Round(self:GetFuelTank():GetFuel() * 100,1).."%", "LVS_FONT_HUD_LARGE", X + 57, Y + 20, color_white, TEXT_ALIGN_LEFT )
end

function ENT:LVSHudPaint( X, Y, ply )
    if not self:LVSPreHudPaint( X, Y, ply ) then return end

    if ply ~= self:GetDriver() then return end

    local HitPlane = self:GetEyeTrace( true ).HitPos:ToScreen()
    local HitPilot = self:GetEyeTrace().HitPos:ToScreen()

    local pod = ply:GetVehicle()

    if self.Hud then
        if not pod:GetThirdPersonMode() then
            self:PaintHeliFlightInfo( X, Y, ply, HitPlane )
        end
    end

    if self.HudThirdPerson then
        if pod:GetThirdPersonMode() then
            self:PaintHeliFlightInfo( X, Y, ply, HitPlane )
        end
    end

    self:PaintCrosshairCenter( HitPlane )
    self:PaintCrosshairOuter( HitPilot )

    if ply:lvsMouseAim() and not ply:lvsKeyDown( "FREELOOK" ) then
        self:LVSHudPaintMouseAim( HitPlane, HitPilot )
    end

    self:LVSPaintHitMarker( HitPilot )
end

function ENT:DamageFX()
    self.nextDFX = self.nextDFX or 0

    if self.nextDFX < CurTime() then
        self.nextDFX = CurTime() + 0.05

        local HP = self:GetHP()
        local MaxHP = self:GetMaxHP()

        if HP > MaxHP * 0.25 then return end

        if self:GetBodygroup(10) == 0 then
            local effectdata = EffectData()
                effectdata:SetOrigin( self:LocalToWorld( Vector(-19,-47,123) ) )
                effectdata:SetNormal( self:GetUp() )
                effectdata:SetMagnitude( math.Rand(0.5,1.5) )
                effectdata:SetEntity( self )
            util.Effect( "lvs_exhaust_fire", effectdata )

            local effectdata = EffectData()
                effectdata:SetOrigin( self:LocalToWorld( Vector(-19,47,123) ) )
                effectdata:SetNormal( self:GetUp() )
                effectdata:SetMagnitude( math.Rand(0.5,1.5) )
                effectdata:SetEntity( self )
            util.Effect( "lvs_exhaust_fire", effectdata )
        else
            local effectdata = EffectData()
                effectdata:SetOrigin( self:LocalToWorld( Vector(19,-23,115) ) )
                effectdata:SetNormal( self:GetUp() )
                effectdata:SetMagnitude( math.Rand(0.5,1.5) )
                effectdata:SetEntity( self )
            util.Effect( "lvs_exhaust_fire", effectdata )

            local effectdata = EffectData()
                effectdata:SetOrigin( self:LocalToWorld( Vector(19,23,115) ) )
                effectdata:SetNormal( self:GetUp() )
                effectdata:SetMagnitude( math.Rand(0.5,1.5) )
                effectdata:SetEntity( self )
            util.Effect( "lvs_exhaust_fire", effectdata )
        end
    end
end


function ENT:OnFrame()
    local dt = RealFrameTime()
    self:AnimRotor(dt)
    self:DamageFX()
    self:AnimControlSurfaces(dt)
end

function ENT:AnimRotor(frametime)
    local RPM = self:GetThrottle() * 2500
    self.RPM = self.RPM and (self.RPM + RPM * frametime * 0.5) or 0

    self:ManipulateBoneAngles( 4, Angle(0,self.RPM,0) )
    self:ManipulateBoneAngles( 5, Angle(0,0,self.RPM) )
    self:InvalidateBoneCache()
end
function ENT:AnimControlSurfaces()
    self:ManipulateBoneAngles(6, Angle(0, 0, self:GetCabinRampFraction(CurTime()) * 45))
end

MarnalHeliHUD.Install(ENT)

