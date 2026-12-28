-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/papinox.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "papinox"
POKEMON.name = "Papinox"
POKEMON.model = "models/aeris/pokemon/papinox/papinox.mdl"
POKEMON.description = "Il disperse un nuage de poudre toxique à chaque coup d’aile. Il aime les feuilles d’arbres urbains."
POKEMON.tall = 1.2
POKEMON.weight = 31.6
POKEMON.hp = 130
POKEMON.type = {"insect", "poison"}
POKEMON.species = "Pokémon Papipoison"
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

