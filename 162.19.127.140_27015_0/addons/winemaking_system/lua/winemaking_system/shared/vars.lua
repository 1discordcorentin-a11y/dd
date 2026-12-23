-- oink.industries
-- lua source: addons/winemaking_system/lua/winemaking_system/shared/vars.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

--[[

	DON'T TOUCH ANYTHING IN THIS FILE!!!!!
	Go in config.lua if you need to edit the configuration of the script!

]]--
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

local tCfgEntries = {}
local tFormatEntry = {}

local function errorColor( sText, sText2, sFile )
	if SERVER then
		MsgC( Color( 0, 255, 0 ), "[Winemaking System] ", color_white, "'" .. ( sFile or "config.lua" ) .. "' issue :: " .. ( sText or "" ), Color( 0, 255, 0 ), ( sText2 or "" ) .. "\n" )
	end
end

-- Cfg keybinds
local tDefaultKeyBinds = {
	[ "Pickup" ] = KEY_E,
	[ "Inventory" ] = KEY_B
}

-- Cfg entries
tCfgEntries[ "Language" ] = { type = "string", default = "en" }
tCfgEntries[ "LoseBucketOnDeath" ] = { type = "bool", default = true }
tCfgEntries[ "LoseBucketOnTeamChange" ] = { type = "bool", default = true }
tCfgEntries[ "LoseBarrelOnTransfer" ] = { type = "bool", default = false }

tCfgEntries[ "EnableClientGibs" ] = { type = "bool", default = true }
tCfgEntries[ "ClientGibsTime" ] = { type = "number", default = 30, min = 1, max = 600 }

tCfgEntries[ "NPCModel" ] = { type = "string", default = "models/mossman.mdl" }
tCfgEntries[ "EnableNPCShop" ] = { type = "bool", default = true }
tCfgEntries[ "AllowItemResale" ] = { type = "bool", default = true }
tCfgEntries[ "ItemResalePercentage" ] = { type = "number", default = .5, min = 0, max = 1 }
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714

tCfgEntries[ "AddedXP" ] = { type = "number", default = .05, min = 0 }
tCfgEntries[ "AbsoluteXP" ] = { type = "bool", default = false }

tCfgEntries[ "MaxBucketWeight" ] = { type = "number", default = 10000, min = 0 }
tCfgEntries[ "MaxPressWeight" ] = { type = "number", default = 10000, min = 0 }
tCfgEntries[ "MaxBarrelWeight" ] = { type = "number", default = 30000, min = 0 }
tCfgEntries[ "MaxTankWeight" ] = { type = "number", default = 50000, min = 0 }
tCfgEntries[ "BottleWeight" ] = { type = "number", default = 750, min = 0 }

tCfgEntries[ "PressProcessSpeed" ] = { type = "number", default = 64, min = 1 }
tCfgEntries[ "TankProcessSpeed" ] = { type = "number", default = 128, min = 1 }
tCfgEntries[ "TankPurgeSpeed" ] = { type = "number", default = 16, min = 1 }
tCfgEntries[ "HarvestTime" ] = { type = "number", default = 1.5, min = .5, max = 120 }
tCfgEntries[ "BottlePouringTime" ] = { type = "number", default = 5, min = 1, max = 300 }
tCfgEntries[ "FermentationTime" ] = { type = "number", default = 30, min = 2 }

tCfgEntries[ "HealthPress" ] = { type = "number", default = 500, min = 0, max = 65535 }
tCfgEntries[ "HealthTank" ] = { type = "number", default = 800, min = 0, max = 65535 }
tCfgEntries[ "HealthBarrel" ] = { type = "number", default = 500, min = 0, max = 65535 }
tCfgEntries[ "HealthBucket" ] = { type = "number", default = 150, min = 0, max = 65535 }
tCfgEntries[ "HealthBottle" ] = { type = "number", default = 25, min = 0, max = 65535 }
tCfgEntries[ "HealthCrate" ] = { type = "number", default = 1000, min = 0, max = 65535 }
tCfgEntries[ "HealthContainer" ] = { type = "number", default = 250, min = 0, max = 65535 }

tCfgEntries[ "DrinkableWine" ] = { type = "bool", default = true }
tCfgEntries[ "WineDrinkSteps" ] = { tyype = "number", default = 4, min = 1, max = 24 }
tCfgEntries[ "AlcoholDecreaseTime" ] = { type = "number", default = 10, min = 1, max = 300 }
tCfgEntries[ "DestroyEmptyBottle" ] = { type = "bool", default = true }
tCfgEntries[ "HungerPerBottle" ] = { type = "number", default = 5, min = 0, max = 100 }
tCfgEntries[ "ThirstPerBottle" ] = { type = "number", default = 20, min = 0, max = 100 }

