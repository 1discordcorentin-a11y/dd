-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/papilord.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "papilord"
POKEMON.name = "Papilord"
POKEMON.model = "models/aeris/pokemon/papilord/papilord.mdl"
POKEMON.description = "Il adore le nectar des fleurs mais n’en récolte pas lui-même. Il préfère en voler à un Apitrini."
POKEMON.tall = 0.9
POKEMON.weight = 23.3
POKEMON.hp = 135
POKEMON.type = {"insect", "air"}
POKEMON.species = "Pokémon Phalène"
POKEMON.defenses = {
    ["ice"] = false,
    ["fire"] = false,
    ["air"] = false,
    ["electrik"] = false,
    ["ground"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["plant"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

