-- oink.industries
-- lua source: lua/autorun/renault_clio1.lua
local V = {
	Name = "Renault Clio 1",
	Model = "models/rytrak/renault_clio1.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",
	Author = "Rytrak",
	Information = "vroum vroum",
	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/renault_clio1.txt"
	}
}
list.Set( "Vehicles", "renault_clio1", V )

if SERVER then
	local boot = 0
	local bonnet = 0
	hook.Add( "Think", "RClio", function()
		for _, ent in pairs(ents.FindByClass("prop_vehicle_jeep*")) do
			if ent:GetModel() == "models/rytrak/renault_clio1.mdl" then
				if IsValid(ent:GetDriver()) then
					if ent:GetDriver():KeyPressed(IN_SPEED) then 
						if boot != 1 then
                            boot = 1
                            local sequence = ent:LookupSequence("boot_open")
                            ent:ResetSequence(sequence)
                            ent:SetPlaybackRate(0.069)
						else
                            boot = 0
                            local sequence2 = ent:LookupSequence("boot_close")
                            ent:ResetSequence(sequence2)
                            ent:SetPlaybackRate(0.069)
						end
					end

					if ent:GetDriver():KeyPressed(IN_WALK) then 
						if bonnet != 1 then
                            bonnet = 1
                            local sequence = ent:LookupSequence("bonnet_open")
                            ent:ResetSequence(sequence)
                            ent:SetPlaybackRate(0.069)
						else
                            bonnet = 0
                            local sequence2 = ent:LookupSequence("bonnet_close")
                            ent:ResetSequence(sequence2)
                            ent:SetPlaybackRate(0.069)
						end
					end
				end
			end
		end
	end)
end
