-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/larmeleon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "larmeleon"
POKEMON.name = "Larméléon"
POKEMON.model = "models/aeris/swsh/larmeleon.mdl"
POKEMON.description = "Quand il a peur, il pleure des larmes contenant une substance lacrymogène d’une puissance équivalente à celle de cent oignons."
POKEMON.tall = 0.3
POKEMON.weight = 4.0
POKEMON.hp = 125
POKEMON.type = "water"
POKEMON.species = "Pokémon Lézard’Eau"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

