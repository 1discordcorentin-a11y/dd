-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/amphinobi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "amphinobi"
POKEMON.name = "Amphinobi"
POKEMON.model = "models/aeris/pokemon/amphinobi/amphinobi.mdl"
POKEMON.description = "Il transforme des jets d’eau sous pression en redoutables shuriken. Une fois lancés, ils tournent si vite qu’ils peuvent même couper le métal."
POKEMON.tall = 1.5
POKEMON.weight = 40.0
POKEMON.hp = 136
POKEMON.type = {"water", "dark"}
POKEMON.species = "Pokémon Ninja"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["electrik"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["ice"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

