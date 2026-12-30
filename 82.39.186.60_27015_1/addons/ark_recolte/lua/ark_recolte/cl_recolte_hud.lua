-- oink.industries
-- lua source: addons/ark_recolte/lua/ark_recolte/cl_recolte_hud.lua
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
--  ARK_RECOLTE — CE QUE LE JOUEUR VOIT
--
--  Une pastille compacte sous le réticule. Elle dit ce qu'il y a là, ce qu'il
--  faut faire, et se remplit pendant qu'on maintient la touche. Jamais une
--  fenêtre : le joueur continue de bouger, de parler et de se battre.
--
--  BÂTIE SUR `ARK_UI`, comme le panneau d'administration et le bureau de
--  l'hôpital. Aucune couleur, aucune marge, aucun rayon décidé ici — sauf les
--  planchers de lisibilité, qui sont expliqués plus bas.
--
--  LE SERVEUR RESTE SEUL JUGE. Ce fichier n'envoie que ce qu'il envoyait déjà :
--  `ARK_Recolte_Debut` à l'appui, `ARK_Recolte_Fin` au relâchement. Il ne
--  calcule aucune récompense : la quantité, le nom et la durée viennent tous
--  de la réponse du serveur. Ce qu'il affiche en plus — la distance, les
--  charges, la famille du point — il le LIT dans des valeurs déjà réseautées.
--
--  TROIS CHOSES SONT GARDÉES DE LA VERSION PRÉCÉDENTE, et pour les mêmes
--  raisons de performance :
--
--  1. LA RECHERCHE DES POINTS. `ents.FindByClass` cinq fois par seconde, pas à
--     chaque image : un balayage par image, c'était une table de trois cents
--     éléments et trois cents racines carrées, cent quarante fois par seconde.
--
--  2. AUCUNE ALLOCATION AU DESSIN. Pas de `Color()`, pas de table, pas de
--     closure dans `HUDPaint` (OPTIMISATION.md §2). La charte fournit `UI.C` et
--     `UI.Mix`, qui écrivent dans des couleurs de travail.
--
--  3. LA TOUCHE EST LUE À LA SOURCE, pas dans la commande de mouvement : le
--     système d'étourdissement du serveur retire `IN_USE` de la commande, et
--     une récolte cesserait de fonctionner pour une raison sans rapport.
-- ============================================================================

if not CLIENT then return end

ARK_RECOLTE = ARK_RECOLTE or {}

-- `ark_recolte` se charge AVANT `ark_ui` (ordre alphabétique) : à froid, la
-- globale n'existe pas encore ici. On ne la capture donc qu'au premier dessin,
-- bien après le chargement complet.
local UI, S

local function Charte()
    if not UI then
        UI = ARK_UI
        S  = UI and UI.S
    end
    return UI
end

-- ── LES POLICES, AVEC UN PLANCHER ───────────────────────────────────────────
--
--  Toutes les polices de la charte suivent `ScrH() / 1080`. C'est ce qu'on veut
--  pour un écran qu'on lit posément — mais ce HUD se lit EN MARCHANT, du coin
--  de l'œil, et en 1280×720 le nom tombait à 12,7 pixels, l'instruction à 8,7.
--
--  ON NE FIGE PAS LES TAILLES POUR AUTANT : elles suivent l'échelle au-dessus
--  du plancher. Une police figée serait minuscule sur un écran 4K — en 2160p le
--  nom fait trente-huit pixels.
--
--  LES NOMS SONT VÉRIFIÉS LIBRES (CLAUDE.md §26 : l'espace de noms des polices
--  est GLOBAL au serveur, et le dernier chargé gagne en silence).
--      grep -rn 'CreateFont("ArkRecolte' addons/   →   rien
--
--  `taille de rendu = max(plancher, base × ScrH/1080)`
local POLICES = {
    -- nom              base  plancher  famille              graisse
    { "ArkRecolte_Nom",   19,   14, "Chinese Rocks Rg", 500 },
    { "ArkRecolte_Info",  13,   12, "Poppins",          500 },
    { "ArkRecolte_Chif",  13,   12, "Chakra Petch",     700 },
    { "ArkRecolte_Gain",  20,   12, "Chinese Rocks Rg", 500 },
    { "ArkRecolte_Refus", 16,   12, "Chinese Rocks Rg", 500 },
}

--- Les tailles de rendu réelles, en pixels. Le banc les relit.
ARK_RECOLTE.TaillesHUD = {}

local function ConstruirePolices()
    local ech = ScrH() / 1080
    for _, d in ipairs(POLICES) do
        local px = math.max(d[3], math.floor(d[2] * ech))
        ARK_RECOLTE.TaillesHUD[d[1]] = px
        surface.CreateFont(d[1], {
            font = d[4], size = px, weight = d[5],
            antialias = true, extended = true,
        })
    end
end
ConstruirePolices()
hook.Add("OnScreenSizeChanged", "ARK_Recolte_Polices", ConstruirePolices)

-- ── LES ICÔNES, RÉSOLUES UNE FOIS ───────────────────────────────────────────
--
--  `gis.icone` porte le chemin COMPLET du matériau — c'est ainsi que les écrans
--  d'artisanat le lisent (`drawMat(info.iconSrc)`). On ne préfixe rien.
--
--  `false` mémorise « cherché, introuvable » : sans ça, une icône manquante
--  serait re-résolue à chaque image, ce qui est exactement le coût qu'on
--  cherche à éviter.
local matCache = {}

-- ── LES FICHES, RÉSOLUES UNE FOIS ELLES AUSSI ───────────────────────────────
--
--  `ARK_RECOLTE.Gisement` REND UNE TABLE NEUVE À CHAQUE APPEL, et son propre
--  commentaire le dit : « elle est lue au démarrage d'une récolte, PAS PAR
--  IMAGE ». L'appeler dans `HUDPaint`, ce serait une table jetée par image,
--  cent quarante fois par seconde — exactement ce que ce fichier a déjà été
--  réécrit pour éviter.
--
--  On garde donc la fiche par ressource. Elles ne changent jamais en cours de
--  partie : la configuration est figée au chargement.
local ficheCache = {}

local function Fiche(res)
    if not res or res == "" then return nil end
    local f = ficheCache[res]
    if f == nil then
        f = ARK_RECOLTE.Gisement(res) or false
        ficheCache[res] = f
    end
    return f or nil
