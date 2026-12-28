-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/bibichut.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "bibichut"
POKEMON.name = "Bibichut"
POKEMON.model = "models/aeris/swsh/bibichut.mdl"
POKEMON.description = "La protubérance sur sa tête lui permet de percevoir les émotions des êtres vivants. Il n’accorde sa confiance qu’aux gens calmes."
POKEMON.tall = 0.4
POKEMON.weight = 3.4
POKEMON.hp = 121
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Calme"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

