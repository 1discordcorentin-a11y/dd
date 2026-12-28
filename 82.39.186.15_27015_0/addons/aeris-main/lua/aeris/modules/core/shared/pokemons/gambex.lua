-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gambex.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gambex"
POKEMON.name = "Gambex"
POKEMON.model = "models/aeris/pokemon/gambex/gambex.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.0
POKEMON.weight = 17.5
POKEMON.hp = 136
POKEMON.type = {"insect", "dark"}
POKEMON.species = "Sauterelle"
POKEMON.defenses = {
    ["fairy"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = true,
    ["plant"] = true,
    ["ground"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

