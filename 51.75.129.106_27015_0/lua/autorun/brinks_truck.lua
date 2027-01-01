-- oink.industries
-- lua source: lua/autorun/brinks_truck.lua
local V = {
	Name = "Brink's truck", 
	Class = "prop_vehicle_jeep",
	Category = "Guillaume's Cars",
	Author = "Guillaume",
	Information = "Brink's truck",
	Model = "models/tdmcars/courier_truck.mdl",			
	KeyValues = {
		vehiclescript	=	"scripts/vehicles/tdmcars/courier_truck.txt"
	}
}

list.Set("Vehicles", "brinks_truck", V)

if SERVER then
    hook.Add("OnEntityCreated","brinks_truck",function(veh)
        timer.Simple(0.,function()
            if IsValid(veh) and veh.VehicleTable then
                if veh.VehicleTable.Name == V.Name and veh.VehicleTable.Model == V.Model then
					veh:SetSkin(3)
                end
            end
        end)
    end)
end
