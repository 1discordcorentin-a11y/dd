-- oink.industries
-- lua source: addons/gas-config/lua/openpermissions_lua_functions.lua
--[[

	    __                   ______                 __  _                 
	   / /   __  ______ _   / ____/_  ______  _____/ /_(_)___  ____  _____
	  / /   / / / / __ `/  / /_  / / / / __ \/ ___/ __/ / __ \/ __ \/ ___/
	 / /___/ /_/ / /_/ /  / __/ / /_/ / / / / /__/ /_/ / /_/ / / / (__  ) 
	/_____/\__,_/\__,_/  /_/    \__,_/_/ /_/\___/\__/_/\____/_/ /_/____/  
	                                                                      

	Welcome to the Lua functions config.
	OpenPermissions has been designed to be as customizable as possible.
	In this configuration, you can define custom Lua functions which OpenPermissions can use.

	These Lua functions can be used as Access Groups, which allow you to assign permissions to people
	who successfully pass your own custom Lua code.

]]

local luaFunctions = {

}

-- Enregistre les groupes SAM existants avant que le menu lise la table.
local samRanks = {
	"CoFondateur",
	"Comité",
	"Modérateur",
	"admin",
	"administrateur",
	"donateur",
	"noaccess",
	"parrain",
	"responsable",
	"senior",
	"superadmin",
	"user",
}

-- Retourne un filtre pour le groupe exact (rankName : string, retour : function).
local function MakeSAMRankFilter(rankName)
	return function(ply)
		if IsValid(ply) and ply:IsPlayer() and ply:GetUserGroup() == rankName then
			return true
		end
	end
end

for _, rankName in ipairs(samRanks) do
	luaFunctions["sam_" .. rankName] = MakeSAMRankFilter(rankName)
end

return luaFunctions

