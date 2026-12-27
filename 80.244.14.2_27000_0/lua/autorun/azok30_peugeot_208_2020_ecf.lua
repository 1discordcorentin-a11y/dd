-- oink.industries
-- lua source: lua/autorun/azok30_peugeot_208_2020_ecf.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Peugeot 208 2020 ECF",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/peugeot_208_2020_ecf.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/peugeot_208_2020.txt"
					    }
}

list.Set( "Vehicles", "azok30_peugeot_208_2020_ecf", V )

if !PEU_208_2020_ECFNEWAddProps_List then PEU_208_2020_ECFNEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEU_208_2020_ECFNEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_208_2020_ecf.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_208_2020_part.mdl" )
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

        table.insert(PEU_208_2020_ECFNEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEU_208_2020_ECFNEWSyncChanges", function()
	if PEU_208_2020_ECFNEWAddProps_List and (!PEU_208_2020_ECFNEWSyncChanges_Timer or CurTime() >= PEU_208_2020_ECFNEWSyncChanges_Timer) then
		for k, v in pairs(PEU_208_2020_ECFNEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEU_208_2020_ECFNEWAddProps_List[k] = nil
			end
		end
		PEU_208_2020_ECFNEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEU_208_2020_ECF_1NEWAddProps_List then PEU_208_2020_ECF_1NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEU_208_2020_ECF_1NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_208_2020_ecf.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_208_2020_part1_ecf.mdl" )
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

        table.insert(PEU_208_2020_ECF_1NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEU_208_2020_ECF_1NEWSyncChanges", function()
	if PEU_208_2020_ECF_1NEWAddProps_List and (!PEU_208_2020_ECF_1NEWSyncChanges_Timer or CurTime() >= PEU_208_2020_ECF_1NEWSyncChanges_Timer) then
		for k, v in pairs(PEU_208_2020_ECF_1NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEU_208_2020_ECF_1NEWAddProps_List[k] = nil
			end
		end
		PEU_208_2020_ECF_1NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEU_208_2020_ECF_2NEWAddProps_List then PEU_208_2020_ECF_2NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEU_208_2020_ECF_2NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_208_2020_ecf.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_208_2020_part2.mdl" )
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

        table.insert(PEU_208_2020_ECF_2NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEU_208_2020_ECF_2NEWSyncChanges", function()
	if PEU_208_2020_ECF_2NEWAddProps_List and (!PEU_208_2020_ECF_2NEWSyncChanges_Timer or CurTime() >= PEU_208_2020_ECF_2NEWSyncChanges_Timer) then
		for k, v in pairs(PEU_208_2020_ECF_2NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEU_208_2020_ECF_2NEWAddProps_List[k] = nil
			end
		end
		PEU_208_2020_ECF_2NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEU_208_2020_ECF_3NEWAddProps_List then PEU_208_2020_ECF_3NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEU_208_2020_ECF_3NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_208_2020_ecf.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_208_2020_part3.mdl" )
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

        table.insert(PEU_208_2020_ECF_3NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEU_208_2020_ECF_3NEWSyncChanges", function()
	if PEU_208_2020_ECF_3NEWAddProps_List and (!PEU_208_2020_ECF_3NEWSyncChanges_Timer or CurTime() >= PEU_208_2020_ECF_3NEWSyncChanges_Timer) then
		for k, v in pairs(PEU_208_2020_ECF_3NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEU_208_2020_ECF_3NEWAddProps_List[k] = nil
			end
		end
		PEU_208_2020_ECF_3NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEU_208_2020_ECF_4NEWAddProps_List then PEU_208_2020_ECF_4NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEU_208_2020_ECF_4NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_208_2020_ecf.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_208_2020_part4.mdl" )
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

        table.insert(PEU_208_2020_ECF_4NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEU_208_2020_ECF_4NEWSyncChanges", function()
	if PEU_208_2020_ECF_4NEWAddProps_List and (!PEU_208_2020_ECF_4NEWSyncChanges_Timer or CurTime() >= PEU_208_2020_ECF_4NEWSyncChanges_Timer) then
		for k, v in pairs(PEU_208_2020_ECF_4NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEU_208_2020_ECF_4NEWAddProps_List[k] = nil
			end
		end
		PEU_208_2020_ECF_4NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEU_208_2020_ECF_5NEWAddProps_List then PEU_208_2020_ECF_5NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEU_208_2020_ECF_5NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_208_2020_ecf.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_208_2020_part5.mdl" )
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

        table.insert(PEU_208_2020_ECF_5NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEU_208_2020_ECF_5NEWSyncChanges", function()
	if PEU_208_2020_ECF_5NEWAddProps_List and (!PEU_208_2020_ECF_5NEWSyncChanges_Timer or CurTime() >= PEU_208_2020_ECF_5NEWSyncChanges_Timer) then
		for k, v in pairs(PEU_208_2020_ECF_5NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEU_208_2020_ECF_5NEWAddProps_List[k] = nil
			end
		end
		PEU_208_2020_ECF_5NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEU_208_2020_ECF_6NEWAddProps_List then PEU_208_2020_ECF_6NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEU_208_2020_ECF_6NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_208_2020_ecf.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_208_2020_part6.mdl" )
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

        table.insert(PEU_208_2020_ECF_6NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEU_208_2020_ECF_6NEWSyncChanges", function()
	if PEU_208_2020_ECF_6NEWAddProps_List and (!PEU_208_2020_ECF_6NEWSyncChanges_Timer or CurTime() >= PEU_208_2020_ECF_6NEWSyncChanges_Timer) then
		for k, v in pairs(PEU_208_2020_ECF_6NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEU_208_2020_ECF_6NEWAddProps_List[k] = nil
			end
		end
		PEU_208_2020_ECF_6NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEU_208_2020_ECF_7NEWAddProps_List then PEU_208_2020_ECF_7NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEU_208_2020_ECF_7NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_208_2020_ecf.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_208_2020_part7.mdl" )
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

        table.insert(PEU_208_2020_ECF_7NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEU_208_2020_ECF_7NEWSyncChanges", function()
	if PEU_208_2020_ECF_7NEWAddProps_List and (!PEU_208_2020_ECF_7NEWSyncChanges_Timer or CurTime() >= PEU_208_2020_ECF_7NEWSyncChanges_Timer) then
		for k, v in pairs(PEU_208_2020_ECF_7NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEU_208_2020_ECF_7NEWAddProps_List[k] = nil
			end
		end
		PEU_208_2020_ECF_7NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEU_208_2020_ECF_8NEWAddProps_List then PEU_208_2020_ECF_8NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEU_208_2020_ECF_8NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_208_2020_ecf.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_208_2020_part8.mdl" )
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

        table.insert(PEU_208_2020_ECF_8NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEU_208_2020_ECF_8NEWSyncChanges", function()
	if PEU_208_2020_ECF_8NEWAddProps_List and (!PEU_208_2020_ECF_8NEWSyncChanges_Timer or CurTime() >= PEU_208_2020_ECF_8NEWSyncChanges_Timer) then
		for k, v in pairs(PEU_208_2020_ECF_8NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEU_208_2020_ECF_8NEWAddProps_List[k] = nil
			end
		end
		PEU_208_2020_ECF_8NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

if !PEU_208_2020_ECF_9NEWAddProps_List then PEU_208_2020_ECF_9NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","PEU_208_2020_ECF_9NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/peugeot_208_2020_ecf.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/peugeot_208_2020_part9.mdl" )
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

        table.insert(PEU_208_2020_ECF_9NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "PEU_208_2020_ECF_9NEWSyncChanges", function()
	if PEU_208_2020_ECF_9NEWAddProps_List and (!PEU_208_2020_ECF_9NEWSyncChanges_Timer or CurTime() >= PEU_208_2020_ECF_9NEWSyncChanges_Timer) then
		for k, v in pairs(PEU_208_2020_ECF_9NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				PEU_208_2020_ECF_9NEWAddProps_List[k] = nil
			end
		end
		PEU_208_2020_ECF_9NEWSyncChanges_Timer = CurTime()+0.5
	end
end)
