-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/coxy.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "coxy"
POKEMON.name = "Coxy"
POKEMON.model = "models/aeris/pokemon/coxy/coxy.mdl"
POKEMON.description = "Il est si timide qu’il ne se déplace qu’au milieu d’un essaim. Il exprime ses émotions par l’odeur."
POKEMON.tall = 1.0
POKEMON.weight = 10.8
POKEMON.hp = 120
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon 5 Étoiles"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

