-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/granbull.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "granbull"
POKEMON.name = "Granbull"
POKEMON.model = "models/aeris/pokemon/granbull/granbull.mdl"
POKEMON.description = "En dépit des apparences, c’est un grand timide. Quand il s’énerve, il mord de ses énormes crocs."
POKEMON.tall = 1.4
POKEMON.weight = 48.7
POKEMON.hp = 145
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Fée"
POKEMON.defenses = {
    ["poison"] = false,
    ["steel"] = false,
    ["dragon"] = true,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

