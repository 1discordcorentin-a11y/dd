-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/poichigeon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "poichigeon"
POKEMON.name = "Poichigeon"
POKEMON.model = "models/aeris/swsh/poichigeon.mdl"
POKEMON.description = "Il n’est pas très malin et un peu distrait, mais beaucoup de Dresseurs l’apprécient pour son caractère affectueux et sa bonne volonté."
POKEMON.tall = 0.3
POKEMON.weight = 2.1
POKEMON.hp = 125
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Tipigeon"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

