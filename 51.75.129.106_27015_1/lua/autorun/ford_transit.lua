-- oink.industries
-- lua source: lua/autorun/ford_transit.lua
local V = {
	Name = "Ford Transit",
	Model = "models/rytrak/ford_transit.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",
	Author = "Rytrak",
	Information = "vroum vroum",
	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/ford_transit.txt"
	}
}
list.Set( "Vehicles", "ford_transit", V )

hook.Add("CanPlayerEnterVehicle","ford_transit_AddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/rytrak/ford_transit.mdl" then
		if vehicle:GetSkin() == 2 then
			vehicle:SetBodygroup(1, 1)
			vehicle:SetBodygroup(2, 1)
		elseif vehicle:GetSkin() == 3 then
			vehicle:SetBodygroup(1, 1)
			vehicle:SetBodygroup(2, 1)
		end
	end
end)

if SERVER then
	local door_lat = 0
	hook.Add( "Think", "FORDTRANSIT", function()
		for _, ent in pairs(ents.FindByClass("prop_vehicle_jeep*")) do
			if ent:GetModel() == "models/rytrak/ford_transit.mdl" then
				if IsValid(ent:GetDriver()) then
					if ent:GetDriver():KeyPressed(IN_SPEED) then 
						if door_lat != 1 then
                            door_lat = 1
                            local sequence = ent:LookupSequence("doorlat_open")
                            ent:ResetSequence(sequence)
                            ent:SetPlaybackRate(0.099)
						else
                            door_lat = 0
                            local sequence2 = ent:LookupSequence("doorlat_close")
                            ent:ResetSequence(sequence2)
                            ent:SetPlaybackRate(0.099)
						end
					end
				end
			end
		end
	end)
end
