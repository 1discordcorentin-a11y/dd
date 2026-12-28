-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/berasca.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "berasca"
POKEMON.name = "Bérasca"
POKEMON.model = "models/aeris/pokemon/berasca/berasca.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 0.3
POKEMON.weight = 3.5
POKEMON.hp = 138
POKEMON.type = {"insect", "psychic"}
POKEMON.species = "Rouleur"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["fight"] = true,
    ["psychic"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

