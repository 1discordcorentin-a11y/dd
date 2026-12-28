-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/toudoudou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "toudoudou"
POKEMON.name = "Toudoudou"
POKEMON.model = "models/aeris/pokemon/toudoudou/toudoudou.mdl"
POKEMON.description = "Son corps est doux et élastique. Quand il commence à rebondir, on ne peut plus l’arrêter."
POKEMON.tall = 0.3
POKEMON.weight = 1.0
POKEMON.hp = 145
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

