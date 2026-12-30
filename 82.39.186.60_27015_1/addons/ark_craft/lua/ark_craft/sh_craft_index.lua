-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/sh_craft_index.lua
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
--  ARK_CRAFT — L'INDEX RÉSEAU
--
--  Sur le fil, une ressource est un NUMÉRO, pas un nom.
--
--  Une grille d'atelier, ce sont neuf cases ; en chaînes de caractères, une
--  seule pose coûte deux cents octets, et l'écran en renvoie une à chaque
--  déplacement d'ingrédient. En numéros : sept bits par case. C'est aussi la
--  parade la plus simple aux chaînes fabriquées — un numéro hors bornes ne
--  désigne rien, il n'y a pas de « nom presque valide » à filtrer.
--
--  L'ORDRE EST ALPHABÉTIQUE, ET C'EST CE QUI LE REND SÛR. Les deux côtés le
--  reconstruisent tout seuls à partir de la même table, sans rien s'échanger :
--  aucune synchronisation à faire, donc aucune occasion de se désynchroniser.
--  Si un jour la liste des ressources change, elle change des deux côtés au
--  même instant, puisque c'est le même fichier.
-- ============================================================================

ARK_CRAFT = ARK_CRAFT or {}

--- Construit un index à partir d'une LISTE d'identifiants déjà choisie.
---
--- LE TRI EST ALPHABÉTIQUE ET C'EST CE QUI LE REND SÛR : les deux côtés le
--- refont seuls, à partir de la même table, sans rien s'échanger. Encore
--- faut-il qu'ils indexent la MÊME CHOSE — d'où la séparation ci-dessous entre
--- ce qu'on indexe et comment on l'indexe.
local function IndexerListe(noms, vers)
    table.sort(noms)

    local parNum, parId = {}, {}
    for i, id in ipairs(noms) do
        parNum[i]  = id
        parId[id]  = i
    end
    ARK_CRAFT[vers .. "_NUM"] = parNum
    ARK_CRAFT[vers .. "_ID"]  = parId
    return #noms
end

