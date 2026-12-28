-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rocabot.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rocabot"
POKEMON.name = "Rocabot"
POKEMON.model = "models/aeris/pokemon/rocabot/rocabot.mdl"
POKEMON.description = "Comme il s’attache facilement à son Dresseur, on le conseille souvent aux débutants, bien qu’il ait tendance à devenir plus rebelle avec l’âge."
POKEMON.tall = 0.5
POKEMON.weight = 9.2
POKEMON.hp = 122
POKEMON.type = "rock"
POKEMON.species = "Pokémon Chiot"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["ground"] = false,
    ["steel"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["air"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

