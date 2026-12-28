-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/trioxhydre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "trioxhydre"
POKEMON.name = "Trioxhydre"
POKEMON.model = "models/aeris/swsh/trioxhydre.mdl"
POKEMON.description = "Un Pokémon violent qui patrouille le ciel avec ses six ailes et se jette sur tout ce qui bouge, pensant voir un ennemi."
POKEMON.tall = 1.8
POKEMON.weight = 160.0
POKEMON.hp = 146
POKEMON.type = {"dark", "dragon"}
POKEMON.species = "Pokémon Brutal"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["water"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

