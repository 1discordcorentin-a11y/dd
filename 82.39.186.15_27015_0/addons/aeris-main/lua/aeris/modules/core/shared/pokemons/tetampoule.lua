-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tetampoule.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tetampoule"
POKEMON.name = "Têtampoule"
POKEMON.model = "models/aeris/pokemon/tetampoule/tetampoule.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.3
POKEMON.weight = 0.4
POKEMON.hp = 130
POKEMON.type = "electrik"
POKEMON.species = "Électêtard"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