tCfgEntries[ "DrunkVFX" ] = { type = "bool", default = true }
tCfgEntries[ "DrunkSFX" ] = { type = "bool", default = true }
tCfgEntries[ "DrunkCam" ] = { type = "bool", default = true }

-- Items entity classes and models
local tEntsModels = {
	[ 1 ] = { entity = "wms_bucket", model = "models/sterling/wms_bucket_container.mdl", defaultName = "Bucket" },
	[ 2 ] = { entity = "wms_bottle", model = "models/sterling/wms_winebottle_01.mdl", defaultName = "Bottle" },
	[ 3 ] = { entity = "wms_container", model = "models/sterling/wms_winebottle_container.mdl", defaultName = "Container" },
	[ 4 ] = { entity = "wms_press", model = "models/sterling/wms_winepress.mdl", defaultName = "Press" },
	[ 5 ] = { entity = "wms_tank", model = "models/sterling/wms_fermentation_tank.mdl", defaultName = "Tank" },
	[ 6 ] = { entity = "wms_barrel", model = "models/sterling/wms_winebarrel.mdl", defaultName = "Barrel" }
}

--[[

	Type formatting methods

]]--

tFormatEntry[ "bool" ] = function( xVal, bDefault )
	if ( xVal == nil ) then
		return tobool( bDefault )
	end
	return tobool( xVal )
end

tFormatEntry[ "string" ] = function( xVal, sDefault )
	if xVal then
		return tostring( xVal )
	end
	return ( tostring( sDefault ) or "" )
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

tFormatEntry[ "number" ] = function( xVal, iDefault, iMin, iMax )
	local xVal = tonumber( xVal or ( iDefault and iDefault or 0 ) )
	if iMin then
		if iMax then
			return math.Clamp( xVal, iMin, iMax )
		end
		return math.max( xVal, iMin )
	end

	if iMax then
		return math.min( xVal, iMax )
	end

	return xVal
end

--[[

	CFG entries

]]--

for sKey, tData in pairs( tCfgEntries ) do
	local sType = tData.type
	if not tFormatEntry[ sType ] then
		continue
	end

	if not Winemaking.Cfg[ sKey ] then
        local xTest = "__INVALID__"
		if ( sType == "string" ) then
			xTest = tFormatEntry[ "string" ]( nil, tData.default )
		elseif ( sType == "bool" ) then
			if ( Winemaking.Cfg[ sKey ] ~= nil ) and isbool( Winemaking.Cfg[ sKey ] ~= nil ) then
				continue
			end
			xTest = tFormatEntry[ "bool" ]( nil, tData.default )
		elseif ( sType == "number" ) then
			xTest = tFormatEntry[ "number" ]( nil, tData.min, tData.max )
		end

        if ( Winemaking.Cfg[ sKey ] ~= xTest ) then
            Winemaking.Cfg[ sKey ] = xTest
            errorColor( "Missing entry (Winemaking.Cfg." .. sKey .. "), set to default " .. sType, " [" .. tostring( xTest ) .. "]" )
        end

		continue
	end

	local xVal = Winemaking.Cfg[ sKey ]
    local xTest = false

	if ( sType == "string" ) then
		xTest = tFormatEntry[ "string" ]( xVal, tData.default )
	elseif ( sType == "bool" ) then
		if ( Winemaking.Cfg[ sKey ] ~= nil ) and isbool( Winemaking.Cfg[ sKey ] ~= nil ) then
			continue
		end
		xTest = tFormatEntry[ "bool" ]( xVal, tData.default )
	elseif ( sType == "number" ) then
		xTest = tFormatEntry[ "number" ]( xVal, tData.default, tData.min, tData.max )
	end

    if ( Winemaking.Cfg[ sKey ] ~= xTest ) then
        Winemaking.Cfg[ sKey ] = xTest
		errorColor( "Incorrect value (Winemaking.Cfg." .. sKey .. "), replaced by formatted " .. sType, " [" .. tostring( xTest ) .. "]" )
	end
end

--[[

	CFG keybinds

]]--

if not Winemaking.Cfg.Keys then
	Winemaking.Cfg.Keys = {}
end

for sKey, iDefault in pairs( tDefaultKeyBinds ) do
	if not Winemaking.Cfg.Keys[ sKey ] then
		Winemaking.Cfg.Keys[ sKey ] = iDefault
		errorColor( "The bind \"" .. sKey .. "\" is missing (Winemaking.Cfg.Keys), set to default key enum ", "[" .. tDefaultKeyBinds[ sKey ] .. "]" )
	end
