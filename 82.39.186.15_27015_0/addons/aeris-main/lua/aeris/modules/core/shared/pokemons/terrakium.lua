-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/terrakium.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "terrakium"
POKEMON.name = "Terrakium"
POKEMON.model = "models/aeris/swsh/terrakium.mdl"
POKEMON.description = "Il a combattu les humains pour protéger les Pokémon ayant perdu leur foyer à cause de leurs guerres fratricides."
POKEMON.tall = 1.9
POKEMON.weight = 260.0
POKEMON.hp = 146
POKEMON.type = {"rock", "fight"}
POKEMON.species = "Pokémon Grotte"
POKEMON.defenses = {
    ["psychic"] = false,
    ["fairy"] = false,
    ["fight"] = false,
    ["water"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["dark"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

