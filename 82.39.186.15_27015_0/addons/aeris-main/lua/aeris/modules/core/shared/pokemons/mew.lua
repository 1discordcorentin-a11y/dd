-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mew.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mew"
POKEMON.name = "Mew"
POKEMON.model = "models/aeris/swsh/mew.mdl"
POKEMON.description = "Nombre de scientifiques voient en lui l’ancêtre des Pokémon car il maîtrise toutes leurs capacités."
POKEMON.tall = 0.4
POKEMON.weight = 4.0
POKEMON.hp = 150
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Nouveau"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["insect"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

