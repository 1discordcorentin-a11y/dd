-- oink.industries
-- lua source: addons/avantages/lua/avantages/shared/20_net.lua
local A = Limule.GetAddon("avantages")

-- Un avantage tel que le joueur le voit. state : 0 en cours, 1 à réclamer, 2 obtenu, 3 obtenu mais suspendu.
-- goal et progress sont dans l'unité du type : secondes (tag), minutes (temps de jeu), sinon un nombre.
local QUEST = {
    key = "str(48)", kind = "str(16)", title = "str(160)", goal = "u32", progress = "u32", state = "u8",
    points = "u32", xp = "u32", group = "str(32)", weapons = "str(200)", cmd = "bool", keep = "bool",
    label = "str(48)", -- nom de la récompense d'une commande (« Caisse du fantassin »), vide = « Bonus »
    at = "u32", -- obtenu le (os.time), 0 sinon
}

-- Un lot de caisse tel que le joueur le voit. Une commande console n'est jamais envoyée : seulement son nom.
local LOOT = { kind = "str(8)", value = "str(48)", label = "str(48)", rarity = "u8", weight = "u32" }

-- Serveur -> joueur : les caisses et les récompenses de niveau (à l'arrivée et quand la config change).
A.Net.Message("catalog", {
    dir = "toClient",
    schema = {
        crates = { "list", { name = "str(48)", price = "u32", loot = { "list", LOOT, 30 } }, 8 },
        levels = { "list", {
            level = "u16", points = "u32", money = "u32", group = "str(32)", weapons = "str(120)", label = "str(48)",
        }, 60 },
        pph = "u16",
        xph = "u32",
        maxLevel = "u16",
        levelBase = "u32", -- XP du niveau 1 au 2
        levelStep = "u32", -- XP en plus à chaque niveau
    },
    receive = function(data)
        if Avantages and Avantages.OnCatalog then Avantages.OnCatalog(data) end
    end,
})

-- Serveur -> joueur : niveau gagné (un son et un éclat dans la fenêtre).
A.Net.Message("levelup", {
    dir = "toClient",
    schema = { level = "u16" },
    receive = function(data)
        if Avantages and Avantages.OnLevelUp then Avantages.OnLevelUp(data.level) end
    end,
})

-- Serveur -> joueur : le lot tiré dans une caisse ; la fenêtre le montre au bout du défilement.
-- dup : arme déjà débloquée, remplacée par refund points.
A.Net.Message("crate", {
    dir = "toClient",
    schema = { crate = "str(48)", loot = LOOT, dup = "bool", refund = "u32" },
    receive = function(data)
        if Avantages and Avantages.OnCrate then Avantages.OnCrate(data) end
    end,
})

-- Serveur -> joueur : tout ce qu'il faut pour dessiner la fenêtre. auto : arrivée sur le serveur.
A.Net.Message("state", {
    dir = "toClient",
    schema = {
        quests = { "list", QUEST, 40 },
        auto = "bool",
        bot = "bool",
        linked = "bool",
        dname = "str(64)",
        member = "bool",
        tag = "str(16)",
        where = "str(8)",
        invite = "str(200)",
        group = "str(200)",
        refcode = "str(8)",
        refmin = "u16",
        refdiscord = "bool",
        sponsorOpen = "bool",
        sponsorDays = "u8",
        sponsorName = "str(64)",
        currency = "str(16)",
        points = "u32",
        xp = "u32",
        level = "u16",
        lvlCur = "u32", -- XP gagnée dans le niveau en cours
        lvlNeed = "u32", -- XP du niveau en cours au suivant (0 : niveau maximum)
    },
    receive = function(data)
        if Avantages and Avantages.OnState then Avantages.OnState(data) end
    end,
})

-- Serveur -> joueur : ouvre la fenêtre (commande du chat, bouton d'une notification).
A.Net.Message("open", {
    dir = "toClient",
    schema = { key = "str(48)" },
    receive = function()
        if Avantages and Avantages.Open then Avantages.Open() end
    end,
})

-- Serveur -> joueur : le bot a envoyé un code en MP, le joueur doit le taper.
A.Net.Message("linkcode", {
    dir = "toClient",
    schema = { name = "str(64)" },
    receive = function(data)
        if Avantages and Avantages.AskLinkCode then Avantages.AskLinkCode(data.name) end
    end,
})

-- Joueur -> serveur : réclamer, vérifier, lier son Discord, entrer un code. Tout est revérifié côté serveur.
A.Net.Message("act", {
    dir = "toServer",
    public = true,
    rate = 3,
    maxBytes = 256,
    schema = { what = "str(16)", key = "str(48)", value = "str(64)" },
})

