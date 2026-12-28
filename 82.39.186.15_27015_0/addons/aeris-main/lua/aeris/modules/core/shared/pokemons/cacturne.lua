-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cacturne.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cacturne"
POKEMON.name = "Cacturne"
POKEMON.model = "models/aeris/pokemon/cacturne/cacturne.mdl"
POKEMON.description = "Il sort la nuit pour chasser. Il traque les proies épuisées après une journée dans le désert."
POKEMON.tall = 1.3
POKEMON.weight = 77.4
POKEMON.hp = 135
POKEMON.type = {"plant", "dark"}
POKEMON.species = "Pokémon Épouvantail"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["poison"] = false,
    ["fight"] = false,
    ["psychic"] = true,
    ["ghost"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

