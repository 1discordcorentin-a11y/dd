-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bastiodon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bastiodon"
POKEMON.name = "Bastiodon"
POKEMON.model = "models/aeris/pokemon/bastiodon/bastiodon.mdl"
POKEMON.description = "En groupe, ils protègent leurs petits en formant autour d’eux une impénétrable muraille."
POKEMON.tall = 1.3
POKEMON.weight = 149.5
POKEMON.hp = 130
POKEMON.type = {"rock", "steel"}
POKEMON.species = "Pokémon Bouclier"
POKEMON.defenses = {
    ["water"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["air"] = true,
    ["ice"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

