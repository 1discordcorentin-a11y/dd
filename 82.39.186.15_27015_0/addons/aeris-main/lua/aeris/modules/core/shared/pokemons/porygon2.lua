-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/porygon2.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "porygon2"
POKEMON.name = "Porygon2"
POKEMON.model = "models/aeris/pokemon/porygon2/porygon2.mdl"
POKEMON.description = "Il a subi une mise à jour censée lui permettre d’explorer d’autres planètes... C’est un échec."
POKEMON.tall = 0.6
POKEMON.weight = 32.5
POKEMON.hp = 142
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Virtuel"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

