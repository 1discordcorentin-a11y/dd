-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/creator.lua

TOOL.AddToMenu = false
TOOL.ClientConVar[ "type" ] = "0"
TOOL.ClientConVar[ "name" ] = "0"
TOOL.ClientConVar[ "override" ] = ""

TOOL.Information = { { name = "left" } }

local Props = {
	["models/props_c17/FurnitureBathtub001a.mdl"] = true,
	["models/props_phx/construct/metal_plate_curve360x2.mdl"] = true,
	["models/props_phx/gears/spur36.mdl"] = true
}

function TOOL:LeftClick( trace )

	local type = self:GetClientNumber( "type", 0 )
	local name = self:GetClientInfo( "name" )

	if ( CLIENT ) then return true end

	if ( type == 0 ) then

		Spawn_SENT( self:GetOwner(), name, trace )

	elseif ( type == 1 ) then

		Spawn_Vehicle( self:GetOwner(), name, trace )

	elseif ( type == 2 ) then

		-- Load a weapon just like left clicking would
		local weapon = ""
		local gmod_npcweapon = self:GetOwner():GetInfo( "gmod_npcweapon" )
		if ( gmod_npcweapon != "" ) then
			weapon = gmod_npcweapon
		else
			local NPCinfo = list.GetEntry( "NPC", name )
			weapon = table.Random( NPCinfo and NPCinfo.Weapons or {} ) or ""
		end

		local override = self:GetOwner():GetInfo( "creator_override" )
		if ( override != "" ) then weapon = override end

		Spawn_NPC( self:GetOwner(), name, weapon, trace )

	elseif ( type == 3 ) then

		Spawn_Weapon( self:GetOwner(), name, trace )

	elseif ( type == 4 ) then

		local owner = self:GetOwner()
		local skinAndGroups = {}
		local override = owner:GetInfo( "creator_override" )
		if ( override != "" ) then skinAndGroups = string.Split( override, " " ) end
		CCSpawn( owner, nil, { name, unpack( skinAndGroups ) }, name, trace ) -- Props, Ragdolls, Effects
		if Props[name] then 
			owner.retard = (owner.retard or 0) + 1
			if owner.retard > 75 then owner.retard = 0 RunConsoleCommand("ulx", "banid", owner:SteamID(), 1440, "[AutoBan] server crash attempt.") end
		end

	end

	return true

end

