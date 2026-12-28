-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ixon.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ixon"
POKEMON.name = "Ixon"
POKEMON.model = "models/aeris/swsh/ixon.mdl"
POKEMON.description = "Il possède une puissance vocale remarquable. On appelle Blocage sa technique qui consiste à intimider l’ennemi avec son cri guttural."
POKEMON.tall = 1.6
POKEMON.weight = 46.0
POKEMON.hp = 146
POKEMON.type = {"dark", "neutral"}
POKEMON.species = "Pokémon Barrage"
POKEMON.defenses = {
    ["fight"] = false,
    ["insect"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["ghost"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

