-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/irefoudre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "irefoudre"
POKEMON.name = "Ire-Foudre"
POKEMON.model = "models/aeris/pokemon/irefoudre/irefoudre.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 5.2
POKEMON.weight = 480.0
POKEMON.hp = 162
POKEMON.type = {"electrik", "dragon"}
POKEMON.species = "Paradoxe"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["ground"] = false,
    ["fairy"] = false,
    ["water"] = true,
    ["fire"] = true,
    ["air"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