end

local function Icone(chemin)
    if not chemin or chemin == "" then return nil end
    local m = matCache[chemin]
    if m == nil then
        m = Material(chemin, "smooth mips noclamp")
        if m:IsError() then m = false end
        matCache[chemin] = m
    end
    return m or nil
end

-- ── L'ÉTAT ──────────────────────────────────────────────────────────────────

local proches   = {}      -- les points à portée d'affichage
local prochain  = 0       -- quand rafraîchir la liste
local vise      = nil     -- le point regardé
local viseLoin  = false   -- vu, mais hors de la portée du serveur
local session   = nil     -- { node, debut, duree }
--- Le dernier point travaille, retenu au-dela de la session : plusieurs gains
--- d'une meme recolte arrivent en plusieurs messages.
local dernierPoint
local messages  = {}      -- les « +2 Fer » qui montent et s'effacent

local INTERVALLE = 0.2    -- cinq fois par seconde
local DUREE_MSG  = 2.6

--- Rafraîchit la liste des points proches.
---
--- C'est le motif « ensemble actif » du projet : un sondage à basse fréquence
--- plutôt qu'un balayage par image.
--- LE BALAYAGE PORTE JUSQU'À L'ÉTIQUETTE, PAS JUSQU'À L'INVITE.
---
--- C'est cette liste que la couche d'étiquettes parcourt : bornée à `Invite`,
--- élargir la portée d'affichage n'aurait rien changé — les gisements plus
--- loin n'y entraient tout simplement pas. La visée et le badge « E », eux,
--- gardent leurs propres bornes plus bas.
---
--- Cinq fois par seconde et un `DistToSqr` par gisement de la carte : le coût
--- suit le nombre de points, pas la portée. Passer de 240 à 900 ne change pas
--- le nombre de comparaisons, seulement combien en ressortent.
local function Rafraichir(ply)
    proches = {}
    local pos = ply:GetPos()
    local d2 = ARK_RECOLTE.Etiquette * ARK_RECOLTE.Etiquette

    -- LA BASE ET SES DERIVEES. Chercher la seule classe `ent_ark_node`
    -- laissait dehors tous les points poses depuis le menu Q : ils
    -- s'affichaient dans le monde mais n'entraient dans aucune liste, donc
    -- pas d'etiquette, pas de visee, pas de touche E.
    for _, e in ipairs(ARK_RECOLTE.TousLesNoeuds()) do
        -- UN POINT ÉPUISÉ EST INVISIBLE (`SetNoDraw` côté serveur) : l'annoncer
        -- serait montrer une étiquette sur du vide. C'est pour ça que l'état
        -- « épuisé » passe par le motif d'arrêt du serveur, et pas par ici.
        if IsValid(e) and not e:GetEpuise()
            and e:GetPos():DistToSqr(pos) <= d2 then
            proches[#proches + 1] = e
        end
    end
end

--- Lequel de ces points le joueur regarde-t-il ?
--- ON NE VISE QUE CE QU'ON POURRAIT ATTEINDRE.
---
--- `proches` porte maintenant jusqu'à la portée d'ÉTIQUETTE, bien au-delà de
--- ce que le serveur accepte. Sans la borne ci-dessous, le badge « E » irait
--- se poser sur un gisement à l'autre bout de la clairière dès qu'on le
--- regarde, et la touche ne répondrait pas.
local function Viser(ply)
    local yeux = ply:EyePos()
    local avant = ply:EyeAngles():Forward()
    local meilleur, meilleurDot = nil, ARK_RECOLTE.Visee
    local dMax = ARK_RECOLTE.Invite

    for _, e in ipairs(proches) do
        if IsValid(e) and not e:GetEpuise() then
            local v = e:LocalToWorld(e:OBBCenter()) - yeux
            local l = v:Length()
            if l > 1 and l <= dMax then
                -- Une division plutôt qu'une normalisation : `Normalize` modifie
                -- le vecteur sur place, et on a déjà la longueur.
                local dot = (v.x * avant.x + v.y * avant.y + v.z * avant.z) / l
                if dot > meilleurDot then meilleur, meilleurDot = e, dot end
            end
        end
    end
    return meilleur
end

hook.Add("Think", "ARK_Recolte_Viser", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then
        -- Mort ou pas encore en jeu : plus rien à viser. La récolte en cours,
        -- elle, est fermée par le serveur — c'est lui qui décide.
        vise, viseLoin = nil, false
        return
    end

    local now = CurTime()
    if now >= prochain then
        prochain = now + INTERVALLE
        Rafraichir(ply)
    end

    vise = (#proches > 0) and Viser(ply) or nil

    -- ── LA DISTANCE, LUE ET PAS DÉCIDÉE ────────────────────────────────────
    --
    --  `Portee` (150) est la limite que le SERVEUR applique ; `Invite` (240)
    --  celle au-delà de laquelle on n'affiche plus rien. Entre les deux, le
    --  joueur voyait « Maintiens E » et se faisait refuser sans savoir
    --  pourquoi. On le lui dit avant — mais c'est toujours le serveur qui
    --  refuse, et il refuserait de la même façon si ce test disparaissait.
    viseLoin = false
    if IsValid(vise) then
        local p = ARK_RECOLTE.Portee
        viseLoin = ply:GetPos():DistToSqr(vise:GetPos()) > p * p
    end
end)

-- ── CE QUI S'AFFICHE AU-DESSUS DU GISEMENT ─────────────────────────────────
--
--  UNE CARTE, PAS QUATRE LIGNES DE TEXTE. Le detail est en tete de la couche
--  de rendu, plus bas. Ce qui compte ici : `vise` est ce que la touche
--  prendrait vraiment, et c'est donc `vise` qui porte le badge. Le serveur
--  resout de son cote par la meme regle — sans ca, le « E » se poserait sur un
--  gisement et un autre partirait dans le sac, la lecon deja ecrite dans
--  `ark_img_cl.lua`.

--- LE PLAFOND D'ANCRAGE, en unites au-dessus du pied du modele.
---
--- L'etiquette suit le sommet de la boite tant qu'il reste sous ce plafond.
--- Rocher trente, plantes dix-huit, restes vingt-deux : rien ne bouge. L'arbre
--- a seve fait cent cinquante, et son etiquette partait dans les feuillages,
--- loin du tronc qu'on vise. Arrete par Slayn le 31 aout 2026.
local ANCRE_MAX = 60

--- L'ACCENT, PAR PROVENANCE DE LA MATIERE.
---
--- LES DEUX VIENNENT DE LA CHARTE, PAS DE L'OEIL.
---
--- `UI.GOLD` et `UI.VIOLET` de `ark_ui`, recopies ici parce que la charte
--- n'est pas chargee quand ce fichier est lu (§26 de CLAUDE.md : `ARK_UI` est
--- nil a la racine des addons qui la precedent dans l'alphabet).
---
--- LE VIOLET AVAIT ETE APPROCHE A L'OEIL depuis un apercu — (174,135,224) au
--- lieu de (150,120,235). La pastille du HUD plat, elle, lit `UI.VIOLET`
--- directement : les deux affichaient donc DEUX violets differents cote a
--- cote, sur le meme point.
local COL_GISEMENT = Color(232, 168, 72)   -- UI.GOLD
local COL_RESTE    = Color(150, 120, 235)  -- UI.VIOLET

--- L'inscription, en DOUBLE FILET — le motif de tout le dépôt.
---
--- `InitPostEntity` ne part QU'UNE FOIS, à l'entrée en jeu. Ce fichier, lui,
--- peut arriver après : téléchargé avec le reste des fichiers client, ou
--- rechargé à chaud pendant une session. Le hook seul ne se déclenche alors
--- jamais, l'étiquette n'existe pas, et le HUD central prend le relais — c'est
--- exactement ce qui s'est passé.
---
--- On tente les deux : le hook pour l'entrée en jeu normale, et l'appel
--- immédiat si la bibliothèque est déjà là. `Register` REMPLACE une couche de
--- même nom, donc le double appel est sans danger.
-- ════════════════════════════════════════════════════════════════════════════
--  LA CARTE 3D2D, AU-DESSUS DU POINT
-- ════════════════════════════════════════════════════════════════════════════
--
--  ELLE REMPLACE L'ETIQUETTE `ARK_LABEL3D`, ET C'EST VOULU.
--
--  La couche partagee posait quatre lignes de texte blanc empilees dans le
--  vide : a la portee de recolte et en 1280x720, le nom tombait a 7,7 pixels.
--  Sur du sable clair il disparaissait. Ce n'etait pas une question de police
--  mais de forme — du texte nu n'a pas de fond pour le tenir.
--
--  On dessine donc UNE carte : un bloc sombre qui porte tout, aux valeurs de
--  la charte. Elle vit dans notre propre passe translucide, pas dans la
--  bibliotheque : son fond change a chaque image pendant une recolte, ce qui
--  jetterait le cache de mesure de `ARK_LABEL3D` soixante fois par seconde.
--
--  CE QU'ON PERD, ET IL FAUT LE SAVOIR : l'arbitrage du badge « E » entre
--  couches. La bibliotheque garantissait un seul « E » a l'ecran quand un
--  coffre et un gisement se touchent. Notre `vise` ne connait que les points
--  de recolte. A surveiller si les deux se croisent souvent.

--- L'ECHELLE DE LA CARTE, ETABLIE PAR LE CALCUL — ET ELLE SUIT LA DISTANCE.
---
--- UNE ECHELLE FIXE DEVIENT ENORME DE PRES. Le 3D2D projette : a taille de
--- monde constante, la carte double d'apparence quand on divise la distance
--- par deux. A cinquante unites elle mangeait 39 % de l'ecran.
---
--- On la fait donc grandir AVEC la distance (`d / DIST_REF`, sans plancher a
--- 1) : la largeur apparente devient alors rigoureusement constante, quelle
--- que soit la distance. Cinquante, cent ou cent-cinquante donnent la meme
--- carte a l'ecran.
---
--- SA VALEUR SORT DE DEUX CONTRAINTES QUI SE TIRENT DESSUS :
---
---   • le nom doit tenir 12 px en 1280x720 — donc l'echelle doit MONTER ;
---   • la carte doit peser 65 a 70 % du panneau plat — donc elle doit BAISSER.
---
--- Le panneau plat occupe 272/1920 = 14,17 % de la largeur, a toute
--- definition. A 0,180 :
---
---     nom en 720p ............................. 12,2 px
---     carte etroite (186) ..... 9,30 % soit 65,6 % du panneau plat
---     carte large   (198) .... 10,05 % soit 69,8 % du panneau plat
---
--- Les deux bouts tiennent dans la fourchette. C'est ce qui fixe aussi le
--- plafond de largeur : au-dela de 198 on sortirait des 70 %.
local ECH_CARTE = 0.180
local DIST_REF  = 180
local ECH_MIN   = 0.2
local ECH_MAX   = 4.0

--- LES BORNES D'ANCRAGE. Deux, pas une.
---
--- Le plancher empeche une plante de dix-huit unites de coller au sol ; le
--- plafond garde l'arbre a hauteur de tronc, la ou le regard le vise, au lieu
--- de l'envoyer dans les feuillages a cent cinquante.
local ANCRE_MIN = 35
local ANCRE_MAX = 90

--- LA CARTE — LES VALEURS DE LA CHARTE, SANS DIVERGENCE.
---
--- Rayon 10, barre d'accent 3, icone 24 : ce sont celles que Slayn a validees
--- sur l'apercu, et ce sont celles de `ark_ui`. Une version precedente les
--- avait gonflees a 14, 4 et 33 pour compenser une police de nom plus grande —
--- c'etait resoudre un probleme d'echelle en deformant la charte.
---
--- LA LARGEUR RESPIRE ENTRE DEUX BORNES. Un nom court ne merite pas une carte
--- vide ; un nom long ne doit pas la faire deborder des 70 % du panneau plat.
--- Au-dela, le nom est coupe plutot que la carte elargie.
local C_MIN, C_MAX = 186, 198

local C_H        = 40
--- HUIT, PAS DIX. Le medical arrondit ses panneaux a 4, 6 et 8 ; dix
--- appartenait a la charte generique.
local C_RAYON    = 8
local C_MARGE    = 8
local C_ACCENT   = 3
local C_ICONE    = 24
local C_ECART    = 6
local C_BADGE    = 20
local GAIN_VIE   = 2.2

--- Le chrome de la carte : tout sauf le nom.
---
--- `C_ACCENT` N'Y EST PLUS. Le filet est passe en haut, a l'horizontale : il
--- mange trois unites de HAUTEUR, plus rien en largeur. Les trois unites
--- rendues au texte suffisent a sauver un nom du couperet.
local C_CHROME = C_MARGE + C_ICONE + C_ECART
               + C_ECART + C_BADGE + C_MARGE

--- LA CARTE NE S'ELARGIT PAS POUR UN NOM LONG — ELLE LE COUPE PROPREMENT.
---
--- Sept des vingt-deux libelles depassent la place disponible : « Fleur de
--- celerite », « Herbe medicinale », « Eclat nocturne »… Les laisser elargir
--- la carte la ferait sortir des 70 % du panneau plat, la borne posee par
--- Slayn. On coupe donc, mais JAMAIS au milieu d'une lettre : on retire des
--- caracteres entiers jusqu'a ce que le nom ET son ellipse tiennent.
---
--- UTF-8 : on retire des CARACTERES, pas des octets. Tronquer « célérité »
--- par octets couperait un accent en deux et afficherait un losange noir.
local ELLIPSE = "…"

--- Le rang du dernier octet du n-ieme caractere.
local function FinCaractere(txt, n)
    local i, vus = 0, 0
    while i < #txt do
        i = i + 1
        local o = txt:byte(i)
        -- Les octets de continuation valent 0x80-0xBF : ils ne comptent pas.
        if o < 128 or o >= 192 then
            vus = vus + 1
            if vus > n then return i - 1 end
        end
    end
    return #txt
end

--- Le nom tel qu'il sera dessine, et la largeur de la carte qui le porte.
--- Memoise par libelle : les noms ne changent pas, et mesurer du texte a
--- chaque image pour chaque point serait absurde.
---
--- UNE SEULE LARGEUR DE CARTE, LE PLAFOND COMMUN. La ligne du bas ne la pousse
--- jamais : elle est choisie assez courte pour tenir sous le badge « E ». Un
--- second plafond a existe ici le temps d'un libelle trop long ; il est parti
--- avec lui, et il ne doit pas revenir — c'est un libelle qu'on raccourcit,
--- pas une carte qu'on elargit.
local cartes = {}
local function MiseEnPage(label)
    local m = cartes[label]
    if m then return m.nom, m.large end

    surface.SetFont("ArkRecolte_Nom")
    local dispo = C_MAX - C_CHROME
    local nom   = label
    local tw    = surface.GetTextSize(nom)

    if tw > dispo then
        local n = 0
        for _ in label:gmatch("[^\128-\191]") do n = n + 1 end

        -- ON MESURE LE TEXTE QU'ON DESSINERA, ELLIPSE COMPRISE.
        --
        -- La version d'avant validait `largeur(nom) + largeur(ellipse)` puis
        -- dessinait `nom .. ellipse` : deux mesures differentes. Additionner
        -- deux largeurs arrondies perd jusqu'a une unite, et le crenage entre
        -- la derniere lettre et les points en ajoute autant. Le nom passait le
        -- controle et debordait quand meme — d'un cheveu, mais il debordait.
        --
        -- On retire un caractere a la fois : c'est court, et c'est fait UNE
        -- fois par libelle dans toute la partie.
        while n > 1 do
            n = n - 1
            nom = label:sub(1, FinCaractere(label, n)) .. ELLIPSE
            tw  = surface.GetTextSize(nom)
            if tw <= dispo then break end
        end
    end

    local large = math.Clamp(C_CHROME + tw, C_MIN, C_MAX)
    cartes[label] = { nom = nom, large = large }
    return nom, large
end

-- Tout ce que le rendu touche est alloue UNE fois (OPTIMISATION.md §2).
local kPos   = Vector(0, 0, 0)
local kAng   = Angle(0, 0, 90)
-- ── LA PALETTE DU MEDICAL, TRANSVASEE ─────────────────────────────────────
--
--  Elle vient de `ark_medical/cl_medical_ui.lua`, ou elle habille le dossier
--  patient et le suivi au lit. Ce n'est pas la charte generique : elle est
--  plus noire, plus froide, et sa bordure n'est jamais grise.
--
--     COL_PANEL    10, 22, 33     le fond d'un moniteur, pas d'une fenetre
--     COL_EDGE     34, 78, 86     LA BORDURE PREND LA COULEUR DE L'ACCENT
--     COL_TEXT    226, 238, 240   un blanc verdi, pas bleute
--     COL_TEXT_DIM 132, 158, 166  idem pour la ligne du bas
--
--  L'ACCENT RESTE CELUI DE LA RECOLTE. Or pour un gisement, violet pour un
--  reste : c'est la seule chose qui dit la famille du point, et le cyan
--  medical l'effacerait. C'est le TRAITEMENT qu'on emprunte, pas la teinte.
local kFond  = Color(10, 22, 33, 238)      -- ARK_MEDICAL COL_PANEL
local kRail  = Color(5, 12, 19, 215)       -- ARK_MEDICAL COL_BG
local kOmbre = Color(0, 0, 0, 160)
local kAcc   = Color(255, 255, 255, 255)
local kTexte = Color(226, 238, 240, 255)   -- ARK_MEDICAL COL_TEXT
local kMuted = Color(132, 158, 166, 255)   -- ARK_MEDICAL COL_TEXT_DIM
local kBadge = Color(5, 12, 19, 232)

--- LA BORDURE, TEINTEE PAR L'ACCENT.
---
--- `COL_EDGE` (34, 78, 86) est `COL_ACCENT` (62, 205, 210) fondu a un tiers
--- dans `COL_PANEL` (10, 22, 33). On applique la meme recette a l'or et au
--- violet : la carte d'un filon a un liseré doré sourd, celle d'un reste un
--- liseré violet. Une bordure grise a cote d'un accent colore, c'est
--- exactement ce que le medical a cesse de faire.
local kBord = Color(34, 78, 86, 255)
local function Bordure(accent)
    kBord.r = accent.r * 0.33 + 10 * 0.67
    kBord.g = accent.g * 0.33 + 22 * 0.67
    kBord.b = accent.b * 0.33 + 33 * 0.67
    return kBord
end

-- ── L'ARBITRAGE DU BADGE « E » ────────────────────────────────────────────
--
--  UN SEUL « E » A L'ECRAN, MEME QUAND UN COFFRE TOUCHE UN GISEMENT.
--
--  C'est la garantie que `ARK_LABEL3D` apportait et qu'on perdait en dessinant
--  notre badge nous-memes. On ne la reconstruit pas : on REJOUE SA REGLE, lue
--  dans `cl_ark_label3d.lua` — parmi les candidats qui reclament la touche, la
--  priorite la plus BASSE gagne ; a egalite, le mieux vise l'emporte.
--
--  On lit `ARK_LABEL3D._couches`, la table publique des couches inscrites, et
--  on interroge chacune. AUCUNE LIGNE D'ark_core N'EST TOUCHEE : on se contente
--  de poser aux autres couches la question qu'elles savent deja repondre.
--
--  Notre priorite reste 160 — la meme qu'avant, sous la caisse medicale (150)
--  et au-dessus des objets au sol (200).
local PRIO_CARTE = 160

-- Le regard, releve UNE fois par image et garde en nombres : `EyeAngles()` et
-- `:Forward()` allouent chacun, et on interroge plusieurs couches.
local fwX, fwY, fwZ = 0, 0, 0
local eyX, eyY, eyZ = 0, 0, 0

--- Le cosinus entre le regard et un point — la MEME formule que la
--- bibliotheque, au signe pres des composantes.
local function Vise(x, y, z, d)
    if d <= 0 then return 1 end
    return ((x - eyX) * fwX + (y - eyY) * fwY + (z - eyZ) * fwZ) / d
end

--- Une AUTRE couche revendique-t-elle la touche mieux que nous ?
-- 19/12/2026 : un seul rappel pour toutes les couches, au lieu d'une fermeture neuve par couche et par image (17 couches
-- et plus). L'etat de l'arbitrage passe par les trois locales ci-dessous, posees avant chaque collecte : chaque
-- collecteur appelle le rappel pendant son propre appel, jamais apres (contrat de ARK_LABEL3D, dont le rendu en depend
-- deja depuis le 18/12, cl_ark_label3d.lua).
local badgePris, badgePrio, badgeDot = false, 100, 0
local function RecevoirBadge(pos, d, o)
    if badgePris or not o or not o.touche or not pos then return end
    if badgePrio < PRIO_CARTE then
        badgePris = true
    elseif badgePrio == PRIO_CARTE
       and Vise(pos.x, pos.y, pos.z, d or 0) > badgeDot then
        badgePris = true
    end
end

local function BadgePris(notreDot)
    local L = ARK_LABEL3D and ARK_LABEL3D._couches
    if not L then return false end

    local lp = LocalPlayer()
    badgePris, badgeDot = false, notreDot

    for i = 1, #L do
        local c = L[i]
        -- Notre propre couche n'est plus inscrite, mais on se garde du cas ou
        -- elle le redeviendrait : on ne se dispute pas la touche avec soi-meme.
        if not badgePris and c.id ~= "recolte" and isfunction(c.collecte) then
            badgePrio = c.prio
            c.collecte(RecevoirBadge, lp)
        end
    end
    return badgePris
end

--- Les gains qui montent sous la carte.
local gains3d = {}

function ARK_RECOLTE.Gain3D(node, texte, accent)
    if not IsValid(node) then return end
    gains3d[#gains3d + 1] = { node = node, texte = texte, ne = CurTime(), accent = accent }
end

--- Le point d'ancrage : le sommet du modele, borne des deux cotes.
local function Ancre(e)
    local p = e:GetPos()
    local h = e:OBBMaxs().z
    if h < ANCRE_MIN then h = ANCRE_MIN elseif h > ANCRE_MAX then h = ANCRE_MAX end
    kPos:SetUnpacked(p.x, p.y, p.z + h)
    return kPos
end

local function Echelle(d)
    return ECH_CARTE * math.Clamp(d / DIST_REF, ECH_MIN, ECH_MAX)
end

--- Une carte DERRIERE l'oeil ne se dessine pas. Elle est posee dans le plan
--- face au regard (kAng vient de EyeAngles) : tous ses points, ombre et gains
--- compris, sont a la meme profondeur que son ancre. Ancre derriere le plan de
--- l'oeil = carte entierement hors champ, l'image ne change pas.
local function Derriere(p)
    return (p.x - eyX) * fwX + (p.y - eyY) * fwY + (p.z - eyZ) * fwZ < 0
end

--- Dessine la carte dans le repere 3D2D deja ouvert.
---
--- @param prog number|nil  avancement 0..1 ; nil hors recolte
--- @param badge boolean     le badge est-il VISIBLE (sa place est toujours prise)
local function Carte(gis, charges, accent, prog, badge, ligne)
    local nom, C_L = MiseEnPage(gis.label)
    local x, y = -C_L * 0.5, -C_H

    -- L'ombre, puis le fond, puis la bordure : l'ordre de `UI.Shadow`.
    draw.RoundedBox(C_RAYON, x + 2, y + 5, C_L, C_H, kOmbre)
    draw.RoundedBox(C_RAYON, x, y, C_L, C_H, kFond)

    -- LA PROGRESSION EST LE FOND, PAS UNE BARRE POSEE DESSUS. Le rail
    -- assombrit toute la carte, la teinte la remplit de gauche a droite.
    if prog then
        draw.RoundedBox(C_RAYON, x, y, C_L, C_H, kRail)
        kAcc.r, kAcc.g, kAcc.b, kAcc.a = accent.r, accent.g, accent.b, 78
        draw.RoundedBox(0, x, y + C_ACCENT, C_L * prog, C_H - C_ACCENT, kAcc)
    end

    draw.RoundedBoxEx(C_RAYON, x, y, C_L, C_H, Bordure(accent),
        true, true, true, true)

    -- LE FILET D'ACCENT, EN HAUT, SUR TOUTE LA LARGEUR.
    --
    -- C'est le geste le plus reconnaissable du medical : le suivi patient, le
    -- dossier et les panneaux de detail portent tous ce trait horizontal. Il
    -- remplace la barre verticale de gauche, qui venait de la charte
    -- generique — et il souligne la carte au lieu de la refermer sur un cote.
    kAcc.r, kAcc.g, kAcc.b, kAcc.a = accent.r, accent.g, accent.b, 255
    draw.RoundedBoxEx(C_RAYON, x, y, C_L, C_ACCENT, kAcc, true, true, false, false)

    -- L'icone de la ressource, ou un carre sourd si elle manque. Elle est
    -- centree SOUS le filet, pas dans la carte entiere.
    local ix, iy = x + C_MARGE, y + C_ACCENT + (C_H - C_ACCENT - C_ICONE) * 0.5
    local mat = Icone(gis.icone)
    if mat then
        surface.SetMaterial(mat)
        surface.SetDrawColor(255, 255, 255, 245)
        surface.DrawTexturedRect(ix, iy, C_ICONE, C_ICONE)
    else
        draw.RoundedBox(4, ix, iy, C_ICONE, C_ICONE, kRail)
    end

    -- Le nom et sa ligne, dans la bande sous le filet.
    local cy = y + C_ACCENT + (C_H - C_ACCENT) * 0.5
    local tx = ix + C_ICONE + C_ECART
    draw.SimpleText(nom, "ArkRecolte_Nom", tx, cy - 3,
        kTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(ligne, "ArkRecolte_Info", tx, cy + 2,
        kMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    -- LE BADGE GARDE SA PLACE MEME INVISIBLE. Le retirer pendant la recolte
    -- ferait respirer la carte a chaque coup de pioche ; c'est sa LARGEUR qui
    -- doit rester constante, pas son contenu.
    if badge then
        local bx = x + C_L - C_MARGE - C_BADGE
        local by = y + C_ACCENT + (C_H - C_ACCENT - C_BADGE) * 0.5
        draw.RoundedBox(4, bx, by, C_BADGE, C_BADGE, kBadge)
        kAcc.a = 160
        draw.RoundedBoxEx(4, bx, by, C_BADGE, C_BADGE, kAcc, true, true, true, true)
        kAcc.a = 255
        draw.SimpleText("E", "ArkRecolte_Nom", bx + C_BADGE * 0.5, by + C_BADGE * 0.5 + 1,
            kAcc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

hook.Add("PostDrawTranslucentRenderables", "ARK_Recolte_Carte3D", function(_, bSky)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    if bSky then return end
    if #proches == 0 and #gains3d == 0 then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local now  = CurTime()
    local yeux = EyePos()

    local ea = EyeAngles()
    kAng:Set(ea)
    -- Le regard : kAng vaut encore ea ici, son Forward est celui du regard (un Vector de moins par image, 19/12/2026).
    -- Ses composantes sont lues AVANT la rotation, qui recoit ce meme vecteur comme axe.
    local fw = kAng:Forward()
    -- Le regard, en nombres : l'arbitrage du badge s'en sert pour chaque couche.
    fwX, fwY, fwZ = fw.x, fw.y, fw.z
    kAng:RotateAroundAxis(fw, 90)
    kAng:RotateAroundAxis(kAng:Right(), 90)

    eyX, eyY, eyZ = yeux.x, yeux.y, yeux.z

    local sess = session

    for i = 1, #proches do
        local e = proches[i]
        if IsValid(e) and not e:GetEpuise() then
            local gis = Fiche(e:GetRessource())
            if gis then
                local pos = Ancre(e)
                local d   = pos:Distance(yeux)

                if d <= ARK_RECOLTE.Etiquette and not Derriere(pos) then
                    local accent = (gis.source == "reste_animal")
                                   and COL_RESTE or COL_GISEMENT

                    -- Ce que la ligne raconte, dans l'ordre de priorite.
                    local prog, ligne, badge
                    if sess and sess.node == e and (sess.duree or 0) > 0 then
                        local reste = sess.debut + sess.duree - now
                        if reste < 0 then reste = 0 end
                        prog  = math.Clamp(1 - (reste / sess.duree), 0, 1)
                        ligne = string.format("Récolte…  %.1f s", reste)
                        -- LE BADGE DISPARAIT PENDANT L'EFFORT, sa place reste.
                        badge = false
                    elseif e == vise and viseLoin then
                        ligne = "Approche-toi"
                        badge = false
                    else
                        -- UNE SOURCE NE COMPTE PAS SES SEAUX. Afficher
                        -- « 4 charges » sur un puits qui n'en perd jamais
                        -- serait un chiffre faux et immobile ; le joueur
                        -- attendrait qu'il descende.
                        --
                        -- COURT PAR NECESSITE. La ligne doit passer sous le
                        -- badge « E » a la largeur commune : deux mots tiennent,
                        -- « Source inepuisable » demandait vingt-cinq unites de
                        -- plus que la carte n'en offre.
                        if gis.inepuisable then
                            ligne = "Eau illimitée"
                        else
                            local n = e:GetCharges()
                            ligne = (n > 0) and (n .. " charges") or ""
                        end
                        -- LE BADGE NE S'AFFICHE QUE SI PERSONNE NE LE PREND
                        -- MIEUX QUE NOUS — un coffre plus proche du regard
                        -- l'emporte, et le joueur ne voit qu'un seul « E ».
                        badge = (e == vise)
                            and not BadgePris(Vise(pos.x, pos.y, pos.z, d))
                    end

                    cam.Start3D2D(pos, kAng, Echelle(d))
                        Carte(gis, nil, accent, prog, badge, ligne)   -- `charges` n'est pas lu par Carte (19/12/2026)
                    cam.End3D2D()
                end
            end
        end
    end

    -- ── LES GAINS, SOUS LA CARTE ────────────────────────────────────────────
    for i = 1, #gains3d do
        local g = gains3d[i]
        local age = now - g.ne
        if IsValid(g.node) and age < GAIN_VIE then
            local pos = Ancre(g.node)
            local d   = pos:Distance(yeux)
            if d <= ARK_RECOLTE.Etiquette and not Derriere(pos) then
                local a = 255 * (1 - (age / GAIN_VIE))
                if a < 0 then a = 0 end
                cam.Start3D2D(pos, kAng, Echelle(d))
                    kAcc.r, kAcc.g, kAcc.b, kAcc.a =
                        g.accent.r, g.accent.g, g.accent.b, a
                    -- ILS MONTENT VERS LA CARTE, ET S'ARRETENT SOUS ELLE.
                    -- En 3D2D l'axe Y descend : monter, c'est diminuer. La
                    -- course est bornee a une seconde pour qu'un gain ancien
                    -- ne finisse pas DANS le bloc.
                    local mont = math.min(age, 1) * 14
                    draw.SimpleText(g.texte, "ArkRecolte_Gain",
                        0, 24 - mont, kAcc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                cam.End3D2D()
            end
        end
    end
end)

-- Le menage vit dans `Think`, pas dans le rendu : retirer d'une table qu'on
-- parcourt pour dessiner, c'est sauter un element sur deux.
hook.Add("Think", "ARK_Recolte_PurgerGains", function()
    local n = #gains3d
    if n == 0 then return end
    local now = CurTime()
    for i = n, 1, -1 do
        local g = gains3d[i]
        if not IsValid(g.node) or (now - g.ne) >= GAIN_VIE then
            table.remove(gains3d, i)
        end
    end
end)


-- ── LA TOUCHE ───────────────────────────────────────────────────────────────

local touchee = false

local function ToucheTenue()
    local b = input.LookupBinding("+use")
    if not b then return false end
    local k = input.GetKeyCode(b)
    return k and input.IsButtonDown(k) or false
end

hook.Add("Think", "ARK_Recolte_Touche", function()
    -- Une fenêtre ouverte relâche la récolte : on ne récolte pas en cliquant
    -- dans un menu.
    if vgui.CursorVisible() then
        if touchee then
            touchee = false
            net.Start("ARK_Recolte_Fin")
            net.SendToServer()
        end
        return
    end

    local tenue = ToucheTenue()

    if tenue and not touchee then
        touchee = true
        if IsValid(vise) then
            net.Start("ARK_Recolte_Debut")
                net.WriteEntity(vise)
            net.SendToServer()
        end
    elseif not tenue and touchee then
        touchee = false
        if session then
            net.Start("ARK_Recolte_Fin")
            net.SendToServer()
            session = nil
            -- LE RELÂCHEMENT SE DIT. Le serveur ne renvoie rien dans ce cas —
            -- c'est le joueur qui a lâché — mais laisser la barre disparaître
            -- sans un mot ressemble à un bug.
            messages[#messages + 1] = {
                texte = "Récolte interrompue.", ne = CurTime(), rate = true,
            }
        end
    end
end)

-- ── CE QUE LE SERVEUR RÉPOND ────────────────────────────────────────────────
--
--  AUCUN DE CES MESSAGES N'A CHANGÉ. Ni leur nom, ni leur contenu, ni leur
--  ordre de lecture.

net.Receive("ARK_Recolte_Debut", function()
    local node  = net.ReadEntity()
    local duree = net.ReadFloat()
    session = { node = node, debut = CurTime(), duree = duree }

    -- LE POINT SE RETIENT A PART, ET IL LE FAUT.
    --
    -- Un arbre qui rend une branche ET de la seve envoie DEUX messages de
    -- gain. Le premier efface `session` ; le second n'aurait alors plus aucun
    -- point au-dessus duquel monter, et la seve ne s'afficherait jamais. Ce
    -- souvenir-la survit a la session, le temps que les gains d'une meme
    -- recolte soient tous arrives.
    dernierPoint = node
end)

net.Receive("ARK_Recolte_Arret", function()
    local motif = net.ReadString()
    session = nil
    if motif ~= "" then
        messages[#messages + 1] = { texte = motif, ne = CurTime(), rate = true }
    end
end)

--- Ce qu'on trouve sur une carcasse. Même affichage que la récolte : le joueur
--- n'a pas à apprendre deux langages pour la même chose.
net.Receive("ARK_Recolte_Depouille", function()
    local n = net.ReadUInt(4)
    for _ = 1, n do
        local res = ARK_CRAFT.ResDeNum(net.ReadUInt(ARK_CRAFT.BITS_RES))
        local q   = net.ReadUInt(8)
        if res then
            local r = ARK_CRAFT.RES[res]
            messages[#messages + 1] = {
                texte = string.format("+%d %s", q, (r and r.label) or res),
                ne = CurTime(),
            }
        end
    end
end)

net.Receive("ARK_Recolte_Prise", function()
    local res = ARK_CRAFT.ResDeNum(net.ReadUInt(ARK_CRAFT.BITS_RES))
    local n   = net.ReadUInt(8)
    net.ReadVector()   -- la position, lue pour rester aligné sur l'écriture

    -- LE POINT SE RETIENT AVANT D'EFFACER LA SESSION : c'est au-dessus de LUI
    -- que le gain doit monter, et `session` est la seule chose qui le sait.
    local node = (session and session.node) or dernierPoint
    session = nil
    if not res then return end

    -- LA QUANTITÉ VIENT DU SERVEUR, TOUJOURS. Ce fichier ne sait pas combien
    -- une récolte rapporte, et c'est très bien ainsi.
    local r = ARK_CRAFT.RES[res]
    local texte = string.format("+%d %s", n, (r and r.label) or res)

    messages[#messages + 1] = { texte = texte, ne = CurTime() }

    -- ET AU-DESSUS DU POINT. Un arbre qui rend une branche ET de la seve envoie
    -- DEUX messages : les deux gains s'empilent alors l'un au-dessus de
    -- l'autre, le plus ancien plus haut et plus pale.
    if node and ARK_RECOLTE.Gain3D then
        local gis = Fiche(node:GetRessource())
        ARK_RECOLTE.Gain3D(node, texte,
            (gis and gis.source == "reste_animal") and COL_RESTE or COL_GISEMENT)
    end
end)

-- ── LE DESSIN ───────────────────────────────────────────────────────────────

--- La largeur d'un texte dans sa police. Sert à dimensionner la pastille.
local function Largeur(texte, police)
    surface.SetFont(police)
    local w = surface.GetTextSize(texte)
    return w
end

--- La pastille : accent, icône, nom, ligne de contexte, chiffres à droite.
---
--- @param charges number      ce qu'il RESTE au point, lu sur l'entité
--- @param prog number|nil  l'avancement, ou nil hors récolte
local function Pastille(gis, charges, cx, y, prog)
    -- UN FIL, ET RIEN DE PLUS.
    --
    -- Cette pastille faisait 272 sur 58, avec une icone encadree de 38 et le
    -- nom du point en gros. Or la carte 3D dit deja le nom, juste au-dessus du
    -- gisement qu'on regarde : au centre de l'ecran, c'etait la meme phrase
    -- ecrite deux fois, dont l'une masquait le decor.
    --
    -- Il ne lui reste que ce qu'une etiquette posee dans le monde ne sait pas
    -- faire : dire ou en est l'effort. Le nom demeure — on peut lacher la
    -- touche et viser ailleurs — mais en petit, et a sa place.
    local w  = S(230)
    local h  = S(26)
    local pad = S(9)
    local x  = cx - w * 0.5

    -- L'ACCENT DIT LA FAMILLE. Or pour un gisement, violet pour un reste
    -- animal — les memes couleurs que la carte 3D et que les onglets du
    -- panneau.
    local accent = (gis.source == "reste_animal") and UI.VIOLET or UI.GOLD

    -- LA PROGRESSION EST LE FOND, comme dans la carte 3D. Une teinte qui
    -- remplit de gauche a droite se lit d'un coup d'oeil ; un trait de trois
    -- pixels colle sous une boite demande qu'on le cherche.
    UI.Shadow(S(5), x, y, w, h, UI.C(UI.BLACK, 120), S(10), S(12))
    UI.Draw(S(5), x, y, w, h, kFond)
    if prog then
        UI.Draw(0, x, y, w * math.Clamp(prog, 0, 1), h,
            UI.C(accent, 52))
    end
    UI.Out(S(5), x, y, w, h, Bordure(accent), 1)

    -- LE FILET D'ACCENT, A GAUCHE ET PLEINE HAUTEUR.
    --
    -- Sur la carte 3D il est passe en haut, parce qu'elle est large et posee
    -- dans le monde. Ici la boite est un ruban de vingt-six unites : un filet
    -- horizontal y prendrait un huitieme de la hauteur et se lirait comme une
    -- seconde barre de progression. Il reste donc sur le flanc, ou il ne
    -- rivalise avec rien.
    UI.Draw(0, x, y, S(2), h, accent)

    draw.SimpleText(string.upper(gis.label), "ArkRecolte_Info",
        x + pad + S(4), y + h * 0.5, kTexte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    draw.SimpleText(string.format("%.1f s",
            math.max(0, gis.duree * (1 - (prog or 0)))),
        "ArkRecolte_Chif", x + w - pad, y + h * 0.5,
        accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    return h
end

hook.Add("HUDPaint", "ARK_Recolte_HUD", function()
    if not Charte() then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- ── OU SE POSE LA PASTILLE ────────────────────────────────────────────
    --
    --  BAS DE L'ECRAN, PAS LE MILIEU. Elle s'ouvrait a vingt-six unites sous
    --  le reticule : en plein dans ce que le joueur regarde, juste au-dessus
    --  du gisement qu'il pioche. Une jauge n'a pas besoin d'etre au centre du
    --  regard pour se lire — elle a besoin de ne pas masquer le geste.
    --
    --  A 72 % DE LA HAUTEUR. Assez bas pour liberer la scene, assez haut pour
    --  que les gains qui s'empilent en dessous — vingt-six pour la pastille,
    --  puis vingt-quatre par ligne — restent loin de la barre d'objets.
    --  Une fraction plutot qu'un nombre de pixels : elle suit toutes les
    --  definitions comme le reste du HUD.
    local cx = ScrW() * 0.5
    local y  = ScrH() * 0.72

    -- ── La pastille ────────────────────────────────────────────────────────
    --
    --  ELLE NE DIT PLUS CE QUE LA CARTE DIT DÉJÀ. Le nom, les charges et le
    --  badge « E » vivent maintenant dans la carte 3D2D au-dessus du gisement.
    --  Les répéter au centre de l'écran, c'était la même information deux fois,
    --  à deux endroits.
    --
    --  ELLE EST CONSERVÉE POUR UN DERNIER COMPARATIF EN JEU, et sera retirée
    --  dans un commit séparé une fois la carte validée à l'écran.
    --
    --  ELLE NE S'AFFICHE PLUS QUE PENDANT LA RÉCOLTE. Il ne lui reste que la
    --  JAUGE d'avancement, la seule chose qu'une étiquette 3D ne sait pas faire.
    --
    --  L'AVERTISSEMENT DE DISTANCE EST PARTI AVEC LE RESTE. Il montrait une
    --  pastille au centre de l'écran pour dire « approche-toi » alors que
    --  l'étiquette flotte déjà au-dessus du gisement et que le badge « E »
    --  n'apparaît qu'à portée : le joueur voit le nom, ne voit pas le « E », et
    --  avance. Un deuxième panneau au milieu de l'écran pour dire la même chose
    --  masquait le décor sans rien apprendre.
    --
    --  ELLE DISPARAÎT D'ELLE-MÊME. Il n'y a rien à effacer : `session` est
    --  fermée par le serveur dès qu'un contrôle échoue. Le HUD ne fait que lire.
    local node = (session and IsValid(session.node)) and session.node or nil

    if IsValid(node) then
        local gis = Fiche(node:GetRessource())
        if gis then
            local prog = nil
            if session and session.duree and session.duree > 0 then
                prog = math.Clamp((CurTime() - session.debut) / session.duree, 0, 1)
            end
            -- LES CHARGES VIENNENT DE L'ENTITÉ, pas de la fiche : c'est ce
            -- qu'il RESTE au point, pas ce qu'un point neuf porterait. Et la
            -- fiche est partagée entre tous les points de cette ressource : y
            -- écrire les charges de l'un les donnerait à tous.
            y = y + Pastille(gis, node:GetCharges(), cx, y, prog) + S(10)
        end
    end

    -- ── Ce qu'on vient de ramasser, ou le motif d'un refus ─────────────────
    local now = CurTime()
    for i = #messages, 1, -1 do
        local m = messages[i]
        local age = now - m.ne
        if age > DUREE_MSG then
            table.remove(messages, i)
        else
            local k = 1 - (age / DUREE_MSG)
            local col = m.rate and UI.DANGER or UI.SUCCESS
            local a = math.floor(255 * math.min(1, k * 2))
            draw.SimpleText(m.texte,
                m.rate and "ArkRecolte_Refus" or "ArkRecolte_Gain",
                cx, y - (1 - k) * S(26), UI.C(col, a),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + S(24)
        end
    end
end)

