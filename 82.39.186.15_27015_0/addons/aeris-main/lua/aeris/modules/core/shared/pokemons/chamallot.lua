-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chamallot.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chamallot"
POKEMON.name = "Chamallot"
POKEMON.model = "models/aeris/pokemon/chamallot/chamallot.mdl"
POKEMON.description = "Son dos bossu renferme une lave bouillonnante. Elle refroidit par temps de pluie, ce qui le ralentit."
POKEMON.tall = 0.7
POKEMON.weight = 24.0
POKEMON.hp = 130
POKEMON.type = {"fire", "ground"}
POKEMON.species = "Pokémon Engourdi"
POKEMON.defenses = {
    ["water"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["fairy"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

