-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/farfuret.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "farfuret"
POKEMON.name = "Farfuret"
POKEMON.model = "models/aeris/swsh/farfuret.mdl"
POKEMON.description = "Ce Pokémon rusé agit parfois en équipe pour voler des œufs, l’un d’entre eux faisant diversion."
POKEMON.tall = 0.9
POKEMON.weight = 28.0
POKEMON.hp = 128
POKEMON.type = {"dark", "ice"}
POKEMON.species = "Pokémon Grifacérée"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["psychic"] = true,
    ["ice"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

