-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/cryptero.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "cryptero"
POKEMON.name = "Cryptéro"
POKEMON.model = "models/aeris/swsh/cryptero.mdl"
POKEMON.description = "On dit qu’il parcourt toujours le même itinéraire parce qu’il a gardé la mémoire de la ville antique qu’il protégeait."
POKEMON.tall = 1.4
POKEMON.weight = 14.0
POKEMON.hp = 136
POKEMON.type = {"psychic", "air"}
POKEMON.species = "Pokémon Similoiseau"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["psychic"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

