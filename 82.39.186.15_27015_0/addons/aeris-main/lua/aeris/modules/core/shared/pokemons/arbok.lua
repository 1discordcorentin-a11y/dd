-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/arbok.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "arbok"
POKEMON.name = "Arbok"
POKEMON.model = "models/aeris/pokemon/arbok/arbok.mdl"
POKEMON.description = "Il utilise la marque sur son ventre pour intimider l’ennemi. Il étouffe l’ennemi pétrifié par la peur."
POKEMON.tall = 3.5
POKEMON.weight = 65.0
POKEMON.hp = 130
POKEMON.type = "poison"
POKEMON.species = "Pokémon Cobra"
POKEMON.defenses = {
    ["psychic"] = false,
    ["ground"] = false,
    ["poison"] = true,
    ["fight"] = true,
    ["insect"] = true,
    ["fairy"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

