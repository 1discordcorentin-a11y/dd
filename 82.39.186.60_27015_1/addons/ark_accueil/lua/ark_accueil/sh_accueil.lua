-- oink.industries
-- lua source: addons/ark_accueil/lua/ark_accueil/sh_accueil.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  L'ACCUEIL DES NOUVEAUX : reglages, etapes, codes reseau.
--
--  Le nouveau (perso genin de moins de 24 h, le cercle jaune) vit trois temps :
--    1. l'arrivee : une petite cinematique sur son village ;
--    2. les menus : il ouvre lui-meme F4, F3, I, une bulle explique ;
--    3. la decouverte : une LISTE LIBRE des lieux de son village, a cocher
--       dans l'ordre qu'il veut ; y arriver suffit.
--  A la fin, il remercie celui qui l'a accueilli et recoit sa recompense.
--
--  LA LISTE LIBRE (Slayn, 25/12 : « ne fais pas genre à la suite […] tu dois
--  faire une liste de tout ce qu'il doit faire […] ils iront le faire avec
--  leur formateur »). Toutes les etapes se voient d'un coup. Il a FINI :
--    - avec un guide : des que ce guide a passe PresenceMin avec lui et vu
--      EtapesMin lieux avec lui (les seuils de son gain) ; le reste est
--      facultatif (« il n'est pas forcément obligé de suivre tout ») ;
--    - sans guide a ses cotes : quand les lieux de SON village sont coches.
--      Un lieu hors du village (frontiere, oasis : la douane y bloque des
--      nouveaux) et « se presenter » restent facultatifs ;
--    - de toute facon, quand tout est coche.
--  Un formateur encore sous ses seuils (un 2e arrive apres, visite rapide,
--  formateur qui revient) : la fin l'attend AttenteGuide au plus.
--  « Se presenter » et l'etape du formateur se cochent des qu'un guide le
--  prend en charge (la touche O marche toujours).
--
--  L'ancien qui regarde un nouveau et appuie sur E devient son guide. Le
--  serveur mesure seul la preuve de l'aide (temps ensemble, etapes faites
--  ensemble, merci du nouveau) avant tout gain. Un guide forme jusqu'a
--  ElevesMax nouveaux en meme temps.
--
--  LE TOUT NOUVEAU passe en priorite (Slayn, 21/12 : « il faut vraiment
--  différencier un nouveau, c'est pas son premier personnage […] et un
--  nouveau, c'est son tout premier personnage […] il faut que les gens
--  aillent vers lui ») : compte vu pour la premiere fois il y a moins de
--  CompteNouveauHeures et aucun autre personnage avant celui-ci (supprimes
--  compris). Tant que personne ne l'accompagne, un E clignote au-dessus de
--  sa tete chez les anciens de son village, de loin. Le nouveau personnage
--  d'un joueur qui connait deja le serveur n'a pas ce E : seulement
--  l'invitation quand on le regarde de pres.
--
--  Les points des etapes se posent dans l'outil `/reperes` (rubrique
--  « Accueil des nouveaux ») : ark_missions/sh_mission_reperes.lua.
-- ============================================================================

ARK_ACCUEIL = ARK_ACCUEIL or {}
local A = ARK_ACCUEIL

A.NET = {
    ETAT   = "ARK_Accueil_Etat",    -- serveur -> nouveau : ou il en est
    ACTION = "ARK_Accueil_Action",  -- nouveau -> serveur : arrivee vue, menus faits, merci…
    FIN    = "ARK_Accueil_Fin",     -- serveur -> nouveau : ceux qui l'ont accompagne
    GUIDE  = "ARK_Accueil_Guide",   -- serveur -> ancien : le nouveau qu'il accueille
    TUTO   = "ARK_Accueil_Tuto",    -- serveur -> joueur : la commande `!tuto`
    PARCOURS = "ARK_Accueil_Parcours", -- serveur -> joueurs : les etapes, modifiees par le staff
    EDITER = "ARK_Accueil_Editer",  -- staff -> serveur : le parcours modifie (/reperes)
    APPEL  = "ARK_Accueil_Appel",   -- serveur -> joueurs : les tout nouveaux sans guide (le E)
    FORMER = "ARK_Accueil_Former",  -- formateur -> serveur : un bouton de son choix
    OUVRIR = "ARK_Accueil_Ouvrir",  -- serveur -> formateur : son choix (E sur son eleve)
}

