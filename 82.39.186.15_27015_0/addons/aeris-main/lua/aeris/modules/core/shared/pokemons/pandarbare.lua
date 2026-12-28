-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pandarbare.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pandarbare"
POKEMON.name = "Pandarbare"
POKEMON.model = "models/aeris/swsh/pandarbare.mdl"
POKEMON.description = "D’un tempérament fougueux, il ne supporte pas que l’on s’en prenne aux faibles. Sa feuille lui permet de deviner les actions de l’ennemi."
POKEMON.tall = 2.1
POKEMON.weight = 136.0
POKEMON.hp = 148
POKEMON.type = {"fight", "dark"}
POKEMON.species = "Pokémon Patibulaire"
POKEMON.defenses = {
    ["fight"] = false,
    ["air"] = false,
    ["fairy"] = false,
    ["psychic"] = true,
    ["dark"] = true,
    ["rock"] = true,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

