-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lippoutou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lippoutou"
POKEMON.name = "Lippoutou"
POKEMON.model = "models/aeris/pokemon/lippoutou/lippoutou.mdl"
POKEMON.description = "Son cri ressemble à des paroles humaines. Mais nul n’est jamais parvenu à les comprendre."
POKEMON.tall = 1.4
POKEMON.weight = 40.6
POKEMON.hp = 132
POKEMON.type = {"ice", "psychic"}
POKEMON.species = "Pokémon Humanoïde"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["steel"] = false,
    ["ice"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

