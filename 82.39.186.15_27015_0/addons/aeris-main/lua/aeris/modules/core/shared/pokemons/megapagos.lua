-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/megapagos.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "megapagos"
POKEMON.name = "Mégapagos"
POKEMON.model = "models/aeris/pokemon/megapagos/megapagos.mdl"
POKEMON.description = "Il vit sur terre et en mer. Ses bras surpuissants peuvent percer des trous dans la coque des paquebots."
POKEMON.tall = 1.2
POKEMON.weight = 81.0
POKEMON.hp = 137
POKEMON.type = {"water", "rock"}
POKEMON.species = "Pokémon Tortantique"
POKEMON.defenses = {
    ["plant"] = false,
    ["ground"] = false,
    ["fight"] = false,
    ["electrik"] = false,
    ["neutral"] = true,
    ["poison"] = true,
    ["ice"] = true,
    ["air"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

