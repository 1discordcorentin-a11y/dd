-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/charmilly.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "charmilly"
POKEMON.name = "Charmilly"
POKEMON.model = "models/aeris/swsh/charmilly.mdl"
POKEMON.description = "Il offre aux Dresseurs auxquels il accorde toute sa confiance des Baies décorées avec de la crème."
POKEMON.tall = 0.3
POKEMON.weight = 0.5
POKEMON.hp = 132
POKEMON.type = "fairy"
POKEMON.species = "Pokémon Crème"
POKEMON.defenses = {
    ["steel"] = false,
    ["poison"] = false,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

