-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/strassie.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "strassie"
POKEMON.name = "Strassie"
POKEMON.model = "models/aeris/pokemon/strassie/strassie.mdl"
POKEMON.description = "Ce Pokémon vient des profondeurs de la terre, où la chaleur et la pression sont intenses. La pierre qui orne sa tête émet de l’énergie."
POKEMON.tall = 0.3
POKEMON.weight = 5.7
POKEMON.hp = 125
POKEMON.type = {"rock", "fairy"}
POKEMON.species = "Pokémon Joyau"
POKEMON.defenses = {
    ["steel"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["plant"] = false,
    ["dragon"] = true,
    ["neutral"] = true,
    ["dark"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

