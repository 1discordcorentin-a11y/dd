-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/pariscity_epsa.lua
local V = {
	-- Required information
	Name = "Man Echelle",
	Model = "models/rytrak/pariscity_epsa.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Paris 75 Rôleplay Cars",

	-- Optional information
	Author = "Rytrak/CeiLCiuZ",
	Information = "",

	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/rytrak_epsa.txt"
	}
}
list.Set( "Vehicles", "pariscity_epsa", V )

if !epsan_AddProps_List then epsan_AddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","epsan_AddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/rytrak/pariscity_epsa.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/rytrak/epsa_part1.mdl" )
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

        table.insert(epsan_AddProps_List, {vehicle, prop1})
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

if SERVER then
	AddCSLuaFile("pariscity_epsa/cl_pariscity_epsa.lua")
	AddCSLuaFile("pariscity_epsa/sh_pariscity_epsa.lua")
	include("pariscity_epsa/sv_pariscity_epsa.lua")
else
	include("pariscity_epsa/cl_pariscity_epsa.lua")
end
include("pariscity_epsa/sh_pariscity_epsa.lua")



hook.Add("Think", "epsa_SyncChanges", function()
    if epsa_AddProps_List and (!epsa_SyncChanges_Timer or CurTime() >= epsa_SyncChanges_Timer) then
        for k, v in pairs(epsa_AddProps_List) do
            if IsValid(v[2]) then
                v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
                local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
                v[2]:SetBodyGroups(bgroupstring)
            else
                epsa_AddProps_List[k] = nil
            end
        end
        epsa_SyncChanges_Timer = CurTime()+0.5
    end
end)
