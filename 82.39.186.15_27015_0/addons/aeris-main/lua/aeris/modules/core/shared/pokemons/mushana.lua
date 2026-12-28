-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mushana.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mushana"
POKEMON.name = "Mushana"
POKEMON.model = "models/aeris/swsh/mushana.mdl"
POKEMON.description = "La fumée qui sort de son front contient les rêves de nombreuses personnes et ceux de nombreux Pokémon."
POKEMON.tall = 1.1
POKEMON.weight = 60.5
POKEMON.hp = 158
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Rêveur"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

