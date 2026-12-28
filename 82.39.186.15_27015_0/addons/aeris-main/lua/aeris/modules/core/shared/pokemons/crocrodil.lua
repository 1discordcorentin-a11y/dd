-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/crocrodil.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "crocrodil"
POKEMON.name = "Crocrodil"
POKEMON.model = "models/aeris/pokemon/crocrodil/crocrodil.mdl"
POKEMON.description = "Quand il mord, il ne lâche pas prise avant que ses crocs se brisent. Ils repoussent par la suite."
POKEMON.tall = 1.1
POKEMON.weight = 25.0
POKEMON.hp = 132
POKEMON.type = "water"
POKEMON.species = "Pokémon Mâchoire"
POKEMON.defenses = {
    ["plant"] = false,
    ["electrik"] = false,
    ["steel"] = true,
    ["water"] = true,
    ["ice"] = true,
    ["fire"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

