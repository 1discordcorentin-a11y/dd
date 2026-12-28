-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ludicolo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ludicolo"
POKEMON.name = "Ludicolo"
POKEMON.model = "models/aeris/swsh/ludicolo.mdl"
POKEMON.description = "Ses muscles se tonifient au son d’une musique entraînante. Il ne peut pas s’empêcher de danser."
POKEMON.tall = 1.5
POKEMON.weight = 55.0
POKEMON.hp = 140
POKEMON.type = {"water", "plant"}
POKEMON.species = "Pokémon Insouciant"
POKEMON.defenses = {
    ["air"] = false,
    ["poison"] = false,
    ["insect"] = false,
    ["water"] = true,
    ["ground"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

