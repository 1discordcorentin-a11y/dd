-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/galifeu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "galifeu"
POKEMON.name = "Galifeu"
POKEMON.model = "models/aeris/pokemon/galifeu/galifeu.mdl"
POKEMON.description = "Ce maître du coup de pied peut donner 10 coups par seconde. Ses cris aigus intimident l’ennemi."
POKEMON.tall = 0.9
POKEMON.weight = 19.5
POKEMON.hp = 130
POKEMON.type = {"fire", "fight"}
POKEMON.species = "Pokémon Poulet"
POKEMON.defenses = {
    ["air"] = false,
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["dark"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

