-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/manaphy.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "manaphy"
POKEMON.name = "Manaphy"
POKEMON.model = "models/aeris/pokemon/manaphy/manaphy.mdl"
POKEMON.description = "Il est né avec le pouvoir incroyable de créer des liens avec n’importe quel Pokémon."
POKEMON.tall = 0.3
POKEMON.weight = 1.4
POKEMON.hp = 150
POKEMON.type = "water"
POKEMON.species = "Pokémon Voyagenmer"
POKEMON.defenses = {
    ["electrik"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

