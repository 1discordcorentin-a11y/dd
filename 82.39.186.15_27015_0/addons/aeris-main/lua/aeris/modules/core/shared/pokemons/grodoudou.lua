-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grodoudou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grodoudou"
POKEMON.name = "Grodoudou"
POKEMON.model = "models/aeris/pokemon/grodoudou/grodoudou.mdl"
POKEMON.description = "Sa fourrure est d’une douceur incomparable au toucher. Il peut gonfler en aspirant de l’air."
POKEMON.tall = 1.0
POKEMON.weight = 12.0
POKEMON.hp = 170
POKEMON.type = {"neutral", "fairy"}
POKEMON.species = "Pokémon Bouboule"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["ghost"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

