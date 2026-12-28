-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/koraidon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "koraidon"
POKEMON.name = "Koraidon"
POKEMON.model = "models/aeris/pokemon/koraidon/koraidon.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.5
POKEMON.weight = 303.0
POKEMON.hp = 150
POKEMON.type = {"fight", "dragon"}
POKEMON.species = "Paradoxe"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["psychic"] = false,
    ["dragon"] = false,
    ["insect"] = true,
    ["fire"] = true,
    ["dark"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

