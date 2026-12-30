-- oink.industries
-- lua source: addons/ark_tickets_v2/lua/ark_ticketsv2/sh_ticketsv2_config.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Systeme de tickets V2 — config partagee (categories, formulaires,
-- statuts, reglages IA). Pilote l'UI joueur, le panel staff et l'IA.

ARK_TICKETS2 = ARK_TICKETS2 or {}
local C = {}
ARK_TICKETS2.Config = C

-- ── Statuts d'un ticket ──────────────────────────────────────────────────────
-- open            : cree, pas encore traite
-- ai_working      : l'IA analyse
-- awaiting_player : l'IA (ou un staff) attend une info/complement du joueur
-- needs_staff     : escalade -> a traiter par un humain
-- resolved        : regle (par l'IA ou un staff)
-- closed          : ferme sans resolution (annule / doublon / bruit)
C.Status = {
    OPEN            = "open",
    AI_WORKING      = "ai_working",
    AWAITING_PLAYER = "awaiting_player",
    NEEDS_STAFF     = "needs_staff",
    RESOLVED        = "resolved",
    CLOSED          = "closed",
}

C.StatusLabel = {
    open            = "Ouvert",
    ai_working      = "IA en analyse",
    awaiting_player = "En attente joueur",
    needs_staff     = "A traiter (staff)",
    resolved        = "Resolu",
    closed          = "Ferme",
}

-- Teintes de la charte ARK_UI : info, violet, or, rouge, vert, gris muet
C.StatusColor = {
    open            = { 86, 152, 230 },
    ai_working      = { 150, 120, 235 },
    awaiting_player = { 236, 176, 70 },
    needs_staff     = { 226, 84, 84 },
    resolved        = { 76, 189, 118 },
    closed          = { 97, 110, 131 },
}

-- Qui a resolu (colonne resolved_by prefixee).
C.ResolvedBy = { AI = "ai", STAFF = "staff" }

-- ── Priorite (barème d'importance, evaluee par l'IA a l'analyse) ──────────────
-- urgent : danger actif pour le serveur / les joueurs -> traiter en premier.
-- medium : demande legitime a traiter mais sans urgence.
-- low    : question / aide / bruit.
C.Priority = { URGENT = "urgent", MEDIUM = "medium", LOW = "low" }
C.PriorityValid = { urgent = true, medium = true, low = true }
C.PriorityLabel = { urgent = "Urgent", medium = "Moyen", low = "Faible" }
C.PriorityColor = { urgent = { 224, 72, 66 }, medium = { 224, 169, 78 }, low = { 120, 150, 128 } }
-- Rang de tri (desc) : urgent en haut de la liste staff.
C.PriorityRank  = { urgent = 3, medium = 2, low = 1 }

-- Barème donne a l'IA pour classer chaque ticket. Volontairement concret.
C.PriorityGuide = table.concat({
    "URGENT : trolleur/cheateur EN COURS, exploit/dupe, bug majeur bloquant plusieurs joueurs,",
    "         abus de pouvoir staff, RPK de masse, contenu choquant/illegal, menace serveur.",
    "MOYEN  : conflit RP/HRP a arbitrer, demande de technique/give a verifier, bug non bloquant,",
    "         erreur d'attribution isolee, objet/argent perdu a instruire.",
    "FAIBLE : question generale, demande d'aide, cosmetique, doublon, hors-sujet, bruit.",
}, "\n")

-- Priorite par defaut par categorie (fallback quand l'IA est indispo/en echec).
C.DefaultPriority = {
    rename     = "low",
    bug        = "medium",
    clan_grade = "low",
    lost       = "medium",
    other      = "low",
}
function C.PriorityFor(catId)
    return C.DefaultPriority[catId] or "medium"
end

-- ── Reglages IA ──────────────────────────────────────────────────────────────
C.AI = {
    Enabled              = true,
    Model                = "",     -- "" = modele par defaut de ARK_AI
    -- L'IA agit comme un MODERATEUR : elle ne resout AUTO que si elle comprend
    -- ET peut regler avec une confiance >= ce seuil. Sinon -> escalade staff.
    ConfidenceThreshold  = 0.80,
    -- Nombre max d'allers-retours "demande d'info" avant escalade forcee.
    MaxClarifications    = 3,
    -- Plafonds durs sur les actions economiques (jamais depasses, meme a >80%).
    Caps = {
        ryos  = 5000,   -- max ryos qu'une resolution IA peut accorder
        gems  = 0,      -- gemmes = premium : 0 => l'IA n'en donne jamais (escalade)
        items = 1,      -- max 1 item par resolution IA
        levels = 0,     -- l'IA ne donne pas de niveaux (claims non verifiables)
        skill_points = 0,
    },
}

-- ── Categories + formulaires structures ──────────────────────────────────────
-- Chaque champ de formulaire : { key, label, type, required, max, placeholder,
--   options (pour type="choice"), help }. type in { text, textarea, choice, number }.
-- ai_hint : contexte donne a l'IA pour cette categorie.
-- ai_resolvable : true si l'IA a le droit de tenter une resolution auto ;
--   false => toujours escalade (l'IA peut quand meme resumer/qualifier).
C.Categories = {
    {
        id = "rename",
        label = "Changer de nom RP",
        icon = "icon16/user_edit.png",
        color = { 95, 181, 122 },
        -- 22/12/2026 (Slayn, apres la plainte du staff : les joueurs ne changent
        -- plus de nom seuls) : le nom se DEMANDE chez le chirurgien et le staff
        -- tranche sur le hub (ark_characters/sv_nom_demandes.lua). Le ticket ne
        -- renomme plus : aucune action, jamais de resolution par l'IA, qui renvoie
        -- au chirurgien (un seul circuit, trace) ou escalade au staff.
        ai_resolvable = false,
        actions = {},          -- AUCUNE action : l'IA ne renomme jamais (rename_character retire)
        ai_hint = "Le joueur veut changer le nom RP (prenom/nom) de son personnage. Le nom ne se change " ..
                  "PLUS par ticket : il se DEMANDE chez le PNJ chirurgien, en jeu. Le joueur y tape son " ..
                  "nouveau nom, la demande part au staff (MJ, RMJ) qui l'accepte ou la refuse sur le hub, " ..
                  "et le joueur est prevenu de la reponse. => decision=close, avec un message poli qui " ..
                  "l'envoie au chirurgien (reprendre le nom voulu s'il est donne). S'il explique ne pas " ..
                  "pouvoir le faire chez le chirurgien (bloque, erreur affichee) => escalate.",
        form = {
            { key = "new_name", label = "Nouveau nom RP complet", type = "text",
              required = true, max = 64, placeholder = "Ex : Kaito Uchiha",
              help = "Le nom se demande chez le PNJ chirurgien en jeu : le staff l'accepte ou la refuse." },
            { key = "reason", label = "Raison (optionnel)", type = "textarea",
              required = false, max = 300, placeholder = "Faute de frappe, changement RP..." },
        },
    },
    {
        id = "bug",
        label = "Bug / probleme technique",
        icon = "icon16/bug.png",
        color = { 224, 169, 78 },
        ai_resolvable = true, -- l'IA peut resoudre les bugs 'unstuck'/softlock, sinon escalade
        actions = { "unstuck_player" }, -- seule action autorisee pour cette categorie
        ai_hint = "Probleme technique. Si le joueur est BLOQUE / coince dans le decor / sous ou hors de la " ..
                  "carte / fige, resoudre via unstuck_player : le serveur verifie lui-meme et refuse s'il ne " ..
                  "constate rien (le ticket passe alors au staff). Une teleportation de confort (aller " ..
                  "quelque part, rejoindre quelqu'un) n'est PAS un blocage : close poliment (se deplacer en " ..
                  "jeu). Pour tout autre bug (visuel, erreurs, crash, perte de donnees), escalader avec un " ..
                  "resume clair.",
        form = {
            { key = "description", label = "Decris le probleme", type = "textarea",
              required = true, max = 600, placeholder = "Que se passe-t-il exactement ?" },
            { key = "blocked", label = "Es-tu bloque / coince ?", type = "choice",
              required = true, options = { "Oui, je suis bloque", "Non, autre bug" } },
            { key = "when", label = "Depuis quand / apres quelle action ?", type = "text",
              required = false, max = 200 },
        },
    },
    {
        id = "clan_grade",
        label = "Clan / grade / village",
        icon = "icon16/medal_gold_1.png",
        color = { 150, 120, 220 },
        ai_resolvable = false, -- attribution grade/clan/village = JAMAIS l'IA
        actions = {},          -- AUCUNE action executable : l'IA ne peut pas toucher au grade/clan/village
        ai_hint = "Demande liee au clan, au grade ou au village. SECURITE ABSOLUE : tu ne peux JAMAIS " ..
                  "attribuer ni changer un grade, un clan ou un village toi-meme (aucune action dispo). " ..
                  "Cas MONTEE EN GRADE / obtention de bandeau => decision=close (surtout PAS escalate) avec " ..
                  "ce message clair au joueur : la montee en grade se merite en RP et se valide en jeu ; " ..
                  "presente-toi au bureau des Kages, un haut gradé te remettra ton bandeau. " ..
                  "Erreur d'attribution manifeste ou bug clan/village => escalate au staff avec un resume.",
        form = {
            { key = "request_type", label = "Type de demande", type = "choice",
              required = true, options = { "Clan", "Grade", "Village", "Plusieurs" } },
            { key = "details", label = "Ta demande precise", type = "textarea",
              required = true, max = 500, placeholder = "Ex : WL clan Inuzuka, grade Genin Kiri..." },
            { key = "proof", label = "Justificatif (formation, achat, ancien perso...)", type = "textarea",
              required = false, max = 500, placeholder = "Qui t'a forme, preuve d'achat, etc." },
        },
    },
    {
        id = "lost",
        label = "Objet / argent perdu",
        icon = "icon16/money_delete.png",
        color = { 224, 97, 90 },
        ai_resolvable = false, -- economie = abusable -> escalade (l'IA prepare le dossier)
        actions = {},          -- AUCUNE action : l'IA ne rend jamais objets/argent (escalade)
        ai_hint = "Le joueur declare avoir perdu un objet ou de l'argent (ryos/gemmes). " ..
                  "Fortement abusable (fausses declarations). ESCALADER au staff par defaut, en " ..
                  "resumant clairement quoi/quand/preuve pour accelerer la decision humaine.",
        form = {
            { key = "what", label = "Qu'as-tu perdu ?", type = "textarea",
              required = true, max = 400 },
            { key = "when", label = "Quand / comment ?", type = "text", required = true, max = 200 },
            { key = "proof", label = "Preuve (capture, temoin...)", type = "textarea",
              required = false, max = 400 },
        },
    },
    {
        id = "other",
        label = "Autre demande",
        icon = "icon16/comments.png",
        color = { 120, 130, 150 },
        ai_resolvable = true, -- l'IA qualifie/ferme le bruit
        -- 21/10/2026 : 92 joueurs coinces avaient pose leur ticket ici, ou l'IA
        -- n'avait aucune action. Le deblocage se verifie cote serveur (refus en
        -- combat, KO, menottes, rien de constate) : il ne depend pas du texte.
        -- 03/11/2026 : le wipe / RPK de son personnage, confirme par le joueur
        -- (le serveur pose la question et lit la reponse, sv_ticketsv2_actions.lua).
        actions = { "unstuck_player", "rpk_personnage" },
        ai_hint = "Demande libre. Analyser comme un moderateur : si c'est trivialement resoluble " ..
                  "avec une action sure et sans risque d'abus, resoudre ; sinon poser une question " ..
                  "de clarification ou escalader. Filtrer le bruit (test, insultes, vide) en fermant.",
        form = {
            { key = "message", label = "Ta demande", type = "textarea",
              required = true, max = 800, placeholder = "Explique ta demande le plus clairement possible." },
        },
    },
}

-- ── Fiche de connaissances de l'IA (21 octobre 2026) ────────────────────────
-- Analyse des 2 215 tickets du 03/07 au 21/10 : faute de connaissances, Kai
-- inventait des salons (« #staff-request »), un wiki, un coiffeur « pres du
-- stand de ramen », renvoyait les wipes et les changements de village au
-- bureau des Kages, et fermait comme « bruit » des demandes reelles. Chaque
-- ligne ci-dessous est VERIFIEE dans le code ou par le staff ; ne rien y ajouter
-- qui ne le soit pas (Kai la recite telle quelle). Les valeurs vivantes (NLR)
-- sont lues au moment de la question, dans sv_ticketsv2_ai.lua.
C.Connaissances = {
    "Boutique (gemmes, VIP) : https://arkaia-community.com/#gemmes . Discord : https://discord.gg/arkaia . Aucun autre lien n'existe : n'en invente pas.",
    "Gemmes : 200 offertes a la premiere arrivee. Bleues = achetees ; jaunes = recompenses (presence, Discord, tickets), elles comptent double au prix. Les achats boutique se reclament a nouveau sur un nouveau personnage.",
    "Le niveau et l'XP sont partages par le compte : un nouveau personnage les garde.",
    "Taille, coiffure, barbe, sourcils, visage, peau, yeux, cicatrices : le PNJ chirurgien, gratuit (taille de 0,78 a 1,065). Il ne change ni le village ni le Kekkei Genkai. Son emplacement n'est pas connu ici : dire de le demander en jeu.",
    "Changer de nom RP : chez le PNJ chirurgien, en jeu. Le joueur y tape son nouveau nom ; la demande part au staff (MJ, RMJ), qui l'accepte ou la refuse sur le hub, et le joueur est prevenu de la reponse. Une seule demande en attente par personnage. Un ticket ne change JAMAIS le nom : y renvoyer le joueur.",
    "Grade, bandeau, examen : bureau des Kages ou un haut grade du village, en jeu. Jamais par ticket.",
    "Wiper, supprimer ou declarer la mort RP (RPK) de son personnage : le ticket le fait (action rpk_personnage, le joueur confirme par OUI), pour le personnage joue a l'ouverture du ticket. Ses objets hors boutique vont au coffre de son clan ; le niveau et les achats boutique sont gardes. Changer de village : seul le staff le fait (escalader). Ce n'est NI du bruit NI le bureau des Kages.",
    "Sub-jutsu et montees de niveau apres un suivi : poses automatiquement quand le MJ cloture le suivi sur le hub. Si le suivi est clos et rien n'est arrive en jeu, escalader avec la technique et le MJ.",
    "Portes et techniques de palier du taijutsu, voie expert : posees par un staff apres validation du MJ. Escalader avec le palier, la technique et le MJ.",
    "Techniques de clan : s'apprennent avec des points dans l'arbre de clan. Transfert de Kekkei Genkai : menu de reroll (500 gemmes, une fois par semaine). Reset des competences : 200 gemmes (les portes restent). Changer de nature : 200 gemmes.",
    "Tenue ou masque d'une section (Keisatsu, medical, ANBU, clan) : remis par le chef ou le gerant de la section.",
    "Le katana ne s'achete pas : il se fabrique (artisanat).",
    "Equipement perdu a la mort : seuls gants, collier, bague, haut, bas et bottes sont detruits, et seulement si le joueur etait en combat dans les 25 dernieres secondes, hors terrain d'entrainement ouvert. Tenues, masques, armes et accessoires sont gardes. Un remboursement se demande au staff (categorie « Objet perdu »).",
    "ATA : arrive tous les 3 KO hors terrain d'entrainement ; seuls des soins d'un medecin le levent. Sans medecin en ligne : escalader.",
    "Escouade : touche K, inviter un joueur a moins de 500 unites, 5 membres au plus.",
    "Coffre personnel : il ne s'achete pas, le staff le pose (escalader avec le lieu et l'usage). Code du coffre de clan : le gerant le change depuis le menu du coffre ; ne jamais le donner.",
    "Parler a un staff : le ticket EST le bon canal ; demander d'y ecrire le sujet.",
}

function C.GetCategory(id)
    for _, cat in ipairs(C.Categories) do
        if cat.id == id then return cat end
    end
    return nil
end

-- Limites anti-spam de creation de ticket (par joueur).
C.RateLimit = {
    min_interval = 20,   -- secondes entre deux tickets
    max_open     = 3,    -- tickets non resolus simultanes max par joueur
}

-- Recompense STAFF (gemmes) selon le temps de reponse. Attribuee quand un staff
-- RESOUT un ticket (jamais l'IA). Base sur le delai creation -> 1ere reponse.
C.Rewards = {
    Enabled  = true,
    Currency = "gems",   -- via ArkBoutique.AddGems
    Max      = 30,       -- plafond dur
    -- { seuil_secondes, gemmes } — premier palier satisfait gagne.
    Tiers = {
        { 60,   30 },    -- <= 1 min  : tres rapide
        { 180,  24 },    -- <= 3 min  : rapide
        { 600,  18 },    -- <= 10 min : normal
        { 1800, 10 },    -- <= 30 min : lent
    },
    Fallback = 4,        -- au-dela de 30 min
    -- Garde-fous contre la ferme a gemmes (un complice ou un second compte qui
    -- ouvre des tickets a la chaine, resolus aussitot). REGLES LE 21/10/2026 sur
    -- les tickets reels (report : « on ne recoit plus les gemmes ») : 60 s et 15
    -- par jour privaient les staffs actifs (une soiree chargee + la veille
    -- depassent 15 sur 24 h glissantes ; 1 ticket sur 10 se regle en moins d'une
    -- minute). Le complice est tenu par le plafond PAR AUTEUR.
    -- ticket resolu moins de N secondes apres sa creation => pas de gemmes.
    MinResolveSeconds = 20,
    -- au-dela de N tickets resolus par ce staff sur 24 h glissantes => plus de
    -- gemmes (le ticket se resout normalement). Compte lu en base : il tient
    -- aux redemarrages. Pic reel releve : 14 dans la journee.
    MaxPerDay = 40,
    -- au-dela de N tickets d'un MEME joueur resolus par ce staff sur 24 h =>
    -- pas de gemmes (un joueur ouvre au plus 3-4 tickets legitimes par jour).
    MaxPerAuthorPerDay = 3,
}

