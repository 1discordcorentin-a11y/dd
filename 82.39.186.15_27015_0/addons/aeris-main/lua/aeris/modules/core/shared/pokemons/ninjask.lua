-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ninjask.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ninjask"
POKEMON.name = "Ninjask"
POKEMON.model = "models/aeris/swsh/ninjask.mdl"
POKEMON.description = "Il bouge si vite que l’œil a parfois du mal à le suivre. Ils se regroupent près de la sève des arbres."
POKEMON.tall = 0.8
POKEMON.weight = 12.0
POKEMON.hp = 130
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon Ninja"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

