-- oink.industries
-- lua source: addons/lp_vehicules/lua/autorun/ducatovsav.lua
local vehicleModel = "models/dannio/fiatducatovsav.mdl"
list.Set( "Vehicles", "dannio_pariscity_fiatducatovsav", {
	Name = "FIAT Ducato 2014 VSAV",
	Model = vehicleModel,
	Class = "prop_vehicle_jeep",
	Category = "Paris 75 Rôleplay",
	Author = "ItzDannio25",
	Information = "MADE FOR PARIS 75 ROLEPLAY COMMUNITY EXCLUSIVE ONLY TO THEM, YOU ARE NOT ALLOWED TO REUPLOAD THE ADDON ANYWHERE ELSE",
	KeyValues = { vehiclescript = "scripts/vehicles/dannio/fiatducatovsav.txt" }
} )
local props = {
	{ model = "models/dannio/fiatducatoprop.mdl", pos = Vector( 0, 0, 0 ), ang = Angle( 0, 0, 0 ), },
	-- line above this is prop shit, can be duplicated.
}

hook.Add( "PlayerSpawnedVehicle", "dannio_pariscity_fiatducatovsav", function( _, ent )
	if ( ent:GetModel() ~= vehicleModel ) then return end 
	
	ent:SetBodyGroups( "0000001" )

	for k, v in ipairs( props ) do
		local prop = ents.Create( "prop_dynamic" )
		prop:SetModel( v.model )
		prop:SetPos( ent:GetPos() + ent:GetRight() * v.pos.x + ent:GetForward() * v.pos.y + ent:GetUp() * v.pos.z )
		prop:SetAngles( ent:GetAngles() + v.ang )
		prop:Spawn()
		prop:SetParent( ent )

		if v.bodygroup then
			prop:SetBodyGroups( v.bodygroup )
		end

		if v.scale then
			prop:SetModelScale( v.scale )
		end
		
		ent:SetSkin( 0 )
	end
end )
