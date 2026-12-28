-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/katagami.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "katagami"
POKEMON.name = "Katagami"
POKEMON.model = "models/aeris/pokemon/katagami/katagami.mdl"
POKEMON.description = "Une Ultra-Chimère venue de l’Ultra-Brèche. Elle ne semble pas agressive, bien que son corps tout entier soit une arme tranchante."
POKEMON.tall = 0.3
POKEMON.weight = 0.1
POKEMON.hp = 130
POKEMON.type = {"plant", "steel"}
POKEMON.species = "Pokémon Battô"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

