-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dracolosse.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dracolosse"
POKEMON.name = "Dracolosse"
POKEMON.model = "models/aeris/pokemon/dracolosse/dracolosse.mdl"
POKEMON.description = "On raconte qu’il vit quelque part en mer. Il guide les équipages naufragés jusqu’à la terre ferme."
POKEMON.tall = 2.2
POKEMON.weight = 210.0
POKEMON.hp = 146
POKEMON.type = {"dragon", "air"}
POKEMON.species = "Pokémon Dragon"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

