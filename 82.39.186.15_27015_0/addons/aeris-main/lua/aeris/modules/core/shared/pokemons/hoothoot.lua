-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/hoothoot.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "hoothoot"
POKEMON.name = "Hoothoot"
POKEMON.model = "models/aeris/swsh/hoothoot.mdl"
POKEMON.description = "Il hulule chaque jour à la même heure. Dans certaines cultures, il incarne la sagesse."
POKEMON.tall = 0.7
POKEMON.weight = 21.2
POKEMON.hp = 130
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Hibou"
POKEMON.defenses = {
    ["ice"] = false,
    ["rock"] = false,
    ["electrik"] = false,
    ["ghost"] = true,
    ["ground"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

