-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/regidrago.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "regidrago"
POKEMON.name = "Regidrago"
POKEMON.model = "models/aeris/pokemon/regidrago/regidrago.mdl"
POKEMON.description = "Une théorie stipule que ses bras ont la forme de la tête d’un Pokémon Dragon des temps anciens, mais aucune preuve ne l’atteste."
POKEMON.tall = 2.1
POKEMON.weight = 200.0
POKEMON.hp = 200
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Boule Dragon"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["electrik"] = true,
    ["fire"] = true,
    ["water"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

