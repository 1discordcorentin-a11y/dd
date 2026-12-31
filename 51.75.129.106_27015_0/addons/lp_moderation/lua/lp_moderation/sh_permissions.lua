-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/sh_permissions.lua
--[[-------------------------------------------------------------------------
    lp_moderation : permissions (ULib)
    - Accès propres à l'addon, enregistrés dans ULib (catégorie « LP Modération »,
      modifiables dans XGUI → Groupes).
    - Actions sur les joueurs : accès ULX existants (ulx kick, ulx ban…) avec
      les mêmes règles de ciblage que ULX (can_target du groupe + restriction).
---------------------------------------------------------------------------]]
local cfg = LPMod.Config

LPMod.Acces = {
    code_tel   = "lp_mod_code_tel",
    panel      = "lp_mod_panel",        -- ouvrir le panneau, voir la liste et les fiches
    annonces   = "lp_mod_annonces",
    consultations = "lp_mod_consultations",
    consultationsCreer = "lp_mod_consultations_creer",
    consultationsPublier = "lp_mod_consultations_publier",
    consultationsForcer = "lp_mod_consultations_forcer",
    logs       = "lp_mod_logs",         -- consulter les logs
    logs_staff = "lp_mod_logs_staff",   -- voir les logs des actions du staff
    tuto       = "lp_mod_tuto",
    revive     = "lp_mod_revive",       -- réanimation médicale sur place
    besoins    = "lp_mod_besoins",
    metier     = "lp_mod_metier",       -- changer de métier
    service    = "lp_mod_service",      -- se mettre en service (noclip, invisibilité, invincibilité)
    tickets    = "lp_mod_tickets",      -- voir, prendre en charge et fermer les tickets
    stats      = "lp_mod_stats",        -- statistiques du staff ; reprendre / fermer le ticket d'un autre
    zones      = "lp_mod_zones",        -- créer / supprimer les zones admin
    zones_tp   = "lp_mod_zones_tp",     -- accès autonome à la page Zones admin
    rembourser = "lp_mod_rembourser",   -- rembourser (dans la limite du grade, sinon demande de validation)
    valider    = "lp_mod_rembourser_valider", -- valider / refuser les remboursements au-delà des limites
    casier     = "lp_mod_casier",       -- voir les casiers, ajouter des notes internes
    avertir    = "lp_mod_avertir",      -- donner un avertissement
    casier_retirer = "lp_mod_casier_retirer", -- retirer une entrée du casier (erreur, sanction levée)
    economie   = "lp_mod_economie",     -- 1.9.0 : page « Économie » (argent en poche et en banque des joueurs)
    coffres    = "lp_mod_coffres",      -- 1.9.6 : page « Banque d'armes » (page fournie par lp_inventaire, droit géré par la grille)
    coffres_transfert = "lp_mod_coffres_transfert",
}

