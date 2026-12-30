-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/sh_mission_reperes.lua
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

-- ============================================================================
--  REPERES DE MISSION : les lieux que le staff pose en jeu (/reperes)
--
--  Un repere = { nom, usage, village, pos, cap, rayon }. Les missions tirent
--  parmi ceux du village du joueur et du pays neutre ; jamais parmi ceux d'un
--  autre village. Ce fichier ne porte que les definitions (usages, villages,
--  bornes, codes reseau) : AUCUNE position. Les positions vivent cote serveur
--  (data/ark_missions/reperes_<carte>.json) et ne partent qu'au staff qui
--  ouvre l'outil.
-- ============================================================================

ARK_MISSIONS = ARK_MISSIONS or {}
local REP = ARK_MISSIONS.Reperes or {}
ARK_MISSIONS.Reperes = REP

REP.NET_ACTION = "ARK_Mission_RepereAction"   -- client -> serveur (staff)
REP.NET_LISTE  = "ARK_Mission_Reperes"        -- serveur -> staff (ARK_BIGNET)

REP.A = {
    OUVRIR    = 1,
    AJOUTER   = 2,
    MODIFIER  = 3,
    SUPPRIMER = 4,
    TP        = 5,
    FERMER    = 6,
    DEPLACER  = 7,   -- le repere prend la position du staff
}
REP.BITS_ACTION = 3

REP.MAX = 400                     -- par carte
REP.NOM_MAX = 40                  -- caracteres (UTF-8 compris)
REP.RAYON_MIN, REP.RAYON_MAX = 100, 3000
REP.BITS_ID, REP.BITS_RAYON = 16, 12

-- Code reseau = index. Neutre en premier : c'est le pays de tout le monde.
REP.VILLAGES = { "Neutre", "Konoha", "Kiri", "Suna" }
REP.BITS_VILLAGE = 3
REP.VILLAGE_CODE = {}
for i, v in ipairs(REP.VILLAGES) do REP.VILLAGE_CODE[v] = i end

-- Ce que le village veut dire, dit en clair a l'ecran : QUI peut etre envoye
-- a ce repere. « Neutre » = tout le monde (un seul repere suffit pour les
-- deux villages) ; un village = seulement ses ninjas.
REP.VILLAGE_LIBELLE = { Neutre = "Tous les villages", Konoha = "Konoha seulement", Kiri = "Kiri seulement", Suna = "Suna seulement" }
REP.VILLAGE_COURT = { Neutre = "tous les villages", Konoha = "Konoha", Kiri = "Kiri", Suna = "Suna" }
REP.VILLAGE_AIDE = {
    Neutre = "Tous les villages peuvent y être envoyés.",
    Konoha = "Seuls les ninjas de Konoha y seront envoyés.",
    Kiri   = "Seuls les ninjas de Kiri y seront envoyés.",
    Suna   = "Seuls les ninjas de Suna y seront envoyés.",
}

