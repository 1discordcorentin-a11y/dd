-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/carvanha.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "carvanha"
POKEMON.name = "Carvanha"
POKEMON.model = "models/aeris/pokemon/carvanha/carvanha.mdl"
POKEMON.description = "Il attaque en banc quand on menace son territoire. Ses dents aiguisées peuvent couler un navire."
POKEMON.tall = 0.8
POKEMON.weight = 20.8
POKEMON.hp = 122
POKEMON.type = {"water", "dark"}
POKEMON.species = "Pokémon Féroce"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["electrik"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["ice"] = true,
    ["ghost"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

