-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kaorine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kaorine"
POKEMON.name = "Kaorine"
POKEMON.model = "models/aeris/swsh/kaorine.mdl"
POKEMON.description = "Une ancienne figurine d’argile qui s’est animée suite à son exposition à un rayon de lumière étrange."
POKEMON.tall = 1.5
POKEMON.weight = 108.0
POKEMON.hp = 130
POKEMON.type = {"ground", "psychic"}
POKEMON.species = "Pokémon Poupargile"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["water"] = false,
    ["insect"] = false,
    ["electrik"] = true,
    ["fight"] = true,
    ["poison"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

