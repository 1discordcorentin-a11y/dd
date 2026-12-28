-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/khelocrok.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "khelocrok"
POKEMON.name = "Khélocrok"
POKEMON.model = "models/aeris/swsh/khelocrok.mdl"
POKEMON.description = "Il a pour habitude de mordre tout ce qui lui passe sous les yeux. On raconte qu’il fait cela parce que ses incisives qui poussent le démangent."
POKEMON.tall = 0.3
POKEMON.weight = 8.5
POKEMON.hp = 125
POKEMON.type = "water"
POKEMON.species = "Pokémon Mordillage"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