-- Actions rapides : id → accès requis, libellé, icône, besoin d'un motif / d'une durée
LPMod.Actions = {
    { id = "goto",    acces = "ulx goto",     nom = "Aller vers",      icone = "arrow" },
    { id = "bring",   acces = "ulx bring",    nom = "Ramener",         icone = "back" },
    -- 1.9.5 (22/11) : remet le joueur à sa position d'avant (avant « Ramener », « Aller vers » ou une téléportation de ticket)
    -- même droit que « Ramener » (« ulx bring ») : rien à régler dans XGUI
    { id = "retour",  acces = "ulx bring",    nom = "Retour",          icone = "back" },
    -- 1.11.1 (28/12) : emmène le joueur en salle admin (première zone admin libre), le staff avec lui ; sans ticket.
    -- Même droit que « Ramener » (« ulx bring ») : rien à régler dans XGUI. « Retour » le remet où il était.
    { id = "salle",   acces = "ulx bring",    nom = "Salle admin",     icone = "admin" },
    { id = "spectate",acces = "ulx spectate", nom = "Observer",        icone = "eye" },
    { id = "revive",  acces = LPMod.Acces.revive, nom = "Réanimer", icone = "health" },
    { id = "besoins", acces = LPMod.Acces.besoins, nom = "Faim et soif", icone = "health" },
    { id = "code_tel", acces = LPMod.Acces.code_tel, nom = "Réinitialiser le code du téléphone", icone = "lock" },
    { id = "freeze",  acces = "ulx freeze",   nom = "Geler",           icone = "freeze" },
    -- 1.9.4 (15/11) : « ulx unfreeze » est la commande opposée de « ulx freeze » : ULX n'a qu'UN droit, « ulx freeze »,
    -- pour les deux. « ulx unfreeze » n'existe pas comme droit → refusé aux grades sans tout (modo_test : geler oui, dégeler non).
    { id = "unfreeze",acces = "ulx freeze",   nom = "Dégeler",         icone = "freeze" },
    { id = "strip",   acces = "ulx strip",    nom = "Retirer les armes", icone = "target" },
    { id = "slay",    acces = "ulx slay",     nom = "Tuer",            icone = "warning" },
    { id = "changer_metier", acces = LPMod.Acces.metier, nom = "Changer de métier", icone = "job" },
    { id = "metier",  acces = "lp_mod_metier",nom = "Remettre citoyen", icone = "job" },
    { id = "tuto",    acces = LPMod.Acces.tuto, nom = "Relancer le tutoriel", icone = "info" },
    { id = "kick",    acces = "ulx kick",     nom = "Expulser",        icone = "cross", motif = true, danger = true },
    { id = "ban",     acces = "ulx ban",      nom = "Bannir",          icone = "lock", motif = true, duree = true, danger = true },
}
LPMod.ActionsParId = {}
for _, a in ipairs(LPMod.Actions) do LPMod.ActionsParId[a.id] = a end

function LPMod.Peut(ply, acces)
    if not IsValid(ply) then return true end            -- console serveur
    -- 1.9.6 (06/12) : accès réservés à certains groupes ULX, quel que soit l'héritage (supermodo hérite de superadmin)
    if acces == "lp_mod_armurier" or acces == LPMod.Acces.consultations or acces == LPMod.Acces.consultationsCreer
        or acces == LPMod.Acces.consultationsPublier or acces == LPMod.Acces.consultationsForcer then
        if not table.HasValue(cfg.Direction, ply:GetUserGroup()) then return false end
    end
    local groupes = LPMod.Centre and LPMod.Centre.groupes[acces]
    if groupes and not table.HasValue(groupes, ply:GetUserGroup()) then return false end
    local reserve = cfg.Reserves and cfg.Reserves[acces]
    if reserve and not reserve[ply:GetUserGroup()] then return false end
    if not (ULib and ULib.ucl and ULib.ucl.query) then return ply:IsSuperAdmin() end
    local ok = ULib.ucl.query(ply, acces)
    return ok == true
end

-- 1.9.2 (14/11) : actions sans effet sur la cible, permises vers un grade supérieur (le rang n'est pas vérifié,
-- seulement le droit ULX et sa restriction éventuelle). « Aller vers » : demande du Fondateur (TAB).
-- Ramener, geler, expulser, bannir… restent limités aux grades inférieurs (can_target).
LPMod.SansRang = { ["ulx goto"] = true }

-- Même logique que ULX : can_target du groupe, puis restriction de l'accès (« !%admin »…)
-- La salle d'un ticket pris relève des tickets, pas de l'administration des zones.
function LPMod.PeutZoneTicket(ply, t)
    return LPMod.EstStaff(ply) and LPMod.Peut(ply, LPMod.Acces.tickets)
        and t.statut == "pris" and t.staffSid == ply:SteamID64() and t.joueurSid ~= t.staffSid
end