end

for sKey, iKey in pairs( Winemaking.Cfg.Keys ) do
	if not tDefaultKeyBinds[ sKey ] then
		continue
	end

	if ( type( iKey ) ~= "number" ) or ( iKey < 0 ) or ( iKey > 107 ) then
		Winemaking.Cfg.Keys[ sKey ] = tDefaultKeyBinds[ sKey ]
		errorColor( "The bind \"" .. sKey .. "\" is invalid (Winemaking.Cfg.Keys), set to default key enum ", "[" .. tDefaultKeyBinds[ sKey ] .. "]" )
	end
end

--[[

	Other CFG tables

]]--

-- Donator rewards
if not Winemaking.Cfg.DonatorRewards or ( type( Winemaking.Cfg.DonatorRewards ) ~= "table" ) then
	Winemaking.Cfg.DonatorRewards = {}
else
	for sGroup, fReward in pairs( Winemaking.Cfg.DonatorRewards ) do
		if ( type( fReward ) ~= "number" ) or ( fReward <= 0 ) then
			Winemaking.Cfg.DonatorRewards[ sGroup ] = nil
			errorColor( "Invalid reward for usergroup \"" .. sGroup .. "\" (Winemaking.Cfg.DonatorRewards), set to default value ", "[nil]" )
			continue
		end

		local xTest = tFormatEntry[ "number" ]( fReward, nil, 0 )
		if ( Winemaking.Cfg.DonatorRewards[ sGroup ] ~= xTest ) then
			Winemaking.Cfg.DonatorRewards[ sGroup ] = xTest
			errorColor( "Invalid value for usergroup \"" .. sGroup .. "\" (Winemaking.Cfg.DonatorRewards), set to valid value ", "[" .. xTest .. "]" )
		end
	end
end

-- Donator rewards
if not Winemaking.Cfg.AdminRanks or ( type( Winemaking.Cfg.AdminRanks ) ~= "table" ) then
	Winemaking.Cfg.AdminRanks = {}
else
	for sRank, bAdmin in pairs( Winemaking.Cfg.AdminRanks ) do
		local bTest = tFormatEntry[ "bool" ]( bAdmin, true )
		if ( Winemaking.Cfg.AdminRanks[ sRank ] ~= bTest ) then
			Winemaking.Cfg.AdminRanks[ sRank ] = bTest
			errorColor( "Invalid value for \"" .. sRank .. "\" (Winemaking.Cfg.AdminRanks), set to valid bool ", "[" .. bTest .. "]" )
		end
	end
end

-- Worker teams
if not Winemaking.Cfg.AllowedTeams or ( type( Winemaking.Cfg.AllowedTeams ) ~= "table" ) then
	Winemaking.Cfg.AllowedTeams = {}
else
	for sTeam, bAllowed in pairs( Winemaking.Cfg.AllowedTeams ) do
		local bTest = tFormatEntry[ "bool" ]( bAllowed, true )
		if ( Winemaking.Cfg.AllowedTeams[ sTeam ] ~= bTest ) then
			Winemaking.Cfg.AllowedTeams[ sTeam ] = bTest
			errorColor( "Invalid value for \"" .. sTeam .. "\" (Winemaking.Cfg.AllowedTeams), set to valid bool ", "[" .. bTest .. "]" )
		end
	end
end

-- Specific bones
if not Winemaking.Cfg.ModelBoneAttach or ( type( Winemaking.Cfg.ModelBoneAttach ) ~= "table" ) then
	Winemaking.Cfg.ModelBoneAttach = {}
else
	for sModel, iBone in pairs( Winemaking.Cfg.ModelBoneAttach ) do
		local iTest = tFormatEntry[ "number" ]( iBone, nil, 0 )
		if ( Winemaking.Cfg.ModelBoneAttach[ sModel ] ~= iTest ) then
			Winemaking.Cfg.ModelBoneAttach[ sModel ] = iTest
			errorColor( "Invalid value for \"" .. sModel .. "\" (Winemaking.Cfg.ModelBoneAttach), set to valid number ", "[" .. iTest .. "]" )
		end
	end
end

--[[

	Wine formatting

]]--

if not Winemaking.WineVariety or table.IsEmpty( Winemaking.WineVariety ) then
	Winemaking.WineVariety[ 1 ] = {
		[ "name" ] = "Red Wine",
		[ "sellPrice" ] = 24,
		[ "alcoholVol" ] = 18
	}
