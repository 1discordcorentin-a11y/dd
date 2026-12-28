-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/scalpion.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "scalpion"
POKEMON.name = "Scalpion"
POKEMON.model = "models/aeris/swsh/scalpion.mdl"
POKEMON.description = "Tout son corps est fait de lames. Si une lame s’émousse, il va l’aiguiser contre une pierre au bord d’une rivière."
POKEMON.tall = 0.5
POKEMON.weight = 10.2
POKEMON.hp = 122
POKEMON.type = {"dark", "steel"}
POKEMON.species = "Pokémon Coupant"
POKEMON.defenses = {
    ["fight"] = false,
    ["fire"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["psychic"] = true,
    ["neutral"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

