-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/dunaconda.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "dunaconda"
POKEMON.name = "Dunaconda"
POKEMON.model = "models/aeris/swsh/dunaconda.mdl"
POKEMON.description = "Il peut expulser 100 kg de sable de ses narines en compressant tout son corps. Quand il est à court de sable, il a tendance à se dérober."
POKEMON.tall = 3.8
POKEMON.weight = 65.5
POKEMON.hp = 136
POKEMON.type = "ground"
POKEMON.species = "Pokémon Serpensable"
POKEMON.defenses = {
    ["plant"] = false,
    ["water"] = false,
    ["ice"] = false,
    ["electrik"] = true,
    ["poison"] = true,
    ["rock"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

