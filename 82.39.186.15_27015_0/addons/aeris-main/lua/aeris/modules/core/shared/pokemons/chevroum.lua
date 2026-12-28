-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chevroum.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chevroum"
POKEMON.name = "Chevroum"
POKEMON.model = "models/aeris/pokemon/chevroum/chevroum.mdl"
POKEMON.description = "Quand son Dresseur le tient par une corne, il est capable de deviner ses plus subtils changements d’humeur et de s’y adapter."
POKEMON.tall = 1.7
POKEMON.weight = 91.0
POKEMON.hp = 162
POKEMON.type = "plant"
POKEMON.species = "Pokémon Monture"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

