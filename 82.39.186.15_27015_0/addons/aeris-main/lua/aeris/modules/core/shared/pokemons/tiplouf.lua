-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tiplouf.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tiplouf"
POKEMON.name = "Tiplouf"
POKEMON.model = "models/aeris/pokemon/tiplouf/tiplouf.mdl"
POKEMON.description = "Malgré sa démarche maladroite et ses pertes d’équilibre, il bombe toujours fièrement le torse."
POKEMON.tall = 0.4
POKEMON.weight = 5.2
POKEMON.hp = 126
POKEMON.type = "water"
POKEMON.species = "Pokémon Pingouin"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

