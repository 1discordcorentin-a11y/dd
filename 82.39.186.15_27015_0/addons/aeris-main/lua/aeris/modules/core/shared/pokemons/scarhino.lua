-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/scarhino.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "scarhino"
POKEMON.name = "Scarhino"
POKEMON.model = "models/aeris/pokemon/scarhino/scarhino.mdl"
POKEMON.description = "Il défend vaillamment sa réserve de miel personnelle à grand renfort de coups de corne."
POKEMON.tall = 1.5
POKEMON.weight = 54.0
POKEMON.hp = 140
POKEMON.type = {"insect", "fight"}
POKEMON.species = "Pokémon Unicorne"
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

