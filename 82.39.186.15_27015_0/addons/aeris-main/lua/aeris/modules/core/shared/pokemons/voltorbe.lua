-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/voltorbe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "voltorbe"
POKEMON.name = "Voltorbe"
POKEMON.model = "models/aeris/pokemon/voltorbe/voltorbe.mdl"
POKEMON.description = "Il ressemble à une Poké Ball. Ce Pokémon dangereux peut exploser ou s’électrifier au toucher."
POKEMON.tall = 0.5
POKEMON.weight = 10.4
POKEMON.hp = 120
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Balle"
POKEMON.defenses = {
    ["ground"] = false,
    ["steel"] = true,
    ["electrik"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