--- Les CLÉS d'un registre. C'est le cas des ressources : `R["fer"] = { … }`,
--- la clé EST l'identifiant.
local function Construire(source, vers)
    local noms = {}
    for id in pairs(source or {}) do noms[#noms + 1] = id end
    return IndexerListe(noms, vers)
end

--- Les VALEURS d'une table de traduction. C'est le cas des équipements :
--- `E["bague_t1"] = "ark_bague_t1"`.
---
--- POURQUOI LES VALEURS, ET PAS LES CLÉS. `ARK_CRAFT.EQUIP` n'est pas un
--- registre, c'est un DICTIONNAIRE : il traduit un nom d'artisanat vers
--- l'identifiant réel de l'objet sur le serveur. Tout le reste du code le lit
--- ainsi — `ARK_CRAFT.EQUIP[k] or k`, six fois dans les ponts d'interface et
--- une fois dans la couche réseau.
---
--- Les RECETTES, elles, ne nomment que la forme serveur : cent soixante-treize
--- `equip = "ark_…"` et soixante-dix-huit `depuis = "ark_…"`, et pas une seule
--- fois la forme d'artisanat. Indexer les clés donnait donc un index où aucune
--- référence de recette ne se retrouvait — et `NumDeEquip` rendait `nil` pour
--- absolument tout, en silence, depuis toujours.
---
--- LES DEUX ESPACES DE NOMS RESTENT. Rien n'est renommé, rien n'est migré : la
--- base garde la forme serveur dans `ark_inventory`, la forme d'artisanat dans
--- `ark_craft_connu`, et les deux tables de traduction ci-dessous font le pont.
local function ConstruireValeurs(source, vers)
    local noms, vus = {}, {}

    for cle, valeur in pairs(source or {}) do
        if type(valeur) ~= "string" or valeur == "" then
            ErrorNoHalt(string.format(
                "[ark_craft] traduction d'equipement invalide : %s -> %s\n",
                tostring(cle), tostring(valeur)))
        elseif vus[valeur] then
            -- DEUX CLÉS QUI DÉSIGNENT LE MÊME OBJET, c'est un index plus court
            -- que prévu et deux recettes qui se marchent dessus. On le dit fort
            -- plutôt que de le découvrir en jeu.
            ErrorNoHalt(string.format(
                "[ark_craft] COLLISION d'identifiant serveur : '%s' est " ..
                "designe par '%s' ET par '%s'\n", valeur, vus[valeur], cle))
        else
            vus[valeur] = cle
            noms[#noms + 1] = valeur
        end
    end

    return IndexerListe(noms, vers)
end

--- Le nombre de bits nécessaires pour écrire `n` valeurs, plus le zéro.
local function Bits(n)
    local b = 1
    while bit.lshift(1, b) - 1 < n do b = b + 1 end
    return b
end

--- Construit les deux index. Appelé une fois, au chargement, des deux côtés.
function ARK_CRAFT.ConstruireIndex()
    local nRes = Construire(ARK_CRAFT.RES, "IRES")

    -- Les équipements sont indexés par leur identifiant SERVEUR — la valeur de
    -- la table de traduction — parce que c'est CELUI-LÀ que les recettes
    -- nomment. Le commentaire d'avant affirmait l'inverse, et c'est cette
    -- croyance qui a rendu les soixante-dix-huit améliorations inatteignables.
    local nEq = ConstruireValeurs(ARK_CRAFT.EQUIP, "IEQ")

    ARK_CRAFT.BITS_RES = Bits(nRes)
    ARK_CRAFT.BITS_EQ  = Bits(nEq)

    -- Les quantités. Aucune recette ne demande plus de quelques unités par
    -- case ; on garde de la marge sans ouvrir la porte à des nombres absurdes.
    ARK_CRAFT.QTE_MAX  = 64
    ARK_CRAFT.BITS_QTE = Bits(ARK_CRAFT.QTE_MAX)

    return nRes, nEq
end

ARK_CRAFT.ConstruireIndex()

--- Le nom d'une ressource depuis son numéro, ou `nil`.
function ARK_CRAFT.ResDeNum(n)
    n = tonumber(n)
    if not n or n <= 0 then return nil end
    return ARK_CRAFT.IRES_NUM[n]
end

function ARK_CRAFT.NumDeRes(id)
    return ARK_CRAFT.IRES_ID[id]
end

function ARK_CRAFT.EquipDeNum(n)
    n = tonumber(n)
    if not n or n <= 0 then return nil end
    return ARK_CRAFT.IEQ_NUM[n]
end

function ARK_CRAFT.NumDeEquip(id)
    return ARK_CRAFT.IEQ_ID[id]
end

-- ── Les deux traductions, nommées et dans les deux sens ─────────────────────
--
--  Elles existaient de fait — `ARK_CRAFT.EQUIP[k] or k`, recopié à sept
--  endroits — mais jamais sous un nom. Un motif recopié sept fois est un motif
--  qu'on écrit de travers la huitième.

ARK_CRAFT.EQUIP_VERS_ARTISANAT = ARK_CRAFT.EQUIP_VERS_ARTISANAT or {}

--- Reconstruit le sens inverse : identifiant serveur → clé d'artisanat.
function ARK_CRAFT.ConstruireTraductions()
    local inverse = {}
    for cle, valeur in pairs(ARK_CRAFT.EQUIP or {}) do
        if type(valeur) == "string" and valeur ~= "" and not inverse[valeur] then
            inverse[valeur] = cle
        end
    end
    ARK_CRAFT.EQUIP_VERS_ARTISANAT = inverse
    return inverse
end

--- Clé d'artisanat → identifiant serveur. `nil` si la clé est inconnue.
function ARK_CRAFT.EquipVersServeur(cle)
    return (ARK_CRAFT.EQUIP or {})[cle]
end

--- Identifiant serveur → clé d'artisanat. `nil` si l'objet est inconnu.
function ARK_CRAFT.EquipVersArtisanat(idServeur)
    return ARK_CRAFT.EQUIP_VERS_ARTISANAT[idServeur]
end

-- Construite APRÈS sa définition, et non depuis `ConstruireIndex` : celui-ci
-- s'exécute plus haut dans le fichier, où cette fonction n'existe pas encore.
ARK_CRAFT.ConstruireTraductions()

-- ── Le refus, dit une fois ──────────────────────────────────────────────────

--- Le numéro réseau d'un équipement, ou `nil` AVEC un incident journalisé.
---
--- IL N'Y A PLUS DE VALEUR DE REPLI. Écrire zéro pour un identifiant qu'on n'a
--- pas su résoudre produisait une case vide chez le client, sans le moindre
--- signe côté serveur — c'est exactement ce qui a caché le défaut des
--- soixante-dix-huit améliorations pendant des mois.
---
--- `contexte` sert à savoir QUOI était en train d'être encodé : un identifiant
--- seul ne dit pas de quelle recette il vient.
function ARK_CRAFT.NumDeEquipStrict(id, contexte)
    local n = ARK_CRAFT.IEQ_ID[id]
    if n then return n end

    ErrorNoHalt(string.format(
        "[ark_craft] equipement INCONNU a l'encodage : '%s'%s — encodage " ..
        "interrompu, rien n'est envoye\n",
        tostring(id), contexte and (" (" .. tostring(contexte) .. ")") or ""))
    return nil
end

--- La même chose pour une ressource.
function ARK_CRAFT.NumDeResStrict(id, contexte)
    local n = ARK_CRAFT.IRES_ID[id]
    if n then return n end

    ErrorNoHalt(string.format(
        "[ark_craft] ressource INCONNUE a l'encodage : '%s'%s — encodage " ..
        "interrompu, rien n'est envoye\n",
        tostring(id), contexte and (" (" .. tostring(contexte) .. ")") or ""))
    return nil
end

--- Les recettes sont indexées pareil : le serveur ne renvoie jamais leur nom
--- tant qu'elles ne sont pas découvertes, et un numéro suffit à les désigner
--- dans un accusé de réception.
---
--- ON INDEXE LE CATALOGUE, PAS LE LIVRE DE RECETTES. Le catalogue est partagé,
--- le livre ne quitte jamais le serveur : indexer le second donnerait au client
--- une liste vide, donc une largeur en bits différente de celle du serveur, et
--- tout le protocole se décalerait d'un cran sans que rien ne le signale.
function ARK_CRAFT.ConstruireIndexRecettes()
    local ids = {}
    for id in pairs(ARK_CRAFT.CATALOGUE or {}) do ids[#ids + 1] = id end
    table.sort(ids)

    local parNum, parId = {}, {}
    for i, id in ipairs(ids) do parNum[i] = id; parId[id] = i end

    ARK_CRAFT.IREC_NUM = parNum
    ARK_CRAFT.IREC_ID  = parId
    ARK_CRAFT.BITS_REC = Bits(#ids)
    return #ids
end

ARK_CRAFT.ConstruireIndexRecettes()

function ARK_CRAFT.RecetteDeNum(n)
    n = tonumber(n)
    if not n or n <= 0 then return nil end
    return ARK_CRAFT.IREC_NUM[n]
end

function ARK_CRAFT.NumDeRecette(id)
    return ARK_CRAFT.IREC_ID[id]
end

-- ── LA LARGEUR DES QUANTITES ────────────────────────────────────────────────
--
--  ELLE EST DECLAREE ICI, UNE FOIS, parce que le serveur ecrit et le client lit
--  la meme case : deux nombres differents et tout le message se decale d'un
--  cran, sans erreur et sans rien dans la console.
--
--  32 bits et pas 16. Les 16 bits d'avant tenaient sur une promesse — le stock
--  etait plafonne a 400, la borne de 65 535 etait inatteignable. Le sac F4 n'a
--  plus de plafond : la promesse est tombee avec lui.
--
--  CHANGER CETTE VALEUR CHANGE LE PROTOCOLE. Client et serveur doivent
--  redemarrer ensemble ; un client d'une version et un serveur d'une autre ne
--  parlent plus de la meme chose.
--  NOM DISTINCT, ET C'EST VOLONTAIRE. `QTE_MAX`/`BITS_QTE` existent deja pour
--  les quantites d'une CASE de grille, bornees a 64 : aucune recette ne demande
--  davantage. Reutiliser ces noms pour le stock les aurait ecrases en silence,
--  et le protocole des cases se serait decale d'un cran sans un mot.
ARK_CRAFT.STOCK_MAX  = 4294967295
ARK_CRAFT.BITS_STOCK = 32

-- LE LOT : combien de fois la meme pose part d'un seul clic. Cent au plus, de
-- quoi vider un sac en un geste sans qu'une seule demande tienne le serveur.
ARK_CRAFT.LOT_MAX  = 100
ARK_CRAFT.BITS_LOT = 7

-- Les postes, pour n'envoyer que deux bits au lieu du mot.
ARK_CRAFT.POSTE_NUM = { "atelier", "forge", "alchimie" }
ARK_CRAFT.POSTE_ID  = { atelier = 1, forge = 2, alchimie = 3 }

-- Les états de compte-rendu, dans l'ordre où le serveur peut les rendre.
-- L'ordre est FIGE : c'est un numero qui voyage sur le fil. On ajoute a la
-- fin, on ne reordonne jamais — sinon un client d'une version et un serveur
-- d'une autre ne parlent plus de la meme chose.
ARK_CRAFT.ETAT_NUM = {
    "reussi", "rate", "inconnu", "manque", "manque_equip",
    "trop_lourd", "indisponible", "refuse",
    "sans_metier", "mauvais_metier",
    -- AJOUTE A LA FIN, comme la note ci-dessus l'exige. La recette est connue
    -- ou trouvee, mais le palier de maitrise n'est pas atteint.
    "verrouille",
}
ARK_CRAFT.ETAT_ID = {}
for i, e in ipairs(ARK_CRAFT.ETAT_NUM) do ARK_CRAFT.ETAT_ID[e] = i end

-- ============================================================================
--  LE NOM D'AFFICHAGE — UNE SEULE FONCTION POUR LES TROIS ECRANS
--
--  Trois registres décrivent les mêmes objets, chacun avec SON mot pour le
--  libellé, et aucun n'est faux dans son monde :
--
--      ARK_CRAFT.RES[id].label   -- les 74 ressources
--      ARK_CRAFT.CATALOGUE[id].nom -- les 155 recettes (fichier GENERE)
--      ArkItemConfig[id].name    -- les objets du sac F4
--
--  Les écrans, eux, lisaient `.name` partout. Sur une entrée du catalogue ça
--  vaut nil, et `"Forgé : " .. nil` arrête le rendu au milieu d'une frame :
--  c'est le crash de l'Atelier (ui/atelier:921) et le tooltip « nil » de la
--  Forge. Trois écrans, trois corrections, trois occasions d'en oublier une.
--
--  Donc : UN point de résolution, ici, dans le partagé. Il ne rend JAMAIS nil.
--  Un identifiant sans métadonnée rend « Objet inconnu » ET se signale — un
--  trou dans les données doit se voir dans la console, pas se maquiller en
--  libellé plausible.
-- ============================================================================

--- Ce qu'on affiche quand la donnée manque VRAIMENT.
ARK_CRAFT.NOM_MANQUANT = "Objet inconnu"

--- Ce qu'on affiche pour une recette que le joueur n'a pas découverte.
ARK_CRAFT.NOM_SECRET = "????"

-- On ne se plaint qu'une fois par identifiant : un tooltip est relu à chaque
-- frame, et un trou de données remplirait la console en quelques secondes.
local plaintes = {}

-- ── LA GENERATION ───────────────────────────────────────────────────────────
--
--  `ark_craft` se charge AVANT `ark_items` (ordre alphabétique) : au moment où
--  ce fichier est lu, `ArkItemConfig` n'existe pas encore. Un nom résolu à cet
--  instant peut donc valoir « Objet inconnu » alors que l'objet sera parfaitement
--  décrit une seconde plus tard.
--
--  `NomDe` recalcule à chaque appel, donc lui se corrige tout seul. Le danger
--  est AILLEURS : les ponts gardent les vues en cache pour ne pas allouer à
--  chaque frame, et une vue fabriquée trop tôt garderait ce repli pour toute la
--  session. Ce compteur leur donne de quoi savoir que la donnée a bougé.
ARK_CRAFT.GEN_NOMS = ARK_CRAFT.GEN_NOMS or 1

--- La génération courante. Un cache qui la voit changer doit se refaire.
function ARK_CRAFT.GenerationNoms()
    return ARK_CRAFT.GEN_NOMS
end

--- Le registre des noms a changé : tout cache dérivé est périmé.
---
--- On efface aussi les plaintes : un identifiant qui manquait avant l'arrivée
--- d'`ArkItemConfig` n'est plus la même information une fois le registre là.
--- S'il manque toujours, il doit se signaler de nouveau — une seule fois.
function ARK_CRAFT.InvaliderNoms()
    ARK_CRAFT.GEN_NOMS = ARK_CRAFT.GEN_NOMS + 1
    plaintes = {}
    return ARK_CRAFT.GEN_NOMS
end

--- Le nom d'affichage d'un identifiant, quel que soit son registre.
---
--- Ordre de consultation : ressources, puis catalogue, puis objets F4. Un
--- identifiant d'artisanat qui n'existe dans aucun des trois est une anomalie
--- de données, pas un cas normal.
---
--- @param id string
--- @return string nom      jamais nil, jamais vide
--- @return boolean trouve  false si on a rendu le repli
function ARK_CRAFT.NomDe(id)
    if not isstring(id) or id == "" then
        return ARK_CRAFT.NOM_MANQUANT, false
    end

    local r = ARK_CRAFT.RES and ARK_CRAFT.RES[id]
    if r and isstring(r.label) and r.label ~= "" then return r.label, true end

    local c = ARK_CRAFT.CATALOGUE and ARK_CRAFT.CATALOGUE[id]
    if c and isstring(c.nom) and c.nom ~= "" then return c.nom, true end

    -- Le sac F4, en dernier : l'identifiant peut y être sous sa forme serveur.
    local cfg = ArkItemConfig
    if istable(cfg) then
        local e = cfg[id] or (ARK_CRAFT.EquipVersServeur and cfg[ARK_CRAFT.EquipVersServeur(id)])
        if istable(e) and isstring(e.name) and e.name ~= "" then return e.name, true end
    end

    if not plaintes[id] then
        plaintes[id] = true
        ErrorNoHalt(string.format(
            "[ark_craft] metadonnee absente pour l'identifiant '%s' : aucun libelle dans RES, CATALOGUE ni ArkItemConfig. Affichage de repli.\n",
            tostring(id)))
    end
    return ARK_CRAFT.NOM_MANQUANT, false
end

--- Le nom d'une RECETTE, en tenant compte de ce que le joueur a découvert.
---
--- Une recette non découverte n'affiche pas « Objet inconnu » — elle n'est pas
--- cassée, elle est SECRETE. Les deux cas doivent rester distincts à l'écran,
--- sinon un trou de données passe pour du contenu à débloquer.
---
--- @param id string
--- @param connue boolean|nil  nil vaut « connue » (écrans qui ne filtrent pas)
--- @return string
function ARK_CRAFT.NomRecette(id, connue)
    if connue == false then return ARK_CRAFT.NOM_SECRET end
    return (ARK_CRAFT.NomDe(id))
end

--- Amélioration ou fabrication ?
---
--- LE CATALOGUE N'ECRIT QUE `amelioration` ET `fabrication`. Quatre endroits
--- des écrans testaient `mode == "upgrade"` — un mot qui n'existe nulle part
--- dans la donnée : le test était donc TOUJOURS faux, et une amélioration
--- s'annonçait « Fabrication » dans son propre tooltip. On passe par un
--- booléen : il n'y a plus de chaîne à mal orthographier.
function ARK_CRAFT.EstAmelioration(id)
    local c = ARK_CRAFT.CATALOGUE and ARK_CRAFT.CATALOGUE[id]
    return (c and c.mode == "amelioration") and true or false
end

--- Le titre d'un objet de recette, SUR LEQUEL ON PEUT TOUJOURS DESSINER.
---
--- `draw.SimpleText` applique `tostring` a ce qu'on lui donne : un titre absent
--- ne fait pas planter le rendu, il ECRIT « nil » a l'ecran. C'est ce qu'a vu
--- le joueur dans le panneau de droite de l'Atelier.
---
--- TROIS CAS, ET ON NE LES CONFOND PAS :
---
---   `inconnue`         -> « ???? ». La recette existe, le joueur ne l'a pas
---                         encore trouvee. Rien n'est casse.
---   metadonnee valide  -> le nom francais.
---   metadonnee absente -> « Objet inconnu », ET on se plaint une fois avec
---                         l'identifiant. C'est un TROU DE DONNEES : le
---                         maquiller en « ???? » le ferait passer pour du
---                         contenu a debloquer, et personne ne le corrigerait
---                         jamais.
---
--- On accepte les deux orthographes — `name` cote ecran, `nom` cote catalogue —
--- parce qu'un ecran ne doit pas avoir a savoir laquelle des deux il tient.
---
--- @param r table|nil
--- @return string  jamais nil, jamais vide
function ARK_CRAFT.NomAffichable(r)
    -- Le secret d'abord : c'est une reponse voulue, pas un repli.
    if istable(r) and r.inconnue then return ARK_CRAFT.NOM_SECRET end

    if istable(r) then
        if isstring(r.name) and r.name ~= "" then return r.name end
        if isstring(r.nom)  and r.nom  ~= "" then return r.nom  end
        -- Un identifiant suffit : `NomDe` cherche dans les trois registres et
        -- se plaint lui-meme, une seule fois, en nommant l'identifiant.
        if isstring(r.id) and r.id ~= "" then return (ARK_CRAFT.NomDe(r.id)) end
    end

    -- Ni nom, ni identifiant : on ne peut meme pas dire de QUOI il s'agit.
    -- On se plaint quand meme, une fois, avec ce qu'on a sous la main.
    local cle = "sans_identifiant:" .. type(r)
    if not plaintes[cle] then
        plaintes[cle] = true
        ErrorNoHalt(string.format(
            "[ark_craft] objet de recette sans nom NI identifiant (%s) : affichage de repli.\n",
            type(r)))
    end
    return ARK_CRAFT.NOM_MANQUANT
end

--- Le libellé du mode, pour un tooltip.
function ARK_CRAFT.LibelleMode(id)
    return ARK_CRAFT.EstAmelioration(id) and "Amélioration" or "Fabrication"
end

--- La vue d'une recette telle que les ECRANS la lisent.
---
--- C'est ici que `nom` devient `name`. Le catalogue est un fichier généré : on
--- ne touche pas à son schéma, on l'adapte au bord.
---
--- @param id string
--- @param connue boolean|nil
--- @return table|nil
function ARK_CRAFT.VueRecette(id, connue)
    local c = ARK_CRAFT.CATALOGUE and ARK_CRAFT.CATALOGUE[id]
    if not c then return nil end
    return {
        id       = id,
        name     = ARK_CRAFT.NomRecette(id, connue),
        nom      = c.nom,
        mode     = c.mode,
        upgrade  = ARK_CRAFT.EstAmelioration(id),
        palier   = c.palier,
        rarity   = c.rarete,
        rarete   = c.rarete,
        icone    = c.icone,
        iconSrc  = c.icone,
        poste    = c.poste,
        output   = c.output,
    }
end

--- Le texte d'un échec, selon CE QUI S'EST REELLEMENT PASSE.
---
--- Les trois écrans écrivaient « Échec de l'amélioration / Équipement intact »
--- en dur, y compris quand le joueur venait de rater du bois traité — un
--- matériau, qui n'a pas d'équipement à laisser intact. On ne parle d'un
--- équipement que lorsqu'il y en avait un.
---
--- @param upgrade boolean    c'était une amélioration
--- @param technique boolean  la livraison a échoué, rien n'a été consommé
--- @return string titre
--- @return string pied  peut être vide
function ARK_CRAFT.MessageEchec(upgrade, technique)
    if technique then
        return "Fabrication indisponible", "Aucune ressource perdue"
    end
    if upgrade then
        return "Échec de l’amélioration", "Équipement intact"
    end
    return "Échec de la fabrication", ""
end

