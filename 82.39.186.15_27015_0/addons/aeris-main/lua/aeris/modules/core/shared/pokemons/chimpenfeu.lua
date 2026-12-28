-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/chimpenfeu.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "chimpenfeu"
POKEMON.name = "Chimpenfeu"
POKEMON.model = "models/aeris/pokemon/chimpenfeu/chimpenfeu.mdl"
POKEMON.description = "Il contrôle habilement l’intensité de la flamme de sa queue pour tenir ses adversaires à distance."
POKEMON.tall = 0.9
POKEMON.weight = 22.0
POKEMON.hp = 132
POKEMON.type = {"fire", "fight"}
POKEMON.species = "Pokémon Garnement"
POKEMON.defenses = {
    ["air"] = false,
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["dark"] = true,
    ["ice"] = true,
    ["insect"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

