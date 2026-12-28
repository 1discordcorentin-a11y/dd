-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ceriflor.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ceriflor"
POKEMON.name = "Ceriflor"
POKEMON.model = "models/aeris/swsh/ceriflor.mdl"
POKEMON.description = "Sous un grand soleil, il ouvre ses pétales pour en absorber les rayons."
POKEMON.tall = 0.5
POKEMON.weight = 9.3
POKEMON.hp = 135
POKEMON.type = "plant"
POKEMON.species = "Pokémon Floraison"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

