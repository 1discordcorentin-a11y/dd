-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/relicanth.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "relicanth"
POKEMON.name = "Relicanth"
POKEMON.model = "models/aeris/pokemon/relicanth/relicanth.mdl"
POKEMON.description = "Un Pokémon rare aperçu lors d’une exploration sous-marine. Il n’a pas évolué depuis 100 millions d’années."
POKEMON.tall = 1.0
POKEMON.weight = 23.4
POKEMON.hp = 150
POKEMON.type = {"water", "rock"}
POKEMON.species = "Pokémon Longévité"
POKEMON.defenses = {
    ["electrik"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["plant"] = false,
    ["ice"] = true,
    ["air"] = true,
    ["neutral"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

