-- oink.industries
-- lua source: addons/winemaking_system/lua/winemaking_system/client/hooks.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

local LocalPlayer = LocalPlayer
local tHook = {}

-- tButtonDown
local tButtonDown = {
    -- Inventory
    [ Winemaking.Cfg.Keys[ "Inventory" ] ] = function( pPlayer )
        if pPlayer:GetGrapeBucket() then
            Winemaking:ShowInventory()
            return
        end

        local tTrace = pPlayer:GetEyeTrace()
        if IsValid( tTrace.Entity ) and ( tTrace.Entity:GetClass() == "wms_bucket" ) then
            if ( tTrace.Entity:GetPos():DistToSqr( pPlayer:GetPos() ) < 9200 ) then
                Winemaking:ShowInventory( tTrace.Entity )

                local tBucket = { tTrace.Entity }
                local tHaloCol = Color( 225, 245, 255 )

                hook.Add( "PreDrawHalos", "Winemaking_PreDrawHalos_BucketHalo", function()
                    if not IsValid( tBucket[ 1 ] ) then
                        hook.Remove( "PreDrawHalos", "Winemaking_PreDrawHalos_BucketHalo" )
                        return
                    end

                    halo.Add( tBucket, tHaloCol, 2, 2, 2 )
                end )
            end
        end
    end,
    -- Harvest
    [ Winemaking.Cfg.Keys[ "Pickup" ] ] = function( pPlayer )
        if not IsValid( Winemaking.eFruitInRange ) then
            return
        end

        local eEntity = Winemaking.eFruitInRange:GetParent()
        if not IsValid( eEntity ) or ( eEntity:GetClass() ~= "wms_tree" ) or ( eEntity:GetPhase() ~= 1 ) then
            return
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cc8eb0026dc3dc81cbedcbff0730e2c156c13b4e4322538fb7f29fef8ad3b5d

        if not LocalPlayer():CanCollectGrape( eEntity:GetVariety() ) then
            return
        end

        Winemaking.iPickupProgress = CurTime()

        local tFruit = { Winemaking.eFruitInRange }
        local tHaloCol = Color( 225, 245, 255 )

        hook.Add( "PreDrawHalos", "Winemaking_PreDrawHalos_FruitHalo", function()
	        halo.Add( tFruit, tHaloCol, 2, 2, 2, true, true )
        end )
    end
}

--[[

    PlayerButtonDown

]]--

tHook[ "PlayerButtonDown" ] = function( pPlayer, iKey )
    if ( pPlayer == LocalPlayer() ) and tButtonDown[ iKey ] then
        tButtonDown[ iKey ]( pPlayer )
    end
end

--[[

    PlayerButtonUp

]]--
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

tHook[ "PlayerButtonUp" ] = function( pPlayer, iKey )
    if ( pPlayer ~= LocalPlayer() ) or ( iKey ~= Winemaking.Cfg.Keys[ "Pickup" ] ) then
        return
    end

    if Winemaking.iPickupProgress then
        Winemaking.iPickupProgress = nil
        hook.Remove( "PreDrawHalos", "Winemaking_PreDrawHalos_FruitHalo" )
    end
end

--[[

    CanTool

]]--

tHook[ "CanTool" ] = function( pPlayer, tTrace, sTool )
	if ( sTool == "wms_admintool" ) then
		return pPlayer:IsSuperAdmin()
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

--[[

    PostPlayerDraw
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

]]--

tHook[ "PostPlayerDraw" ] = function( pPlayer )
	if not pPlayer:GetGrapeBucket() then
        if pPlayer.eGrapeBucket then
    		Winemaking:ClearPlayerBucket( pPlayer )
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cc8eb0026dc3dc81cbedcbff0730e2c156c13b4e4322538fb7f29fef8ad3b5d

    	return
	end

    local iBone = ( Winemaking.Cfg.ModelBoneAttach[ pPlayer:GetModel() ] or 4 )

    local tPos, tAng = pPlayer:GetBonePosition( iBone )
    if not tPos or not tAng then
		Winemaking:ClearPlayerBucket( pPlayer )
        return
    end

    tAng:RotateAroundAxis( tAng:Forward(), 90 )
    tAng:RotateAroundAxis( tAng:Right(), -75 )

    tPos = tPos + ( tAng:Up() * ( pPlayer:OBBCenter().z * - .17 ) ) + ( tAng:Forward() * - 11 )

	if not IsValid( pPlayer.eGrapeBucket ) then
		pPlayer.eGrapeBucket = ClientsideModel( "models/sterling/wms_bucket_container.mdl", RENDERMODE_NORMAL )
		pPlayer.eGrapeBucket:SetNoDraw( true )
        pPlayer.eGrapeBucket:SetModelScale( .9, 0 )
        pPlayer.eGrapeBucket:SetBodygroup( 1, 2 )
    end

    local eBucket = pPlayer.eGrapeBucket
    if not eBucket.bSubMatReady then
        Winemaking:SetupGrapeSubMaterial( eBucket )
        return
    end

	eBucket:SetPos( tPos )
	eBucket:SetAngles( tAng )
	eBucket:SetRenderOrigin( tPos )
	eBucket:SetRenderAngles( tAng )
	eBucket:DrawModel()
end

local addHook = hook.Add
for k, v in pairs( tHook ) do
    addHook( k, "Winemaking_" .. k, v )
end

addHook = nil
tHook = nil

