-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/solgaleo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "solgaleo"
POKEMON.name = "Solgaleo"
POKEMON.model = "models/aeris/swsh/solgaleo.mdl"
POKEMON.description = "Il viendrait d’un autre monde. Tout son corps émet une puissante lumière qui peut changer la nuit la plus noire en un jour radieux."
POKEMON.tall = 3.4
POKEMON.weight = 230.0
POKEMON.hp = 168
POKEMON.type = {"psychic", "steel"}
POKEMON.species = "Pokémon Halo Solaire"
POKEMON.defenses = {
    ["ghost"] = false,
    ["fire"] = false,
    ["dark"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["air"] = true,
    ["ice"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

