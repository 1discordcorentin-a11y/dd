-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sablaireau.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sablaireau"
POKEMON.name = "Sablaireau"
POKEMON.model = "models/aeris/pokemon/sablaireau/sablaireau.mdl"
POKEMON.description = "Il se met en boule pour percuter l’ennemi. Ses épines aiguisées font beaucoup de dégâts."
POKEMON.tall = 1.0
POKEMON.weight = 29.5
POKEMON.hp = 138
POKEMON.type = "ground"
POKEMON.species = "Pokémon Souris"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

