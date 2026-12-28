-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/genesect.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "genesect"
POKEMON.name = "Genesect"
POKEMON.model = "models/aeris/pokemon/genesect/genesect.mdl"
POKEMON.description = "Il y a 300 millions d’années, il était craint comme l’ultime prédateur. Il a été modifié par la Team Plasma."
POKEMON.tall = 1.5
POKEMON.weight = 82.5
POKEMON.hp = 136
POKEMON.type = {"insect", "steel"}
POKEMON.species = "Pokémon Paléozoïque"
POKEMON.defenses = {
    ["fire"] = false,
    ["poison"] = true,
    ["ice"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

