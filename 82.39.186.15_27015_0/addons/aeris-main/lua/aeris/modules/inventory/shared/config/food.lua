-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/inventory/shared/config/food.lua
Aeris.Items = Aeris.Items or {}

Aeris.Items["berry-juice"] = {
    name = "Jus de Baie",
    description = "Un jus de baie frais et savoureux.",
    icon = "aeris/items/berry-juice.png",
    category = "food",
    rarity = 3,

    useType = "food",
    useData = {
        hunger = 30,
    },
}

Aeris.Items["fresh-water"] = {
    name = "Eau Fraîche",
    description = "Une eau fraîche et hydratante.",
    icon = "aeris/items/fresh-water.png",
    category = "food",
    rarity = 1,
    
    useType = "food",
    useData = {
        hunger = 30,
    },
}

Aeris.Items["coconut"] = {
    name = "Noix de Coco",
    description = "Une noix de coco tombée d'un palmier. Sa chair cale bien.",
    icon = "aeris/items/berry-juice.png",
    category = "food",
    rarity = 1,

    world = {
        model = "models/props_junk/watermelon01.mdl",
        material = "models/props_foliage/tree_deciduous_01a_trunk",
        color = Color(255, 190, 130),
        scale = 0.75,
        radius = 5.5,
    },

    useType = "food",
    useData = {
        hunger = 15,
    },
}

Aeris.Items["anguille_electrique"] = {
    name = "Loupio",
    icon = "aeris/pokemons/loupio.png",
    rarity = 3,
    description = "Un Loupio pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["baracuda"] = {
    name = "Wailord",
    icon = "aeris/pokemons/wailord.png",
    rarity = 5,
    description = "Un Wailord pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["carpkoi"] = {
    name = "Hypocéan",
    icon = "aeris/pokemons/hypocean.png",
    rarity = 4,
    description = "Un Hypocéan pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["espadon"] = {
    name = "Magicarpe",
    icon = "aeris/pokemons/magicarpe.png",
    rarity = 1,
    description = "Un Magicarpe pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["murene"] = {
    name = "Barpau",
    icon = "aeris/pokemons/barpau.png",
    rarity = 1,
    description = "Un Barpau pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_globe_fugu"] = {
    name = "Ptitard",
    icon = "aeris/pokemons/ptitard.png",
    rarity = 1,
    description = "Un Ptitard pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_archer"] = {
    name = "Tentacool",
    icon = "aeris/pokemons/tentacool.png",
    rarity = 1,
    description = "Un Tentacool pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_balon_multicolore"] = {
    name = "Milobellus",
    icon = "aeris/pokemons/milobellus.png",
    rarity = 5,
    description = "Un Milobellus pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_cube"] = {
    name = "Relicanth",
    icon = "aeris/pokemons/relicanth.png",
    rarity = 4,
    description = "Un Relicanth pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_dragon_asiatique"] = {
    name = "Léviator",
    icon = "aeris/pokemons/leviator.png",
    rarity = 5,
    description = "Un Léviator pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_feu"] = {
    name = "Écayon",
    icon = "aeris/pokemons/ecayon.png",
    rarity = 1,
    description = "Un Écayon pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_fou"] = {
    name = "Lokhlass",
    icon = "aeris/pokemons/lokhlass.png",
    rarity = 5,
    description = "Un Lokhlass pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_lanterne"] = {
    name = "Lanturn",
    icon = "aeris/pokemons/lanturn.png",
    rarity = 4,
    description = "Un Lanturn pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_ombre"] = {
    name = "Démanta",
    icon = "aeris/pokemons/demanta.png",
    rarity = 4,
    description = "Un Démanta pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_perroquet"] = {
    name = "Froussardine",
    icon = "aeris/pokemons/froussardine.png",
    rarity = 1,
    description = "Un Froussardine pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_pierre"] = {
    name = "Qwilfish",
    icon = "aeris/pokemons/qwilfish.png",
    rarity = 3,
    description = "Un Qwilfish pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_requin"] = {
    name = "Sharpedo",
    icon = "aeris/pokemons/sharpedo.png",
    rarity = 4,
    description = "Un Sharpedo pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["poisson_tambour"] = {
    name = "Rémoraid",
    icon = "aeris/pokemons/remoraid.png",
    rarity = 3,
    description = "Un Rémoraid pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["raie_manta"] = {
    name = "Barbicha",
    icon = "aeris/pokemons/barbicha.png",
    rarity = 3,
    description = "Un Barbicha pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["thon_rouge"] = {
    name = "Carvanha",
    icon = "aeris/pokemons/carvanha.png",
    rarity = 3,
    description = "Un Carvanha pêché à la canne. Le marchand de Pokémon aquatiques le rachète.",
    category = "farming",
}

