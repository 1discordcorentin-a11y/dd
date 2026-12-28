-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/gromago.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "gromago"
POKEMON.name = "Gromago"
POKEMON.model = "models/aeris/pokemon/gromago/gromago.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 1.2
POKEMON.weight = 30.0
POKEMON.hp = 144
POKEMON.type = {"steel", "ghost"}
POKEMON.species = "Trésor Animé"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

