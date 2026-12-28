-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/branette.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "branette"
POKEMON.name = "Branette"
POKEMON.model = "models/aeris/pokemon/branette/branette.mdl"
POKEMON.description = "Une poupée mue par la tristesse qui la ronge depuis qu’on l’a délaissée. Elle recherche son propriétaire."
POKEMON.tall = 1.1
POKEMON.weight = 12.5
POKEMON.hp = 132
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Marionnette"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

