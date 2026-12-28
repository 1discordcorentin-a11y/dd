-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sulfura.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sulfura"
POKEMON.name = "Sulfura"
POKEMON.model = "models/aeris/pokemon/sulfura/sulfura.mdl"
POKEMON.description = "L’un des Pokémon Oiseaux légendaires. On dit que sa venue annonce l’arrivée du printemps."
POKEMON.tall = 2.0
POKEMON.weight = 60.0
POKEMON.hp = 145
POKEMON.type = {"fire", "air"}
POKEMON.species = "Pokémon Flamme"
POKEMON.defenses = {
    ["water"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

