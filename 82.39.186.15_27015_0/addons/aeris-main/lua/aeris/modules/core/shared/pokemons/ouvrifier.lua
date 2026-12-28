-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ouvrifier.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ouvrifier"
POKEMON.name = "Ouvrifier"
POKEMON.model = "models/aeris/swsh/ouvrifier.mdl"
POKEMON.description = "Même une armée de catcheurs se jetant sur son corps hyper musclé ne le ferait pas ciller."
POKEMON.tall = 1.2
POKEMON.weight = 40.0
POKEMON.hp = 142
POKEMON.type = "fight"
POKEMON.species = "Pokémon Costaud"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

