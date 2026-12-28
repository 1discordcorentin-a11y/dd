-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ecaid.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ecaid"
POKEMON.name = "Écaïd"
POKEMON.model = "models/aeris/swsh/ecaid.mdl"
POKEMON.description = "Il se jette sur ses proies en poussant un terrible cri de guerre. Il les déchiquette ensuite avec ses poings écaillés."
POKEMON.tall = 1.2
POKEMON.weight = 47.0
POKEMON.hp = 128
POKEMON.type = {"dragon", "fight"}
POKEMON.species = "Pokémon Écailles"
POKEMON.defenses = {
    ["psychic"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["air"] = false,
    ["dark"] = true,
    ["water"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

