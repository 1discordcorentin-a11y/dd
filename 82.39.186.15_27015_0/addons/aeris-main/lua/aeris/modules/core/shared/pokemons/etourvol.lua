-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/etourvol.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "etourvol"
POKEMON.name = "Étourvol"
POKEMON.model = "models/aeris/pokemon/etourvol/etourvol.mdl"
POKEMON.description = "Conscient de sa propre faiblesse, il vit toujours en groupe, piaillant bruyamment quand il est seul."
POKEMON.tall = 0.6
POKEMON.weight = 15.5
POKEMON.hp = 128
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Étourneau"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

