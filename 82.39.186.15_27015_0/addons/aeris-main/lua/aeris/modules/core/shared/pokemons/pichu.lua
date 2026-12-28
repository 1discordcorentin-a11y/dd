-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/pichu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "pichu"
POKEMON.name = "Pichu"
POKEMON.model = "models/aeris/swsh/pichu.mdl"
POKEMON.description = "Les poches électriques de ses joues sont encore petites, mais risquent de l’électrocuter."
POKEMON.tall = 0.3
POKEMON.weight = 2.0
POKEMON.hp = 110
POKEMON.type = "electrik"
POKEMON.species = "Pokémon Minisouris"
POKEMON.defenses = {
    ["ground"] = false,
    ["air"] = true,
    ["electrik"] = true,
    ["steel"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

