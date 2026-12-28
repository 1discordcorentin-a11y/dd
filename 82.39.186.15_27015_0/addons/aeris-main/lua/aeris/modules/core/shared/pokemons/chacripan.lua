-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chacripan.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chacripan"
POKEMON.name = "Chacripan"
POKEMON.model = "models/aeris/swsh/chacripan.mdl"
POKEMON.description = "Il vole les gens pour le plaisir, mais il est tellement mignon que ses victimes finissent toujours par lui pardonner."
POKEMON.tall = 0.4
POKEMON.weight = 10.1
POKEMON.hp = 120
POKEMON.type = "dark"
POKEMON.species = "Pokémon Scélérat"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

