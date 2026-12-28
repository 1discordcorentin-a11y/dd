-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/malamandre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "malamandre"
POKEMON.name = "Malamandre"
POKEMON.model = "models/aeris/swsh/malamandre.mdl"
POKEMON.description = "Curieusement, cette espèce ne compte que des femelles. Ces dernières aiment s’entourer de nombreux admirateurs Tritox mâles."
POKEMON.tall = 1.2
POKEMON.weight = 22.2
POKEMON.hp = 134
POKEMON.type = {"poison", "fire"}
POKEMON.species = "Pokémon Toxilézard"
POKEMON.defenses = {
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

