-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/limonde.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "limonde"
POKEMON.name = "Limonde"
POKEMON.model = "models/aeris/swsh/limonde.mdl"
POKEMON.description = "Sa peau est si dure qu’il peut se faire piétiner par un sumo sans rien sentir. Il sourit en émettant de l’électricité."
POKEMON.tall = 0.7
POKEMON.weight = 11.0
POKEMON.hp = 154
POKEMON.type = {"ground", "electrik"}
POKEMON.species = "Pokémon Piège"
POKEMON.defenses = {
    ["ice"] = false,
    ["ground"] = false,
    ["water"] = false,
    ["plant"] = false,
    ["electrik"] = true,
    ["rock"] = true,
    ["air"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

