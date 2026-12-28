-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/charmillon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "charmillon"
POKEMON.name = "Charmillon"
POKEMON.model = "models/aeris/pokemon/charmillon/charmillon.mdl"
POKEMON.description = "Malgré les apparences, il est très agressif et attaque avec sa trompe quand on le dérange."
POKEMON.tall = 1.0
POKEMON.weight = 28.4
POKEMON.hp = 130
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon Papillon"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

