-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/grotichon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "grotichon"
POKEMON.name = "Grotichon"
POKEMON.model = "models/aeris/pokemon/grotichon/grotichon.mdl"
POKEMON.description = "Quand le feu dans son corps s’embrase, sa vitesse et son agilité augmentent. En cas d’urgence, il crache de la fumée."
POKEMON.tall = 1.0
POKEMON.weight = 55.5
POKEMON.hp = 145
POKEMON.type = {"fire", "fight"}
POKEMON.species = "Pokémon Cochon Feu"
POKEMON.defenses = {
    ["air"] = false,
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["dark"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

