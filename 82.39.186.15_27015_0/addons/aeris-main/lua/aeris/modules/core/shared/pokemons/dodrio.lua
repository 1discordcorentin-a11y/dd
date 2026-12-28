-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dodrio.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dodrio"
POKEMON.name = "Dodrio"
POKEMON.model = "models/aeris/pokemon/dodrio/dodrio.mdl"
POKEMON.description = "Quand Doduo connaît cette étrange évolution, l’une de ses têtes se dédouble. Il atteint les 60 km/h."
POKEMON.tall = 1.8
POKEMON.weight = 85.2
POKEMON.hp = 130
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Trioiseau"
POKEMON.defenses = {
    ["ice"] = false,
    ["rock"] = false,
    ["electrik"] = false,
    ["ghost"] = true,
    ["ground"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

