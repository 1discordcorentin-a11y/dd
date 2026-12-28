-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pelagesable.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pelagesable"
POKEMON.name = "Pelage-Sablé"
POKEMON.model = "models/aeris/pokemon/pelagesable/pelagesable.mdl"
POKEMON.description = "Pas de description disponible."
POKEMON.tall = 2.3
POKEMON.weight = 60.0
POKEMON.hp = 142
POKEMON.type = {"electrik", "ground"}
POKEMON.species = "Paradoxe"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["ground"] = false,
    ["electrik"] = true,
    ["steel"] = true,
    ["poison"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

