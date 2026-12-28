-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chapotus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chapotus"
POKEMON.name = "Chapotus"
POKEMON.model = "models/aeris/swsh/chapotus.mdl"
POKEMON.description = "S’il ressent des émotions trop fortes, il en fera taire la source, quelle qu’elle soit, en utilisant des méthodes assez violentes."
POKEMON.tall = 0.6
POKEMON.weight = 4.8
POKEMON.hp = 128
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Serein"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

