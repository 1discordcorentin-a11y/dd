-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/krabboss.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "krabboss"
POKEMON.name = "Krabboss"
POKEMON.model = "models/aeris/swsh/krabboss.mdl"
POKEMON.description = "Sa grande pince possède une puissance de 10 000 chevaux. Son poids la rend difficile à manier."
POKEMON.tall = 1.3
POKEMON.weight = 60.0
POKEMON.hp = 128
POKEMON.type = "water"
POKEMON.species = "Pokémon Pince"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

