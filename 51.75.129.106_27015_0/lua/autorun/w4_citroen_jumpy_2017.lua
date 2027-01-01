-- oink.industries
-- lua source: lua/autorun/w4_citroen_jumpy_2017.lua
local V = {
	Name = "Citroen Jumpy 2017",
	Model = "models/w4nou/citroen_jumpy_2017.mdl",
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/w4nou/citroen_jumpy_2017.txt"
	}
}
list.Set( "Vehicles", "w4_citroen_jumpy_2017", V )

hook.Add("PlayerSpawnedVehicle","w4_citroen_jumpy_2017", function( ply, vehicle )
    if vehicle:GetVehicleClass() == "w4_citroen_jumpy_2017" then
		vehicle:SetSubMaterial( 7 , "models/w4nou/shared_texture/skin")
    end
end)
