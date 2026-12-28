-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dimoret.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dimoret"
POKEMON.name = "Dimoret"
POKEMON.model = "models/aeris/swsh/dimoret.mdl"
POKEMON.description = "L’évolution l’a rendu encore plus retors. Il communique en griffant des signes dans les pierres."
POKEMON.tall = 1.1
POKEMON.weight = 34.0
POKEMON.hp = 135
POKEMON.type = {"dark", "ice"}
POKEMON.species = "Pokémon Grifacérée"
POKEMON.defenses = {
    ["fairy"] = false,
    ["fight"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["psychic"] = true,
    ["ice"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

