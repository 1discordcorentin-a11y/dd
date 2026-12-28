-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/keldeo.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "keldeo"
POKEMON.name = "Keldeo"
POKEMON.model = "models/aeris/swsh/keldeo.mdl"
POKEMON.description = "Il projette de l’eau depuis ses sabots et se déplace ainsi à grande vitesse. Sa botte secrète est le coup de sabot."
POKEMON.tall = 1.4
POKEMON.weight = 48.5
POKEMON.hp = 146
POKEMON.type = {"water", "fight"}
POKEMON.species = "Pokémon Poulain"
POKEMON.defenses = {
    ["air"] = false,
    ["psychic"] = false,
    ["electrik"] = false,
    ["fairy"] = false,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
    ["dark"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

