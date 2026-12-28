-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chelours.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chelours"
POKEMON.name = "Chelours"
POKEMON.model = "models/aeris/swsh/chelours.mdl"
POKEMON.description = "Sa force physique hors norme le rend assez dangereux. D’ailleurs, les zones qu’il habite sont systématiquement interdites d’accès."
POKEMON.tall = 2.1
POKEMON.weight = 135.0
POKEMON.hp = 160
POKEMON.type = {"neutral", "fight"}
POKEMON.species = "Pokémon Biscoteaux"
POKEMON.defenses = {
    ["fight"] = false,
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["ghost"] = true,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

