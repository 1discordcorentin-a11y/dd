-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/seleroc.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "seleroc"
POKEMON.name = "Séléroc"
POKEMON.model = "models/aeris/swsh/seleroc.mdl"
POKEMON.description = "On suppose qu’il est lié au cycle lunaire, car il ne sort que les soirs de pleine lune."
POKEMON.tall = 1.0
POKEMON.weight = 168.0
POKEMON.hp = 145
POKEMON.type = {"rock", "psychic"}
POKEMON.species = "Pokémon Météorite"
POKEMON.defenses = {
    ["ghost"] = false,
    ["dark"] = false,
    ["water"] = false,
    ["insect"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["psychic"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