-- L'ordre fixe le code reseau : ajouter un usage A LA FIN, ne jamais en
-- retirer un du milieu (les codes des suivants glisseraient).
REP.USAGES = {
    { cle = "chat_zone", nom = "Zone du chat perdu", zone = true, rayon = 600, couleur = Color(236, 150, 60),
      aide = "Coin où un chat perdu se promène (jardin, ruelle). Rayon 400 à 900, peu de vide." },
    { cle = "chat_maison", nom = "Maison du chat", couleur = Color(250, 196, 120),
      aide = "Porte de la maison où l'on rend le chat. Dans un village : choisissez-le." },
    { cle = "livraison", nom = "Livraison", couleur = Color(232, 168, 72),
      aide = "Destinataire d'un colis ou d'un repas. Dans un village : choisissez-le." },
    { cle = "cuisine", nom = "Cuisine", couleur = Color(214, 84, 70),
      aide = "Cuisine du village où l'on prépare un repas à livrer (Konoha : l'échoppe suffit)." },
    { cle = "camp", nom = "Campement", couleur = Color(118, 196, 110),
      aide = "Centre d'un campement de voyageurs, le feu. Plutôt en terrain neutre." },
    { cle = "pnj", nom = "Place d'un PNJ", couleur = Color(96, 196, 214),
      aide = "Place d'un personnage : il regardera là où vous regardez en posant." },
    { cle = "ami_perdu", nom = "Personne perdue", couleur = Color(168, 120, 222),
      aide = "Où attend quelqu'un à retrouver (grotte, rive, ruines)." },
    { cle = "fleur_zone", nom = "Champ de plantes rares", zone = true, rayon = 500, couleur = Color(230, 130, 190),
      aide = "Coin où poussent les plantes rares à cueillir." },
    { cle = "ronde", nom = "Point de ronde", couleur = Color(86, 152, 230),
      aide = "Étape d'une ronde de garde, dans le village." },
    -- Le parcours d'accueil des nouveaux (ark_accueil) : un point par etape et
    -- par village. La zone valide l'arrivee ; le rayon se regle ici.
    { cle = "accueil_missions", nom = "Accueil : bureau des missions", zone = true, rayon = 350, couleur = Color(242, 207, 91),
      aide = "Devant le tableau des missions. Le nouveau y prend sa première mission." },
    { cle = "accueil_hopital", nom = "Accueil : hôpital", zone = true, rayon = 700, couleur = Color(242, 207, 91),
      aide = "L'entrée de l'hôpital, près du bureau de l'accueil." },
    { cle = "accueil_village", nom = "Accueil : bureau du village", zone = true, rayon = 450, couleur = Color(242, 207, 91),
      aide = "Devant le bureau du village (grades, examens)." },
    { cle = "accueil_entrainement", nom = "Accueil : terrain d'entraînement", zone = true, rayon = 900, couleur = Color(242, 207, 91),
      aide = "Le centre du terrain d'entraînement." },
    { cle = "accueil_echoppe", nom = "Accueil : échoppe", zone = true, rayon = 400, couleur = Color(242, 207, 91),
      aide = "Devant l'échoppe de ramen." },
    { cle = "accueil_vue", nom = "Accueil : vue du village", couleur = Color(242, 207, 91),
      aide = "La caméra de l'arrivée : placez-vous là où la vue est belle, regard vers le village (le vol libre compte)." },
}
-- Les lieux que le staff ajoute au parcours des nouveaux (ark_accueil, etapes
-- d'id 7 a 14) : arriver dans la zone suffit. Leur nom suit le parcours
-- (REP.MajAccueil).
for n = 1, 8 do
    REP.USAGES[#REP.USAGES + 1] = { cle = "accueil_lieu" .. n, nom = "Accueil : lieu libre " .. n, zone = true,
        rayon = 500, couleur = Color(242, 207, 91), libre = n,
        aide = "Un lieu ajouté au parcours des nouveaux : il doit arriver dans la zone." }
end
REP.BITS_USAGE = 5
REP.USAGE, REP.USAGE_CODE = {}, {}
for i, u in ipairs(REP.USAGES) do
    u.code = i
    REP.USAGE[u.cle] = u
    REP.USAGE_CODE[u.cle] = i
end

-- ── Le guide par mission ────────────────────────────────────────────────────
--  Ce que l'outil montre a qui pose les reperes (un moderateur qui ne connait
--  pas les missions) : chaque mission, ce que le joueur y fait, et ses etapes
--  dans l'ordre (depart, etapes, arrivee), chacune avec son usage de repere,
--  ce qu'il faut poser et combien par village (village = chaque village jouable,
--  neutre = terrain neutre). `auto` : l'etape ne demande aucun repere.
--  `pret` : la mission est deja au tableau (sinon : a venir, on peut preparer).
REP.ROLES = {
    depart  = { nom = "DÉPART",  court = "départ",  couleur = Color(86, 152, 230) },
    etape   = { nom = "ÉTAPE",   court = "étape",   couleur = Color(168, 120, 222) },
    arrivee = { nom = "ARRIVÉE", court = "arrivée", couleur = Color(118, 196, 110) },
}

-- villages dont on compte les reperes (les villages jouables)
REP.VILLAGES_JOUABLES = { "Konoha", "Kiri" }

