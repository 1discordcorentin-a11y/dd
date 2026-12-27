-- oink.industries
-- lua source: lua/autorun/azok30_peugeot_5008_2018.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Peugeot 5008 2018",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/peugeot_5008_2018.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/peugeot_5008_2018.txt"
					    }
}

list.Set( "Vehicles", "azok30_peugeot_5008_2018", V )

if !PEUGEOT_5008_NEWAddProps_List then PEUGEOT_5008_NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEUGEOT_5008_NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_5008_2018.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_5008_2018_part.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
	--prop1:AddEffects(EF_BONEMERGE)
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")
	--prop1:Fire("SetParentAttachment","vehicle_engine")

        table.insert(PEUGEOT_5008_NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEUGEOT_5008_NEWSyncChanges", function()
	if PEUGEOT_5008_NEWAddProps_List and (!PEUGEOT_5008_NEWSyncChanges_Timer or CurTime() >= PEUGEOT_5008_NEWSyncChanges_Timer) then
		for k, v in pairs(PEUGEOT_5008_NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEUGEOT_5008_NEWAddProps_List[k] = nil
			end
		end
		PEUGEOT_5008_NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEUGEOT_5008_1_NEWAddProps_List then PEUGEOT_5008_1_NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEUGEOT_5008_1_NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_5008_2018.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_5008_2018_part1.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
	--prop1:AddEffects(EF_BONEMERGE)
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")
	--prop1:Fire("SetParentAttachment","vehicle_engine")

        table.insert(PEUGEOT_5008_1_NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEUGEOT_5008_1_NEWSyncChanges", function()
	if PEUGEOT_5008_1_NEWAddProps_List and (!PEUGEOT_5008_1_NEWSyncChanges_Timer or CurTime() >= PEUGEOT_5008_1_NEWSyncChanges_Timer) then
		for k, v in pairs(PEUGEOT_5008_1_NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEUGEOT_5008_1_NEWAddProps_List[k] = nil
			end
		end
		PEUGEOT_5008_1_NEWSyncChanges_Timer = CurTime()+0.5
	end
end)


if !PEUGEOT_5008_2_NEWAddProps_List then PEUGEOT_5008_2_NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEUGEOT_5008_2_NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_5008_2018.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_5008_2018_part2.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
	--prop1:AddEffects(EF_BONEMERGE)
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")
	--prop1:Fire("SetParentAttachment","vehicle_engine")

        table.insert(PEUGEOT_5008_2_NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEUGEOT_5008_2_NEWSyncChanges", function()
	if PEUGEOT_5008_2_NEWAddProps_List and (!PEUGEOT_5008_2_NEWSyncChanges_Timer or CurTime() >= PEUGEOT_5008_2_NEWSyncChanges_Timer) then
		for k, v in pairs(PEUGEOT_5008_2_NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEUGEOT_5008_2_NEWAddProps_List[k] = nil
			end
		end
		PEUGEOT_5008_2_NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEUGEOT_5008_3_NEWAddProps_List then PEUGEOT_5008_3_NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEUGEOT_5008_3_NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_5008_2018.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_5008_2018_part3.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
	--prop1:AddEffects(EF_BONEMERGE)
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")
	--prop1:Fire("SetParentAttachment","vehicle_engine")

        table.insert(PEUGEOT_5008_3_NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEUGEOT_5008_3_NEWSyncChanges", function()
	if PEUGEOT_5008_3_NEWAddProps_List and (!PEUGEOT_5008_3_NEWSyncChanges_Timer or CurTime() >= PEUGEOT_5008_3_NEWSyncChanges_Timer) then
		for k, v in pairs(PEUGEOT_5008_3_NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEUGEOT_5008_3_NEWAddProps_List[k] = nil
			end
		end
		PEUGEOT_5008_3_NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEUGEOT_5008_4_NEWAddProps_List then PEUGEOT_5008_4_NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEUGEOT_5008_4_NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_5008_2018.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_5008_2018_part4.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
	--prop1:AddEffects(EF_BONEMERGE)
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")
	--prop1:Fire("SetParentAttachment","vehicle_engine")

        table.insert(PEUGEOT_5008_4_NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEUGEOT_5008_4_NEWSyncChanges", function()
	if PEUGEOT_5008_4_NEWAddProps_List and (!PEUGEOT_5008_4_NEWSyncChanges_Timer or CurTime() >= PEUGEOT_5008_4_NEWSyncChanges_Timer) then
		for k, v in pairs(PEUGEOT_5008_4_NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEUGEOT_5008_4_NEWAddProps_List[k] = nil
			end
		end
		PEUGEOT_5008_4_NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEUGEOT_5008_5_NEWAddProps_List then PEUGEOT_5008_5_NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEUGEOT_5008_5_NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_5008_2018.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_5008_2018_part5.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
	--prop1:AddEffects(EF_BONEMERGE)
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")
	--prop1:Fire("SetParentAttachment","vehicle_engine")

        table.insert(PEUGEOT_5008_5_NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEUGEOT_5008_5_NEWSyncChanges", function()
	if PEUGEOT_5008_5_NEWAddProps_List and (!PEUGEOT_5008_5_NEWSyncChanges_Timer or CurTime() >= PEUGEOT_5008_5_NEWSyncChanges_Timer) then
		for k, v in pairs(PEUGEOT_5008_5_NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEUGEOT_5008_5_NEWAddProps_List[k] = nil
			end
		end
		PEUGEOT_5008_5_NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEUGEOT_5008_6_NEWAddProps_List then PEUGEOT_5008_6_NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEUGEOT_5008_6_NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_5008_2018.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_5008_2018_part6.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
	--prop1:AddEffects(EF_BONEMERGE)
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")
	--prop1:Fire("SetParentAttachment","vehicle_engine")

        table.insert(PEUGEOT_5008_6_NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEUGEOT_5008_6_NEWSyncChanges", function()
	if PEUGEOT_5008_6_NEWAddProps_List and (!PEUGEOT_5008_6_NEWSyncChanges_Timer or CurTime() >= PEUGEOT_5008_6_NEWSyncChanges_Timer) then
		for k, v in pairs(PEUGEOT_5008_6_NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEUGEOT_5008_6_NEWAddProps_List[k] = nil
			end
		end
		PEUGEOT_5008_6_NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEUGEOT_5008_7_NEWAddProps_List then PEUGEOT_5008_7_NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEUGEOT_5008_7_NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_5008_2018.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_5008_2018_part7.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
	--prop1:AddEffects(EF_BONEMERGE)
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")
	--prop1:Fire("SetParentAttachment","vehicle_engine")

        table.insert(PEUGEOT_5008_7_NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEUGEOT_5008_7_NEWSyncChanges", function()
	if PEUGEOT_5008_7_NEWAddProps_List and (!PEUGEOT_5008_7_NEWSyncChanges_Timer or CurTime() >= PEUGEOT_5008_7_NEWSyncChanges_Timer) then
		for k, v in pairs(PEUGEOT_5008_7_NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEUGEOT_5008_7_NEWAddProps_List[k] = nil
			end
		end
		PEUGEOT_5008_7_NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEUGEOT_5008_8_NEWAddProps_List then PEUGEOT_5008_8_NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEUGEOT_5008_8_NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_5008_2018.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_5008_2018_part8.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
	--prop1:AddEffects(EF_BONEMERGE)
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")
	--prop1:Fire("SetParentAttachment","vehicle_engine")

        table.insert(PEUGEOT_5008_8_NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEUGEOT_5008_8_NEWSyncChanges", function()
	if PEUGEOT_5008_8_NEWAddProps_List and (!PEUGEOT_5008_8_NEWSyncChanges_Timer or CurTime() >= PEUGEOT_5008_8_NEWSyncChanges_Timer) then
		for k, v in pairs(PEUGEOT_5008_8_NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEUGEOT_5008_8_NEWAddProps_List[k] = nil
			end
		end
		PEUGEOT_5008_8_NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

