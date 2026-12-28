-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crehelf.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crehelf"
POKEMON.name = "Créhelf"
POKEMON.model = "models/aeris/pokemon/crehelf/crehelf.mdl"
POKEMON.description = "Quand il prit son envol, les hommes apprirent à résoudre les problèmes. Le savoir était né."
POKEMON.tall = 0.3
POKEMON.weight = 0.3
POKEMON.hp = 138
POKEMON.type = "psychic"
POKEMON.species = "Pokémon Savoir"
POKEMON.defenses = {
    ["insect"] = false,
    ["dark"] = false,
    ["ghost"] = false,
    ["fight"] = true,
    ["psychic"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

