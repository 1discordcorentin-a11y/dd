-- oink.industries
-- lua source: addons/winemaking_system/lua/winemaking_system/shared/util.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

local LocalPlayer = LocalPlayer

-- Inventory related methods
local tContainer, tTree = {}, {}
for i = 1, 8 do
	tTree[ i ] = 0
	if ( i > 6 ) then
		continue
	end
	tContainer[ i ] = 0
end

Winemaking.InvSetup = {
	[ "player" ] = function() return ( Winemaking.GrapeVariety or {} ) end,
    [ "wms_bucket" ] = function() return ( Winemaking.GrapeVariety or {} ) end,
    [ "wms_crate" ] = function() return ( Winemaking.Item or {} ) end,
    [ "wms_container" ] = function() return tContainer end,
    [ "wms_tree" ] = function() return tTree end
}

--[[

	Winemaking:GetInventory
		Args: Inventory entity (entity)

]]--

function Winemaking:GetInventory( eEntity )
    if not IsValid( eEntity ) then
        return
    end

	if not self.InvSetup[ eEntity:GetClass() ] then
		return {}
	end

	if CLIENT then
		if not eEntity:IsPlayer() and not eEntity.bWMSInvInitialized then
			net.Start( "WinemakingSystemNW" )
				net.WriteUInt( 15, 4 )
				net.WriteEntity( eEntity )
			net.SendToServer()
			eEntity.bWMSInvInitialized = true
		end
	end

	return self.Inventories[ eEntity:EntIndex() ] or {}
end

--[[

	Winemaking:GetInventoryItem
		Args: Inventory entity (entity), Item ID (int)

]]--

function Winemaking:GetInventoryItem( eEntity, iItem )
    if not IsValid( eEntity ) then
        return
    end

	local tInv = self:GetInventory( eEntity )
	return ( tInv[ iItem ] or 0 )
end

-- Grape related methods

--[[

	Winemaking:IsValidGrape

]]--

function Winemaking:IsValidGrape( iVariety )
    if self.GrapeVariety[ iVariety ] then
		return true
	end
end

--[[
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

	Winemaking:GetGrapeName

]]--
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 94db4b109a3b1f99e9e6bdf7b614a089f714627c4d37e21516fb1a750a403a75

function Winemaking:GetGrapeName( iVariety )
    return self.GrapeVariety[ iVariety ].name
end

--[[

	Winemaking:GetGrapeWeight

]]--

function Winemaking:GetGrapeWeight( iVariety )
    return self.GrapeVariety[ iVariety ].weight
end

--[[
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

	Winemaking:GetGrapeColor

]]--

function Winemaking:GetGrapeColor( iVariety )
    return self.GrapeVariety[ iVariety ].color
end

--[[

    Winemaking:L
		Desc: Util function to return a lang string (no error)

]]--

function Winemaking:L( xEntry )
    return ( self.Lang[ ( xEntry or -1 ) ] or '[Missing::"Lang.' .. xEntry .. '"]' )
end

--[[

	VMSSys:IsMapEntity

]]--

local tMapEnts = {
    [ "wms_tree" ] = true,
    [ "wms_npc" ] = true,
	[ "wms_leaderboard" ] = true
}

function Winemaking:IsMapEntity( eEntity )
    if isstring( eEntity ) then
        return tMapEnts[ eEntity ]
    end

	if not IsValid( eEntity ) then
		return
	end

    return tMapEnts[ eEntity:GetClass() ]
end

--[[

	Winemaking:IsPlayerAdmin

]]--

function Winemaking:IsPlayerAdmin( pPlayer )
	local pPlayer = ( CLIENT and LocalPlayer() or pPlayer )
	if not IsValid( pPlayer ) or not pPlayer:IsPlayer() then
		return
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cc8eb0026dc3dc81cbedcbff0730e2c156c13b4e4322538fb7f29fef8ad3b5d

	if not self.Cfg.AdminRanks or table.IsEmpty( self.Cfg.AdminRanks ) then
		return pPlayer:IsAdmin()
	end

	return self.Cfg.AdminRanks[ pPlayer:GetUserGroup() ]
end

--[[

	Winemaking:IsPlayerWorker

]]--

function Winemaking:IsPlayerWorker( pPlayer )
	if not self.Cfg.AllowedTeams or table.IsEmpty( self.Cfg.AllowedTeams ) then
		return true
	end

	local pPlayer = ( CLIENT and LocalPlayer() or pPlayer )
	if not IsValid( pPlayer ) or not pPlayer:IsPlayer() then
		return
	end

	return self.Cfg.AllowedTeams[ team.GetName( pPlayer:Team() ) ]
end

------------------------------------------------
-- Items

--[[

	Winemaking:IsValidItem

]]--

function Winemaking:IsValidItem( iItem )
	if iItem and self.Item[ iItem ] then
		return true
	end
end

--[[
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

	Winemaking:GetItemCount

]]--

function Winemaking:GetItemCount( pPlayer, iItem )
	local pPlayer = ( CLIENT and LocalPlayer() or pPlayer )
	if not IsValid( pPlayer ) or not pPlayer:IsPlayer() or not self:IsValidItem( iItem ) then
		return
	end

	if not pPlayer.WMS_EntCount then
		return 0
	end

	return ( pPlayer.WMS_EntCount[ iItem ] or 0 )
end

--[[

	Winemaking:GetItemLimit

]]--

function Winemaking:GetItemLimit( iItem )
	if self:IsValidItem( iItem ) then
		return math.max( self.Item[ iItem ].limit, 0 )
	end
end

