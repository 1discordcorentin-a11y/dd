-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/minotaupe.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "minotaupe"
POKEMON.name = "Minotaupe"
POKEMON.model = "models/aeris/swsh/minotaupe.mdl"
POKEMON.description = "Ses vrilles en acier peuvent transpercer des poutres en fer. Il est très employé dans la construction de tunnels."
POKEMON.tall = 0.7
POKEMON.weight = 40.4
POKEMON.hp = 155
POKEMON.type = {"ground", "steel"}
POKEMON.species = "Pokémon Souterrain"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["electrik"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

