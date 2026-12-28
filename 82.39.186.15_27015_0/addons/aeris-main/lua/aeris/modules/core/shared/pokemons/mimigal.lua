-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mimigal.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mimigal"
POKEMON.name = "Mimigal"
POKEMON.model = "models/aeris/pokemon/mimigal/mimigal.mdl"
POKEMON.description = "Il tisse une toile fine mais solide pour poser des pièges et se poste dans l’attente d’une proie."
POKEMON.tall = 0.5
POKEMON.weight = 8.5
POKEMON.hp = 120
POKEMON.type = {"insect", "poison"}
POKEMON.species = "Pokémon Crache Fil"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["rock"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

