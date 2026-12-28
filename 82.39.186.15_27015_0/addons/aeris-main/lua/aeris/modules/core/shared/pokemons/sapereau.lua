-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sapereau.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sapereau"
POKEMON.name = "Sapereau"
POKEMON.model = "models/aeris/swsh/sapereau.mdl"
POKEMON.description = "Ses larges oreilles lui permettent de creuser des terriers. Il est capable de forer sans s’arrêter pendant toute une nuit."
POKEMON.tall = 0.4
POKEMON.weight = 5.0
POKEMON.hp = 119
POKEMON.type = "neutral"
POKEMON.species = "Pokémon Fouisseur"
POKEMON.defenses = {
    ["fight"] = false,
    ["ghost"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

