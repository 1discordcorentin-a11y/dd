-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/vacilys.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "vacilys"
POKEMON.name = "Vacilys"
POKEMON.model = "models/aeris/pokemon/vacilys/vacilys.mdl"
POKEMON.description = "Vit dans les hauts-fonds des mers chaudes. Il déterre sa proie du sable quand la marée se retire."
POKEMON.tall = 1.5
POKEMON.weight = 60.4
POKEMON.hp = 143
POKEMON.type = {"rock", "plant"}
POKEMON.species = "Pokémon Bernacle"
POKEMON.defenses = {
    ["fight"] = false,
    ["steel"] = false,
    ["insect"] = false,
    ["ice"] = false,
    ["neutral"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

