-- oink.industries
-- lua source: addons/ark_menu_staff/lua/ark_menu_staff/sh_actions.lua
-- ============================================================================
--  MENU STAFF ARKAIA — liste des actions (partagé)
--
--  Une action = ce que le menu peut demander au serveur. Le client n'envoie que
--  son identifiant + la cible + l'INDEX d'une valeur proposée + un texte libre
--  + un argument court ; le serveur relit tout ici (permission, cible, valeurs
--  autorisées) avant d'agir.
--
--    MS.Action("id", {
--        perm    = "goto",                -- permission SAM (celle de la commande déclenchée)
--        cible   = true,                  -- demande un joueur valide
--        surSoi  = false,                 -- autorisé sur soi-même ?
--        valeurs = function() return { {t=, v=}, ... } end,  -- choix « ← valeur → »
--        texte   = "obligatoire"|nil,     -- motif / message
--        arg     = true,                  -- argument court (nom d'un terrain…)
--        delai   = 1,                     -- secondes entre deux usages par le même staff
--    })
--  Les gestes sur les reports ne sont PAS ici : ils partent par le net d'ark_tickets_v2.
-- ============================================================================

ARK_MS = ARK_MS or {}
local MS = ARK_MS
MS.Actions = MS.Actions or {}

function MS.Action(id, def)
    def.id = id
    MS.Actions[id] = def
end

local function Durees() return MS.Config.DureesBan end
local function Montants() return MS.Config.Montants end
local OUVERT_FERME = { { t = "Ouvert", v = true }, { t = "Fermé", v = false } }

-- sur un joueur
MS.Action("aller",     { perm = "goto", cible = true })
MS.Action("amener",    { perm = "bring", cible = true })
MS.Action("renvoyer",  { perm = "return", cible = true })
MS.Action("regarder",  { perm = "ark_menustaff_regarder", cible = true })
MS.Action("geler",     { perm = "freeze", cible = true })
MS.Action("reanimer",  { perm = "ark_menustaff_soins", cible = true, surSoi = true })
MS.Action("soigner",   { perm = "ark_menustaff_soins", cible = true, surSoi = true })
MS.Action("nourrir",   { perm = "ark_menustaff_soins", cible = true, surSoi = true })
-- message privé : tout membre du staff (MS.EstStaff, contrôlé par sv_reseau avant tout)
MS.Action("message",   { cible = true, texte = "obligatoire" })
MS.Action("argent",    { perm = "ark_ryos", cible = true, valeurs = Montants, delai = 2 })
MS.Action("avertir",   { perm = "ark_warn_add", cible = true, texte = "obligatoire", delai = 2 })
MS.Action("expulser",  { perm = "kick", cible = true, texte = "obligatoire", delai = 2 })
MS.Action("bannir",    { perm = "ban", cible = true, valeurs = Durees, texte = "obligatoire", delai = 3 })

-- sur soi
MS.Action("mode_staff", { perm = "noclip" })
MS.Action("invisible",  { perm = "cloak" })
MS.Action("invincible", { perm = "god" })
MS.Action("tp_viseur",  { perm = "goto" })
MS.Action("tp_retour",  { perm = "goto" })
MS.Action("salle_demon", { perm = "goto" })
MS.Action("salle_demon_joueurs", { perm = "goto" })
MS.Action("salle_builders", { perm = "goto" })
MS.Action("arreter_regarder", { perm = "ark_menustaff_regarder" })

-- serveur
MS.Action("annonce",        { perm = "ark_broadcast", texte = "obligatoire", delai = 5 })
MS.Action("annonce_staff",  { perm = "ark_broadcast_staff", texte = "obligatoire", delai = 2 })
MS.Action("terrain",        { perm = "ark_training_zone", arg = true, valeurs = function() return OUVERT_FERME end, delai = 1 })
MS.Action("terrain_aller",  { perm = "ark_training_zone", arg = true })
MS.Action("coffre_poser",   { perm = "ark_chests_manage", delai = 2 })
MS.Action("coffre_retirer", { perm = "ark_chests_manage", delai = 2 })

