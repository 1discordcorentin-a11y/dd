-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sh/zrush_tableregi.lua
zrush = zrush || {}
zrush.f = zrush.f || {}

zrush.AbilityModules = {}
local mId = 0
// This function generates our module data
function zrush.f.CreateAbilityModule(Name,Type,BoostAmount,Desc,Price,AllowedRank,color)
    local machines = {}
    if(Type == "SpeedBoost")then
        machines = {"Drill","Burner","Pump","Refinery"}
    elseif(Type == "ProductionBoost")then
        machines = {"Burner","Pump","Refinery"}
    elseif(Type == "AntiJamBoost")then
        machines = {"Drill","Pump"}
    elseif(Type == "CoolingBoost")then
        machines = {"Burner","Refinery"}
    elseif(Type == "RefineBoost")then
        machines = {"Refinery"}
    elseif(Type == "ExtraPipes")then
        machines = {"Drill"}
    end

	local atable = {
		id  = mId,
        Name = Name,
        Type = Type,
        BoostAmount = BoostAmount,
        Desc = Desc,
        Price = Price,
        AllowedRank = AllowedRank,
        AllowedMachines = machines,
        ModuleColor = color,
    }
	table.insert(zrush.AbilityModules,atable)
    mId = mId + 1
end


zrush.Holes = {}
local osID = 1
// This function generates our Oil Sources
function zrush.f.CreateOilSource(Chance,Depth,Burnchance,gasmin,gasmax,oilmin,oilmax,chaoseventchance)
	local atable = {
        id = osID,
		chance  = Chance,
        depth = Depth,
        burnchance = Burnchance,
        OilAmount = math.Round(math.random(oilmin,oilmax)),
        GasAmount = math.Round(math.random(gasmin,gasmax)),
        ChaosEventChance = chaoseventchance,
    }
	table.insert(zrush.Holes,atable)
    osID = osID + 1
end


zrush.Fuel = {}
local fID = 1
// This function generates our Fuel Types
function zrush.f.CreateFuelTypes(Name,Color,VCmodfuel,RefineOutput,BasePrice)
	local atable = {
        id = fID,
		name  = Name,
        color = Color,
        vcmodfuel = VCmodfuel,
        refineoutput = RefineOutput,
        price = BasePrice,
    }
	table.insert(zrush.Fuel,atable)
    fID = fID + 1
end


zrush.MachineShop = {}
local maID = 1
// This function generates our MachineShop items
function zrush.f.CreateMachineShopItem(Name,Price,Class,aModel,MachineID)
	local atable = {
        id = maID,
        name = Name,
        class = Class,
        Model = aModel,
        price = Price,
        machineID = MachineID,
    }
	table.insert(zrush.MachineShop,atable)
    maID = maID + 1
end

