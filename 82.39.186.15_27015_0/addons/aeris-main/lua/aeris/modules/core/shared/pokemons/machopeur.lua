-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/machopeur.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "machopeur"
POKEMON.name = "Machopeur"
POKEMON.model = "models/aeris/swsh/machopeur.mdl"
POKEMON.description = "Il soulève les plus lourdes charges avec plaisir et facilité. Il donne un coup de main tout en s’entraînant!"
POKEMON.tall = 1.5
POKEMON.weight = 70.5
POKEMON.hp = 140
POKEMON.type = "fight"
POKEMON.species = "Pokémon Colosse"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

