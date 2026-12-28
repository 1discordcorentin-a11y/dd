-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vipelierre.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vipelierre"
POKEMON.name = "Vipélierre"
POKEMON.model = "models/aeris/pokemon/vipelierre/vipelierre.mdl"
POKEMON.description = "Un Pokémon intelligent et très calme. Lorsqu’il a reçu suffisamment de lumière du soleil, il devient plus agile."
POKEMON.tall = 0.6
POKEMON.weight = 8.1
POKEMON.hp = 122
POKEMON.type = "plant"
POKEMON.species = "Pokémon Serpenterbe"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

