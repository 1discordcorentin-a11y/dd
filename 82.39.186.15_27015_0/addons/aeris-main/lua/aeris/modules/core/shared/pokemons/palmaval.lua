-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/palmaval.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "palmaval"
POKEMON.name = "Palmaval"
POKEMON.model = "models/aeris/pokemon/palmaval/palmaval.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.8
POKEMON.weight = 61.9
POKEMON.hp = 142
POKEMON.type = {"water", "fight"}
POKEMON.species = "Danseur"
POKEMON.defenses = {
    ["psychic"] = false,
    ["fairy"] = false,
    ["air"] = false,
    ["electrik"] = false,
    ["dark"] = true,
    ["ice"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

