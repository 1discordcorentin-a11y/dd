-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/feuiloutan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "feuiloutan"
POKEMON.name = "Feuiloutan"
POKEMON.model = "models/aeris/pokemon/feuiloutan/feuiloutan.mdl"
POKEMON.description = "Il a un tempérament violent et se bat avec sa queue pleine d’épines. La feuille sur sa tête est très amère."
POKEMON.tall = 1.1
POKEMON.weight = 30.5
POKEMON.hp = 138
POKEMON.type = "plant"
POKEMON.species = "Pokémon Singépine"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

