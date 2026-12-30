-- oink.industries
-- lua source: addons/ark_menu_staff/lua/ark_menu_staff/sh_config.lua
-- ============================================================================
--  MENU STAFF ARKAIA — réglages (partagé)
-- ============================================================================

ARK_MS = ARK_MS or {}
local MS = ARK_MS
MS.Config = MS.Config or {}
local CFG = MS.Config

CFG.SousTitre = "Menu du staff"

-- Touche d'ouverture par défaut (le joueur peut la changer dans le menu Touches d'Arkaia
-- si ark_keybindings est présent ; sinon c'est celle-ci).
-- F7 = OST. L'ancien menu staff F12 (ark_staff) est retire depuis le 18/12/2026.
CFG.Touche = KEY_F11
CFG.ToucheNom = "f11"

-- Portée du clic droit sur un joueur (unités) dans le menu C
CFG.PorteeClicDroit = 1500

-- Niveaux de secours quand SAM est absent (banc local). Avec SAM, ce sont les rangs SAM qui décident.
CFG.Rangs = {
    user = 0,
    support = 10, animateur = 15,
    moderateur = 20,
    admin = 50, gerant_serveur = 80,
    superadmin = 100,
}
CFG.NomsRangs = {
    user = "joueur", support = "Support", animateur = "Animateur", moderateur = "Modérateur",
    admin = "Administrateur", gerant_serveur = "Gérant", superadmin = "Direction",
}

-- Permission de chaque action = la permission SAM de la commande qu'elle déclenche (goto, kick, ark_ryos…) :
-- le menu suit donc EXACTEMENT les réglages de rangs déjà faits dans SAM. Seules les permissions
-- « ark_menustaff_* » sont nouvelles : elles sont créées dans SAM (catégorie « Menu staff ») au rang indiqué.
-- Sans SAM (banc local), ce tableau donne le rang minimum de chaque permission.
CFG.PermissionsSAM = {
    -- nouvelles (créées dans SAM si absentes)
    ark_menustaff          = "admin",       -- ouvrir le menu (sur Arkaia : ARK_STAFF_SV.IsStaff décide, voir sh_permissions)
    ark_menustaff_regarder = "admin",       -- caméra sur un joueur (aucun spectate n'existait)
    ark_menustaff_soins    = "admin",       -- réanimer, soigner, nourrir
    ark_menustaff_journal  = "admin",
    ark_menustaff_dev      = "superadmin",
    -- déjà dans SAM sur Arkaia (rangs réglés en base ; valeurs ci-dessous = banc seulement)
    ["goto"] = "moderateur", bring = "moderateur", ["return"] = "moderateur", freeze = "moderateur",
    noclip = "moderateur", cloak = "moderateur", god = "moderateur",
    kick = "moderateur", ban = "admin", ark_warn_add = "moderateur",
    ark_ryos = "admin",
    ark_broadcast = "admin", ark_broadcast_staff = "moderateur",
    ark_training_zone = "admin", ark_chests_manage = "superadmin",
}
-- permissions à créer dans SAM si elles n'existent pas (les autres appartiennent à leurs addons)
CFG.PermissionsNouvelles = {
    ark_menustaff = true, ark_menustaff_regarder = true, ark_menustaff_soins = true,
    ark_menustaff_journal = true, ark_menustaff_dev = true,
}

-- Durées de bannissement proposées (minutes, 0 = définitif)
CFG.DureesBan = {
    { t = "1 heure", v = 60 }, { t = "1 jour", v = 1440 }, { t = "3 jours", v = 4320 },
    { t = "1 semaine", v = 10080 }, { t = "1 mois", v = 43200 }, { t = "Définitif", v = 0 },
}

-- Montants de ryos proposés
CFG.Montants = {
    { t = "100", v = 100 }, { t = "500", v = 500 }, { t = "1 000", v = 1000 },
    { t = "5 000", v = 5000 }, { t = "10 000", v = 10000 }, { t = "50 000", v = 50000 },
}

-- Combien de lignes garde le journal du staff (mémoire du serveur)
CFG.TailleJournal = 60

-- « Donner un objet » passe par la commande SAM giveitem (cl_sam.lua, écran Personnage) : SAM y applique
-- ARK_GIVE_BLOQUE (fermé sauf Direction / perso d'animation, jamais un article de la boutique).

-- Types de coffres proposés dans « Poser un coffre » (PARTAGÉ)
CFG.TypesCoffres = { { t = "Coffre simple", v = "simple" } }
function MS.TypesCoffres() return CFG.TypesCoffres end

