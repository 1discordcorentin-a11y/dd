-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lixy.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lixy"
POKEMON.name = "Lixy"
POKEMON.model = "models/aeris/pokemon/lixy/lixy.mdl"
POKEMON.description = "Ses muscles génèrent un courant électrique lorsqu’ils travaillent. Il s’illumine en cas de danger."
POKEMON.tall = 0.5
POKEMON.weight = 9.5
POKEMON.hp = 122
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Flash"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

