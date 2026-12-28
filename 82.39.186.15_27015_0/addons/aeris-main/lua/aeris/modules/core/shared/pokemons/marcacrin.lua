-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/marcacrin.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "marcacrin"
POKEMON.name = "Marcacrin"
POKEMON.model = "models/aeris/swsh/marcacrin.mdl"
POKEMON.description = "Son nez très sensible détecte champignons, Baies et sources chaudes enfouis sous la glace."
POKEMON.tall = 0.4
POKEMON.weight = 6.5
POKEMON.hp = 125
POKEMON.type = {"ice", "ground"}
POKEMON.species = "Pokémon Cochon"
POKEMON.defenses = {
    ["fight"] = false,
    ["water"] = false,
    ["fire"] = false,
    ["steel"] = false,
    ["electrik"] = true,
    ["poison"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

