-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/sh_academy_activite.lua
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
--  ARK_ACADEMY — LES ACTIVITÉS : QCM ET EXAMENS
--
--  Un professeur pose une question à sa classe, ou lui fait passer un examen.
--  Les élèves répondent sur la tablette posée devant leur place.
--
--  CE FICHIER EST PARTAGÉ, et il ne contient que les BORNES et les FORMES : ce
--  qui fait qu'une question est valide, combien de choix elle peut avoir,
--  combien de temps un examen peut durer. Le serveur s'en sert pour refuser, le
--  client pour ne pas proposer l'impossible — un seul endroit, donc les deux ne
--  peuvent pas diverger.
--
--  LE CORRIGÉ N'EST JAMAIS DANS LA QUESTION. `LaverSujet` rend DEUX tables :
--  les questions (énoncé + choix) et le corrigé (le bon indice), séparés. C'est
--  volontairement pénible à recoller : tant que les bonnes réponses vivent dans
--  la même table que ce qui part vers l'élève, il suffit d'UNE ligne de
--  sérialisation générique écrite un jour de fatigue pour que tout le sujet
--  parte avec son corrigé. Deux tables, et la faute devient impossible à écrire
--  par distraction.
-- ============================================================================

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.Activite = ARK_ACADEMY.Activite or {}

local A = ARK_ACADEMY.Activite

-- ── Les bornes ──────────────────────────────────────────────────────────────
--
--  Elles sont serrées volontairement. Écrire un questionnaire se fait au
--  clavier, en jeu, debout devant une classe : trente questions de quatre
--  cents caractères, personne ne les tapera jamais, et ce serait autant de
--  surface d'attaque pour rien.
A.QUESTIONS_MAX   = 20      -- fait aussi tenir un indice de question sur 5 bits
A.CHOIX_MIN       = 2
A.CHOIX_MAX       = 6
A.TEXTE_MAX       = 160     -- longueur d'un énoncé
A.CHOIX_TEXTE_MAX = 80      -- longueur d'une réponse proposée
A.TITRE_MAX       = 48
A.JSON_MAX        = 8192    -- ce qu'on accepte de LIRE avant de l'analyser

A.DUREE_MIN       = 60      -- secondes ; en dessous ce n'est plus un examen
A.DUREE_MAX       = 3600
A.DUREE_DEFAUT    = 600

A.SUJETS_MAX      = 40      -- par village : au-delà, c'est un dépotoir

A.TYPES = { qcm = true, examen = true }

