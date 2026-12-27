-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/autorun/marnal_retired_vehicles.lua
if SERVER then AddCSLuaFile() end

local retired = {
    marnal_mrp_sw_cram = true,
    marnal_mrp_sw_m983 = true,
}

hook.Add("PreRegisterSENT", "MarnalRetiredVehicles", function(_, class)
    if retired[class] then return false end
end)

