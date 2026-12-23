-- oink.industries
-- lua source: addons/winemaking_system/lua/entities/wms_tank/cl_init.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

include( "shared.lua" )

ENT.PrintName = "Tank"
ENT.Category = "Winemaking System"
ENT.Author = "Timmy"
ENT.Contact	= "http://steamcommunity.com/id/alshulgin"

local color_green = Color( 0, 255, 0 )
local color_bg = ColorAlpha( color_green, 8 )

local matReload = Material( "winemaking_system/reload.png", "smooth" )
local matParticle = Material( "winemaking_system/particle_wine.png", "smooth" )

local iMaxTankWeight = false
local iMaxBottleWeight = false

--[[

    emitParticle

]]--

local function emitParticle( eEntity )
    if not eEntity:GetOpenValve() then
        if timer.Exists( "WMS_TankParticles_" .. eEntity:EntIndex() ) then
            timer.Remove( "WMS_TankParticles_" .. eEntity:EntIndex() )
        end

        return
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

    if timer.Exists( "WMS_TankParticles_" .. eEntity:EntIndex() ) then
        return
    end

    local eEntity = eEntity
    local tColor = Winemaking:GetGrapeColor( eEntity:GetVariety() )

    local function createParticles()
        if not IsValid( eEntity ) then
            if timer.Exists( "WMS_TankParticles_" .. eEntity:EntIndex() ) then
                timer.Remove( "WMS_TankParticles_" .. eEntity:EntIndex() )
            end

            return
        end

        local tPos = eEntity:GetPos() + ( eEntity:GetForward() * 21 ) + ( eEntity:GetUp() * -28.5 )
        local oEmitter = ParticleEmitter( tPos )

        local oParticle = oEmitter:Add( matParticle, tPos )
        if not oParticle then
            return
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

        oParticle:SetDieTime( 5 )
        oParticle:SetStartAlpha( 230 )
        oParticle:SetEndAlpha( 0 )
        oParticle:SetStartSize( .5 )
        oParticle:SetEndSize( .5 )
        oParticle:SetColor( tColor.r, tColor.g, tColor.b )
        oParticle:SetGravity( Vector( 0, 0, -3 ) )

        oEmitter:Finish()
    end

    timer.Create( "WMS_TankParticles_" .. eEntity:EntIndex(), .16, 0, createParticles )    
end

--[[

    ENT:DrawTranslucent

]]--

