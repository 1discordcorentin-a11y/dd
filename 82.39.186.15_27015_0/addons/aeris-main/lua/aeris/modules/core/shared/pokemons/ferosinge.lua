-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ferosinge.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ferosinge"
POKEMON.name = "Férosinge"
POKEMON.model = "models/aeris/pokemon/ferosinge/ferosinge.mdl"
POKEMON.description = "Ils vivent en colonies sylvestres. Quand un Férosinge s’énerve, toute la colonie suit son exemple."
POKEMON.tall = 0.5
POKEMON.weight = 28.0
POKEMON.hp = 120
POKEMON.type = "fight"
POKEMON.species = "Pokémon Porsinge"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

