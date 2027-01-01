-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/rmaster2017_vsav.lua
veh = {}

local V = {
	Name = "Renault Master 2017 VSAV",
	Model = "models/rytrak/rmaster2017_vsav.mdl",
	Class = "prop_vehicle_jeep",
	Category = "Rytrak Cars",

	Author = "Rytrak",
	Information = "vroum vroum",

	KeyValues = {
		vehiclescript = "scripts/vehicles/rytrak/rmaster2017_vsav.txt"
	}
}
list.Set( "Vehicles", "rmaster2017_vsav", V )

if !rmaster2017_vsav_AddProps_List then rmaster2017_vsav_AddProps_List = {} end
hook.Add("PlayerSpawnedVehicle","rmaster2017_vsav_AddProps", function( ply, vehicle )
    if vehicle:GetModel( ) == "models/rytrak/rmaster2017_vsav.mdl" then
        // Create the actual prop
        local prop1 = ents.Create( "prop_dynamic_ornament" )
        if ( !IsValid( prop1 ) ) then return end
        prop1:SetModel( "models/rytrak/rmaster2017_vsav_part1.mdl" )
        prop1:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
        prop1:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
        prop1:SetParent( vehicle )
        prop1:SetOwner( ply )
        prop1:Spawn()
        prop1:SetNoDraw(false)
        prop1:DrawShadow(true)
        prop1:Fire("DisableCollision")

        if veh.brancard == nil then
            local prop2 = ents.Create( "prop_dynamic_ornament" )
            if ( !IsValid( prop2 ) ) then return end
            prop2:SetModel( "models/rytrak/rmaster2017_vsav_brancard.mdl" )
            prop2:SetPos( vehicle:LocalToWorld(Vector(0,0,0) ))
            prop2:SetAngles( vehicle:LocalToWorldAngles(Angle(0,0,0)) )
            prop2:SetParent( vehicle )
            prop2:SetOwner( ply )
            prop2:Spawn()
            prop2:SetNoDraw(false)
            prop2:DrawShadow(true)
            prop2:Fire("DisableCollision")
        end
        
        table.insert(rmaster2017_vsav_AddProps_List, {vehicle, prop1})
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
hook.Add("Think", "rmaster2017_vsav_SyncChanges", function()
    if rmaster2017_vsav_AddProps_List and (!rmaster2017_vsav_SyncChanges_Timer or CurTime() >= rmaster2017_vsav_SyncChanges_Timer) then
        for k, v in pairs(rmaster2017_vsav_AddProps_List) do
            if IsValid(v[2]) then
                v[2]:SetMaterial(v[1]:GetMaterial()) v[2]:SetColor(v[1]:GetColor()) v[2]:SetSkin(v[1]:GetSkin())
                local bgroupstring = "0" for k2,v2 in pairs(v[1]:GetBodyGroups()) do bgroupstring = bgroupstring..v[1]:GetBodygroup(k2) end
                v[2]:SetBodyGroups(bgroupstring)
            else
                rmaster2017_vsav_AddProps_List[k] = nil
            end
        end
        rmaster2017_vsav_SyncChanges_Timer = CurTime()+0.5
    end
end)

if SERVER then
	local door = 0
    local doorlat = 0
	hook.Add( "Think", "rytrak:rmastervsav", function()
		for _, ent in pairs(ents.FindByClass("prop_vehicle_jeep*")) do
			if ent:GetModel() == "models/rytrak/rmaster2017_vsav.mdl" then
				if IsValid(ent:GetDriver()) then
					if ent:GetDriver():KeyPressed(IN_SPEED) then 
						if door != 1 then
							door = 1
							local sequence = ent:LookupSequence("dooro")
							ent:ResetSequence(sequence)
							ent:SetPlaybackRate(0.88)
                            ent:EmitSound( "vehicles/rytrak/rmaster2017_vsav/dooro.wav", 75, 100, 1, CHAN_AUTO )
						else
							door = 0
							local sequence2 = ent:LookupSequence("doorf")
							ent:ResetSequence(sequence2)
							ent:SetPlaybackRate(0.55)
                            ent:EmitSound( "vehicles/rytrak/rmaster2017_vsav/doorf.wav", 75, 100, 1, CHAN_AUTO )
						end
					end
					if ent:GetDriver():KeyPressed(IN_ATTACK) then 
						if doorlat != 1 then
							doorlat = 1
							local sequence = ent:LookupSequence("doorlato")
							ent:ResetSequence(sequence)
							ent:SetPlaybackRate(0.88)
                            ent:EmitSound( "vehicles/rytrak/rmaster2017_vsav/dooro.wav", 75, 100, 1, CHAN_AUTO )
						else
							doorlat = 0
							local sequence2 = ent:LookupSequence("doorlatf")
							ent:ResetSequence(sequence2)
							ent:SetPlaybackRate(0.55)
                            ent:EmitSound( "vehicles/rytrak/rmaster2017_vsav/doorf.wav", 75, 100, 1, CHAN_AUTO )
						end
					end
				end
			end
		end
	end)
end
