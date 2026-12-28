-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tutafeh.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tutafeh"
POKEMON.name = "Tutafeh"
POKEMON.model = "models/aeris/swsh/tutafeh.mdl"
POKEMON.description = "Le motif de son masque est son visage quand il était humain. Parfois, il le regarde et se met à pleurer."
POKEMON.tall = 0.5
POKEMON.weight = 1.5
POKEMON.hp = 119
POKEMON.type = "ghost"
POKEMON.species = "Pokémon Âme"
POKEMON.defenses = {
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

