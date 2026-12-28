-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/colhomard.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "colhomard"
POKEMON.name = "Colhomard"
POKEMON.model = "models/aeris/swsh/colhomard.mdl"
POKEMON.description = "C’est un voyou qui utilise ses pinces pour chasser les autres Pokémon hors de sa mare."
POKEMON.tall = 1.1
POKEMON.weight = 32.8
POKEMON.hp = 132
POKEMON.type = {"water", "dark"}
POKEMON.species = "Pokémon Crapule"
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

