-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/terhal.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "terhal"
POKEMON.name = "Terhal"
POKEMON.model = "models/aeris/pokemon/terhal/terhal.mdl"
POKEMON.description = "Il dégage un champ magnétique opposé à celui de la terre, ce qui lui permet de léviter."
POKEMON.tall = 0.6
POKEMON.weight = 95.2
POKEMON.hp = 120
POKEMON.type = {"steel", "psychic"}
POKEMON.species = "Pokémon Boulefer"
POKEMON.defenses = {
    ["fire"] = false,
    ["ground"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["poison"] = true,
    ["neutral"] = true,
    ["psychic"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

