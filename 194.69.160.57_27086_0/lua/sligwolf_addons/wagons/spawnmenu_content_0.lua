-- oink.industries
-- lua source: lua/sligwolf_addons/wagons/spawnmenu_content.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local headerFreight = {header = "Train Cars Freight"}

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_woodtrunks_small", {
	header = "Train Cars Freight",
	title = "Wood Trunks - S",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/woodtrunks_small.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_woodtrunks_med", {
	header = "Train Cars Freight",
	title = "Wood Trunks - M",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/woodtrunks_med.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_woodtrunks_long", {
	header = "Train Cars Freight",
	title = "Wood Trunks - L",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/woodtrunks_long.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_woodplanks_small", {
	header = "Train Cars Freight",
	title = "Wood Planks - S",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/woodplanks_small.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_woodplanks_med", {
	header = "Train Cars Freight",
	title = "Wood Planks - M",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/woodplanks_med.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_woodplanks_long", {
	header = "Train Cars Freight",
	title = "Wood Planks - L",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/woodplanks_long.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_metalbeams_small", {
	header = "Train Cars Freight",
	title = "Metal Beams - S",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/metalbeams_small.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_metalbeams_med", {
	header = "Train Cars Freight",
	title = "Metal Beams - M",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/metalbeams_med.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_metalbeams_long", {
	header = "Train Cars Freight",
	title = "Metal Beams - L",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/metalbeams_long.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_concretepipes_small", {
	header = "Train Cars Freight",
	title = "Concrete Pipes - S",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/concretepipes_small.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_concretepipes_med", {
	header = "Train Cars Freight",
	title = "Concrete Pipes - M",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/concretepipes_med.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_concretepipes_long", {
	header = "Train Cars Freight",
	title = "Concrete Pipes - L",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/concretepipes_long.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_container_small", {
	header = "Train Cars Freight",
	title = "Container - S",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/container_small.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_container_med", {
	header = "Train Cars Freight",
	title = "Container - M",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/container_med.mdl",
})

SLIGWOLF_ADDON:AddEntity("sligwolf_wagons_freight_container_long", {
	header = "Train Cars Freight",
	title = "Container - L",
	class = "sligwolf_wagons_freight",
	model = "models/sligwolf/wagons/freight/container_long.mdl",
})

SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/woodtrunks_small.mdl", headerFreight)
SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/woodtrunks_med.mdl", headerFreight)
SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/woodtrunks_long.mdl", headerFreight)
SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/woodplanks_small.mdl", headerFreight)
SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/woodplanks_med.mdl", headerFreight)
SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/woodplanks_long.mdl", headerFreight)
SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/metalbeams_small.mdl", headerFreight)
SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/metalbeams_med.mdl", headerFreight)
SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/metalbeams_long.mdl", headerFreight)
SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/concretepipes_small.mdl", headerFreight)
SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/concretepipes_med.mdl", headerFreight)
SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/concretepipes_long.mdl", headerFreight)

for id = 0, 2 do
	SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/container_small.mdl", {
		header = "Train Cars Freight",
		skin = id,
	})
end

for id = 0, 2 do
	SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/container_med.mdl", {
		header = "Train Cars Freight",
		skin = id,
	})
end

for id = 0, 2 do
	SLIGWOLF_ADDON:AddProp("models/sligwolf/wagons/freight/container_long.mdl", {
		header = "Train Cars Freight",
		skin = id,
	})
end

SLIGWOLF_ADDON:LuaInclude("spawnmenu_content/vehicles.lua")

return true


