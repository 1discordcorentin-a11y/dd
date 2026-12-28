-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/ratentif.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "ratentif"
POKEMON.name = "Ratentif"
POKEMON.model = "models/aeris/pokemon/ratentif/ratentif.mdl"
POKEMON.description = "Ils stockent à manger dans leurs bajoues et font le guet indéfiniment. Ils se font des signes en remuant la queue."
POKEMON.tall = 0.5
POKEMON.weight = 11.6
POKEMON.hp = 122
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Espion"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

