-- oink.industries
-- lua source: addons/advanced-car-dealer/lua/advancedcardealer/tools/vehiclemanagement.lua
local TOOL = {}

local CFG = AdvCarDealer.GetConfig
local font = KVS.GetFont
local config = KVS.GetConfig

TOOL.Name = "VEHICLE MANAGEMENT"

-- SHARED
function TOOL:OnLeftClick( tEntities )
	if SERVER then return end
	AdvCarDealer.AdminVehiclesMenu( self )
end

function TOOL:OnNetReceived( sName, tData )
	if CLIENT then return end

	if sName == "RemoveBrand" then
		local sBrand = tData.sBrandName

		CFG().Vehicles = CFG().Vehicles or {}
		CFG().Vehicles[ sBrand ] = nil
	elseif sName == "RemoveVehicle" then 
		local sBrand = tData.sBrandName
		local sClass = tData.sClass

		CFG().Vehicles = CFG().Vehicles or {}
		CFG().Vehicles[ sBrand ] = CFG().Vehicles[ sBrand ] or {}
		CFG().Vehicles[ sBrand ][ sClass ] = nil
	elseif sName == "CreateBrand" then
		local sBrand = tData.sBrandName
		local sOldBrand = tData.sOldBrand

		CFG().Vehicles = CFG().Vehicles or {}
		CFG().Vehicles[ sBrand ] = CFG().Vehicles[ sBrand ] or {}

		if sOldBrand and CFG().Vehicles[ sOldBrand ] then
			CFG().Vehicles[ sBrand ] = CFG().Vehicles[ sOldBrand ]
			CFG().Vehicles[ sOldBrand ] = nil
		end 
	elseif sName == "EditVehicle" then 
		local sBrand = tData.sBrandName
		local sClass = tData.sClass
		local tInfos = tData.tInfos

		if not sBrand or not sClass or not tInfos then return end

		CFG().Vehicles = CFG().Vehicles or {}
		CFG().Vehicles[ sBrand ] = CFG().Vehicles[ sBrand ] or {}

		CFG().Vehicles[ sBrand ][ sClass ] = tInfos or {}
	end

	AdvCarDealer:SaveConfiguration()
end
return TOOL