-- Le choix du formateur, E sur son eleve (Slayn, 26/12 : « le formateur n'a pas
-- à faire de commandes dans le chat […] C'est un joueur comme un autre ») :
-- terminer, confier, arreter. Les numeros d'avant restent (1, 2, 4 : prendre,
-- cocher, retrouver, retires avec l'ecran `!former`).
A.FORMER = { TERMINER = 3, CONFIER = 5, ARRETER = 6 }
A.BITS_FORMER = 3
A.BITS_ELEVES = 4                   -- les eleves d'un guide (A.NET.GUIDE), ElevesMax compris
A.BITS_DIST = 12                    -- m : la distance d'un eleve loin (A.NET.GUIDE), 4 km au plus

A.ACT = { VU = 1, MENUS = 2, MERCI = 3, PASSER = 4 }
A.BITS_ACT = 3
-- ACT.PASSER : tout le parcours (ETAPE ne sert plus depuis la liste libre :
-- il n'y a plus d'etape en cours a passer).
A.PASSER = { ETAPE = 1, TOUT = 2 }
-- `!tuto` : montrer/cacher le suivi, revoir les menus, passer le parcours.
A.TUTO = { SUIVI = 1, MENUS = 2, PASSER = 3 }
A.BITS_TUTO = 2

-- Les temps du parcours (colonne `phase` de la base).
A.PHASE = { ARRIVEE = 0, MENUS = 1, DECOUVERTE = 2, FIN = 3, FINI = 4 }
A.BITS_PHASE = 3

-- ── Les reglages ────────────────────────────────────────────────────────────
-- Les montants sont un choix de Slayn : poses ici, jamais dans la logique.
A.Reglages = {
    -- le nouveau
    DureeNouveau    = 86400,  -- s : un perso genin cree il y a moins de 24 h
    RecompenseRyos  = 500,    -- a la fin du parcours (pas de gemmes au nouveau)

    -- le guide
    -- 15 m coupait une visite (25/12) : 40 m, le temps ne compte qu'a cette distance
    Proche          = 1600,   -- u (~40 m) : « ensemble »
    SeulApres       = 900,    -- s sans son formateur : il finit son village seul, son E revient
    SansSeVoir      = 7 * 86400, -- s sans etre ensemble : le lien se termine (seule fin automatique)
    PresenceMin     = 600,    -- s ensemble (10 min) avant tout gain, et la fin avec un guide
    EtapesMin       = 3,      -- lieux de la liste vus ensemble (chacun une fois par guide)
    AttenteGuide    = 300,    -- s : un parcours fini attend au plus ce temps un formateur sous ses seuils
    GuidesMax       = 3,      -- guides possibles pour un meme nouveau
    ElevesMax       = 8,      -- nouveaux en route qu'un guide accompagne en meme temps
    -- le choix du formateur
    TerminerMin     = 300,    -- s ensemble avant que le formateur termine la formation
    PorteeAppel     = 3000,   -- u (~75 m) : le E au-dessus d'un tout nouveau se voit de la
    CompteGuideJours   = 7,   -- le guide : compte vu il y a au moins 7 jours
    CompteNouveauHeures = 72, -- le nouveau : compte vu il y a moins de 72 h
    Devise          = "jaune",-- gemmes gratuites
    Gain            = 20,     -- accueil valide
    GainRetour      = 20,     -- le nouveau revient le lendemain et joue
    RetourHeures    = 20,     -- « le lendemain » : au moins 20 h apres le merci
    RetourJours     = 7,      -- et au plus 7 jours apres
    RetourMinutes   = 30,     -- de jeu (hors AFK) dans cette session
    PlafondJour     = 3,      -- accueils payes par guide sur 24 h
    PlafondSemaine  = 10,     -- et sur 7 jours
}

-- ── Les etapes de la decouverte ─────────────────────────────────────────────
--  Les etapes d'ORIGINE, ci-dessous. Le staff modifie le parcours en jeu
--  (/reperes › Accueil des nouveaux › Modifier) : retirer, ajouter, ordonner,
--  changer les textes. Le parcours modifie vit cote serveur
--  (data/ark_accueil/parcours.json) et part aux joueurs (A.NET.PARCOURS) ;
--  A.ETAPES est la liste EN COURS, remplie sur place (les fichiers gardent
--  une reference locale).
--
--  id      : numero fixe de l'etape ; son bit dans `faites` (colonne de la
--            base). Origine 1 a 6 ; etapes ajoutees 7 a 14, une par lieu libre.
--  usage   : repere de l'outil /reperes (par village)
--  repli   : lieu trouve seul si aucun point n'est pose (nil : etape sautee)
--  action  : "presenter" seulement, se presenter a un ninja (touche O),
--            n'importe ou ; toute autre etape : arriver dans la zone suffit.
--  guide   : l'etape se coche aussi quand un guide prend le nouveau en charge
--            (se presenter, et l'etape du formateur : voir A.EtapeDe).
--  Hopital, bureau du village et echoppe n'ont plus de « appuie sur E » (Slayn,
--  12/12 : « Appuyer sur E pour le bureau de l'accueil […] Enlève ce genre de
--  choses ») ; le bureau des missions ne demande plus de prendre une mission
--  (Slayn, 25/12 : « Pas forcément prendre une mission, c'est pas grave, mais
--  aller au bureau »).
A.ETAPES_ORIGINE = {
    { id = 1, cle = "missions", usage = "accueil_missions", repli = "tableau", rayon = 350,
      lieu = "Bureau des missions", titre = "Va au bureau des missions" },
    { id = 2, cle = "hopital", usage = "accueil_hopital", repli = "medical", rayon = 700,
      lieu = "Hôpital", titre = "Va à l'hôpital" },
    { id = 3, cle = "village", usage = "accueil_village", repli = "bureau", rayon = 450,
      lieu = "Bureau du village", titre = "Va au bureau du village" },
    { id = 4, cle = "entrainement", usage = "accueil_entrainement", rayon = 900,
      lieu = "Terrain d'entraînement", titre = "Va au terrain d'entraînement" },
    { id = 5, cle = "echoppe", usage = "accueil_echoppe", repli = "ramen", rayon = 400,
      lieu = "Échoppe", titre = "Va à l'échoppe" },
    { id = 6, cle = "presenter", titre = "Présente-toi à un ninja",
      action = "presenter", consigne = "Regarde-le et appuie sur O", guide = true },
}
A.ORIGINE = {}
for _, et in ipairs(A.ETAPES_ORIGINE) do A.ORIGINE[et.id] = et end

