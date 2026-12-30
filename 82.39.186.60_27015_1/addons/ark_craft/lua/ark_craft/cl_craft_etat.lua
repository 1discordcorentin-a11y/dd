-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/cl_craft_etat.lua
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
--  ARK_CRAFT — CE QUE LE CLIENT SAIT
--
--  Le miroir de l'état, et rien d'autre. Aucune règle de jeu n'est calculée
--  ici : ni le coût d'une recette, ni les chances de réussite, ni ce qu'il reste
--  après un échec. Tout ça arrive du serveur, déjà tranché.
--
--  Ce fichier ne dessine rien non plus. Les trois écrans le lisent.
-- ============================================================================

if not CLIENT then return end

ARK_CRAFT = ARK_CRAFT or {}
ARK_CRAFT.Etat = ARK_CRAFT.Etat or {
    stock    = {},      -- [res] = quantite
    plafond  = 0,
    metiers  = {},      -- [poste] = { niveau, xp, seuil }
    connues  = {},      -- [idRecette] = true
    poste    = nil,     -- le poste ouvert, s'il y en a un
}

local E = ARK_CRAFT.Etat

--- Le total porté, toutes ressources confondues.
function ARK_CRAFT.TotalPorte()
    local n = 0
    for _, q in pairs(E.stock) do n = n + q end
    return n
end

--- Combien d'une ressource.
function ARK_CRAFT.Porte(res)
    return E.stock[res] or 0
end

--- Le joueur connaît-il cette recette ? TOUJOURS, depuis le 16 septembre
--- 2026 : toute recette du catalogue se lit dans le menu. `E.connues` reçoit
--- désormais toutes les recettes avec leur niveau requis ; cette fonction ne
--- distingue plus que « existe » de « n'existe pas ».
function ARK_CRAFT.Connue(id)
    return ARK_CRAFT.CATALOGUE[id] ~= nil
end

