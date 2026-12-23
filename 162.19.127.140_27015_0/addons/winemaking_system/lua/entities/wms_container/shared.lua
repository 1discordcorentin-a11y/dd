-- oink.industries
-- lua source: addons/winemaking_system/lua/entities/wms_container/shared.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ENT.Spawnable = true
ENT.AdminSpawnable = true

local tSlotPos = {
    [ 1 ] = { x = -6.8, y = -2.8 },
    [ 2 ] = { x = 0, y = -2.8 },
    [ 3 ] = { x = 6.8, y = -2.8 },
    [ 4 ] = { x = -6.8, y = 2.8 },
    [ 5 ] = { x = 0, y = 2.8 },
    [ 6 ] = { x = 6.8, y = 2.8 }
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cc8eb0026dc3dc81cbedcbff0730e2c156c13b4e4322538fb7f29fef8ad3b5d

--[[

    ENT:GetSlotPos

]]--
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714

function ENT:GetSlotPos( iSlot )
    return tSlotPos[ iSlot ] or { x = 0, y = 0 }
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 94db4b109a3b1f99e9e6bdf7b614a089f714627c4d37e21516fb1a750a403a75

--[[

    ENT:GetSlotPos

]]--

function ENT:GetSellPrice()
    local tInv = Winemaking:GetInventory( self )
    if not tInv or not istable( tInv ) or table.IsEmpty( tInv ) then
        return 0
    end

    local iSellPrice = 0
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

	for iSlot, iVariety in pairs( tInv ) do
		if ( iVariety == 0 ) or not Winemaking.WineVariety[ iVariety ] then
            continue
        end

        iSellPrice = ( iSellPrice + ( Winemaking.WineVariety[ iVariety ].sellPrice or 0 ) )
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714

    return iSellPrice
end

