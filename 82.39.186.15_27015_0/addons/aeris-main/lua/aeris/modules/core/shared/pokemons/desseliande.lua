-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/desseliande.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "desseliande"
POKEMON.name = "Desséliande"
POKEMON.model = "models/aeris/swsh/desseliande.mdl"
POKEMON.description = "Commande aux autres arbres. Il emprisonne jusqu’à la fin de leurs jours les humains qui abîment la forêt."
POKEMON.tall = 1.5
POKEMON.weight = 71.0
POKEMON.hp = 142
POKEMON.type = {"ghost", "plant"}
POKEMON.species = "Pokémon Vieillarbre"
POKEMON.defenses = {
    ["dark"] = false,
    ["ice"] = false,
    ["air"] = false,
    ["fire"] = false,
    ["fight"] = true,
    ["neutral"] = true,
    ["plant"] = true,
    ["water"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

