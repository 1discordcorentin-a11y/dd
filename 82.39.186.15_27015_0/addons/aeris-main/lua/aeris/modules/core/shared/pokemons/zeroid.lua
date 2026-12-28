-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zeroid.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zeroid"
POKEMON.name = "Zéroïd"
POKEMON.model = "models/aeris/pokemon/zeroid/zeroid.mdl"
POKEMON.description = "L’une des mystérieuses Ultra-Chimères. On l’aurait vue parasiter des gens en pleine rue, les rendant extrêmement violents."
POKEMON.tall = 1.2
POKEMON.weight = 55.5
POKEMON.hp = 154
POKEMON.type = {"rock", "poison"}
POKEMON.species = "Pokémon Parasite"
POKEMON.defenses = {
    ["steel"] = false,
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["fairy"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

