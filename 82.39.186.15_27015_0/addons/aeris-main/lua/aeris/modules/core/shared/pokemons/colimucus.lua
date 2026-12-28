-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/colimucus.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "colimucus"
POKEMON.name = "Colimucus"
POKEMON.model = "models/aeris/swsh/colimucus.mdl"
POKEMON.description = "Il repousse ses ennemis en sécrétant un fluide qui dissout tout ce qu’il touche. Suite à une dégénérescence de ses yeux, il est aveugle."
POKEMON.tall = 0.8
POKEMON.weight = 17.5
POKEMON.hp = 134
POKEMON.type = "dragon"
POKEMON.species = "Pokémon Mollusque"
POKEMON.defenses = {
    ["ice"] = false,
    ["dragon"] = false,
    ["fairy"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["fire"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

