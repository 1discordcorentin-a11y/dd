-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/seviper.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "seviper"
POKEMON.name = "Séviper"
POKEMON.model = "models/aeris/pokemon/seviper/seviper.mdl"
POKEMON.description = "Le rival historique de Mangriff. Il affûte la lame de sa queue  sur les rochers avant le combat."
POKEMON.tall = 2.7
POKEMON.weight = 52.5
POKEMON.hp = 136
POKEMON.type = "poison"
POKEMON.species = "Pokémon Serpacroc"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

