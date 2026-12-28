-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/rozbouton.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "rozbouton"
POKEMON.name = "Rozbouton"
POKEMON.model = "models/aeris/swsh/rozbouton.mdl"
POKEMON.description = "Il est sensible aux variations de température et on dit qu’il fleurit quand il sent la chaleur du soleil."
POKEMON.tall = 0.2
POKEMON.weight = 1.2
POKEMON.hp = 120
POKEMON.type = {"plant", "poison"}
POKEMON.species = "Pokémon Bourgeon"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["psychic"] = false,
    ["fairy"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

