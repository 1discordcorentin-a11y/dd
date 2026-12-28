-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/steelix.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "steelix"
POKEMON.name = "Steelix"
POKEMON.model = "models/aeris/swsh/steelix.mdl"
POKEMON.description = "On pense que son corps s’est transformé à cause du fer contenu dans la terre dont il se nourrit."
POKEMON.tall = 9.2
POKEMON.weight = 400.0
POKEMON.hp = 138
POKEMON.type = {"steel", "ground"}
POKEMON.species = "Pokémon Serpenfer"
POKEMON.defenses = {
    ["fire"] = false,
    ["water"] = false,
    ["fight"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["electrik"] = true,
    ["air"] = true,
    ["neutral"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

