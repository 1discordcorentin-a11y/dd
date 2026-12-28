-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/barloche.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "barloche"
POKEMON.name = "Barloche"
POKEMON.model = "models/aeris/swsh/barloche.mdl"
POKEMON.description = "Son corps glissant est difficile à attraper. On dit qu’il a été créé dans de la boue solidifiée."
POKEMON.tall = 0.4
POKEMON.weight = 1.9
POKEMON.hp = 125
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

