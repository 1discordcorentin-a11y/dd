-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/dealer/sh_dealer.lua
-- Weapon dealer for escaped players (validated mockup 2026-12-19, mockup: /mnt/project-files/dealer/dealer.html).
-- An NPC placed outside with the map edit mode (!jbedit, type "dealer"). Each dealer has its own list of
-- articles, prices and stock (set in the edit mode); this file is the default catalogue.
JailBreak.Dealer = JailBreak.Dealer or {}
local D = JailBreak.Dealer

D.Name = "Marchand d'armes"         -- name above the NPC and on the window (each dealer can change it)
D.USE_DISTANCE = 120
D.DefaultTeams = { escaped = true } -- who may talk to a dealer when the edit mode set nothing

-- Look of the NPC (HL2 models shipped with GMod). The first one is the default.
D.Models = {
    { id = "dealer",   name = "Trafiquant (veste)",       model = "models/Humans/Group03/male_07.mdl" },
    { id = "mechanic", name = "Mécano (bleu de travail)", model = "models/Humans/Group02/male_04.mdl" },
    { id = "medic",    name = "Infirmier",                model = "models/Humans/Group03m/male_09.mdl" },
    { id = "woman",    name = "Trafiquante",              model = "models/Humans/Group03/female_02.mdl" },
}

D.Categories = {
    { id = "weapons", name = "Armes",       icon = "rifle" },
    { id = "atts",    name = "Attachments", icon = "optic" },
    { id = "tools",   name = "Outils",      icon = "crowbar" },
    { id = "gear",    name = "Protection",  icon = "helmet" },
}

