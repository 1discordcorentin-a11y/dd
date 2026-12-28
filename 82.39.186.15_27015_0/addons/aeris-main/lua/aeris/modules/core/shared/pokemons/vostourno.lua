-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vostourno.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vostourno"
POKEMON.name = "Vostourno"
POKEMON.model = "models/aeris/swsh/vostourno.mdl"
POKEMON.description = "Ses ailes sont trop petites pour lui permettre de voler. Quand l’évolution approche, il sort lui-même de sa coquille."
POKEMON.tall = 0.5
POKEMON.weight = 9.0
POKEMON.hp = 135
POKEMON.type = {"dark", "air"}
POKEMON.species = "Pokémon Couche"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["fairy"] = false,
    ["rock"] = false,
    ["psychic"] = true,
    ["ground"] = true,
    ["plant"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

