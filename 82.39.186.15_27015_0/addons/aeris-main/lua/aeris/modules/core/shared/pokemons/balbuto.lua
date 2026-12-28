-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/balbuto.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "balbuto"
POKEMON.name = "Balbuto"
POKEMON.model = "models/aeris/swsh/balbuto.mdl"
POKEMON.description = "Il se déplace en tournoyant sur son pied. Ce Pokémon rare fut découvert dans de vieilles ruines."
POKEMON.tall = 0.5
POKEMON.weight = 21.5
POKEMON.hp = 120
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

