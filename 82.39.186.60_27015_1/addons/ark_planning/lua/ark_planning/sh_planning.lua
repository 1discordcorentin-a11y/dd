-- oink.industries
-- lua source: addons/ark_planning/lua/ark_planning/sh_planning.lua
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

-- LE PLANNING DU VILLAGE (12/12/2026).
--
-- Chaque village (Konoha, Kiri, Suna) a son planning de la semaine : examens,
-- cours, convois, ceremonies... Le haut commandement le remplit au bureau du
-- Kage (droit « planning », reglable grade par grade dans l'onglet Acces),
-- l'academie y inscrit ses cours, examens et reunions. A l'arrivee en jeu,
-- apres le journal, le joueur d'un village le lit 15 secondes, UNE FOIS PAR
-- JOUR ET PAR VILLAGE (Slayn, 15/12 : pas a chaque retry ni a chaque perso).
-- `!planning` le rouvre a tout moment.
--
-- L'HEURE EST CELLE DU SERVEUR, A PARIS. La journee RP va de 05:00 a 05:00 :
-- un evenement a 01:00 dans la nuit de samedi a dimanche est rangé le samedi,
-- comme sur l'ancien tableau. La semaine change le lundi a 05:00.
--
-- Une semaine se repere par le numero du jour de son lundi (jours ecoules
-- depuis le 1er janvier 1970). Un evenement : jour (0 = lundi .. 6 = dimanche),
-- minute de debut depuis minuit du jour (1200 = 20:00, 1500 = 01:00 la nuit
-- suivante), nombre de cases de 30 minutes.

ARK_PLANNING = ARK_PLANNING or {}
local P = ARK_PLANNING

-- ── Reglages ────────────────────────────────────────────────────────────────

P.Lecture = 15          -- secondes de lecture a l'arrivee (le bouton attend ; Slayn 12/12 : 15 et pas 30)
P.Coupe = false         -- vrai : plus montre a l'arrivee (`!planning` reste)

-- La grille : de 18:00 a 02:00, par cases de 30 minutes (comme l'ancien tableau).
P.Debut = 18 * 60
P.Pas = 30
P.Cases = 16
P.Bascule = 5 * 60      -- la journee RP commence a 05:00

-- Les messages reseau et leurs codes.
P.NET = {
    DONNEES  = "ARK_Planning_Donnees",   -- serveur -> client : le planning d'un village
    LU       = "ARK_Planning_Lu",        -- client -> serveur : lu en entier a l'arrivee
    DEMANDER = "ARK_Planning_Demander",  -- client -> serveur : ouvrir le remplissage
    EDITER   = "ARK_Planning_Editer",    -- client -> serveur : ajouter, modifier, retirer
    RETOUR   = "ARK_Planning_Retour",    -- serveur -> client : reponse a une ecriture
}
P.MODE_MAJ, P.MODE_ARRIVEE, P.MODE_RELIRE, P.MODE_EDITEUR = 0, 1, 2, 3
P.SOURCE_KAGE, P.SOURCE_ACADEMIE = 1, 2
P.AJOUT, P.MODIF, P.RETRAIT = 1, 2, 3

P.MaxParSemaine = 40    -- evenements par village et par semaine
P.TitreMin, P.TitreMax = 2, 40
P.DescMax = 140

-- Les villages, par la valeur de CharacterFaction.
P.Villages = {
    Konoha = { titre = "Konohagakure", embleme = "arkaia_tab/arkaia_tab_konoha.png" },
    Kiri   = { titre = "Kirigakure",   embleme = "arkaia_tab/arkaia_tab_kiri.png" },
    Suna   = { titre = "Sunagakure",   embleme = "ark_hudv2/ark_suna.png" },
}

function P.VillageValide(v)
    return isstring(v) and P.Villages[v] ~= nil
end

-- Les categories, dans l'ordre de la legende de l'ancien tableau, avec ses couleurs.
P.Categories = {
    { cle = "guerre",      nom = "Guerre",      maj = "GUERRE",      couleur = Color(166, 28, 0) },
    { cle = "convoi",      nom = "Convoi",      maj = "CONVOI",      couleur = Color(191, 144, 0) },
    { cle = "cours",       nom = "Cours",       maj = "COURS",       couleur = Color(213, 166, 189) },
    { cle = "examen",      nom = "Examen",      maj = "EXAMEN",      couleur = Color(142, 124, 195) },
    { cle = "reunion",     nom = "Réunion",     maj = "RÉUNION",     couleur = Color(221, 126, 107) },
    { cle = "event",       nom = "Event",       maj = "EVENT",       couleur = Color(249, 203, 156) },
    { cle = "recrutement", nom = "Recrutement", maj = "RECRUTEMENT", couleur = Color(111, 168, 220) },
    { cle = "ceremonie",   nom = "Cérémonie",   maj = "CÉRÉMONIE",   couleur = Color(255, 217, 102) },
}
P.ParCle = {}
for i, c in ipairs(P.Categories) do
    c.index = i
    P.ParCle[c.cle] = c
end

-- Ce que l'academie peut inscrire (et retirer) : ses cours, examens et reunions.
P.CategoriesAcademie = { cours = true, examen = true, reunion = true }

--- Masque des categories (bit i-1 pour la categorie i).
function P.Masque(ens)
    local m = 0
    for i, c in ipairs(P.Categories) do
        if ens == nil or ens[c.cle] then m = m + 2 ^ (i - 1) end
    end
    return m
end

function P.DansMasque(masque, index)
    if not index or index < 1 then return false end
    return math.floor(masque / 2 ^ (index - 1)) % 2 == 1
end

P.MASQUE_TOUT = P.Masque(nil)
P.MASQUE_ACADEMIE = P.Masque(P.CategoriesAcademie)

-- ── L'heure de Paris ────────────────────────────────────────────────────────
--
-- ark_hud (charge avant) donne ARK_HEURE ; la meme regle est gardee ici pour les
-- essais hors jeu.

local function JoursCivils(y, m, d)
    if m <= 2 then y = y - 1 end
    local era = math.floor(y / 400)
    local yoe = y - era * 400
    local mp = (m + 9) % 12
    local doy = math.floor((153 * mp + 2) / 5) + d - 1
    local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
    return era * 146097 + doe - 719468
end

local function Calculer(epoch)
    if ARK_HEURE and ARK_HEURE.DecalageParis then return ARK_HEURE.DecalageParis(epoch) end
    local y = tonumber(os.date("!%Y", epoch))
    local function DernierDimanche(m) return 31 - (JoursCivils(y, m, 31) + 4) % 7 end
    local debut = JoursCivils(y, 3, DernierDimanche(3)) * 86400 + 3600
    local fin = JoursCivils(y, 10, DernierDimanche(10)) * 86400 + 3600
    if epoch >= debut and epoch < fin then return 7200 end
    return 3600
end

-- Le changement d'heure tombe sur une heure pleine (01:00 UTC) : le decalage
-- se garde pour l'heure en cours. Les ecrans le lisent a chaque image, et
-- os.date fabrique une chaine a chaque appel.
local cacheHeure, cacheDecalage = nil, 3600
local function DecalageParis(epoch)
    local h = math.floor(epoch / 3600)
    if h ~= cacheHeure then
        cacheDecalage = Calculer(epoch)
        cacheHeure = h
    end
    return cacheDecalage
end
P.DecalageParis = DecalageParis

--- L'instant present (secondes UTC), celui du serveur chez le client.
function P.Maintenant()
    if CLIENT and ARK_HEURE and ARK_HEURE.Maintenant then return ARK_HEURE.Maintenant() end
    return os.time()
end

--- L'heure de Paris en secondes « locales » (comme si Paris etait a UTC).
function P.Locale(epoch)
    epoch = epoch or P.Maintenant()
    return epoch + DecalageParis(epoch)
end

--- Pour un instant local de Paris : semaine (jour du lundi), jour (0 = lundi),
--- minute depuis minuit du jour RP (05:00 -> 300, 01:30 la nuit -> 1530).
function P.Instant(locale)
    local decale = locale - P.Bascule * 60
    local jourAbs = math.floor(decale / 86400)
    local minute = math.floor((decale - jourAbs * 86400) / 60) + P.Bascule
    local jour = (jourAbs + 3) % 7      -- le 1er janvier 1970 etait un jeudi
    return jourAbs - jour, jour, minute
end

--- La semaine en cours (jour de son lundi).
function P.Semaine(locale)
    local s = P.Instant(locale or P.Locale())
    return s
end

--- Debut et fin d'un evenement, en secondes locales de Paris.
function P.Bornes(semaine, e)
    local d = (semaine + e.jour) * 86400 + e.minute * 60
    return d, d + e.cases * P.Pas * 60
end

--- « 20:00 » pour une minute du jour (1500 -> « 01:00 »).
function P.Heure(minute)
    minute = math.floor(minute or 0)
    return string.format("%02d:%02d", math.floor(minute / 60) % 24, minute % 60)
end

local JOURS = { "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche" }
local JOURS_COURTS = { "LUN.", "MAR.", "MER.", "JEU.", "VEN.", "SAM.", "DIM." }
local MOIS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août",
               "septembre", "octobre", "novembre", "décembre" }
P.JOURS, P.JOURS_COURTS, P.MOIS = JOURS, JOURS_COURTS, MOIS

--- Le quantieme et le mois d'un jour de la semaine : 13, 12 (13 decembre).
function P.Date(semaine, jour)
    local t = os.date("!*t", (semaine + jour) * 86400)
    return t.day, t.month
end

--- « du 14 au 20 décembre » / « du 29 décembre au 4 janvier ».
function P.Periode(semaine)
    local d1, m1 = P.Date(semaine, 0)
    local d2, m2 = P.Date(semaine, 6)
    if m1 == m2 then return "du " .. d1 .. " au " .. d2 .. " " .. MOIS[m2] end
    return "du " .. d1 .. " " .. MOIS[m1] .. " au " .. d2 .. " " .. MOIS[m2]
end

-- ── Les controles (communs : le client previent, le serveur decide) ─────────

--- Nombre de caracteres d'un texte UTF-8, nil s'il n'est pas de l'UTF-8 valide.
local function Longueur(s)
    if utf8 and utf8.len then return utf8.len(s) end
    if not string.find(s, "^[%z\1-\127\194-\244][\128-\191]*") and s ~= "" then return nil end
    return select(2, string.gsub(s, "[^\128-\191]", ""))
end
P.Longueur = Longueur

--- Un texte propre : sans caractere de controle, espaces resserres. Classes
--- ASCII explicites : %s, %c et string.Trim suivent la locale, ou l'octet 0xA0
--- (second octet de « à ») peut compter comme une espace.
function P.Nettoyer(s)
    if not isstring(s) then return "" end
    s = string.gsub(s, "[%z\1-\31\127]", " ")
    s = string.gsub(s, " +", " ")
    return (string.match(s, "^ *(.-) *$"))
end

--- Rend nil si `e` = { jour, minute, cases, cat (index), titre, desc } est
--- valable, sinon la raison (une ligne). Le titre et la description doivent
--- deja etre nettoyes (P.Nettoyer).
function P.Valider(e)
    if not istable(e) then return "Demande invalide." end
    local jour, minute, cases = tonumber(e.jour), tonumber(e.minute), tonumber(e.cases)
    if not (jour and minute and cases) then return "Demande invalide." end
    if jour ~= math.floor(jour) or jour < 0 or jour > 6 then return "Jour invalide." end
    if cases ~= math.floor(cases) or cases < 1 or cases > P.Cases then return "Durée invalide." end
    if minute ~= math.floor(minute) or minute < P.Debut or (minute - P.Debut) % P.Pas ~= 0 then
        return "Heure invalide."
    end
    if minute + cases * P.Pas > P.Debut + P.Cases * P.Pas then return "Ça dépasse la fin de soirée." end
    if not (e.cat and P.Categories[e.cat]) then return "Catégorie inconnue." end
    -- plafonds en octets aussi : 2 semaines de 40 evenements tiennent dans un
    -- seul message reseau (64 Ko), meme ecrites en caracteres de 4 octets
    if not isstring(e.titre) or #e.titre > 100 then return "Titre trop long." end
    local lt = Longueur(e.titre)
    if not lt then return "Titre illisible." end
    if lt < P.TitreMin then return "Titre trop court." end
    if lt > P.TitreMax then return "Titre trop long." end
    local desc = e.desc or ""
    if not isstring(desc) or #desc > 280 then return "Description trop longue." end
    local ld = Longueur(desc)
    if not ld then return "Description illisible." end
    if ld > P.DescMax then return "Description trop longue." end
    return nil
end

--- L'evenement de `liste` qui occupe deja une case de `e` (meme jour), en
--- ignorant celui d'id `sauf`.
function P.Chevauche(liste, e, sauf)
    local d1 = e.minute
    local f1 = e.minute + e.cases * P.Pas
    for _, x in ipairs(liste or {}) do
        if x.id ~= sauf and x.jour == e.jour then
            local d2 = x.minute
            local f2 = x.minute + x.cases * P.Pas
            if d1 < f2 and d2 < f1 then return x end
        end
    end
    return nil
end

--- Trie une liste d'evenements par jour puis par heure.
function P.Trier(liste)
    table.sort(liste, function(a, b)
        if a.jour ~= b.jour then return a.jour < b.jour end
        if a.minute ~= b.minute then return a.minute < b.minute end
        return (a.id or 0) < (b.id or 0)
    end)
    return liste
end

-- ── Le droit au bureau du Kage ──────────────────────────────────────────────
--
-- « Remplir le planning » apparait d'elle-meme dans l'onglet Acces du bureau
-- (ark_core/grades). Par defaut : Kage, commandant jonin, jonin et tokubetsu
-- jonin. Un village la regle ensuite grade par grade ; ses reglages deja faits
-- ne sont pas touches (on ne remplit qu'une valeur absente).
local function InscrireCapacite()
    local VC = ARK_VILLAGE_CONFIG
    if not (VC and istable(VC.Capabilities)) then return end
    local deja = false
    for _, c in ipairs(VC.Capabilities) do
        if c.key == "planning" then deja = true break end
    end
    if not deja then
        VC.Capabilities[#VC.Capabilities + 1] = {
            key = "planning", label = "Remplir le planning du village", court = "PLANNING",
        }
    end
    if istable(VC.DefaultPermissions) then
        for _, grade in ipairs({ "kage", "commandant_jonin", "jonin", "tokubetsu_jonin" }) do
            local d = VC.DefaultPermissions[grade]
            if istable(d) and d.planning == nil then d.planning = true end
        end
    end
end
P.InscrireCapacite = InscrireCapacite

InscrireCapacite()
hook.Add("Initialize", "ARK_Planning_Capacite", InscrireCapacite)
hook.Add("InitPostEntity", "ARK_Planning_Capacite", InscrireCapacite)

