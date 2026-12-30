-- oink.industries
-- lua source: addons/ark_creator/lua/ark_creator/sh_creator_catalog.lua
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

--  CATALOGUE DU CRÉATEUR — la traduction « index → contenu réel ».
--
--  L'écran de création ne connaît que des NUMÉROS : peau 7, cheveux 63,
--  sourcils 4. Le reste du serveur, lui, ne connaît que des CHEMINS de
--  matériau et des NOMS DE FLEX. Ce fichier est le seul endroit où les deux
--  se rencontrent, et il est lu par le SERVEUR pour construire le payload
--  final : un client qui truque son index ne peut au pire que choisir une
--  autre entrée de ces listes, jamais un chemin arbitraire.
--
--  Chaque liste est calée sur le contenu qui existe VRAIMENT :
--    · peau        14  ark_skincolor_peau1..14      (whitelist SKIN_COLORS)
--    · bandeau     10  ark_bandeau_1..10            (whitelist BANDEAU_SUBMATS)
--    · pilosité    27  hair_color/*                 (whitelist HAIR_SUBMATS)
--    · pupilles    25  ark_eyecolor/*               (whitelist EYE_SUBMATS)
--    · cheveux    184  bodygroup Headgear, 92 par tête, 2 têtes, moins 8 écartées
--    · yeux/sourcils/mâchoire/nez : morphs de head_01/head_02, et il y en a
--      un jeu par sexe (préfixes _m_ et _w_). Les comptes changent donc quand
--      le joueur bascule homme/femme — d'où CAT.Counts(sexe), que l'écran relit
--      en local à chaque bascule plutôt que de le demander au serveur.
--
--  L'ORDRE DES COULEURS N'EST PAS ALPHABÉTIQUE. Les vignettes livrées
--  (ark_cr_cheveu1..27.png) suivent un dégradé voulu par le graphiste ;
--  la correspondance ci-dessous a été établie en comparant la couleur
--  moyenne de chaque vignette à celle de la texture. Ne pas « trier »
--  cette table : elle décrirait alors une autre grille que celle affichée.
-- ───────────────────────────────────────────────────────────────

ARK_CREATOR_CAT = ARK_CREATOR_CAT or {}
local CAT = ARK_CREATOR_CAT

-- ---------- matériaux ----------

local MAT_HAIR    = "models/ark_characters/hair_color/ark_haircolor_"
local MAT_SKIN    = "models/ark_characters/ark_skincolor/ark_skincolor_peau"
local MAT_BANDEAU = "models/ark_characters/ark_bandeau/ark_bandeau_"
local MAT_EYE     = "models/ark_characters/ark_eyecolor/ark_"

-- Ordre imposé par les vignettes : noir → brun → blond → blanc → rouge →
-- orange → rose → violet → bleu → vert.
local HAIR_ORDER = {
    "noire1", "noire5",
    "marron3", "marron1", "marron2", "marron5", "marron6", "marron7", "marron8",
    "blanc1", "blanc2", "blanc3",
    "rouge1", "rouge2", "rouge3",
    "orange", "rose",
    "violet1", "violet2", "violet3",
    "bleu1", "bleu3", "bleu4-1", "bleu5", "bleu6",
    "vert1", "vert2",
}

-- Couleurs d'iris libres à la création. Les pupilles de clan et de dōjutsu
-- (sharingan, byakugan, palettes cosmétiques…) ne sont VOLONTAIREMENT pas
-- ici : elles s'obtiennent en jeu, pas au formulaire.
local EYE_ORDER = {
    "noir1", "noir2", "noir3", "noir4", "noir5",
    "marron1", "marron2", "marron3", "marron4", "marron5",
    "bleu1", "bleu2", "bleu3", "bleu4", "bleu5",
    "vert1", "vert2", "vert3", "vert4", "vert5",
    "rouge1", "rouge2",
    "rose1", "violet1", "blanc1",
}

CAT.Cheveux = {}   -- couleur de la pilosité
for i, n in ipairs(HAIR_ORDER) do CAT.Cheveux[i] = MAT_HAIR .. n end

CAT.Peau = {}
for i = 1, 14 do CAT.Peau[i] = MAT_SKIN .. i end

CAT.Bandeau = {}
for i = 1, 10 do CAT.Bandeau[i] = MAT_BANDEAU .. i end

CAT.Pupilles = {}
for i, n in ipairs(EYE_ORDER) do CAT.Pupilles[i] = MAT_EYE .. n end

-- ---------- morphs de visage ----------
--
-- Un seul morph est actif par catégorie : le payload `flex` est une table
-- { nom_du_flex = 1 }, et CreateCharacterInternal ne garde que les poids > 0.
-- `jaw_drop` et `basic_blink` sont pilotés par l'animation, jamais par le
-- joueur : ils n'apparaissent nulle part ici.

-- LES MORPHS NE SUIVENT PAS LE SEXE — ILS SONT TOUS PROPOSES AUX DEUX.
--
-- Le modele porte deux jeux, `_m_` et `_w_`, et on n'en montrait qu'un : le
-- masculin. Basculer de sexe REFAISAIT le visage — on choisissait ses sourcils,
-- on passait en femme, on se retrouvait avec une autre bouche, parfois barbue —
-- alors on avait fige le jeu masculin pour que plus rien ne bouge.
--
-- La bonne reponse etait ailleurs : UNE SEULE LISTE, la meme pour tout le
-- monde. Changer de sexe ne touche toujours a rien (c'est le meme catalogue),
-- et les 43 formes feminines cessent d'etre inaccessibles. On passe de 47
-- formes de visage a 90.
--
-- L'ORDRE EST UN IDENTIFIANT. Un personnage retrouve son visage par le NOM du
-- flex actif (CAT.IndexMorph), mais l'ecran, lui, travaille en rangs. Les
-- feminines sont donc ajoutees A LA SUITE des masculines, jamais intercalees :
-- les intercaler decalerait tous les visages deja crees.
--
-- ── TROIS NOMS DU MODELE SONT FAUX ─────────────────────────────────────────
--
-- Le nom d'un flex n'est qu'une etiquette posee par celui qui a exporte le
-- modele, et trois d'entre elles se sont trompees de categorie. Ce n'est pas
-- une supposition : les 93 flex de head_01 et head_02 ont ete ouverts, et pour
-- chacun on a releve QUELS SOMMETS il deplace. Un morph appartient a la zone
-- dont il touche les sommets, pas a celle que son nom annonce.
--
--   eyebrows_w_original01   0 % de sourcils,  47 % de bouche  -> MACHOIRE
--                           (et c'est le plus gros deplacement du modele)
--   nose_w_original01     100 % de sourcils,   0 % de nez     -> SOURCILS
--   mouth_w_original01      1 % de bouche,   100 % de nez     -> NEZ
--
-- Les trois sont le « _original01 » qui tombe a la FRONTIERE de deux groupes
-- dans l'ordre du modele (indices 36, 54 et 60) : a chaque changement de
-- prefixe, une etiquette a glisse d'un cran. Les quatre-vingt-sept autres sont
-- justes, verifiees une par une.
--
-- Ils sont donc ranges ici sous leur VRAIE categorie, a la fin de leur liste
-- pour ne decaler aucun rang existant. Un personnage deja cree ne bouge pas :
-- sa fiche stocke le NOM du flex, pas son rang.

CAT.Morphs = {
    yeux = {
        homme = {
            "eyes_m_original01", "eyes_m_original02", "eyes_m_choji", "eyes_m_naruto",
            "eyes_m_sasuke", "eyes_m_kakashi", "eyes_m_gaara", "eyes_m_shikamaru",
            "eyes_m_kiba", "eyes_m_guy", "eyes_m_jiraiya", "eyes_m_itachi",
            "eyes_m_lee", "eyes_m_hashirama", "eyes_m_madara",
        },
        femme = {
            "eyes_w_original01", "eyes_w_original02", "eyes_w_sakura", "eyes_w_tenten",
            "eyes_w_ino", "eyes_w_temari", "eyes_w_tsunade", "eyes_w_konan",
            "eyes_w_hinata", "eyes_w_mei", "eyes_w_kushina", "eyes_w_sarada",
            "eyes_w_kurenai", "eyes_w_anko", "eyes_w_shizune",
        },
    },
    sourcils = {
        homme = {
            "eyebrows_m_original01", "eyebrows_m_original02", "eyebrows_m_naruto",
            "eyebrows_m_sasuke", "eyebrows_m_sai", "eyebrows_m_gaara",
            "eyebrows_m_shikamaru", "eyebrows_m_mitsuki", "eyebrows_m_sasori",
            "eyebrows_m_lee",
        },
        femme = {
            "eyebrows_w_original02", "eyebrows_w_sakura",
            "eyebrows_w_hinata", "eyebrows_w_ino", "eyebrows_w_konan",
            "eyebrows_w_tenten", "eyebrows_w_kushina",
            -- Sourcil malgre son nom : il ne touche QUE des sommets de sourcil,
            -- et pas un seul de nez.
            "nose_w_original01",
        },
    },
    machoire = {
        homme = {
            "mouth_m_original01", "mouth_m_original02", "mouth_m_guy", "mouth_m_jiraiya",
            "mouth_m_kiba", "mouth_m_lee", "mouth_m_choji", "mouth_m_danzo",
            "mouth_m_naruto", "mouth_m_darui", "mouth_m_pain", "mouth_m_bee",
            "mouth_m_asuma", "mouth_m_gengetsu", "mouth_m_ay",
        },
        femme = {
            "mouth_w_original02", "mouth_w_sakura", "mouth_w_sarada",
            "mouth_w_konan", "mouth_w_tsunade", "mouth_w_mei", "mouth_w_kurenai",
            "mouth_w_kushina", "mouth_w_tenten_next", "mouth_w_hinata_next",
            "mouth_w_ino", "mouth_w_karin", "mouth_w_sakura_next",
            -- Bouche malgre son nom, et de loin le morph le plus ample du
            -- modele : le proposer en sourcil deformait la machoire.
            "eyebrows_w_original01",
        },
    },
    nez = {
        homme = {
            "nose_m_original01", "nose_m_original02", "nose_m_guy", "nose_m_bee",
            "nose_m_jiraiya", "nose_m_asuma", "nose_m_kiba",
        },
        femme = {
            "nose_w_original02", "nose_w_sarada",
            "nose_w_konan", "nose_w_tsunade", "nose_w_mei",
            -- Nez malgre son nom : cent pour cent de ses sommets sont ceux du
            -- nez, et huit pour mille ceux de la bouche.
            "mouth_w_original01",
        },
    },
}

-- La liste unique de chaque categorie : les masculines, puis les feminines.
for _, categorie in ipairs({ "yeux", "sourcils", "machoire", "nez" }) do
    local t = CAT.Morphs[categorie]
    local tous = {}
    for _, nom in ipairs(t.homme or {}) do tous[#tous + 1] = nom end
    for _, nom in ipairs(t.femme or {}) do tous[#tous + 1] = nom end
    t.tous = tous
end

-- ---------- coiffures ----------
--
-- ark_hair_bodygroup est un index GLOBAL 0..183 : les 92 premiers vivent sur
-- head_01, les 92 suivants sur head_02. ARK_ResolveHeadByHairBodygroup fait
-- la découpe. Ces deux constantes sont déclarées dans ark_characters, qui se
-- charge APRÈS cet addon — d'où la lecture différée dans NbCheveux().

CAT.CheveuxParTete   = 92
CAT.CheveuxParDefaut = 184

function CAT.NbCheveux()
    return tonumber(_G.ARK_HAIR_BG_TOTAL) or CAT.CheveuxParDefaut
end

-- COIFFURES ÉCARTÉES. Deux raisons, une seule liste.
--   · Les cinq de head_01 et celle de head_02 que l'ancienne page de pilosité
--     masquait déjà (cl_characters_creation_page2.lua : skipHairH1 / skipHairH2).
--     Les proposer ici reviendrait à rouvrir ce qui avait été fermé.
--   · Quatre casques dont le maillage n'utilise ni le sous-matériau 3 ni le 5 :
--     ce sont les deux seuls slots que la teinte de cheveux repeint. Le joueur
--     y choisirait une couleur qui ne s'applique nulle part.
-- Index de BODYGROUP local à la tête, pas index de vignette.
CAT.CheveuxExclus = {
    [1] = { [8] = true, [9] = true, [20] = true, [23] = true, [48] = true, [74] = true },
    [2] = { [25] = true, [62] = true },
}

-- COIFFURES GENRÉES. Les submodels du bodygroup Headgear portent leur genre
-- dans leur nom : `Man_SpikyHair_03.smd`, `Woman_TwinBun_01.smd`. Une femme à
-- qui on propose les 59 coupes masculines de head_01 se retrouve avec une
-- crête de Naruto ; c'est ce que les plages ci-dessous ferment.
--
-- head_02 est en deux moitiés : ses vingt premières entrées sont nommées, les
-- soixante-douze suivantes sont des `114.smd`, `115.smd`… — un lot importé en
-- vrac, sans genre lisible. Celles-là restent ouvertes aux deux : mieux vaut
-- proposer une coupe discutable que d'en cacher soixante-dix au hasard.
--
-- Bornes INCLUSIVES, en index de bodygroup local à la tête.
CAT.CheveuxGenre = {
    [1] = {
        { 0,  58, "homme" },
        { 59, 91, "femme" },
    },
    [2] = {
        { 0,  1,  "homme" },
        { 2,  10, "femme" },
        { 11, 19, "homme" },
        -- 20..91 : sans genre, ouvertes aux deux.
    },
}

local function GenreDe(tete, bg)
    local plages = CAT.CheveuxGenre[tete]
    if not plages then return nil end
    for _, r in ipairs(plages) do
        if bg >= r[1] and bg <= r[2] then return r[3] end
    end
    return nil
end

-- Vrai si le cran `n` désigne une coiffure proposable à ce sexe.
function CAT.CheveuxValide(n, sexe)
    n = math.floor(tonumber(n) or 0)
    if n < 1 or n > CAT.NbCheveux() then return false end
    local g    = n - 1
    local tete = math.floor(g / CAT.CheveuxParTete) + 1
    local bg   = g % CAT.CheveuxParTete
    local ex   = CAT.CheveuxExclus[tete]
    if ex and ex[bg] then return false end
    local genre = GenreDe(tete, bg)
    return genre == nil or genre == sexe
end

-- La grille affiche une numérotation CONTINUE. Coiffures() rend, dans l'ordre,
-- l'index de bodygroup GLOBAL (0-base, celui que stocke ark_hair_bodygroup) de
-- chaque case. Position dans la grille → contenu : Coiffures()[n].
--
-- Numéroter 1..184 avec des trous obligerait l'écran, le serveur et le joueur à
-- s'entendre sur des numéros manquants ; là, la case 3 est la troisième case.
-- Le cache retient le total sur lequel il a ete bati. ARK_HAIR_BG_TOTAL vient
-- d'ark_characters, qui se charge APRES cet addon : un premier appel trop tot
-- figerait la liste sur la valeur de repli et l'ecran perdrait une tete entiere,
-- en silence.
-- Une liste par sexe, bâtie une fois. `pour` retient le total sur lequel elle
-- a été construite : ARK_HAIR_BG_TOTAL vient d'ark_characters, chargé APRÈS cet
-- addon, et un premier appel trop tôt figerait la grille sur la valeur de repli.
local coiffures, coiffuresPour = {}, {}

local function Sexe(s) return (s == "femme") and "femme" or "homme" end

function CAT.Coiffures(sexe)
    sexe = Sexe(sexe)
    local total = CAT.NbCheveux()
    if coiffures[sexe] and coiffuresPour[sexe] == total then return coiffures[sexe] end
    local t = {}
    for n = 1, total do
        if CAT.CheveuxValide(n, sexe) then t[#t + 1] = n - 1 end
    end
    coiffures[sexe], coiffuresPour[sexe] = t, total
    return t
end

-- Index de bodygroup global pour la case `n` de la grille.
function CAT.CoiffureGlobale(n, sexe)
    local liste = CAT.Coiffures(sexe)
    n = math.Clamp(math.floor(tonumber(n) or 1), 1, math.max(1, #liste))
    return liste[n] or 0
end

-- ---------- taille ----------
--
-- LA TAILLE EST UN CHOIX, PLUS UNE CONSÉQUENCE DU GRADE. Le serveur imposait
-- Taille au choix dans la plage du grade. Le serveur conserve le choix brut
-- des anciens personnages et borne uniquement son application.
-- Une taille posee par le staff tient jusqu'a ce que le joueur deplace ce
-- curseur chez le chirurgien.
--
-- 21 crans repartis dans la plage du grade, identiques au serveur et dans l'apercu.
CAT.TailleCran = 21
function CAT.EchelleTaille(i, grade)
    local mini, maxi = 0.7, 0.95
    if ARK_GetTailleBounds then mini, maxi = ARK_GetTailleBounds(grade) end
    local cran = math.Clamp(math.floor(tonumber(i) or CAT.TailleDefaut), 1, CAT.TailleCran)
    return mini + (maxi - mini) * (cran - 1) / (CAT.TailleCran - 1)
end

-- Cran par defaut : la taille de repli d'un genin (0,925), celle que le serveur
-- donne a qui ne choisit rien. Le plancher est descendu a 0,70 le 15/11/2026 ;
-- le milieu du curseur aurait fait naitre tout le monde a 1,53 m.
do
    local mini, maxi = 0.7, 0.95
    if ARK_GetTailleBounds then mini, maxi = ARK_GetTailleBounds("genin") end
    local repli = ARK_GRADES and ARK_GRADES.genin and tonumber(ARK_GRADES.genin.scale) or 0.925
    CAT.TailleDefaut = math.Clamp(math.Round((repli - mini) / (maxi - mini) * (CAT.TailleCran - 1)) + 1,
        1, CAT.TailleCran)
end
CAT.Tailles = {}
for i = 1, CAT.TailleCran do CAT.Tailles[i] = CAT.EchelleTaille(i, "genin") end

-- Échelle 1 ≈ 1,85 m : c'est la référence du corps man_shirt_07. On affiche des
-- centimètres parce qu'un joueur choisit une taille, pas un coefficient.
CAT.TailleReference = 185

function CAT.TailleEnCm(i, grade)
    local sc = CAT.EchelleTaille(i, grade)
    return math.Round((sc or 1) * CAT.TailleReference)
end

-- ---------- sexes et factions ----------

CAT.Sexes = { homme = "Homme", femme = "Femme" }

-- Le créateur ne propose que les deux villages jouables. La casse capitalisée
-- est celle qu'attend ALLOWED_FACTIONS côté SQL : « kiri » y est refusé.
CAT.Factions = { kiri = "Kiri", konoha = "Konoha" }

-- ---------- lecture inverse : contenu → index ----------
--
-- Le chirurgien rouvre l'écran sur un personnage QUI EXISTE : il faut refaire
-- le chemin dans l'autre sens, du chemin de matériau et du nom de morph vers le
-- numéro de cran. Sans ça, il rouvrirait sur une fiche vierge et le joueur
-- perdrait son visage en venant changer sa coupe.
--
-- Une valeur introuvable rend 1 : la liste a pu bouger entre deux versions, et
-- un cran par défaut vaut mieux qu'un curseur cassé.

local function indexDe(liste, valeur)
    for i, v in ipairs(liste) do
        if v == valeur then return i end
    end
    return 1
end

function CAT.IndexCouleurCheveux(chemin) return indexDe(CAT.Cheveux, chemin) end
function CAT.IndexPeau(chemin)           return indexDe(CAT.Peau, chemin) end
function CAT.IndexBandeau(chemin)        return indexDe(CAT.Bandeau, chemin) end
function CAT.IndexPupilles(chemin)       return indexDe(CAT.Pupilles, chemin) end

-- ── LES COIFFURES QUI PORTENT UN BANDEAU ───────────────────────────────────
--
-- Sur les 184 coiffures des deux tetes, 86 n'ont NI la bande de tissu (materiau
-- 6) NI la plaque de village (materiau 7) dans leur maillage. Le curseur de
-- couleur de bandeau n'y change donc strictement rien, et le joueur regle dans
-- le vide sans que rien ne le lui dise.
--
-- Releve une fois dans head_01.mdl et head_02.mdl, comme CAT.CheveuxGenre l'a
-- ete des noms de sous-modeles : un caractere par bodygroup, dans l'ordre.
local BANDEAU_PORTE = {
    [1] = "10011110000001001110111111001101101100001010011111011010100000111010101010010010000001100111",
    [2] = "11111111011000101101011100010111011111101100011011111110100000001111100000010010101001101010",
}

-- `global` est l'index de coiffure de la base (0..183), tel que le rend
-- CAT.CoiffureGlobale.
function CAT.PorteBandeau(global)
    global = math.floor(tonumber(global) or 0)
    -- Les coiffures portees par un modele a part ont leur propre releve, fait
    -- sur les materiaux de chaque sous-modele : la chaine de bits ci-dessus ne
    -- parle que des deux tetes.
    local surTete = tonumber(_G.ARK_HAIR_BG_SUR_TETE) or 184
    if global >= surTete then
        local sans = _G.ARK_HAIR_SANS_BANDEAU
        return not (sans and sans[global])
    end
    local tete = (global < CAT.CheveuxParTete) and 1 or 2
    local local_ = (tete == 1) and global or (global - CAT.CheveuxParTete)
    local s = BANDEAU_PORTE[tete]
    if not s then return true end
    return string.sub(s, local_ + 1, local_ + 1) == "1"
end

-- `flexs` est la table { nom = poids } stockée en base : on cherche celui de
-- cette catégorie qui est actif.
function CAT.IndexMorph(categorie, sexe, flexs)
    local liste = CAT.Morphs[categorie] and CAT.Morphs[categorie].tous
    if not liste or not istable(flexs) then return 1 end
    for i, nom in ipairs(liste) do
        local w = tonumber(flexs[nom])
        if w and w > 0 then return i end
    end
    return 1
end

-- Bodygroup global (celui de la base) → case dans la grille de ce sexe.
function CAT.CaseCoiffure(globalBg, sexe)
    globalBg = math.floor(tonumber(globalBg) or 0)
    local liste = CAT.Coiffures(sexe)
    for i, g in ipairs(liste) do
        if g == globalBg then return i end
    end
    return 1
end

-- Échelle stockée → cran le plus proche. Un personnage d'avant porte sa taille
-- de grade, qui ne tombe sur aucun cran : on prend le plus proche plutôt que
-- de le renvoyer au minimum.
function CAT.CranTaille(echelle, grade)
    echelle = tonumber(echelle)
    if not echelle or echelle <= 0 then return CAT.TailleDefaut end
    local meilleur, ecart = CAT.TailleDefaut, math.huge
    for i = 1, CAT.TailleCran do
        local d = math.abs(CAT.EchelleTaille(i, grade) - echelle)
        if d < ecart then meilleur, ecart = i, d end
    end
    return meilleur
end

-- ---------- personnages d'animation ----------
--
-- Un personnage d'animation naît kage et sans nature : il faut passer par le
-- staff pour le reste. Les animateurs en font des personnages de scène, pas des
-- kages — ils choisissent donc leur rang et leur affinité à la création.
--
-- Les deux listes vivent dans ark_core, chargé APRÈS cet addon : on les lit au
-- moment de l'appel, jamais à la racine du fichier.

function CAT.Grades()
    local l = _G.ARK_GRADES_ORDERED
    if istable(l) and #l > 0 then return l end
    return { "genin" }
end

function CAT.NomGrade(i)
    local liste = CAT.Grades()
    local cle = liste[math.Clamp(math.floor(tonumber(i) or 1), 1, #liste)]
    local cfg = _G.ARK_GRADES and _G.ARK_GRADES[cle]
    return (cfg and cfg.label) or cle or "?"
end

function CAT.CleGrade(i)
    local liste = CAT.Grades()
    return liste[math.Clamp(math.floor(tonumber(i) or 1), 1, #liste)]
end

-- « Aucune » en tête : un personnage de scène n'a pas forcément d'affinité.
function CAT.Natures()
    local t = { "Aucune" }
    local l = _G.ARK_NATURE and _G.ARK_NATURE.LIST
    if istable(l) then
        for _, n in ipairs(l) do t[#t + 1] = n end
    end
    return t
end

function CAT.NomNature(i)
    local liste = CAT.Natures()
    return liste[math.Clamp(math.floor(tonumber(i) or 1), 1, #liste)] or "Aucune"
end

-- Combien de natures ce grade autorise. C'est la MEME regle que le jeu
-- (ARK_GRADE_MAX_NATURES) : un genin en a une, un jonin deux, un kage trois.
-- Un personnage de scene doit pouvoir naitre avec ce que son rang permet, pas
-- avec une seule affinite qu'il faudrait completer a la main ensuite.
function CAT.NbNaturesPourGrade(i)
    local cle = CAT.CleGrade(i)
    local n = _G.ARK_GetMaxNaturesForGrade and _G.ARK_GetMaxNaturesForGrade(cle)
    return math.Clamp(math.floor(tonumber(n) or 1), 1, 3)
end

-- Rend la nature à écrire en base, ou nil pour « aucune ».
function CAT.CleNature(i)
    i = math.floor(tonumber(i) or 1)
    if i <= 1 then return nil end
    local liste = CAT.Natures()
    return liste[math.Clamp(i, 1, #liste)]
end

-- ---------- comptes envoyés à l'écran ----------

function CAT.Counts(sexe)
    sexe = (sexe == "femme") and "femme" or "homme"
    return {
        taille         = #CAT.Tailles,
        peau           = #CAT.Peau,
        cheveux        = #CAT.Coiffures(sexe),
        couleurCheveux = #CAT.Cheveux,
        sourcils       = #CAT.Morphs.sourcils.tous,
        machoire       = #CAT.Morphs.machoire.tous,
        yeux           = #CAT.Morphs.yeux.tous,
        pupilles       = #CAT.Pupilles,
        pupillesD      = #CAT.Pupilles,
        pupillesD      = #CAT.Pupilles,
        nez            = #CAT.Morphs.nez.tous,
        bandeau        = #CAT.Bandeau,
        grade          = #CAT.Grades(),
        nature         = #CAT.Natures(),
        nature2        = #CAT.Natures(),
        nature3        = #CAT.Natures(),
    }
end

-- ---------- lecture d'un index ----------
--
-- Toujours passer par ici : un index venu du réseau est une INTENTION, pas
-- une valeur. Hors bornes, on retombe sur le premier élément plutôt que de
-- rendre nil — un nil se propage jusqu'à un « Invalid hair texture » deux
-- couches plus loin, où plus personne ne sait d'où il vient.
local function pick(list, i)
    i = math.floor(tonumber(i) or 1)
    if i < 1 or i > #list then i = 1 end
    return list[i], i
end

function CAT.Pick(list, i) return pick(list, i) end

-- `sexe` est ignore : la liste est commune. L'argument reste pour que les
-- appelants n'aient pas a changer le jour ou on voudrait revenir en arriere.
function CAT.Morph(categorie, sexe, index)
    local liste = CAT.Morphs[categorie] and CAT.Morphs[categorie].tous
    if not liste then return nil end
    return (pick(liste, index))
end

