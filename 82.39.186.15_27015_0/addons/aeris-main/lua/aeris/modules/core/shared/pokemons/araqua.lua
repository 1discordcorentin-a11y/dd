-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/araqua.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "araqua"
POKEMON.name = "Araqua"
POKEMON.model = "models/aeris/swsh/araqua.mdl"
POKEMON.description = "Il lui arrive d’aller chercher sa nourriture sur la terre ferme. Sa bulle lui sert alors aussi bien à respirer qu’à protéger sa tête molle."
POKEMON.tall = 0.3
POKEMON.weight = 4.0
POKEMON.hp = 119
POKEMON.type = {"water", "insect"}
POKEMON.species = "Pokémon Aquabulle"
POKEMON.defenses = {
    ["air"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ice"] = true,
    ["water"] = true,
    ["fight"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

