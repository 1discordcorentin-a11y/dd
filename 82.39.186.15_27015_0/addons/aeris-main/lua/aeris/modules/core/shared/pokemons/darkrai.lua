-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/darkrai.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "darkrai"
POKEMON.name = "Darkrai"
POKEMON.model = "models/aeris/pokemon/darkrai/darkrai.mdl"
POKEMON.description = "Menacé, ce Pokémon se protège en créant des cauchemars dans l’esprit de ses ennemis."
POKEMON.tall = 1.5
POKEMON.weight = 50.5
POKEMON.hp = 135
POKEMON.type = "dark"
POKEMON.species = "Pokémon Noirtotal"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["ghost"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

