-- oink.industries
-- lua source: addons/ark_avent/lua/ark_avent/sh_config.lua
-- Calendrier de l'Avent : réglages partagés (serveur et client).
-- Les quantités et le contenu des cases sont dans sv_contenu.lua (serveur seulement).

local A = ARK_AVENT

A.EDITION     = 2026
A.MOIS        = 12
A.DERNIER     = 24          -- dernière case ordinaire
A.BONUS       = 25          -- case bonus : les 24 ouvertes, rattrapages compris
A.FERMETURE   = 31          -- dernier jour du calendrier : le 31 (jusqu'au 1er janvier 18 h, Paris)

-- Jour de mise en ligne : les cases d'avant sont des « cases de lancement »,
-- ouvrables sans rattrapage dès que le temps de jeu du jour est atteint.
A.LANCEMENT   = 2           -- mise en ligne le 1er ou le 2 : la case 1 reste ouvrable sans rattrapage le 2

A.SEUIL_JOUR       = 30 * 60   -- secondes de jeu dans la journée pour la case du jour
A.SEUIL_RATTRAPAGE = 60 * 60   -- pour une case en retard
A.RATTRAPAGES_JOUR = 1         -- cases en retard par jour et par calendrier

-- Un seul calendrier pour tous (Slayn, 01/12 : pas de calendrier VIP, « le but c'est de faire profiter tout le
-- monde »). Les VIP ont deux avantages : PAS d'attente de temps de jeu, et ils CHOISISSENT leur cadeau parmi les trois.
A.CLASSIQUE = 1   -- colonne `cal` en base (gardée pour une éventuelle édition suivante)

A.GROS = { [6] = true, [13] = true, [20] = true }   -- dimanches de décembre 2026

-- Rangs d'affichage (couleur de la carte du tirage)
A.RANGS = { "commun", "rare", "epique", "legendaire", "unique" }
-- Types d'affichage (icône de repli et couleur de la pastille)
A.TYPES = { "gemmes", "ryos", "progression", "objet", "effet", "compagnon", "cle", "panier", "exclusif", "bon" }

A.MAT = "slayn/arkaia/arkaia_avent/"

-- Sons : vrais enregistrements (Pixabay, licence libre), découpés par Avent_Jeu/sons_pixabay/construire_sons.py,
-- article V1 9. Slayn (04/12) : les sons synthétisés « ça fait trop IA ».
A.SONS = {
    ouvrir   = "arkaia_avent/ouvrir.wav",     -- l'écran s'ouvre : secousse de grelots
    deballer = "arkaia_avent/deballer.wav",   -- le coffre s'ouvre : papier cadeau déchiré + grelots
    fermer   = "arkaia_avent/fermer.wav",
    clic     = "arkaia_avent/clic.wav",
    refus    = "arkaia_avent/refus.wav",
    tic      = "arkaia_avent/tic.wav",
    gain     = "arkaia_avent/gain.wav",       -- carillon de fête
    gemmes   = "arkaia_avent/gemmes.wav",     -- éclat de cristal (joué seul)
    grosLot  = "arkaia_avent/groslot.wav",    -- Jingle Bells en court générique
    carillon = "arkaia_avent/carillon.wav",
}

-- Les cases s'ouvrent à 18 h, heure de Paris (Slayn, 02/12 : « c'est juste à partir de 18 h que les prochaines cases
-- commencent à s'ouvrir ») : le « jour » du calendrier va de 18 h à 18 h le lendemain. Tout s'y range : case du
-- jour, temps de jeu des 30 min, rattrapage du jour. Ex. : le 3 décembre à 17 h 59, c'est encore le jour du 2.
A.OUVERTURE_H = 18

--- Jour du calendrier (AAAAMMJJ) et début de ce jour (horodatage du 18 h qui l'a ouvert).
--- Même base que les avantages VIP (heure de Paris), décalée de 18 h.
function A.JourParis(t)
    t = (t or os.time()) - A.OUVERTURE_H * 3600
    local jour, debut
    if ArkaiaVIP and ArkaiaVIP.JourParis then
        jour, debut = ArkaiaVIP.JourParis(t)
    else
        -- repli (client, banc) : heure d'hiver de Paris, UTC+1 en décembre
        local p = t + 3600
        jour, debut = tonumber(os.date("!%Y%m%d", p)), t - (p % 86400)
    end
    return jour, debut + A.OUVERTURE_H * 3600
end

--- Numéro de la case du jour : 1 à 31 en décembre de l'édition, 0 avant, 99 après.
function A.CaseDuJour(jour)
    local an, mois, j = math.floor(jour / 10000), math.floor(jour / 100) % 100, jour % 100
    if an < A.EDITION or (an == A.EDITION and mois < A.MOIS) then return 0 end
    if an > A.EDITION or mois > A.MOIS then return 99 end
    return j
end

--- Peut-on ouvrir la case `j` du calendrier ? Même règle des deux côtés : le
--- client s'en sert pour l'affichage, le serveur la refait avant tout tirage.
--- e = { auj, sec, ouvertes = {[j]=true}, nbOuvertes, rattrapages, vip }
--- Rend : ok, raison ("jour", "lancement", "rattrapage", "bonus") ou motif du refus.
--- Un VIP (vérifié en base par le serveur) n'a aucune condition de temps de jeu.
function A.Ouvrable(e, j)
    if e.vip then e = { auj = e.auj, sec = math.huge, ouvertes = e.ouvertes, nbOuvertes = e.nbOuvertes, rattrapages = e.rattrapages } end
    if e.auj < 1 then return false, "Le calendrier ouvre le 1er décembre." end
    if e.auj > A.FERMETURE then return false, "Le calendrier est fermé." end
    if e.ouvertes[j] then return false, "Case déjà ouverte." end
    if j == A.BONUS then
        if e.auj < A.BONUS then return false, "Le bonus s'ouvre le 25 décembre." end
        if e.nbOuvertes < A.DERNIER then return false, "Ouvre d'abord les 24 cases." end
        if e.sec < A.SEUIL_JOUR then return false, "temps" end
        return true, "bonus"
    end
    if j < 1 or j > A.DERNIER then return false, "Case inconnue." end
    if j > e.auj then return false, "Pas encore : patience !" end
    if j == e.auj or j < A.LANCEMENT then
        if e.sec < A.SEUIL_JOUR then return false, "temps" end
        return true, j == e.auj and "jour" or "lancement"
    end
    if e.rattrapages >= A.RATTRAPAGES_JOUR then return false, "Un seul rattrapage par jour : reviens demain." end
    if e.sec < A.SEUIL_RATTRAPAGE then return false, "temps_rattrapage" end
    return true, "rattrapage"
end

