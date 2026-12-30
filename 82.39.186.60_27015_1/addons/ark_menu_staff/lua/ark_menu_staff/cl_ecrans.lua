-- oink.industries
-- lua source: addons/ark_menu_staff/lua/ark_menu_staff/cl_ecrans.lua
-- ============================================================================
--  MENU STAFF ARKAIA — les écrans (client)
--
--  MS.Ecrans[id] = function(arg, entree) → { titre, compteur?, compteurIc?, lignes, recherche?, vide? }
--  Une ligne verrouillée reste visible (cadenas + rang requis en description) :
--  le staff sait que l'action existe et à qui la demander.
-- ============================================================================

ARK_MS = ARK_MS or {}
local MS = ARK_MS
MS.Ecrans = MS.Ecrans or {}
local E = MS.Ecrans
local D, V, N, R, Bd = MS.D, MS.V, MS.N, MS.R, MS.B

MS.Cache = MS.Cache or { etat = {}, infos = {} }
local Cache = MS.Cache

local function I(n) return "icon16/" .. n .. ".png" end
local function Moi() return LocalPlayer() end

-- ----------------------------------------------------------------------------
-- Réseau
-- ----------------------------------------------------------------------------
function MS.Envoyer(id, cible, idx, texte, arg)
    net.Start("ArkMS_Action")
    net.WriteString(id)
    net.WriteEntity(IsValid(cible) and cible or NULL)
    net.WriteUInt(idx or 0, 16)
    net.WriteString(texte or "")
    net.WriteString(arg or "")
    net.SendToServer()
    -- après l'action : état du staff + données de l'écran ouvert (terrains, infos, journal…)
    timer.Simple(0.35, function()
        MS.Demander("etat")
        local e = MS.Haut and MS.Haut()
        if e and e.recharger then e.recharger() end
    end)
end

function MS.Demander(type, cible, arg)
    net.Start("ArkMS_Demande")
    net.WriteString(type)
    net.WriteEntity(IsValid(cible) and cible or NULL)
    net.WriteString(arg or "")
    net.SendToServer()
end

net.Receive("ArkMS_Reponse", function()
    local type = net.ReadString()
    local n = net.ReadUInt(20)
    local brut = net.ReadData(n)
    local t = util.JSONToTable(util.Decompress(brut or "") or "") or {}
    if type == "infos" then Cache.infos[t.steamid or ""] = t else Cache[type] = t end
    if MS.M.ouvert then
        local e = MS.Haut()
        if e and (e.attend == type or type == "etat") then MS.Rafraichir(true) end
    end
end)

-- ----------------------------------------------------------------------------
-- Aides de construction
-- ----------------------------------------------------------------------------
-- ligne d'action : verrouillée si la permission manque
local function A(t, ic, action, opts)
    opts = opts or {}
    local def = MS.Actions[action]
    local l = { t = t, ic = I(ic), type = opts.type or "action", action = action, cible = opts.cible,
                desc = opts.desc, danger = opts.danger, confirmer = opts.confirmer, confirmeTexte = opts.confirmeTexte,
                saisie = opts.saisie, saisieAide = opts.saisieAide, etat = opts.etat, arg = opts.arg }
    if def and def.valeurs then
        l.type = "choix"
        l.valeurs = def.valeurs(Moi())
        l.idx = opts.idx or 1
        l.onChange = opts.onChange
    end
    if def and not MS.Peut(Moi(), def.perm) then
        l.verrou = "Réservé au rang " .. MS.RangRequis(def.perm) .. " (ou plus). Ton rang : " .. Moi():GetUserGroup() .. "."
    end
    return l
end
local function Sous(t, ic, ecran, arg, opts)
    opts = opts or {}
    local l = { t = t, ic = I(ic), type = "sous", desc = opts.desc, badge = opts.badge, droite = opts.droite }
    l.ouvrir = function() MS.Ouvrir(ecran, arg) end
    if opts.perm and not MS.Peut(Moi(), opts.perm) then
        l.verrou = "Réservé au rang " .. MS.RangRequis(opts.perm) .. " (ou plus). Ton rang : " .. Moi():GetUserGroup() .. "."
    end
    return l
end
local function Info(t, ic, droite, copie)
    return { t = t, ic = ic and I(ic), type = "info", droite = droite,
             desc = copie and "Entrée pour copier." or nil,
             onEntree = copie and function()
                 SetClipboardText(copie)
                 notification.AddLegacy("Copié : " .. copie, NOTIFY_GENERIC, 3)
             end or nil }
end
local function Sep(t) return { type = "sep", t = MS.Maj(t), tVu = MS.Maj(t) } end

-- données du serveur : demandées à l'entrée de l'écran, redemandées après chaque action (e.recharger)
local function Charger(e, type, cible)
    e.recharger = function() MS.Demander(type, cible) end
    if not e.demande then e.demande = true e.recharger() end
end

