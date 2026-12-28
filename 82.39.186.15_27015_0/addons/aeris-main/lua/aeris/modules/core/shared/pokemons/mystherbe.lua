-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mystherbe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mystherbe"
POKEMON.name = "Mystherbe"
POKEMON.model = "models/aeris/swsh/mystherbe.mdl"
POKEMON.description = "En journée, il plante ses pieds-racines dans le sol. La nuit, il se promène en semant des graines."
POKEMON.tall = 0.5
POKEMON.weight = 5.4
POKEMON.hp = 122
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Racine"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

