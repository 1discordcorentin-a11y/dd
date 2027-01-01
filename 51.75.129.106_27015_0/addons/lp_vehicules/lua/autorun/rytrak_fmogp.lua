-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/rytrak_fmogp.lua
local V = {
	-- Required information
	Name = "Renault Premium FMOGP",
	Model = "models/rytrak/fmogp.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",

	-- Optional information
	Author = "Rytrak",
	Information = "vroum vroum",

	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/fmogp.txt"
	}
}
list.Set( "Vehicles", "rytrak_fmogp", V )

if !fmogp_AddProps_List then fmogp_AddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","fmogp_AddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/rytrak/fmogp.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/rytrak/fmogp_part1.mdl" )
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
        prop2:SetModel( "models/rytrak/props/gyro.mdl" )
        prop2:SetPos( vehicle:LocalToWorld(Vector(6,107,95) ))
        prop2:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop2:SetParent( vehicle )
        prop2:SetOwner( ply )
        prop2:Spawn()
        prop2:SetNoDraw(false)
        prop2:DrawShadow(true)
        prop2:Fire("DisableCollision")
        prop2:SetModelScale(0.8)

        local prop3 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop3:SetModel( "models/rytrak/props/gyro.mdl" )
        prop3:SetPos( vehicle:LocalToWorld(Vector(-37,106,95) ))
        prop3:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop3:SetParent( vehicle )
        prop3:SetOwner( ply )
        prop3:Spawn()
        prop3:SetNoDraw(false)
        prop3:DrawShadow(true)
        prop3:Fire("DisableCollision")
        prop3:SetModelScale(0.8)


        local prop3 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop3:SetModel( "models/rytrak/props/small_gyro.mdl" )
        prop3:SetPos( vehicle:LocalToWorld(Vector(-45,135,44) ))
        prop3:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop3:SetParent( vehicle )
        prop3:SetOwner( ply )
        prop3:Spawn()
        prop3:SetNoDraw(false)
        prop3:DrawShadow(true)
        prop3:Fire("DisableCollision")



        local prop4 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop4:SetModel( "models/rytrak/props/small_gyro.mdl" )
        prop4:SetPos( vehicle:LocalToWorld(Vector(5,135,44) ))
        prop4:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop4:SetParent( vehicle )
        prop4:SetOwner( ply )
        prop4:Spawn()
        prop4:SetNoDraw(false)
        prop4:DrawShadow(true)
        prop4:Fire("DisableCollision")








        local prop5 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop5:SetModel( "models/rytrak/props/gyro.mdl" )
        prop5:SetPos( vehicle:LocalToWorld(Vector(-51,-143,68) ))
        prop5:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop5:SetParent( vehicle )
        prop5:SetOwner( ply )
        prop5:Spawn()
        prop5:SetNoDraw(false)
        prop5:DrawShadow(true)
        prop5:Fire("DisableCollision")
        prop5:SetModelScale(0.6)



        local prop6 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop6:SetModel( "models/rytrak/props/gyro.mdl" )
        prop6:SetPos( vehicle:LocalToWorld(Vector(26,-143,68) ))
        prop6:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop6:SetParent( vehicle )
        prop6:SetOwner( ply )
        prop6:Spawn()
        prop6:SetNoDraw(false)
        prop6:DrawShadow(true)
        prop6:Fire("DisableCollision")
        prop6:SetModelScale(0.6)




        table.insert(fmogp_AddProps_List, {vehicle, prop1})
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
hook.Add("Think", "fmogp_SyncChanges", function()
    if fmogp_AddProps_List and (!fmogp_SyncChanges_Timer or CurTime() >= fmogp_SyncChanges_Timer) then
        for k, v in pairs(fmogp_AddProps_List) do
            if IsValid(v[2]) then
                v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
                local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
                v[2]:SetBodyGroups(bgroupstring)
            else
                fmogp_AddProps_List[k] = nil
            end
        end
        fmogp_SyncChanges_Timer = CurTime()+0.5
    end
end)
