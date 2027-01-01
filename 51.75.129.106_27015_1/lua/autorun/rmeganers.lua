-- oink.industries
-- lua source: lua/autorun/rmeganers.lua
local V = {
	-- Required information
	Name = "Renault Megane 4 RS",
	Model = "models/rytrak/rmeganers.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",

	-- Optional information
	Author = "Rytrak",
	Information = "vroum vroum",

	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/rmeganers.txt"
	}
}
list.Set( "Vehicles", "rmeganers", V )


if !renault_megane_4rs_AddProps_List then renault_megane_4rs_AddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","renault_megane_4rs_AddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/rytrak/rmeganers.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/rytrak/renault_megane_4rs_part1.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")

    	

        table.insert(renault_megane_4rs_AddProps_List, {vehicle, prop1})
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
hook.Add("Think", "renault_megane_4rs_SyncChanges", function()
    if renault_megane_4rs_AddProps_List and (!renault_megane_4rs_SyncChanges_Timer or CurTime() >= renault_megane_4rs_SyncChanges_Timer) then
        for k, v in pairs(renault_megane_4rs_AddProps_List) do
            if IsValid(v[2]) then
                v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
                local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
                v[2]:SetBodyGroups(bgroupstring)
            else
                renault_megane_4rs_AddProps_List[k] = nil
            end
        end
        renault_megane_4rs_SyncChanges_Timer = CurTime()+0.5
    end
end)
