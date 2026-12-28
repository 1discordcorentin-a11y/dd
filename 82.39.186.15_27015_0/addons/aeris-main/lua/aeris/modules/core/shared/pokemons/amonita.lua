-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/amonita.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "amonita"
POKEMON.name = "Amonita"
POKEMON.model = "models/aeris/pokemon/amonita/amonita.mdl"
POKEMON.description = "Un Pokémon ramené à la vie par la science à partir d’un fossile. Il peuplait autrefois les mers."
POKEMON.tall = 0.4
POKEMON.weight = 7.5
POKEMON.hp = 118
POKEMON.type = {"rock", "water"}
POKEMON.species = "Pokémon Spirale"
POKEMON.defenses = {
    ["fight"] = false,
    ["electrik"] = false,
    ["ground"] = false,
    ["plant"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["ice"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

