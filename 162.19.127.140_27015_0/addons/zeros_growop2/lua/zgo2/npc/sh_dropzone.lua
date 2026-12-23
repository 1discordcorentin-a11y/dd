-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/npc/sh_dropzone.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.DropZone = zgo2.DropZone or {}
zgo2.DropZone.List = zgo2.DropZone.List or {}

// Package Drop System
/*

	The player need to deliver the weed to the specified location and the Package need to idle at the location for 60 seconds or so

*/

if SERVER then
    file.CreateDir("zgo2")

    concommand.Add("zgo2_DropZone_remove", function(ply, cmd, args)
        if zclib.Player.IsAdmin(ply) then
            zclib.Zone.Remove("zgo2_drop_zone")
			zclib.Notify(ply, "Removed all dropzones for " .. string.lower(game.GetMap()) .. "!", 0)
        end
    end)
end

zclib.Zone.Setup("zgo2_drop_zone",{
    script = "Zero´s GrowOP 2",

    // The path of the save file
    path =  "zgo2/" .. string.lower(game.GetMap()) .. "_dropzones" .. ".txt",

    // Return the var we store the data in
    GetData = function() return zgo2.DropZone.List end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

    // Gets called when the zone data loads
    Load = function(data)
        zgo2.DropZone.List = data
        zgo2.Print("Updated DropZones!")
    end,

    // Gets called when the zone data gets removed
    Remove = function()
        zgo2.DropZone.List = {}
    end,

    // The name of the toolgun lua file
    ToolName = "zgo2_dropzone",

    // Draw the name of the zone in the pewview
    DrawZone = function(zoneID, zoneData)
        draw.SimpleText("DropZone", zclib.GetFont("zclib_font_medium"), 0, 0, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

    // Gets called when a zone is about to get removed
    //OnZoneRemoved = function(zone_id, zone_data) end,

    // If set then the zones will snap
    //SnapSize = 10,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

    // The default height of the zone
    BaseHeight = 50,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

    // Overwrites how much extra height will be added when drawing the Zone Box
    ExtraHeight = 25,

    // If set then the drawn zones will be filled
    FillZone = true,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

	// Makes the zones visible through the map
	WriteZ = false,
})

// If the provided position is inside one of the zones then we return true
function zgo2.DropZone.Overlap(pos)
    return zclib.Zone.CheckAll("zgo2_drop_zone",pos)
end

if CLIENT then
    // Highlights the problem zone
    function zgo2.DropZone.HighlightZone(zoneid)
        zclib.Zone.DrawSingle("zgo2_drop_zone",zoneid)
    end
end

/*
	Returns the first zone which is not in use currently by a player
*/
function zgo2.DropZone.GetFree()
	local list = {}
	for k,v in pairs(zgo2.DropZone.List) do
		if not IsValid(v.User) then
			table.insert(list,k)
		end
	end
	return list[math.random(#list)]
end

