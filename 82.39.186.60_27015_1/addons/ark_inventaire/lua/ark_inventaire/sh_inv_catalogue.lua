-- oink.industries
-- lua source: addons/ark_inventaire/lua/ark_inventaire/sh_inv_catalogue.lua
-- ═══════════════════════════════════════════════════════════════
--  ARK_INV — le catalogue, vu par l'ecran
-- ═══════════════════════════════════════════════════════════════
--
-- La maquette parle en ONGLETS (objet / cosmetique), en CATEGORIES de filtre et
-- en RARETES. Le jeu, lui, ne connait qu'un identifiant et un `equipable`. Ce
-- fichier fait le pont, et c'est le SEUL endroit ou il se fait.
--
-- POURQUOI DEUX ONGLETS AVEC CHACUN SES HUIT CASES : il y a QUINZE emplacements
-- d'equipement plus la main, soit seize. La maquette en dessine huit, et porte
-- deux onglets — huit et huit. Le compte tombe juste, et c'est exactement le
-- decoupage que l'ancien ecran faisait deja par une bascule.
--
-- CE DECOUPAGE N'EST PAS DECORATIF. Un emplacement retire de l'ecran resterait
-- peuple en base ET actif : le sac a dos donne du poids maximum, le vetement
-- pilote le modele du joueur, `pet` et `animal` font apparaitre un compagnon.
-- Les seize doivent donc rester atteignables.

ARK_INV = ARK_INV or {}
local M = {}
ARK_INV.Cat = M

-- ── LES SEIZE EMPLACEMENTS, PAR ONGLET ────────────────────────────────────
--
-- L'ordre suit les huit positions de la maquette autour du modele. `main` est a
-- part cote serveur (sa propre colonne SQL), d'ou le type qui l'accompagne.
M.EQUIP = {
    objet = {
        { slot = "bottes",     type = "equip" }, -- bas gauche : pieds
        { slot = "main",       type = "main"  }, -- bas droite : arme
        { slot = "kunai",      type = "equip" }, -- droite : ceinture
        { slot = "gants",      type = "equip" }, -- droite : mains
        { slot = "bague",      type = "equip" }, -- haut droite : bijou
        { slot = "bas",        type = "equip" }, -- gauche : jambes
        { slot = "haut",       type = "equip" }, -- gauche : torse
        { slot = "collier",    type = "equip" }, -- haut gauche : cou
    },
    cosm = {
        { slot = "masque",      type = "equip" },
        { slot = "vetement",    type = "equip" },
        { slot = "pet",         type = "equip" },
        { slot = "accessoire",  type = "equip" },
        { slot = "chapeau",     type = "equip" },
        { slot = "sac_a_dos",   type = "equip" },
        { slot = "animal",      type = "equip" },
        { slot = "accessoire2", type = "equip" },
        -- Effets cosmétiques (ark_catalyseurs) : deux cases de plus, sous le
        -- mannequin (positions 9 et 10 de cl_inv_menu.lua).
        { slot = "catalyseur",  type = "equip" },
        { slot = "empreinte",   type = "equip" },
        -- Aura de recharge de chakra (ark_catalyseurs, 16/11) : position 11.
        { slot = "aura",        type = "equip" },
    },
}

-- Un emplacement appartient a quel onglet ? Table inverse, batie une fois.
M.ONGLET_DE = {}
for onglet, liste in pairs(M.EQUIP) do
    for _, e in ipairs(liste) do M.ONGLET_DE[e.slot] = onglet end
end

-- ── LES CINQ FILTRES ──────────────────────────────────────────────────────
--
-- « menu » montre tout. Les quatre autres regroupent les `equipable` du jeu,
-- qui sont bien plus nombreux que quatre : c'est un regroupement d'affichage,
-- pas une donnee de gameplay.
M.FILTRES = { "menu", "tenue", "shuriken", "nutrition", "hammer" }

local PAR_EQUIPABLE = {
    masque = "tenue", vetement = "tenue", chapeau = "tenue", sac_a_dos = "tenue",
    gants = "tenue", bas = "tenue", bottes = "tenue", haut = "tenue",
    collier = "tenue", bague = "tenue", accessoire = "tenue",
    kunai = "shuriken", arme = "shuriken",
    pet = "hammer", animal = "hammer",
    catalyseur = "tenue", empreinte = "tenue",
}

