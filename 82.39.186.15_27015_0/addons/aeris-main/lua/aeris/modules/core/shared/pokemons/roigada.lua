-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/roigada.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "roigada"
POKEMON.name = "Roigada"
POKEMON.model = "models/aeris/pokemon/roigada/roigada.mdl"
POKEMON.description = "La morsure de Kokiyas a fait de lui un génie dont l’intelligence rivalise avec celle d’un prix Nobel."
POKEMON.tall = 2.0
POKEMON.weight = 79.5
POKEMON.hp = 148
POKEMON.type = {"water", "psychic"}
POKEMON.species = "Pokémon Royal"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["electrik"] = false,
    ["plant"] = false,
    ["psychic"] = true,
    ["ice"] = true,
    ["water"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

