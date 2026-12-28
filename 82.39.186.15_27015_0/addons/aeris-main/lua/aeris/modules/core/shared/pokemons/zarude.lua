-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/zarude.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "zarude"
POKEMON.name = "Zarude"
POKEMON.model = "models/aeris/pokemon/zarude/zarude.mdl"
POKEMON.description = "Ils vivent en groupe dans la jungle, où les autres Pokémon les craignent à cause de leur nature agressive."
POKEMON.tall = 1.8
POKEMON.weight = 70.0
POKEMON.hp = 152
POKEMON.type = {"dark", "plant"}
POKEMON.species = "Pokémon Vilain Singe"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["poison"] = false,
    ["fight"] = false,
    ["psychic"] = true,
    ["ghost"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

