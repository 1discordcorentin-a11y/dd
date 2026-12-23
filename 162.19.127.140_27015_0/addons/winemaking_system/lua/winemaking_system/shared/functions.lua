-- oink.industries
-- lua source: addons/winemaking_system/lua/winemaking_system/shared/functions.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

local mPlayer = FindMetaTable( "Player" )

--[[
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- cedc4d8887b5147096f8189d74b79fb0672d6c8ce5628764397255a7539d3d6e

    mPlayer:GetGrapeBucket
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

]]--
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

function mPlayer:GetGrapeBucket()
	return self.bHasGrapeBucket
end

--[[

    mPlayer:GetGrapeBucketWeight

]]--
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

function mPlayer:GetGrapeBucketWeight()
	if not self:GetGrapeBucket() then
		return
	end

	local tInventory = Winemaking:GetInventory( self )
	if not tInventory or not istable( tInventory ) then
		return 0
	end

	local iTotalWeight = 0
    for iItem, iAmount in pairs( tInventory ) do
        local iWeight = ( iAmount * ( Winemaking.GrapeVariety[ iItem ].weight or 300 ) )
        iTotalWeight = ( iTotalWeight + iWeight )
	end

	return iTotalWeight
end

--[[

    mPlayer:CanCollectGrape

]]--

function mPlayer:CanCollectGrape( iVariety )
	if not self:GetGrapeBucket() then
		return
	end

	if ( ( self:GetGrapeBucketWeight() + ( Winemaking.GrapeVariety[ iVariety ].weight or 300 ) ) > Winemaking.Cfg.MaxBucketWeight ) then
		return
	end

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

--[[

	Winemaking:GetAlcoholLevel

]]--

function Winemaking:GetAlcoholLevel( pPlayer )
	local pPlayer = ( CLIENT and LocalPlayer() or pPlayer )
	if not IsValid( pPlayer ) or not pPlayer:IsPlayer() then
		return
	end

	return ( pPlayer.iAlcoholLevel or 0 )
end

