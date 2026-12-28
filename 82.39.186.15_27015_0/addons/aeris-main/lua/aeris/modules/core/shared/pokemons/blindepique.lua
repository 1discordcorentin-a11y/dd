-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/blindepique.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "blindepique"
POKEMON.name = "Blindépique"
POKEMON.model = "models/aeris/pokemon/blindepique/blindepique.mdl"
POKEMON.description = "Il est si puissant qu’il pourrait renverser un char de 50 t d’un seul assaut. Il se sert de son corps comme d’un bouclier pour protéger ses alliés."
POKEMON.tall = 1.6
POKEMON.weight = 90.0
POKEMON.hp = 144
POKEMON.type = {"plant", "fight"}
POKEMON.species = "Pokémon Épinarmure"
POKEMON.defenses = {
    ["poison"] = false,
    ["psychic"] = false,
    ["fairy"] = false,
    ["ice"] = false,
    ["dark"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

