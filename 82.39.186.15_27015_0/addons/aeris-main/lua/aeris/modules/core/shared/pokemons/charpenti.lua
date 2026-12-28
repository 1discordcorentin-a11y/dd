-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/charpenti.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "charpenti"
POKEMON.name = "Charpenti"
POKEMON.model = "models/aeris/swsh/charpenti.mdl"
POKEMON.description = "Il combat avec une poutre. Quand il en arrive à transporter de lourds madriers sans problème, l’évolution est proche."
POKEMON.tall = 0.6
POKEMON.weight = 12.5
POKEMON.hp = 138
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

