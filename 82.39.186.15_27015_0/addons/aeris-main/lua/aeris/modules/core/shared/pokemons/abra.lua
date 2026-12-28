-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/abra.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "abra"
POKEMON.name = "Abra"
POKEMON.model = "models/aeris/pokemon/abra/abra.mdl"
POKEMON.description = "L’utilisation de ses pouvoirs mentaux le fatigue tellement qu’il dort 18 heures par jour."
POKEMON.tall = 0.9
POKEMON.weight = 19.5
POKEMON.hp = 112
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Psy"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

