-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/rack/sh_rack.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Rack = zgo2.Rack or {}

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e

	Players can place pots on the rack, just so the pots just stand randomly in a room. Idk looks better
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

*/

/*
	Get the UniqueID
*/
function zgo2.Rack.GetID(ListID)
    return zgo2.Rack.GetData(ListID).uniqueid
end

/*
	Get the list id
*/
function zgo2.Rack.GetListID(UniqueID)
    return zgo2.config.Racks_ListID[UniqueID] or 0
end

/*
	Get the Rack config data
*/
function zgo2.Rack.GetData(UniqueID)
    if UniqueID == nil then return end

    // If its a list id then lets return its data
    if zgo2.config.Racks[UniqueID] then return zgo2.config.Racks[UniqueID] end

    // If its a uniqueid then lets get its list id and return the data
    local id = zgo2.Rack.GetListID(UniqueID)
    if UniqueID and id and zgo2.config.Racks[id] then
        return zgo2.config.Racks[id]
    end
end

/*
	Returns the name
*/
function zgo2.Rack.GetName(UniqueID)
	local dat = zgo2.Rack.GetData(UniqueID)
	if not dat then return "Unkown" end
	return dat.name
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

