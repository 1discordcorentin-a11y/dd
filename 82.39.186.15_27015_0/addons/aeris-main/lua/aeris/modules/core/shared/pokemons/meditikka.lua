-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/meditikka.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "meditikka"
POKEMON.name = "Méditikka"
POKEMON.model = "models/aeris/pokemon/meditikka/meditikka.mdl"
POKEMON.description = "Son entraînement d’ermite lui permet de léviter par le seul pouvoir de la méditation."
POKEMON.tall = 0.6
POKEMON.weight = 11.2
POKEMON.hp = 115
POKEMON.type = {"fight", "psychic"}
POKEMON.species = "Pokémon Méditation"
POKEMON.defenses = {
    ["air"] = false,
    ["fairy"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