--- La recette complète (pose, réglages, chances) d'un identifiant, depuis le
--- livre partagé. `nil` si le livre n'est pas chargé ou l'id inconnu.
function ARK_CRAFT.RecetteClient(id)
    local R = ARK_CRAFT.RECETTES
    if not R or not id then return nil end
    local idx = ARK_CRAFT._RecettesParId
    if not idx or idx.__n ~= #R then
        idx = { __n = #R }
        for _, r in ipairs(R) do idx[r.id] = r end
        ARK_CRAFT._RecettesParId = idx
    end
    return idx[id]
end

--- Le niveau requis d'une recette, tel que le serveur l'a dit (équilibrage
--- compris), sinon calculé depuis le livre.
function ARK_CRAFT.NiveauRequisClient(id)
    local E = ARK_CRAFT.Etat
    local dit = E and E.requis and E.requis[id]
    if dit then return dit end
    -- Sans le mot du serveur : le livre, sinon le palier du catalogue.
    local c = ARK_CRAFT.CATALOGUE[id]
    local r = ARK_CRAFT.RecetteClient(id) or (c and { id = id, palier = c.palier })
    return (r and ARK_CRAFT.NiveauRequis and ARK_CRAFT.NiveauRequis(r)) or 1
end

--- Ce qu'on affiche pour une recette : son nom. Les quatre points
--- d'interrogation ne restent que pour un identifiant hors catalogue.
function ARK_CRAFT.NomAffiche(id)
    if not id or not ARK_CRAFT.Connue(id) then return "????" end
    local c = ARK_CRAFT.CATALOGUE[id]
    return (c and c.nom) or "????"
end

-- ── Réception ───────────────────────────────────────────────────────────────

net.Receive("ARK_Craft_Stock", function()
    local n = net.ReadUInt(8)
    local t = {}
    for _ = 1, n do
        local res = ARK_CRAFT.ResDeNum(net.ReadUInt(ARK_CRAFT.BITS_RES))
        local q   = net.ReadUInt(ARK_CRAFT.BITS_STOCK)
        if res then t[res] = q end
    end
    E.plafond = net.ReadUInt(20)

    -- On REMPLACE au lieu de fusionner : le serveur envoie son tas complet, et
    -- fusionner laisserait sur place une ressource entièrement dépensée.
    E.stock = t

    hook.Run("ARK_Craft_StockChange")
end)

--- Vrai si le personnage connaît cette recette mais n'a pas encore le niveau.
---
--- DECLAREE AU FICHIER, PAS DANS LE RECEVEUR. Ecrite a l'interieur, elle serait
--- redefinie a chaque message de synchronisation — et n'existerait pas du tout
--- avant le premier.
---
--- @return boolean verrouillee, number|nil niveau requis
function ARK_CRAFT.Verrouillee(id, poste)
    local E = ARK_CRAFT.Etat
    if not id or not ARK_CRAFT.CATALOGUE[id] then return false end

    local requis = ARK_CRAFT.NiveauRequisClient(id)
    local niveau = (E and E.metiers and E.metiers[poste] and E.metiers[poste].niveau) or 1
    return niveau < requis, requis
end

--- La ligne « T2 · Niveau 5 requis » d'une recette, et sa couleur : ambre si
--- le niveau manque, la couleur du texte sinon. Les trois ecrans l'affichent
--- sous la rarete.
local C_PAL_OK, C_PAL_NON
function ARK_CRAFT.LignePalier(id, poste)
    if not id or not ARK_CRAFT.CATALOGUE[id] then return nil end
    -- Les couleurs sont creees au premier appel : ce fichier se charge aussi
    -- hors du jeu, sur les bancs, sans `Color`.
    if not C_PAL_OK then C_PAL_OK, C_PAL_NON = Color(200, 200, 200), Color(255, 200, 110) end
    local r = ARK_CRAFT.RecetteClient and ARK_CRAFT.RecetteClient(id)
    local palier = (r and ARK_CRAFT.PalierRecette and ARK_CRAFT.PalierRecette(r))
        or ARK_CRAFT.CATALOGUE[id].palier or 1
    local requis = ARK_CRAFT.NiveauRequisClient(id)
    local v = ARK_CRAFT.Verrouillee(id, poste)
    local nom = ARK_CRAFT.NOM_METIER and ARK_CRAFT.NOM_METIER[poste] or ""
    local txt = requis > 1
        and ("T%d · Niveau %d en %s requis"):format(palier, requis, nom)
        or  ("T%d · Dès le niveau 1"):format(palier)
    return txt, v and C_PAL_NON or C_PAL_OK
end

--- La plus grande police (par `F`, taille 1920) entre `de` et `a` ou le texte
--- tient dans `maxW`. La plus petite si aucune ne tient.
function ARK_CRAFT.PoliceQuiTient(F, texte, maxW, de, a)
    local police = F(a)
    for taille = de, a, -1 do
        local f = F(taille)
        surface.SetFont(f)
        local w = surface.GetTextSize(texte)
        if w <= maxW then return f end
        police = f
    end
    return police
end

--- Le niveau du personnage à ce poste. Un, tant que le serveur n'a rien dit.
function ARK_CRAFT.NiveauMetier(poste)
    local m = ARK_CRAFT.Etat and ARK_CRAFT.Etat.metiers and ARK_CRAFT.Etat.metiers[poste]
    return (m and m.niveau) or 1
end

--- L'aperçu en cours est-il hors de portée du niveau, à CE poste ?
---
--- @return boolean, number verrouillée, et le niveau qu'il faudrait
function ARK_CRAFT.ApercuVerrouille(poste)
    local a = ARK_CRAFT.Apercu
    if not (a and a.trouve and a.requis) then return false, 0 end
    return ARK_CRAFT.NiveauMetier(poste) < a.requis, a.requis
end

--- Le détail des chances, en une ligne prête à afficher.
---
--- « Base : 55 % · Maîtrise : +4 · Huile : +10 · Total : 69 % ». Les parts
--- nulles ne s'écrivent pas : un artisan sans maîtrise ni huile lit
--- « Base : 55 % · Total : 55 % », pas une ligne pleine de zéros.
function ARK_CRAFT.LigneChances(bonusNom)
    local a = ARK_CRAFT.Apercu
    if not (a and a.trouve and a.base) then return nil end
    -- Une FABRICATION reussit toujours : aucun pourcentage a afficher. La bande
    -- ne parle de chances que pour une amelioration.
    if not a.amelioration then return nil end

    local t = { ("Base : %d %%"):format(a.base) }
    if (a.maitrise or 0) > 0 then t[#t + 1] = ("Maîtrise : +%d"):format(a.maitrise) end
    if (a.bonus or 0) > 0 then
        t[#t + 1] = ("%s : +%d"):format(bonusNom or "Bonus", a.bonus)
    end
    t[#t + 1] = ("Total : %d %%"):format(a.chances or 0)
    return table.concat(t, " · ")
end

net.Receive("ARK_Craft_Metiers", function()
    for _, poste in ipairs(ARK_CRAFT.POSTE_NUM) do
        E.metiers[poste] = {
            niveau = net.ReadUInt(8),
            xp     = net.ReadUInt(20),
            seuil  = net.ReadUInt(20),
        }
    end

    -- CHAQUE RECETTE CONNUE ARRIVE AVEC SON NIVEAU REQUIS.
    --
    --  `E.connues[id]` reste vrai pour tout ce qui est connu — rien de ce qui
    --  s'en sert ne change. `E.requis[id]` dit à partir de quel niveau elle se
    --  fabrique : c'est ce qui permet d'afficher « Recette verrouillée —
    --  niveau 10 requis » au lieu de la proposer au remplissage.
    --
    --  ON LIT TOUJOURS LES DEUX CHAMPS, meme si l'identifiant est inconnu de
    --  ce client : sauter la lecture decalerait tout le reste du message.
    local n = net.ReadUInt(12)
    local c, req = {}, {}
    for _ = 1, n do
        local id = ARK_CRAFT.RecetteDeNum(net.ReadUInt(ARK_CRAFT.BITS_REC))
        local niveau = net.ReadUInt(8)
        if id then c[id] = true req[id] = niveau end
    end
    E.connues = c
    E.requis  = req

    -- Le métier du personnage. `nil` veut dire « pas encore choisi ».
    E.metier = ARK_CRAFT.POSTE_NUM[net.ReadUInt(2)]

    -- Le tutoriel déjà vu, un bit par métier, par PERSONNAGE.
    E.tuto = E.tuto or {}
    for _, poste in ipairs(ARK_CRAFT.POSTE_NUM) do
        E.tuto[poste] = net.ReadBool()
    end

    -- ON RETIENT QU'ON A REÇU, ET C'EST TOUT SAUF UN DÉTAIL. Sans ce drapeau,
    -- « le serveur ne m'a rien dit » et « il n'a pas de métier » sont la même
    -- valeur : `nil`. Un joueur forgeron depuis six mois se verrait proposer de
    -- choisir un métier définitif parce que le message a une frame de retard.
    E.metierRecu = true

    hook.Run("ARK_Craft_MetiersChange")
end)

--- Le métier du personnage, ou `nil` s'il n'a pas encore choisi.
---
--- Ne dit RIEN tant que le serveur n'a pas parlé : voir `MetierConnu`.
function ARK_CRAFT.Metier()
    return E.metier
end

--- Le serveur a-t-il dit ce qu'il en est ?
---
--- À tester AVANT de conclure quoi que ce soit de `Metier()`. Faux veut dire
--- « je ne sais pas encore », jamais « il n'a rien ».
function ARK_CRAFT.MetierConnu()
    return E.metierRecu == true
end

--- Peut-il travailler à ce poste ?
function ARK_CRAFT.PeutTravailler(poste)
    return E.metier == poste
end

-- ════════════════════════════════════════════════════════════════════════════
--  LE TUTORIEL
-- ════════════════════════════════════════════════════════════════════════════

--- Le tutoriel de ce métier a-t-il déjà été vu par CE personnage ?
---
--- LA REPONSE VAUT « OUI » TANT QUE LE SERVEUR N'A PAS PARLE. Un écran qui
--- s'ouvre avant que `ARK_Craft_Metiers` soit arrivé ne doit pas afficher le
--- tutoriel « au cas où » : le montrer à tort à un ancien artisan est pire que
--- de le montrer un instant plus tard à un débutant, et il arrive de toute
--- façon dans la foulée.
function ARK_CRAFT.TutoVu(poste)
    if not E.tuto then return true end
    return E.tuto[poste] ~= false
end

--- Le tutoriel vient d'être affiché : on le note, une fois.
function ARK_CRAFT.MarquerTutoVu(poste)
    local n = ARK_CRAFT.POSTE_ID[poste]
    if not n then return end
    if E.tuto and E.tuto[poste] then return end

    -- ON LE NOTE TOUT DE SUITE EN LOCAL. L'aller-retour dure un tour ou deux ;
    -- sans ça, un joueur qui referme et rouvre son écran dans la seconde le
    -- reverrait, et le second envoi se ferait rejeter par la cadence.
    E.tuto = E.tuto or {}
    E.tuto[poste] = true

    net.Start("ARK_Craft_TutoVu")
        net.WriteUInt(n, 2)
    net.SendToServer()
end

-- ════════════════════════════════════════════════════════════════════════════
--  LE CARNET DE RECHERCHE
-- ════════════════════════════════════════════════════════════════════════════

--- Les phrases des indices.
---
--- LE SERVEUR N'ENVOIE QU'UN NUMERO ET, AU PLUS, UNE CHOSE NOMMEE. Le texte
--- vit ici : une phrase construite serveur coûte une chaîne par tentative, et
--- finit toujours par contenir ce qu'on ne voulait pas dire.
---
--- L'ORDRE DE CETTE TABLE EST CELUI DE L'ANCIEN `I.CODES` (serveur, retire le 19/12/2026) et il
--- est FIGE — c'est un numéro sur le fil. On ajoute à la fin, jamais au milieu.
-- LE VOCABULAIRE EST CELUI DU METIER.
--
--  « Il manque quelque chose à cet assemblage » se dit à l'Atelier, où l'on
--  assemble. L'alchimiste ne monte rien : il prépare, il mélange, il chauffe.
--  Lui servir le mot de l'artisan, c'est lui dire que le système ne sait pas
--  devant quoi il est — et, sur les indices de position, l'envoyer déplacer des
--  fioles alors que l'ordre des ingrédients ne compte pas chez lui.
--
--  LA TABLE COMMUNE PORTE LA FORME, chaque métier n'écrit que ce qu'il dit
--  autrement. Trois copies complètes divergeraient à la première retouche, et
--  un code ajouté en oublierait deux.
--
--  L'ORDRE DES ENTREES EST CELUI DE L'ANCIEN `I.CODES` (serveur, retire le 19/12/2026) et il est
--  FIGE — c'est un numéro sur le fil. On ajoute à la fin, jamais au milieu.
local INDICES = {
    -- Degré 1 : on sent, on ne nomme pas
    { "Rien de connu n'y ressemble." },
    { "Il manque quelque chose à cet assemblage." },
    { "Quelque chose de trop vient perturber l'ensemble." },
    { "Les éléments sont bons, les proportions non." },
    { "Tout y est, mais mal disposé." },
    { "Une seule chose sépare cet essai de la réussite." },

    -- Degré 2 : on distingue les familles d'erreur
    { "L'erreur est dans le choix des matériaux, pas dans les quantités." },
    { "Les matériaux conviennent : c'est leur place qui ne va pas." },

    -- Degré 3 : on nomme
    { "%s vient perturber l'assemblage.", "res" },
    { "Il faudrait davantage de %s.", "res" },
    { "Il y a trop de %s.", "res" },
    { "%s est réglé trop haut.", "reglage" },
    { "%s est réglé trop bas.", "reglage" },
    { "%s ne convient pas ainsi.", "reglage" },

    -- Degré 4 : on révèle UNE chose
    { "Case %d : il y faut %s.", "case_res" },
    { "%s doit être à %d.", "reglage_valeur" },
    { "Il en faut environ %d, de %s.", "n_res" },
}

--- LES PHRASES DU CARNET : LES MEMES, SANS LE NOM.
---
--- LE CARNET NE GARDE PAS LES CHARGES. Un indice nommé — « le fer perturbe »,
--- « la chauffe est trop forte » — n'a de sens qu'au moment où il tombe : les
--- conserver ligne à ligne demanderait de stocker un ingrédient et un réglage
--- par ligne et par piste, en base, pour un détail que le joueur a déjà lu.
---
--- MAIS UNE PHRASE A TROU SANS SA CHARGE DONNE DU CHARABIA. « La un réglage est
--- trop forte », « Il y a trop de un ingrédient », « Case 0 : il y faut un
--- ingrédient » — les trois sortaient telles quelles du carnet, et c'est ce que
--- montraient les captures du 2 septembre.
---
--- On garde donc, pour chaque code qui porte un nom, une phrase de carnet qui
--- dit la même NATURE d'erreur sans nommer. Le joueur y perd le détail — il
--- l'a eu sur le coup — et y gagne une phrase française.
local SANS_NOM = {
    [9]  = "Un élément de trop a été identifié.",
    [10] = "Il faut davantage de l'un des éléments.",
    [11] = "Il y a trop de l'un des éléments.",
    [12] = "Un réglage est trop fort.",
    [13] = "Un réglage est trop faible.",
    [14] = "Un réglage ne convient pas ainsi.",
    [15] = "Une case a été identifiée.",
    [16] = "La valeur d'un réglage a été identifiée.",
    [17] = "Une quantité a été identifiée.",
}

--- Et ce que chaque métier en dit autrement.
local SANS_NOM_METIER = {
    forge = {
        [9]  = "Une matière de trop a été identifiée.",
        [10] = "Il faut davantage de l'une des matières.",
        [11] = "Il y a trop de l'une des matières.",
        [12] = "Un réglage est trop fort — la température, ou le travail.",
        [13] = "Un réglage est trop faible — la température, ou le travail.",
    },
    alchimie = {
        [9]  = "Un ingrédient de trop a été identifié.",
        [10] = "Il faut davantage de l'un des ingrédients.",
        [11] = "Il y a trop de l'un des ingrédients.",
        [12] = "Un réglage est trop fort — la chauffe, ou la durée.",
        [13] = "Un réglage est trop faible — la chauffe, ou la durée.",
    },
}

--- Ce que chaque métier dit autrement. Indexé par NUMERO de code, comme la
--- table commune : un trou veut dire « la phrase commune convient ».
local DIALECTE = {
    forge = {
        [2]  = { "Il manque quelque chose dans le foyer." },
        [3]  = { "Quelque chose de trop vient gâter la fonte." },
        [4]  = { "Les matières sont bonnes, les proportions non." },
        [6]  = { "Une seule chose sépare cette coulée de la réussite." },
        [7]  = { "L'erreur est dans le choix des matières, pas dans les quantités." },
        [9]  = { "%s n'a rien à faire dans ce foyer.", "res" },
        [10] = { "Il faudrait davantage de %s.", "res" },
        [11] = { "Il y a trop de %s.", "res" },
        [12] = { "La %s est trop forte.", "reglage" },
        [13] = { "La %s est trop faible.", "reglage" },
        [14] = { "La %s ne convient pas ainsi.", "reglage" },
        [16] = { "La %s doit être : %s.", "reglage_valeur" },
    },
    alchimie = {
        [2]  = { "Il manque quelque chose à cette préparation." },
        [3]  = { "Un ingrédient de trop perturbe la réaction." },
        [4]  = { "Les ingrédients sont bons, les proportions non." },
        [6]  = { "Une seule chose sépare cette préparation de la réussite." },
        [7]  = { "L'erreur est dans le choix des ingrédients, pas dans les doses." },
        [9]  = { "%s perturbe la réaction.", "res" },
        [10] = { "Il faudrait davantage de %s.", "res" },
        [11] = { "Il y a trop de %s.", "res" },
        [12] = { "La %s est trop forte.", "reglage" },
        [13] = { "La %s est trop faible.", "reglage" },
        [14] = { "La %s ne convient pas ainsi.", "reglage" },
        [16] = { "La %s doit être : %s.", "reglage_valeur" },
        [17] = { "Il en faut environ %d doses, de %s.", "n_res" },
    },
}

--- LES CODES QUE CHAQUE METIER NE DOIT JAMAIS RECEVOIR.
---
--- DOUBLURE DE `I.PORTEE`, cote client, et volontairement. Le serveur filtre
--- deja a la sortie ; celui-ci attrape le cas ou un serveur plus ancien — ou
--- un jour, une regression — laisserait passer un code de position vers
--- l'Alchimie. Une phrase absurde vaut moins que pas de phrase.
local INTERDITS = {
    atelier  = { [12] = true, [13] = true, [14] = true, [16] = true },
    forge    = { [5] = true, [8] = true, [15] = true },
    alchimie = { [5] = true, [8] = true, [15] = true },
}

--- Le libellé d'un réglage, tel que l'écran l'affiche déjà à côté de ses
--- boutons. Le serveur envoie la CLE (« temperature ») ; le joueur, lui, lit
--- « Température » sur son établi depuis toujours.
local LIBELLE = {
    temperature = "température",
    travail     = "type de travail",
    chauffe     = "chauffe",
    duree       = "durée",
}

--- Le mot d'un cran de réglage, depuis son rang dans l'échelle du poste.
---
--- L'ECHELLE EST PARTAGEE (`sh_craft_stations.lua`), donc les deux côtés lisent
--- la même — un cran ajouté un jour ne décalera pas les phrases.
function ARK_CRAFT.MotDeReglage(poste, cle, rang)
    local P = ARK_CRAFT.POSTES and ARK_CRAFT.POSTES[poste]
    local echelle = P and P.reglages and cle and P.reglages[cle]
    return echelle and echelle[tonumber(rang) or 0] or nil
end

--- Le nom affichable d'une ressource, ou un mot neutre si on ne la connaît pas.
local function NomRes(id)
    local c = id and ARK_CRAFT.CATALOGUE and ARK_CRAFT.CATALOGUE[id]
    return (c and c.nom) or "un ingrédient"
end

--- La phrase d'un indice, dans le vocabulaire du métier.
---
--- Rend `nil` si le code est inconnu de ce client — un serveur plus récent que
--- l'écran, par exemple. On préfère ne rien dire à afficher « indice 18 ».
---
--- Rend `nil` AUSSI si le code n'a pas cours à ce poste : mieux vaut se taire
--- que d'envoyer un alchimiste déplacer des fioles dont l'ordre est libre.
---
--- @param poste string|nil le métier ; sans lui, on parle la langue commune
function ARK_CRAFT.TexteIndice(code, charge, poste)
    code = tonumber(code) or 0

    if poste and INTERDITS[poste] and INTERDITS[poste][code] then return nil end

    local m = (poste and DIALECTE[poste] and DIALECTE[poste][code]) or INDICES[code]
    if not m then return nil end

    local forme, quoi = m[1], m[2]
    charge = charge or {}

    if quoi == "res"            then return forme:format(NomRes(charge.res)) end
    if quoi == "reglage" then
        return forme:format(LIBELLE[charge.reglage] or charge.reglage or "un réglage")
    end
    if quoi == "case_res"       then return forme:format(charge.case or 0, NomRes(charge.res)) end
    if quoi == "reglage_valeur" then
        -- LA VALEUR D'UN REGLAGE EST UN MOT, pas un nombre : « Forte »,
        -- « Lame », « Longue ». Le serveur envoie son RANG dans l'échelle
        -- déclarée du poste ; l'écran le retraduit. Afficher « la chauffe doit
        -- être à 3 » n'aurait dit à personne quel cran c'est.
        local v = charge.valeur or 0
        local mot = ARK_CRAFT.MotDeReglage and
                    ARK_CRAFT.MotDeReglage(poste, charge.reglage, v)
        return forme:format(LIBELLE[charge.reglage] or charge.reglage or "un réglage",
                            mot or tostring(v))
    end
    if quoi == "n_res"          then return forme:format(charge.n or 0, NomRes(charge.res)) end

    return forme
end

--- Le carnet, par poste. Vide tant que le serveur n'a rien dit.
E.carnet = E.carnet or {}

net.Receive("ARK_Craft_Carnet", function()
    local poste = ARK_CRAFT.POSTE_NUM[net.ReadUInt(2)]
    local n = net.ReadUInt(5)

    local pistes = {}
    for _ = 1, n do
        local p = {
            num    = net.ReadUInt(5),
            essais = net.ReadUInt(8),
            degre  = net.ReadUInt(3),
            codes  = {},
        }
        local nc = net.ReadUInt(4)
        for _ = 1, nc do
            -- ON GARDE LE CODE, PAS LA PHRASE.
            --
            --  LA PREMIERE VERSION TRADUISAIT ICI, et rangeait la phrase. Le
            --  filtre de portee ne s'appliquait donc qu'UNE fois, a la
            --  reception : tout ce qui remplissait `lignes` autrement — une
            --  donnee de demonstration, un banc, un futur chemin — affichait
            --  ce qu'il voulait. C'est exactement ce qui a mis « c'est leur
            --  place qui ne va pas » dans un carnet d'Alchimie.
            --
            --  En gardant le code, la phrase n'existe qu'au moment du dessin,
            --  et le dessin connait le poste : il ne PEUT PAS afficher un
            --  indice hors sujet, quelle que soit la provenance de la piste.
            p.codes[#p.codes + 1] = net.ReadUInt(5)
        end
        pistes[#pistes + 1] = p
    end

    -- ON N'ECRIT QUE SI LE POSTE EST CONNU, mais on a lu le message en entier
    -- quoi qu'il arrive : un `return` au milieu laisserait le flux net à moitié
    -- consommé.
    if poste then
        E.carnet[poste] = pistes
        hook.Run("ARK_Craft_CarnetChange", poste)
    end
end)

--- Les phrases d'une piste, dans la langue du métier, filtrées par sa portée.
---
--- MISE EN CACHE PAR (POSTE, CODE). La traduction est appelée a chaque frame de
--- dessin — c'est ce qui garantit qu'aucune phrase ne s'affiche sans etre
--- passee par le filtre. La refaire soixante fois par seconde serait
--- l'allocation par frame qu'OPTIMISATION.md §2 interdit ; le cache tient dans
--- une table de dix-sept entrees par métier.
local CACHE_TXT = {}

function ARK_CRAFT.LignesDePiste(poste, codes)
    local c = CACHE_TXT[poste]
    if not c then c = {} CACHE_TXT[poste] = c end

    local out = {}
    for _, code in ipairs(codes or {}) do
        local t = c[code]
        if t == nil then
            -- LE FILTRE DE PORTEE D'ABORD : un code sans cours ici ne produit
            -- rien, meme s'il a une phrase de carnet.
            --
            -- `false` veut dire « deja demande, et refuse » : sans lui, un code
            -- interdit repasserait par `TexteIndice` a chaque frame.
            if ARK_CRAFT.TexteIndice(code, nil, poste) then
                local m = SANS_NOM_METIER[poste]
                t = (m and m[code]) or SANS_NOM[code]
                    or ARK_CRAFT.TexteIndice(code, nil, poste)
            else
                t = false
            end
            c[code] = t
        end
        if t then out[#out + 1] = t end
    end
    return out
end

--- Les pistes ouvertes à ce poste, triées par numéro. Jamais `nil`.
function ARK_CRAFT.Carnet(poste)
    return E.carnet[poste] or {}
end

--- Le joueur ferme une piste. Le serveur revérifie qu'elle est à lui.
function ARK_CRAFT.AbandonnerPiste(poste, numero)
    local n = ARK_CRAFT.POSTE_ID[poste]
    if not n then return end

    net.Start("ARK_Craft_Abandonner")
        net.WriteUInt(n, 2)
        net.WriteUInt(math.Clamp(math.floor(tonumber(numero) or 0), 0, 31), 5)
    net.SendToServer()
end

--- Prend le métier de ce poste. Le serveur revérifie tout : qu'il est devant le
--- poste, et qu'il n'a pas déjà choisi.
function ARK_CRAFT.ChoisirMetier(poste)
    local n = ARK_CRAFT.POSTE_ID[poste]
    if not n then return end
    net.Start("ARK_Craft_ChoisirMetier")
        net.WriteUInt(n, 2)
    net.SendToServer()
end

-- LE NOM DE LA VEILLE, DECLARE AVANT SON PREMIER USAGE.
-- Une locale citee plus haut que sa declaration, Lua la lit comme une globale
-- nil : rien au chargement, une erreur a la premiere reponse du serveur.
-- C'est le piege documente en CLAUDE.md §22.
local MINUTEUR = "ARK_Craft_AttenteResultat"

net.Receive("ARK_Craft_Resultat", function()
    local etat = ARK_CRAFT.ETAT_NUM[net.ReadUInt(4)]

    if etat == "refuse" then
        timer.Remove(MINUTEUR)
        hook.Run("ARK_Craft_Resultat", { etat = "refuse", texte = net.ReadString() })
        return
    end

    local r = {
        etat    = etat,
        recette = ARK_CRAFT.RecetteDeNum(net.ReadUInt(ARK_CRAFT.BITS_REC)),
        texte   = net.ReadString(),
        premiere = net.ReadBool(),
        niveau  = net.ReadUInt(8),
        chances = net.ReadUInt(7),
        manque  = {},
    }
    if r.niveau == 0 then r.niveau = nil end

    local n = net.ReadUInt(4)
    for _ = 1, n do
        local res = ARK_CRAFT.ResDeNum(net.ReadUInt(ARK_CRAFT.BITS_RES))
        -- LE SERVEUR ECRIT `BITS_STOCK`. Ce `12` est un reste de l'epoque du
        -- stock plafonne : depuis l'elargissement a 32 bits, le client lisait
        -- les douze bits de POIDS FORT d'un nombre qui en fait trente-deux —
        -- c'est-a-dire zero pour toute quantite reelle. « Il te manque : Fer x0 ».
        -- L'autre lecteur (`ARK_Craft_Indice`) avait ete corrige, celui-ci non.
        local q   = net.ReadUInt(ARK_CRAFT.BITS_STOCK)
        if res then r.manque[#r.manque + 1] = { res = res, n = q } end
    end

    -- L'INDICE ARRIVE EN NUMERO. La phrase est construite ici : voir
    -- `ARK_CRAFT.TexteIndice`. Zero veut dire « pas d'indice » — le cas de tous
    -- les etats sauf `inconnu`, et de `inconnu` quand rien ne ressemblait.
    --
    -- ON LIT TOUT CE QUE LE SERVEUR A ECRIT, meme ce dont on ne fera rien :
    -- sauter un champ decalerait la suite du message.
    local codeID = net.ReadUInt(5)
    if codeID > 0 then
        r.indice = codeID
        r.charge = {
            res     = ARK_CRAFT.ResDeNum(net.ReadUInt(ARK_CRAFT.BITS_RES)),
            reglage = net.ReadString(),
            -- Le RANG dans l'échelle du poste, pas la valeur : `ARK_CRAFT.MotDeReglage`
            -- le retraduit en « Forte », « Lame », « Longue ».
            valeur  = net.ReadUInt(4),
            case    = net.ReadUInt(4),
            n       = net.ReadUInt(8),
        }
        if r.charge.reglage == "" then r.charge.reglage = nil end
    end
    r.carnet_plein = net.ReadBool()

    -- Le métier, pour que l'indice se dise dans sa langue.
    r.poste = ARK_CRAFT.POSTE_NUM[net.ReadUInt(2)]

    r.faits   = net.ReadUInt(ARK_CRAFT.BITS_LOT)
    r.demande = net.ReadUInt(ARK_CRAFT.BITS_LOT)

    timer.Remove(MINUTEUR)
    if ARK_CRAFT.DiagReponse then ARK_CRAFT.DiagReponse(r) end
    hook.Run("ARK_Craft_Resultat", r)
end)

--- L'aperçu de ce qui est posé : c'est le serveur qui a tout décidé.
---
--- `ARK_CRAFT.Apercu` est LA source de vérité de l'écran. Il n'y a rien à
--- recalculer : ni ce que la pose produit, ni si on peut se le payer, ni les
--- chances. L'écran affiche ce qu'on lui dit.
ARK_CRAFT.Apercu = ARK_CRAFT.Apercu or { trouve = false }

--- Ce que chaque poste sait utiliser, tel que le serveur l'a dit.
---
--- `nil` veut dire « pas encore recu », et PAS « rien ». La distinction porte
--- tout ce qui suit.
E.utilisables = E.utilisables or {}

--- Où chaque matériau peut être utilisé, tel que le serveur l'a déduit des
--- vraies recettes. Valeur : masque Atelier/Forge/Alchimie sur trois bits.
E.utilisations = E.utilisations or {}

-- Chaînes complètes et immuables : les fiches les lisent sans concaténer ni
-- recréer une table à chaque survol.
local LIGNES_UTILISATIONS = {
    [1] = "Utilisable dans : Atelier",
    [2] = "Utilisable dans : Forge",
    [3] = "Utilisable dans : Atelier • Forge",
    [4] = "Utilisable dans : Alchimie",
    [5] = "Utilisable dans : Atelier • Alchimie",
    [6] = "Utilisable dans : Forge • Alchimie",
    [7] = "Utilisable dans : Atelier • Forge • Alchimie",
}
local LIGNE_HISTORIQUE = "Ancienne ressource — plus utilisée actuellement"

--- La ligne prête à dessiner pour un identifiant de ressource ou d'objet F4.
--- `nil` signifie que la synchronisation n'est pas encore arrivée ou que
--- l'objet n'est l'ingrédient d'aucune recette.
function ARK_CRAFT.LigneUtilisations(id)
    if not isstring(id) or id == "" then return nil end

    -- Ces quatre objets ne font plus partie du système actuel. L'ancien addon
    -- Forge conserve encore ses recettes dans le dépôt, mais les présenter
    -- comme une destination active enverrait le joueur vers un système retiré.
    if ARK_CRAFT.EstHistorique and ARK_CRAFT.EstHistorique(id) then
        return LIGNE_HISTORIQUE
    end

    local res = id
    if not (ARK_CRAFT.RES and ARK_CRAFT.RES[res]) and ARK_CRAFT.F4VersRes then
        res = ARK_CRAFT.F4VersRes(id)
    end
    if not res then return nil end

    return LIGNES_UTILISATIONS[E.utilisations[res]]
end

net.Receive("ARK_Craft_Utilisations", function()
    local n = net.ReadUInt(8)
    local t = {}
    for _ = 1, n do
        local res = ARK_CRAFT.ResDeNum(net.ReadUInt(ARK_CRAFT.BITS_RES))
        local masque = net.ReadUInt(3)
        if res and masque > 0 and masque <= 7 then t[res] = masque end
    end

    -- Remplacement intégral : une recette retirée ne doit pas laisser une
    -- ancienne destination dans les fiches jusqu'à la reconnexion suivante.
    E.utilisations = t
    E.utilisationsRecues = true
    hook.Run("ARK_Craft_UtilisationsChange")
end)

--- La derniere liste VALIDE vue pour un poste, gardee au-dela d'une fermeture
--- d'ecran. Rouvrir l'Atelier ne doit pas repasser par une colonne vide alors
--- qu'on sait deja ce qu'il utilise.
ARK_CRAFT.UtilisablesCache = ARK_CRAFT.UtilisablesCache or {}

--- Les reprises : trois demandes, espacees, avant de renoncer.
---
--- ON NE SE CONTENTE PAS D'ATTENDRE. La premiere version armait un simple
--- delai et affichait « Ressources indisponibles » a son expiration — sans
--- jamais rien redemander. Un paquet perdu, ou un envoi qui n'a pas eu lieu,
--- et l'ecran restait bloque la pour toute la session.
ARK_CRAFT.REPRISES_UTILISABLES = { 0, 1.0, 2.5 }

--- Apres la derniere reprise, on laisse encore ce temps a la reponse.
ARK_CRAFT.DELAI_UTILISABLES = 3

local attente = {}   -- [poste] = instant a partir duquel on renonce
local MINUTEUR_UTIL = "ARK_Craft_DemandeUtilisables_"

--- Demande la liste au serveur. Il verifiera qu'on est bien devant le poste.
local function Demander(poste)
    net.Start("ARK_Craft_DemandeUtilisables")
        net.WriteUInt(ARK_CRAFT.POSTE_ID[poste] or 0, 2)
    net.SendToServer()
end

--- Le poste vient d'etre ouvert : on demande, et on relance si rien ne vient.
function ARK_CRAFT.AttendreUtilisables(poste)
    if not poste or not ARK_CRAFT.POSTE_ID[poste] then return end

    -- Deja une liste utilisable en main : rien a demander.
    if E.utilisables[poste] and next(E.utilisables[poste]) ~= nil then return end

    local reprises = ARK_CRAFT.REPRISES_UTILISABLES
    local derniere = reprises[#reprises] or 0
    attente[poste] = CurTime() + derniere + ARK_CRAFT.DELAI_UTILISABLES

    for i, delai in ipairs(reprises) do
        local cle = MINUTEUR_UTIL .. poste .. "_" .. i
        timer.Remove(cle)
        if delai <= 0 then
            Demander(poste)
        else
            timer.Create(cle, delai, 1, function()
                -- Arrivee entre-temps : on ne redemande pas pour rien.
                if E.utilisables[poste] and next(E.utilisables[poste]) ~= nil then return end
                if ARK_CRAFT.Diag and ARK_CRAFT.Diag() then
                    print(("[ark_craft][diag] reprise %d pour '%s'"):format(i, poste))
                end
                Demander(poste)
            end)
        end
    end
end

--- Desarme tout pour ce poste.
local function ArreterAttente(poste)
    attente[poste] = nil
    for i = 1, #ARK_CRAFT.REPRISES_UTILISABLES do
        timer.Remove(MINUTEUR_UTIL .. poste .. "_" .. i)
    end
end

--- Le diagnostic client, leve a la main : `ark_craft_diag_utilisables 1`.
CreateClientConVar("ark_craft_diag_utilisables", "0", true, false,
    "1 = journalise la demande et la reception de la liste utilisable.")

function ARK_CRAFT.Diag()
    local cv = GetConVar("ark_craft_diag_utilisables")
    return cv and cv:GetBool() or false
end

net.Receive("ARK_Craft_Utilisables", function()
    local poste = ARK_CRAFT.POSTE_NUM[net.ReadUInt(2)]
    local n = net.ReadUInt(8)
    local t, vus = {}, 0
    for _ = 1, n do
        local res = ARK_CRAFT.ResDeNum(net.ReadUInt(ARK_CRAFT.BITS_RES))
        if res then t[res] = true vus = vus + 1 end
    end
    if not poste then return end

    E.utilisables[poste] = t
    ArreterAttente(poste)

    -- ON NE MET EN CACHE QUE CE QUI EST UTILE. Une liste vide n'est pas une
    -- reponse exploitable : la garder ecraserait un cache valide par du vide.
    if vus > 0 then ARK_CRAFT.UtilisablesCache[poste] = t end

    if ARK_CRAFT.Diag() then
        print(("[ark_craft][diag] recu pour '%s' : %d identifiants, etat = %s")
            :format(poste, vus, ARK_CRAFT.EtatUtilisables(poste)))
    end

    hook.Run("ARK_Craft_UtilisablesChange", poste)
end)

--- Ou en est-on pour ce poste ?
---
--- @return string  "pret" | "cache" | "attente" | "indisponible"
function ARK_CRAFT.EtatUtilisables(poste)
    local t = E.utilisables[poste]
    if t and next(t) ~= nil then return "pret" end

    local c = ARK_CRAFT.UtilisablesCache[poste]
    if c and next(c) ~= nil then return "cache" end

    local fin = attente[poste]
    if fin and CurTime() < fin then return "attente" end
    return "indisponible"
end

--- Ce poste sait-il utiliser cette ressource ?
---
--- ON NE REPOND JAMAIS « OUI » PAR DEFAUT. La premiere version l'a fait, et
--- l'Atelier montrait brievement du bronze renforce entre l'ouverture et
--- l'arrivee du paquet — c'est-a-dire exactement le defaut qu'on repare, en
--- plus court. Tant qu'on ne sait pas, on ne montre rien : la colonne dit
--- « Chargement… », et l'ecran ne ment pas.
---
--- Le cache d'un poste deja ouvert dans cette session evite ce vide.
function ARK_CRAFT.PosteUtilise(poste, res)
    local t = E.utilisables[poste]
    if t and next(t) ~= nil then return t[res] == true end

    local c = ARK_CRAFT.UtilisablesCache[poste]
    if c and next(c) ~= nil then return c[res] == true end

    return false
end

--- Ce que la colonne doit ecrire a la place des objets, ou nil si elle affiche
--- normalement.
function ARK_CRAFT.MessageColonne(poste)
    local e = ARK_CRAFT.EtatUtilisables(poste)
    if e == "attente"      then return "Chargement…" end
    if e == "indisponible" then return "Ressources indisponibles" end
    return nil
end

net.Receive("ARK_Craft_Indice", function()
    local a = { trouve = net.ReadBool() }

    if not a.trouve then
        a.indice = net.ReadString()
    else
        a.connue = net.ReadBool()
        local num = net.ReadUInt(ARK_CRAFT.BITS_REC)
        a.recette = (num > 0) and ARK_CRAFT.RecetteDeNum(num) or nil
        a.assez   = net.ReadBool()
        a.amelioration = net.ReadBool()

        -- LE DÉTAIL DES CHANCES. `a.chances` reste le total — rien de ce qui
        -- l'affichait déjà ne change. Les trois champs qui suivent disent d'où
        -- il vient, pour que le bonus de maîtrise cesse d'être invisible.
        a.chances  = net.ReadUInt(7)
        a.base     = net.ReadUInt(7)
        a.maitrise = net.ReadUInt(6)
        a.bonus    = net.ReadUInt(6)

        -- Le niveau qu'il faut pour la fabriquer. L'écran s'en sert pour écrire
        -- « Recette verrouillée » ; le vrai refus, lui, est côté serveur.
        --
        -- ON NE CONCLUT PAS ICI. Ce message ne dit pas de quel poste il parle,
        -- et comparer au niveau du mauvais métier afficherait un verrou faux.
        -- Les écrans, eux, savent où ils sont : `ARK_CRAFT.ApercuVerrouille`.
        a.requis = net.ReadUInt(8)

        a.manque = {}
        local n = net.ReadUInt(4)
        for _ = 1, n do
            local res = ARK_CRAFT.ResDeNum(net.ReadUInt(ARK_CRAFT.BITS_RES))
            local q   = net.ReadUInt(ARK_CRAFT.BITS_STOCK)
            if res then a.manque[#a.manque + 1] = { res = res, n = q } end
        end
    end

    ARK_CRAFT.Apercu = a
    hook.Run("ARK_Craft_Apercu", a)
end)

--- La combinaison d'une recette déjà découverte, pour remplir la table.
---
--- Le serveur ne l'envoie que s'il a vérifié qu'on la connaît : ce qui arrive
--- ici est donc toujours légitime.
net.Receive("ARK_Craft_Combinaison", function()
    local id = ARK_CRAFT.RecetteDeNum(net.ReadUInt(ARK_CRAFT.BITS_REC))
    local poste = ARK_CRAFT.POSTE_NUM[net.ReadUInt(2)]
    if not id or not poste then return end

    local function LireCase()
        local t = net.ReadUInt(2)
        if t == 0 then return nil end
        if t == 2 then
            local e = ARK_CRAFT.EquipDeNum(net.ReadUInt(ARK_CRAFT.BITS_EQ))

            -- `EquipDeNum` REND DÉJÀ L'IDENTIFIANT DU SERVEUR. Le retraduire
            -- par `ARK_CRAFT.EQUIP[e]` chercherait « ark_bague_t1 » parmi des
            -- clés qui s'appellent « bague_t1 » : toujours `nil`, donc une case
            -- sans identifiant ET sans quantité — que l'écran de l'atelier
            -- compare ensuite à un nombre, et qui plante à chaque image.
            --
            -- Le décodeur du serveur avait la même ligne et a été corrigé ;
            -- celui-ci était son jumeau, et il avait été oublié.
            return e and { equip = e } or nil
        end
        local res = ARK_CRAFT.ResDeNum(net.ReadUInt(ARK_CRAFT.BITS_RES))
        local n   = net.ReadUInt(ARK_CRAFT.BITS_QTE)
        return res and { res = res, n = n } or nil
    end

    local pose
    if poste == "atelier" then
        pose = {}
        for i = 1, 9 do pose[i] = LireCase() end
    else
        local P = ARK_CRAFT.POSTES[poste]
        pose = { slots = {}, libres = {}, reglages = {} }
        for _, nom in ipairs(P.slots or {}) do pose.slots[nom] = LireCase() end
        for _, nom in ipairs(P.libres or {}) do pose.libres[nom] = LireCase() end
        local e = LireCase()
        pose.equipement = e and e.equip or nil
        for _, cle in ipairs(P.reglages_ordre or {}) do
            local i = net.ReadUInt(3)
            pose.reglages[cle] = (i > 0) and P.reglages[cle][i] or nil
        end
    end

    hook.Run("ARK_Craft_Combinaison", id, poste, pose)
end)

net.Receive("ARK_Craft_OuvrirEcran", function()
    local poste = ARK_CRAFT.POSTE_NUM[net.ReadUInt(2)]
    if not poste then return end
    E.poste = poste
    -- On arme l'attente de la liste utilisable AVANT d'annoncer l'ouverture :
    -- l'ecran se dessine des la frame suivante, et il doit savoir dire
    -- « Chargement… » plutot que d'afficher un sac non filtre.
    ARK_CRAFT.AttendreUtilisables(poste)
    hook.Run("ARK_Craft_Ouvrir", poste)
end)

-- ── Envoyer ─────────────────────────────────────────────────────────────────

--- Écrit une case sur le fil, dans la forme exacte que le serveur lit.
---
--- LES DEUX CÔTÉS ÉCRIVENT LA MÊME SUITE, et c'est la seule chose qui compte
--- ici. Un champ de plus d'un côté, et tout ce qui suit se lit décalé — un
--- décalage de flux réseau ne lève aucune erreur, il donne juste des valeurs
--- absurdes très loin de la cause.
local function EcrireCase(c)
    if not c then net.WriteUInt(0, 2) return end

    if c.equip then
        local n = ARK_CRAFT.NumDeEquip(c.equip)
        if not n then net.WriteUInt(0, 2) return end
        net.WriteUInt(2, 2)
        net.WriteUInt(n, ARK_CRAFT.BITS_EQ)
        return
    end

    local n = ARK_CRAFT.NumDeRes(c.res)
    if not n then net.WriteUInt(0, 2) return end
    net.WriteUInt(1, 2)
    net.WriteUInt(n, ARK_CRAFT.BITS_RES)
    net.WriteUInt(math.Clamp(c.n or 1, 1, ARK_CRAFT.QTE_MAX), ARK_CRAFT.BITS_QTE)
end

local function EcrireReglage(valeurs, choisi)
    for i, v in ipairs(valeurs) do
        if v == choisi then net.WriteUInt(i, 3) return end
    end
    net.WriteUInt(0, 3)
end

--- Met sur le fil ce qui est posé à un poste.
function ARK_CRAFT.EcrirePose(poste, pose)
    local P = ARK_CRAFT.POSTES[poste]
    if not P then return false end

    net.WriteUInt(ARK_CRAFT.POSTE_ID[poste], 2)

    if poste == "atelier" then
        for i = 1, 9 do EcrireCase(pose[i]) end
        return true
    end

    for _, nom in ipairs(P.slots or {}) do EcrireCase(pose.slots and pose.slots[nom]) end
    for _, nom in ipairs(P.libres or {}) do EcrireCase(pose.libres and pose.libres[nom]) end

    if P.slot_equip then
        EcrireCase(pose.equipement and { equip = pose.equipement } or nil)
    end
    if P.slot_bonus then
        net.WriteBool(pose.bonus and true or false)
    end

    for _, cle in ipairs(P.reglages_ordre or {}) do
        EcrireReglage(P.reglages[cle], pose.reglages and pose.reglages[cle])
    end
    return true
end

--- Demande une fabrication.
--- Combien de temps on attend une reponse avant de rendre le bouton.
---
--- SIX SECONDES, C'ETAIT UN ECRAN MORT. Quand le garde-fou reseau refuse un
--- message, il ne repond RIEN : le bouton restait verrouille six secondes, et
--- le joueur concluait que le poste etait casse.
---
--- ON NE DESCEND PAS PLUS BAS QUE TROIS, ET C'EST DELIBERE. La veille ne sait
--- pas si la fabrication a eu lieu : elle sait seulement qu'aucune reponse
--- n'est arrivee. La rendre trop courte, c'est rendre la main a un joueur dont
--- la fabrication est peut-etre en train d'aboutir — il reclique, et le
--- deuxieme envoi passe la cadence du serveur. Trois secondes tiennent tres
--- large sur un aller-retour reel (quelques dizaines de millisecondes) sans
--- ouvrir cette porte.
ARK_CRAFT.DELAI_REPONSE = 3

-- ── La cadence, tenue ICI parce que le serveur la fait taire ────────────────
--
--  `ARK_Craft_Fabriquer` est bride a un demi-tour de manivelle cote serveur
--  (`sv_craft_net`, cooldown 0.5). Le garde-fou refuse SANS REPONDRE : la
--  demande disparait, et le bouton attend six secondes une reponse qui ne
--  viendra jamais. Maintenant que l'ecran envoie meme sans apercu, deux clics
--  rapproches sont un geste ordinaire — on ne peut plus se permettre que le
--  second parte dans le vide.
--
--  On tient donc la meme horloge de ce cote, avec une marge : le joueur
--  apprend TOUT DE SUITE qu'il a clique trop vite, au lieu de croire que le
--  poste est casse. Ce n'est PAS un controle de securite — c'est un miroir de
--  celui du serveur, qui reste seul juge.
--
--  Le compte est unique pour les trois postes : le quota du garde-fou est par
--  JOUEUR, pas par ecran.
--
--  LA MARGE EST DE TRENTE POUR CENT, PAS DE DIX. Les deux horloges ne sont pas
--  la meme : le client mesure l'ecart entre ses ENVOIS, le serveur celui entre
--  ses RECEPTIONS. La gigue du reseau se glisse entre les deux, et 0.55 contre
--  0.50 lui laissait cinquante millisecondes — moins qu'un hoquet ordinaire.
--  Un envoi que le client croyait bon partait alors dans le vide, et le bouton
--  attendait une reponse qui n'arriverait jamais.
ARK_CRAFT.CADENCE_FABRIQUER = 0.65

local dernierEnvoi = -1000

--- Le joueur peut-il envoyer une fabrication maintenant ?
--- @return boolean, number  false et le temps restant, sinon true
function ARK_CRAFT.PeutFabriquer()
    local reste = (dernierEnvoi + ARK_CRAFT.CADENCE_FABRIQUER) - CurTime()
    if reste > 0 then return false, reste end
    return true
end

--- Le bouton se verrouille au clic et attend la reponse du serveur. C'est ce
--- verrou qui empeche le double envoi — mais il faut qu'il se LEVE.
---
--- LE SERVEUR NE REPOND PAS TOUJOURS. Un refus d'anti-spam, un joueur qui n'est
--- plus devant le poste, une deconnexion au mauvais moment : la demande part et
--- rien ne revient. Le verrou restait alors ferme pour le reste de la session,
--- et le joueur avait un bouton mort sans savoir pourquoi. On arme donc une
--- veille : passe le delai, on rend la main en le disant.
function ARK_CRAFT.Fabriquer(poste, pose, lot)
    dernierEnvoi = CurTime()
    net.Start("ARK_Craft_Fabriquer")
    if not ARK_CRAFT.EcrirePose(poste, pose) then
        net.Abort()
        -- La demande n'est jamais partie : ne pas laisser le bouton verrouille
        -- en attente d'une reponse a un message qui n'existe pas.
        hook.Run("ARK_Craft_Resultat", { etat = "refuse",
            texte = "La table n'a pas pu être envoyée." })
        return
    end
    net.WriteUInt(math.Clamp(math.floor(tonumber(lot) or 1), 1, ARK_CRAFT.LOT_MAX),
        ARK_CRAFT.BITS_LOT)
    net.SendToServer()
    if ARK_CRAFT.DiagEnvoi then ARK_CRAFT.DiagEnvoi(poste) end

    timer.Create(MINUTEUR, ARK_CRAFT.DELAI_REPONSE, 1, function()
        -- ON N'INVITE PLUS A RECLIQUER LES YEUX FERMES. La veille ne sait pas
        -- si la fabrication a eu lieu — seulement qu'aucune reponse n'est
        -- revenue. « Réessaie » poussait a un second envoi qui, lui, pouvait
        -- aboutir : deux objets pour un lot d'ingredients. Le tas F4 se remet a
        -- jour tout seul (`sv_craft_sync`), donc on renvoie le joueur a ce
        -- qu'il peut verifier.
        hook.Run("ARK_Craft_Resultat", { etat = "refuse",
            texte = "Pas de réponse du serveur. Vérifie ton sac avant de relancer." })
    end)
end

-- ── Le lot : combien d'exemplaires part un clic, par poste ─────────────────
local lot = { atelier = 1, forge = 1, alchimie = 1 }

function ARK_CRAFT.Lot(poste)
    return lot[poste] or 1
end

function ARK_CRAFT.RegleLot(poste, n)
    lot[poste] = math.Clamp(math.floor(tonumber(n) or 1), 1, ARK_CRAFT.LOT_MAX)
end

--- A chaque ouverture d'ecran : un ×40 oublie ne doit pas partir par surprise.
function ARK_CRAFT.RemettreLot(poste)
    lot[poste] = 1
end

--- La fin du message de reussite quand le clic en demandait plusieurs :
--- « ×40 », ou « ×12/40 · ressources épuisées » si le lot s'est arrete avant.
function ARK_CRAFT.SuffixeLot(res)
    local demande = res.demande or 1
    if demande <= 1 then return "" end
    local faits = res.faits or 1
    if faits >= demande then return " ×" .. faits end
    local raison = (isstring(res.rp) and res.rp ~= "") and res.rp or "ressources épuisées"
    return string.format(" ×%d/%d · %s", faits, demande, raison)
end

--- Demande l'aperçu de ce qui est posé.
---
--- APPELÉ SUR CHANGEMENT, JAMAIS PAR IMAGE. La table ne bouge qu'au clic ; y
--- envoyer une demande à chaque image, ce serait cent quarante messages par
--- seconde et par joueur pour un résultat qui ne change pas. Un court délai
--- regroupe en plus les manipulations rapides — poser trois ingrédients à la
--- suite ne fait qu'une demande.
--- LE GROUPAGE DOIT TENIR LA CADENCE DU SERVEUR, PAS L'INVERSE.
---
--- `ARK_Craft_Indice` est bride a 0.15 s cote serveur (`sv_craft_net`). Grouper
--- sur 0.12 s, c'etait donc envoyer plus vite que le serveur n'accepte : une
--- demande sur deux tombait en COOLDOWN_BLOCKED, SANS REPONSE. L'apercu restait
--- alors sur l'etat d'avant — un nom perime dans le panneau, un bouton grise
--- sur une table pourtant bonne — et personne n'etait prevenu.
---
--- Ce nombre doit rester >= a la cadence serveur. Un banc le verifie
--- (`banc_double_clic`), justement parce que les deux vivent dans des fichiers
--- differents et que rien d'autre ne les relie.
ARK_CRAFT.GROUPAGE_APERCU = 0.16

local attente = nil

function ARK_CRAFT.DemanderApercu(poste, pose)
    attente = { poste = poste, pose = pose }
    if timer.Exists("ARK_Craft_Apercu") then return end

    timer.Create("ARK_Craft_Apercu", ARK_CRAFT.GROUPAGE_APERCU, 1, function()
        local a = attente
        attente = nil
        if not a then return end

        net.Start("ARK_Craft_Indice")
        if not ARK_CRAFT.EcrirePose(a.poste, a.pose) then net.Abort() return end
        net.SendToServer()
    end)
end

--- Demande la combinaison d'une recette connue, pour remplir la table.
function ARK_CRAFT.DemanderCombinaison(id)
    local n = ARK_CRAFT.NumDeRecette(id)
    if not n then return end
    net.Start("ARK_Craft_Combinaison")
        net.WriteUInt(n, ARK_CRAFT.BITS_REC)
    net.SendToServer()
end

-- ── Le schéma d'une case, et ses trois lectures ─────────────────────────────
--
--  UNE SEULE FORME, CELLE QUE LE PONT PRODUIT :
--      ressource   { res = "<identifiant>", n = <quantité> }
--      équipement  { equip = "<identifiant serveur>" }   (+ `source` parfois)
--      vide        nil
--
--  Les trois écrans lisaient des noms qui n'ont jamais existé — `id`, `qty`,
--  `count`, `resId`, `equipId` — et comparaient donc `nil` à un nombre à chaque
--  image dès qu'une case était remplie. Ces aides existent pour qu'il n'y ait
--  plus qu'UN endroit qui sache lire une case.

--- La case est-elle bien formée ? Une case vide en est une.
function ARK_CRAFT.CaseValide(c)
    if c == nil then return true end
    if not istable(c) then return false end

    if c.equip ~= nil then
        return isstring(c.equip) and c.equip ~= ""
    end

    if c.res ~= nil then
        return isstring(c.res) and c.res ~= ""
            and (c.n == nil or (isnumber(c.n) and c.n > 0))
    end

    return false
end

--- La quantité d'une case ressource. Une case sans quantité en vaut une.
function ARK_CRAFT.CaseQuantite(c)
    if not istable(c) then return 0 end
    return math.max(1, math.floor(tonumber(c.n) or 1))
end

--- La clé D'ARTISANAT d'une case équipement, pour l'affichage.
---
--- Les catalogues d'écran (`EquipInfo`) sont indexés par la clé d'artisanat,
--- alors que la case porte l'identifiant SERVEUR. Le pont ajoute parfois
--- `source` ; quand il ne l'a pas fait — une case remplie depuis une recette
--- connue, par exemple — on retraduit.
function ARK_CRAFT.CaseCleEquip(c)
    if not istable(c) then return nil end
    if c.source then return c.source end
    if not c.equip then return nil end
    return ARK_CRAFT.EquipVersArtisanat and ARK_CRAFT.EquipVersArtisanat(c.equip) or c.equip
end

-- ── La fiche d'une case posée ───────────────────────────────────────────────
--
--  CLIQUER UNE RECETTE POSE SES INGREDIENTS, QU'ON LES AIT OU NON : le serveur
--  renvoie la combinaison et le pont la recopie telle quelle. La case passe au
--  rouge quand le sac n'en a pas assez, mais une icone seule ne dit pas QUELLE
--  ressource aller chercher. Les trois postes montrent donc, sur une case
--  remplie, la fiche que le joueur a deja dans sa colonne — nom, rarete,
--  utilite — et ce qui lui manque : ce que le sac contient face a ce que la
--  pose entiere en demande.
--
--  LA FICHE APPARTIENT A L'ECRAN ET N'EST REECRITE QUE SI ELLE CHANGE. Les
--  `Think` qui l'appellent tournent a chaque image : y recreer une table et
--  trois chaines a chaque survol serait une allocation par image
--  (OPTIMISATION.md §2). Tant que la case, son contenu et le stock ne bougent
--  pas, on rend la meme table sans rien construire.
--
--  La couleur du manque est creee au premier besoin, comme celles du palier :
--  ce fichier se charge aussi hors du jeu, sur les bancs, sans `Color`.
local C_FICHE_MANQUE

--- Remplit `fiche` pour la case survolée, ou rend nil si elle est vide.
---
--- @param fiche table  la table de l'écran, réutilisée d'une image à l'autre
--- @param cle   any    ce qui désigne la case dans l'écran (index ou nom)
--- @param c     table  la case survolée, au schéma du pont
--- @param cases table  toutes les cases de la pose (`L.grid` ou `L.slots`)
--- @return table|nil  `fiche` : title, rarity, line2, line3, col3
function ARK_CRAFT.FicheCase(fiche, cle, c, cases)
    if c == nil or not ARK_CRAFT.CaseValide(c) then return nil end

    if c.equip then
        local id = ARK_CRAFT.CaseCleEquip(c)
        if fiche.cle == cle and fiche.id == id and fiche.stock == nil then return fiche end
        local e = ARK_CRAFT.CATALOGUE and ARK_CRAFT.CATALOGUE[id]
        fiche.cle, fiche.id, fiche.stock, fiche.requis = cle, id, nil, nil
        fiche.title  = e and ARK_CRAFT.NomAffichable(e) or (ARK_CRAFT.NomDe(id))
        fiche.rarity = e and e.rarete or nil
        fiche.line2  = "Équipement à améliorer"
        fiche.line3  = nil
        fiche.col3   = nil
        return fiche
    end

    -- LA POSE ENTIERE, PAS LA CASE : en fabrication une case ne porte qu'une
    -- unite, et trois cases de fer font trois fers a avoir dans le sac.
    local id, requis = c.res, 0
    if istable(cases) then
        for _, autre in pairs(cases) do
            if istable(autre) and autre.res == id then
                requis = requis + ARK_CRAFT.CaseQuantite(autre)
            end
        end
    end
    requis = math.max(requis, ARK_CRAFT.CaseQuantite(c))
    local stock = E.stock[id] or 0

    if fiche.cle == cle and fiche.id == id and fiche.stock == stock
        and fiche.requis == requis then
        return fiche
    end

    local r = ARK_CRAFT.RES and ARK_CRAFT.RES[id]
    fiche.cle, fiche.id, fiche.stock, fiche.requis = cle, id, stock, requis
    fiche.title  = (r and r.label) or (ARK_CRAFT.NomDe(id))
    fiche.rarity = (r and r.rarete) or "Commun"
    fiche.line2  = "Utilité : " .. ((r and r.util) or "Ressource d’artisanat")
    fiche.line3  = "En stock : " .. stock .. " / " .. requis .. " requis"
    if stock < requis then
        C_FICHE_MANQUE = C_FICHE_MANQUE or Color(150, 28, 20)
        fiche.col3 = C_FICHE_MANQUE
    else
        fiche.col3 = nil
    end
    return fiche
end

--- Se plaint d'une case abîmée, une fois par forme, et seulement en développement.
local dejaDit = {}
function ARK_CRAFT.CaseSePlaindre(ou, c)
    local cle = tostring(ou)
    if dejaDit[cle] then return end
    dejaDit[cle] = true
    ErrorNoHalt(string.format(
        "[ark_craft] case mal formee dans %s : %s — la case est ignoree, " ..
        "aucune recette ne peut correspondre\n", cle, tostring(c)))
end

-- ── La fermeture automatique de l'écran ─────────────────────────────────────
--
--  L'ÉCRAN SE FERME, LE SERVEUR VÉRIFIE QUAND MÊME. Ce qui suit est un confort :
--  un client modifié garde sa fenêtre ouverte et continue d'envoyer. C'est
--  pourquoi `AuPoste` côté serveur contrôle le joueur vivant, la classe du
--  poste et la distance À CHAQUE DEMANDE, écran ouvert ou non. Fermer la
--  fenêtre n'autorise jamais à relâcher un contrôle.
--
--  Trois raisons de fermer, et ce sont celles du propriétaire :
--      la mort, la disparition du poste, l'éloignement.

local CLASSE_POSTE = {
    atelier  = "ark_craft_atelier",
    forge    = "ark_craft_forge",
    alchimie = "ark_craft_alambic",
}

--- La même portée que le serveur, avec une marge.
---
--- POURQUOI PLUS LARGE QUE CELLE DU SERVEUR. À portée strictement égale, un pas
--- de côté ferme l'écran alors que le serveur accepterait encore : l'écran
--- clignoterait au bord. On ferme un peu plus loin, et c'est le serveur qui
--- refuse entre les deux — ce qui est le bon ordre des choses.
local PORTEE_ECRAN  = 260
local PORTEE_ECRAN2 = PORTEE_ECRAN * PORTEE_ECRAN

local posteOuvert = nil

hook.Add("ARK_Craft_Ouvrir", "ArkCraft_SuivreOuverture", function(poste)
    posteOuvert = poste
end)

hook.Add("ARK_Craft_Fermer", "ArkCraft_DesarmerAttente", function()
    timer.Remove(MINUTEUR)
end)

hook.Add("ARK_Craft_Fermer", "ArkCraft_OublierOuverture", function()
    posteOuvert = nil
end)

--- Ferme l'écran, quel qu'il soit.
local function Fermer(motif)
    if not posteOuvert then return end
    posteOuvert = nil
    hook.Run("ARK_Craft_Fermer", motif)
end

-- Deux fois par seconde : la table est vide la plupart du temps, et personne ne
-- traverse deux cent soixante unités en un demi-tour de seconde.
timer.Create("ArkCraft_VeilleEcran", 0.5, 0, function()
    if not posteOuvert then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if not ply:Alive() then
        Fermer("mort")
        return
    end

    local classe = CLASSE_POSTE[posteOuvert]
    if not classe then
        Fermer("poste inconnu")
        return
    end

    -- Le poste le plus proche de sa classe. Aucun, ou trop loin : on ferme.
    local pos, proche = ply:GetPos(), false
    for _, e in ipairs(ents.FindByClass(classe)) do
        if IsValid(e) and e:GetPos():DistToSqr(pos) <= PORTEE_ECRAN2 then
            proche = true
            break
        end
    end

    if not proche then Fermer("poste absent ou trop loin") end
end)

-- ── LE DIAGNOSTIC DU CLIC ───────────────────────────────────────────────────
--
--  UN DIAGNOSTIC SERVEUR NE SUFFIT PAS. Le bouton n'envoie rien tant que
--  `L.CanCraft()` est faux : si le joueur clique et qu'il ne se passe rien, le
--  serveur ne voit RIEN, et l'on cherche un defaut la ou il n'y en a pas.
--
--  Celui-ci parle depuis le client, dans SA console, et dit les trois valeurs
--  qui decident : `matched`, `assez`, `crafting`.

CreateClientConVar("ark_craft_diag_clic", "0", true, false,
    "1 = journalise le clic sur Tester : CanCraft, matched, assez, crafting.")

local function DiagClicActif()
    local cv = GetConVar("ark_craft_diag_clic")
    return cv and cv:GetBool() or false
end

--- Ce que le clic voit, juste avant de decider s'il envoie.
---
--- @param poste string
--- @param L table   la logique du pont de CE poste
function ARK_CRAFT.DiagClic(poste, L)
    if not DiagClicActif() then return end

    local m = L and L.matched
    local peut = L and L.CanCraft and L.CanCraft()

    print(("[ark_craft][clic] --- %s ---"):format(tostring(poste)))
    print(("    CanCraft  : %s"):format(tostring(peut)))
    print(("    matched   : %s"):format(m and (tostring(m.id) .. " ('"
        .. tostring(ARK_CRAFT.NomAffichable and ARK_CRAFT.NomAffichable(m) or "?") .. "')")
        or "nil — aucune recette appariee"))
    print(("    assez     : %s"):format(m and tostring(m.assez) or "n/a"))
    print(("    crafting  : %s"):format(tostring(L and L.crafting)))

    if m and m.manque and #m.manque > 0 then
        local t = {}
        for _, x in ipairs(m.manque) do
            t[#t + 1] = string.format("%s x%d", tostring(x.res), tonumber(x.n) or 0)
        end
        print("    il manque : " .. table.concat(t, ", "))
    end

    if not peut then
        -- LA RAISON, en clair. C'est elle qu'on cherche.
        local pourquoi = (not m) and "aucune recette ne correspond a la pose"
            or (not m.assez) and "les ressources ne suffisent pas"
            or L.crafting and "une fabrication est deja en cours"
            or "raison inconnue"
        print("    AUCUN ENVOI : " .. pourquoi)
    end
end

--- Trace l'envoi reel du message de fabrication.
function ARK_CRAFT.DiagEnvoi(poste)
    if not DiagClicActif() then return end
    print(("[ark_craft][clic]     -> ARK_Craft_Fabriquer ENVOYE (%s)"):format(tostring(poste)))
end

--- Trace la reponse recue.
function ARK_CRAFT.DiagReponse(r)
    if not DiagClicActif() then return end
    print(("[ark_craft][clic]     <- reponse : etat=%s recette=%s texte=%s"):format(
        tostring(r and r.etat), tostring(r and r.recette), tostring(r and r.texte)))
end

