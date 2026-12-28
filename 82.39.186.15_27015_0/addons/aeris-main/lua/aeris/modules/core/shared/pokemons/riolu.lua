-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/riolu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "riolu"
POKEMON.name = "Riolu"
POKEMON.model = "models/aeris/swsh/riolu.mdl"
POKEMON.description = "Il a la faculté unique de visualiser les émotions telles que la joie ou la colère sous forme d’ondes."
POKEMON.tall = 0.7
POKEMON.weight = 20.2
POKEMON.hp = 120
POKEMON.type = "fight"
POKEMON.species = "Pokémon Émanation"
POKEMON.defenses = {
    ["air"] = false,
    ["fairy"] = false,
    ["psychic"] = false,
    ["rock"] = true,
    ["dark"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

