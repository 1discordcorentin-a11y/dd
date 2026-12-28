-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/makuhita.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "makuhita"
POKEMON.name = "Makuhita"
POKEMON.model = "models/aeris/pokemon/makuhita/makuhita.mdl"
POKEMON.description = "Il fortifie son corps en fonçant sur des arbres épais. Son nid est entouré d’arbres abattus."
POKEMON.tall = 1.0
POKEMON.weight = 86.4
POKEMON.hp = 136
POKEMON.type = "fight"
POKEMON.species = "Pokémon Tenace"
POKEMON.defenses = {
    ["air"] = false,
    ["fairy"] = false,
    ["psychic"] = false,
    ["rock"] = true,
    ["dark"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

