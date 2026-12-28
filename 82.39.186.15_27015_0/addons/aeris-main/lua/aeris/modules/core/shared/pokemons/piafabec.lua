-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/piafabec.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "piafabec"
POKEMON.name = "Piafabec"
POKEMON.model = "models/aeris/pokemon/piafabec/piafabec.mdl"
POKEMON.description = "Il fait battre vigoureusement ses petites ailes pour voler et cherche à manger dans l’herbe avec le bec."
POKEMON.tall = 0.3
POKEMON.weight = 2.0
POKEMON.hp = 120
POKEMON.type = {"neutral", "air"}
POKEMON.species = "Pokémon Minoiseau"
POKEMON.defenses = {
    ["ice"] = false,
    ["electrik"] = false,
    ["rock"] = false,
    ["ground"] = true,
    ["ghost"] = true,
    ["plant"] = true,
    ["insect"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

