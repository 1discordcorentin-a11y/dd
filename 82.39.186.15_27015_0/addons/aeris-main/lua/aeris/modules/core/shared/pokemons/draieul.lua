-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/draieul.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "draieul"
POKEMON.name = "Draïeul"
POKEMON.model = "models/aeris/swsh/draieul.mdl"
POKEMON.description = "C’est une bonne pâte de nature, mais si par malheur il s’énerve, il peut détruire tout ce qui l’entoure de son souffle puissant."
POKEMON.tall = 3.0
POKEMON.weight = 185.0
POKEMON.hp = 139
POKEMON.type = {"neutral", "dragon"}
POKEMON.species = "Pokémon Nonchalant"
POKEMON.defenses = {
    ["fight"] = false,
    ["ice"] = false,
    ["fairy"] = false,
    ["dragon"] = false,
    ["ghost"] = true,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