Aeris.Items["aguav"] = {
    name = "Baie Gowav",
    icon = "aeris/items/Nourriture/aguav.png",
    rarity = 3,
    description = "Une baie acidulée au goût rafraîchissant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["apicot"] = {
    name = "Baie Abriko",
    icon = "aeris/items/Nourriture/apicot.png",
    rarity = 4,
    description = "Une baie rare à la saveur douce et fruitée.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["aspear"] = {
    name = "Baie Willia",
    icon = "aeris/items/Nourriture/aspear.png",
    rarity = 1,
    description = "Une baie fraîche au goût légèrement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["babiri"] = {
    name = "Baie Babiri",
    icon = "aeris/items/Nourriture/babiri.png",
    rarity = 3,
    description = "Une baie au goût acidulé, appréciée des gourmands.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["belue"] = {
    name = "Baie Myrte",
    icon = "aeris/items/Nourriture/belue.png",
    rarity = 3,
    description = "Une baie bleuâtre au goût sucré, difficile à faire mûrir.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["bluk"] = {
    name = "Baie Remu",
    icon = "aeris/items/Nourriture/bluk.png",
    rarity = 1,
    description = "Une petite baie bleue au goût légèrement amer.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["charti"] = {
    name = "Baie Charti",
    icon = "aeris/items/Nourriture/charti.png",
    rarity = 3,
    description = "Une baie robuste au goût légèrement terreux.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["cheri"] = {
    name = "Baie Ceriz",
    icon = "aeris/items/Nourriture/cheri.png",
    rarity = 1,
    description = "Une baie rouge vif au goût sucré et juteux.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["chesto"] = {
    name = "Baie Maron",
    icon = "aeris/items/Nourriture/chesto.png",
    rarity = 1,
    description = "Une baie brune au goût amer et revigorant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["chilan"] = {
    name = "Baie Pocp",
    icon = "aeris/items/Nourriture/chilan.png",
    rarity = 3,
    description = "Une baie douce au goût délicatement épicé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["chople"] = {
    name = "Baie Pomroz",
    icon = "aeris/items/Nourriture/chople.png",
    rarity = 3,
    description = "Une baie ferme au goût légèrement piquant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["coba"] = {
    name = "Baie Cobaba",
    icon = "aeris/items/Nourriture/coba.png",
    rarity = 3,
    description = "Une baie légère au goût frais et aérien.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["colbur"] = {
    name = "Baie Lampou",
    icon = "aeris/items/Nourriture/colbur.png",
    rarity = 3,
    description = "Une baie sombre au goût profond et amer.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["cornn"] = {
    name = "Baie Siam",
    icon = "aeris/items/Nourriture/cornn.png",
    rarity = 2,
    description = "Une baie au goût amer, appréciée des connaisseurs.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["custap"] = {
    name = "Baie Chérim",
    icon = "aeris/items/Nourriture/custap.png",
    rarity = 5,
    description = "Une baie précieuse au goût sucré et fondant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["durin"] = {
    name = "Baie Durin",
    icon = "aeris/items/Nourriture/durin.png",
    rarity = 3,
    description = "Une baie réputée pour être la plus acide de toutes.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["enigma"] = {
    name = "Baie Enigma",
    icon = "aeris/items/Nourriture/enigma.png",
    rarity = 5,
    description = "Une baie mystérieuse au goût étrangement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["figy"] = {
    name = "Baie Figuy",
    icon = "aeris/items/Nourriture/figy.png",
    rarity = 3,
    description = "Une baie épicée au goût intense et revigorant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["ganlon"] = {
    name = "Baie Lingan",
    icon = "aeris/items/Nourriture/ganlon.png",
    rarity = 4,
    description = "Une baie rare à la texture ferme et au goût doux.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["golden-nanab"] = {
    name = "Baie Nanab Dorée",
    icon = "aeris/items/Nourriture/golden-nanab.png",
    rarity = 5,
    description = "Une baie Nanab dorée d'une rareté exceptionnelle.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["golden-pinap"] = {
    name = "Baie Nanana Dorée",
    icon = "aeris/items/Nourriture/golden-pinap.png",
    rarity = 5,
    description = "Une baie Nanana dorée d'une rareté exceptionnelle.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["golden-razz"] = {
    name = "Baie Framby Dorée",
    icon = "aeris/items/Nourriture/golden-razz.png",
    rarity = 5,
    description = "Une baie Framby dorée d'une rareté exceptionnelle.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["grepa"] = {
    name = "Baie Kébia",
    icon = "aeris/items/Nourriture/grepa.png",
    rarity = 2,
    description = "Une baie acidulée au goût vif et rafraîchissant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["haban"] = {
    name = "Baie Picra",
    icon = "aeris/items/Nourriture/haban.png",
    rarity = 3,
    description = "Une baie piquante au goût brûlant et épicé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["hondew"] = {
    name = "Baie Lonme",
    icon = "aeris/items/Nourriture/hondew.png",
    rarity = 2,
    description = "Une baie douce au goût délicatement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["iapapa"] = {
    name = "Baie Papaya",
    icon = "aeris/items/Nourriture/iapapa.png",
    rarity = 3,
    description = "Une baie sucrée au goût tropical et juteux.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["jaboca"] = {
    name = "Baie Jaboca",
    icon = "aeris/items/Nourriture/jaboca.png",
    rarity = 5,
    description = "Une baie rare au goût amer et corsé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["kasib"] = {
    name = "Baie Junpin",
    icon = "aeris/items/Nourriture/kasib.png",
    rarity = 3,
    description = "Une baie pâle au goût étrangement doux.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["kebia"] = {
    name = "Baie Babimu",
    icon = "aeris/items/Nourriture/kebia.png",
    rarity = 3,
    description = "Une baie violette au goût légèrement amer.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["kee"] = {
    name = "Baie Éka",
    icon = "aeris/items/Nourriture/kee.png",
    rarity = 4,
    description = "Une baie au goût délicat et légèrement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["kelpsy"] = {
    name = "Baie Alga",
    icon = "aeris/items/Nourriture/kelpsy.png",
    rarity = 2,
    description = "Une baie marine au goût salé et rafraîchissant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["lansat"] = {
    name = "Baie Lansat",
    icon = "aeris/items/Nourriture/lansat.png",
    rarity = 5,
    description = "Une baie légendaire au goût exotique et intense.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["leppa"] = {
    name = "Baie Mepo",
    icon = "aeris/items/Nourriture/leppa.png",
    rarity = 2,
    description = "Une baie au goût amer, légèrement revigorante.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["liechi"] = {
    name = "Baie Lichii",
    icon = "aeris/items/Nourriture/liechi.png",
    rarity = 4,
    description = "Une baie rare au goût sucré et énergisant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["lum"] = {
    name = "Baie Prine",
    icon = "aeris/items/Nourriture/lum.png",
    rarity = 2,
    description = "Une baie lumineuse au goût doux et apaisant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["mago"] = {
    name = "Baie Mago",
    icon = "aeris/items/Nourriture/mago.png",
    rarity = 3,
    description = "Une baie sucrée au goût chaud et réconfortant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["magost"] = {
    name = "Baie Mangou",
    icon = "aeris/items/Nourriture/magost.png",
    rarity = 3,
    description = "Une baie exotique au goût délicatement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["maranga"] = {
    name = "Baie Rangma",
    icon = "aeris/items/Nourriture/maranga.png",
    rarity = 4,
    description = "Une baie au goût sucré, à la texture généreuse.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["micle"] = {
    name = "Baie Micle",
    icon = "aeris/items/Nourriture/micle.png",
    rarity = 5,
    description = "Une baie précieuse au goût délicatement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["nanab-gen3"] = {
    name = "Baie Nanab (Gen III)",
    icon = "aeris/items/Nourriture/nanab-gen3.png",
    rarity = 3,
    description = "Une variante ancienne de la Baie Nanab, au goût plus doux.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["nanab"] = {
    name = "Baie Nanab",
    icon = "aeris/items/Nourriture/nanab.png",
    rarity = 1,
    description = "Une baie rose au goût doux et légèrement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["nomel"] = {
    name = "Baie Tronci",
    icon = "aeris/items/Nourriture/nomel.png",
    rarity = 2,
    description = "Une baie au goût acide, vive et rafraîchissante.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["occa"] = {
    name = "Baie Chocco",
    icon = "aeris/items/Nourriture/occa.png",
    rarity = 3,
    description = "Une baie au goût chaud et légèrement épicé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["oran"] = {
    name = "Baie Oran",
    icon = "aeris/items/Nourriture/oran.png",
    rarity = 1,
    description = "Une baie classique au goût sucré et juteux.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["pamtre"] = {
    name = "Baie Palma",
    icon = "aeris/items/Nourriture/pamtre.png",
    rarity = 3,
    description = "Une baie tropicale au goût délicatement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["passho"] = {
    name = "Baie Parma",
    icon = "aeris/items/Nourriture/passho.png",
    rarity = 3,
    description = "Une baie bleue au goût frais et hydratant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["payapa"] = {
    name = "Baie Paya",
    icon = "aeris/items/Nourriture/payapa.png",
    rarity = 3,
    description = "Une baie au goût doux et légèrement fruité.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["pecha"] = {
    name = "Baie Pêcha",
    icon = "aeris/items/Nourriture/pecha.png",
    rarity = 1,
    description = "Une baie rose au goût sucré et délicat.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["persim"] = {
    name = "Baie Kika",
    icon = "aeris/items/Nourriture/persim.png",
    rarity = 1,
    description = "Une baie au goût amer qui devient sucré à maturité.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["petaya"] = {
    name = "Baie Pitaye",
    icon = "aeris/items/Nourriture/petaya.png",
    rarity = 4,
    description = "Une baie rare au goût exotique et fruité.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["pinap"] = {
    name = "Baie Nanana",
    icon = "aeris/items/Nourriture/pinap.png",
    rarity = 1,
    description = "Une baie jaune au goût épicé et acidulé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["pomeg"] = {
    name = "Baie Grena",
    icon = "aeris/items/Nourriture/pomeg.png",
    rarity = 2,
    description = "Une baie sucrée au goût doux et généreux.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["qualot"] = {
    name = "Baie Qualot",
    icon = "aeris/items/Nourriture/qualot.png",
    rarity = 2,
    description = "Une baie acidulée au goût vif et rafraîchissant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["rabuta"] = {
    name = "Baie Rabuta",
    icon = "aeris/items/Nourriture/rabuta.png",
    rarity = 3,
    description = "Une baie exotique au goût délicatement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["rawst"] = {
    name = "Baie Fraive",
    icon = "aeris/items/Nourriture/rawst.png",
    rarity = 1,
    description = "Une baie verte au goût frais et légèrement amer.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["razz-gen3"] = {
    name = "Baie Framby (Gen III)",
    icon = "aeris/items/Nourriture/razz-gen3.png",
    rarity = 3,
    description = "Une variante ancienne de la Baie Framby, au goût plus corsé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["razz"] = {
    name = "Baie Framby",
    icon = "aeris/items/Nourriture/razz.png",
    rarity = 1,
    description = "Une baie rouge au goût épicé et acidulé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["rindo"] = {
    name = "Baie Rindo",
    icon = "aeris/items/Nourriture/rindo.png",
    rarity = 3,
    description = "Une baie au goût amer et légèrement herbacé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["roseli"] = {
    name = "Baie Selro",
    icon = "aeris/items/Nourriture/roseli.png",
    rarity = 3,
    description = "Une baie rose au goût doux et délicatement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["rowap"] = {
    name = "Baie Pommo",
    icon = "aeris/items/Nourriture/rowap.png",
    rarity = 5,
    description = "Une baie rare au goût amer et légèrement piquant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["salac"] = {
    name = "Baie Sailak",
    icon = "aeris/items/Nourriture/salac.png",
    rarity = 4,
    description = "Une baie rare au goût vif et énergisant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["shuca"] = {
    name = "Baie Shuca",
    icon = "aeris/items/Nourriture/shuca.png",
    rarity = 3,
    description = "Une baie jaune au goût doux et terreux.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["silver-nanab"] = {
    name = "Baie Nanab Argentée",
    icon = "aeris/items/Nourriture/silver-nanab.png",
    rarity = 4,
    description = "Une baie Nanab argentée d'une grande valeur.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["silver-pinap"] = {
    name = "Baie Nanana Argentée",
    icon = "aeris/items/Nourriture/silver-pinap.png",
    rarity = 4,
    description = "Une baie Nanana argentée d'une grande valeur.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["silver-razz"] = {
    name = "Baie Framby Argentée",
    icon = "aeris/items/Nourriture/silver-razz.png",
    rarity = 4,
    description = "Une baie Framby argentée d'une grande valeur.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["sitrus"] = {
    name = "Baie Sitrus",
    icon = "aeris/items/Nourriture/sitrus.png",
    rarity = 2,
    description = "Une baie juteuse au goût sucré et rafraîchissant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["spelon"] = {
    name = "Baie Kiwan",
    icon = "aeris/items/Nourriture/spelon.png",
    rarity = 2,
    description = "Une baie épicée au goût brûlant et intense.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["starf"] = {
    name = "Baie Frista",
    icon = "aeris/items/Nourriture/starf.png",
    rarity = 5,
    description = "Une baie légendaire au goût exotique et incomparable.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["tamato"] = {
    name = "Baie Tamato",
    icon = "aeris/items/Nourriture/tamato.png",
    rarity = 2,
    description = "Une baie très épicée au goût brûlant et corsé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["tanga"] = {
    name = "Baie Panga",
    icon = "aeris/items/Nourriture/tanga.png",
    rarity = 3,
    description = "Une baie au goût amer et légèrement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["wacan"] = {
    name = "Baie Parma",
    icon = "aeris/items/Nourriture/wacan.png",
    rarity = 3,
    description = "Une baie au goût doux et légèrement acidulé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["watmel"] = {
    name = "Baie Stekpa",
    icon = "aeris/items/Nourriture/watmel.png",
    rarity = 3,
    description = "Une grosse baie au goût délicatement sucré.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["wepear"] = {
    name = "Baie Repoi",
    icon = "aeris/items/Nourriture/wepear.png",
    rarity = 2,
    description = "Une baie amère au goût prononcé et corsé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["wiki"] = {
    name = "Baie Wiki",
    icon = "aeris/items/Nourriture/wiki.png",
    rarity = 3,
    description = "Une baie acidulée au goût vif et rafraîchissant.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

Aeris.Items["yache"] = {
    name = "Baie Nanone",
    icon = "aeris/items/Nourriture/yache.png",
    rarity = 3,
    description = "Une baie au goût frais et légèrement glacé.",
    category = "food",
    
    useType = "food",
    useData = {
        hunger = 8,
    },
}

