-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/renault_trafic_par.lua
local V = {
	-- Required information
	Name = "Renault Trafic PAR",
	Model = "models/rytrak/renault_trafic_par.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",

	-- Optional information
	Author = "Rytrak",
	Information = "vroum vroum",

	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/renault_trafic_par.txt"
	}
}
list.Set( "Vehicles", "renault_trafic_par", V )

if !renault_trafic_AddProps_List then renault_trafic_AddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","renault_trafic_AddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/rytrak/renault_trafic_par.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/rytrak/renault_trafic_par_extra1.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")



        table.insert(renault_trafic_AddProps_List, {vehicle, prop1})
        // Ensure that things are removed
        vehicle:CallOnRemove( "RemoveProps", function( vehicle, prop1 )
            if IsValid(prop1) then
                prop1:Remove()
            end
        end, prop1 )
        prop1:CallOnRemove( "RemoveParent", function( prop1, vehicle )
            if IsValid(vehicle) then
            vehicle:Remove()
            end
        end, vehicle)
    end
end)

// Yes, freemmaann did code this 
hook.Add("Think", "renault_trafic_SyncChanges", function()
    if renault_trafic_AddProps_List and (!renault_trafic_SyncChanges_Timer or CurTime() >= renault_trafic_SyncChanges_Timer) then
        for k, v in pairs(renault_trafic_AddProps_List) do
            if IsValid(v[2]) then
                v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
                local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
                v[2]:SetBodyGroups(bgroupstring)
            else
                renault_trafic_AddProps_List[k] = nil
            end
        end
        renault_trafic_SyncChanges_Timer = CurTime()+0.5
    end
end)

if SERVER then
	local Balisage = 0
	hook.Add( "Think", "Trafic3Door", function()
		for _, ent in pairs(ents.FindByClass("prop_vehicle_jeep*")) do
			if ent:GetModel() == "models/rytrak/renault_trafic_par.mdl" then
				if IsValid(ent:GetDriver()) then
					if ent:GetDriver():KeyPressed(IN_SPEED) then 
						if Balisage != 1 then
                            Balisage = 1
                            local sequence = ent:LookupSequence("porte_lat_open")
                            ent:ResetSequence(sequence)
                            ent:SetPlaybackRate(0.2)
						else
                            Balisage = 0
                            local sequence2 = ent:LookupSequence("porte_lat_close")
                            ent:ResetSequence(sequence2)
                            ent:SetPlaybackRate(0.2)
						end
					end
				end
			end
		end
	end)
end
