-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/poulpaf.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "poulpaf"
POKEMON.name = "Poulpaf"
POKEMON.model = "models/aeris/swsh/poulpaf.mdl"
POKEMON.description = "Il se rend sur la terre ferme pour se nourrir. Très curieux, son premier réflexe est de frapper tout ce qu’il voit avec ses tentacules."
POKEMON.tall = 0.6
POKEMON.weight = 4.0
POKEMON.hp = 125
POKEMON.type = "fight"
POKEMON.species = "Pokémon Caprice"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

