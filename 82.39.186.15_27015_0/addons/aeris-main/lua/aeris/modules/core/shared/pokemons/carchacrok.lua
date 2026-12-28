-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/carchacrok.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "carchacrok"
POKEMON.name = "Carchacrok"
POKEMON.model = "models/aeris/pokemon/carchacrok/carchacrok.mdl"
POKEMON.description = "On dit que lancé à pleine vitesse, il crée des lames de vent avec ses ailes pouvant trancher un arbre."
POKEMON.tall = 1.9
POKEMON.weight = 95.0
POKEMON.hp = 154
POKEMON.type = {"dragon", "ground"}
POKEMON.species = "Pokémon Supersonic"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["fire"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

