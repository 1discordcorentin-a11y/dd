-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/kirlia.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "kirlia"
POKEMON.name = "Kirlia"
POKEMON.model = "models/aeris/swsh/kirlia.mdl"
POKEMON.description = "Quand il sent la joie de son Dresseur, il se met à danser, débordant d’énergie."
POKEMON.tall = 0.8
POKEMON.weight = 20.2
POKEMON.hp = 119
POKEMON.type = {"psychic", "fairy"}
POKEMON.species = "Pokémon Émotion"
POKEMON.defenses = {
    ["ghost"] = false,
    ["poison"] = false,
    ["steel"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

