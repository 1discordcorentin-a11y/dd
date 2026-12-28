-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/motisma.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "motisma"
POKEMON.name = "Motisma"
POKEMON.model = "models/aeris/swsh/motisma.mdl"
POKEMON.description = "Son corps parcouru d’électricité lui permet de prendre le contrôle de certains appareils ménagers."
POKEMON.tall = 0.3
POKEMON.weight = 0.3
POKEMON.hp = 125
POKEMON.type = {"electrik", "ghost"}
POKEMON.species = "Pokémon Plasma"
POKEMON.defenses = {
    ["ground"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["poison"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