-- La categorie d'affichage d'un objet. Le catalogue n'en porte pas : on la
-- deduit, et on retombe sur « hammer » (materiaux et divers) plutot que de
-- masquer un objet qu'on n'a pas su classer — un objet invisible est un ticket.
function M.Categorie(cfg)
    if not istable(cfg) then return "hammer" end
    if cfg.consommable then return "nutrition" end
    if cfg.isSword or cfg.isCanne then return "shuriken" end
    local e = cfg.equipable
    if e and PAR_EQUIPABLE[e] then return PAR_EQUIPABLE[e] end
    return "hammer"
end

-- ── LES RARETES ───────────────────────────────────────────────────────────
--
-- 55 objets sur 561 portent `rarity`. Les autres retombent sur « commun » :
-- c'est la valeur qui ne ment pas, et le degrade du bas de case reste discret.
M.RARETE = {
    rouge      = { r = 255, g =   0, b =   0, nom = "Rouge"      },
    legendaire = { r = 232, g = 168, b =  72, nom = "Légendaire" },
    epique     = { r = 150, g = 120, b = 235, nom = "Épique"     },
    rare       = { r =  21, g = 101, b = 192, nom = "Rare"       },
    commun     = { r = 160, g = 160, b = 160, nom = "Commun"     },
    unique     = { r = 80, g = 226, b = 224, nom = "Unique" },
}

function M.Rarete(cfg)
    local r = string.lower(tostring(istable(cfg) and cfg.rarity or ""))
    return (r and M.RARETE[r]) and r or "commun"
end

function M.CouleurRarete(cfg)
    local r = M.Rarete(cfg)
    return (ARK_RARITY and ARK_RARITY.couleur and ARK_RARITY.couleur[r]) or M.RARETE[r]
end

-- ── L'ONGLET D'UN OBJET ───────────────────────────────────────────────────
--
-- Un objet va dans l'onglet de l'emplacement ou il s'equipe. Ce qui ne s'equipe
-- nulle part — materiaux, nourriture, ressources — vit dans « objet », l'onglet
-- par defaut : c'est la que le joueur va le chercher.
function M.Onglet(cfg)
    if not istable(cfg) then return "objet" end
    if cfg.isSword then return "objet" end
    local e = cfg.equipable
    if e and e ~= "arme" then
        local o = M.ONGLET_DE[e]
        if o then return o end
        -- « accessoire » couvre deux emplacements, tous deux cosmetiques.
        if e == "accessoire" then return "cosm" end
    end
    return "objet"
end

-- LA LIGNE DE TYPE DE LA FICHE. La maquette l'ecrit « Type : Arme ». Le
-- catalogue ne porte pas ce libelle : on le derive de ce qu'il porte vraiment.
local LIBELLE = {
    tenue = "Équipement", shuriken = "Arme", nutrition = "Ressource", hammer = "Matériau",
}

function M.Type(cfg)
    if not istable(cfg) then return "Type : Objet" end
    if cfg.isSword then return "Type : Arme" end
    if cfg.isCanne then return "Type : Canne à pêche" end
    if cfg.consommable then return "Type : Ressource" end
    if cfg.equipable and cfg.equipable ~= "" then return "Type : Équipement" end
    return "Type : " .. (LIBELLE[M.Categorie(cfg)] or "Objet")
end

-- La fiche d'un objet, cote client. ArkItemConfig est la table partagee ;
-- elle peut manquer une entree le temps d'une synchronisation de catalogue.
function M.Fiche(id)
    if not id or id == "" then return nil end
    if CLIENT and ARK_INV.Apercu then return ARK_INV.Apercu.catalogue[id] end
    local cfg = ArkItemConfig and ArkItemConfig[id] or nil
    if CLIENT and not cfg and ARK_MED_DOCS and ARK_MED_DOCS.Reclamer then
        ARK_MED_DOCS.Reclamer(id)
    end
    return cfg
end

