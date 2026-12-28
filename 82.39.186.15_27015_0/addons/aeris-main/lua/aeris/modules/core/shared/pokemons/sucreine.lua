-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/sucreine.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "sucreine"
POKEMON.name = "Sucreine"
POKEMON.model = "models/aeris/swsh/sucreine.mdl"
POKEMON.description = "Spécialiste du coup de pied bien placé, ce Pokémon prend un malin plaisir à savater ses ennemis au sol en riant aux éclats."
POKEMON.tall = 1.2
POKEMON.weight = 21.4
POKEMON.hp = 136
POKEMON.type = "plant"
POKEMON.species = "Pokémon Fruit"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

