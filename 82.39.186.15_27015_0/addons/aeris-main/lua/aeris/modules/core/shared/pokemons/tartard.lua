-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tartard.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tartard"
POKEMON.name = "Tartard"
POKEMON.model = "models/aeris/pokemon/tartard/tartard.mdl"
POKEMON.description = "Il possède de sacrés biscoteaux. Il peut parcourir sans relâche l’Océan Pacifique."
POKEMON.tall = 1.3
POKEMON.weight = 54.0
POKEMON.hp = 145
POKEMON.type = {"water", "fight"}
POKEMON.species = "Pokémon Têtard"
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

