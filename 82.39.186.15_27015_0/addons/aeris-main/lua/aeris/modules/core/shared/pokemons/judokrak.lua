-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/judokrak.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "judokrak"
POKEMON.name = "Judokrak"
POKEMON.model = "models/aeris/swsh/judokrak.mdl"
POKEMON.description = "Quand il noue sa ceinture, il devient plus puissant. Les Judokrak sauvages tressent leur ceinture avec des lianes."
POKEMON.tall = 1.3
POKEMON.weight = 55.5
POKEMON.hp = 160
POKEMON.type = "fight"
POKEMON.species = "Pokémon Judo"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

