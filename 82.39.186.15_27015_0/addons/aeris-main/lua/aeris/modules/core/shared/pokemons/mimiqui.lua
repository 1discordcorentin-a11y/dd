-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/mimiqui.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "mimiqui"
POKEMON.name = "Mimiqui"
POKEMON.model = "models/aeris/swsh/mimiqui.mdl"
POKEMON.description = "Sa véritable apparence est inconnue. Les chercheurs qui ont vu sous son déguisement sont littéralement morts de peur."
POKEMON.tall = 0.2
POKEMON.weight = 0.7
POKEMON.hp = 128
POKEMON.type = {"ghost", "fairy"}
POKEMON.species = "Pokémon Fantômasque"
POKEMON.defenses = {
    ["ghost"] = false,
    ["steel"] = false,
    ["neutral"] = true,
    ["dragon"] = true,
    ["fight"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

