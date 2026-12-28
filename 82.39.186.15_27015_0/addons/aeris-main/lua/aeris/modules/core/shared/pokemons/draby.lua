-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/draby.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "draby"
POKEMON.name = "Draby"
POKEMON.model = "models/aeris/pokemon/draby/draby.mdl"
POKEMON.description = "Il rêve de pouvoir voler un jour. Pour l’heure, il s’entraîne en sautant du haut des falaises."
POKEMON.tall = 0.6
POKEMON.weight = 42.1
POKEMON.hp = 122
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Tête de Roc"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

