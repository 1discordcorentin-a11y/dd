-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/demanta.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "demanta"
POKEMON.name = "Démanta"
POKEMON.model = "models/aeris/swsh/demanta.mdl"
POKEMON.description = "Il ignore royalement les Rémoraid qui s’accrochent à ses nageoires pour manger les restes qu’il sème."
POKEMON.tall = 2.1
POKEMON.weight = 220.0
POKEMON.hp = 142
POKEMON.type = {"water", "air"}
POKEMON.species = "Pokémon Cervolant"
POKEMON.defenses = {
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