-- vrai si toutes les lettres tapées sont dans l'un des textes (sans casse)
local function Filtre(f, ...)
    if not f or f == "" then return true end
    f = string.lower(f)
    for i = 1, select("#", ...) do
        local t = select(i, ...)
        if t and string.find(string.lower(tostring(t)), f, 1, true) then return true end
    end
    return false
end
local function Trouves(f, n) return (f and f ~= "") and (n .. " trouvé" .. (n > 1 and "s" or "")) or nil end

local function NomRP(p)
    local n = p:GetNWString("CharacterName", "")
    return n ~= "" and n or p:Nick()
end
MS.NomRP = NomRP

-- ----------------------------------------------------------------------------
-- Accueil
-- ----------------------------------------------------------------------------
E.accueil = function(_, e)
    e.attend = "etat"
    local et = Cache.etat or {}
    local nb, max = player.GetCount(), game.MaxPlayers()
    local l = {}
    if et.regarde then
        l[#l + 1] = A("Arrêter de regarder " .. et.regarde, "eye", "arreter_regarder",
            { desc = "Rend ta caméra et te remet où tu étais." })
    end
    l[#l + 1] = A("Mode staff (invisible, noclip, invincible)", "shield", "mode_staff",
        { type = "bascule", etat = et.modeStaff, desc = "Le mode staff d'Arkaia (comme la touche V) : invisible, intangible, invincible." })
    l[#l + 1] = Sous("Joueurs en ligne", "group", "joueurs", nil,
        { desc = D("Voir les ", N(nb), " joueurs connectés, chercher un pseudo et agir sur l'un d'eux.") })
    l[#l + 1] = Sous("Reports des joueurs", "report_user", "reports", nil,
        { badge = (et.reports or 0) > 0 and et.reports or nil,
          desc = D("Les demandes d'aide des joueurs : prendre en charge, y aller, fermer.") })
    l[#l + 1] = Sous("Actions rapides", "lightning", "rapides", nil,
        { desc = "Sur toi : invisible, invincible, débloquer, téléportation où tu vises, retour à ta position." })
    l[#l + 1] = Sous("Annonces et événements", "transmit", "annonces", nil,
        { desc = "Annonces, message au staff, compte à rebours, écran noir, météo." })
    l[#l + 1] = Sous("Serveur et monde du jeu", "world", "monde", nil,
        { desc = "Terrains, drapeaux, convoi, barrières, épidémie, coffres et règles du serveur." })
    l[#l + 1] = Sous("Bannissements et hors ligne", "delete", "horsligne", nil,
        { desc = "Bannir ou débannir un SteamID, retrouver un joueur absent, avertissements." })
    l[#l + 1] = Sous("Journal du staff", "book_open", "journal", nil,
        { perm = "ark_menustaff_journal", desc = "Les dernières actions faites avec ce menu (qui, quoi, sur qui)." })
    l[#l + 1] = Sous("Outils développeur", "wrench", "dev", nil,
        { perm = "ark_menustaff_dev", desc = "Positions, entité visée, compteurs. Pour la Direction." })
    return { titre = "Accueil", compteurIc = "icon16/group.png", compteur = nb .. " / " .. max, lignes = l }
end

-- ----------------------------------------------------------------------------
-- Joueurs en ligne + recherche
-- ----------------------------------------------------------------------------
local function Correspond(p, f)
    if f == "" then return true end
    f = string.lower(f)
    if string.find(string.lower(p:Nick()), f, 1, true) then return true end
    if string.find(string.lower(NomRP(p)), f, 1, true) then return true end
    if tostring(p:UserID()) == f or p:SteamID() == string.upper(f) then return true end
    return false
end

