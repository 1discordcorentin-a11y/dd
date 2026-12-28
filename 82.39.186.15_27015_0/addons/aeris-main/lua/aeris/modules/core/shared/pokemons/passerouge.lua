-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/passerouge.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "passerouge"
POKEMON.name = "Passerouge"
POKEMON.model = "models/aeris/pokemon/passerouge/passerouge.mdl"
POKEMON.description = "Peu farouche, il communique avec ses congénères par un doux gazouillis et par des signaux de la queue."
POKEMON.tall = 0.3
POKEMON.weight = 1.7
POKEMON.hp = 122
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Rougegorge"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

