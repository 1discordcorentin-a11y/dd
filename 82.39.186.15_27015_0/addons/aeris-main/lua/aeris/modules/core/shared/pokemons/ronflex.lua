-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ronflex.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ronflex"
POKEMON.name = "Ronflex"
POKEMON.model = "models/aeris/swsh/ronflex.mdl"
POKEMON.description = "Une fois le ventre plein, il est trop amorphe pour lever le petit doigt. Sautez sur son ventre!"
POKEMON.tall = 2.1
POKEMON.weight = 460.0
POKEMON.hp = 180
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Pionceur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

