-- oink.industries
-- lua source: lua/autorun/w4_citroen_berlingo_2011.lua
local V = {
	Name = "Citroen Berlingo 2011",
	Model = "models/w4nou/citroen_berlingo_2011.mdl",
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/w4nou/w4_citroen_berlingo_2011.txt"
	}
}
list.Set( "Vehicles", "w4_citroen_berlingo_2011", V )

hook.Add("PlayerSpawnedVehicle","w4_citroen_berlingo_2011_button_pos_para", function( ply, vehicle )
    if vehicle:GetModel() == "models/w4nou/citroen_berlingo_2011.mdl" then
		vehicle:SetPoseParameter( "vehicle_trunk", 0 )

    	vehicle.Trunk_Button=ents.Create("berlingo_button")vehicle.Trunk_Button:SetPos(vehicle:GetPos()+vehicle:GetUp()*25+vehicle:GetForward()*-80+vehicle:GetRight()*-17.5)
		vehicle.Trunk_Button:SetVehicle(vehicle)
		vehicle.Trunk_Button:SetAngles(vehicle:GetAngles()+Angle(0,90,0))
		vehicle.Trunk_Button:Spawn()
		vehicle.Trunk_Button:SetPart("vehicle_trunk")

	end	
end)

hook.Add( "PhysgunPickup", "w4_disable_phys_gun_button_berlingo", function( ply, ent )
    if ent:GetClass() == "berlingo_button" then
        return false
    end
end )