-- Catalogue. Fields:
--   id      unique id (weapons/tools: the weapon class, attachments: the ArcCW attachment)
--   cat     category id, grp = sub title in the window, pic = drawing on the card (cl_dealer_markup.lua)
--   price   default price, stock = default stock (0 or nil = unlimited), on = false: not sold by a new dealer
--   uses    tools: wear shown on the card
--   stats   optional { damage, rate, range, accuracy } from 1 to 10; nil = read from the ArcCW weapon
--   name    optional; weapons use their PrintName
D.Items = {
    -- Handguns
    { id = "arccw_ur_m1911",  cat = "weapons", grp = "Pistolets", pic = "pistol",   price = 350, desc = "Pistolet fiable, petit chargeur. Le premier achat d'un évadé." },
    { id = "arccw_ur_329",    cat = "weapons", grp = "Pistolets", pic = "revolver", price = 500, desc = "Six coups qui font mal. Lent à recharger." },
    { id = "arccw_ur_deagle", cat = "weapons", grp = "Pistolets", pic = "deagle",   price = 800, desc = "Le pistolet le plus puissant. Accepte une lunette ACOG et un silencieux." },
    -- Heavy weapons
    { id = "arccw_ur_mp5",    cat = "weapons", grp = "Armes lourdes", pic = "smg",     price = 1200, desc = "Cadence très élevée, idéal à courte portée dans les couloirs." },
    { id = "arccw_ur_db",     cat = "weapons", grp = "Armes lourdes", pic = "dbarrel", price = 900,  desc = "Deux cartouches, deux problèmes en moins." },
    { id = "arccw_ur_spas12", cat = "weapons", grp = "Armes lourdes", pic = "shotgun", price = 1500, desc = "Fusil à pompe semi-automatique. Dévastateur de près." },
    { id = "arccw_ur_ak",     cat = "weapons", grp = "Armes lourdes", pic = "rifle",   price = 1800, desc = "Fusil d'assaut polyvalent, recul marqué." },
    { id = "arccw_ur_g3",     cat = "weapons", grp = "Armes lourdes", pic = "battle",  price = 2000, desc = "Fusil de bataille, gros calibre, très précis." },
    { id = "arccw_ur_aw",     cat = "weapons", grp = "Armes lourdes", pic = "sniper",  price = 2600, stock = 1, desc = "Fusil de précision. Seule arme qui accepte la lunette 8x." },

    -- Attachments (go to the ArcCW inventory, fitted with C)
    { id = "uc_optic_micro_t1",      cat = "atts", grp = "Viseurs", pic = "reddot", price = 150, name = "Point rouge",          desc = "Visée rapide, sans grossissement." },
    { id = "uc_optic_eotech553",     cat = "atts", grp = "Viseurs", pic = "holo",   price = 200, name = "Holographique",        desc = "Grand champ de vision, sans grossissement." },
    { id = "uc_optic_leupold_dppro", cat = "atts", grp = "Viseurs", pic = "minidot", price = 120, name = "Point rouge pistolet", desc = "Point rouge bas profil pour armes de poing." },
    { id = "uc_optic_acog",          cat = "atts", grp = "Viseurs", pic = "acog",   price = 350, name = "ACOG (4x)",            desc = "Grossissement 4x pour la moyenne distance." },
    { id = "jb_optic_sniper",        cat = "atts", grp = "Viseurs", pic = "scope",  price = 500, name = "Lunette (8x)", stock = 1, desc = "Lunette longue portée réservée au fusil de précision." },
    { id = "uc_muzzle_supp_tac",     cat = "atts", grp = "Bouche",  pic = "supp",   price = 400, name = "Silencieux",           desc = "Tes tirs ne s'entendent plus de loin. Les gardiens ne savent pas d'où ça vient." },
    { id = "uc_muzzle_supp_pbs1",    cat = "atts", grp = "Bouche",  pic = "suppak",   price = 400, name = "Silencieux AK",        desc = "Le silencieux de l'AK." },
    { id = "uc_muzzle_supp_salvo",   cat = "atts", grp = "Bouche",  pic = "suppsg",   price = 400, name = "Silencieux SPAS-12",   desc = "Le silencieux du fusil à pompe." },
    { id = "uc_grip_kacvfg",         cat = "atts", grp = "Poignées et crosses", pic = "grip",  price = 150, name = "Poignée verticale",  desc = "Moins de recul vertical." },
    { id = "uc_grip_handstop",       cat = "atts", grp = "Poignées et crosses", pic = "stop",  price = 150, name = "Butée de main",      desc = "Visée un peu plus rapide." },
    { id = "uc_stock_pistol",        cat = "atts", grp = "Poignées et crosses", pic = "stock", price = 180, name = "Crosse de pistolet", desc = "Stabilise le pistolet en visée." },

    -- Tools (3 at most on you, see loadout/sh_weapon_slots.lua)
    { id = "weapon_jb_lockpick", cat = "tools", grp = "Ouvrir", pic = "lockpick", price = 120, name = "Crochet", uses = "Casse après 1 porte", desc = "Ouvre les portes ROUGES. À donner aux détenus encore dedans." },
    { id = "weapon_jb_keycard",  cat = "tools", grp = "Ouvrir", pic = "keycard",  price = 900, name = "Carte d'accès", uses = "Illimitée", stock = 1, on = false, desc = "Ouvre les portes rouges et jaunes." },
    { id = "weapon_jb_crowbar",  cat = "tools", grp = "Casser", pic = "crowbar",  price = 250, name = "Pied-de-biche", uses = "3 obstacles", desc = "Casse les barreaux en métal." },
    { id = "weapon_jb_cutter",   cat = "tools", grp = "Casser", pic = "cutter",   price = 250, name = "Grosse pince",  uses = "3 obstacles", desc = "Coupe les grillages." },
    { id = "weapon_jb_hammer",   cat = "tools", grp = "Casser", pic = "hammer",   price = 250, name = "Marteau",       uses = "3 obstacles", desc = "Casse les plaques pour descendre." },
    { id = "weapon_jb_bomb",     cat = "tools", grp = "Casser", pic = "bomb",     price = 1000, name = "Bombe", uses = "1 utilisation", stock = 2, desc = "Casse barreaux, grillages, plaques et la grande porte de la prison." },

    -- Protection (gameplay/sv_helmet.lua): eats the first head bullet, except Deagle / AW
    { id = "helmet", cat = "gear", grp = "Protection", pic = "helmet", price = 300, name = "Casque", uses = "1 balle tête",
      desc = "Arrête entièrement la première balle reçue dans la tête, puis saute. Ne protège pas le corps. Le Desert Eagle et le sniper AW le traversent et tuent net." },
    -- Kevlar: kevlar = amount added. Same caps as the vending machine (prisoners 50, others 100)
    { id = "kevlar50",  cat = "gear", grp = "Protection", pic = "kevlar", price = 400, name = "Kevlar +50",  uses = "+50", kevlar = 50,
      desc = "Ajoute 50 de Kevlar, la deuxième barre de vie qui prend les dégâts avant ta santé." },
    { id = "kevlar100", cat = "gear", grp = "Protection", pic = "kevlar100", price = 750, name = "Kevlar +100", uses = "+100", kevlar = 100,
      desc = "Remplit ton Kevlar jusqu'à 100, la deuxième barre de vie qui prend les dégâts avant ta santé." },
    -- No ammo here: the reserve of every gun is infinite (user 2026-12-26)
}

D.ById, D.ModelById = {}, {}
for i, it in ipairs(D.Items) do
    it.order = i
    D.ById[it.id] = it
end
for _, m in ipairs(D.Models) do D.ModelById[m.id] = m end

-- Name of an article: its own name, or the weapon's PrintName
function D:ItemName(it)
    if it.name then return it.name end
    local w = weapons.GetStored(it.id)
    return w and w.PrintName or it.id
end

-- Weapon classes (JailBreak.ArcCWLoadouts) that accept an attachment
function D:AttachmentFits(att)
    local out = {}
    for class, loadout in pairs(JailBreak.ArcCWLoadouts or {}) do
        for _, list in pairs(loadout) do
            if istable(list) and table.HasValue(list, att) then out[#out + 1] = class break end
        end
    end
    table.sort(out, function(a, b) return ((D.ById[a] or {}).order or 99) < ((D.ById[b] or {}).order or 99) end)
    return out
end

-- Offer of a dealer the edit mode did not set: { {id, price, stock} } of the articles not marked on = false
function D:DefaultOffer()
    local out = {}
    for _, it in ipairs(self.Items) do
        if it.on ~= false then out[#out + 1] = { id = it.id, price = it.price, stock = it.stock or 0 } end
    end
    return out
end

