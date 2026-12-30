-- oink.industries
-- lua source: addons/ark_duel/lua/autorun/sh_ark_duel.lua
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
--  ARK_DUEL — SE DÉBATTRE. Le QTE de combat, celui qui ne vole rien.
--
--  ────────────────────────────────────────────────────────────────────────
--  POURQUOI CE N'EST PAS UN MODE D'`ARK_QTE`
--
--  `ARK_QTE` fait `MakePopup()` (cl_ark_qte.lua:443) : il PREND LA SOURIS. En
--  soin c'est ce qu'on veut — le praticien s'assoit devant son patient. En
--  combat, c'est une condamnation à mort : le joueur ne vise plus, ne tourne
--  plus, ne voit plus arriver le troisième type.
--
--  ARK_DUEL ne crée AUCUN panneau. Il se peint dans `HUDPaint`, au-dessus de la
--  barre de jutsu, et lit la touche à la source. La souris reste au joueur.
--  ────────────────────────────────────────────────────────────────────────
--
--  ────────────────────────────────────────────────────────────────────────
--  DU TIMING, PAS DU MARTÈLEMENT. C'ÉTAIT L'ERREUR DE LA PREMIÈRE VERSION.
--
--  Une jauge qu'on remplit en tapant vite n'est pas un jeu : c'est un test de
--  clavier. On ne regarde rien, on ne décide rien, et la seule chose qui décide
--  du résultat est la vitesse du doigt — donc la macro gagne toujours.
--
--  Ici, un CURSEUR balaie une piste et une ZONE l'attend. On appuie quand il y
--  passe. Juste : on avance d'un cran, la zone se déplace ailleurs et le
--  curseur accélère. Raté : on recule d'un cran, et la touche est morte un
--  tiers de seconde — marteler est donc la PIRE stratégie possible, exactement
--  l'inverse d'avant.
--
--  C'est le même geste que les minijeux médicaux, en plus rapide et sans
--  quitter le combat des yeux.
--  ────────────────────────────────────────────────────────────────────────
--
--  UN MOTEUR, DES HABILLAGES. Soixante-dix techniques du serveur emprisonnent
--  un joueur ; chacune mérite son dessin, aucune ne mérite sa propre logique.
--  Le moteur tient la piste, le curseur, la cadence et l'autorité serveur.
--  L'habillage ne fait que DESSINER. Voir `cl_ark_duel_habits.lua`.
--
--  CE FICHIER EST PARTAGÉ : il porte les deux fonctions que les deux côtés
--  doivent calculer À L'IDENTIQUE — où est le curseur, et où est la zone. Le
--  client les peint, le serveur juge avec, et ils ne peuvent pas diverger.
-- ============================================================================

ARK_DUEL = ARK_DUEL or {}

-- ── La piste ────────────────────────────────────────────────────────────────

--- La demi-largeur de la zone, en fraction de piste. 0.09 = une cible de 18 %.
--- Assez large pour absorber cent millisecondes de réseau, assez étroite pour
--- qu'un appui au hasard tombe à côté quatre fois sur cinq.
ARK_DUEL.ZONE_DEMI = 0.09

--- Allers-retours par seconde, au premier cran.
ARK_DUEL.VITESSE = 0.85

--- Ce que chaque cran réussi ajoute à la vitesse. Le dernier cran est donc
--- nettement plus dur que le premier : la difficulté monte pendant qu'on joue,
--- sans qu'on ait à la régler.
ARK_DUEL.ACCEL = 0.18

--- Crans à enchaîner pour se libérer.
ARK_DUEL.ETAPES = 4

--- LA TOUCHE EST MORTE APRÈS UN RATÉ. C'est ce qui tue le martèlement : taper
--- vite garantit de rater, et rater coûte un cran plus un tiers de seconde.
ARK_DUEL.PENALITE = 0.35

--- Après une libération, la victime reste à découvert un court instant.
--- C'EST LE PRIX DE LA SORTIE. Sans lui, se débattre est toujours le bon choix
--- et il n'y a plus de décision.
ARK_DUEL.EXPOSE = 1.2

