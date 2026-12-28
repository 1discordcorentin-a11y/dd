-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tutankafer.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tutankafer"
POKEMON.name = "Tutankafer"
POKEMON.model = "models/aeris/swsh/tutankafer.mdl"
POKEMON.description = "Il paraît qu’il avale les gens et les transforme en momies. Il adore manger des lingots d’or."
POKEMON.tall = 1.7
POKEMON.weight = 76.5
POKEMON.hp = 129
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Cercueil"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

