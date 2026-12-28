-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mucuscule.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mucuscule"
POKEMON.name = "Mucuscule"
POKEMON.model = "models/aeris/swsh/mucuscule.mdl"
POKEMON.description = "C’est le plus faible de tous les Pokémon Dragon. Pour éviter que son corps ne se dessèche, il recherche les lieux humides et ombragés."
POKEMON.tall = 0.3
POKEMON.weight = 2.8
POKEMON.hp = 122
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Mollusque"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