function ENT:DrawTranslucent()
    self:DrawModel()

    if not TLib:IsEntityInRange( self, 64000 ) then
        if self.bInitialized then
            self.sVariety = nil
            self.iWeight = nil
            self.sWeight = nil
            self.sBottles = nil
            self.sLost = nil

            emitParticle( self )

            self.bInitialized = nil
        end

        return
    end

    if not iMaxTankWeight then
        iMaxTankWeight = Winemaking.Cfg.MaxTankWeight
    end

    if not iMaxBottleWeight then
        iMaxBottleWeight = Winemaking.Cfg.BottleWeight
    end

    if not self.bInitialized then
        self.iVariety = self:GetVariety()
        self.sVariety = Winemaking:IsValidGrape( self.iVariety ) and Winemaking:GetGrapeName( self.iVariety ) or ""
        if ( string.len( self.sVariety ) > 10 ) then
            self.sVariety = string.sub( self.sVariety, 0, 10 ) .. "..."
        end

        self.iWeight = self:GetWeight()
        self.sWeight = ( TLib:FormatWeight( self.iWeight ) .. "/" .. TLib:FormatWeight( iMaxTankWeight ) )

        local iMaxBottles = math.floor( self.iWeight / iMaxBottleWeight )

        self.sBottles = ( Winemaking:L( "Bottles" ) .. ": " .. iMaxBottles )
        self.sLost = (  Winemaking:L( "Lost" ) .. ": " .. TLib:FormatWeight( ( self.iWeight - ( iMaxBottles * iMaxBottleWeight ) ) ) )

        self.bInitialized = true
        return
    end

    local tPos = self:GetPos()
    local tAng = self:GetAngles()

    if ( self.iWeight > 0 ) and TLib:IsEntityInRange( self, 9200 ) then
        local tToScreen = ( tPos + ( self:GetForward() * 20 ) - Vector( 0, 0, 20 ) ):ToScreen()
        cam.Start2D()
            TLib:KeyTooltip( "E", Winemaking:L( "PurgeTank" ), tToScreen.x, tToScreen.y )
        cam.End2D()
    end


    tAng:RotateAroundAxis( tAng:Up(), 90 )
    tAng:RotateAroundAxis( tAng:Forward(), 90 )

    if ( self.iVariety == 0 ) then
        cam.Start3D2D( tPos + ( self:GetForward() * 21.6 ) + ( self:GetUp() * -9 ), tAng, .036 )
            surface.SetDrawColor( color_bg )
            surface.SetMaterial( matReload )
            surface.DrawTexturedRectRotated( 0, 0, 100, 100, - ( CurTime() * 128 ) )

            draw.SimpleText( Winemaking:L( "Empty" ) .. "...", "TLib.B.32", 0, 0, color_green, 1, 1 )
        cam.End3D2D()
        return
    end

    cam.Start3D2D( tPos + ( self:GetForward() * 21.6 ) + ( self:GetUp() * -9 ), tAng, .036 )
        draw.SimpleText( self.sVariety, "TLib.B.32", 0, -40, color_green, 1, 4 )
        draw.SimpleText( self.sWeight, "TLib.R.24", 0, -40, color_green, 1, 3 )

        surface.SetDrawColor( color_bg )
        surface.DrawRect( -64, -1, 128, 2 )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

        surface.SetDrawColor( color_green )
        surface.DrawRect( -64, -1, ( ( 128 * self.iWeight ) / iMaxTankWeight ), 2 )

        draw.SimpleText( self.sBottles, "TLib.B.32", 0, 40, color_green, 1, 4 )
        draw.SimpleText( self.sLost, "TLib.R.24", 0, 40, color_green, 1, 3 )
    cam.End3D2D()
end

--[[

    ENT:OnVarChanged
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

]]--

function ENT:OnVarChanged( sName, xOld, xNew )
    if not TLib:IsEntityInRange( self, 64000 ) then
        return
    end

    if ( sName == "OpenValve" ) then
        return
    end

    timer.Simple( 0, function()
        if not IsValid( self ) then
            return
        end

        local iVariety = self:GetVariety()
        if not self.iVariety or ( self.iVariety ~= iVariety ) then
            self.iVariety = iVariety
            self.sVariety = Winemaking:IsValidGrape( iVariety ) and Winemaking:GetGrapeName( iVariety ) or ""
            if ( string.len( self.sVariety ) > 10 ) then
                self.sVariety = string.sub( self.sVariety, 0, 10 ) .. "..."
            end
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714

        self.iWeight = self:GetWeight()
        self.sWeight = ( TLib:FormatWeight( self.iWeight ) .. "/" .. TLib:FormatWeight( iMaxTankWeight ) )

        local iMaxBottles = math.floor( self.iWeight / iMaxBottleWeight )

        self.sBottles = ( Winemaking:L( "Bottles" ) .. ": " .. iMaxBottles )
        self.sLost = ( Winemaking:L( "Lost" ) .. ": " .. TLib:FormatWeight( ( self.iWeight - ( iMaxBottles * iMaxBottleWeight ) ) ) )
    end )
end

--[[

    ENT:OnVarChanged

]]--

function ENT:OnValveStateChanged( sName, xOld, xNew )
    if not TLib:IsEntityInRange( self, 64000 ) then
        return
    end

    timer.Simple( 0, function()
        emitParticle( self )
    end )
end

--[[

    ENT:OnRemove

]]--

function ENT:OnRemove()
    local iEntIndex = self:EntIndex()
    if timer.Exists( "WMS_TankParticles_" .. iEntIndex ) then
        timer.Remove( "WMS_TankParticles_" .. iEntIndex )
    end
end

