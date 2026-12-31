-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/zgo2/marketplace/sh_cargo.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Cargo = zgo2.Cargo or {}
zgo2.Cargo.List = zgo2.Cargo.List or {}

/*

	To make the marketplace more usable im gonna add a config for what kind of stuff can be added as cargo.
	By default its just the weed but we maybe wonna smuggle / sell something else.

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a

function zgo2.Cargo.Add(class,data)
	zgo2.Cargo.List[class] = data
end

function zgo2.Cargo.Get(class)
	return zgo2.Cargo.List[class]
end

// Returns if the player can sell this cargo
function zgo2.Cargo.CanSell(data,ply)
	local Config = zgo2.Cargo.Get(data[1])
	return Config.CanSell(data,ply)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0abb05d5bdb8603cb590cbf044402fa68852201f14b99b6f9b5f32e644497d4
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

// Returns a list of all the cargo ids the player is allowed to sell
function zgo2.Cargo.GetAllowed(ply)

	local AllowedList = {}

	// Go through all the diffrent cargo types
	for cargo_type,cargo_config in pairs(zgo2.Cargo.List) do

		// Go through all the different cargo type variations
		for _,cargo_data in pairs(cargo_config.GetAll()) do

			// Is the player allowed to sell this cargo type?
			if cargo_config.CanSell(cargo_data,ply) then
				table.insert(AllowedList,cargo_data)
			end
		end
	end

	return AllowedList
end

/*
zgo2.Cargo.Add("prop_vehicle_jeep",{
	HasSpillage = false,
	GetData = function(ent) return {"prop_vehicle_jeep",1} end,
	CanMerge = function(data01,data02) return data01[1] == data02[1] end,
	Merge = function(data01,data02) return {"prop_vehicle_jeep",data01[2] + data02[2]} end,
	GetThumbnailData = function(cargo_data) return { class = "prop_vehicle_jeep", model = "models/buggy.mdl"} end,
	GetName = function(cargo_data) return "Jeep" end,
	SetAmount = function(cargo_data,val) cargo_data[2] = val end,
	GetAmount = function(cargo_data) return cargo_data[2] end,
	DisplayAmount = function(val) return val .. "x" end,
	GetSellValue = function(cargo_data) return 2000 end,
	GetShippingCost = function(cargo_data) return 400 end,
	GetRandom = function() return {"prop_vehicle_jeep",math.random(10)} end,
})
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 57ee05763e1c85b121867369e5e7684f39b805285390f4a706f251d7186fe2df