REP.MISSIONS = {
    { cle = "chat_perdu", nom = "Le chat perdu", pret = true,
      resume = "Le joueur cherche un chat perdu, l'apprivoise, puis le ramène chez son maître.",
      etapes = {
          { usage = "chat_zone", role = "depart", titre = "Où le chat se promène",
            texte = "Le joueur y cherche le chat. Un coin dégagé : jardin, ruelle, bosquet.", village = 3, neutre = 2 },
          { usage = "chat_maison", role = "arrivee", titre = "La maison de son maître",
            texte = "Le joueur y rend le chat. Devant une porte, dans le village.", village = 4 },
      } },
    { cle = "colis_urgent", nom = "Colis urgent", pret = true,
      resume = "Le joueur prend un colis au tableau et le livre à un destinataire.",
      etapes = {
          { auto = true, role = "depart", titre = "Le tableau des missions", texte = "Automatique : rien à poser." },
          { usage = "livraison", role = "arrivee", titre = "Le destinataire du colis",
            texte = "Maison, échoppe, poste de garde : là où le colis est livré.", village = 6, neutre = 2 },
      } },
    { cle = "cargaison_perdue", nom = "Cargaison perdue", pret = true,
      resume = "Le joueur retrouve une caisse perdue dans la nature et la rapporte au bureau.",
      etapes = {
          { auto = true, role = "depart", titre = "Un coin de nature", texte = "Automatique : près d'un gisement, loin des villages." },
          { auto = true, role = "arrivee", titre = "Le bureau du village", texte = "Automatique : rien à poser." },
      } },
    { cle = "voyageurs", nom = "Les voyageurs du col", pret = false,
      resume = "Des voyageurs campent en terrain neutre : l'un des leurs a disparu.",
      etapes = {
          { usage = "camp", role = "depart", titre = "Le campement",
            texte = "L'endroit du feu de camp, en terrain neutre.", neutre = 2 },
          { usage = "pnj", role = "etape", titre = "Les voyageurs autour du feu",
            texte = "Une place par personnage, près du feu, regard vers le feu.", neutre = 6 },
          { usage = "ami_perdu", role = "arrivee", titre = "Le voyageur perdu",
            texte = "Là où on le retrouve : grotte, rive, ruines.", neutre = 3 },
      } },
    { cle = "fleur_de_lune", nom = "La fleur de lune", pret = false,
      resume = "L'ancien du campement est malade : il faut aller cueillir une fleur rare.",
      etapes = {
          { usage = "camp", role = "depart", titre = "Le campement", texte = "Le même que pour les voyageurs du col.", neutre = 2 },
          { usage = "fleur_zone", role = "etape", titre = "Le champ de plantes rares",
            texte = "Coin où poussent les fleurs à cueillir.", neutre = 2 },
          { usage = "camp", role = "arrivee", titre = "Retour au campement", texte = "La fleur est rapportée au camp.", neutre = 2 },
      } },
    { cle = "soupe_du_soir", nom = "La soupe du soir", pret = false,
      resume = "Le joueur prépare un bol en cuisine et le livre encore chaud.",
      etapes = {
          { usage = "cuisine", role = "depart", titre = "La cuisine du village",
            texte = "Konoha : l'échoppe de ramen suffit. Kiri : à poser.", village = 1 },
          { usage = "livraison", role = "arrivee", titre = "Le client",
            texte = "Les mêmes repères que les destinataires du colis.", village = 6 },
      } },
    { cle = "ronde_de_garde", nom = "Ronde de garde", pret = false,
      resume = "Le joueur fait le tour des postes de garde de son village.",
      etapes = {
          { usage = "ronde", role = "etape", titre = "Les postes de la ronde",
            texte = "Dans le village, là où un garde passerait.", village = 5 },
      } },
    -- Pas une mission du tableau : le parcours des nouveaux (ark_accueil). Il
    -- est ici pour que l'outil montre ce qu'il reste a poser, village par village.
    -- Sans point, le tableau, le bureau medical, le bureau du village et le
    -- vendeur de ramen sont trouves seuls ; le terrain et la vue, non.
    { cle = "accueil", nom = "Accueil des nouveaux", pret = true,
      resume = "Le parcours d'un nouveau joueur : arrivée, puis les lieux clés de son village, un par un.",
      etapes = {
          { usage = "accueil_vue", role = "depart", titre = "La vue de l'arrivée",
            texte = "Où la caméra se pose quand il arrive. Sans point : autour de lui.", village = 1 },
          { usage = "accueil_missions", role = "etape", titre = "Le bureau des missions",
            texte = "Devant le tableau. Sans point : le tableau le plus proche.", village = 1 },
          { usage = "accueil_hopital", role = "etape", titre = "L'hôpital",
            texte = "Près du bureau de l'accueil. Sans point : le bureau médical.", village = 1 },
          { usage = "accueil_village", role = "etape", titre = "Le bureau du village",
            texte = "Devant le bureau. Sans point : le bureau du village.", village = 1 },
          { usage = "accueil_entrainement", role = "etape", titre = "Le terrain d'entraînement",
            texte = "Son centre. Sans point : l'étape est sautée.", village = 1 },
          { usage = "accueil_echoppe", role = "arrivee", titre = "L'échoppe",
            texte = "Devant le comptoir. Sans point : le vendeur de ramen.", village = 1 },
      } },
}
REP.MISSION = {}
REP.MISSIONS_DE = {}   -- [usage] = { { mission, etape, index }, ... }
for _, mi in ipairs(REP.MISSIONS) do
    REP.MISSION[mi.cle] = mi
    for i, et in ipairs(mi.etapes) do
        if et.usage then
            local t = REP.MISSIONS_DE[et.usage] or {}
            REP.MISSIONS_DE[et.usage] = t
            t[#t + 1] = { mission = mi, etape = et, index = i }
        end
    end
end

--- Le parcours d'accueil suit celui du staff (ark_accueil, modifiable en jeu) :
--- la vue d'abord, puis chaque etape en cours, la derniere en arrivee. Une
--- etape sans lieu (se presenter) est automatique. Appelee a chaque parcours
--- applique, cote serveur comme client.
function REP.MajAccueil()
    local A = ARK_ACCUEIL
    local mi = REP.MISSION.accueil
    if not (A and istable(A.ETAPES) and mi) then return end
    if not mi.origine then
        mi.origine = {}
        for _, et in ipairs(mi.etapes) do
            if et.usage then mi.origine[et.usage] = et end
        end
    end
    local etapes = { mi.origine.accueil_vue }
    local n = #A.ETAPES
    for i, et in ipairs(A.ETAPES) do
        local o = et.usage and mi.origine[et.usage]
        local x
        if et.usage then
            x = { usage = et.usage, titre = et.lieu or et.titre, village = 1,
                  texte = o and o.texte or "Le nouveau doit arriver dans la zone. Sans point : l'étape est sautée." }
        else
            x = { auto = true, titre = et.titre, texte = "Automatique : rien à poser." }
        end
        x.role = i == n and "arrivee" or "etape"
        etapes[#etapes + 1] = x
    end
    mi.etapes = etapes
    -- les usages de l'accueil pointent sur ces etapes
    for usage, t in pairs(REP.MISSIONS_DE) do
        for k = #t, 1, -1 do
            if t[k].mission == mi then table.remove(t, k) end
        end
        if #t == 0 then REP.MISSIONS_DE[usage] = nil end
    end
    for i, et in ipairs(etapes) do
        if et.usage then
            local t = REP.MISSIONS_DE[et.usage] or {}
            REP.MISSIONS_DE[et.usage] = t
            t[#t + 1] = { mission = mi, etape = et, index = i }
        end
    end
    -- un lieu libre porte le nom que le staff lui a donne
    local noms = {}
    for _, et in ipairs(A.ETAPES) do
        if et.usage then noms[et.usage] = et.lieu end
    end
    for _, u in ipairs(REP.USAGES) do
        if u.libre then u.nom = "Accueil : " .. (noms[u.cle] or ("lieu libre " .. u.libre)) end
    end
end

--- « Le chat perdu · départ » : a quoi sert un usage (sa premiere mission),
--- pour les etiquettes de la liste et du monde.
function REP.RoleDe(usage)
    local t = REP.MISSIONS_DE[usage]
    local e = t and t[1]
    if not e then return nil end
    local role = REP.ROLES[e.etape.role]
    return e.mission.nom .. " · " .. (role and role.court or "")
end

--- Nom propre d'un repere : sans caractere de controle ni balise, espaces
--- resserres, au plus NOM_MAX caracteres. "" si rien ne reste.
function REP.NettoyerNom(s)
    s = tostring(s or "")
    s = string.gsub(s, "[%c<>\\]", " ")
    s = string.gsub(s, "%s+", " ")
    s = string.Trim(s)
    -- UTF-8 invalide (paquet forge) : on ne garde que l'ASCII, qu'une coupe ne
    -- peut pas casser
    if not (utf8 and utf8.len(s)) then s = string.gsub(s, "[\128-\255]", "") end
    if utf8 and (utf8.len(s) or 0) > REP.NOM_MAX then
        s = string.sub(s, 1, (utf8.offset(s, REP.NOM_MAX + 1) or (#s + 1)) - 1)
    elseif not utf8 then
        s = string.sub(s, 1, REP.NOM_MAX)
    end
    return string.Trim(s)
end

-- ark_accueil charge avant (ordre alphabetique) : son parcours en cours,
-- peut-etre deja modifie par le staff, remplace celui d'origine ci-dessus.
if ARK_ACCUEIL then REP.MajAccueil() end

