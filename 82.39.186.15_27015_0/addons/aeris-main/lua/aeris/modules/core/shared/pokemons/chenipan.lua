-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chenipan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chenipan"
POKEMON.name = "Chenipan"
POKEMON.model = "models/aeris/swsh/chenipan.mdl"
POKEMON.description = "Ses antennes rouges libèrent une puanteur qui repousse l’ennemi. Il grandit par mues régulières."
POKEMON.tall = 0.3
POKEMON.weight = 2.9
POKEMON.hp = 122
POKEMON.type = "insect"
POKEMON.species = "Pokémon Ver"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["rock"] = false,
    ["fight"] = true,
    ["ground"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

