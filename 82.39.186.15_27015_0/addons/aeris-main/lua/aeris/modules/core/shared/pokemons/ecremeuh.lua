-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ecremeuh.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ecremeuh"
POKEMON.name = "Écrémeuh"
POKEMON.model = "models/aeris/pokemon/ecremeuh/ecremeuh.mdl"
POKEMON.description = "On raconte que les enfants élevés au lait d’Écrémeuh deviennent des adultes braves et robustes."
POKEMON.tall = 1.2
POKEMON.weight = 75.5
POKEMON.hp = 148
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Vachalait"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