E.joueurs = function(_, e)
    local f = e.filtre or ""
    local liste = {}
    for _, p in ipairs(player.GetAll()) do
        if Correspond(p, f) then liste[#liste + 1] = p end
    end
    table.sort(liste, function(a, b) return a:UserID() < b:UserID() end)
    local l = {}
    for _, p in ipairs(liste) do
        local staff = MS.EstStaff(p)
        local faction = p:GetNWString("CharacterFaction", "")
        l[#l + 1] = {
            t = NomRP(p), prefixe = "[" .. p:UserID() .. "]", suffixe = "| " .. p:Nick(),
            ic = I(staff and "shield" or (p:IsBot() and "user_gray" or "user")), staff = staff, type = "sous",
            desc = D(Bd(NomRP(p)), faction ~= "" and " · " or "", V(faction), " · rang ", V(p:GetUserGroup()), " · ping ", N(p:Ping())),
            ouvrir = function() MS.Ouvrir("joueur", p) end,
        }
    end
    return {
        titre = "Joueurs en ligne", lignes = l, recherche = "Rechercher un joueur (pseudo, nom RP, ID)", rechercheAide = "Entrée pour taper un pseudo, un nom RP, un ID ou un SteamID ; la liste se filtre à chaque lettre.",
        rechercheNb = f ~= "" and (#liste .. " trouvé" .. (#liste > 1 and "s" or "")) or nil,
        vide = "Personne ne correspond à « " .. f .. " ».",
    }
end

-- ----------------------------------------------------------------------------
-- Fiche d'un joueur : toutes les actions
-- ----------------------------------------------------------------------------
local choixMemo = {}   -- dernier choix (durée de ban) gardé d'une fiche à l'autre
local SC = MS.SAM

local function Parti() return { titre = "Joueur parti", lignes = {}, vide = "Ce joueur s'est déconnecté. Retour pour revenir." } end

E.joueur = function(p, e)
    if not IsValid(p) then return Parti() end
    e.attend = "infos"
    local inf = Cache.infos[p:SteamID()] or {}
    local nom = NomRP(p)
    local soi = p == Moi()
    local l = {}
    l[#l + 1] = Sous("Informations du joueur", "information", "infos", p,
        { desc = "Personnage, faction, rang, temps de jeu, SteamID (copiable)." })
    if not soi then
        l[#l + 1] = A("Aller vers lui", "user_go", "aller", { cible = p, desc = "Te téléporte à côté de " .. nom .. "." })
        l[#l + 1] = A("L'amener vers moi", "arrow_in", "amener", { cible = p,
            desc = D("L'amène devant toi. ", Bd("Le renvoyer à sa place"), " le remet où il était.") })
        l[#l + 1] = A("Le renvoyer à sa place", "arrow_undo", "renvoyer", { cible = p,
            desc = inf.posAvant and "Le remet là où il était avant que tu l'amènes." or "Il faut d'abord l'avoir amené." })
        l[#l + 1] = A("Le regarder (caméra)", "eye", "regarder", { cible = p,
            desc = "Ta caméra suit ses yeux. Accueil → « Arrêter de regarder » pour revenir." })
        l[#l + 1] = A("Geler", "lock", "geler", { cible = p, type = "bascule", etat = p:GetNWBool("ArkMS_Gele", false),
            desc = "Il ne peut plus bouger ni attaquer. Entrée à nouveau pour le dégeler." })
    end
    l[#l + 1] = A("Réanimer (sortir du KO)", "pill", "reanimer", { cible = p, desc = "Le relève s'il est à terre ou KO." })
    l[#l + 1] = A("Soigner (vie au maximum)", "heart", "soigner", { cible = p, desc = "Vie et chakra au maximum." })
    l[#l + 1] = A("Nourrir", "cake", "nourrir", { cible = p, desc = "Remet sa faim au maximum." })
    if not soi then
        l[#l + 1] = A("Lui envoyer un message", "email", "message", { cible = p, saisie = "Message à " .. nom,
            desc = "Message privé qui s'affiche chez lui (notification + chat)." })
        l[#l + 1] = Sous("Sanctions", "error", "sanctions", p,
            { desc = "Avertir, expulser, bannir, rendre muet, couper le micro, cellule, rang staff." })
    end
    l[#l + 1] = Sous("Personnage", "user_edit", "perso", p,
        { desc = "Inventaire, ryos, points, niveaux, objet, prénom, village, clan, classe, métier, remises à zéro." })
    l[#l + 1] = Sous("Santé et déblocage", "heart_add", "sante", p,
        { desc = "Débloquer, réapparaître, soins médicaux complets, sang, maladie, bouddha." })
    l[#l + 1] = Sous("Rôles et statuts", "award_star_gold_1", "roles", p,
        { desc = "Perso d'animation, animateur, streamer, hôpital, académie, chakra particulier, Kekkei Genkai." })
    l[#l + 1] = Sous("Animation", "controller", "anim_joueur", p,
        { desc = "Écran noir, tête cachée, cosmétiques et équipement rangés, touches remises à zéro." })
    return { titre = nom, lignes = l }
end

-- ---------------------------------------------------------------- sous-écrans de la fiche
E.sanctions = function(p)
    if not IsValid(p) then return Parti() end
    local nom = NomRP(p)
    local function memo(cle) return function(ligne) choixMemo[cle] = ligne.idx end end
    local l = {}
    l[#l + 1] = A("Avertir", "error", "avertir", { cible = p, danger = true, saisie = "Motif de l'avertissement",
        desc = "Avertissement officiel (enregistré au casier). Tu écris le motif." })
    local k = A("Expulser du serveur", "door_out", "expulser", { cible = p, danger = true, confirmer = true,
        saisie = "Motif de l'expulsion", desc = "Le déconnecte avec ton motif. Il peut revenir." })
    k.confirmeTexte = "Appuie encore sur Entrée pour expulser " .. nom .. "."
    l[#l + 1] = k
    local b = A("Bannir", "delete", "bannir", { cible = p, danger = true, confirmer = true, idx = choixMemo.ban or 2,
        onChange = memo("ban"), saisie = "Motif du bannissement" })
    b.descFn = function(ligne)
        local v = ligne.valeurs and ligne.valeurs[ligne.idx or 1]
        return { D(Bd("Durée : "), N(v and v.t or "?"), " · le motif est demandé à la validation."),
                 D("← → pour la durée. Entrée deux fois pour bannir.") }
    end
    b.confirmeTexte = "Appuie encore sur Entrée pour bannir " .. nom .. "."
    l[#l + 1] = b
    l[#l + 1] = Sep("Chat, vocal, cellule")
    SC.Lignes(SC.Catalogue.sanctions, p, l)
    return { titre = "Sanctions · " .. nom, lignes = l }
end

local function EcranCatalogue(titre, cle)
    return function(p)
        if not IsValid(p) then return Parti() end
        return { titre = titre .. " · " .. NomRP(p), lignes = SC.Lignes(SC.Catalogue[cle], p),
                 vide = "Aucune de ces commandes n'existe sur ce serveur." }
    end
end
E.perso       = EcranCatalogue("Personnage", "perso")
E.sante       = EcranCatalogue("Santé", "sante")
E.roles       = EcranCatalogue("Rôles", "roles")
E.anim_joueur = EcranCatalogue("Animation", "anim_joueur")

--- Ouvre la fiche d'un joueur sur la ligne d'une action (clic droit → motif à écrire).
--- `id` = action du menu ou commande SAM ; cherchée dans la fiche ou dans son sous-écran.
local OU = { avertir = "sanctions", expulser = "sanctions", bannir = "sanctions", giveitem = "perso", addryos = "perso" }
function MS.OuvrirFicheSur(cible, id)
    if not IsValid(cible) then return end
    MS.Afficher(true)
    if not MS.M.ouvert then return end
    MS.Ouvrir("joueurs")
    MS.Ouvrir("joueur", cible)
    if OU[id] then MS.Ouvrir(OU[id], cible) end
    local e = MS.Haut()
    for i, l in ipairs(e and e.vue and e.vue.lignes or {}) do
        if l.action == id or l.samcmd == id then e.sel = i e.haut = math.max(1, i - 5) break end
    end
    MS.PreparerDesc()
end

-- ----------------------------------------------------------------------------
-- Informations d'un joueur (données du serveur)
-- ----------------------------------------------------------------------------
E.infos = function(p, e)
    if not IsValid(p) then return { titre = "Joueur parti", lignes = {} } end
    e.attend = "infos"
    Charger(e, "infos", p)
    local t = Cache.infos[p:SteamID()]
    if not t then return { titre = NomRP(p), lignes = { Info("Chargement…", "hourglass") } } end
    local l = {
        Info("Personnage", "user", t.nomRP or NomRP(p)),
        Info("ID du personnage", "vcard", tostring(t.charId or "?"), tostring(t.charId or "")),
        Info("Faction", "flag_blue", t.faction or "—"),
        Info("Grade", "award_star_gold_1", t.grade or "—"),
        Info("Clan", "group", t.clan or "—"),
        Info("Ryos", "money", t.argent and string.Comma(t.argent) or "—"),
        Info("Vie", "heart", t.vie or "—"),
        Info("Rang staff", "shield", t.rang or "user"),
        Info("Temps de jeu", "time", t.tempsJeu or "—"),
        Info("Pseudo Steam", "user_gray", t.nick, t.nick),
        Info("SteamID", "key", t.steamid, t.steamid),
        Info("SteamID64", "key", t.steamid64, t.steamid64),
    }
    return { titre = NomRP(p), lignes = l }
end

-- ----------------------------------------------------------------------------
-- Reports
-- ----------------------------------------------------------------------------
E.reports = function(_, e)
    e.attend = "reports"
    Charger(e, "reports")
    local liste = Cache.reports
    if not liste then return { titre = "Reports", lignes = { Info("Chargement…", "hourglass") } } end
    local f = e.filtre or ""
    local l, ouverts, vus = {}, 0, 0
    for _, r in ipairs(liste) do
        if not r.ferme then ouverts = ouverts + 1 end
        if not r.ferme and Filtre(f, r.id, r.auteur, r.texte, r.motif, r.prisPar) then
            vus = vus + 1
            l[#l + 1] = { t = r.auteur or "?", prefixe = "#" .. r.id, suffixe = "· " .. (r.prisPar and ("pris par " .. r.prisPar) or (r.motif or "")),
                ic = I(r.prisPar and "status_away" or "status_busy"), type = "sous",
                desc = { D(Bd("#" .. r.id), " · il y a ", N(r.depuis or "?"), " · ", V(r.auteur or "?")), D("« " .. (r.texte or "") .. " »") },
                ouvrir = function() MS.Ouvrir("report", r) end }
        end
    end
    local fermes = {}
    for _, r in ipairs(liste) do if r.ferme and Filtre(f, r.id, r.auteur, r.texte, r.prisPar) then fermes[#fermes + 1] = r vus = vus + 1 end end
    if #fermes > 0 then
        l[#l + 1] = Sep("Fermés récemment")
        for i = 1, math.min(5, #fermes) do
            local r = fermes[i]
            l[#l + 1] = { t = r.auteur or "?", prefixe = "#" .. r.id, suffixe = "· fermé par " .. (r.prisPar or "?"),
                ic = I("accept"), type = "info", desc = D("« " .. (r.texte or "") .. " »") }
        end
    end
    return { titre = "Reports", compteurIc = "icon16/report_user.png", compteur = ouverts .. " en attente", lignes = l,
             recherche = "Rechercher un report (joueur, texte, n°)", rechercheNb = Trouves(f, vus),
             vide = f ~= "" and ("Aucun report ne correspond à « " .. f .. " ».") or "Aucun report en attente." }
end

-- gestes sur un report : net d'ark_tickets_v2 (il se protège lui-même : permissions ticket_*, idempotence)
local function GesteTicket(id, geste)
    if util.NetworkStringToID("ARK_T2_StaffAction") == 0 then
        notification.AddLegacy("Système de tickets absent sur ce serveur.", NOTIFY_ERROR, 3)
        return
    end
    net.Start("ARK_T2_StaffAction")
    net.WriteUInt(id, 32)
    net.WriteString(geste)
    net.WriteString("")
    net.SendToServer()
    timer.Simple(0.8, function() MS.Demander("reports") end)
end
local function PermTicket(perm)
    if ARK_STAFF and ARK_STAFF.Access and ARK_STAFF.Access.PlayerHas then return ARK_STAFF.Access.PlayerHas(Moi(), perm) end
    return true
end

E.report = function(r)
    local id = tonumber(r.id) or 0
    local function G(t, ic, geste, perm, opts)
        opts = opts or {}
        local l = { t = t, ic = I(ic), type = "action", desc = opts.desc, confirmer = opts.confirmer, confirmeTexte = opts.confirmeTexte,
                    onEntree = function() GesteTicket(id, geste) if opts.retour then MS.Retour() end end }
        if not PermTicket(perm) then l.verrou = "Ton grade n'a pas la permission « " .. perm .. " » (Gestion Accès)." end
        return l
    end
    return { titre = "Report #" .. id, lignes = {
        G("Prendre en charge", "accept", "claim", "ticket_claim", { desc = "Le report devient le tien ; le joueur est prévenu." }),
        G("Aller vers le joueur", "user_go", "tp", "ticket_teleport", { desc = "Te téléporte près de " .. (r.auteur or "lui") .. "." }),
        G("L'amener en zone staff", "arrow_in", "bring", "ticket_teleport", { desc = "Vous deux en zone staff ; il revient à sa place à la fermeture." }),
        G("Marquer comme réglé", "tick", "resolve", "ticket_close", { confirmer = true, retour = true,
            confirmeTexte = "Appuie encore sur Entrée : report réglé.", desc = "Réglé : le joueur est prévenu et tu gagnes ta récompense." }),
        G("Fermer sans suite", "cross", "close", "ticket_close", { confirmer = true, retour = true,
            confirmeTexte = "Appuie encore sur Entrée pour fermer ce report.", desc = "Ferme le report sans le marquer réglé." }),
        Info("Auteur", "user", r.auteur or "?"),
        Info("Catégorie", "comment", r.motif or "—"),
    } }
end

-- ----------------------------------------------------------------------------
-- Actions rapides
-- ----------------------------------------------------------------------------
E.rapides = function(_, e)
    e.attend = "etat"
    local et = Cache.etat or {}
    local l = {
        A("Invisible (sans le mode staff)", "eye", "invisible", { type = "bascule", etat = et.invisible, desc = "Les joueurs ne te voient plus (cloak)." }),
        A("Invincible (sans le mode staff)", "shield", "invincible", { type = "bascule", etat = et.invincible, desc = "Tu ne prends plus de dégâts (god)." }),
        A("Me téléporter où je vise", "world_go", "tp_viseur", { desc = "Vise un endroit puis Entrée." }),
        A("Revenir à ma position d'avant", "arrow_undo", "tp_retour",
            { desc = et.posAvant and "Retour là où tu étais avant ta dernière téléportation." or "Aucune position gardée." }),
        A("Salle du démon : côté MJ", "door_in", "salle_demon",
            { desc = "Derrière la grille du sceau, face aux joueurs. Seul accès avec le noclip." }),
        A("Salle du démon : côté joueurs", "door_in", "salle_demon_joueurs",
            { desc = "Devant la grille, dans l'eau. Pas de téléporteur : « Amener » y fait venir un joueur." }),
        A("Salle des builders", "brick", "salle_builders",
            { desc = "Grande salle fermée pour construire (3 840 x 6 272 u, 1 536 u de haut). Seul accès avec le noclip." }),
    }
    SC.Lignes(SC.Catalogue.soi, nil, l)
    return { titre = "Actions rapides", lignes = l }
end

-- ----------------------------------------------------------------------------
-- Terrains d'entraînement
-- ----------------------------------------------------------------------------
E.terrains = function(_, e)
    e.attend = "terrains"
    Charger(e, "terrains")
    local liste = Cache.terrains
    if not liste then return { titre = "Terrains d'entraînement", lignes = { Info("Chargement…", "hourglass") } } end
    local l = SC.Lignes(SC.Catalogue.terrains, nil)
    if #l > 0 then l[#l + 1] = Sep("Un par un") end
    for _, t in ipairs(liste) do
        local li = A(t.nom, t.ouvert and "flag_green" or "flag_red", "terrain", { arg = t.id, idx = t.ouvert and 1 or 2 })
        li.valCouleur = t.ouvert and MS.C.vertClair or MS.C.rouge
        li.desc = D("← → change l'état, Entrée applique. ", N(t.dedans or 0), " joueur(s) dedans.")
        l[#l + 1] = li
    end
    for _, t in ipairs(liste) do
        l[#l + 1] = A("Aller : " .. t.nom, "user_go", "terrain_aller", { arg = t.id })
    end
    return { titre = "Terrains d'entraînement", lignes = l, vide = "Aucun terrain trouvé sur cette map." }
end

-- ----------------------------------------------------------------------------
-- Coffres
-- ----------------------------------------------------------------------------
E.coffres = function(_, e)
    e.attend = "coffres"
    Charger(e, "coffres")
    local c = Cache.coffres or {}
    local l = {
        Sous("Replacer les coffres de Kiri", "package_go", "coffres_kiri", nil, { perm = "ark_chests_manage",
            desc = "Nouvelle map : chaque coffre de Kiri, posé là où tu vises en deux Entrée. Les replacés se cochent." }),
        A("Poser un coffre où je vise", "package_add", "coffre_poser", { desc = "Pose un coffre au sol visé ; on le règle ensuite avec ark_chest_setup." }),
        A("Retirer le coffre que je vise", "package_delete", "coffre_retirer", { confirmer = true, desc = "Vise le coffre puis Entrée deux fois." }),
    }
    if c.nombre then l[#l + 1] = Info("Coffres sur la map", "box", tostring(c.nombre)) end
    l[#l + 1] = Sep("Gestion")
    SC.Lignes(SC.Catalogue.coffres, nil, l)
    return { titre = "Coffres", lignes = l }
end

-- ----------------------------------------------------------------------------
-- Coffres de Kiri à replacer (rp_arkaia_v2, 14/11/2026)
-- ----------------------------------------------------------------------------
-- Kiri a été refait : ses coffres sont restés aux anciennes coordonnées. Une ligne
-- par coffre : Entrée deux fois = il se pose là où tu vises (le même geste que
-- !coffredeplacer : ARK_STAFF_RelocateChest, permissions et journal du serveur) ;
-- ← → bascule sur « Y aller ». Un coffre replacé d'ici se coche (gardé sur ce PC,
-- data/ark_menustaff_kiri.json), la liste se relit après chaque pose.
local KIRI_Z = -5000          -- sous le pays neutre (-4683) : ancienne et nouvelle Kiri
local FICHIER_KIRI = "ark_menustaff_kiri.json"
local kiriFaits, kiriEnvoye

local function KiriFaits()
    if not kiriFaits then
        kiriFaits = util.JSONToTable(file.Read(FICHIER_KIRI, "DATA") or "") or {}
    end
    return kiriFaits
end

local function KiriNoter(id, fait)
    KiriFaits()[tostring(id)] = fait and os.time() or nil
    file.Write(FICHIER_KIRI, util.TableToJSON(kiriFaits))
end

local function KiriRecharger()
    net.Start("ARK_STAFF_RequestChestList")
    net.SendToServer()
end

-- La liste arrive par ARK_BIGNET, sous un identifiant à nous : le panneau des
-- coffres de l'ancien menu garde le sien.
if ARK_BIGNET and ARK_BIGNET.Receive then
    ARK_BIGNET.Receive("ARK_STAFF_SendChestList", function(payload)
        local liste = {}
        for _, r in ipairs(istable(payload) and istable(payload.rows) and payload.rows or {}) do
            local z = tonumber(r.pos_z)
            if z and z < KIRI_Z then liste[#liste + 1] = r end
        end
        table.sort(liste, function(a, b)
            return string.lower(tostring(a.chest_name or "")) < string.lower(tostring(b.chest_name or ""))
        end)
        Cache.coffresKiri = { lignes = liste, err = istable(payload) and payload.err or nil }
        if MS.M.ouvert then
            local h = MS.Haut()
            if h and h.attend == "coffres_kiri" then MS.Rafraichir(true) end
        end
    end, "menu_staff_kiri")
end

-- net.Receive n'a qu'une place : on la prend à l'ouverture de l'écran (l'ancien
-- panneau reprend la sienne à sa propre ouverture). La liste relue après une
-- pose sert aussi ce panneau-là, qui écoute sous son identifiant.
local function KiriEcouterReponse()
    net.Receive("ARK_STAFF_RelocateChestResponse", function()
        local ok, msg = net.ReadBool(), net.ReadString()
        if ok and kiriEnvoye then KiriNoter(kiriEnvoye, true) end
        kiriEnvoye = nil
        notification.AddLegacy("[Coffres] " .. msg, ok and NOTIFY_GENERIC or NOTIFY_ERROR, 4)
        surface.PlaySound(ok and "buttons/button14.wav" or "buttons/button10.wav")
        if ok then KiriRecharger() end
    end)
end

local function KiriNom(r, id)
    local n = tostring(r.chest_name or "")
    if n == "" then n = tostring(r.meta_name or "") end
    if n == "" then n = "Coffre n°" .. id end
    return n
end

E.coffres_kiri = function(_, e)
    e.attend = "coffres_kiri"
    e.recharger = KiriRecharger
    if not e.demande then
        e.demande = true
        KiriEcouterReponse()
        KiriRecharger()
    end
    local c = Cache.coffresKiri
    if not c then
        return { titre = "Coffres de Kiri", lignes = {}, vide = "Chargement de la liste des coffres…" }
    end
    if c.err then return { titre = "Coffres de Kiri", lignes = {}, vide = tostring(c.err) } end

    local f = e.filtre or ""
    local faits = KiriFaits()
    local verrou
    if not MS.Peut(Moi(), "ark_chests_manage") then
        verrou = "Réservé au rang " .. MS.RangRequis("ark_chests_manage") .. " (ou plus). Ton rang : " .. Moi():GetUserGroup() .. "."
    end
    local l, reste, vus = {}, 0, 0
    for _, r in ipairs(c.lignes) do
        local id = tonumber(r.spawn_id or r.chest_id) or 0
        local fait = faits[tostring(id)] ~= nil
        if not fait then reste = reste + 1 end
        local nom = KiriNom(r, id)
        if id > 0 and Filtre(f, nom, r.chest_type, r.owner_identifier, id) then
            vus = vus + 1
            l[#l + 1] = {
                t = nom, ic = I(fait and "accept" or "package"), type = "choix",
                valeurs = { { t = "Poser où je vise" }, { t = "Y aller" } }, idx = 1,
                confirmer = true, verrou = verrou,
                confirmeTexte = "Entrée encore : « " .. nom .. " » (l'action affichée à droite).",
                desc = (fait and "Replacé. " or "À replacer. ")
                    .. "Entrée deux fois : le coffre se pose là où tu vises. ← → : Y aller. "
                    .. string.format("Type %s, n°%d, position %d %d %d.", tostring(r.chest_type or "?"), id,
                        tonumber(r.pos_x) or 0, tonumber(r.pos_y) or 0, tonumber(r.pos_z) or 0),
                onEntree = function(ligne)
                    if (ligne.idx or 1) == 1 then
                        kiriEnvoye = id
                        net.Start("ARK_STAFF_RelocateChest") net.WriteUInt(id, 32) net.SendToServer()
                    else
                        net.Start("ARK_STAFF_TeleportToChest") net.WriteUInt(id, 32) net.SendToServer()
                    end
                end,
            }
        end
    end
    l[#l + 1] = Sep("Liste")
    l[#l + 1] = { t = "Relire la liste", ic = I("arrow_refresh"), type = "action",
                  desc = "Relit les coffres et leurs positions depuis le serveur.", onEntree = KiriRecharger }
    l[#l + 1] = { t = "Décocher tous les coffres", ic = I("arrow_undo"), type = "action", confirmer = true,
                  desc = "Remet tous les coffres en « à replacer » (sur ce PC seulement).",
                  onEntree = function()
                      kiriFaits = {}
                      file.Write(FICHIER_KIRI, "{}")
                      MS.Rafraichir(true)
                  end }
    return { titre = "Coffres de Kiri", compteurIc = I("package"), compteur = reste .. " à replacer", lignes = l,
             recherche = "Rechercher un coffre (nom, type, n°)", rechercheNb = Trouves(f, vus),
             vide = (#c.lignes == 0) and "Aucun coffre sous le pays neutre (Kiri)." or nil }
end

-- ----------------------------------------------------------------------------
-- Annonces
-- ----------------------------------------------------------------------------
E.annonces = function()
    return { titre = "Annonces et événements", lignes = SC.Lignes(SC.Catalogue.annonces, nil) }
end

-- ----------------------------------------------------------------------------
-- Serveur et monde du jeu
-- ----------------------------------------------------------------------------
local function Simple(titre, cle)
    return function() return { titre = titre, lignes = SC.Lignes(SC.Catalogue[cle], nil), vide = "Rien de disponible sur ce serveur." } end
end
E.drapeaux  = Simple("Drapeaux", "drapeaux")
E.convoi    = Simple("Convoi officiel", "convoi")
E.barrieres = Simple("Barrières de village", "barrieres")
E.maladie   = Simple("Épidémie", "maladie")
E.horsligne = Simple("Bannissements et hors ligne", "horsligne")
E.serveur   = Simple("Règles du serveur", "serveur")

E.monde = function()
    return { titre = "Serveur et monde du jeu", lignes = {
        Sous("Terrains d'entraînement", "flag_green", "terrains", nil,
            { perm = "ark_training_zone", desc = "Ouvrir ou fermer les terrains, un par un ou tous, et y aller." }),
        Sous("Drapeaux", "flag_blue", "drapeaux", nil, { desc = "Figer les captures, état, et les gestes de la Direction." }),
        Sous("Convoi officiel", "lorry", "convoi", nil, { desc = "Où il en est, le lancer, l'arrêter." }),
        Sous("Barrières de village", "shield_go", "barrieres", nil, { desc = "Armer ou désarmer l'alerte d'un village." }),
        Sous("Épidémie", "bug", "maladie", nil, { desc = "Bonbonnes de gaz, état des malades, tout guérir." }),
        Sous("Coffres", "package", "coffres", nil, { desc = "Poser, retirer, bilan, banque." }),
        Sous("Règles du serveur", "cog", "serveur", nil, { desc = "Anti-NLR, équipement à la mort, villages ouverts, nettoyage." }),
    } }
end

-- ----------------------------------------------------------------------------
-- Journal
-- ----------------------------------------------------------------------------
local NOMS_ACTIONS = {
    aller = "est allé vers", amener = "a amené", renvoyer = "a renvoyé", regarder = "a regardé", geler = "a gelé/dégelé",
    reanimer = "a réanimé", soigner = "a soigné", nourrir = "a nourri", message = "a écrit à", objet = "a donné un objet à",
    argent = "a donné des ryos à", avertir = "a averti", expulser = "a expulsé", bannir = "a banni",
    mode_staff = "mode staff", noclip = "noclip", invisible = "invisible", invincible = "invincible",
    tp_viseur = "téléport. viseur", tp_retour = "retour position", salle_demon = "salle du démon", salle_demon_joueurs = "salle du démon (joueurs)", salle_builders = "salle des builders", annonce = "annonce", annonce_staff = "message staff",
    terrain = "terrain", terrain_aller = "est allé au terrain", coffre_poser = "a posé un coffre", coffre_retirer = "a retiré un coffre",
    report_prendre = "a pris le report", report_aller = "est allé au report", report_fermer = "a fermé le report",
}
-- « sam:kick » → libellé du catalogue, sinon « !kick »
local nomsSam
function MS.NomCommande(action)
    local cmd = string.match(action or "", "^sam:(.+)$")
    if not cmd then return action end
    if not nomsSam then
        nomsSam = {}
        for _, liste in pairs(SC.Catalogue) do
            for _, d in ipairs(liste) do if d.cmd and not nomsSam[d.cmd] then nomsSam[d.cmd] = d.t end end
        end
    end
    return nomsSam[cmd] and ("· " .. string.lower(nomsSam[cmd]) .. " ·") or ("!" .. cmd)
end

E.journal = function(_, e)
    e.attend = "journal"
    Charger(e, "journal")
    local j = Cache.journal
    if not j then return { titre = "Journal du staff", lignes = { Info("Chargement…", "hourglass") } } end
    local f = e.filtre or ""
    local l = {}
    for _, x in ipairs(j) do
        local quoi = NOMS_ACTIONS[x.action] or MS.NomCommande(x.action)
        if Filtre(f, x.admin, x.cible, quoi, x.detail, x.adminId) then
        l[#l + 1] = { t = x.admin .. " " .. quoi .. (x.cible and (" " .. x.cible) or ""), ic = I("page_white_text"), type = "info",
            droite = os.date("%H:%M", x.t),
            desc = D(Bd(os.date("%d/%m %H:%M:%S", x.t)), " · ", V(x.adminId), x.detail and (" · " .. x.detail) or "") }
        end
    end
    return { titre = "Journal du staff", lignes = l, recherche = "Rechercher (staff, joueur, action)", rechercheNb = Trouves(f, #l),
             vide = f ~= "" and ("Rien ne correspond à « " .. f .. " ».") or "Aucune action depuis le démarrage du serveur." }
end

-- ----------------------------------------------------------------------------
-- Outils développeur (rien qui modifie le serveur)
-- ----------------------------------------------------------------------------
E.dev = function()
    local p = Moi()
    local pos, ang = p:GetPos(), p:EyeAngles()
    local sPos = string.format("Vector(%d, %d, %d)", pos.x, pos.y, pos.z)
    local sAng = string.format("Angle(%d, %d, 0)", ang.p, ang.y)
    local tr = p:GetEyeTrace()
    local ent = tr.Entity
    local sVise = string.format("Vector(%d, %d, %d)", tr.HitPos.x, tr.HitPos.y, tr.HitPos.z)
    local l = {
        Info("Ma position", "map", sPos, sPos),
        Info("Mes angles", "arrow_rotate_clockwise", sAng, sAng),
        Info("Point visé", "zoom", sVise, sVise),
    }
    if IsValid(ent) then
        l[#l + 1] = Info("Entité visée", "brick", ent:GetClass() .. " #" .. ent:EntIndex(), ent:GetClass())
        if ent:GetModel() then l[#l + 1] = Info("Modèle", "box", string.GetFileFromFilename(ent:GetModel()), ent:GetModel()) end
    end
    l[#l + 1] = Info("Map", "world", game.GetMap(), game.GetMap())
    l[#l + 1] = Info("Entités (client)", "chart_bar", tostring(#ents.GetAll()))
    return { titre = "Outils développeur", lignes = l }
end

