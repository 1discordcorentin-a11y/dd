-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crocorible.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crocorible"
POKEMON.name = "Crocorible"
POKEMON.model = "models/aeris/pokemon/crocorible/crocorible.mdl"
POKEMON.description = "Il ne laisse jamais échapper ses proies. Ses mâchoires surpuissantes peuvent broyer une voiture."
POKEMON.tall = 1.5
POKEMON.weight = 96.3
POKEMON.hp = 148
POKEMON.type = {"ground", "dark"}
POKEMON.species = "Pokémon Intimidation"
POKEMON.defenses = {
    ["fairy"] = false,
    ["ice"] = false,
    ["water"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["electrik"] = true,
    ["poison"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

