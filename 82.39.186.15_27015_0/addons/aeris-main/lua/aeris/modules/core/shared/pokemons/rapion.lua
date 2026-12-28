-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rapion.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rapion"
POKEMON.name = "Rapion"
POKEMON.model = "models/aeris/swsh/rapion.mdl"
POKEMON.description = "Il saisit sa proie avec les pinces de sa queue et lui injecte un poison. Il peut survivre un an sans manger."
POKEMON.tall = 0.8
POKEMON.weight = 12.0
POKEMON.hp = 120
POKEMON.type = {"poison", "insect"}
POKEMON.species = "Pokémon Scorpion"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fire"] = false,
    ["rock"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

