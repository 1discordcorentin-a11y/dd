-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/tritox.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "tritox"
POKEMON.name = "Tritox"
POKEMON.model = "models/aeris/swsh/tritox.mdl"
POKEMON.description = "Il consume ses fluides corporels pour générer un gaz toxique qui étourdit ses ennemis. Il ne lui reste alors qu’à les achever."
POKEMON.tall = 0.6
POKEMON.weight = 4.8
POKEMON.hp = 124
POKEMON.type = {"poison", "fire"}
POKEMON.species = "Pokémon Toxilézard"
POKEMON.defenses = {
    ["water"] = false,
    ["psychic"] = false,
    ["ground"] = false,
    ["rock"] = false,
    ["poison"] = true,
    ["fairy"] = true,
    ["fight"] = true,
    ["ice"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

