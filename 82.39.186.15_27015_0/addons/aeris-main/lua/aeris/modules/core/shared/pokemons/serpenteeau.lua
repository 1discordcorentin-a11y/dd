-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/serpenteeau.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "serpenteeau"
POKEMON.name = "Serpente-Eau"
POKEMON.model = "models/aeris/pokemon/serpenteeau/serpenteeau.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 3.5
POKEMON.weight = 280.0
POKEMON.hp = 150
POKEMON.type = {"water", "dragon"}
POKEMON.species = "Paradoxe"
POKEMON.defenses = {
    ["dragon"] = false,
    ["fairy"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

