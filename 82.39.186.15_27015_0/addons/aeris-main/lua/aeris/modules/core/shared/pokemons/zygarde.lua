-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zygarde.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zygarde"
POKEMON.name = "Zygarde"
POKEMON.model = "models/aeris/pokemon/zygarde/zygarde.mdl"
POKEMON.description = "Lorsque l’écosystème de Kalos est menacé, ce Pokémon apparaît et utilise son mystérieux pouvoir."
POKEMON.tall = 5.0
POKEMON.weight = 305.0
POKEMON.hp = 154
POKEMON.type = {"dragon", "ground"}
POKEMON.species = "Pokémon Équilibre"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["fire"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