--- En dessous, on n'ouvre rien : un étourdissement d'une seconde et demie ne
--- laisse pas le temps de lire une piste, encore moins de la finir.
ARK_DUEL.DUREE_MINI = 2.0

-- ── Ce que les deux côtés calculent pareil ──────────────────────────────────

--- La vitesse au cran `etape` (0 = le premier).
function ARK_DUEL.Vitesse(etape)
    return ARK_DUEL.VITESSE * (1 + (etape or 0) * ARK_DUEL.ACCEL)
end

--- La position du curseur, de 0 à 1, `ecoule` secondes après le début du cran.
---
--- Un aller-retour, pas un défilement : le curseur revient sur ses pas. On peut
--- donc anticiper son retour — c'est ce qui rend le geste jouable plutôt que
--- purement réactif.
function ARK_DUEL.Curseur(ecoule, etape)
    local x = ((ecoule or 0) * ARK_DUEL.Vitesse(etape)) % 2
    return x > 1 and (2 - x) or x
end

--- Le centre de la zone au cran `etape`, de 0 à 1.
---
--- Tirée de la graine, donc IDENTIQUE des deux côtés sans rien s'envoyer, et
--- imprévisible d'un duel à l'autre. Générateur maison : `math.random` est un
--- état GLOBAL partagé par tout le serveur, le semer ici décalerait tous les
--- autres tirages du tick (dégâts critiques, butin, dispersion).
function ARK_DUEL.Zone(graine, etape)
    local e = (math.floor(graine or 1) * 92821 + (etape or 0) * 6151 + 7919) % 2147483647
    e = (e * 1103515245 + 12345) % 2147483648
    e = (e * 1103515245 + 12345) % 2147483648

    local d = ARK_DUEL.ZONE_DEMI
    return d + (e % 10007) / 10007 * (1 - 2 * d)
end

--- L'appui tombe-t-il dans la zone ? `tol` absorbe le réseau, côté serveur.
function ARK_DUEL.Dedans(curseur, centre, tol)
    return math.abs(curseur - centre) <= ARK_DUEL.ZONE_DEMI + (tol or 0)
end

-- ── Le registre des techniques ──────────────────────────────────────────────
--
--  Une technique s'inscrit ICI pour dire « quand j'attrape quelqu'un, ouvre un
--  duel, avec cet habillage ». Sans inscription, aucun QTE ne s'ouvre : on ne
--  veut pas qu'un étourdissement de passage fasse clignoter une piste au bas de
--  l'écran.

ARK_DUEL.Techniques = ARK_DUEL.Techniques or {}

function ARK_DUEL.Enregistrer(source, opts)
    opts = opts or {}
    ARK_DUEL.Techniques[source] = {
        habit  = opts.habit or "generique",
        verbe  = opts.verbe or "Se debattre",
        etapes = math.floor(tonumber(opts.etapes) or ARK_DUEL.ETAPES),
    }
end

function ARK_DUEL.Technique(source)
    return ARK_DUEL.Techniques[source]
end

-- ── Ce qui est branché aujourd'hui ──────────────────────────────────────────
--
--  Le recensement a trouvé soixante-dix techniques d'emprisonnement, réparties
--  en six mécaniques de retenue. On les câble PAR GROUPE, en commençant par
--  celles où la victime reste le plus longtemps immobile — c'est là qu'un
--  joueur décroche.

-- La prison aqueuse est PARTAGÉE par trois jutsus (prison aqueuse, bulle
-- suiton, entravement par la vague) : cette seule entrée les couvre tous.
ARK_DUEL.Enregistrer("suiton_prison_aqueuse", {
    habit  = "suiton_prison",
    verbe  = "Crever la bulle",
    etapes = 3,          -- quatre secondes de fenêtre : trois crans, pas plus
})

ARK_DUEL.Enregistrer("mokuton_dragon", {
    habit  = "mokuton_dragon",
    verbe  = "Ecarter les machoires",
    etapes = 3,
})

-- Le dragon d'encre porte sa proie jusqu'à vingt secondes : la fenêtre est
-- longue, donc on demande davantage.
ARK_DUEL.Enregistrer("inkuton_dragon", {
    habit  = "inkuton",
    verbe  = "Se debattre",
    etapes = 5,
})

