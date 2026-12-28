-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/galegon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "galegon"
POKEMON.name = "Galegon"
POKEMON.model = "models/aeris/pokemon/galegon/galegon.mdl"
POKEMON.description = "Il se nourrit du minerai de fer qu’il fore. Il défend son territoire en chargeant avec son corps d’acier."
POKEMON.tall = 0.9
POKEMON.weight = 120.0
POKEMON.hp = 130
POKEMON.type = {"steel", "rock"}
POKEMON.species = "Pokémon Armurfer"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

