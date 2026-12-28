-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/diancie.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "diancie"
POKEMON.name = "Diancie"
POKEMON.model = "models/aeris/pokemon/diancie/diancie.mdl"
POKEMON.description = "Ce Pokémon est une mutation spontanée de Strassie. Son corps rose et luisant est d’une beauté incomparable."
POKEMON.tall = 0.7
POKEMON.weight = 8.8
POKEMON.hp = 125
POKEMON.type = {"rock", "fairy"}
POKEMON.species = "Pokémon Joyau"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["steel"] = false,
    ["ground"] = false,
    ["dragon"] = true,
    ["air"] = true,
    ["neutral"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

