-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mascaiman.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mascaiman"
POKEMON.name = "Mascaïman"
POKEMON.model = "models/aeris/pokemon/mascaiman/mascaiman.mdl"
POKEMON.description = "Il vit dans le sable des déserts. Le sable chauffé par le soleil empêche son corps de refroidir."
POKEMON.tall = 0.7
POKEMON.weight = 15.2
POKEMON.hp = 125
POKEMON.type = {"ground", "dark"}
POKEMON.species = "Pokémon Croco Sable"
POKEMON.defenses = {
    ["fairy"] = false,
    ["ice"] = false,
    ["water"] = false,
    ["insect"] = false,
    ["psychic"] = true,
    ["electrik"] = true,
    ["poison"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

