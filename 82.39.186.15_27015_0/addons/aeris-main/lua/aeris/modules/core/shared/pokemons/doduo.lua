-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/doduo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "doduo"
POKEMON.name = "Doduo"
POKEMON.model = "models/aeris/pokemon/doduo/doduo.mdl"
POKEMON.description = "Ses deux cerveaux semblent communiquer leurs émotions grâce à un lien télépathique."
POKEMON.tall = 1.4
POKEMON.weight = 39.2
POKEMON.hp = 118
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Duoiseau"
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

