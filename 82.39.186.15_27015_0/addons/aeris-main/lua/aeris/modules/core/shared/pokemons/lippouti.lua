-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/lippouti.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "lippouti"
POKEMON.name = "Lippouti"
POKEMON.model = "models/aeris/pokemon/lippouti/lippouti.mdl"
POKEMON.description = "Il goûte à tout du bout des lèvres. Elles gardent en mémoire ses goûts et ses dégoûts."
POKEMON.tall = 0.4
POKEMON.weight = 6.0
POKEMON.hp = 122
POKEMON.type = {"ice", "psychic"}
POKEMON.species = "Pokémon Bisou"
POKEMON.defenses = {
    ["dark"] = false,
    ["insect"] = false,
    ["fire"] = false,
    ["steel"] = false,
    ["ice"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

