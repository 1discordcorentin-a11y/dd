-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/axoloto.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "axoloto"
POKEMON.name = "Axoloto"
POKEMON.model = "models/aeris/swsh/axoloto.mdl"
POKEMON.description = "Sur la terre ferme, il couvre son corps d’un fluide toxique qui le protège de la déshydratation."
POKEMON.tall = 0.4
POKEMON.weight = 8.5
POKEMON.hp = 128
POKEMON.type = {"water", "ground"}
POKEMON.species = "Pokémon Poisson"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = true,
    ["steel"] = true,
    ["poison"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

