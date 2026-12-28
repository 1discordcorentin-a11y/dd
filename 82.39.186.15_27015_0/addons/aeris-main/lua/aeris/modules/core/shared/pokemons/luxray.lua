-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/luxray.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "luxray"
POKEMON.name = "Luxray"
POKEMON.model = "models/aeris/pokemon/luxray/luxray.mdl"
POKEMON.description = "Il est capable de voir à travers les murs pour chasser des proies ou retrouver ses petits égarés."
POKEMON.tall = 1.4
POKEMON.weight = 42.0
POKEMON.hp = 140
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Brillœil"
POKEMON.defenses = {
    ["ground"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

