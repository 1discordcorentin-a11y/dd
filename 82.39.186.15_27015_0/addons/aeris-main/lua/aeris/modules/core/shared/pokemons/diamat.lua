-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/diamat.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "diamat"
POKEMON.name = "Diamat"
POKEMON.model = "models/aeris/swsh/diamat.mdl"
POKEMON.description = "Quand il a mangé tout ce qui traînait sur son territoire, il migre vers d’autres horizons. Ses 2 têtes s’entendent mal."
POKEMON.tall = 1.4
POKEMON.weight = 50.0
POKEMON.hp = 136
POKEMON.type = {"dark", "dragon"}
POKEMON.species = "Pokémon Violent"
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

