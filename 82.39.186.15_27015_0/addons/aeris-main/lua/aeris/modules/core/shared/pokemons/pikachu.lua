-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pikachu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pikachu"
POKEMON.name = "Pikachu"
POKEMON.model = "models/aeris/swsh/pikachu.mdl"
POKEMON.description = "Il lui arrive de remettre d’aplomb un Pikachu allié en lui envoyant une décharge électrique."
POKEMON.tall = 0.4
POKEMON.weight = 6.0
POKEMON.hp = 118
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Souris"
POKEMON.defenses = {
    ["ground"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

