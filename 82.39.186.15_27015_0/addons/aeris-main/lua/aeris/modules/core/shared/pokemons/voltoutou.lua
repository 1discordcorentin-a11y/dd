-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/voltoutou.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "voltoutou"
POKEMON.name = "Voltoutou"
POKEMON.model = "models/aeris/swsh/voltoutou.mdl"
POKEMON.description = "Lorsqu’il court, on peut voir de l’électricité se former à la base de sa queue. Ce Pokémon est très populaire auprès des bergers de Galar."
POKEMON.tall = 0.3
POKEMON.weight = 13.5
POKEMON.hp = 130
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Chiot"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

