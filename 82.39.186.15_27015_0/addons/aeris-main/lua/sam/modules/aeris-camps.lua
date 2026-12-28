-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-camps.lua
if SAM_LOADED then return end

local command = sam.command
local REMOVE_DISTANCE = 1000
local MAX_LEVEL = 100

local function parsePokemons(sInput)
	local tPokemons = {}

	for _, sPokemon in ipairs(string.Explode(",", sInput)) do
		sPokemon = string.lower(string.Trim(sPokemon))
		if not Aeris.Config.Pokemons[sPokemon] then return nil, sPokemon end

		tPokemons[#tPokemons + 1] = sPokemon
	end

	return tPokemons
end

command.set_category("Aeris")

command.new("addcamp")
	:SetPermission("addcamp", "superadmin")

	:AddArg("text", {
		hint = "pokemon_id ou id1,id2",
	})
	:AddArg("number", {
		hint = "nombre",
		min = 1,
		max = 8,
		round = true,
	})
	:AddArg("number", {
		hint = "niveau min",
		min = 1,
		max = MAX_LEVEL,
		round = true,
	})
	:AddArg("number", {
		hint = "niveau max",
		min = 1,
		max = MAX_LEVEL,
		round = true,
	})

	:Help("Place un camp de Pokémon sauvages à votre position.")

	:OnExecute(function(ply, sPokemons, iCount, iMinLevel, iMaxLevel)
		if not IsValid(ply) then return end

		local tPokemons, sUnknown = parsePokemons(sPokemons)
		if not tPokemons then return ply:sam_send_message("Pokémon inconnu : " .. sUnknown) end

		local iCamp = Aeris.Camps:AddCamp(ply:GetPos(), {
			pokemons = tPokemons,
			count = iCount,
			minLevel = iMinLevel,
			maxLevel = iMaxLevel,
		})
		ply:sam_send_message("Camp n°" .. iCamp .. " placé et sauvegardé.")
	end)
:End()

command.new("addbiome")
	:SetPermission("addbiome", "superadmin")

	:AddArg("text", {
		hint = "plaine, desert, roche, eau, glace ou volcan",
	})
	:AddArg("number", {
		hint = "numéro de camp (1 à 3, 5 pour roche)",
		min = 1,
		max = 5,
		round = true,
	})

	:Help("Place un camp à thème à votre position.")

	:OnExecute(function(ply, sBiome, iTier)
		if not IsValid(ply) then return end

		local sPreset = string.lower(sBiome) .. "_" .. iTier
		local tPreset = Aeris.Camps.Presets[sPreset]
		if not tPreset then
			return ply:sam_send_message(
				"Camp inconnu : 1 à 3, ou 1 à 5 pour roche. Biomes : " .. table.concat(Aeris.Camps.Biomes, ", ")
			)
		end

		Aeris.Camps:AddCamp(ply:GetPos(), {preset = sPreset})
		ply:sam_send_message("Camp « " .. tPreset.name .. " » placé et sauvegardé.")
	end)
:End()

command.new("removecamp")
	:SetPermission("removecamp", "superadmin")

	:Help("Supprime le camp le plus proche de vous.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		local iCamp = Aeris.Camps:GetNearestCamp(ply:GetPos(), REMOVE_DISTANCE)
		if not iCamp then return ply:sam_send_message("Aucun camp à proximité.") end

		Aeris.Camps:RemoveCamp(iCamp)
		ply:sam_send_message("Camp supprimé.")
	end)
:End()

command.new("listcamps")
	:SetPermission("listcamps", "superadmin")

	:Help("Liste les camps de la map.")

	:OnExecute(function(ply)
		if not IsValid(ply) then return end

		ply:sam_send_message("Camps : " .. #Aeris.Camps.List)
		for i, tCamp in ipairs(Aeris.Camps.List) do
			ply:sam_send_message(string.format(
				"n°%d %s : %d x %s, niveau %d à %d (%d %d %d)",
				i,
				tCamp.name or "",
				tCamp.count,
				table.concat(tCamp.pokemons, ", "),
				tCamp.minLevel,
				tCamp.maxLevel,
				tCamp.pos.x,
				tCamp.pos.y,
				tCamp.pos.z
			))
		end
	end)
:End()

