-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/jirachi.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "jirachi"
POKEMON.name = "Jirachi"
POKEMON.model = "models/aeris/swsh/jirachi.mdl"
POKEMON.description = "On raconte qu’une fois tous les mille ans, il a la capacité d’exaucer tous les vœux durant une semaine."
POKEMON.tall = 0.3
POKEMON.weight = 1.1
POKEMON.hp = 150
POKEMON.type = {"steel", "psychic"}
POKEMON.species = "Pokémon Souhait"
POKEMON.defenses = {
    ["ghost"] = false,
    ["fire"] = false,
    ["dark"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["air"] = true,
    ["ice"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

