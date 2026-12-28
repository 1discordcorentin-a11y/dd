-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/badabouin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "badabouin"
POKEMON.name = "Badabouin"
POKEMON.model = "models/aeris/swsh/badabouin.mdl"
POKEMON.description = "Les Badabouin qui parviennent à suivre le rythme le plus effréné avec leurs deux bâtons sont les plus respectés par leurs camarades."
POKEMON.tall = 0.7
POKEMON.weight = 14.0
POKEMON.hp = 135
POKEMON.type = "plant"
POKEMON.species = "Pokémon Percussions"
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

