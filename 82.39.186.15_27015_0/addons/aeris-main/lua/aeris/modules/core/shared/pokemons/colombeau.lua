-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/colombeau.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "colombeau"
POKEMON.name = "Colombeau"
POKEMON.model = "models/aeris/swsh/colombeau.mdl"
POKEMON.description = "Aussi éloigné qu’il puisse se trouver, il parvient toujours à retourner auprès de son Dresseur."
POKEMON.tall = 0.6
POKEMON.weight = 15.0
POKEMON.hp = 131
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Sauvapigeon"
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

