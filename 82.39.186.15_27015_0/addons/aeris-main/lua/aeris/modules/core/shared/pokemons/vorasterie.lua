-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vorasterie.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vorasterie"
POKEMON.name = "Vorastérie"
POKEMON.model = "models/aeris/swsh/vorasterie.mdl"
POKEMON.description = "Les épines sur sa tête transpercent et empoisonnent l’ennemi. Ses dix tentacules se chargent ensuite du reste."
POKEMON.tall = 0.4
POKEMON.weight = 8.0
POKEMON.hp = 125
POKEMON.type = {"poison", "water"}
POKEMON.species = "Pokémon Cruel"
POKEMON.defenses = {
    ["electrik"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

