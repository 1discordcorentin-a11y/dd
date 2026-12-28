-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/effleche.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "effleche"
POKEMON.name = "Efflèche"
POKEMON.model = "models/aeris/swsh/effleche.mdl"
POKEMON.description = "Légèrement vaniteux, il aime prendre soin de ses ailes quand il en a le temps. Il refuse parfois de se battre si ses plumes sont trop sales."
POKEMON.tall = 0.7
POKEMON.weight = 16.0
POKEMON.hp = 139
POKEMON.type = {"plant", "air"}
POKEMON.species = "Pokémon Plum’acérée"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["ground"] = true,
    ["plant"] = true,
    ["water"] = true,
    ["fight"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