-- Types de QUESTION (a ne pas confondre avec le type d'ACTIVITE juste au-dessus).
--  qcm   : des choix, une bonne reponse. Corrige automatiquement.
--  libre : l'eleve ecrit. AUCUNE correction automatique — c'est le professeur qui lit.
A.Q_TYPES        = { qcm = true, libre = true }
A.ATTENDU_MAX    = 400     -- ce que le professeur attend, pour SA correction
A.REPONSE_MAX    = 600     -- ce qu'un eleve peut ecrire en reponse libre

-- COMBIEN D'EPREUVES EN MEME TEMPS dans une meme classe. Trois, parce qu'une salle
-- d'Academie melange rarement plus de trois promotions, et parce que chacune coute un
-- bandeau a l'ecran du professeur : au-dela il ne surveille plus rien, il lit un tableau.
A.ACTIVITES_MAX  = 3
A.IMG_MAX        = 300     -- longueur d'une adresse d'image

--- Une image de question est-elle acceptable ?
---
--- SEULEMENT CE QUE NOUS SERVONS. Une adresse exterieure, c'est l'IP de chaque eleve qui
--- part chez un tiers a l'ouverture du sujet, et une image morte le jour de l'examen parce
--- qu'un hebergeur a ferme.
function A.LaverImage(v)
    local u = string.Trim(tostring(v or ""))
    if u == "" then return nil end
    if #u > A.IMG_MAX then return nil end
    if not string.match(u, "^https://hub%.arkaia%-community%.com/[%w%._/%-]+$") then return nil end
    return u
end

--- Les lettres des choix, dans l'ordre d'affichage.
A.LETTRES = { "A", "B", "C", "D", "E", "F" }

-- ── Valider un sujet ────────────────────────────────────────────────────────

--- Nettoie et valide un sujet venu du client.
---
--- RIEN N'EST PRIS TEL QUEL. C'est le professeur qui écrit, mais c'est un
--- message réseau qui arrive : un client modifié peut annoncer quatre-vingts
--- choix ou un énoncé d'un mégaoctet. On reconstruit une structure propre à
--- partir de ce qui est lisible, et on refuse le reste.
---
--- Rend `questions, corrige, motif`. `questions` est nil si rien n'est
--- utilisable, et `motif` dit alors PRÉCISÉMENT ce qui cloche : « questionnaire
--- invalide » devant une classe qui attend, ça ne se répare pas.
function A.LaverSujet(brut)
    if type(brut) ~= "table" then return nil, nil, "Sujet illisible." end

    local questions, corrige = {}, {}

    for i = 1, math.min(#brut, A.QUESTIONS_MAX) do
        local q = brut[i]
        if type(q) ~= "table" then return nil, nil, "Question " .. i .. " illisible." end

        local texte = string.Trim(string.sub(tostring(q.t or ""), 1, A.TEXTE_MAX))
        if texte == "" then return nil, nil, "Question " .. i .. " sans enonce." end

        -- L'image est un PLUS : une adresse refusee retire l'image, elle ne refuse
        -- jamais la question. Un sujet entier perdu pour une URL mal recopiee serait
        -- une punition sans rapport avec la faute.
        local img = A.LaverImage(q.img)

        local qtype = tostring(q.type or "qcm")
        if not A.Q_TYPES[qtype] then qtype = "qcm" end

        if qtype == "libre" then
            -- REPONSE ECRITE. Elle n'entre pas dans le corrige : rien a comparer, c'est
            -- le professeur qui lit la copie. `attendu` reste cote serveur, il ne part
            -- jamais vers un eleve — ce serait lui donner la reponse.
            local attendu = string.Trim(string.sub(tostring(q.attendu or ""), 1, A.ATTENDU_MAX))
            questions[#questions + 1] = { t = texte, type = "libre", img = img, choix = {} }
            corrige[#questions]       = { libre = true, attendu = attendu }
        else
            if type(q.choix) ~= "table" then
                return nil, nil, "Question " .. i .. " sans reponses."
            end

            -- L'indice vise est lu AVANT la boucle : il arrive de `util.JSONToTable`
            -- et peut valoir "3" ou 3.0 — une comparaison brute le raterait, et une
            -- question parfaitement valide serait refusee.
            local vise = math.floor(tonumber(q.bonne) or 0)

            local choix, bonne = {}, 0
            for k = 1, math.min(#q.choix, A.CHOIX_MAX) do
                local c = string.Trim(string.sub(tostring(q.choix[k] or ""), 1,
                    A.CHOIX_TEXTE_MAX))
                if c ~= "" then
                    choix[#choix + 1] = c
                    -- LA COCHE SUIT SON CHOIX. Compacter une liste sans deplacer les
                    -- indices qui la designent, c'est deplacer le corrige en silence :
                    -- une reponse laissee vide plus haut faisait glisser la bonne
                    -- reponse d'un cran, et toute la classe etait notee sur une autre
                    -- reponse que celle cochee par le professeur.
                    if k == vise then bonne = #choix end
                end
            end

            if #choix < A.CHOIX_MIN then
                return nil, nil, "Question " .. i .. " : il faut au moins "
                    .. A.CHOIX_MIN .. " reponses."
            end

            if bonne < 1 then
                return nil, nil, "Question " .. i .. " : coche laquelle est la bonne "
                    .. "reponse (celle qui l'etait est vide)."
            end

            questions[#questions + 1] = { t = texte, type = "qcm", img = img, choix = choix }
            corrige[#questions]       = bonne
        end
    end

    if #questions == 0 then return nil, nil, "Sujet vide." end
    return questions, corrige
end

--- Recolle questions + corrigé en une forme stockable (base de données, écran
--- d'édition du professeur). C'est le SEUL endroit où les deux se retrouvent, et
--- il ne mène jamais vers un élève.
function A.Recoller(questions, corrige)
    local out = {}
    for i, q in ipairs(questions or {}) do
        local c = corrige and corrige[i]
        if type(c) == "table" and c.libre then
            out[i] = { t = q.t, type = "libre", img = q.img, choix = {},
                       bonne = 0, attendu = c.attendu or "" }
        else
            out[i] = { t = q.t, type = "qcm", img = q.img, choix = q.choix,
                       bonne = tonumber(c) or 1 }
        end
    end
    return out
end

--- Le titre, nettoyé.
function A.LaverTitre(v)
    local t = string.Trim(string.sub(tostring(v or ""), 1, A.TITRE_MAX))
    return t ~= "" and t or nil
end

--- La durée demandée, ramenée dans les bornes. Rend `nil` pour « sans limite ».
---
--- NIL, ET PAS ZÉRO. Un zéro qui veut dire « infini » dans un champ qui contient
--- par ailleurs un horodatage finit toujours par être comparé comme un nombre :
--- `CurTime() > 0` est vrai, et l'examen se ferme à la seconde où il s'ouvre.
function A.LaverDuree(v)
    v = math.floor(tonumber(v) or 0)
    if v <= 0 then return nil end
    return math.Clamp(v, A.DUREE_MIN, A.DUREE_MAX)
end

-- ── La note ─────────────────────────────────────────────────────────────────

--- La note sur `noteMax` d'un élève. Rend `note, justes, total`.
---
--- Elle ne prend QUE le corrigé et les réponses : ni le temps passé, ni les
--- sorties de fenêtre, ni quoi que ce soit d'observé sur le poste de l'élève.
--- Une mesure faite chez le suspect ne rentre pas dans un barème.
function A.Note(corrige, reponses, noteMax)
    noteMax = noteMax or 20

    -- Les questions LIBRES ne comptent pas dans la note automatique : personne ne
    -- peut comparer une phrase ecrite a une attente. Les inclure au denominateur
    -- ferait chuter la note de chaque eleve d'autant de questions que le professeur
    -- a pose de questions ouvertes — une punition pour avoir bien fait son travail.
    local total = 0
    for _, bonne in pairs(corrige or {}) do
        if type(bonne) ~= "table" then total = total + 1 end
    end
    if total == 0 then return 0, 0, 0 end

    local justes = 0
    for i, bonne in pairs(corrige) do
        if type(bonne) ~= "table" and reponses and reponses[i] == bonne then
            justes = justes + 1
        end
    end

    return (justes / total) * noteMax, justes, total
end

-- ── La permutation des choix ────────────────────────────────────────────────
--
--  LA VRAIE PARADE À LA TRICHE, et elle tient en quinze lignes. Chaque élève
--  reçoit les mêmes réponses dans un ORDRE QUI N'EST QU'À LUI : le voisin qui
--  souffle « c'est la C » donne une mauvaise réponse, et deux copies identiques
--  cessent d'être un hasard possible.
--
--  Elle est tirée et retenue CÔTÉ SERVEUR, jamais côté client : c'est le
--  serveur qui sert des choix déjà mélangés et qui remet la réponse à l'endroit
--  en la recevant. Un mélange fait par le client serait un mélange que le client
--  choisit — donc pas un mélange.

--- Une permutation de `n` éléments, reproductible pour un même `graine`.
---
--- Générateur maison volontairement : `math.random` est un état GLOBAL partagé
--- par tout le serveur, et le semer pour tirer une permutation décalerait tous
--- les autres tirages du tick (dégâts critiques, butin, dispersion).
function A.Permutation(n, graine)
    local p = {}
    for i = 1, n do p[i] = i end

    local e = math.floor(math.abs(graine or 0)) % 2147483647
    if e == 0 then e = 1 end

    for i = n, 2, -1 do
        e = (e * 1103515245 + 12345) % 2147483648
        -- BITS DE POIDS FORT : les bits bas d'un generateur modulo 2^31 tournent sur une
        -- periode minuscule (le bit 0 alterne). Avec `e % i`, la reponse ecrite en premier
        -- sortait en derniere position dans 99,7 % des cas a 4 choix (16 ordres sur 24).
        local j = (math.floor(e / 65536) % i) + 1
        p[i], p[j] = p[j], p[i]
    end
    return p
end

--- Une graine stable pour (élève, question) dans une passation donnée.
---
--- Le numéro de question entre dans la graine : sans lui, tous les mélanges
--- d'un même élève seraient le même mélange, et « la bonne est toujours en
--- deuxième position » redeviendrait vrai.
function A.Graine(cid, jetonNum, qIdx)
    return ((cid or 0) * 92821 + (jetonNum or 0) * 6151 + (qIdx or 0) * 769) % 2147483647
end

