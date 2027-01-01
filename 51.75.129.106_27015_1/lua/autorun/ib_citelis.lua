-- oink.industries
-- lua source: lua/autorun/ib_citelis.lua
local V = {
	Name = "Irisbus Citelis 3 portes",
	Model = "models/rytrak/ib_citelis.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",
	Author = "Rytrak",
	Information = "vroum vroum",
	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/ib_citelis.txt"
	}
}
list.Set( "Vehicles", "ib_citelis", V )

if SERVER then
	local door = 0
	hook.Add( "Think", "rytrak:ibcitelis", function()
		for _, ent in pairs(ents.FindByClass("prop_vehicle_jeep*")) do
			if ent:GetModel() == "models/rytrak/ib_citelis.mdl" then
				if IsValid(ent:GetDriver()) then
					if ent:GetDriver():KeyPressed(IN_SPEED) then 
						if door != 1 then
							door = 1
							local sequence = ent:LookupSequence("door_open")
							ent:ResetSequence(sequence)
							ent:SetPlaybackRate(0.88)
							ent:EmitSound( "vehicles/rytrak/ib_citelis/dooro.wav", 75, 100, 1, CHAN_AUTO )
						else
							door = 0
							local sequence2 = ent:LookupSequence("door_close")
							ent:ResetSequence(sequence2)
							ent:SetPlaybackRate(0.55)
							ent:EmitSound( "vehicles/rytrak/ib_citelis/doorf.wav", 75, 100, 1, CHAN_AUTO )
						end
					end

				end
			end
		end
	end)
end
