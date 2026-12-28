-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kyurem.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kyurem"
POKEMON.name = "Kyurem"
POKEMON.model = "models/aeris/swsh/kyurem.mdl"
POKEMON.description = "Son corps produit une énergie à très basse température, mais le souffle  glacé qu’il exhale l’a gelé lui-même."
POKEMON.tall = 3.0
POKEMON.weight = 325.0
POKEMON.hp = 162
POKEMON.type = {"dragon", "ice"}
POKEMON.species = "Pokémon Frontière"
POKEMON.defenses = {
    ["fight"] = false,
    ["dragon"] = false,
    ["rock"] = false,
    ["fairy"] = false,
    ["electrik"] = true,
    ["water"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

