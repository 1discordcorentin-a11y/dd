-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/fortivoire.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "fortivoire"
POKEMON.name = "Fort-Ivoire"
POKEMON.model = "models/aeris/pokemon/fortivoire/fortivoire.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.2
POKEMON.weight = 320.0
POKEMON.hp = 158
POKEMON.type = {"ground", "fight"}
POKEMON.species = "Paradoxe"
POKEMON.defenses = {
    ["psychic"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["water"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

