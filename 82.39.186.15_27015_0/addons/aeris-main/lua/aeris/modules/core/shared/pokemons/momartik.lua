-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/momartik.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "momartik"
POKEMON.name = "Momartik"
POKEMON.model = "models/aeris/swsh/momartik.mdl"
POKEMON.description = "On dit que Momartik gèle ses proies grâce à son souffle à -50 °C avant de les exposer dans sa tanière."
POKEMON.tall = 1.3
POKEMON.weight = 26.6
POKEMON.hp = 135
POKEMON.type = {"ice", "ghost"}
POKEMON.species = "Pokémon Enneigement"
POKEMON.defenses = {
    ["dark"] = false,
    ["fire"] = false,
    ["steel"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["ice"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

