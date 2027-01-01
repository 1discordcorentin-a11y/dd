-- oink.industries
-- lua source: lua/autorun/w4_renault_master_l2h2_2017.lua
local V = {
	Name = "Renault Master 2017",
	Model = "models/w4nou/renault_master_2017.mdl",
	Class = "prop_vehicle_jeep",
	Category = "W4nou",
	Author = "W4nou",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/w4nou/w4_renault_master_2017.txt"
	}
}
list.Set( "Vehicles", "w4_renault_master_2017", V )

hook.Add("PlayerSpawnedVehicle","w4_master_2017_button_pos_para", function( ply, vehicle )
    if vehicle:GetModel() == "models/w4nou/renault_master_2017.mdl" then
		vehicle:SetPoseParameter( "vehicle_bl_door", 0 )
		vehicle:SetPoseParameter( "vehicle_br_door", 0 )
		vehicle:SetPoseParameter( "vehicle_s_door", 0 )

    	vehicle.Bl_door_Button=ents.Create("master_button")vehicle.Bl_door_Button:SetPos(vehicle:GetPos()+vehicle:GetUp()*42+vehicle:GetForward()*-120+vehicle:GetRight()*-8)
		vehicle.Bl_door_Button:SetVehicle(vehicle)
		vehicle.Bl_door_Button:SetAngles(vehicle:GetAngles()+Angle(0,90,0))
		vehicle.Bl_door_Button:Spawn()
		vehicle.Bl_door_Button:SetPart("vehicle_bl_door")

    	vehicle.Br_door_Button=ents.Create("master_button")vehicle.Br_door_Button:SetPos(vehicle:GetPos()+vehicle:GetUp()*42+vehicle:GetForward()*-120+vehicle:GetRight()*8)
		vehicle.Br_door_Button:SetVehicle(vehicle)
		vehicle.Br_door_Button:SetAngles(vehicle:GetAngles()+Angle(0,90,0))
		vehicle.Br_door_Button:Spawn()
		vehicle.Br_door_Button:SetPart("vehicle_br_door")
		
    	vehicle.Bs_door_Button=ents.Create("master_button")vehicle.Bs_door_Button:SetPos(vehicle:GetPos()+vehicle:GetUp()*45+vehicle:GetForward()*2+vehicle:GetRight()*39)
		vehicle.Bs_door_Button:SetVehicle(vehicle)
		vehicle.Bs_door_Button:SetAngles(vehicle:GetAngles()+Angle(0,90,0))
		vehicle.Bs_door_Button:Spawn()
		vehicle.Bs_door_Button:SetPart("vehicle_s_door")
	end	
end)

hook.Add( "PhysgunPickup", "w4_disable_phys_gun_button_master_button", function( ply, ent )
    if ent:GetClass() == "master_button" then
        return false
    end
end )
