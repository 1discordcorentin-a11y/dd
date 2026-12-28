-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/miaouss.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "miaouss"
POKEMON.name = "Miaouss"
POKEMON.model = "models/aeris/swsh/miaouss.mdl"
POKEMON.description = "Son regard s’anime à la vue d’un objet brillant. C’est un Pokémon nocturne."
POKEMON.tall = 0.4
POKEMON.weight = 4.2
POKEMON.hp = 120
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Chadégout"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

