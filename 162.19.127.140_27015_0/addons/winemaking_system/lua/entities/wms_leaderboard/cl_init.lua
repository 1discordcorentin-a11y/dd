-- oink.industries
-- lua source: addons/winemaking_system/lua/entities/wms_leaderboard/cl_init.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

include( "shared.lua" )

ENT.PrintName = "Leaderboard"
ENT.Category = "Winemaking System"
ENT.Author = "Timmy"
ENT.Contact	= "http://steamcommunity.com/id/alshulgin"

local LocalPlayer = LocalPlayer

local bInspecting = false
local bRemoveCalcView = false

--[[

    prepareInspection

]]--

local function prepareInspection( self )
    if not IsValid( self ) then
        hook.Remove( "PlayerButtonDown", "Winemaking_PlayerButtonDown_LBInspect" )
        hook.Remove( "CalcView", "Winemaking_CalcView_LBInspect" )
        Winemaking.bDisablkeWMSAlcoholCView = nil
        return
    end

    local fNextKeypress = 0

    hook.Remove( "PlayerButtonDown", "Winemaking_PlayerButtonDown_LBInspect" )
    hook.Add( "PlayerButtonDown", "Winemaking_PlayerButtonDown_LBInspect", function( pPlayer, iButton )
        if ( iButton == Winemaking.Cfg.Keys[ "Pickup" ] ) then
            if ( CurTime() < fNextKeypress ) then
                return
            end

            fNextKeypress = ( CurTime() + .2 )

            if not IsValid( self ) then
                hook.Remove( "PlayerButtonDown", "Winemaking_PlayerButtonDown_LBInspect" )
                hook.Remove( "CalcView", "Winemaking_CalcView_LBInspect" )
                return
            end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 94db4b109a3b1f99e9e6bdf7b614a089f714627c4d37e21516fb1a750a403a75

            if ( self:GetPos():DistToSqr( LocalPlayer():GetPos() ) > 12000 ) then
                return
            end

            if bInspecting then
                TLib:Play2DSound( "tlib/click_02.mp3" )

                bRemoveCalcView = true

                self.bCanInspect = nil
                return
            end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cc8eb0026dc3dc81cbedcbff0730e2c156c13b4e4322538fb7f29fef8ad3b5d

            TLib:Play2DSound( "tlib/click_01.mp3" )

            -- Start inspection
            bInspecting = true

            local fLerpFOV = LocalPlayer():GetFOV()
            local tLerpPos, tLerpAng = LocalPlayer():EyePos(), LocalPlayer():EyeAngles()

            Winemaking.bDisablkeWMSAlcoholCView = true

            hook.Remove( "CalcView", "Winemaking_CalcView_LBInspect" )
            hook.Add( "CalcView", "Winemaking_CalcView_LBInspect", function( pPlayer, tPos, tAng, iFOV, iZNear, iZFar )
                if not IsValid( self ) then
                    hook.Remove( "PlayerButtonDown", "Winemaking_PlayerButtonDown_LBInspect" )
                    hook.Remove( "CalcView", "Winemaking_CalcView_LBInspect" )
                    return
                end

                local tPos = self:GetPos()

                local tNewAng = self:GetAngles()
                tNewAng:RotateAroundAxis( tNewAng:Up(), 180 )

                if bRemoveCalcView then
                    local tEyePos = LocalPlayer():EyePos()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

                    tLerpPos = LerpVector( RealFrameTime() * 16, tLerpPos, tEyePos )
                    tLerpAng = LerpAngle( RealFrameTime() * 16, tLerpAng, LocalPlayer():EyeAngles() )
                    fLerpFOV = Lerp( RealFrameTime() * 16, fLerpFOV, LocalPlayer():GetFOV() )

                    if ( tLerpPos:DistToSqr( tEyePos ) < 2 ) then
                        hook.Remove( "CalcView", "Winemaking_CalcView_LBInspect" )
                        hook.Remove( "PlayerButtonDown", "Winemaking_PlayerButtonDown_LBInspect" )

                        Winemaking.bDisablkeWMSAlcoholCView = nil
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691
                        
                        bInspecting = false
                        bRemoveCalcView = false                        
                    end
                else
                    tLerpPos = LerpVector( RealFrameTime() * 8, tLerpPos, tPos + ( self:GetForward() * 22 ) )
                    tLerpAng = LerpAngle( RealFrameTime() * 8, tLerpAng, tNewAng )
                    fLerpFOV = Lerp( RealFrameTime() * 8, fLerpFOV, 100 )
                end

            	local tView = {
            		origin = tLerpPos,
		            angles = tLerpAng,
            		fov = fLerpFOV,
		            drawviewer = false
            	}

            	return tView
            end )
        end
    end )

    self.bCanInspect = true
end

--[[

    ENT:DrawTranslucent

]]--

local sInspectKey = false

local sExit = false
local sInspect = false

function ENT:DrawTranslucent()
    self:DrawModel()

    if not TLib:IsEntityInRange( self, 48000 ) then
        if IsValid( self.dLeaderboard ) then
            if not self.dLeaderboard.bRemoving then
                self.dLeaderboard.bRemoving = true
                self.dLeaderboard:AlphaTo( 0, .5, 0, function()
                    if IsValid( self.dLeaderboard ) then
                        self.dLeaderboard:Remove()
                        self.dLeaderboard = nil
                    end
                end )
            end
        else
            return
        end
    end

    if not IsValid( self.dLeaderboard ) then
        Winemaking:CreateLeaderboard( self )
        return
    end

    local tPos = self:GetPos()
    local tAng = self:GetAngles()
    tAng:RotateAroundAxis( tAng:Up(), 90 )
    tAng:RotateAroundAxis( tAng:Forward(), 90 )

    local tUp = self:GetUp()

    cam.Start3D2D( tPos + ( tUp * 13.1 ) + ( self:GetForward() * .1 ) + ( self:GetRight() * 8.82 ), tAng, .0417 )
        self.dLeaderboard:PaintManual()
    cam.End3D2D()

    if TLib:IsEntityInRange( self, 12000 ) then
        if not sInspect then
            sInspectKey = string.upper( input.GetKeyName( Winemaking.Cfg.Keys[ "Pickup" ] ) )
            sExit = Winemaking:L( "Exit" )
            sInspect = Winemaking:L( "Inspect" )
        end

        if not bInspecting then
            prepareInspection( self )
        end

        local tToScreen = ( tPos + ( tUp * -15.5 ) ):ToScreen()
        cam.Start2D()
            TLib:KeyTooltip( sInspectKey, ( bInspecting and sExit or sInspect ), tToScreen.x, tToScreen.y )
        cam.End2D()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec
    
        return 
    end

    if self.bCanInspect then
        hook.Remove( "PlayerButtonDown", "Winemaking_PlayerButtonDown_LBInspect" )

        if bInspecting then
            TLib:Play2DSound( "tlib/click_02.mp3" )
            bRemoveCalcView = true
        end

        self.bCanInspect = nil
    end
end

