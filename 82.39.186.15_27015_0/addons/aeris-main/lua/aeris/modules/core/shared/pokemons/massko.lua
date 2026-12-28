-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/massko.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "massko"
POKEMON.name = "Massko"
POKEMON.model = "models/aeris/pokemon/massko/massko.mdl"
POKEMON.description = "Il vit dans les jungles denses. Il saute de branche en branche pour approcher de sa proie."
POKEMON.tall = 0.9
POKEMON.weight = 21.6
POKEMON.hp = 125
POKEMON.type = "plant"
POKEMON.species = "Pokémon Bois Gecko"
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

