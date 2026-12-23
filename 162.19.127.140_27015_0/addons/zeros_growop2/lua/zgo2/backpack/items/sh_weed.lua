-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/backpack/items/sh_weed.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

	Here we register a custom Backpack item class to overwrite
		What custom data we wanna send to the client
		How the item looks in the slot
		When it can be pickedup or dropped from the inventory

*/

local function SnapshotPanel(itm,SlotData)
	local imgpnl = vgui.Create("DImage", itm)
	imgpnl:Dock(FILL)

	local img = zclib.Snapshoter.Get({
		class = SlotData.Class,
		model = SlotData.Model,
		PlantID = SlotData.weed_id,
	}, imgpnl)

	imgpnl:SetImage(img and img or "materials/zerochain/zerolib/ui/icon_loading.png")
	return imgpnl
end


zgo2.Backpack.RegisterItem("zgo2_jar",{
	CanPickUp = function(ent) return ent:GetWeedID() > 0 end,

	CanDrop = function(ply, data)
		if zgo2.Jar.ReachedSpawnLimit(ply) then
			zclib.Notify(ply, zgo2.language[ "Spawnlimit" ], 1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

			return
		end
		return true
	end,

	GetData = function(slot_data) return { weed_id = slot_data.DT.WeedID, weed_amount = slot_data.DT.WeedAmount or 1 } end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

	DisplayOverwrite = function(itm,SlotData) return SnapshotPanel(itm,SlotData) end
})

zgo2.Backpack.RegisterItem("zgo2_weedblock",{
	CanPickUp = function(ent) return ent:GetWeedID() > 0 end,
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

	CanDrop = function(ply, data)
		if zgo2.Weedblock.ReachedSpawnLimit(ply) then
			zclib.Notify(ply, zgo2.language[ "Spawnlimit" ], 1)

			return
		end
		return true
	end,

	GetData = function(slot_data) return { weed_id = slot_data.DT.WeedID, weed_amount = slot_data.DT.WeedAmount or 1 } end,

	DisplayOverwrite = function(itm,SlotData) return SnapshotPanel(itm,SlotData) end
})