local function peutCibler(ply, cible, acces)
    if not IsValid(cible) then return false end
    if not IsValid(ply) then return true end
    if not (ULib and ULib.ucl) then return ply:IsSuperAdmin() end
    local ok, tag = ULib.ucl.query(ply, acces)
    if not ok then return false end
    if cible == ply then return true end
    local ct = ULib.ucl.getGroupCanTarget and ULib.ucl.getGroupCanTarget(ply:GetUserGroup())
    if ct and ct ~= "" and not LPMod.SansRang[acces] then
        local liste = ULib.getUsers(ct .. ",^", true, ply)
        if not liste or not table.HasValue(liste, cible) then return false end
    end
    if isstring(tag) and tag ~= "" then
        local restriction = string.Explode(" ", tag)[1]
        if restriction and restriction ~= "" and restriction ~= "*" then
            local liste = ULib.getUsers(restriction, true, ply)
            if not liste or not table.HasValue(liste, cible) then return false end
        end
    end
    return true
end

function LPMod.PeutCibler(ply, cible, acces)
    local ok, res = pcall(peutCibler, ply, cible, acces)
    if ok then return res end
    -- côté client, ULib peut ne pas connaître tous les groupes : le serveur tranchera
    if CLIENT then return true end
    ErrorNoHalt("[lp_moderation] ciblage : " .. tostring(res) .. "\n")
    return false
end

if SERVER then
    local function enregistrer()
        if not (ULib and ULib.ucl and ULib.ucl.registerAccess) then return end
        local R = ULib.ucl.registerAccess
        R(LPMod.Acces.code_tel, cfg.Staff, "Réinitialiser le code du téléphone actif d’un joueur", "LP Modération")
        R(LPMod.Acces.panel, cfg.Staff, "Ouvrir le panneau staff (liste, fiches)", "LP Modération")
        R(LPMod.Acces.annonces, cfg.Staff, "Diffuser des annonces staff à tout le serveur", "LP Modération")
        R(LPMod.Acces.consultationsCreer, cfg.Direction, "Créer et modifier les consultations", "LP Modération")
        R(LPMod.Acces.consultationsPublier, cfg.Direction, "Publier les bilans", "LP Modération")
        R(LPMod.Acces.consultationsForcer, cfg.Direction, "Interrompre le jeu pour une consultation", "LP Modération")
        R(LPMod.Acces.consultations, cfg.Direction, "Gérer les consultations (direction et superadmins)", "LP Modération")
        R(LPMod.Acces.logs, cfg.Staff, "Consulter les logs du serveur", "LP Modération")
        R(LPMod.Acces.logs_staff, cfg.Responsables, "Voir les logs des actions du staff", "LP Modération")
        R(LPMod.Acces.tuto, cfg.Staff, "Relancer le tutoriel obligatoire d'un joueur", "LP Modération")
        R(LPMod.Acces.revive, cfg.Staff, "Réanimer un joueur ou soi-même", "LP Modération")
        R(LPMod.Acces.besoins, cfg.Staff, "Ajuster la faim et la soif des joueurs", "LP Modération")
        R(LPMod.Acces.metier, cfg.Staff, "Changer de métier pour soi ou un joueur", "LP Modération")
        R(LPMod.Acces.service, cfg.Staff, "Se mettre en service staff (noclip, invisibilité, invincibilité)", "LP Modération")
        R(LPMod.Acces.tickets, cfg.Staff, "Voir, prendre en charge et fermer les tickets", "LP Modération")
        R(LPMod.Acces.stats, cfg.Direction, "Statistiques du staff ; reprendre ou fermer le ticket d'un autre", "LP Modération")
        R(LPMod.Acces.zones, cfg.Responsables, "Créer et supprimer les zones admin", "LP Modération")
        R(LPMod.Acces.zones_tp, cfg.Staff, "Accéder directement aux zones admin hors ticket", "LP Modération")
        R(LPMod.Acces.rembourser, cfg.Staff, "Rembourser un joueur (argent, armes) dans la limite du grade", "LP Modération")
        R(LPMod.Acces.valider, cfg.Responsables, "Valider ou refuser les remboursements au-delà des limites", "LP Modération")
        R(LPMod.Acces.casier, cfg.Staff, "Voir les casiers administratifs et ajouter des notes internes", "LP Modération")
        R(LPMod.Acces.avertir, cfg.Staff, "Donner un avertissement à un joueur", "LP Modération")
        R(LPMod.Acces.casier_retirer, cfg.Responsables, "Retirer une entrée d'un casier administratif", "LP Modération")
        R(LPMod.Acces.economie, cfg.Responsables, "Page Économie : argent en poche et en banque des joueurs", "LP Modération")
        R(LPMod.Acces.coffres, cfg.Admins, "Voir le contenu des coffres de la banque", "LP Modération")   -- déjà inscrit par lp_inventaire : sans effet
        R(LPMod.Acces.coffres_transfert, cfg.Admins, "Transférer des objets entre son sac et les coffres depuis F6", "LP Modération")
    end
    hook.Add("Initialize", "LPMod.Permissions", enregistrer)
    if ULib and ULib.ucl then enregistrer() end
