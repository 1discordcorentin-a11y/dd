-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/wushours.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "wushours"
POKEMON.name = "Wushours"
POKEMON.model = "models/aeris/pokemon/wushours/wushours.mdl"
POKEMON.description = "Il suit un entraînement rigoureux pour parfaire ses techniques. La forme de son évolution dépend des capacités qu’il a assimilées."
POKEMON.tall = 0.6
POKEMON.weight = 12.0
POKEMON.hp = 130
POKEMON.type = "fight"
POKEMON.species = "Pokémon Kung-fu"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

