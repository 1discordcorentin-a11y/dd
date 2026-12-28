-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/barbicha.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "barbicha"
POKEMON.name = "Barbicha"
POKEMON.model = "models/aeris/swsh/barbicha.mdl"
POKEMON.description = "Il défend férocement son territoire en déclenchant des secousses terribles."
POKEMON.tall = 0.9
POKEMON.weight = 23.6
POKEMON.hp = 155
POKEMON.type = {"water", "ground"}
POKEMON.species = "Pokémon Barbillon"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = true,
    ["steel"] = true,
    ["poison"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

