-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/rytrak_pse_rib.lua
local V = {
	-- Required information
	Name = "Renault Midlum PSE",
	Model = "models/rytrak/rytrak_pse_rib.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",

	-- Optional information
	Author = "Rytrak",
	Information = "vroum vroum",

	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/rytrak_pse_rib.txt"
	}
}
list.Set( "Vehicles", "rytrak_pse_rib_rib", V )

if !rytrak_pse_rib_AddProps_List then rytrak_pse_rib_AddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","rytrak_pse_rib_AddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/rytrak/rytrak_pse_rib.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/rytrak/rytrak_pse_rib_part1.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")

        local prop2 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop2:SetModel( "models/rytrak/rytrak_pse_rib_part2.mdl" )
        prop2:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop2:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop2:SetParent( vehicle )
        prop2:SetOwner( ply )
        prop2:Spawn()
        prop2:SetNoDraw(false)
        prop2:DrawShadow(true)
        prop2:Fire("DisableCollision")

        table.insert(rytrak_pse_rib_AddProps_List, {vehicle, prop1})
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
hook.Add("Think", "rytrak_pse_rib_SyncChanges", function()
    if rytrak_pse_rib_AddProps_List and (!rytrak_pse_rib_SyncChanges_Timer or CurTime() >= rytrak_pse_rib_SyncChanges_Timer) then
        for k, v in pairs(rytrak_pse_rib_AddProps_List) do
            if IsValid(v[2]) then
                v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
                local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
                v[2]:SetBodyGroups(bgroupstring)
            else
                rytrak_pse_rib_AddProps_List[k] = nil
            end
        end
        rytrak_pse_rib_SyncChanges_Timer = CurTime()+0.5
    end
end)