else
	for iWine, tData in pairs( Winemaking.WineVariety ) do
		if not istable( tData ) then
			Winemaking.WineVariety[ iWine ] = nil
			continue
		end

		if not tData.name or ( type( tData.name ) ~= "string" ) then
			tData.name = "Unnamed Wine"
			errorColor( "Invalid wine name for ID \"[" .. iWine .. "]\" (Winemaking.WineVariety), set to default name ", "[" .. tData.name .. "]", "types.lua" )
		end

		-- Sell price (default: 20)
		local iSellPrice = tData.sellPrice
		if not iSellPrice or not isnumber( iSellPrice ) then
			iSellPrice = 20
			errorColor( "Invalid wine price on wine \"" .. tData.name .. "\" (Winemaking.WineVariety), set to default number ", "[" .. iSellPrice .. "]", "types.lua" )
		end

		tData.sellPrice = tFormatEntry[ "number" ]( iSellPrice, 20, 0 )

		-- Alcohol volume (default: 15)
		local iAlcoholVol = tData.alcoholVol
		if not iAlcoholVol or not isnumber( iAlcoholVol ) then
			iAlcoholVol = 15
			errorColor( "Invalid alcohol volume on wine \"" .. tData.name .. "\" (Winemaking.WineVariety), set to default number ", "[" .. iAlcoholVol .. "]", "types.lua" )
		end

		tData.alcoholVol = tFormatEntry[ "number" ]( iAlcoholVol, 15, 0, 100 )
	end
end

-- Making  sure that at least 1 grape type exists
if not Winemaking.GrapeVariety or table.IsEmpty( Winemaking.GrapeVariety ) then
	Winemaking.GrapeVariety[ 1 ] = {
    	name = "Merlot",
    	wineVariety = 1,
    	color = Color( 108, 54, 87 ),
    	growTime = { 10, 25 },
    	lifeTime = { 30, 45 },
    	restTime = { 5, 10 },
	    fruitAmount = { 1, 8 },
    	weight = 350
	}
end

--[[

	Items

]]--

if not Winemaking.Item then
	Winemaking.Item = {}
end

for k, tDefault in ipairs( tEntsModels ) do
	if not Winemaking.Item[ k ] or not istable( Winemaking.Item[ k ] ) then
		Winemaking.Item[ k ] = {
			name = tDefault.defaultName,
			price = 0,
			entity = tDefault.entity,
			model = tDefault.model
		}
		continue
	end

	Winemaking.Item[ k ].entity = tDefault.entity
	Winemaking.Item[ k ].model = tDefault.model

	if not Winemaking.Item[ k ].name or not isstring( Winemaking.Item[ k ].name ) then
		Winemaking.Item[ k ].name = ( tDefault.defaultName or ( "Item #" .. i ) )
		errorColor( "Invalid name for item [" .. i .. "] (Winemaking.Item), set to default string ", "[" .. Winemaking.Item[ k ].name .. "]", "types.lua" )
	end

	local iLimit = math.max( ( Winemaking.Item[ k ].limit or 1 ), 1 )
	if not Winemaking.Item[ k ].limit or ( Winemaking.Item[ k ].limit ~= iLimit ) then
		Winemaking.Item[ k ].limit = iLimit
		errorColor( "Invalid limit for item \"" .. Winemaking.Item[ k ].name .. "\" [" .. i .. "] (Winemaking.Item), set to default number ", "[" .. iLimit .. "]", "types.lua" )
	end

	local iPrice = math.max( ( Winemaking.Item[ k ].price or 0 ), 0 )
	if not Winemaking.Item[ k ].price or ( Winemaking.Item[ k ].price ~= iPrice ) then
		Winemaking.Item[ k ].price = iPrice
		errorColor( "Invalid price for item \"" .. Winemaking.Item[ k ].name .. "\" [" .. i .. "] (Winemaking.Item), set to default number ", "[" .. iPrice .. "]", "types.lua" )
	end
end

-- Free cache, we'll not need this anymore
errorColor = nil
tCfgEntries = nil
tFormatEntry = nil
tEntsModels = nil
tDefaultKeyBinds = nil

-- Making sure we only use numerical indexes for WMS types
--Winemaking.Item = table.ClearKeys( Winemaking.Item )
Winemaking.WineVariety = table.ClearKeys( Winemaking.WineVariety )
Winemaking.GrapeVariety = table.ClearKeys( Winemaking.GrapeVariety )

--[[
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- cedc4d8887b5147096f8189d74b79fb0672d6c8ce5628764397255a7539d3d6e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b0b12489469dca124bc1197e27034d982fdcbc8d025cc0c7fc27a23e81935ec

	DON'T TOUCH ANYTHING IN THIS FILE!!!!!
	Go in config.lua if you need to edit the configuration of the script!

]]--

