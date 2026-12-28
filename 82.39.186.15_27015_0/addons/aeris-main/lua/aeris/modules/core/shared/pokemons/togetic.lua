-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/togetic.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "togetic"
POKEMON.name = "Togetic"
POKEMON.model = "models/aeris/swsh/togetic.mdl"
POKEMON.description = "Il parcourt le monde pour distribuer de la joie aux êtres bons."
POKEMON.tall = 0.6
POKEMON.weight = 3.2
POKEMON.hp = 128
POKEMON.type = {"fairy", "air"}
POKEMON.species = "Pokémon Bonheur"
POKEMON.defenses = {
    ["ice"] = false,
    ["poison"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["dragon"] = true,
    ["ground"] = true,
    ["plant"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

