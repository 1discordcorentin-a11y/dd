-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sonistrelle.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sonistrelle"
POKEMON.name = "Sonistrelle"
POKEMON.model = "models/aeris/swsh/sonistrelle.mdl"
POKEMON.description = "Il apprécie les grottes les plus sombres. Ses grandes oreilles lui permettent de générer des ultrasons d’une fréquence de 200 000 Hz."
POKEMON.tall = 0.5
POKEMON.weight = 8.0
POKEMON.hp = 120
POKEMON.type = {"air", "dragon"}
POKEMON.species = "Pokémon Ondes"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

