-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/raichu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "raichu"
POKEMON.name = "Raichu"
POKEMON.model = "models/aeris/swsh/raichu.mdl"
POKEMON.description = "Il se protège des décharges grâce à sa queue qui dissipe l’électricité dans le sol."
POKEMON.tall = 0.8
POKEMON.weight = 30.0
POKEMON.hp = 130
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Souris"
POKEMON.defenses = {
    ["ground"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

