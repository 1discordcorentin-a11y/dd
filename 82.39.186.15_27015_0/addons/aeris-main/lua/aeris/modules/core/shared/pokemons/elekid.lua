-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/elekid.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "elekid"
POKEMON.name = "Élekid"
POKEMON.model = "models/aeris/pokemon/elekid/elekid.mdl"
POKEMON.description = "Un faible courant électrique circule entre ses cornes. Attention à ne pas y mettre la main!"
POKEMON.tall = 0.6
POKEMON.weight = 23.5
POKEMON.hp = 122
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Électrique"
POKEMON.defenses = {
    ["ground"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

