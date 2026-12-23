-- oink.industries
-- lua source: addons/winemaking_system/lua/winemaking_system/client/init.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

local LocalPlayer = LocalPlayer

--[[

    onInventoryUpdate

]]--

local function onInventoryUpdate( iEntIndex )
    if Winemaking.Inventories[ iEntIndex ] and table.IsEmpty( Winemaking.Inventories[ iEntIndex ] ) then
        Winemaking.Inventories[ iEntIndex ] = nil
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

    local eEntity = Entity( iEntIndex )
    if not IsValid( eEntity ) then
        return
    end

    if ( eEntity == LocalPlayer() ) then
        if IsValid( Winemaking.Inventory ) then
    	    Winemaking:ShowInventory( false, true )
        end
        return
	end

    eEntity.bWMSInvInitialized = true

    local sClass = eEntity:GetClass()
    if ( sClass == "wms_bucket" ) then
        Winemaking:ShowInventory( eEntity, true )
        return
    end

    if ( sClass == "wms_container" ) then
        eEntity:BuildCSBottles()
        return
    end

    if ( sClass == "wms_crate" ) then
        Winemaking:UpdateCrate( eEntity )
    end
end

--[[

    WinemakingSystemNW

]]--

local tPacket = {
    -- Open ent editor (admin)
    [ 0 ] = function()
        local eEntity = net.ReadEntity()
        Winemaking:ShowEntEditor( eEntity )
    end,
    -- Bucket state change
    [ 1 ] = function()
    	local pPlayer = net.ReadEntity()
	    local bEquip = net.ReadBool()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

        if not IsValid( pPlayer ) then
	        return
    	end

        if ( pPlayer == LocalPlayer() ) then
            timer.Simple( 0, function()
                if IsValid( Winemaking.Inventory ) then
                    Winemaking.Inventory:Remove()
                end
            end )
        end

        if bEquip then
            Winemaking:EquipBucket( pPlayer )
            return
        end
        
        Winemaking:DropBucket( pPlayer )
    end,
    -- Bucket content update
    [ 2 ] = function()
    	local sContents = net.ReadString()
        LocalPlayer().tWMSInventory = util.JSONToTable( sContents )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

        if IsValid( Winemaking.Inventory ) then
            Winemaking:ShowInventory( false, true )
        end
    end,
    -- NPC GUI
    [ 3 ] = function()
        local iSellPrice = net.ReadUInt( 24 )
        local iDonatorReward = net.ReadUInt( 24 )
        local iResalePrice = net.ReadUInt( 24 )

        local eNPC = net.ReadEntity()

        Winemaking:NPCToast( eNPC, iSellPrice, iDonatorReward, iResalePrice )
    end,
    -- Crate GUI
    [ 4 ] = function()
        local eCrate = net.ReadEntity()
        Winemaking:OpenCrate( eCrate )
    end,
    -- Fermentation toast
    [ 5 ] = function()
        local eBarrel = net.ReadEntity()
        local dToast = vgui.Create( "TLToast" )
        dToast:SetWide( ( ScrH() * .46 ) )
        dToast:MakePopup()
        dToast:SetBgBlur( false )
        dToast:SetHeader( Winemaking:L( "SealBarrel" ), nil, "TLib.Standard" )

        dToast:AddChoice( Winemaking:L( "Yes" ), function( dChoice )
            if IsValid( dToast.dClose ) then
                dToast.dClose:DoClickInternal()
            end

            net.Start( "WinemakingSystemNW" )
                net.WriteUInt( 11, 4 )
                net.WriteEntity( eBarrel )
            net.SendToServer()
        end )
        dToast:AddChoice( Winemaking:L( "No" ), function( dChoice )
            if IsValid( dToast.dClose ) then
                dToast.dClose:DoClickInternal()
            end
        end )

        dToast:Center()
    end,
    -- Tank purge toast
    [ 6 ] = function()
        local eTank = net.ReadEntity()
        if not IsValid( eTank ) or ( eTank:GetClass() ~= "wms_tank" ) then
            return
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- cedc4d8887b5147096f8189d74b79fb0672d6c8ce5628764397255a7539d3d6e

        if IsValid( eTank.eAttachedBottle ) or IsValid( eTank.eAttachedBarrel ) then
            return
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714

        local bOpen = eTank:GetOpenValve()
        local sChoice = Winemaking:L( "CloseValve" )

        local dToast = vgui.Create( "TLToast" )
        dToast:SetWide( ( ScrH() * .4 ) )
        dToast:MakePopup()
        dToast:SetBgBlur( false )

        if bOpen then
            dToast:SetHeader( Winemaking:L( "CloseValve" ) .. "?", nil, "TLib.Standard" )
        else
            local iWeight = eTank:GetWeight()
            local sLeft = TLib:FormatWeight( iWeight - math.floor( iWeight / Winemaking.Cfg.BottleWeight ) )
    
            dToast:SetHeader( Winemaking:L( "PurgeTank" ) .. "?", string.format( Winemaking:L( "UpToGramsLost" ), sLeft ), "TLib.Title" )
            sChoice = Winemaking:L( "OpenValve" )
        end

        dToast:AddChoice( sChoice, function( dChoice )
            if IsValid( dToast.dClose ) then
                dToast.dClose:DoClickInternal()
            end

            net.Start( "WinemakingSystemNW" )
                net.WriteUInt( 12, 4 )
                net.WriteEntity( eTank )
            net.SendToServer()
        end )

        dToast:AddChoice( Winemaking:L( "Cancel" ), function( dChoice )
            if IsValid( dToast.dClose ) then
                dToast.dClose:DoClickInternal()
            end
        end )

        dToast:Center()
    end,
    -- Received when Winemaking:SetInventory is called serverside
    [ 7 ] = function()
        local iEntIndex = net.ReadUInt( 14 )
        local iMaxEntries = net.ReadUInt( 6 )

        if ( iMaxEntries == 0 ) then
            return
        end

        if not Winemaking.Inventories[ iEntIndex ] then
            Winemaking.Inventories[ iEntIndex ] = {}
        end

        for i = 1, iMaxEntries do
            local iAmount = net.ReadUInt( 14 )
            Winemaking.Inventories[ iEntIndex ][ i ] = ( ( iAmount > 0 ) and iAmount or nil )
        end

        onInventoryUpdate( iEntIndex )
    end,
    -- Received when Winemaking:SetInventoryItem is called serverside
    [ 8 ] = function()
        local iEntIndex = net.ReadUInt( 14 )
        local iItem = net.ReadUInt( 6 )
        local iAmount = net.ReadUInt( 14 )

        if not Winemaking.Inventories[ iEntIndex ] then
            Winemaking.Inventories[ iEntIndex ] = {}
        end

        Winemaking.Inventories[ iEntIndex ][ iItem ] = ( ( iAmount > 0 ) and iAmount or nil )
        onInventoryUpdate( iEntIndex )
    end,
    -- Received on entity remove (if entity has an inventory)
    [ 9 ] = function()
        local iEntIndex = net.ReadUInt( 14 )

        Winemaking.Inventories[ iEntIndex ] = nil
        onInventoryUpdate( iEntIndex )
    end,
    -- Inventory request callback
    [ 10 ] = function()
        local iEntIndex = net.ReadUInt( 14 )
        local iMaxEntries = net.ReadUInt( 6 )

        if not Winemaking.Inventories[ iEntIndex ] then
            Winemaking.Inventories[ iEntIndex ] = {}
        end

        for i = 1, iMaxEntries do
            local iAmount = net.ReadUInt( 14 )
            Winemaking.Inventories[ iEntIndex ][ i ] = ( ( iAmount > 0 ) and iAmount or nil )
        end

        onInventoryUpdate( iEntIndex )
    end,
    -- Player alcohol level changed
    [ 11 ] = function()
        local iLevel = net.ReadUInt( 7 )
        Winemaking:SetAlcoholLevel( iLevel )
    end,
    -- Item count update
    [ 12 ] = function()
        local iItem = net.ReadUInt( 3 )
        local iNewAmount = net.ReadUInt( 6 )

        LocalPlayer().WMS_EntCount = LocalPlayer().WMS_EntCount or {}
        LocalPlayer().WMS_EntCount[ iItem ] = iNewAmount
    end,
    -- Update leaderboard
    [ 13 ] = function()
        local iEntries = net.ReadUInt( 4 )

        Winemaking.Leaderboard = {}
        for i = 1, iEntries do
            local sSteamID = net.ReadString()
            local sName = net.ReadString()
            local sAvatarHash = net.ReadString()
            local fScore = net.ReadFloat()
    
            Winemaking.Leaderboard[ i ] = {
                [ "steamid" ] = sSteamID,
                [ "name" ] = sName,
                [ "avatarhash" ] = sAvatarHash,
                [ "score" ] = fScore
            }
        end

        table.SortByMember( Winemaking.Leaderboard, "score" )
    end,
    [ 14 ] = function()
        local sSteamID = net.ReadString()
        local fScore = net.ReadFloat()

        if not Winemaking.Leaderboard then
            return
        end

        for k, v in ipairs( Winemaking.Leaderboard ) do
            if ( v.steamid == sSteamID ) then
                v.score = fScore
            end
        end

        table.SortByMember( Winemaking.Leaderboard, "score" )
    end
}

net.Receive( "WinemakingSystemNW", function()
    local i = net.ReadUInt( 4 )
    if tPacket[ i ] then
        tPacket[ i ]()
    end
end )