end

---------------------------------------------------------------- 1.9.0 : grille des droits par grade, appliquée une fois
-- registerAccess ne donne les droits par défaut qu'à la toute première inscription : pour changer les droits d'accès
-- déjà inscrits, la grille Config.Grille est appliquée une seule fois par version (ULib.ucl.groupAllow, enregistré dans
-- les groupes ULib). Après ça, XGUI → Groupes reste la référence (une modification à la main n'est pas écrasée).
-- Seuls les accès LP Modération sont touchés (jamais les droits ULX : ulx kick, ulx ban…).
if SERVER then
    local FICHIER = "lp_moderation/grille.txt"

    function LPMod.AppliquerGrille(forcer)
        local G = cfg.Grille
        if not (G and ULib and ULib.ucl and ULib.ucl.groupAllow and ULib.ucl.groups) then return false, "ULib indisponible" end
        local fait = tonumber(file.Read(FICHIER, "DATA") or "") or 0
        if not forcer and fait >= G.Version then return false, "déjà appliquée (v" .. fait .. ")" end
        local changes = 0
        for groupe, liste in pairs(G.Grades) do
            if ULib.ucl.groups[groupe] then
                local veut, sauf = {}, {}
                for _, a in ipairs(liste) do
                    if a:sub(1, 1) == "-" then sauf[a:sub(2)] = true else veut[a] = true end   -- 1.9.6 : « -cle » retire
                end
                for cle, acces in pairs(LPMod.Acces) do
                    ULib.ucl.groupAllow(groupe, acces, not ((veut.tout or veut[cle]) and not sauf[cle]))
                    changes = changes + 1
                end
            end
        end
        file.CreateDir("lp_moderation")
        file.Write(FICHIER, tostring(G.Version))
        if LPCore and LPCore.Log then LPCore.Log("moderation", "info", "grille des droits v%d appliquée (%d réglages)", G.Version, changes) end
        return true, "grille v" .. G.Version .. " appliquée"
    end

    hook.Add("Initialize", "LPMod.Grille", function()
        timer.Simple(10, function() LPMod.AppliquerGrille(false) end)   -- après l'inscription des accès (ULib chargé)
    end)

    concommand.Add("lp_mod_grille", function(ply, _, args)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        local function dire(t) if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, t) else print(t) end end
        if args[1] == "appliquer" then
            local _, msg = LPMod.AppliquerGrille(true)
            return dire("[lp_moderation] " .. msg)
        end
        dire("[lp_moderation] droits LP Modération par grade (état actuel ULib) :")
        for _, groupe in ipairs(cfg.Staff) do
            local l = {}
            for cle, acces in SortedPairs(LPMod.Acces) do
                local g = ULib.ucl.groups and ULib.ucl.groups[groupe]
                if g and table.HasValue(g.allow or {}, acces) or (g and g.allow and g.allow[acces]) then l[#l + 1] = cle end
            end
            dire(string.format("  %-11s %s", groupe, #l > 0 and table.concat(l, ", ") or "(aucun en propre, voir l'héritage)"))
        end
        dire("  « lp_mod_grille appliquer » : réapplique Config.Grille.")
    end)
end

