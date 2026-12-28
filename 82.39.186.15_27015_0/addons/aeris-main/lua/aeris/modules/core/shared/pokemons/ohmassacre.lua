-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ohmassacre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ohmassacre"
POKEMON.name = "Ohmassacre"
POKEMON.model = "models/aeris/pokemon/ohmassacre/ohmassacre.mdl"
POKEMON.description = "Il peut sortir de l’eau à la force de ses bras pour attraper des proies sur la rive. Il retourne à l’eau en un instant."
POKEMON.tall = 2.1
POKEMON.weight = 80.5
POKEMON.hp = 142
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Électrophore"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

