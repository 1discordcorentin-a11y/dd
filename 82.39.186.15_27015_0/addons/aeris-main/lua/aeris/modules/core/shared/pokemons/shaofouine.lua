-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/shaofouine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "shaofouine"
POKEMON.name = "Shaofouine"
POKEMON.model = "models/aeris/pokemon/shaofouine/shaofouine.mdl"
POKEMON.description = "Il se sert des poils de ses pattes antérieures comme de fouets. Ses coups ultrarapides sont invisibles à l’œil nu."
POKEMON.tall = 1.4
POKEMON.weight = 35.5
POKEMON.hp = 132
POKEMON.type = "fight"
POKEMON.species = "Pokémon Art Martial"
POKEMON.defenses = {
    ["psychic"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["insect"] = true,
    ["dark"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

