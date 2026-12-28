-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mandrillon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mandrillon"
POKEMON.name = "Mandrillon"
POKEMON.model = "models/aeris/pokemon/mandrillon/mandrillon.mdl"
POKEMON.description = "Son corps contient des hectolitres de poison. Il fait partie de ces créatures que l’on nomme « Ultra-Chimères »."
POKEMON.tall = 3.6
POKEMON.weight = 150.0
POKEMON.hp = 136
POKEMON.type = {"poison", "dragon"}
POKEMON.species = "Pokémon Vénépic"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fight"] = true,
    ["water"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

