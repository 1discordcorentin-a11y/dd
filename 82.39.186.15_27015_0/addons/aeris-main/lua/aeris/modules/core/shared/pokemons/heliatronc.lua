-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/pokemons/heliatronc.lua
Aeris.Config = Aeris.Config or {}
Aeris.Config.Pokemons = Aeris.Config.Pokemons or {}

local POKEMON = {}
POKEMON.id = "heliatronc"
POKEMON.name = "Héliatronc"
POKEMON.model = "models/aeris/pokemon/heliatronc/heliatronc.mdl"
POKEMON.description = "Les rayons du soleil lui donnent de l’énergie. Il est connu pour migrer vers les régions ensoleillées."
POKEMON.tall = 0.8
POKEMON.weight = 8.5
POKEMON.hp = 138
POKEMON.type = "plant"
POKEMON.species = "Pokémon Soleil"
POKEMON.defenses = {
    ["poison"] = false,
    ["ice"] = false,
    ["insect"] = false,
    ["air"] = false,
    ["plant"] = true,
    ["water"] = true,
    ["ground"] = true,
    ["electrik"] = true,
}

Aeris.Config.Pokemons[POKEMON.id] = POKEMON

