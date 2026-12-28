-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/otaria.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "otaria"
POKEMON.name = "Otaria"
POKEMON.model = "models/aeris/pokemon/otaria/otaria.mdl"
POKEMON.description = "Un habitant des icebergs. En mer, il utilise la corne sur sa tête pour briser la banquise."
POKEMON.tall = 1.1
POKEMON.weight = 90.0
POKEMON.hp = 132
POKEMON.type = "water"
POKEMON.species = "Pokémon Otarie"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

