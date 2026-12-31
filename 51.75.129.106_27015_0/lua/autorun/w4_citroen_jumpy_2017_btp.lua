-- oink.industries
-- lua source: lua/autorun/w4_citroen_jumpy_2017_btp.lua
local V = {
	Name = "Citroen Jumpy 2017 - Travaux",
	Model = "models/w4nou/citroen_jumpy_2017.mdl",
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/w4nou/citroen_jumpy_2017.txt"
	}
}
list.Set( "Vehicles", "w4_citroen_jumpy_2017_btp", V )

hook.Add("PlayerSpawnedVehicle","w4_citroen_jumpy_2017_btp", function( ply, vehicle )
    if vehicle:GetVehicleClass() == "w4_citroen_jumpy_2017_btp" then
        vehicle:SetSkin( 1 )
        vehicle:SetBodygroup(  5, 1  )
    end
end)

-- 	{ 0, 0 }, -- car
-- 	{ 1, 0 }, -- car
-- 	{ 2, 0 }, -- car
-- 	{ 3, 0 }, -- car
-- 	{ 4, 0 }, -- antenna
-- 	{ 5, 1 }, -- roof_galerie
-- 	{ 6, 0 }, -- license_plate
-- 	{ 7, 0 }, -- clamped1
-- 	{ 8, 0 }, -- clamped2
-- 	{ 9, 0 }, -- clamped3
-- 	{ 10, 0 }, -- clamped4
-- 	{ 11, 0 }, -- clamped5
-- 	{ 12, 0 }, -- clamped6
-- 	{ 13, 0 }, -- clamped7
-- 	{ 14, 0 }, -- clamped8
-- 	{ 15, 0 }, -- clamped9

