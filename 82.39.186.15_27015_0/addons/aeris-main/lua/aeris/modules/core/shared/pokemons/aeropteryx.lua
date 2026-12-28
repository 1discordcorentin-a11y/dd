-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/aeropteryx.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "aeropteryx"
POKEMON.name = "Aéroptéryx"
POKEMON.model = "models/aeris/pokemon/aeropteryx/aeropteryx.mdl"
POKEMON.description = "Il s’envole après avoir pris de l’élan. Il est assez intelligent pour chasser ses proies en groupe."
POKEMON.tall = 1.4
POKEMON.weight = 32.0
POKEMON.hp = 138
POKEMON.type = {"rock", "air"}
POKEMON.species = "Pokémon Oisancien"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["water"] = false,
    ["ground"] = true,
    ["air"] = true,
    ["neutral"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

