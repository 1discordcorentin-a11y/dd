-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/astronelle.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "astronelle"
POKEMON.name = "Astronelle"
POKEMON.model = "models/aeris/swsh/astronelle.mdl"
POKEMON.description = "Il est renommé pour son intelligence. Son gros cerveau est un indicateur de la puissance de ses pouvoirs psychiques."
POKEMON.tall = 0.4
POKEMON.weight = 40.8
POKEMON.hp = 130
POKEMON.type = {"insect", "psychic"}
POKEMON.species = "Pokémon Sept Points"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["fight"] = true,
    ["psychic"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

