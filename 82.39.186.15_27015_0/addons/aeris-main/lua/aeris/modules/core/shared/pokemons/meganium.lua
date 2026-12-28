-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/meganium.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "meganium"
POKEMON.name = "Méganium"
POKEMON.model = "models/aeris/pokemon/meganium/meganium.mdl"
POKEMON.description = "Son souffle a l’incroyable capacité de ranimer les plantes et les fleurs flétries."
POKEMON.tall = 1.8
POKEMON.weight = 100.5
POKEMON.hp = 140
POKEMON.type = "plant"
POKEMON.species = "Pokémon Herbe"
POKEMON.defenses = {
    ["air"] = false,
    ["ice"] = false,
    ["poison"] = false,
    ["insect"] = false,
    ["plant"] = true,
    ["electrik"] = true,
    ["water"] = true,
    ["ground"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

