-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/candine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "candine"
POKEMON.name = "Candine"
POKEMON.model = "models/aeris/swsh/candine.mdl"
POKEMON.description = "Pour mieux se défendre, il a fait pousser sur son corps un calice assez solide pour résister aux coups de bec des Pokémon oiseaux."
POKEMON.tall = 0.7
POKEMON.weight = 8.2
POKEMON.hp = 126
POKEMON.type = "plant"
POKEMON.species = "Pokémon Fruit"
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

