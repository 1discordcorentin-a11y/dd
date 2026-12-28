-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mouscoto.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mouscoto"
POKEMON.name = "Mouscoto"
POKEMON.model = "models/aeris/pokemon/mouscoto/mouscoto.mdl"
POKEMON.description = "Personne ne sait si cette Ultra-Chimère venue d’un autre monde montre ses muscles pour être admirée ou pour intimider ceux qu’elle rencontre."
POKEMON.tall = 2.4
POKEMON.weight = 333.6
POKEMON.hp = 154
POKEMON.type = {"insect", "fight"}
POKEMON.species = "Pokémon Enflé"
POKEMON.defenses = {
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = false,
    ["dark"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

