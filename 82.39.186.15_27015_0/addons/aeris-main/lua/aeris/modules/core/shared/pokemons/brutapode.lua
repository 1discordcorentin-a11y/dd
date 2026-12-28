-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/brutapode.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "brutapode"
POKEMON.name = "Brutapode"
POKEMON.model = "models/aeris/pokemon/brutapode/brutapode.mdl"
POKEMON.description = "Il accule l’ennemi par ses mouvements rapides et l’attaque avec ses cornes. Il ne s’arrête qu’au coup de grâce."
POKEMON.tall = 2.5
POKEMON.weight = 200.5
POKEMON.hp = 130
POKEMON.type = {"insect", "poison"}
POKEMON.species = "Pokémon Mégaplopode"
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

