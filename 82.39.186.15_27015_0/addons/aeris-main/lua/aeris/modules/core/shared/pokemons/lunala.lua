-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lunala.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lunala"
POKEMON.name = "Lunala"
POKEMON.model = "models/aeris/swsh/lunala.mdl"
POKEMON.description = "On suppose que c’est l’évolution de Cosmog lorsqu’il s’agit d’une femelle. Son troisième œil apparaît quand il s’envole vers un autre monde."
POKEMON.tall = 4.0
POKEMON.weight = 120.0
POKEMON.hp = 168
POKEMON.type = {"psychic", "ghost"}
POKEMON.species = "Pokémon Halo Lunaire"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

