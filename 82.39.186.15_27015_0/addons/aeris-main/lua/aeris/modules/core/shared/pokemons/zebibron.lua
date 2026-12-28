-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zebibron.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zebibron"
POKEMON.name = "Zébibron"
POKEMON.model = "models/aeris/pokemon/zebibron/zebibron.mdl"
POKEMON.description = "Leur crinière scintille quand ils lâchent une décharge électrique. Ils se servent de ces scintillements pour communiquer."
POKEMON.tall = 0.8
POKEMON.weight = 29.8
POKEMON.hp = 122
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Étincélec"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

