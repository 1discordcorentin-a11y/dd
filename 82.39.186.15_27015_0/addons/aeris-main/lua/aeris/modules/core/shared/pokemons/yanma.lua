-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/yanma.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "yanma"
POKEMON.name = "Yanma"
POKEMON.model = "models/aeris/pokemon/yanma/yanma.mdl"
POKEMON.description = "La vitesse de ses ailes lui permet un vol stationnaire. Il surveille ainsi tout son territoire."
POKEMON.tall = 1.2
POKEMON.weight = 38.0
POKEMON.hp = 132
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon Translaile"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

