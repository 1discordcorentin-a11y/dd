-- oink.industries
-- lua source: lua/autorun/azok30_skoda_octavia_combi_2020.lua
local Category = "Azok30"

local V = {
				// Required information
				Name =	"Skoda Octavia Combi 2020",
				Class = "prop_vehicle_jeep",
				Category = Category,

				// Optional information
				Author = "Azok30",
				Information = "vroom vroom",
				Model =	"models/azok30/skoda_octavia_combi_2020.mdl",

				KeyValues = {				
								vehiclescript =	"scripts/vehicles/azok30/skoda_octavia_combi_2020.txt"
					    }
}

list.Set( "Vehicles", "azok30_skoda_octavia_combi_2020", V )

if !SKODA_OCT_COMB_2020NEWAddProps_List then SKODA_OCT_COMB_2020NEWAddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","SKODA_OCT_COMB_2020NEWAddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/azok30/skoda_octavia_combi_2020.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/azok30/skoda_octavia_combi_2020_part.mdl" )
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

        table.insert(SKODA_OCT_COMB_2020NEWAddProps_List, {vehicle, prop1})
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
hook.Add("Think", "SKODA_OCT_COMB_2020NEWSyncChanges", function()
	if SKODA_OCT_COMB_2020NEWAddProps_List and (!SKODA_OCT_COMB_2020NEWSyncChanges_Timer or CurTime() >= SKODA_OCT_COMB_2020NEWSyncChanges_Timer) then
		for k, v in pairs(SKODA_OCT_COMB_2020NEWAddProps_List) do
			if IsValid(v[2]) then
				v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
				local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
				v[2]:SetBodyGroups(bgroupstring)
			else
				SKODA_OCT_COMB_2020NEWAddProps_List[k] = nil
			end
		end
		SKODA_OCT_COMB_2020NEWSyncChanges_Timer = CurTime()+0.5
	end
end)

