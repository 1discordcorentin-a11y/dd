-- oink.industries
-- lua source: lua/autorun/w4_citroen_jumpy_2017_skin.lua
local V = {
	Name = "Citroen Jumpy 2017 - Gendarmerie Cynophile",
	Model = "models/w4nou/citroen_jumpy_2017.mdl",
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/w4nou/citroen_jumpy_2017.txt"
	}
}
list.Set( "Vehicles", "w4_citroen_jumpy_2017_gn_cyno", V )

hook.Add("PlayerSpawnedVehicle","w4_citroen_jumpy_2017_gn_cyno", function( ply, vehicle )
    if vehicle:GetVehicleClass() == "w4_citroen_jumpy_2017_gn_cyno" then
        vehicle:SetSkin( 5 )
    end
end)

local V = {
	Name = "Citroen Jumpy 2017 - JCB",
	Model = "models/w4nou/citroen_jumpy_2017.mdl",
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/w4nou/citroen_jumpy_2017.txt"
	}
}
list.Set( "Vehicles", "w4_citroen_jumpy_2017_jcb", V )

hook.Add("PlayerSpawnedVehicle","w4_citroen_jumpy_2017_jcb", function( ply, vehicle )
    if vehicle:GetVehicleClass() == "w4_citroen_jumpy_2017_jcb" then
        vehicle:SetSkin( 6 )
        vehicle:SetBodygroup(  5, 1  )
    end
end)

local V = {
	Name = "Citroen Jumpy 2017 - JC Decaux",
	Model = "models/w4nou/citroen_jumpy_2017.mdl",
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/w4nou/citroen_jumpy_2017.txt"
	}
}
list.Set( "Vehicles", "w4_citroen_jumpy_2017_jc_decaux", V )

hook.Add("PlayerSpawnedVehicle","w4_citroen_jumpy_2017_jc_decaux", function( ply, vehicle )
    if vehicle:GetVehicleClass() == "w4_citroen_jumpy_2017_jc_decaux" then
        vehicle:SetSkin( 7 )
        vehicle:SetBodygroup(  1, 1  )
		vehicle:SetSubMaterial( 7 , "models/w4nou/citroen_jumpy_2017/skin7")
    end
end)

local V = {
	Name = "Citroen Jumpy 2017 - La Poste",
	Model = "models/w4nou/citroen_jumpy_2017.mdl",
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/w4nou/citroen_jumpy_2017.txt"
	}
}
list.Set( "Vehicles", "w4_citroen_jumpy_2017_poste", V )

hook.Add("PlayerSpawnedVehicle","w4_citroen_jumpy_2017_poste", function( ply, vehicle )
    if vehicle:GetVehicleClass() == "w4_citroen_jumpy_2017_poste" then
        vehicle:SetSkin( 8 )
    end
end)

local V = {
	Name = "Citroen Jumpy 2017 - Mobalpa",
	Model = "models/w4nou/citroen_jumpy_2017.mdl",
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/w4nou/citroen_jumpy_2017.txt"
	}
}
list.Set( "Vehicles", "w4_citroen_jumpy_2017_mobalpa", V )

hook.Add("PlayerSpawnedVehicle","w4_citroen_jumpy_2017_mobalpa", function( ply, vehicle )
    if vehicle:GetVehicleClass() == "w4_citroen_jumpy_2017_mobalpa" then
        vehicle:SetSkin( 9 )
    end
end)
