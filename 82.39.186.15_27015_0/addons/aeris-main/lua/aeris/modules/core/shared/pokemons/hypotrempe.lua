-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hypotrempe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hypotrempe"
POKEMON.name = "Hypotrempe"
POKEMON.model = "models/aeris/pokemon/hypotrempe/hypotrempe.mdl"
POKEMON.description = "Il niche à l’ombre du corail. Quand il se sent menacé, il disparaît dans un nuage d’encre opaque."
POKEMON.tall = 0.4
POKEMON.weight = 8.0
POKEMON.hp = 115
POKEMON.type = "water"
POKEMON.species = "Pokémon Dragon"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

