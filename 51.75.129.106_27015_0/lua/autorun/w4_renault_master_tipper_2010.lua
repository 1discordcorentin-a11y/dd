-- oink.industries
-- lua source: lua/autorun/w4_renault_master_tipper_2010.lua
local V = {
	Name = "Renault Master Tipper 2010",
	Model = "models/w4nou/renault_master_2017_tipper.mdl",
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/w4nou/w4_renault_master_2017.txt"
	}
}
list.Set( "Vehicles", "w4_renault_master_tipper_2010", V )

hook.Add("PlayerSpawnedVehicle","w4_renault_master_tipper_2010", function( ply, vehicle )
    if vehicle:GetVehicleClass() == "w4_renault_master_tipper_2010" then
        vehicle:SetBodygroup(  4, 1  )
    end
end)
