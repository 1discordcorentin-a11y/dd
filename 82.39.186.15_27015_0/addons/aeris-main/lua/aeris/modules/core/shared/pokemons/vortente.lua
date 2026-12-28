-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vortente.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vortente"
POKEMON.name = "Vortente"
POKEMON.model = "models/aeris/pokemon/vortente/vortente.mdl"
POKEMON.description = "Il s’accroche aux arbres des marais et attire ses proies avec sa salive à l’odeur enivrante."
POKEMON.tall = 1.4
POKEMON.weight = 27.0
POKEMON.hp = 137
POKEMON.type = "plant"
POKEMON.species = "Pokémon Chopinsecte"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