-- Les consignes des anciens gestes (« appuie sur E », prendre une mission) :
-- un parcours enregistre avant les a gardees, elles ne disent plus rien de
-- vrai et sont ecartees a la lecture (le staff n'a rien a reediter).
local CONSIGNES_RETIREES = {
    ["Appuie sur E au bureau de l'accueil"] = true,
    ["Appuie sur E au bureau"] = true,
    ["Appuie sur E sur le vendeur"] = true,
    ["Prends une mission au tableau"] = true,
}

-- L'ETAPE DU FORMATEUR. Le staff l'a ajoutee comme un lieu libre (« Trouver
-- un formateur », devant le palais) ; elle se coche aussi des qu'un guide
-- prend le nouveau en charge (Slayn, 25/12). Elle se reconnait a son nom :
-- un lieu ou un titre qui dit formateur, formatrice ou guide.
local MOTS_FORMATEUR = { "formateur", "formatrice", "guide" }
local function DitFormateur(s)
    s = string.lower(tostring(s or ""))
    for _, m in ipairs(MOTS_FORMATEUR) do
        if string.find(s, m, 1, true) then return true end
    end
    return false
end

-- Les lieux libres des etapes ajoutees : `accueil_lieu1` a `accueil_lieu8`
-- (usages de /reperes), etape d'id 6 + n.
A.LIBRES = 8
A.ID_LIBRE = 6
A.ID_MAX = A.ID_LIBRE + A.LIBRES       -- 14 : les bits tiennent dans 16
A.ETAPES_MAX = 12
A.BITS_ETAPE = 4                       -- index d'etape (12 au plus)
A.BITS_ID = 4                          -- id d'etape (14 au plus)
A.LIEU_MAX, A.TITRE_MAX, A.CONSIGNE_MAX = 32, 48, 60

--- Le bit d'une etape dans `faites` : par son id, jamais par sa place.
function A.Bit(et) return bit.lshift(1, (et.id or 1) - 1) end

--- Un texte propre : sans controle ni balise, espaces resserres, au plus
--- `max` caracteres (UTF-8 compris). "" si rien ne reste.
function A.Nettoyer(s, max)
    s = tostring(s or "")
    -- classes ASCII explicites : %c et %s suivent la locale, et sous certaines
    -- l'octet 0xA0 (second octet de « à ») passe pour une espace : l'UTF-8
    -- cassait et tous les accents partaient
    s = string.gsub(s, "[\1-\31\127<>\\]", " ")
    s = string.match((string.gsub(s, " +", " ")), "^ *(.-) *$") or ""
    if not (utf8 and utf8.len(s)) then s = string.gsub(s, "[\128-\255]", "") end
    if utf8 and (utf8.len(s) or 0) > max then
        s = string.sub(s, 1, (utf8.offset(s, max + 1) or (#s + 1)) - 1)
    elseif not utf8 then
        s = string.sub(s, 1, max)
    end
    return string.match(s, "^ *(.-) *$") or ""
end

--- Une etape du parcours a partir d'une entree legere { id, lieu, titre,
--- consigne } : l'origine (action, repli, rayon…) avec ses textes changes, ou
--- un lieu libre. nil si l'id ne vaut rien. Le rayon d'arrivee est celui du
--- point pose dans /reperes.
function A.EtapeDe(d)
    local id = math.floor(tonumber(d.id) or 0)
    local base = A.ORIGINE[id]
    local et
    if base then
        et = table.Copy(base)
    elseif id > A.ID_LIBRE and id <= A.ID_MAX then
        local n = id - A.ID_LIBRE
        et = { id = id, cle = "lieu" .. n, usage = "accueil_lieu" .. n, rayon = 500, ajoutee = true }
    else
        return nil
    end
    local lieu = A.Nettoyer(d.lieu, A.LIEU_MAX)
    local titre = A.Nettoyer(d.titre, A.TITRE_MAX)
    if lieu ~= "" then et.lieu = lieu end
    if titre ~= "" then et.titre = titre end
    if d.consigne ~= nil then
        local c = A.Nettoyer(d.consigne, A.CONSIGNE_MAX)
        if not et.action and CONSIGNES_RETIREES[c] then c = "" end
        -- une etape a geste garde sa consigne d'origine (sinon le nouveau ne
        -- saurait pas quoi faire sur place)
        et.consigne = c ~= "" and c or (et.action and base and base.consigne) or nil
    end
    if et.ajoutee then
        if not et.lieu then et.lieu = "Lieu " .. (id - A.ID_LIBRE) end
        if not et.titre then et.titre = "Va à : " .. et.lieu end
    end
    if not et.guide and (DitFormateur(et.lieu) or DitFormateur(et.titre)) then et.guide = true end
    return et
end

--- L'etape est un lieu ou aller (elle a un repere ou un repli).
function A.EstLieu(et) return et ~= nil and (et.usage ~= nil or et.repli ~= nil) end

--- Le nom d'une etape dans la liste : le lieu, sinon le titre.
function A.NomEtape(et) return et.lieu or et.titre or et.cle or "" end

--- Le parcours en cours devient `liste` (entrees legeres), A.ETAPES rempli sur
--- place. Les ids en double ou inconnus sont ecartes.
function A.AppliquerParcours(liste)
    A.ETAPES = A.ETAPES or {}
    local cible = A.ETAPES
    for i = #cible, 1, -1 do cible[i] = nil end
    local vus = {}
    for _, d in ipairs(liste or {}) do
        local et = istable(d) and A.EtapeDe(d)
        if et and not vus[et.id] and #cible < A.ETAPES_MAX then
            vus[et.id] = true
            cible[#cible + 1] = et
        end
    end
    -- l'outil /reperes montre le parcours en cours (cote client et serveur)
    local REP = ARK_MISSIONS and ARK_MISSIONS.Reperes
    if REP and REP.MajAccueil then REP.MajAccueil() end
end

--- Les entrees legeres d'une liste d'etapes (ce qui s'envoie et s'ecrit).
function A.Leger(etapes)
    local out = {}
    for i, et in ipairs(etapes) do
        out[i] = { id = et.id, lieu = et.lieu or "", titre = et.titre or "", consigne = et.consigne or "" }
    end
    return out
end

A.ETAPES = A.ETAPES or {}
if #A.ETAPES == 0 then A.AppliquerParcours(A.Leger(A.ETAPES_ORIGINE)) end

-- ── Les villages ────────────────────────────────────────────────────────────
A.VILLAGES = {
    Konoha = { nom = "KONOHA", pays = "Pays du Feu" },
    Kiri   = { nom = "KIRI",   pays = "Pays de l'Eau" },
    Suna   = { nom = "SUNA",   pays = "Pays du Vent" },
}

--- Le temps ensemble sur son seuil : « 3:07 / 10 min ». Les secondes se voient
--- (26/12, un joueur : « les 10 min ne se lance pas » : la premiere minute
--- affichait 0) ; le seuil atteint, « 10 / 10 min ».
function A.TempsSur(sec, seuil)
    local besoin = math.floor(seuil / 60)
    sec = math.max(0, math.floor(sec))
    if sec >= seuil then return besoin .. " / " .. besoin .. " min" end
    return string.format("%d:%02d / %d min", math.floor(sec / 60), sec % 60, besoin)
end

--- Duree lisible : « 12 min », « 45 s ».
function A.Duree(s)
    s = math.max(0, math.floor(tonumber(s) or 0))
    if s >= 60 then return math.floor(s / 60) .. " min" end
    return s .. " s"
end

