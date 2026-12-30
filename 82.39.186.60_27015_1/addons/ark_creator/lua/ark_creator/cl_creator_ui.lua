-- oink.industries
-- lua source: addons/ark_creator/lua/ark_creator/cl_creator_ui.lua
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

--  CRÉATION DE PERSONNAGE — 5 étapes : Identité, Pilosité, Visage,
--  Cicatrice, Faction. Tout est placé en points d'un canvas 1920×1080 et
--  mis à l'échelle par un facteur unique ; les panneaux sont des exports
--  qui portent déjà titres et cadres, on ne dessine que ce qui bouge.
--
--  L'ÉCRAN NE PARLE PRESQUE PAS AU SERVEUR. Les crans des curseurs, les
--  chemins de matériau et les noms de morphs sont tous lisibles en local
--  (ARK_CREATOR_CAT, partagé) : basculer homme/femme ou tirer un curseur
--  ne coûte pas un aller-retour, donc pas une frame d'attente. Deux
--  messages seulement montent : `terminer` et `close`. C'est aussi ce qui
--  met l'écran hors de portée de l'antispam — un curseur qui émettrait par
--  cran épuiserait le budget réseau du joueur en quelques secondes, et le
--  refus serait SILENCIEUX.
--
--  L'APERÇU EST LE MANNEQUIN DU LOBBY, pas le joueur. L'écran de sélection
--  a déjà posé un corps + une tête clientside, animés et éclairés pour ce
--  décor (_G.ARK_CharCreator_InWorld). On réutilise ApplyDraftToEntities :
--  la même fonction que l'ancien créateur, donc les mêmes index de
--  submatériaux, la même teinte de peau, les mêmes morphs.
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

ArkCreator = ArkCreator or {}
if ArkCreator._frame and IsValid(ArkCreator._frame) then ArkCreator._frame:Remove() ArkCreator._frame = nil end

local CAT = ARK_CREATOR_CAT

-- ---------- état du personnage ----------
--
-- DEFAUT est la fiche vierge, recopiée à chaque ouverture : sans ça, le second
-- personnage d'un compte démarrerait sur les choix du premier, nom et prénom
-- compris (les champs de saisie sont repeuplés depuis cette table).
local DEFAUT = {
    nom = "", prenom = "", taille = 3, sexe = "homme", peau = 3,
    -- LA SILHOUETTE (etape « Corps », sh_ark_silhouette.lua) : sept curseurs,
    -- crans 1..21, le 11e = 0 = la tenue telle quelle.
    sil_corpulence = 11, sil_ventre = 11, sil_carrure = 11, sil_bras = 11,
    sil_hanches = 11, sil_jambes = 11, sil_poitrine = 11, sil_tete = 11, sil_cou = 11,
    -- LA COULEUR DE PILOSITE LIBRE. `chevLibre` dit laquelle des deux l'emporte :
    -- la pastille du catalogue, ou la teinte reglee au nuancier. Les vingt-sept
    -- teintes livrees sont des aplats unis : une base claire multipliee par une
    -- couleur les remplace toutes, et en ouvre une infinite d'autres.
    --
    -- LA PEAU N'EN A PAS. Quatorze carnations, et c'est tout : une peau verte ou
    -- fluo n'a de sens pour personne autour de la table.
    chevLibre  = false, chevH  = 28, chevS  = 62, chevV  = 42,
    sourcLibre = false, sourcH = 28, sourcS = 62, sourcV = 42,
    -- Le bandeau suit la meme regle : ses dix textures sont des aplats.
    bandLibre  = false, bandH  = 210, bandS  = 55, bandV  = 35,
    -- La barbe : pilCoul = 0 suit les sourcils (voir l'onglet « Barbe »).
    pilOnglet = 1, pilCoul = 0,
    -- Les traits (onglet « Traits » de l'etape Visage) : tr_<cle> 1..11, 1 = absent.
    visOnglet = 1,
    -- Les cicatrices du corps : le second onglet de l'etape Cicatrice.
    corpsOnglet = 1,
    pilLibre   = false, pilH   = 28, pilS   = 62, pilV   = 42,
    cheveux = 1, sourcils = 1, machoire = 1, couleurCheveux = 1,
    -- LA COULEUR DES SOURCILS. Le modele leur donne un sous-materiau a part ;
    -- c'etait notre code qui y ecrivait la couleur des cheveux. Les deux
    -- restent lies tant qu'ils sont pareils : personne ne veut regler deux fois
    -- la meme teinte, et celui qui veut des sourcils bruns sous des cheveux
    -- blancs deplace le second, ce qui les delie tout seul.
    couleurSourcils = 1,
    -- Les sourcils gardent leur teinte meme quand c'est celle des cheveux affiches (deux coupes de couleurs differentes).
    sourcDet = false,
    -- LA SECONDE COUPE (chirurgien). `cheveux`, `couleurCheveux` et chev* sont la coupe A L'ECRAN ; c2_* est l'autre.
    -- c2_vue : 1, la coupe portee est a l'ecran ; 2, la seconde. c2_cheveux = 0 : pas de seconde coupe.
    c2_vue = 1, c2_cheveux = 0, c2_couleurCheveux = 1, c2_chevLibre = false, c2_chevH = 28, c2_chevS = 62, c2_chevV = 42,
    -- LES DEUX COULEURS (onglet « Couleurs ») : chevMode "" = une seule, sinon d ou m (sh_ark_cheveux2.lua).
    chevMode = "", chevP1 = 40, chevP2 = 60, couleurCheveux2 = 1, chev2Libre = false, chev2H = 354, chev2S = 70, chev2V = 62,
    c2_chevMode = "", c2_chevP1 = 40, c2_chevP2 = 60, c2_couleurCheveux2 = 1, c2_chev2Libre = false,
    c2_chev2H = 354, c2_chev2S = 70, c2_chev2V = 62,
    yeux = 1, nez = 1, bandeau = 1, facePreset = "",
    -- L'IRIS. Taille commune aux deux orbites — un visage n'a pas un oeil plus
    -- grand que l'autre — et une couleur par oeil, en teinte/saturation/
    -- luminosite. Depart : le marron le plus courant, taille d'origine.
    oeilSlot = 1, iris = 3, pupille = 3,
    o1h = 14, o1s = 41, o1v = 36,
    o2h = 14, o2s = 41, o2v = 36,
    -- l'oeil particulier de chaque oeil (ARK_YEUX.FORMES), 0 = normal
    o1f = 0, o2f = 0,
    faction = "kiri", kg = 1,
    -- LES CICATRICES. Deux emplacements, cinq nombres chacun, a PLAT : DEFAUT
    -- est recopiee cle par cle (pairs), donc une sous-table serait PARTAGEE
    -- entre tous les personnages crees dans la meme session — retoucher le
    -- second modifierait le premier.
    -- h/s/v : la couleur est LIBRE, reglee en teinte, saturation et
    -- luminosite. C'est ce que le joueur manipule ; le rouge-vert-bleu s'en
    -- deduit au moment de l'envoi. Valeurs de depart : la chair de la palette.
    -- f : la famille de l'emplacement, 1 cicatrice, 2 tatouage. Elle vit par
    -- emplacement et pas globalement — rien n'empeche une balafre et un sceau
    -- sur le meme visage.
    marqueSlot = 1, famille = 1,
    m1id = 0, m1f = 1, m1x = 0.5, m1y = 0.5, m1t = 62, m1a = 0, m1h = 19, m1s = 38, m1v = 75,
    m2id = 0, m2f = 1, m2x = 0.5, m2y = 0.5, m2t = 62, m2a = 0, m2h = 19, m2s = 38, m2v = 75,
    m3id = 0, m3f = 1, m3x = 0.5, m3y = 0.5, m3t = 62, m3a = 0, m3h = 19, m3s = 38, m3v = 75,
    m4id = 0, m4f = 1, m4x = 0.5, m4y = 0.5, m4t = 62, m4a = 0, m4h = 19, m4s = 38, m4v = 75,
    m5id = 0, m5f = 1, m5x = 0.5, m5y = 0.5, m5t = 62, m5a = 0, m5h = 19, m5s = 38, m5v = 75,
    m6id = 0, m6f = 1, m6x = 0.5, m6y = 0.5, m6t = 62, m6a = 0, m6h = 19, m6s = 38, m6v = 75,
    m7id = 0, m7f = 1, m7x = 0.5, m7y = 0.5, m7t = 62, m7a = 0, m7h = 19, m7s = 38, m7v = 75,
    m8id = 0, m8f = 1, m8x = 0.5, m8y = 0.5, m8t = 62, m8a = 0, m8h = 19, m8s = 38, m8v = 75,
    m9id = 0, m9f = 1, m9x = 0.5, m9y = 0.5, m9t = 62, m9a = 0, m9h = 19, m9s = 38, m9v = 75,
    m10id = 0, m10f = 1, m10x = 0.5, m10y = 0.5, m10t = 62, m10a = 0, m10h = 19, m10s = 38, m10v = 75,
    m11id = 0, m11f = 1, m11x = 0.5, m11y = 0.5, m11t = 62, m11a = 0, m11h = 19, m11s = 38, m11v = 75,
    m12id = 0, m12f = 1, m12x = 0.5, m12y = 0.5, m12t = 62, m12a = 0, m12h = 19, m12s = 38, m12v = 75,
    -- Personnages d'animation seulement (voir ArkCreator.Animation).
    -- Trois natures : le nombre REELLEMENT propose depend du grade choisi.
    grade = 1, nature = 1, nature2 = 1, nature3 = 1,
}
ArkCreator.Data = {}

-- Remise a neuf. Fonction posee sur la table GLOBALE et pas en local : le
-- corps d'ArkCreator.Open frole les 60 upvalues que LuaJIT autorise par
-- fonction (ses Paint / Think / OnMousePressed ferment sur tout l'ecran), et
-- une variable locale de plus refuse de compiler. Un appel par la globale n'en
-- coute aucun. A garder en tete avant d'ajouter quoi que ce soit dans Open.
function ArkCreator.GradeTaille()
    if ArkCreator.Animation then return CAT.CleGrade(ArkCreator.Data.grade) end
    return ArkCreator.GradeEdition or "genin"
end

function ArkCreator.Reinitialiser()
    ArkCreator.GradeEdition = nil
    for cle, v in pairs(DEFAUT) do ArkCreator.Data[cle] = v end
    if ArkCreator._BarbeReset then ArkCreator._BarbeReset(ArkCreator.Data) end
    if ArkCreator._TraitsReset then ArkCreator._TraitsReset(ArkCreator.Data) end
    -- Le cran de taille par défaut vient du catalogue : ne rien toucher doit
    -- rendre exactement la silhouette que le serveur donnait aux genin.
    if CAT and CAT.TailleDefaut then ArkCreator.Data.taille = CAT.TailleDefaut end
    -- NAISSANCE DE CLAN (ark_characters/cl_characters_naissance.lua) : le
    -- personnage d'une candidature acceptée part de son prénom, porte le nom
    -- du clan, et naît dans le village du clan quand il est connu. Le serveur
    -- impose de toute façon nom et village ; l'écran ne fait que les montrer.
    local nai = ArkCreator.Naissance
    if istable(nai) then
        ArkCreator.Data.prenom = tostring(nai.prenom or "")
        ArkCreator.Data.nom    = tostring(nai.nom or "")
        if nai.faction and CAT and CAT.Factions and CAT.Factions[nai.faction] then
            ArkCreator.Data.faction = nai.faction
        end
    end
end
ArkCreator.Reinitialiser()
ArkCreator.KGS = { "-" }   -- rempli par le serveur (Ark_CrKgs)

-- ---------- matériaux ----------
local mats = {}
local function M(name)
    local m = mats[name]
    if m == nil then
        -- Les panneaux aux titres corrigés (accents) portent un second nom ; sans eux, ceux d'avant.
        local v2 = "ark_creator/" .. name .. "_v2.png"
        m = Material(file.Exists("materials/" .. v2, "GAME") and v2 or "ark_creator/" .. name .. ".png", "noclamp smooth")
        mats[name] = m
    end
    return m
end

-- ---------- échelle ----------
local k, ox, oy = 1, 0, 0
local function L(v) return v * k end
local function X(v) return ox + v * k end
local function Y(v) return oy + v * k end

local FONTS = {
    Titre = { "Ninja Kage Demo Rough", 52 },
    Sub = { "Oriental Chicken", 17 },
    Lbl = { "Oriental Chicken", 19 },
    Kg = { "Oriental Chicken", 24 },
    Btn = { "Oriental Chicken", 25 },
    Val = { "Oriental Chicken", 16 },
    Vig = { "Oriental Chicken", 15 },
    Err = { "Oriental Chicken", 20 },
    Input = { "JANSINA", 18 },
    -- L'etape « Corps » ecrit par le code ce que les autres panneaux portent
    -- peint dans leur PNG : memes polices, au gabarit mesure sur ark_cr_panel_id
    -- (titre ~62 points de haut, sous-titre ~22, libelles ~17).
    PTitre = { "Ninja Kage Demo Rough", 80 },
    PSous  = { "Oriental Chicken", 28 },
    PLbl   = { "Oriental Chicken", 26 },
}
local function BuildFonts()
    for key, d in pairs(FONTS) do
        surface.CreateFont("ArkCr_" .. key, {
            font = d[1], size = math.max(7, math.Round(d[2] * k)),
            weight = 400, antialias = true, extended = true,
        })
    end
end
-- Declare AVANT Rescale, qui en a besoin. Un `local frame` plus bas creerait une
-- seconde variable et laisserait celle-ci a nil : le piege classique du depot,
-- silencieux parce que IsValid(nil) rend simplement false.
local frame

local function Rescale()
    local sw, sh = ScrW(), ScrH()
    k = math.min(sw / 1920, sh / 1080)
    ox, oy = (sw - 1920 * k) / 2, (sh - 1080 * k) / 2
    BuildFonts()
    -- LA FENETRE AUSSI. Elle est creee a la taille de l'ecran ; sans ca, changer
    -- de resolution l'ecran ouvert la laissait a l'ancienne taille — le fond ne
    -- couvrait plus, et tout ce qui depassait ne recevait plus les clics. Les
    -- vignettes, elles, se rattrapent seules (voir le test hairBox.ArkK).
    if IsValid(frame) then
        frame:SetSize(sw, sh)
        frame:SetPos(0, 0)
    end
end
Rescale()
hook.Add("OnScreenSizeChanged", "ArkCr_Rescale", Rescale)

-- LE SURVOL N'EST PAS TROP FORT, IL EST TROP NOMBREUX.
--
-- Mesure faite sur les fichiers livres : ark_cr_hover.wav et ark_cr_click.wav
-- ont le MEME niveau (rms -31,2 dB, crete -2,3 dB). Baisser le volume seul ne
-- reglait donc pas ce qu'on entend — le probleme est ailleurs, en deux points.
--
--   1. Un survol part a chaque changement de zone. Traverser le panneau en
--      diagonale en declenche cinq ou six en une seconde, et sur CHAN_STATIC
--      ils se SUPERPOSENT : six copies a faible volume font plus de bruit
--      qu'un clic. D'ou une cadence minimale, et un canal ou un nouveau survol
--      remplace le precedent au lieu de s'ajouter.
--   2. Le volume, maintenant qu'il n'y en a plus qu'un a la fois.
local SND_VOL = {
    hover = 0.05, click = 0.32, next = 0.38, back = 0.32, error = 0.40, done = 0.50,
}
local SND_LVL = { hover = 50 }

-- CHAN_ITEM plutot que CHAN_STATIC pour le survol : le moteur coupe le son
-- precedent du meme canal sur la meme entite, donc jamais deux a la fois.
local SND_CHAN = { hover = CHAN_ITEM }

local HOVER_CADENCE = 0.12
local hoverNext = 0

local function Snd(f, v)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if f == "hover" then
        if RealTime() < hoverNext then return end
        hoverNext = RealTime() + HOVER_CADENCE
    end
    ply:EmitSound("ark_creator/ark_cr_" .. f .. ".wav",
        SND_LVL[f] or 75, 100, v or SND_VOL[f] or 0.35, SND_CHAN[f] or CHAN_STATIC)
end

-- Seuls ces trois événements montent au serveur — `open` pour réclamer la
-- liste des Kekkei Genkai libres, la seule donnée que l'écran ne peut pas
-- connaître seul. Le reste reste local : le hook est là pour qui veut
-- brancher un effet, pas pour parler au réseau.
local NET_EVENTS = { open = true, terminer = true, editer = true, close = true }

local function Emit(evt, data)
    hook.Run("ArkCreator_Action", evt, data or "")
    if not NET_EVENTS[evt] then return end
    net.Start("Ark_CrAction")
    net.WriteString(evt)
    net.WriteString(tostring(data or ""))
    net.SendToServer()
end

-- ---------- helpers de dessin ----------
local C_W = Color(255, 255, 255)
local C_GOLD = Color(249, 240, 155)
local C_INK = Color(20, 16, 8)
local C_PLACE = Color(255, 255, 255, 90)
local C_ERR = Color(255, 120, 110)
local C_TXT = Color(255, 255, 255, 235)
local C_SEL = Color(249, 240, 155, 120)

-- Posé sur la table GLOBALE et pas en local : chaque nom cité depuis
-- ArkCreator.Open coûte un upvalue, et son corps est déjà à la limite des 60
-- que LuaJIT autorise (voir ArkCreator.Reinitialiser).
function ArkCreator._PeindreChamp(self, w, h)
    if self:GetText() == "" and not self:IsEditing() then
        draw.SimpleText(self.ArkPlace or "", "ArkCr_Input", 0, h * 0.5,
            C_PLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    self:DrawTextEntryText(C_TXT, C_SEL, C_TXT)
    return true
end

-- LA FLECHE DE RETOUR EST A NOUS. Celle de l'ecran de selection n'existe que
-- s'il a ete ouvert a la main (`ARK_IsManualCharacterOpen`) : au premier join
-- elle n'est pas la, et on ne pouvait plus renoncer a une creation. On dessine
-- donc la notre, avec le meme materiau partage, toujours presente.
local MAT_RETOUR = Material("ark_characters_v2/selection/ark_back.png", "smooth noclamp")
local RETOUR = { x = 107, y = 954, w = 35, h = 50 }

local function img(name, x, y, w, h, a)
    surface.SetMaterial(M(name))
    surface.SetDrawColor(255, 255, 255, a or 255)
    surface.DrawTexturedRect(X(x), Y(y), L(w), L(h))
end
-- image avec teinte/alpha (survol, sélection)
local function imgC(name, x, y, w, h, r, g, b, a)
    surface.SetMaterial(M(name))
    surface.SetDrawColor(r, g, b, a)
    surface.DrawTexturedRect(X(x), Y(y), L(w), L(h))
end

-- ---------- géométrie ----------
--
-- LA VALEUR SE LIT À DROITE. Les titres (« Forme des yeux », « Sourcils »…)
-- sont peints dans les panneaux, en haut à GAUCHE de chaque piste. Écrire la
-- valeur au-dessus du curseur la faisait passer dessus dès que le curseur était
-- à gauche — c'est-à-dire au premier cran, donc par défaut. On l'ancre au bout
-- droit de la piste : la place y est libre quoi qu'il arrive.
local VAL_DECALE = 20   -- hauteur au-dessus de la piste
-- « Corps » (la silhouette) suit l'identite. Son icone est dessinee par le code
-- (ArkCreator._IcoCorps) : pas de PNG neuve dans l'article 1.
local STEPS = {
    { id = "identite",  y = 293, titre = "Identite",  ico = "id",     iw = 35, ih = 44 },
    { id = "corps",     y = 384, titre = "Corps",     ico = "corps",  iw = 30, ih = 42 },
    { id = "pilosite",  y = 476, titre = "Pilosite",  ico = "pilo",   iw = 43, ih = 43 },
    { id = "visage",    y = 567, titre = "Visage",    ico = "visage", iw = 34, ih = 41 },
    { id = "cicatrice", y = 659, titre = "Cicatrice", ico = "cica",   iw = 31, ih = 42 },
    { id = "faction",   y = 750, titre = "Faction",   ico = "fac",    iw = 33, ih = 27 },
}
local TL = { x = 1827.25, y = 210, h = 675 }        -- axe de la timeline
local BTN = { x = 1409, y = 930.5, w = 287, h = 115, hx = 1437, hy = 959, hw = 231, hh = 58 }
local BTN_HAUT = 876                                 -- panneaux plus courts (toutes étapes sauf pilosité)

-- étape 1
local P1 = {
    panel = { x = 1245, y = 177.5, w = 602.5, h = 716.5 },
    nom = { x = 1303, y = 351.5, w = 484, h = 34 },
    prenom = { x = 1303, y = 439.5, w = 484, h = 34 },
    piste = { x = 1301, y = 540, w = 488.5, h = 8.5 },
    homme = { x = 1303, y = 580, w = 233.5, h = 63 },
    femme = { x = 1561, y = 580, w = 233.5, h = 63 },
    peau = { x = 1321, y = 721, y2 = 784.9, pas = 66.65, w = 49.5, h = 51.5 },
}
-- étape 2
local P2 = {
    -- Tout ce bloc est remonté de 8 points par rapport à la livraison : le corps
    -- visible de cet export commence 8 points plus bas que ceux des autres
    -- étapes (193 partout, 201 ici). Panneau ET contrôles bougent ensemble,
    -- sinon l'art et les curseurs se désaccordent.
    panel = { x = 1241.5, y = 180, w = 602.5, h = 760.5 },
    -- TOUT LE PANNEAU A ETE REMONTE. Le titre laissait cent-vingt points de vide
    -- avant la boite des coiffures, et la boite des teintes se contentait de
    -- cent-vingt-et-un points pour deux rangees. Les blocs imprimes ont bouge
    -- DANS le PNG (voir scripts de reconstruction) : la boite des coiffures
    -- monte de 82,5 points, « Machoire » de 91,5, et la boite des teintes passe
    -- de 121 a 221,5 points de haut. Les nombres ci-dessous suivent l'art.
    grille = { x = 1308, y = 334.5, w = 451, h = 264, vw = 56, vh = 55, px = 63, py = 64 },
    sbBack = { x = 1761, y = 344.75, w = 9, h = 247.5 },
    sbThumb = { x = 1746.75, y = 330.25, w = 37.5, h = 90.5, course = 186 },
    -- Les deux pistes se rapprochent de leur titre (34 points au lieu de 41) :
    -- les cent points rendus a la boite des teintes se prennent quelque part, et
    -- c'est cet air-la qui en avait le plus.
    sourcils = { y = 660.5 }, machoire = { y = 722.5 },
    pisteMini = { x = 1313.75, w = 453.5, h = 3 },
    curMini = { w = 35, h = 35.5 },
    -- LES BANDES DE TEINTE VIVENT DANS L'ONGLET « COULEURS » (29/12/2026) : celle des cheveux, la seconde couleur, les
    -- sourcils. Chacune a son nom, son defilement et ses deux fleches ; leur hauteur y est posee selon ce qui est montre.
    -- Les cles de survol sont precalculees : `cle .. "FlG"` dans le chemin de
    -- dessin serait une concatenation par image et par fleche (OPTIMISATION.md §2).
    coulLbl = { x = 1312 },
    coul    = { x = 1336, y = 748, lbl = 730, vw = 412, pas = 58, w = 49.5, h = 51.5,
                cle = "ch", cleG = "chFlG", cleD = "chFlD", defile = "coulCh" },
    coulS   = { x = 1336, y = 828, lbl = 810, vw = 412, pas = 58, w = 49.5, h = 51.5,
                cle = "so", cleG = "soFlG", cleD = "soFlD", defile = "coulSo" },
    -- Les fleches encadrent la bande, centrees sur sa hauteur. Le cadre imprime
    -- de la boite va de x 1299 a x 1783,5 : on se tient a l'interieur, et donc
    -- tres en deca des zones de la timeline qui commencent a 1785,25.
    flG     = { x = 1304, w = 26, h = 44, dy = 3.75 },
    flD     = { x = 1752, w = 26, h = 44, dy = 3.75 },
}
-- étape 3
local P3 = {
    panel = { x = 1241.5, y = 152.8, w = 602.5, h = 741.5 },
    yeux = { y = 327.21 }, nez = { y = 675.21 },
    -- L'IRIS. Le titre « Pupilles » peint dans le panneau (y 379..397) surmonte
    -- les dix raccourcis de couleur ; tout le reste tient dans les deux cents
    -- points que le panneau laisse vides sous « Nez ».
    teinte = { x = 1304, y = 412, w = 24, h = 26, pas = 27 },
    apercu = { x = 1668, y = 412, w = 52, h = 26, pas = 62 },
    -- Rien ne va au-dela de x = 1784 : la timeline des etapes pose ses zones a
    -- partir de 1785.25, et elles sont inserees en premier.
    -- TOUT CE QUI CONCERNE L'OEIL EST GROUPE. Le bandeau se trouvait entre les
    -- pupilles et le nez : on passait de la forme des yeux a leur couleur, puis
    -- au bandeau, puis au nez, puis au reglage fin de l'iris. Le bloc du
    -- bandeau a ete descendu de 229 points DANS LA PNG du panneau, sous
    -- « Nez », et l'oeil occupe la place liberee d'un seul tenant.
    onglet = { x = 1304, y = 446, w = 232, h = 30, pas = 248 },
    barreH = { x = 1304, y = 490, w = 468, h = 14 },
    barreS = { x = 1304, y = 516, w = 468, h = 14 },
    barreV = { x = 1304, y = 542, w = 468, h = 14 },
    tailleLbl = 566,
    -- Trois reglages sur la rangee depuis le 12/12 : les deux tailles, puis
    -- l'oeil particulier (« < Voilé > »), qui ne se regle pas en taille.
    iris    = { x = 1304, y = 596, w = 136 },
    pupille = { x = 1470, y = 596, w = 136 },
    forme   = { x = 1636, y = 596, w = 136 },
    piste = { x = 1304, w = 483.65 },
    coul = { x = 1316, y = 756, vw = 452, pas = 58, w = 49.5, h = 51.5 },
    coulBar = { x = 1317, y = 814.84, w = 452.67 },
}
-- étapes 4 / 5
--
-- Le titre « Cicatrice » est PEINT DANS LA PNG du panneau, et il descend
-- jusqu'à y = 255 une fois l'image posée (le fichier fait 1483 de haut pour
-- 741,5 de rendu : tout y est à la moitié). Le contenu commence donc à 272, et
-- s'arrête avant le bouton Suivant en position haute (BTN_HAUT = 876).
local P4 = {
    panel   = { x = 1241.5, y = 152.8, w = 602.5, h = 741.5 },
    -- RIEN NE VA AU-DELA DE x = 1784. La timeline des etapes pose ses zones
    -- cliquables a partir de 1785.25, et elles sont inserees EN PREMIER : tout
    -- ce qui deborde la-dedans devient un clic sur « etape suivante ».
    --
    -- DEUX RANGEES D'ONGLETS. En haut la famille — cicatrice ou tatouage, deux
    -- catalogues qui n'ont rien a voir ; en dessous l'emplacement, un par
    -- marque portee. Les mettre sur la meme ligne aurait donne six onglets de
    -- soixante-dix points ou « Cicatrices » ne tient pas.
    famille = { x = 1300, y = 268, w = 115, h = 34, pas = 121.5 },
    -- Douze emplacements depuis le 12/12 : 1300 + 11 x 40,4 + 36 = 1780 < 1784.
    onglet  = { x = 1300, y = 308, w = 36, h = 34, pas = 40.4,
                noms = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12" } },
    -- La grille : huit colonnes, deux rangees visibles. Dix-sept rangees pour
    -- les tatouages, sept pour les cicatrices : la barre de defilement dit
    -- laquelle des deux on parcourt.
    grille  = { x = 1300, y = 352, cols = 8, rows = 2, pas = 58, vw = 49.5, vh = 51.5 },
    sb      = { x = 1770, y = 354, w = 9, h = 112 },
    pave    = { x = 1300, y = 486, w = 236, h = 236 },
    nomLbl  = { x = 1300, y = 734 },
    retirer = { x = 1300, y = 758, w = 114, h = 34 },
    -- Miroir : la meme marque de l'autre cote, dans le premier emplacement libre
    miroir  = { x = 1422, y = 758, w = 114, h = 34 },
    tailleLbl = { x = 1560, y = 490 }, taillePiste = { x = 1562, y = 526, w = 216 },
    anglLbl   = { x = 1560, y = 560 }, anglPiste   = { x = 1562, y = 596, w = 216 },
    teintLbl  = { x = 1560, y = 630 },
    apercu    = { x = 1746, y = 626, w = 32, h = 26 },
    teinte    = { x = 1562, y = 662, w = 24, h = 24, pas = 27 },
    barreH    = { x = 1562, y = 700, w = 216, h = 16 },
    barreS    = { x = 1562, y = 730, w = 216, h = 16 },
    barreV    = { x = 1562, y = 760, w = 216, h = 16 },
}
local P5 = {
    panel = { x = 1241.5, y = 152.8, w = 602.5, h = 741.5 },
    kiri = { x = 1300.75, y = 284.5, w = 233.5, h = 63 },
    konoha = { x = 1558.75, y = 284.5, w = 233.5, h = 63 },
    kgLbl = { x = 1300, y = 380 },
    kgPiste = { x = 1304, y = 430.91, w = 483.65 },
    -- Réservés aux personnages d'animation : le panneau de faction est vide
    -- sous le curseur de Kekkei Genkai, la place y est.
    gradeLbl   = { x = 1300, y = 520 },
    gradePiste = { x = 1304, y = 578, w = 483.65 },
    -- Jusqu'a trois natures, empilees. Le grade decide combien s'affichent.
    natLbl     = { x = 1300, y = 640 },
    natPiste   = { x = 1304, y = 690, w = 483.65 },
    natPas     = 86,
}

-- LES TROIS NATURES. Cles fixes, nombre variable : c'est le grade qui decide
-- combien de curseurs apparaissent (CAT.NbNaturesPourGrade).
--
-- Les trois accesseurs sont poses sur la table GLOBALE parce que le corps
-- d'ArkCreator.Open les lit, et qu'il est a la limite des 60 upvalues que
-- LuaJIT autorise par fonction (voir ArkCreator.Reinitialiser).
local CLE_NATURE = { "nature", "nature2", "nature3" }
local NATURE_CLE = { nature = 1, nature2 = 2, nature3 = 3 }
local nbNatures  = 1

function ArkCreator._EstNature(id) return NATURE_CLE[id] ~= nil end
function ArkCreator._NbNatures()   return nbNatures end

local COLS = 7                       -- colonnes de la grille de coiffures et de la palette de peau
local VIG_CHEVEU, VIG_PEAU, VIG_BANDEAU = 27, 14, 10   -- vignettes réellement livrées

-- ---------- crans ----------
--
-- Ils dépendent du contenu, et pour le visage ils dépendent du SEXE : les
-- morphs sont préfixés _m_ / _w_ et il n'y en a pas le même nombre. On les
-- relit à chaque bascule, et on reborne les valeurs déjà choisies — sinon
-- une femme héritant d'un « sourcils 10 » masculin tombe hors liste.
local CR = { taille = 5, peau = 14, cheveux = 184, couleurCheveux = 27,
             sourcils = 18, machoire = 29, yeux = 30, nez = 13, bandeau = 10,
             sil_corpulence = 21, sil_ventre = 21, sil_carrure = 21, sil_bras = 21,
             sil_hanches = 21, sil_jambes = 21, sil_poitrine = 21, sil_tete = 21, sil_cou = 21 }

-- LES CURSEURS DE L'ETAPE « CORPS ». Recopies de sh_ark_silhouette.lua (meme
-- ordre) : l'autorun d'ark_core passe APRES celui du createur, ARK_SILHOUETTE
-- n'existe pas encore au chargement de ce fichier. Poses sur la table GLOBALE :
-- ce fichier est pres du plafond de 200 locales.
ArkCreator._SilCles = { "corpulence", "ventre", "carrure", "bras", "hanches", "jambes", "poitrine", "tete", "cou" }
ArkCreator._SilNoms = { "Corpulence", "Ventre", "Carrure", "Bras", "Hanches", "Jambes", "Poitrine", "Tête", "Cou" }
ArkCreator._SilIds  = {}
for i, cle in ipairs(ArkCreator._SilCles) do ArkCreator._SilIds[i] = "sil_" .. cle end

local D = ArkCreator.Data
local zonesSig = ""
local previewDirty = true

-- ---------- étiquettes ----------
--
-- `draw.SimpleText` veut une chaîne : lui passer un nombre en fabrique une à
-- chaque appel. On garde donc les étiquettes toutes prêtes — « 172 cm »,
-- « 4/15 » — et on ne les refabrique qu'au changement de valeur.
local LBL = {}
local AVEC_TOTAL = { "sourcils", "machoire", "yeux", "nez" }
local function MajLabel(cle)
    if cle == "grade" then
        LBL.grade = CAT and CAT.NomGrade(D.grade) or ""
        -- Le rang decide du nombre d'affinites : les curseurs apparaissent et
        -- disparaissent avec lui, donc les zones cliquables changent aussi.
        local n = CAT and CAT.NbNaturesPourGrade(D.grade) or 1
        if n ~= nbNatures then
            nbNatures = n
            zonesSig  = ""
        end
        return
    elseif NATURE_CLE[cle] then
        LBL[cle] = CAT and CAT.NomNature(D[cle]) or ""
        return
    elseif cle == "taille" then
        -- Des centimètres, pas un numéro de cran : on choisit une taille.
        LBL.taille = CAT and (CAT.TailleEnCm(D.taille, ArkCreator.GradeTaille()) .. " cm") or tostring(D.taille)
    elseif string.sub(cle, 1, 4) == "sil_" then
        -- La valeur signee, -10..+10 : le 0 est la tenue telle quelle.
        local n = (D[cle] or 11) - 11
        LBL[cle] = (n > 0 and "+" or "") .. n
    else
        LBL[cle] = D[cle] .. "/" .. CR[cle]
    end
end
local function MajTousLabels()
    if ArkCreator._MajMarqueLabels then ArkCreator._MajMarqueLabels() end
    MajLabel("taille")
    for _, id in ipairs(ArkCreator._SilIds) do MajLabel(id) end
    MajLabel("grade")
    for _, c in ipairs(CLE_NATURE) do MajLabel(c) end
    for _, cle in ipairs(AVEC_TOTAL) do MajLabel(cle) end
end

local function RefreshCounts()
    if not CAT then return end
    if ArkCreator._PerimerCheveux then ArkCreator._PerimerCheveux() end
    local c = CAT.Counts(D.sexe)
    for key, n in pairs(c) do
        CR[key] = n
        if D[key] and D[key] > n then D[key] = n end
    end
    MajTousLabels()
    zonesSig = ""
    previewDirty = true
end

-- Premier remplissage : RefreshCounts renonce si le catalogue manque, et un
-- dessin sur une étiquette absente serait une erreur Lua par image.
MajTousLabels()

-- ---------- état runtime ----------
local eNom, ePrenom   -- `frame` est declare plus haut, pour Rescale
local step = 1
local hoverId, hoverAmt = nil, {}
local drag = nil                 -- id du slider en cours de glissement
-- Les deux bandes de teinte defilent SEPAREMENT, mais leur etat tient dans UNE
-- table : ArkCreator.Open est deja a soixante upvalues, la limite de LuaJIT, et
-- deux variables la feraient refuser de compiler.
local scrollCoul = { ch = 0, so = 0, ba = 0, c2 = 0 }
local scrollHair, scrollBandeau = 0, 0

-- LE DESSIN SUIT, IL NE SAUTE PAS. Les curseurs restent crantés — la valeur
-- envoyée est toujours un entier — mais la position DESSINÉE rejoint sa cible
-- en glissant. Sans ça, chaque cran est une téléportation : c'est net, et c'est
-- laid. Deux tables séparées : `anim` pour les crans, `defile` pour les bandes.
local anim, defile = {}, {}

local function Suivre(t, cle, cible, vitesse)
    local v = t[cle]
    if v == nil then t[cle] = cible return cible end
    if math.abs(cible - v) < 0.002 then t[cle] = cible return cible end
    v = v + (cible - v) * math.min(1, FrameTime() * (vitesse or 16))
    t[cle] = v
    return v
end

local function Pos(cle)      return anim[cle] or D[cle] or 1 end
local function Defilement(c) return defile[c] or 0 end
local inputActive = nil
local shakeUntil = 0
local envoye = false
local camOn = false
local erreur, erreurUntil = nil, 0
local lastHeadModel = nil
local sortieAt = nil
local SORTIE_DUREE = 0.45

-- ---------- zones ----------
--
-- Reconstruites seulement quand leur géométrie change. La comparaison porte
-- sur des NOMBRES, pas sur une chaîne assemblée : zonesFor() est appelé à
-- chaque image, et un `..` par image est une allocation par image.
local zones = nil
local zStep, zKg, zPeau, zCoul, zBand = -1, -1, -1, -1, -1
local function zonesFor()
    local nKg = #ArkCreator.KGS
    local anim = ArkCreator.Animation and 1 or 0
    if zones and zonesSig ~= "" and zStep == step and zKg == nKg + anim * 1000
       and zPeau == CR.peau and zCoul == CR.couleurCheveux and zBand == CR.bandeau then
        return zones
    end
    nKg = nKg + anim * 1000
    zonesSig = "1"
    zStep, zKg, zPeau, zCoul, zBand = step, nKg, CR.peau, CR.couleurCheveux, CR.bandeau
    zones = {}
    local function z(id, x, y, w, h) zones[#zones + 1] = { id = id, x = x, y = y, w = w, h = h } end

    -- LE NUANCIER MANGE TOUT. Tant qu'il est ouvert, il est le seul a poser des
    -- zones : une modale sous laquelle on peut changer d'etape n'en est pas une.
    -- _NuancierOuvrir et _NuancierFermer vident zonesSig, ce qui force ce
    -- passage a la reconstruction.
    if ArkCreator._NuancierOuvert and ArkCreator._NuancierOuvert() then
        ArkCreator._NuancierZones(z)
        return zones
    end

    for i, s in ipairs(STEPS) do z("step" .. i, TL.x - 42, s.y - 32, 120, 64) end
    -- LA FLÈCHE DE RETOUR, EN BAS À GAUCHE. Elle appartient à l'écran de
    -- sélection, qui la dessine SOUS notre fenêtre : on la voit, mais notre
    -- popup plein écran mange le clic. On repose donc une zone au même endroit,
    -- invisible, un peu plus généreuse que le bouton pour couvrir les écrans
    -- qui ne sont pas en 16/9.
    z("retour", RETOUR.x - 20, RETOUR.y - 20, RETOUR.w + 40, RETOUR.h + 40)
    -- Etapes : 1 identite, 2 corps, 3 pilosite, 4 visage, 5 cicatrice, 6 faction.
    z("suivant", BTN.hx, (step == 3) and BTN.hy or (BTN.hy - (BTN.y - BTN_HAUT)), BTN.hw, BTN.hh)
    -- au hasard, mes personnages, code d'apparence (en bas a gauche)
    if ArkCreator._OutilsZones then ArkCreator._OutilsZones(z) end
    if step == 1 then
        z("nom", P1.nom.x, P1.nom.y, P1.nom.w, P1.nom.h)
        z("prenom", P1.prenom.x, P1.prenom.y, P1.prenom.w, P1.prenom.h)
        z("taille", P1.piste.x - 8, P1.piste.y - 14, P1.piste.w + 16, 36)
        z("homme", P1.homme.x, P1.homme.y, P1.homme.w, P1.homme.h)
        z("femme", P1.femme.x, P1.femme.y, P1.femme.w, P1.femme.h)
        for i = 1, math.min(CR.peau, VIG_PEAU) do
            local c, r = (i - 1) % COLS, math.floor((i - 1) / COLS)
            z("peau" .. i, P1.peau.x + c * P1.peau.pas,
              (r == 0 and P1.peau.y or P1.peau.y2), P1.peau.w, P1.peau.h)
        end
    elseif step == 2 then
        ArkCreator._SilZones(z)
    elseif step == 3 and ArkCreator._PiloZones(z) then
        -- l'onglet « Barbe » ou « Couleurs » a pose les siennes
    elseif step == 3 then
        z("grille", P2.grille.x, P2.grille.y, P2.grille.w, P2.grille.h)
        ArkCreator._CoupeZones(z)
        z("sourcils", P2.pisteMini.x - 8, P2.sourcils.y - 16, P2.pisteMini.w + 16, 34)
        z("machoire", P2.pisteMini.x - 8, P2.machoire.y - 16, P2.pisteMini.w + 16, 34)
    elseif step == 4 and ArkCreator._TraitsZones(z) then
        -- l'onglet « Traits » a pose les siennes
    elseif step == 4 then
        if D.sexe == "femme" and ARK_FACE then
            z("facePrev", 1304, 255, 40, 24)
            z("faceNext", 1744, 255, 40, 24)
        end
        z("yeux", P3.piste.x - 8, P3.yeux.y - 18, P3.piste.w + 16, 38)
        z("nez", P3.piste.x - 8, P3.nez.y - 18, P3.piste.w + 16, 38)
        for i = 1, 10 do
            z("yTeinte" .. i, P3.teinte.x + (i - 1) * P3.teinte.pas - 2,
              P3.teinte.y - 2, P3.teinte.w + 4, P3.teinte.h + 4)
        end
        z("yOng1", P3.onglet.x, P3.onglet.y, P3.onglet.w, P3.onglet.h)
        z("yOng2", P3.onglet.x + P3.onglet.pas, P3.onglet.y, P3.onglet.w, P3.onglet.h)
        for _, b in ipairs({ { "yH", P3.barreH }, { "yS", P3.barreS }, { "yV", P3.barreV } }) do
            z(b[1], b[2].x - 6, b[2].y - 6, b[2].w + 12, b[2].h + 12)
        end
        z("yIris", P3.iris.x - 8, P3.iris.y - 16, P3.iris.w + 14, 34)
        z("yPupille", P3.pupille.x - 8, P3.pupille.y - 16, P3.pupille.w + 14, 34)
        z("yForme", P3.forme.x, P3.forme.y - 16, P3.forme.w, 34)
        z("bandeau", P3.coul.x, P3.coul.y, P3.coul.vw, 56)
        z("bandeauBar", P3.coulBar.x, P3.coulBar.y - 7, P3.coulBar.w, 16)
    elseif step == 5 and ArkCreator._CorpsZones(z) then
        -- les zones de l'onglet « Corps » sont posees
    elseif step == 5 then
        for i = 1, (ARK_MARQUES and ARK_MARQUES.NbFamilles() or 1) do
            z("mqFam" .. i, P4.famille.x + (i - 1) * P4.famille.pas, P4.famille.y,
              P4.famille.w, P4.famille.h)
        end
        for i = 1, (ARK_MARQUES and ARK_MARQUES.NB_MARQUES or 2) do
            z("mqOng" .. i, P4.onglet.x + (i - 1) * P4.onglet.pas, P4.onglet.y,
              P4.onglet.w, P4.onglet.h)
        end
        z("mqGrille", P4.grille.x, P4.grille.y,
          P4.grille.cols * P4.grille.pas, P4.grille.rows * P4.grille.pas)
        z("mqBar", P4.sb.x - 5, P4.sb.y, P4.sb.w + 9, P4.sb.h)
        z("mqPave", P4.pave.x, P4.pave.y, P4.pave.w, P4.pave.h)
        z("mqTaille", P4.taillePiste.x - 8, P4.taillePiste.y - 16, P4.taillePiste.w + 14, 34)
        z("mqAngle", P4.anglPiste.x - 8, P4.anglPiste.y - 16, P4.anglPiste.w + 14, 34)
        for i = 1, 8 do
            z("mqTeinte" .. i, P4.teinte.x + (i - 1) * P4.teinte.pas - 2,
              P4.teinte.y - 2, P4.teinte.w + 4, P4.teinte.h + 4)
        end
        for _, b in ipairs({ { "mqH", P4.barreH }, { "mqS", P4.barreS }, { "mqV", P4.barreV } }) do
            z(b[1], b[2].x - 6, b[2].y - 6, b[2].w + 12, b[2].h + 12)
        end
        -- Le bouton de retrait est TOUJOURS pose, meme quand l'emplacement est
        -- vide : les zones sont mises en cache et ne se reconstruisent pas
        -- quand on change de cicatrice. Le clic est ignore a vide.
        z("mqRetirer", P4.retirer.x, P4.retirer.y, P4.retirer.w, P4.retirer.h)
        z("mqMiroir", P4.miroir.x, P4.miroir.y, P4.miroir.w, P4.miroir.h)
    elseif step == 6 then
        -- Pas de zone sous un bouton qu'on ne dessine plus.
        if ArkCreator._FactionVisible("kiri") then
            z("kiri", P5.kiri.x, P5.kiri.y, P5.kiri.w, P5.kiri.h)
        end
        if ArkCreator._FactionVisible("konoha") then
            z("konoha", P5.konoha.x, P5.konoha.y, P5.konoha.w, P5.konoha.h)
        end
        if #ArkCreator.KGS > 1 then
            z("kg", P5.kgPiste.x - 8, P5.kgPiste.y - 18, P5.kgPiste.w + 16, 38)
        end
        if ArkCreator.Animation then
            z("grade", P5.gradePiste.x - 8, P5.gradePiste.y - 18, P5.gradePiste.w + 16, 38)
            for i = 1, nbNatures do
                z(CLE_NATURE[i], P5.natPiste.x - 8,
                  P5.natPiste.y + (i - 1) * P5.natPas - 18, P5.natPiste.w + 16, 38)
            end
        end
    end
    return zones
end
local function zoneAt(mx, my)
    for _, zn in ipairs(zonesFor()) do
        if mx >= X(zn.x) and mx <= X(zn.x + zn.w) and my >= Y(zn.y) and my <= Y(zn.y + zn.h) then return zn end
    end
end

-- ---------- sliders ----------
local function sliderSet(cle, n, crans)
    n = math.Clamp(math.Round(n), 1, math.max(1, crans))
    if n ~= D[cle] then
        D[cle] = n
        if cle == "kg" then ArkCreator._KgPrevenu = nil end   -- l'avertissement KG se réarme
        if cle ~= "kg" then MajLabel(cle) end
        if cle == "grade" then MajLabel("taille") end
        previewDirty = true
        Snd("hover")
    end
end
local function sliderX(x0, w, n, crans)
    if crans < 2 then return x0 + w / 2 end
    return x0 + w * ((n - 1) / (crans - 1))
end
local function sliderFromMouse(mx, x0, w, crans)
    if crans < 2 then return 1 end
    return 1 + ((mx - X(x0)) / L(w)) * (crans - 1)
end

-- ═══════════════════════════════════════════════════════════════
--  APERÇU
-- ═══════════════════════════════════════════════════════════════
--
-- Le mannequin est celui du lobby : le même corps + tête clientside que
-- l'écran de sélection, déjà posé, animé et éclairé. On ne le respawne que
-- si la TÊTE change (les coiffures 93..184 vivent sur head_02) — tout le
-- reste passe par ApplyDraftToEntities, qui ne touche que des matériaux.

local previewDraft = {
    faction = "kiri",
    submaterials = {},
    bodygroups = {},
    flexs = {},
    colors = {},
    size = 0.804619,   -- recalculé sur la scène à chaque BuildDraft
    bodyModel = nil,
    headModel = nil,
}

local function BuildDraft()
    if not CAT then return nil end
    local d = previewDraft
    local sm = d.submaterials

    local global = CAT.CoiffureGlobale(D.cheveux, D.sexe)
    local headModel, localBG = "models/arkaia/slayn/2/naruto_head/head_01.mdl", 0
    if _G.ARK_ResolveHeadByHairBodygroup then
        headModel, localBG = _G.ARK_ResolveHeadByHairBodygroup(global)
    else
        localBG = math.Clamp(global, 0, CAT.CheveuxParTete - 1)
    end

    -- L'ÉCHELLE APPARTIENT À LA SCÈNE. ApplyDraftToEntities finit par un
    -- SetModelScale(draft.size) ; le mannequin du lobby, lui, est mis en scène
    -- à naturalScale × def.scale (≈ 2,2) que le Think de la sélection ré-impose
    -- chaque image. Écrire ici la taille d'un genin (0,804619) ferait donc
    -- rapetisser le personnage d'une image à chaque retouche, avant correction :
    -- un clignotement. On repose la valeur courante — l'écart de taille voulu
    -- par le joueur passe par ARK_CreatorScaleMul, plus bas.
    local iw = _G.ARK_CharCreator_InWorld
    local echelle = (iw and IsValid(iw.body)) and iw.body:GetModelScale() or 0.804619

    d.sexe       = D.sexe
    d.faction    = D.faction
    d.headModel  = headModel
    d.size       = (echelle > 0) and echelle or 0.804619
    d.bodygroups.hair = localBG

    sm.hair         = ArkCreator._CouleurPortee()
    sm.brow         = ArkCreator._SourcilsChoisis()
    -- L'oeil « neutre » comme repli : ce que voit le joueur vient d'ARK_YEUX,
    -- que ApplyDraftToEntities pose par-dessus.
    sm.eyes         = ARK_YEUX and ARK_YEUX.NEUTRE or CAT.Pick(CAT.Pupilles, 1)
    d.yeux          = ArkCreator._Yeux()
    sm.bandeau_base = ArkCreator._BandeauChoisi()
    sm.face_skin    = CAT.Pick(CAT.Peau, D.peau)
    sm.body_skin    = sm.face_skin
    d.marques       = ArkCreator._MarquesListe()
    d.marques_corps = ArkCreator._CorpsTexte()

    -- Un seul morph actif par catégorie : on repart d'une table vide, sinon
    -- l'ancien choix reste à 1 et les deux visages se superposent.
    local fx = d.flexs
    for key in pairs(fx) do fx[key] = nil end
    for _, cat in ipairs({ "yeux", "sourcils", "machoire", "nez" }) do
        local name = CAT.Morph(cat, D.sexe, D[cat])
        if name then fx[name] = 1 end
    end

    if ARK_FACE then ARK_FACE.Write(fx, D.facePreset, D.sexe) end
    if ARK_PILOSITE then ARK_PILOSITE.Ecrire(fx, ArkCreator._BarbeChoix() or nil) end
    if ARK_TRAITS then ARK_TRAITS.Ecrire(fx, ArkCreator._Traits()) end
    return d
end

local function ApplyPreview()
    local iw = _G.ARK_CharCreator_InWorld
    if not iw then return end
    local d = BuildDraft()
    if not d then return end

    -- Changement de tête : il faut vraiment reconstruire les deux entités.
    if d.headModel ~= lastHeadModel then
        lastHeadModel = d.headModel
        local body, head
        if iw.surgeonMode and _G.ARK_RespawnSurgeonModel then
            body, head = _G.ARK_RespawnSurgeonModel(d)
        elseif iw.animMode and _G.ARK_AnimRespawnInWorldSlot then
            body, head = _G.ARK_AnimRespawnInWorldSlot(iw.slotId, d)
        elseif _G.ARK_RespawnInWorldSlot then
            body, head = _G.ARK_RespawnInWorldSlot(iw.slotId, d)
        end
        if IsValid(body) then iw.body = body end
        if IsValid(head) then iw.head = head end
    end

    if not _G.ApplyDraftToEntities then return end
    if not IsValid(iw.body) or not IsValid(iw.head) then return end

    _G.ApplyDraftToEntities(nil, iw.body, iw.head, d)
    if ARK_ApplySilhouette then ARK_ApplySilhouette(iw.body, ArkCreator._SilCode()) end

    -- La taille du mannequin appartient à l'écran de sélection : son Think la
    -- ré-impose chaque frame tant qu'on est en mode création. On ne la pose
    -- donc pas nous-mêmes (elle serait écrasée dans la foulée) — on lui passe
    -- le facteur de morphologie, qu'il applique par-dessus son échelle de mise
    -- en scène.
    -- Le mannequin du lobby est mis en scène sur l'ancienne taille genin
    -- (0.804619) : le multiplicateur est donc le rapport entre la taille
    -- choisie et celle-là.
    _G.ARK_CreatorScaleMul = CAT.EchelleTaille(D.taille, ArkCreator.GradeTaille()) / 0.804619
end

-- ---------- dessin : timeline ----------
local function drawTimeline()
    img("ark_cr_bar_back", TL.x - 1.25, TL.y, 2.5, TL.h)
    local h = math.max(14, STEPS[step].y - TL.y)
    img("ark_cr_bar_fill", TL.x - 10, TL.y, 20, h)
    img("ark_cr_bar_tip", TL.x - 10, STEPS[step].y - 7.5, 20, 15)
    for i, s in ipairs(STEPS) do
        local hv = hoverAmt["step" .. i] or 0
        local passe = i <= step
        local dw = (i == step) and 61 or (passe and 36 or 21)
        dw = dw * (1 + 0.12 * hv)
        img(passe and "ark_cr_losange" or "ark_cr_losange_off", TL.x - dw / 2, s.y - dw / 2, dw, dw)
        local iw = s.iw * (passe and 1.42 or 1) * (1 + 0.1 * hv)
        local ih = s.ih * (passe and 1.42 or 1) * (1 + 0.1 * hv)
        if s.ico == "corps" then
            ArkCreator._IcoCorps(TL.x + 52, s.y, iw, ih, passe)
        else
            img("ark_cr_ico_" .. s.ico .. (passe and "_on" or ""), TL.x + 52 - iw / 2, s.y - ih / 2, iw, ih)
        end
    end
end

-- ---------- dessin : étape 1 ----------
local function drawEtape1()
    img("ark_cr_panel_id", P1.panel.x, P1.panel.y, P1.panel.w, P1.panel.h)
    -- Le cadre des deux champs est l'image LIVRÉE. Ce qui se voyait par-dessus,
    -- c'était la boîte que Derma peint sous un DTextEntry : c'est elle qu'on a
    -- retirée (voir mkEntry), pas celle du graphiste.
    if not ArkCreator.Edition then
        img("ark_cr_champ", P1.nom.x, P1.nom.y, P1.nom.w, P1.nom.h)
        img("ark_cr_champ", P1.prenom.x, P1.prenom.y, P1.prenom.w, P1.prenom.h)
    end
    -- taille : piste + crans + curseur + valeur
    img("ark_cr_piste", P1.piste.x, P1.piste.y, P1.piste.w, P1.piste.h)
    surface.SetDrawColor(255, 255, 255, 190)
    for i = 1, CR.taille do
        local cx = sliderX(P1.piste.x, P1.piste.w, i, CR.taille)
        surface.DrawRect(X(cx) - L(1.25), Y(P1.piste.y - 2), L(2.5), L(13))
    end
    local tx = sliderX(P1.piste.x, P1.piste.w, Pos("taille"), CR.taille)
    img("ark_cr_curseur", tx - 23.25, P1.piste.y - 20, 46.5, 49)
    draw.SimpleText(LBL.taille, "ArkCr_Val", X(P1.piste.x + P1.piste.w),
        Y(P1.piste.y - VAL_DECALE), C_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    -- sexe
    for _, b in ipairs({ { "homme", P1.homme }, { "femme", P1.femme } }) do
        local sel = D.sexe == b[1]
        local hv = hoverAmt[b[1]] or 0
        local g = sel and 255 or (185 + 40 * hv)
        imgC("ark_cr_" .. b[1], b[2].x, b[2].y, b[2].w, b[2].h, g, g, g, 255)
        if sel then
            imgC("ark_cr_" .. b[1], b[2].x - 2, b[2].y - 2, b[2].w + 4, b[2].h + 4, 255, 255, 255, 60)
        end
    end
    -- peau
    for i = 1, math.min(CR.peau, VIG_PEAU) do
        local c, r = (i - 1) % COLS, math.floor((i - 1) / COLS)
        local px = P1.peau.x + c * P1.peau.pas
        local py = (r == 0) and P1.peau.y or P1.peau.y2
        local hv = hoverAmt["peau" .. i] or 0
        local sel = D.peau == i
        local grow = (sel and 3 or 0) + hv * 3
        if sel then
            imgC("ark_cr_peau" .. i, px - grow / 2 - 3, py - grow / 2 - 3, P1.peau.w + grow + 6, P1.peau.h + grow + 6,
                 C_GOLD.r, C_GOLD.g, C_GOLD.b, 120)
        end
        img("ark_cr_peau" .. i, px - grow / 2, py - grow / 2, P1.peau.w + grow, P1.peau.h + grow)
    end
end

-- Deux couleurs figees : un Color() par image dans un chemin de dessin est une
-- allocation par image (OPTIMISATION.md §2).
local C_PLUS_SOMBRE = Color(20, 20, 20, 230)
local C_PLUS_CLAIR  = Color(240, 240, 240, 230)

-- Une bande de teintes de pilosite : les vingt-sept aplats du catalogue, puis
-- UNE CASE DE PLUS au bout — celle du joueur. Les deux bandes (cheveux et
-- sourcils) sont dessinees par cette meme fonction : elles ont exactement le
-- meme contenu, seule la selection courante les separe.
-- Une fleche de defilement. Elle s'eteint quand la bande est au bout : un
-- bouton qui ne fait rien doit le dire avant qu'on clique dessus.
-- Hissee : `ipairs({ -1, 1 })` dans le chemin de dessin, c'est une table neuve
-- par fleche et par image.
local CHEVRON = { -1, 1 }

-- LES NOMS DE VIGNETTES SE CALCULENT UNE FOIS. `"ark_cr_cheveu" .. i` dans une
-- boucle de dessin, c'est une vingtaine de concatenations par image pour un
-- resultat toujours identique — et M(), qui cache par nom, refait le meme
-- travail derriere. Le fichier interdit deja ca noir sur blanc (zonesFor).
local NOM_CHEVEU, NOM_BANDEAU = {}, {}
for i = 1, 32 do
    NOM_CHEVEU[i]  = "ark_cr_cheveu" .. i
    NOM_BANDEAU[i] = "ark_cr_bandeau" .. i
end

local function flecheDefile(fl, y, cle, gauche, actif)
    local hv = hoverAmt[cle] or 0
    surface.SetDrawColor(255, 255, 255, (actif and 16 or 6) + (actif and 26 or 0) * hv)
    surface.DrawRect(X(fl.x), Y(y), L(fl.w), L(fl.h))
    local cx, cy = fl.x + fl.w / 2, y + fl.h / 2
    surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, actif and 235 or 60)
    draw.NoTexture()
    -- Un chevron, dessine en deux barres inclinees : pas de glyphe a chercher
    -- dans une fonte de titrage, et pas d'image de plus a livrer.
    --
    -- LE SENS TIENT AU SIGNE DE L'ANGLE, pas a la position. Les deux barres
    -- doivent se rejoindre du cote ou la fleche pointe ; les incliner
    -- pareillement des deux cotes donne deux chevrons identiques, l'un des deux
    -- pointant a l'envers.
    local sens = gauche and -1 or 1
    for _, d in ipairs(CHEVRON) do
        surface.DrawTexturedRectRotated(X(cx), Y(cy + d * 2.5), L(9), L(2.4), d * 45 * sens)
    end
end

-- Une bande de teintes de pilosite : les vingt-sept aplats du catalogue, puis
-- UNE CASE DE PLUS au bout — celle du joueur. Les deux bandes (cheveux et
-- sourcils) passent par cette meme fonction, avec chacune son defilement.
local function bandeTeintes(b, nbc, prefixe, choisie, libre, titre)
    -- Le nom AU-DESSUS et non a gauche : la bande reprend toute la largeur, et
    -- les cases retrouvent leur taille d'origine.
    local long = draw.SimpleText(titre, "ArkCr_Lbl", X(P2.coulLbl.x), Y(b.lbl), C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    -- Une couleur hors de la rangée se montre à côté du nom : aucune pastille ne la porte.
    if libre then
        local r, g, bl = ArkCreator._NuancierRGB(prefixe)
        local x, y = X(P2.coulLbl.x) + long + L(9), Y(b.lbl - 2)
        draw.RoundedBox(L(10), x, y, L(20), L(20), C_GOLD)
        ArkCreator._Pastille = ArkCreator._Pastille or Color(0, 0, 0)
        ArkCreator._Pastille.r, ArkCreator._Pastille.g, ArkCreator._Pastille.b = r, g, bl
        draw.RoundedBox(L(8), x + L(2), y + L(2), L(16), L(16), ArkCreator._Pastille)
    end

    -- L'ETAT DES FLECHES SE LIT SUR LA CIBLE, pas sur le defilement affiche.
    -- Lu sur l'image, la fleche du bout restait allumee une demi-seconde apres
    -- avoir tout donne, et repondait « clic » a des coups qui ne bougeaient plus
    -- rien. Le DESSIN des cases, lui, reste sur l'image : c'est ce qu'on voit.
    local off  = Defilement(b.defile)
    local vise = scrollCoul[b.cle]
    local maxi = ArkCreator._MaxDefile("coul")
    flecheDefile(P2.flG, b.y + P2.flG.dy, b.cleG, true,  vise > 0.5)
    flecheDefile(P2.flD, b.y + P2.flD.dy, b.cleD, false, vise < maxi - 0.5)

    -- Le ciseau prend quatre points de marge A GAUCHE ET A DROITE aussi : sans
    -- eux, la lueur de la case 1 (qui deborde de trois points) etait coupee net,
    -- et l'anneau dore de la selection par defaut s'affichait ouvert d'un cote.
    render.SetScissorRect(X(b.x - 4), Y(b.y - 6), X(b.x + b.vw + 4), Y(b.y + b.h + 6), true)
    for i = 1, nbc do
        local cx = b.x + (i - 1) * b.pas - off
        if cx + b.w > b.x - 10 and cx < b.x + b.vw + 10 then
            if (not libre) and choisie == i then
                -- Un disque plein dessous : l'image teintée disparaissait autour des pastilles noires.
                draw.RoundedBox(L(b.w / 2 + 3), X(cx - 3), Y(b.y - 3), L(b.w + 6), L(b.h + 6), C_GOLD)
            end
            img(NOM_CHEVEU[i], cx, b.y, b.w, b.h)
        end
    end

    local cx = b.x + nbc * b.pas - off
    if cx + b.w > b.x - 10 and cx < b.x + b.vw + 10 then
        local r, g, bl = ArkCreator._NuancierRGB(prefixe)
        if libre then
            surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 220)
            surface.DrawRect(X(cx - 3), Y(b.y - 3), L(b.w + 6), L(b.h + 6))
        else
            surface.SetDrawColor(255, 255, 255, 70)
            surface.DrawRect(X(cx - 1), Y(b.y - 1), L(b.w + 2), L(b.h + 2))
        end
        surface.SetDrawColor(r, g, bl, 255)
        surface.DrawRect(X(cx), Y(b.y), L(b.w), L(b.h))
        -- Le « + » se lit sur clair comme sur sombre : sa couleur suit la
        -- luminance de la case, sinon il disparait sur les cheveux blancs.
        local lum = (r * 299 + g * 587 + bl * 114) / 255000
        draw.SimpleText("+", "ArkCr_Lbl", X(cx + b.w / 2), Y(b.y + b.h / 2),
            (lum > 0.55) and C_PLUS_SOMBRE or C_PLUS_CLAIR,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    render.SetScissorRect(0, 0, 0, 0, false)
end

-- ═══════════════════════════════════════════════════════════════
--  ÉTAPE « CORPS » : la silhouette (sh_ark_silhouette.lua)
-- ═══════════════════════════════════════════════════════════════
--
-- Sept curseurs de -10 a +10 : corpulence, ventre, carrure, bras, hanches,
-- jambes, poitrine. Le joueur les combine librement (gros ventre sur un corps
-- mince, epaules larges, hanches...). AUCUN ASSET NEUF : le panneau est recompose
-- en neuf morceaux a partir des bords SANS TEXTE de ark_cr_panel_id (deja dans
-- l'article 1), le titre est ecrit par le code dans la police des titres et
-- l'icone de la frise est dessinee. Tout est pose sur ArkCreator : ce fichier est
-- pres du plafond de 200 locales, ArkCreator.Open de celui des 60 upvalues.
do
    local PS = {
        panel = { x = 1245, y = 177.5, w = 602.5, h = 716.5 },
        titre = { x = 1302, y = 186 }, sous = { x = 1304, y = 258 },
        piste = { x = 1313.75, w = 453.5 },
        -- neuf curseurs depuis le 12/12 (tete et cou) : 52 points entre deux, le
        -- dernier a 766, au-dessus de « Tout a zero »
        y0 = 350, pas = 52,
        neutre = { x = 1304, y = 806, w = 160, h = 34 },
    }
    -- Decoupe de ark_cr_panel_id.png (1205 x 1433 px, rendu a la moitie) : bords
    -- gauche 0..100, droit 1105..1205, haut 0..100, bas 1345..1433 sans texte ; le
    -- haut du milieu est pris a droite du titre peint (700..1100).
    local TW, TH = 1205, 1433
    local US = { 0, 100, 1105, 1205 }
    local VS = { 0, 100, 1345, 1433 }
    local xs, ys, cle = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, nil

    -- Coordonnees ecran ENTIERES, recalculees seulement si l'echelle change :
    -- des bords flottants laisseraient des joints d'un pixel entre les morceaux.
    local function Grille()
        local k = L(1000) + X(0) * 7 + Y(0) * 13
        if k == cle then return end
        cle = k
        local p = PS.panel
        xs[1], xs[2] = math.floor(X(p.x)), math.floor(X(p.x + 50))
        xs[3], xs[4] = math.floor(X(p.x + p.w - 50)), math.floor(X(p.x + p.w))
        ys[1], ys[2] = math.floor(Y(p.y)), math.floor(Y(p.y + 50))
        ys[3], ys[4] = math.floor(Y(p.y + p.h - 44)), math.floor(Y(p.y + p.h))
    end

    local function Panneau()
        Grille()
        surface.SetMaterial(M("ark_cr_panel_id"))
        surface.SetDrawColor(255, 255, 255, 255)
        for i = 1, 3 do
            for j = 1, 3 do
                if i ~= 2 or j ~= 2 then
                    local u0, u1 = US[i], US[i + 1]
                    if i == 2 and j == 1 then u0, u1 = 700, 1100 end
                    surface.DrawTexturedRectUV(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j],
                        u0 / TW, VS[j] / TH, u1 / TW, VS[j + 1] / TH)
                end
            end
        end
        -- le fond du panneau, uniforme : (35, 35, 35) a 40 %
        surface.SetDrawColor(35, 35, 35, 102)
        surface.DrawRect(xs[2], ys[2], xs[3] - xs[2], ys[3] - ys[2])
    end

    function ArkCreator._SilZones(z)
        local pi = PS.piste
        for i, id in ipairs(ArkCreator._SilIds) do
            z(id, pi.x - 8, PS.y0 + (i - 1) * PS.pas - 18, pi.w + 16, 36)
        end
        local n = PS.neutre
        z("silNeutre", n.x, n.y, n.w, n.h)
    end

    function ArkCreator._SilDessiner()
        Panneau()
        draw.SimpleText("Corps", "ArkCr_PTitre", X(PS.titre.x), Y(PS.titre.y), C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Silhouette du personnage", "ArkCr_PSous", X(PS.sous.x), Y(PS.sous.y), C_GOLD,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local pi = PS.piste
        for i, id in ipairs(ArkCreator._SilIds) do
            local y = PS.y0 + (i - 1) * PS.pas
            draw.SimpleText(ArkCreator._SilNoms[i], "ArkCr_PLbl", X(pi.x - 9), Y(y - 36), C_W,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(LBL[id] or "0", "ArkCr_Val", X(pi.x + pi.w), Y(y - 28), C_GOLD,
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            img("ark_cr_piste_mini", pi.x, y - 1.5, pi.w, 3)
            -- le zero : la tenue telle quelle
            surface.SetDrawColor(255, 255, 255, 150)
            surface.DrawRect(X(pi.x + pi.w / 2) - L(1), Y(y - 7), L(2), L(14))
            local f = (Pos(id) - 1) / 20
            img("ark_cr_curseur_mini", pi.x + f * pi.w - 17.5, y - 17.75, 35, 35.5)
        end
        local n = PS.neutre
        local hv = hoverAmt.silNeutre or 0
        surface.SetDrawColor(255, 255, 255, 14 + 20 * hv)
        surface.DrawRect(X(n.x), Y(n.y), L(n.w), L(n.h))
        draw.SimpleText("Tout a zero", "ArkCr_Lbl", X(n.x + n.w / 2), Y(n.y + n.h / 2 - 1), C_TXT,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    --- glissement d'un curseur de silhouette ; vrai s'il a ete traite
    function ArkCreator._SilGlisse(quoi, mx)
        if not isstring(quoi) or string.sub(quoi, 1, 4) ~= "sil_" then return false end
        sliderSet(quoi, sliderFromMouse(mx, PS.piste.x, PS.piste.w, 21), 21)
        return true
    end

    --- clic : « Tout a zero » ; vrai s'il a ete traite
    function ArkCreator._SilClic(id)
        if id ~= "silNeutre" then return false end
        for _, sid in ipairs(ArkCreator._SilIds) do
            if D[sid] ~= 11 then D[sid] = 11 MajLabel(sid) end
        end
        previewDirty = true
        Snd("click")
        return true
    end

    --- le texte de la silhouette choisie (sh_ark_silhouette.lua) ; "" = neutre
    function ArkCreator._SilCode()
        if not ARK_SILHOUETTE then return "" end
        local t = {}
        for i, cle in ipairs(ArkCreator._SilCles) do t[cle] = (D[ArkCreator._SilIds[i]] or 11) - 11 end
        return ARK_SILHOUETTE.Encoder(t)
    end

    --- remplit une fiche de l'ecran (D ou D2) depuis le texte d'une silhouette
    function ArkCreator._SilDepuis(dest, code)
        local v = ARK_SILHOUETTE and ARK_SILHOUETTE.Decoder(code) or {}
        for i, cle in ipairs(ArkCreator._SilCles) do dest[ArkCreator._SilIds[i]] = (v[cle] or 0) + 11 end
    end

    -- L'icone de la frise : une silhouette dessinee (tete, epaules, ventre) — pas
    -- de PNG neuve a publier. Doree et halee quand l'etape est passee, comme les
    -- autres icones.
    local C_ICO_ON, C_ICO_OFF, C_ICO_HALO = Color(249, 240, 155), Color(215, 215, 215, 230), Color(249, 240, 155, 40)
    local function Forme(cx, cy, w, h, c, g)
        local r = h * 0.15 + g
        draw.RoundedBox(math.floor(L(r)), X(cx - r), Y(cy - h * 0.5 - g), L(2 * r), L(2 * r), c)
        local bw, bh = w * 0.95 + 2 * g, h * 0.62 + 2 * g
        draw.RoundedBox(math.floor(L(bw * 0.42)), X(cx - bw / 2), Y(cy - h * 0.15 - g), L(bw), L(bh), c)
    end
    function ArkCreator._IcoCorps(cx, cy, w, h, on)
        if on then Forme(cx, cy, w, h, C_ICO_HALO, 3) end
        Forme(cx, cy, w, h, on and C_ICO_ON or C_ICO_OFF, 0)
    end
end

-- Hissee : trois tables par image pour deux curseurs qui ne bougent jamais.
local P2_CURSEURS = { { "sourcils", P2.sourcils.y }, { "machoire", P2.machoire.y } }

-- ---------- dessin : étape 2 ----------
local function drawEtape2()
    if ArkCreator._BarbeActive() then ArkCreator._BarbeDessiner() return end
    if ArkCreator._CouleursActive() then ArkCreator._CouleursDessiner() return end
    ArkCreator._PilPanneauCheveux()
    ArkCreator._PilOnglets()
    ArkCreator._CoupeOnglets()
    -- GRILLE DE COIFFURES : ici on ne pose que les CADRES. Les tetes elles-memes
    -- sont des DModelPanel enfants (section « apercus 3D » plus bas) — le parent
    -- peint avant ses enfants, donc le cadre et la lueur de selection passent
    -- naturellement dessous.
    local g = P2.grille
    local off = Defilement("cheveux")
    render.SetScissorRect(X(g.x), Y(g.y), X(g.x + g.w), Y(g.y + g.h), true)
    local rows = math.ceil(CR.cheveux / COLS)
    local firstRow = math.max(0, math.floor(off / g.py) - 1)
    local lastRow  = math.min(rows - 1, math.ceil((off + g.h) / g.py))
    for r = firstRow, lastRow do
        for c = 0, COLS - 1 do
            local i = r * COLS + c + 1
            if i > CR.cheveux then break end
            local vx = g.x + 8.5 + c * g.px
            local vy = g.y + 8.5 + r * g.py - off
            if D.cheveux == i then
                imgC("ark_cr_slot_hair", vx - 3, vy - 3, g.vw + 6, g.vh + 6, C_GOLD.r, C_GOLD.g, C_GOLD.b, 130)
            end
            img("ark_cr_slot_hair", vx, vy, g.vw, g.vh)
        end
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    -- scrollbar
    img("ark_cr_sb_back", P2.sbBack.x, P2.sbBack.y, P2.sbBack.w, P2.sbBack.h)
    local maxS = math.max(0, rows * g.py + 10 - g.h)
    local frac = maxS > 0 and (off / maxS) or 0
    img("ark_cr_sb_thumb", P2.sbThumb.x, P2.sbThumb.y + frac * P2.sbThumb.course, P2.sbThumb.w, P2.sbThumb.h)
    -- sliders sourcils / mâchoire
    for _, s in ipairs(P2_CURSEURS) do
        local crans = CR[s[1]]
        img("ark_cr_piste_mini", P2.pisteMini.x, s[2] - 1.5, P2.pisteMini.w, P2.pisteMini.h)
        local cx = sliderX(P2.pisteMini.x, P2.pisteMini.w, Pos(s[1]), crans)
        img("ark_cr_curseur_mini", cx - P2.curMini.w / 2, s[2] - P2.curMini.h / 2, P2.curMini.w, P2.curMini.h)
        draw.SimpleText(LBL[s[1]], "ArkCr_Val", X(P2.pisteMini.x + P2.pisteMini.w),
            Y(s[2] - VAL_DECALE), C_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end

-- ---------- étape 3 : l'iris ----------
--
-- Les 25 « pupilles » étaient une seule image repeinte 25 fois — mesuré, profil
-- radial identique au pixel près. Elles sont remplacées par l'atlas d'ARK_YEUX :
-- cinq tailles d'iris, cinq tailles de pupille, et une couleur libre par œil.
--
-- Le titre « Pupilles » peint dans le panneau surmonte désormais les dix
-- raccourcis de couleur ; le reste se règle dans les deux cents points libres
-- sous « Nez », que le panneau laisse vides.
--
-- Les fonctions d'entrée sont posées sur la table GLOBALE ArkCreator : les
-- fermetures d'ArkCreator.Open frôlent les 60 upvalues de LuaJIT.

local function oCle(c) return "o" .. (D.oeilSlot or 1) .. c end

local function oRGB(slot)
    if not ARK_YEUX then return 255, 255, 255 end
    slot = slot or D.oeilSlot or 1
    local p = "o" .. slot
    return ARK_YEUX.HSVversRGB(D[p .. "h"] or 0,
        (D[p .. "s"] or 0) / 100, (D[p .. "v"] or 100) / 100)
end

-- Les teintes de la barre de teinte ne bougent jamais : on les fabrique une
-- fois, en nombres bruts, pour ne rien allouer par image.
local YB_N = 48
local YHUES = {}

local function PreparerYHues()
    if YHUES[1] or not ARK_YEUX then return end
    for i = 0, YB_N - 1 do
        local r, g, b = ARK_YEUX.HSVversRGB(i / YB_N * 360, 1, 1)
        YHUES[i * 3 + 1], YHUES[i * 3 + 2], YHUES[i * 3 + 3] = r, g, b
    end
end

function ArkCreator._MajYeuxLabels()
    if not ARK_YEUX then return end
    LBL.yTeinte  = ARK_YEUX.NomTeinte(oRGB())
    LBL.iris     = (D.iris or 3) .. "/" .. #ARK_YEUX.IRIS
    LBL.pupille  = (D.pupille or 3) .. "/" .. #ARK_YEUX.PUPILLE
    LBL.yForme   = ARK_YEUX.NomForme and ARK_YEUX.NomForme(D[oCle("f")]) or "Normal"
end

-- Le réglage envoyé à l'aperçu et au serveur.
function ArkCreator._Yeux()
    if not ARK_YEUX then return nil end
    local g1, g2, g3 = oRGB(1)
    local d1, d2, d3 = oRGB(2)
    return { i = D.iris or 3, p = D.pupille or 3, g = { g1, g2, g3 }, d = { d1, d2, d3 },
             fg = D.o1f or 0, fd = D.o2f or 0 }
end

local function oSet(champ, v, lo, hi)
    local cle = oCle(champ)
    v = math.Clamp(math.Round(v), lo, hi)
    if D[cle] == v then return end
    D[cle] = v
    previewDirty = true
    ArkCreator._MajYeuxLabels()
end

local function oTeinteDepuis(r, g, b)
    if not ARK_YEUX then return end
    local p = "o" .. (D.oeilSlot or 1)
    local h, s, v = ARK_YEUX.RGBversHSV(r, g, b)
    D[p .. "h"], D[p .. "s"], D[p .. "v"] = math.Round(h), math.Round(s * 100), math.Round(v * 100)
    previewDirty = true
    ArkCreator._MajYeuxLabels()
end

function ArkCreator._YeuxClic(id, mx, my)
    if not ARK_YEUX then return false end
    if id == "yOng1" or id == "yOng2" then
        Snd("click")
        D.oeilSlot = (id == "yOng1") and 1 or 2
        ArkCreator._MajYeuxLabels()
        return true
    end
    if id == "yH" or id == "yS" or id == "yV" or id == "yIris" or id == "yPupille" then
        drag = id
        return true
    end
    -- l'oeil particulier : moitie gauche = precedent, moitie droite = suivant
    if id == "yForme" then
        local n = ARK_YEUX.FORMES and #ARK_YEUX.FORMES or 0
        if n == 0 then return true end
        local pas = (mx < X(P3.forme.x + P3.forme.w / 2)) and -1 or 1
        local cle = oCle("f")
        D[cle] = ((D[cle] or 0) + pas) % (n + 1)
        Snd("click")
        previewDirty = true
        ArkCreator._MajYeuxLabels()
        return true
    end
    local n = string.match(id or "", "^yTeinte(%d+)$")
    if n then
        Snd("click")
        local t = ARK_YEUX.Teinte(tonumber(n))
        oTeinteDepuis(t.r, t.g, t.b)
        return true
    end
    return false
end

function ArkCreator._YeuxGlisse(quoi, mx, my)
    if not ARK_YEUX then return false end
    if quoi == "yH" or quoi == "yS" or quoi == "yV" then
        local ba = (quoi == "yH") and P3.barreH or (quoi == "yS") and P3.barreS or P3.barreV
        local f = math.Clamp((mx - X(ba.x)) / L(ba.w), 0, 1)
        if quoi == "yH" then oSet("h", f * 359, 0, 359)
        else oSet(string.lower(string.sub(quoi, 2)), f * 100, 0, 100) end
        return true
    elseif quoi == "yIris" or quoi == "yPupille" then
        local pi = (quoi == "yIris") and P3.iris or P3.pupille
        local n = (quoi == "yIris") and #ARK_YEUX.IRIS or #ARK_YEUX.PUPILLE
        local cle = (quoi == "yIris") and "iris" or "pupille"
        local v = math.Clamp(math.Round(1 + (mx - X(pi.x)) / L(pi.w) * (n - 1)), 1, n)
        if D[cle] ~= v then
            D[cle] = v
            previewDirty = true
            ArkCreator._MajYeuxLabels()
        end
        return true
    end
    return false
end

function ArkCreator._YeuxReset()
    PreparerYHues()
    ArkCreator._MajYeuxLabels()
end

-- Une bande de couleur : YB_N tranches pleines. Même idiome que l'étape 4.
local function drawBandeY(ba, quoi, h, s, v)
    local pas = ba.w / YB_N
    for i = 0, YB_N - 1 do
        local r, g, b
        if quoi == "h" then
            r, g, b = YHUES[i * 3 + 1], YHUES[i * 3 + 2], YHUES[i * 3 + 3]
        elseif quoi == "s" then
            r, g, b = ARK_YEUX.HSVversRGB(h, i / (YB_N - 1), v)
        else
            r, g, b = ARK_YEUX.HSVversRGB(h, s, i / (YB_N - 1))
        end
        surface.SetDrawColor(r, g, b, 255)
        surface.DrawRect(X(ba.x + i * pas), Y(ba.y), math.max(1, L(pas) + 1), L(ba.h))
    end
    local f = (quoi == "h") and (h / 359) or (quoi == "s") and s or v
    local cx = ba.x + f * ba.w
    surface.SetDrawColor(0, 0, 0, 210)
    surface.DrawRect(X(cx - 2.5), Y(ba.y - 4), L(5), L(ba.h + 8))
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawRect(X(cx - 1.5), Y(ba.y - 3), L(3), L(ba.h + 6))
end

local function drawYeux()
    if not ARK_YEUX then return end
    PreparerYHues()

    local slot = D.oeilSlot or 1
    local tr, tg, tb = oRGB()
    local h  = D[oCle("h")] or 0
    local sa = (D[oCle("s")] or 0) / 100
    local va = (D[oCle("v")] or 100) / 100

    -- Les dix raccourcis, sous le titre « Pupilles » peint dans le panneau.
    local sw = P3.teinte
    for i = 1, #ARK_YEUX.TEINTES do
        local t = ARK_YEUX.Teinte(i)
        local cx = sw.x + (i - 1) * sw.pas
        if t.r == tr and t.g == tg and t.b == tb then
            surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 255)
            surface.DrawRect(X(cx - 2), Y(sw.y - 2), L(sw.w + 4), L(sw.h + 4))
        end
        surface.SetDrawColor(t.r, t.g, t.b, 255)
        surface.DrawRect(X(cx), Y(sw.y), L(sw.w), L(sw.h))
    end

    -- Les deux yeux, en aperçu, à droite des raccourcis.
    for i = 1, 2 do
        local r, g, b = oRGB(i)
        local ax = P3.apercu.x + (i - 1) * P3.apercu.pas
        surface.SetDrawColor(255, 255, 255, (slot == i) and 255 or 60)
        surface.DrawRect(X(ax - 1), Y(P3.apercu.y - 1), L(P3.apercu.w + 2), L(P3.apercu.h + 2))
        surface.SetDrawColor(r, g, b, 255)
        surface.DrawRect(X(ax), Y(P3.apercu.y), L(P3.apercu.w), L(P3.apercu.h))
    end
    draw.SimpleText(LBL.yTeinte or "", "ArkCr_Val", X(P3.apercu.x - 10), Y(P3.apercu.y + 3),
        C_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

    -- Quel œil on règle.
    local og = P3.onglet
    for i = 1, 2 do
        local ox = og.x + (i - 1) * og.pas
        local sel = (slot == i)
        local hv  = hoverAmt["yOng" .. i] or 0
        surface.SetDrawColor(255, 255, 255, sel and 30 or (10 + 14 * hv))
        surface.DrawRect(X(ox), Y(og.y), L(og.w), L(og.h))
        if sel then
            surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 200)
            surface.DrawRect(X(ox), Y(og.y + og.h - 2), L(og.w), math.max(1, L(2)))
        end
        draw.SimpleText((i == 1) and "Oeil gauche" or "Oeil droit", "ArkCr_Lbl",
            X(ox + og.w / 2), Y(og.y + og.h / 2 - 1),
            sel and C_GOLD or C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    drawBandeY(P3.barreH, "h", h, sa, va)
    drawBandeY(P3.barreS, "s", h, sa, va)
    drawBandeY(P3.barreV, "v", h, sa, va)

    -- Taille de l'iris et de la pupille, côte à côte.
    for _, b in ipairs({ { P3.iris, "Iris", "iris", #ARK_YEUX.IRIS },
                         { P3.pupille, "Pupille", "pupille", #ARK_YEUX.PUPILLE } }) do
        local pi, titre, cle, n = b[1], b[2], b[3], b[4]
        draw.SimpleText(titre, "ArkCr_Lbl", X(pi.x), Y(P3.tailleLbl),
            C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(LBL[cle] or "", "ArkCr_Val", X(pi.x + pi.w), Y(P3.tailleLbl + 3),
            C_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        img("ark_cr_piste_mini", pi.x, pi.y - 1.5, pi.w, 3)
        local f = ((D[cle] or 3) - 1) / math.max(1, n - 1)
        img("ark_cr_curseur_mini", pi.x + f * pi.w - 17.5, pi.y - 17.75, 35, 35.5)
    end

    -- L'oeil particulier de l'oeil ouvert : « <  Voilé  > ».
    local fo = P3.forme
    draw.SimpleText("Forme", "ArkCr_Lbl", X(fo.x), Y(P3.tailleLbl), C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    local hf = hoverAmt.yForme or 0
    surface.SetDrawColor(255, 255, 255, 10 + 14 * hf)
    surface.DrawRect(X(fo.x), Y(fo.y - 13), L(fo.w), L(26))
    local fc = ((D[oCle("f")] or 0) > 0) and C_GOLD or C_TXT
    draw.SimpleText("<", "ArkCr_Val", X(fo.x + 9), Y(fo.y), C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(">", "ArkCr_Val", X(fo.x + fo.w - 9), Y(fo.y), C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(LBL.yForme or "Normal", "ArkCr_Val", X(fo.x + fo.w / 2), Y(fo.y), fc,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- ---------- dessin : étape 3 ----------
--
-- LE BANDEAU N'EXISTE PAS SUR TOUTES LES COIFFURES. 86 des 184 coupes n'ont ni
-- bande de tissu ni plaque dans leur maillage : le curseur de couleur n'y change
-- rien du tout, et jusqu'ici rien ne le disait — le joueur réglait dans le vide.
--
-- Le résultat est mémorisé sur la coupe et le sexe : la question se pose à
-- chaque image, la réponse ne change qu'au changement de coiffure.
local bandC, bandS, bandOK = -1, "", true

local function BandeauUtile()
    if D.cheveux ~= bandC or D.sexe ~= bandS then
        bandC, bandS = D.cheveux, D.sexe
        bandOK = (not CAT or not CAT.PorteBandeau)
            or CAT.PorteBandeau(CAT.CoiffureGlobale(D.cheveux, D.sexe))
    end
    return bandOK
end

function ArkCreator._BandeauUtile() return BandeauUtile() end

function ArkCreator._ChangerVisage(direction)
    if D.sexe ~= "femme" or not ARK_FACE then return end
    local current = ARK_FACE.ById[D.facePreset]
    local index = ((current and current.group or 0) + direction) % (#ARK_FACE.Presets + 1)
    local preset = ARK_FACE.Presets[index]
    D.facePreset = preset and preset.id or ""
    if preset then
        for _, category in ipairs({ "yeux", "sourcils", "machoire", "nez" }) do
            D[category] = CAT.IndexMorph(category, D.sexe, preset.flexes)
        end
    end
    MajTousLabels()
    previewDirty = true
    Snd("click")
end

local function drawEtape3()
    if ArkCreator._TraitsActive() then ArkCreator._TraitsDessiner() return end
    img("ark_cr_panel_visage", P3.panel.x, P3.panel.y, P3.panel.w, P3.panel.h)
    ArkCreator._TraitsOnglets()
    drawYeux()
    if D.sexe == "femme" and ARK_FACE then
        local preset = ARK_FACE.ById[D.facePreset]
        draw.RoundedBox(5, X(1304), Y(255), X(480), Y(24), C_INK)
        draw.SimpleText("<", "ArkCr_Val", X(1324), Y(267), C_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Visage · " .. (preset and preset.name or "Classique"), "ArkCr_Val",
            X(1544), Y(267), C_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(">", "ArkCr_Val", X(1764), Y(267), C_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    for _, s in ipairs({ { "yeux", P3.yeux.y }, { "nez", P3.nez.y } }) do
        local crans = CR[s[1]]
        img("ark_cr_piste", P3.piste.x, s[2] - 4.25, P3.piste.w, 8.5)
        local cx = sliderX(P3.piste.x, P3.piste.w, Pos(s[1]), crans)
        img("ark_cr_curseur", cx - 23.25, s[2] - 24.5, 46.5, 49)
        draw.SimpleText(LBL[s[1]], "ArkCr_Val", X(P3.piste.x + P3.piste.w),
            Y(s[2] - VAL_DECALE - 6), C_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    local co = P3.coul
    local nbb = math.min(CR.bandeau, VIG_BANDEAU)
    local off = Defilement("bandeau")
    local utile = BandeauUtile()
    local aB = utile and 255 or 70
    if not utile then
        draw.SimpleText("cette coiffure n'en porte pas", "ArkCr_Val",
            X(co.x + co.vw), Y(co.y - 30), C_PLACE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    end
    render.SetScissorRect(X(co.x), Y(co.y - 14), X(co.x + co.vw), Y(co.y + 70), true)
    for i = 1, nbb do
        local cx = co.x + (i - 1) * co.pas - off
        if cx + co.w > co.x - 10 and cx < co.x + co.vw + 10 then
            if D.bandeau == i and utile and not D.bandLibre then
                imgC(NOM_BANDEAU[i], cx - 4, co.y - 2, co.w + 8, co.h + 8, C_GOLD.r, C_GOLD.g, C_GOLD.b, 130)
            end
            img(NOM_BANDEAU[i], cx, co.y + 2, co.w, co.h, aB)
        end
    end

    -- LA ONZIEME CASE EST LA COULEUR LIBRE, comme la vingt-huitieme des deux
    -- bandes de pilosite. Les dix tissus livres sont des aplats : une teinte
    -- reglee au nuancier y rend exactement la meme chose.
    local cxl = co.x + nbb * co.pas - off
    if cxl + co.w > co.x - 10 and cxl < co.x + co.vw + 10 then
        local r, g, b = ArkCreator._NuancierRGB("band")
        if D.bandLibre and utile then
            surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 220)
            surface.DrawRect(X(cxl - 4), Y(co.y - 2), L(co.w + 8), L(co.h + 8))
        else
            surface.SetDrawColor(255, 255, 255, utile and 70 or 24)
            surface.DrawRect(X(cxl - 1), Y(co.y + 1), L(co.w + 2), L(co.h + 2))
        end
        surface.SetDrawColor(r, g, b, aB)
        surface.DrawRect(X(cxl), Y(co.y + 2), L(co.w), L(co.h))
        -- Sur une coiffure sans bande de tissu, le « + » s'eteint comme le
        -- reste : il etait le seul element a garder l'air vivant, et c'est
        -- exactement celui sur lequel on cliquait pour s'entendre repondre non.
        draw.SimpleText("+", "ArkCr_Lbl", X(cxl + co.w / 2), Y(co.y + 2 + co.h / 2),
            utile and (((r * 299 + g * 587 + b * 114) / 255000 > 0.55)
                and C_PLUS_SOMBRE or C_PLUS_CLAIR) or C_PLACE,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    surface.SetDrawColor(255, 255, 255, 216)
    surface.DrawRect(X(P3.coulBar.x), Y(P3.coulBar.y), L(P3.coulBar.w), math.max(1, L(1.48)))
    local maxC = math.max(0, (nbb + 1) * co.pas - co.vw)
    local fc = maxC > 0 and (off / maxC) or 0
    surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 255)
    draw.NoTexture()
    surface.DrawTexturedRectRotated(X(P3.coulBar.x + fc * P3.coulBar.w), Y(P3.coulBar.y + 0.74), L(8), L(8), 45)
end

-- ---------- étape 4 : les marques ----------
--
-- Huit emplacements, quatre familles. Chaque
-- emplacement porte ce qu'on veut — une balafre, un sceau, des taches de
-- rousseur — avec quatre réglages : où, quelle taille, quelle inclinaison,
-- quelle couleur.
--
-- Le pavé de position porte LE DÉPLIAGE RÉEL DU VISAGE en fond
-- (ark_cr_uvface, relevé sur les UV du maillage). Sans lui on placerait une
-- marque à l'aveugle : la plaque de peau du modèle est uniforme, pas un pixel
-- de détail n'y est peint, il n'y a rien pour se repérer.
--
-- Les fonctions d'entrée sont posées sur la table GLOBALE ArkCreator : les
-- fermetures d'ArkCreator.Open frôlent les 60 upvalues de LuaJIT.

local scrollMarque = 0

local function mqCle(c) return "m" .. (D.marqueSlot or 1) .. c end
-- Bornee aux onglets montres : une planche absente ouvrirait une grille vide.
local function mqFam() return math.min(D.famille or 1, ARK_MARQUES and ARK_MARQUES.NbFamilles() or 1) end

local function mqListe()
    if not ARK_MARQUES then return nil end
    return ARK_MARQUES.Famille(mqFam()).liste
end

local function mqTotal()
    local l = mqListe()
    return l and #l or 0
end

-- LA COULEUR SUIT LE JOUEUR, PAS LA MARQUE. Une fois qu'il en a réglé une, elle
-- vaut pour la suivante et pour les autres emplacements : on ne va pas lui
-- faire retrouver son brun à chaque changement d'avis sur la forme. La teinte
-- du catalogue ne sert qu'à la toute première pose.
local dernH, dernS, dernV

local function mqRGB()
    if not ARK_MARQUES then return 255, 255, 255 end
    return ARK_MARQUES.HSVversRGB(D[mqCle("h")] or 0,
        (D[mqCle("s")] or 0) / 100, (D[mqCle("v")] or 100) / 100)
end

-- Les teintes de la barre de teinte ne bougent jamais : on les fabrique une
-- fois, en nombres bruts, pour ne rien allouer par image.
local BANDE_N = 48
local HUES = {}

local function PreparerHues()
    if HUES[1] or not ARK_MARQUES then return end
    for i = 0, BANDE_N - 1 do
        local r, g, b = ARK_MARQUES.HSVversRGB(i / BANDE_N * 360, 1, 1)
        HUES[i * 3 + 1], HUES[i * 3 + 2], HUES[i * 3 + 3] = r, g, b
    end
end

function ArkCreator._MajMarqueLabels()
    if not ARK_MARQUES then return end
    local id = D[mqCle("id")] or 0
    local cat = ARK_MARQUES.Entree(D[mqCle("f")] or 1, id)
    LBL.mqNom    = cat and cat.nom or "Aucune"
    LBL.mqTaille = (D[mqCle("t")] or 0) .. " px"
    LBL.mqAngle  = (D[mqCle("a")] or 0) .. "°"
    LBL.mqTeinte = ARK_MARQUES.NomTeinte(mqRGB())
end

-- La liste envoyée à l'aperçu et au serveur. Un emplacement à l'identifiant 0
-- n'existe pas : il ne part pas.
function ArkCreator._MarquesListe()
    local out = {}
    if not ARK_MARQUES then return out end
    for i = 1, ARK_MARQUES.NB_MARQUES do
        local id = D["m" .. i .. "id"] or 0
        if id > 0 then
            local r, g, b = ARK_MARQUES.HSVversRGB(D["m" .. i .. "h"] or 0,
                (D["m" .. i .. "s"] or 0) / 100, (D["m" .. i .. "v"] or 100) / 100)
            out[#out + 1] = {
                f      = D["m" .. i .. "f"] or 1,
                id     = id,
                x      = D["m" .. i .. "x"],
                y      = D["m" .. i .. "y"],
                taille = D["m" .. i .. "t"],
                angle  = D["m" .. i .. "a"],
                r = r, g = g, b = b,
            }
        end
    end
    return out
end

-- La teinte d'un detail multiplie la peau : elle ne vaut rien pour un tatouage,
-- et celle d'un tatouage ne vaut rien pour un grain de beaute.
function ArkCreator._MqPeau() return ARK_MARQUES.Famille(D[mqCle("f")] or 1).peau end

local function mqMemoriser()
    if ArkCreator._MqPeau() then return end
    dernH, dernS, dernV = D[mqCle("h")], D[mqCle("s")], D[mqCle("v")]
end

local function mqSet(champ, v, lo, hi, arrondi)
    local cle = mqCle(champ)
    if arrondi then v = math.Round(v) end
    v = math.Clamp(v, lo, hi)
    if D[cle] == v then return end
    D[cle] = v
    if champ == "h" or champ == "s" or champ == "v" then mqMemoriser() end
    previewDirty = true
    ArkCreator._MajMarqueLabels()
end

local function mqTeinteDepuis(r, g, b)
    if not ARK_MARQUES then return end
    local p = "m" .. (D.marqueSlot or 1)
    local h, s, v = ARK_MARQUES.RGBversHSV(r, g, b)
    D[p .. "h"] = math.Round(h)
    D[p .. "s"] = math.Round(s * 100)
    D[p .. "v"] = math.Round(v * 100)
    mqMemoriser()
    previewDirty = true
    ArkCreator._MajMarqueLabels()
end

-- Poser une marque remet ses réglages à neuf. La teinte du catalogue ne sert
-- qu'à la première : elle sait qu'un dessin déjà coloré veut du nacre, une
-- balafre blanche de la chair, un tatouage de l'encre.
local function mqChoisir(id)
    local p = "m" .. (D.marqueSlot or 1)
    local f = mqFam()
    if D[p .. "id"] == id and D[p .. "f"] == f then return end
    D[p .. "id"] = id
    D[p .. "f"]  = f
    if id > 0 and ARK_MARQUES then
        local cat = ARK_MARQUES.Entree(f, id)
        D[p .. "x"] = cat and cat.x or 0.5
        D[p .. "y"] = cat and cat.y or 0.5
        D[p .. "t"] = cat and cat.t or ARK_MARQUES.TAILLE_DEF
        D[p .. "a"] = 0
        if cat and cat.r then
            mqTeinteDepuis(cat.r, cat.g, cat.b)
        elseif dernH then
            D[p .. "h"], D[p .. "s"], D[p .. "v"] = dernH, dernS, dernV
        else
            local t = ARK_MARQUES.Teinte(cat and cat.teinte or 3)
            mqTeinteDepuis(t.r, t.g, t.b)
        end
    end
    previewDirty = true
    ArkCreator._MajMarqueLabels()
end

-- La case survolée dans la grille, en tenant compte du défilement AFFICHÉ :
-- pendant que la grille glisse, le joueur clique sur ce qu'il voit.
local function mqCase(mx, my)
    local g = P4.grille
    local col = math.floor((mx - X(g.x)) / L(g.pas))
    local lig = math.floor((my - Y(g.y) + L(Defilement("marque"))) / L(g.pas))
    if col < 0 or col >= g.cols or lig < 0 then return nil end
    local i = lig * g.cols + col
    if i < 0 or i > mqTotal() then return nil end
    return i
end

-- MIROIR : la marque ouverte, reposee de l'autre cote du visage (position et
-- inclinaison renversees, meme taille, meme couleur) dans le premier
-- emplacement libre, qui devient l'emplacement ouvert. Une marque qui a son
-- pendant au catalogue (patte d'oie droite / gauche) prend le pendant.
-- Plus de place : un son de refus, rien d'autre.
function ArkCreator._MarqueMiroir()
    if not ARK_MARQUES then return end
    local p = "m" .. (D.marqueSlot or 1)
    local id = D[p .. "id"] or 0
    if id <= 0 then return end
    local libre
    for i = 1, ARK_MARQUES.NB_MARQUES do
        if (D["m" .. i .. "id"] or 0) == 0 then libre = i break end
    end
    if not libre then Snd("back") return end
    local q, f = "m" .. libre, D[p .. "f"] or 1
    D[q .. "id"] = ARK_MARQUES.Pendant(f, id)
    D[q .. "f"]  = f
    D[q .. "x"]  = 1 - (D[p .. "x"] or 0.5)
    D[q .. "y"]  = D[p .. "y"] or 0.5
    D[q .. "t"]  = D[p .. "t"] or ARK_MARQUES.TAILLE_DEF
    D[q .. "a"]  = (360 - (D[p .. "a"] or 0)) % 360
    D[q .. "h"], D[q .. "s"], D[q .. "v"] = D[p .. "h"], D[p .. "s"], D[p .. "v"]
    D.marqueSlot = libre
    Snd("click")
    previewDirty = true
    ArkCreator._MajMarqueLabels()
end

function ArkCreator._MarqueClic(id, mx, my)
    if not ARK_MARQUES then return false end

    local n = string.match(id or "", "^mqOng(%d+)$")
    if n then
        Snd("click")
        D.marqueSlot = math.Clamp(tonumber(n), 1, ARK_MARQUES.NB_MARQUES)
        -- La grille se met sur la famille de la marque qu'on vient d'ouvrir :
        -- c'est celle qu'on veut voir pour la changer.
        D.famille = D[mqCle("f")] or 1
        scrollMarque = 0
        ArkCreator._PoserDefile("marque", 0)
        ArkCreator._MajMarqueLabels()
        return true
    end
    local fam = string.match(id or "", "^mqFam(%d)$")
    if fam then
        Snd("click")
        D.famille = math.Clamp(tonumber(fam), 1, ARK_MARQUES.NbFamilles())
        scrollMarque = 0
        ArkCreator._PoserDefile("marque", 0)
        return true
    end
    if id == "mqGrille" then
        local i = mqCase(mx, my)
        if i then Snd("click") mqChoisir(i) end
        return true
    end
    if id == "mqBar" then drag = "mqBar" return true end
    if id == "mqPave" or id == "mqTaille" or id == "mqAngle"
       or id == "mqH" or id == "mqS" or id == "mqV" then
        drag = id
        return true
    end
    if id == "mqRetirer" then
        if (D[mqCle("id")] or 0) > 0 then Snd("back") mqChoisir(0) end
        return true
    end
    if id == "mqMiroir" then
        if (D[mqCle("id")] or 0) > 0 then ArkCreator._MarqueMiroir() end
        return true
    end
    local t = string.match(id or "", "^mqTeinte(%d)$")
    if t then
        Snd("click")
        local c = ARK_MARQUES.Teinte(tonumber(t))
        mqTeinteDepuis(c.r, c.g, c.b)
        return true
    end
    return false
end

function ArkCreator._MarqueGlisse(quoi, mx, my)
    if not ARK_MARQUES then return false end
    if quoi == "mqPave" then
        local pv = P4.pave
        mqSet("x", (mx - X(pv.x)) / L(pv.w), 0, 1)
        mqSet("y", (my - Y(pv.y)) / L(pv.h), 0, 1)
        return true
    elseif quoi == "mqTaille" then
        local pi = P4.taillePiste
        local f = math.Clamp((mx - X(pi.x)) / L(pi.w), 0, 1)
        mqSet("t", ARK_MARQUES.TAILLE_MIN
            + f * (ARK_MARQUES.TAILLE_MAX - ARK_MARQUES.TAILLE_MIN),
            ARK_MARQUES.TAILLE_MIN, ARK_MARQUES.TAILLE_MAX, true)
        return true
    elseif quoi == "mqAngle" then
        local pi = P4.anglPiste
        mqSet("a", math.Clamp((mx - X(pi.x)) / L(pi.w), 0, 1) * 359, 0, 359, true)
        return true
    elseif quoi == "mqH" or quoi == "mqS" or quoi == "mqV" then
        local ba = (quoi == "mqH") and P4.barreH or (quoi == "mqS") and P4.barreS or P4.barreV
        local f = math.Clamp((mx - X(ba.x)) / L(ba.w), 0, 1)
        if quoi == "mqH" then mqSet("h", f * 359, 0, 359, true)
        else mqSet(string.lower(string.sub(quoi, 3)), f * 100, 0, 100, true) end
        return true
    elseif quoi == "mqBar" then
        scrollMarque = math.Clamp((my - Y(P4.sb.y)) / L(P4.sb.h), 0, 1)
            * ArkCreator._MaxDefile("marque")
        return true
    end
    return false
end

function ArkCreator._MarqueMolette(id, delta)
    if id ~= "mqGrille" and id ~= "mqBar" then return false end
    scrollMarque = math.Clamp(scrollMarque - delta * P4.grille.pas, 0,
        ArkCreator._MaxDefile("marque"))
    return true
end

function ArkCreator._MarqueTotal() return mqTotal() end

function ArkCreator._MarqueRetenir(h, s, v)
    dernH, dernS, dernV = h, s, v
end

function ArkCreator._MarqueReset(garderTeinte)
    scrollMarque = 0
    ArkCreator._PoserDefile("marque", 0)
    -- Personnage neuf : on repart sans couleur retenue, pour que la premiere
    -- marque posee recoive la teinte que son image demande. En RETOUCHE, la
    -- couleur deja portee vient d'etre reprise par _MarqueRetenir : l'effacer
    -- ici ferait repartir chaque nouvelle marque sur celle du catalogue.
    if not garderTeinte then dernH, dernS, dernV = nil, nil, nil end
    PreparerHues()
    ArkCreator._MajMarqueLabels()
end

local PAVE_POLY = { {}, {}, {}, {} }

-- Une bande de couleur : BANDE_N tranches pleines. Les dégradés du jeu ont un
-- sens qui dépend du nom du matériau, et une bande inversée ne se voit qu'en
-- jeu ; des tranches se calculent, donc se vérifient.
local function drawBande(ba, quoi, h, s, v, actif)
    local pas = ba.w / BANDE_N
    for i = 0, BANDE_N - 1 do
        local r, g, b
        if quoi == "h" then
            r, g, b = HUES[i * 3 + 1], HUES[i * 3 + 2], HUES[i * 3 + 3]
        elseif quoi == "s" then
            r, g, b = ARK_MARQUES.HSVversRGB(h, i / (BANDE_N - 1), v)
        else
            r, g, b = ARK_MARQUES.HSVversRGB(h, s, i / (BANDE_N - 1))
        end
        surface.SetDrawColor(r, g, b, actif and 255 or 90)
        surface.DrawRect(X(ba.x + i * pas), Y(ba.y), math.max(1, L(pas) + 1), L(ba.h))
    end
    local f = (quoi == "h") and (h / 359) or (quoi == "s") and s or v
    local cx = ba.x + f * ba.w
    surface.SetDrawColor(0, 0, 0, 210)
    surface.DrawRect(X(cx - 2.5), Y(ba.y - 4), L(5), L(ba.h + 8))
    surface.SetDrawColor(255, 255, 255, actif and 255 or 120)
    surface.DrawRect(X(cx - 1.5), Y(ba.y - 3), L(3), L(ba.h + 6))
end

-- Un onglet : même dessin pour les familles et pour les emplacements.
local function drawOnglet(x, y, w, h, titre, sel, cle, pose)
    local hv = hoverAmt[cle] or 0
    surface.SetDrawColor(255, 255, 255, sel and 30 or (10 + 14 * hv))
    surface.DrawRect(X(x), Y(y), L(w), L(h))
    if sel then
        surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 200)
        surface.DrawRect(X(x), Y(y + h - 2), L(w), math.max(1, L(2)))
    end
    draw.SimpleText(titre, "ArkCr_Lbl", X(x + w / 2), Y(y + h / 2 - 1),
        sel and C_GOLD or (pose and C_TXT or C_PLACE), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- La carnation choisie, en 0-255 : le fond des vignettes de details. Relue
-- seulement quand elle change.
function ArkCreator._FondPeau()
    if ArkCreator._fondPeauDe ~= D.peau then
        ArkCreator._fondPeauDe = D.peau
        local v = _G.ARK_ToVector and _G.ARK_ToVector(CAT.Pick(CAT.Peau, D.peau)) or Vector(0.9, 0.75, 0.62)
        ArkCreator._fondR, ArkCreator._fondG, ArkCreator._fondB = v.x * 255, v.y * 255, v.z * 255
    end
    return ArkCreator._fondR, ArkCreator._fondG, ArkCreator._fondB
end

local function drawEtape4()
    img("ark_cr_panel_cicatrice", P4.panel.x, P4.panel.y, P4.panel.w, P4.panel.h)
    if ArkCreator._CorpsDessiner() then return end
    if not ARK_MARQUES then return end
    PreparerHues()

    local slot = D.marqueSlot or 1
    local mid  = D[mqCle("id")] or 0
    local tr, tg, tb = mqRGB()
    local h  = D[mqCle("h")] or 0
    local sa = (D[mqCle("s")] or 0) / 100
    local va = (D[mqCle("v")] or 100) / 100

    -- ── les familles ──
    local fg = P4.famille
    for i = 1, ARK_MARQUES.NbFamilles() do
        drawOnglet(fg.x + (i - 1) * fg.pas, fg.y, fg.w, fg.h,
            ARK_MARQUES.FAMILLES[i].nom, mqFam() == i, "mqFam" .. i, true)
    end

    -- ── les emplacements : clair quand il porte une marque ──
    local og = P4.onglet
    for i = 1, ARK_MARQUES.NB_MARQUES do
        drawOnglet(og.x + (i - 1) * og.pas, og.y, og.w, og.h,
            og.noms[i], slot == i, "mqOng" .. i, (D["m" .. i .. "id"] or 0) > 0)
    end

    -- ── la grille de vignettes ──
    local g   = P4.grille
    local off = Defilement("marque")
    local fam = ARK_MARQUES.Famille(mqFam())
    local mat = M(fam.img)
    local pr, pg, pb
    if fam.peau then pr, pg, pb = ArkCreator._FondPeau() end
    local premiere = math.max(0, math.floor(off / g.pas))
    render.SetScissorRect(X(g.x), Y(g.y), X(g.x + g.cols * g.pas), Y(g.y + g.rows * g.pas), true)
    for lig = premiere, premiere + g.rows do
        for col = 0, g.cols - 1 do
            local i = lig * g.cols + col
            if i > mqTotal() then break end
            local cx = g.x + col * g.pas
            local cy = g.y + lig * g.pas - off
            if mid == i and (D[mqCle("f")] or 1) == mqFam() then
                imgC("ark_cr_slot_hair", cx - 4, cy - 4, g.vw + 8, g.vh + 8,
                    C_GOLD.r, C_GOLD.g, C_GOLD.b, 130)
            end
            img("ark_cr_slot_hair", cx, cy, g.vw, g.vh)
            if i == 0 then
                -- Un trait d'union, pas un cadratin : les polices du panneau
                -- sont des fontes de titrage, et un glyphe absent se dessine
                -- en carre vide.
                draw.SimpleText("-", "ArkCr_Lbl", X(cx + g.vw / 2), Y(cy + g.vh / 2),
                    C_PLACE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                local u0, v0, u1, v1 = ARK_MARQUES.CelluleUV(mqFam(), i)
                if pr then
                    -- Sur la peau du personnage, a la teinte que le detail y prendra.
                    local c = fam.liste[i]
                    surface.SetDrawColor(pr, pg, pb, 255)
                    surface.DrawRect(X(cx + 4), Y(cy + 4), L(g.vw - 8), L(g.vh - 8))
                    surface.SetDrawColor(pr * c.r / 255, pg * c.g / 255, pb * c.b / 255, 255)
                else
                    surface.SetDrawColor(tr, tg, tb, 255)
                end
                surface.SetMaterial(mat)
                surface.DrawTexturedRectUV(X(cx + 4), Y(cy + 4), L(g.vw - 8), L(g.vh - 8),
                    u0, v0, u1, v1)
            end
        end
    end
    render.SetScissorRect(0, 0, 0, 0, false)

    img("ark_cr_sb_back", P4.sb.x, P4.sb.y, P4.sb.w, P4.sb.h)
    local maxV = ArkCreator._MaxDefile("marque")
    local fv = maxV > 0 and math.Clamp(off / maxV, 0, 1) or 0
    local th = P4.sb.h * (g.rows * g.pas) / math.max(1, math.ceil((mqTotal() + 1) / g.cols) * g.pas)
    surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 230)
    surface.DrawRect(X(P4.sb.x), Y(P4.sb.y + fv * (P4.sb.h - th)), L(P4.sb.w), L(th))

    -- ── le pavé de position ──
    local pv = P4.pave
    img("ark_cr_uvface", pv.x, pv.y, pv.w, pv.h, 70)
    surface.SetDrawColor(255, 255, 255, 45)
    surface.DrawOutlinedRect(X(pv.x), Y(pv.y), L(pv.w), L(pv.h), math.max(1, L(1.4)))

    if mid > 0 then
        local Z = ARK_MARQUES.ZONE
        local ech = pv.w / Z.w
        local px = pv.x + (D[mqCle("x")] or 0.5) * pv.w
        local py = pv.y + (D[mqCle("y")] or 0.5) * pv.h
        local cat = ARK_MARQUES.Entree(D[mqCle("f")] or 1, mid)
        ARK_MARQUES.Coins(cat, D[mqCle("t")] or 62, D[mqCle("a")] or 0, px, py, ech, PAVE_POLY)
        for k = 1, 4 do
            local vtx = PAVE_POLY[k]
            vtx.x, vtx.y = X(vtx.x), Y(vtx.y)
        end
        -- Même découpe que la cuisson : ce qui déborderait du visage ne se
        -- verra pas en jeu, donc ne doit pas se voir ici non plus.
        render.SetScissorRect(X(pv.x), Y(pv.y), X(pv.x + pv.w), Y(pv.y + pv.h), true)
        surface.SetMaterial(M(ARK_MARQUES.Famille(D[mqCle("f")] or 1).img))
        -- Un brun de peau ne se lirait pas sur le fond noir du pave.
        if ArkCreator._MqPeau() then surface.SetDrawColor(232, 224, 207, 255) else surface.SetDrawColor(tr, tg, tb, 255) end
        surface.DrawPoly(PAVE_POLY)
        render.SetScissorRect(0, 0, 0, 0, false)

        surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 220)
        draw.NoTexture()
        surface.DrawTexturedRectRotated(X(px), Y(py), L(7), L(7), 45)
    else
        draw.SimpleText("Choisissez une marque", "ArkCr_Lbl",
            X(pv.x + pv.w / 2), Y(pv.y + pv.h / 2), C_PLACE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    draw.SimpleText(LBL.mqNom or "Aucune", "ArkCr_Lbl", X(P4.nomLbl.x), Y(P4.nomLbl.y),
        (mid > 0) and C_TXT or C_PLACE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    if mid > 0 then
        local rt = P4.retirer
        local hv = hoverAmt.mqRetirer or 0
        surface.SetDrawColor(255, 255, 255, 14 + 20 * hv)
        surface.DrawRect(X(rt.x), Y(rt.y), L(rt.w), L(rt.h))
        draw.SimpleText("Retirer", "ArkCr_Lbl", X(rt.x + rt.w / 2), Y(rt.y + rt.h / 2 - 1),
            C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local mi = P4.miroir
        local hm = hoverAmt.mqMiroir or 0
        surface.SetDrawColor(255, 255, 255, 14 + 20 * hm)
        surface.DrawRect(X(mi.x), Y(mi.y), L(mi.w), L(mi.h))
        draw.SimpleText("Miroir", "ArkCr_Lbl", X(mi.x + mi.w / 2), Y(mi.y + mi.h / 2 - 1),
            C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- ── taille et inclinaison ──
    local a255 = (mid > 0) and 255 or 90
    for _, b in ipairs({ { P4.tailleLbl, P4.taillePiste, "Taille", "mqTaille",
                           ARK_MARQUES.TAILLE_MIN, ARK_MARQUES.TAILLE_MAX, "t" },
                         { P4.anglLbl, P4.anglPiste, "Inclinaison", "mqAngle", 0, 359, "a" } }) do
        local lbl, pi, titre, cle, lo, hi, ch = b[1], b[2], b[3], b[4], b[5], b[6], b[7]
        draw.SimpleText(titre, "ArkCr_Lbl", X(lbl.x), Y(lbl.y), C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(LBL[cle] or "", "ArkCr_Val", X(pi.x + pi.w), Y(lbl.y + 3),
            C_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        img("ark_cr_piste_mini", pi.x, pi.y - 1.5, pi.w, 3, a255)
        local f = ((D[mqCle(ch)] or lo) - lo) / math.max(1, hi - lo)
        img("ark_cr_curseur_mini", pi.x + f * pi.w - 17.5, pi.y - 17.75, 35, 35.5, a255)
    end

    -- ── la couleur ──
    draw.SimpleText("Teinte", "ArkCr_Lbl", X(P4.teintLbl.x), Y(P4.teintLbl.y),
        C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(LBL.mqTeinte or "", "ArkCr_Val", X(P4.apercu.x - 8), Y(P4.teintLbl.y + 3),
        C_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    surface.SetDrawColor(255, 255, 255, 60)
    surface.DrawRect(X(P4.apercu.x - 1), Y(P4.apercu.y - 1), L(P4.apercu.w + 2), L(P4.apercu.h + 2))
    surface.SetDrawColor(tr, tg, tb, a255)
    surface.DrawRect(X(P4.apercu.x), Y(P4.apercu.y), L(P4.apercu.w), L(P4.apercu.h))

    local sw = P4.teinte
    for i = 1, 8 do
        local t = ARK_MARQUES.Teinte(i)
        local cx = sw.x + (i - 1) * sw.pas
        if t.r == tr and t.g == tg and t.b == tb then
            surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 255)
            surface.DrawRect(X(cx - 2), Y(sw.y - 2), L(sw.w + 4), L(sw.h + 4))
        end
        surface.SetDrawColor(t.r, t.g, t.b, a255)
        surface.DrawRect(X(cx), Y(sw.y), L(sw.w), L(sw.h))
    end

    drawBande(P4.barreH, "h", h, sa, va, mid > 0)
    drawBande(P4.barreS, "s", h, sa, va, mid > 0)
    drawBande(P4.barreV, "v", h, sa, va, mid > 0)
end

-- ---------- le nuancier libre ----------
--
-- Les pastilles de peau et de cheveux sont des teintes CHOISIES : quatorze
-- carnations, vingt-sept couleurs de cheveux, toutes plausibles. Elles restent
-- le chemin court, et le nuancier ouvre l'autre — teinte, saturation et
-- luminosite libres, comme sur les marques.
--
-- C'est une fenetre PAR-DESSUS le panneau, pas une rangee de plus : les deux
-- ecrans concernes n'ont plus un point de libre, et une fenetre modale se
-- reutilise pour tout ce qui aura une couleur un jour.
--
-- Ce qu'elle ecrit vit dans D sous un prefixe : <prefixe>Libre dit si la
-- couleur libre l'emporte sur la pastille, <prefixe>H/S/V la portent.

local NU = {
    boite   = { x = 1268, y = 452, w = 560, h = 330 },
    titre   = { x = 1300, y = 478 },
    apercu  = { x = 1300, y = 508, w = 92, h = 54 },
    barreH  = { x = 1300, y = 590, w = 480, h = 22 },
    barreS  = { x = 1300, y = 626, w = 480, h = 22 },
    barreV  = { x = 1300, y = 662, w = 480, h = 22 },
    fermer  = { x = 1300, y = 706, w = 232, h = 38 },
    pastille = { x = 1548, y = 706, w = 232, h = 38 },
}

local nuOuvert, nuPrefixe, nuTitre = false, nil, ""

function ArkCreator._NuancierOuvert() return nuOuvert end

function ArkCreator._NuancierOuvrir(prefixe, titre)
    nuOuvert, nuPrefixe, nuTitre = true, prefixe, titre
    zonesSig = ""
    if ArkCreator._MajCheveux then ArkCreator._MajCheveux() end
end

function ArkCreator._NuancierFermer()
    nuOuvert, nuPrefixe = false, nil
    zonesSig = ""
    if ArkCreator._MajCheveux then ArkCreator._MajCheveux() end
end

-- La couleur libre d'un prefixe, en 0..255. Rendue aussi quand elle n'est pas
-- active : l'apercu de la pastille « couleur libre » la montre en permanence.
-- LA COULEUR EXACTE D'UN REGLAGE. Les trois barres vont par crans entiers : une couleur relue d'une fiche puis renvoyee
-- sans y toucher revenait decalee d'un ou deux points sur 255. Le reglage pose par une couleur connue la rend telle quelle.
ArkCreator._Exactes = {}
function ArkCreator._ReglageDe(r, g, b)
    r, g, b = math.Clamp(math.Round(r), 0, 255), math.Clamp(math.Round(g), 0, 255), math.Clamp(math.Round(b), 0, 255)
    local h, s, v = ARK_MARQUES.RGBversHSV(r, g, b)
    h, s, v = math.Round(h), math.Round(s * 100), math.Round(v * 100)
    ArkCreator._Exactes[h .. " " .. s .. " " .. v] = { r, g, b }
    return h, s, v
end

function ArkCreator._NuancierRGB(p)
    if not ARK_MARQUES then return 255, 255, 255 end
    local e = ArkCreator._Exactes[(D[p .. "H"] or 0) .. " " .. (D[p .. "S"] or 0) .. " " .. (D[p .. "V"] or 100)]
    if e then return e[1], e[2], e[3] end
    -- CE QUE LE MODELE RENDRA, pas ce que la barre demande. La teinte est
    -- posee en multipliant une base claire : la pastille passe par la meme
    -- fonction que le mannequin, pour qu'aucune des deux ne mente sur l'autre.
    local r, g, b = ARK_MARQUES.HSVversRGB(D[p .. "H"] or 0,
        (D[p .. "S"] or 0) / 100, (D[p .. "V"] or 100) / 100)
    if _G.ARK_TeinteRendue then return _G.ARK_TeinteRendue(r, g, b) end
    return r, g, b
end

-- REPRENDRE UNE COULEUR DEJA PORTEE. La fiche garde soit un chemin de materiau,
-- soit trois nombres : dans le second cas on les remonte en teinte, saturation
-- et luminosite pour que le nuancier les retrouve regles.
function ArkCreator._ReprendreCouleur(cible, prefixe, valeur)
    local r, g, b = string.match(tostring(valeur or ""),
        "^([%d%.]+)[%s,]+([%d%.]+)[%s,]+([%d%.]+)$")
    if not r or not ARK_MARQUES then
        cible[prefixe .. "Libre"] = false
        return false
    end
    cible[prefixe .. "Libre"] = true
    cible[prefixe .. "H"], cible[prefixe .. "S"], cible[prefixe .. "V"] = ArkCreator._ReglageDe(
        (tonumber(r) or 1) * 255, (tonumber(g) or 1) * 255, (tonumber(b) or 1) * 255)
    return true
end

-- Trois nombres en 0..1, la forme que lisent ARK_ToVector et le validateur.
local function TroisNombres(p)
    local r, g, b = ArkCreator._NuancierRGB(p)
    return string.format("%.4f,%.4f,%.4f", r / 255, g / 255, b / 255)
end

-- Le bandeau : une pastille du catalogue, ou trois nombres.
function ArkCreator._BandeauChoisi()
    if not D.bandLibre then return CAT.Pick(CAT.Bandeau, D.bandeau) end
    return TroisNombres("band")
end

function ArkCreator._PremiereCouleur()
    if not D.chevLibre then return CAT.Pick(CAT.Cheveux, D.couleurCheveux) end
    return TroisNombres("chev")
end

-- La valeur portee : une couleur, ou la chaine a deux couleurs (sh_ark_cheveux2.lua).
function ArkCreator._CheveuxChoisis()
    return ArkCreator._DeuxCouleurs() or ArkCreator._PremiereCouleur()
end

-- LES SOURCILS SONT VIDES QUAND ILS SUIVENT LES CHEVEUX : c'est ce que la base
-- et le fil attendent, et ca evite d'ecrire une valeur pour ne rien changer.
-- Mais des que les cheveux passent en couleur libre, la pastille des sourcils
-- doit s'ecrire, sinon ils suivraient la couleur libre sans l'avoir demande.
function ArkCreator._SourcilsChoisis()
    -- ILS SUIVENT TANT QU'ILS SONT LIES — et « lies » veut dire : les deux sur
    -- la meme pastille, ET aucun des deux en couleur libre.
    --
    -- Sans le test sur chevLibre, passer les cheveux en couleur libre rendait
    -- nil ici (l'index des sourcils vaut toujours celui des cheveux, que la
    -- couleur libre ne touche pas) : les sourcils prenaient la couleur libre
    -- pendant que la bande entourait fierement la pastille noire.
    if not D.sourcLibre and not D.chevLibre and not D.sourcDet
       and D.couleurSourcils == D.couleurCheveux then return nil end
    local val = D.sourcLibre and TroisNombres("sourc")
                or CAT.Pick(CAT.Cheveux, D.couleurSourcils)
    return (D.sourcDet or val ~= ArkCreator._PremiereCouleur()) and val or nil
end

-- Les zones du nuancier. Quand il est ouvert, zonesFor ne pose QUE celles-la :
-- une modale qui laisse cliquer dessous n'est pas une modale.
function ArkCreator._NuancierZones(z)
    for _, b in ipairs({ { "nuH", NU.barreH }, { "nuS", NU.barreS }, { "nuV", NU.barreV } }) do
        z(b[1], b[2].x - 6, b[2].y - 8, b[2].w + 12, b[2].h + 16)
    end
    z("nuFermer", NU.fermer.x, NU.fermer.y, NU.fermer.w, NU.fermer.h)
    z("nuPastille", NU.pastille.x, NU.pastille.y, NU.pastille.w, NU.pastille.h)
end

function ArkCreator._NuancierClic(id)
    if not nuOuvert then return false end
    if id == "nuH" or id == "nuS" or id == "nuV" then drag = id return true end
    if id == "nuFermer" then
        Snd("click")
        -- VALIDER VALIDE. Sans cette ligne, seul un glissement de barre posait
        -- le drapeau : rouvrir le nuancier sur une teinte deja reglee et cliquer
        -- « Valider » ne faisait rien, et le joueur devait bouger une barre de
        -- zero pixel pour recuperer sa propre couleur.
        if nuPrefixe and not D[nuPrefixe .. "Libre"] then
            D[nuPrefixe .. "Libre"] = true
            previewDirty = true
        end
        ArkCreator._NuancierFermer()
        return true
    end
    if id == "nuPastille" then
        -- Retour aux teintes du catalogue : la couleur libre reste ecrite,
        -- elle cesse simplement de l'emporter. Rouvrir le nuancier la retrouve.
        Snd("back")
        D[nuPrefixe .. "Libre"] = false
        previewDirty = true
        ArkCreator._NuancierFermer()
        return true
    end
    -- Clic ailleurs : la modale l'avale, elle ne se ferme pas dessus. Fermer
    -- par megarde une fenetre de reglage fait perdre le reglage en cours.
    return true
end

function ArkCreator._NuancierGlisse(quoi, mx)
    if not nuOuvert or not nuPrefixe then return false end
    local ba = (quoi == "nuH") and NU.barreH or (quoi == "nuS") and NU.barreS
               or (quoi == "nuV") and NU.barreV or nil
    if not ba then return false end
    local f = math.Clamp((mx - X(ba.x)) / L(ba.w), 0, 1)
    local cle = nuPrefixe .. ((quoi == "nuH") and "H" or (quoi == "nuS") and "S" or "V")
    local v = math.Round((quoi == "nuH") and (f * 359) or (f * 100))
    if D[cle] ~= v or not D[nuPrefixe .. "Libre"] then
        D[cle] = v
        D[nuPrefixe .. "Libre"] = true
        previewDirty = true
    end
    return true
end

local function nuBande(ba, quoi, h, s, v)
    local pas = ba.w / BANDE_N
    for i = 0, BANDE_N - 1 do
        local r, g, b
        if quoi == "h" then
            r, g, b = HUES[i * 3 + 1], HUES[i * 3 + 2], HUES[i * 3 + 3]
        elseif quoi == "s" then
            r, g, b = ARK_MARQUES.HSVversRGB(h, i / (BANDE_N - 1), v)
        else
            r, g, b = ARK_MARQUES.HSVversRGB(h, s, i / (BANDE_N - 1))
        end
        surface.SetDrawColor(r, g, b, 255)
        surface.DrawRect(X(ba.x + i * pas), Y(ba.y), math.max(1, L(pas) + 1), L(ba.h))
    end
    local f = (quoi == "h") and (h / 359) or (quoi == "s") and s or v
    local cx = ba.x + f * ba.w
    surface.SetDrawColor(0, 0, 0, 210)
    surface.DrawRect(X(cx - 2.5), Y(ba.y - 5), L(5), L(ba.h + 10))
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawRect(X(cx - 1.5), Y(ba.y - 4), L(3), L(ba.h + 8))
end

local function nuBouton(b, cle, texte, or_)
    local hv = hoverAmt[cle] or 0
    surface.SetDrawColor(255, 255, 255, 14 + 22 * hv)
    surface.DrawRect(X(b.x), Y(b.y), L(b.w), L(b.h))
    if or_ then
        surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 200)
        surface.DrawRect(X(b.x), Y(b.y + b.h - 2), L(b.w), math.max(1, L(2)))
    end
    draw.SimpleText(texte, "ArkCr_Lbl", X(b.x + b.w / 2), Y(b.y + b.h / 2 - 1),
        or_ and C_GOLD or C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Posee sur la table GLOBALE et pas en local : ArkCreator.Open est deja a
-- soixante upvalues, la limite de LuaJIT, et une fermeture de plus refuserait
-- de compiler.
function ArkCreator._DessinerNuancier()
    if not nuOuvert or not ARK_MARQUES then return end
    PreparerHues()

    -- Le voile couvre TOUT l'ecran : la fenetre de creation est en plein ecran,
    -- et un voile borne au panneau laisserait le mannequin en pleine lumiere
    -- pendant qu'on regle sa peau — exactement ce qu'on veut voir change.
    surface.SetDrawColor(0, 0, 0, 130)
    surface.DrawRect(0, 0, ScrW(), ScrH())

    local b = NU.boite
    surface.SetDrawColor(18, 19, 23, 246)
    surface.DrawRect(X(b.x), Y(b.y), L(b.w), L(b.h))
    surface.SetDrawColor(C_GOLD.r, C_GOLD.g, C_GOLD.b, 190)
    surface.DrawRect(X(b.x), Y(b.y), L(b.w), math.max(1, L(2)))
    surface.SetDrawColor(255, 255, 255, 26)
    surface.DrawOutlinedRect(X(b.x), Y(b.y), L(b.w), L(b.h), math.max(1, L(1)))

    draw.SimpleText(nuTitre, "ArkCr_Lbl", X(NU.titre.x), Y(NU.titre.y),
        C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    local h  = D[nuPrefixe .. "H"] or 0
    local sa = (D[nuPrefixe .. "S"] or 0) / 100
    local va = (D[nuPrefixe .. "V"] or 100) / 100
    local r, g, bb = ArkCreator._NuancierRGB(nuPrefixe)

    local ap = NU.apercu
    surface.SetDrawColor(255, 255, 255, 60)
    surface.DrawRect(X(ap.x - 1), Y(ap.y - 1), L(ap.w + 2), L(ap.h + 2))
    surface.SetDrawColor(r, g, bb, 255)
    surface.DrawRect(X(ap.x), Y(ap.y), L(ap.w), L(ap.h))
    draw.SimpleText(string.format("%d, %d, %d", r, g, bb), "ArkCr_Val",
        X(ap.x + ap.w + 16), Y(ap.y + ap.h / 2 - 1), C_GOLD, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    nuBande(NU.barreH, "h", h, sa, va)
    nuBande(NU.barreS, "s", h, sa, va)
    nuBande(NU.barreV, "v", h, sa, va)

    nuBouton(NU.fermer,   "nuFermer",   "Valider", true)
    nuBouton(NU.pastille, "nuPastille", "Revenir aux teintes", false)
end

-- Une faction fermée par le staff refuse la création APRÈS coup, côté serveur.
-- Sans lecture du statut, le joueur clique un bouton qui le renvoie au menu
-- sans un mot : on le grise ici, à la source.
local function FactionOuverte(f)
    -- Le village d'une naissance de clan reste ouvert : la fermeture arrête les
    -- nouveaux venus, pas un candidat accepté par la Douane (le serveur fait de
    -- même dans ARK_CHAR_CreateFromPayload).
    local nai = ArkCreator.Naissance
    if istable(nai) and nai.faction == f then return true end
    local st = _G.ARK_ClientFactionStatus
    if not st then return true end
    if st[f] == nil then return true end
    return st[f] and true or false
end

-- UN VILLAGE FERME NE SE MONTRE PAS. Le griser laissait un bouton mort qui
-- appelait le clic ; on le retire de l'ecran et de la carte des zones.
--
-- DEUX EXCEPTIONS, toutes deux pour ne pas piéger le joueur :
--   - chez le chirurgien, il voit SON village meme ferme, sinon l'etape lui
--     parait vide et il ne comprend pas a quoi elle sert ;
--   - si le staff a tout ferme, on les remontre tous plutot que de laisser un
--     ecran nu ou rien n'explique l'impasse.
local FACTIONS = { "kiri", "konoha" }

local function FactionVisible(f)
    if ArkCreator.Edition then return true end
    -- Naissance de clan au village connu : seul ce village se montre.
    local nai = ArkCreator.Naissance
    if istable(nai) and nai.faction then return nai.faction == f end
    if FactionOuverte(f) then return true end
    for _, k in ipairs(FACTIONS) do
        if FactionOuverte(k) then return false end
    end
    return true
end

-- La carte des zones est batie plus haut dans le fichier : elle ne peut pas
-- voir un local declare ici.
function ArkCreator._FactionVisible(f) return FactionVisible(f) end

-- Le bandeau qui rappelle, pendant toute la creation, que ce personnage nait
-- dans son clan : c'est pour ca que le nom de famille ne se tape pas.
function ArkCreator._PeindreNaissance()
    local nai = ArkCreator.Naissance
    if not istable(nai) then return end
    local texte = "NAISSANCE · CLAN " .. string.upper(tostring(nai.clanNom or nai.nom or ""))
    surface.SetFont("ArkCr_Input")
    local tw, th = surface.GetTextSize(texte)
    local x, y = X(48), Y(40)
    local px, py = L(16), L(8)
    draw.RoundedBox(L(8), x, y, tw + px * 2, th + py * 2, Color(14, 12, 8, 215))
    surface.SetDrawColor(255, 215, 90, 200)
    surface.DrawOutlinedRect(x, y, tw + px * 2, th + py * 2, 1)
    draw.SimpleText(texte, "ArkCr_Input", x + px, y + py, Color(255, 215, 90))
end

-- LE DEPART NE TOMBE PAS SUR UN VILLAGE FERME. La valeur par defaut est « kiri » ;
-- si le staff l'a ferme, le joueur parcourait les cinq etapes pour se faire
-- refuser a la fin, sans jamais avoir vu de bouton a cliquer.
function ArkCreator._FactionParDefaut()
    if ArkCreator.Edition then return end
    local nai = ArkCreator.Naissance
    if istable(nai) and nai.faction and CAT and CAT.Factions[nai.faction] then
        D.faction = nai.faction
        return
    end
    if FactionOuverte(D.faction) then return end
    for _, k in ipairs(FACTIONS) do
        if FactionOuverte(k) then D.faction = k return end
    end
end

-- Le statut arrive APRES l'ouverture (il est demande dans Open). Sans ce
-- reveil, la carte des zones garde celles d'un village qu'on ne dessine plus,
-- et le depart reste pose sur un village ferme.
hook.Add("ARK_FactionStatusUpdated", "ArkCreator_Factions", function()
    ArkCreator._FactionParDefaut()
    zonesSig = ""
end)

local function drawEtape5()
    img("ark_cr_panel_faction", P5.panel.x, P5.panel.y, P5.panel.w, P5.panel.h)
    for _, b in ipairs({ { "kiri", P5.kiri }, { "konoha", P5.konoha } }) do
      if FactionVisible(b[1]) then
        local ouvert = FactionOuverte(b[1])
        local sel = D.faction == b[1]
        local hv = hoverAmt[b[1]] or 0
        local g = (not ouvert) and 90 or (sel and 255 or (185 + 40 * hv))
        imgC("ark_cr_fac_" .. b[1], b[2].x, b[2].y, b[2].w, b[2].h, g, g, g, ouvert and 255 or 150)
        if sel and ouvert then
            imgC("ark_cr_fac_" .. b[1], b[2].x - 2, b[2].y - 2, b[2].w + 4, b[2].h + 4, 255, 255, 255, 60)
        end
      end
    end
    local kgs = ArkCreator.KGS
    draw.SimpleText(kgs[D.kg] or "-", "ArkCr_Kg", X(P5.kgLbl.x), Y(P5.kgLbl.y), C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    img("ark_cr_piste", P5.kgPiste.x, P5.kgPiste.y - 4.25, P5.kgPiste.w, 8.5, #kgs > 1 and 255 or 140)
    if #kgs > 1 then
        surface.SetDrawColor(255, 255, 255, 178)
        for i = 1, #kgs do
            local cx = sliderX(P5.kgPiste.x, P5.kgPiste.w, i, #kgs)
            surface.DrawRect(X(cx) - L(1.25), Y(P5.kgPiste.y - 10), L(2.5), L(13))
        end
    end
    local cx = sliderX(P5.kgPiste.x, P5.kgPiste.w, Pos("kg"), math.max(2, #kgs))
    if #kgs < 2 then cx = P5.kgPiste.x + P5.kgPiste.w / 2 end
    img("ark_cr_curseur", cx - 23.25, P5.kgPiste.y - 24.5, 46.5, 49, #kgs > 1 and 255 or 150)

    if not ArkCreator.Animation then return end

    -- PERSONNAGE D'ANIMATION. Le rang, puis autant d'affinites que ce rang en
    -- autorise. Un joueur ne choisit ni l'un ni l'autre — il les gagne — mais un
    -- personnage de scene doit pouvoir naitre pret a jouer.
    local function curseur(cle, ly, py, titre)
        local piste = (cle == "grade") and P5.gradePiste or P5.natPiste
        local crans = math.max(1, CR[cle] or 1)

        draw.SimpleText(titre, "ArkCr_Lbl", X(P5.gradeLbl.x), Y(ly), C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(LBL[cle] or "", "ArkCr_Val", X(piste.x + piste.w), Y(ly + 4),
            C_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

        img("ark_cr_piste", piste.x, py - 4.25, piste.w, 8.5)
        if crans > 1 then
            surface.SetDrawColor(255, 255, 255, 178)
            for i = 1, crans do
                local tx = sliderX(piste.x, piste.w, i, crans)
                surface.DrawRect(X(tx) - L(1.25), Y(py - 10), L(2.5), L(13))
            end
        end
        local px = sliderX(piste.x, piste.w, Pos(cle), math.max(2, crans))
        img("ark_cr_curseur", px - 23.25, py - 24.5, 46.5, 49)
    end

    curseur("grade", P5.gradeLbl.y, P5.gradePiste.y, "Grade")

    for i = 1, nbNatures do
        local titre = (nbNatures > 1) and ("Nature " .. i) or "Nature de chakra"
        curseur(CLE_NATURE[i], P5.natLbl.y + (i - 1) * P5.natPas,
            P5.natPiste.y + (i - 1) * P5.natPas, titre)
    end
end

-- ---------- bouton suivant ----------
local function drawSuivant()
    local haut = step ~= 3   -- la pilosite (etape 3) a le panneau le plus haut
    local by = haut and BTN_HAUT or BTN.y
    local hv = hoverAmt.suivant or 0
    img("ark_cr_suivant", BTN.x - 3 * hv, by - 1.5 * hv, BTN.w + 6 * hv, BTN.h + 3 * hv)
    local ty = by + BTN.h / 2
    draw.SimpleText(step == #STEPS and "Terminer" or "Suivant", "ArkCr_Btn",
        X(BTN.x + BTN.w / 2), Y(ty), C_INK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Retour a la selection, en bas a gauche. Elle grandit un peu au survol,
    -- comme le bouton ci-dessus : c'est le seul repere qui dise qu'on peut
    -- cliquer. Dessinee ici et pas dans le Paint de la fenetre : le corps
    -- d'ArkCreator.Open est a la limite des 60 upvalues de LuaJIT.
    local hv = hoverAmt.retour or 0
    surface.SetMaterial(MAT_RETOUR)
    surface.SetDrawColor(255, 255, 255, 200 + 55 * hv)
    surface.DrawTexturedRect(X(RETOUR.x - 2 * hv), Y(RETOUR.y - 3 * hv),
        L(RETOUR.w + 4 * hv), L(RETOUR.h + 6 * hv))
    if ArkCreator._OutilsDessiner then ArkCreator._OutilsDessiner() end
end

-- ---------- caméra ----------
--
-- EN JEU, ON NE POSE PAS DE CAMÉRA. L'écran de sélection en a déjà une pour
-- la création (Ark_CharSelect3D_Cam → GetCreationCamTarget) : lerpée, cadrée
-- slot par slot, et c'est CELLE-LÀ que le graphiste avait sous les yeux en
-- plaçant les panneaux. Deux hooks CalcView qui rendent une table, c'est une
-- course que personne ne gagne deux images de suite — le select se ré-inscrit
-- même toutes les 0,5 s (RefreshCameraHook), ce qui la rend imprévisible.
--
-- Le hook ci-dessous ne sert donc QUE hors flux : `ark_creator` en console,
-- sans écran de sélection derrière. Il se retire de lui-même dès que le
-- select est là.
hook.Add("CalcView", "ArkCr_Cam", function(ply, pos, angles, fov)
    if not camOn or not IsValid(frame) then return end
    -- Ces deux ecrans ont deja leur camera de creation, calee slot par slot.
    if IsValid(_G.ARK_CharacterSelectMenu) then return end
    if IsValid(_G.ARK_AnimatorMenu) then return end
    -- LE CHIRURGIEN AUSSI. Sa scene pose le personnage dans le decor de la
    -- selection et le filme avec la meme camera de creation (ArkSurgeon_Cam).
    -- Deux CalcView qui rendent une table : GMod garde le premier qui repond,
    -- dans un ordre que rien ne garantit. Quand c'etait celui-ci, la camera
    -- se posait derriere le joueur, dans la rue, ou son corps est masque —
    -- « on ne voit pas notre personnage ».
    if _G.ARK_SurgeonInWorld then return end
    if not IsValid(ply) then return end

    local base  = ply:GetPos()
    local yaw   = ply:GetAngles().y
    local fwd   = Angle(0, yaw, 0):Forward()
    local right = Angle(0, yaw, 0):Right()
    local cpos  = base + fwd * 100 - right * 62 + Vector(0, 0, 60)
    local cang  = ((base + Vector(0, 0, 44)) - cpos):Angle()
    return { origin = cpos, angles = cang, fov = fov, drawviewer = true }
end)

-- ---------- validation ----------
--
-- Le serveur mesure le nom concaténé en OCTETS (48 max) et n'accepte que
-- lettres, espaces, tiret et apostrophe. On applique exactement la même
-- règle ici : un refus serveur ne dit rien au joueur, il le renvoie au menu.
local NOM_MOTIF = "^[A-Za-zÀ-ÿ%s%-']+$"

local function syncIdentite()
    if IsValid(eNom) then D.nom = string.Trim(eNom:GetValue() or "") end
    if IsValid(ePrenom) then D.prenom = string.Trim(ePrenom:GetValue() or "") end
end

local function Erreur(msg)
    erreur, erreurUntil = msg, RealTime() + 4
    Snd("error")
    shakeUntil = RealTime() + 0.3
end

--- UN KEKKEI GENKAI LIBRE NE PART PAS SANS QU'ON L'AIT DIT.
--- Le curseur démarre sur « Aucun », et c'est voulu (voir ark_creator_sv.lua,
--- EnvoyerKgs). Mais un joueur qui ne le remarque pas crée son personnage sans
--- son KG, puis demande un second RPK pour le récupérer. Au clic sur
--- « Terminer », s'il reste sur « Aucun » alors que la liste en contient un :
--- on bloque une fois et on le dit. Un second clic crée sans KG, comme avant.
--- L'avertissement se réarme quand le curseur KG bouge, quand l'étape change
--- et à chaque ouverture (ArkCreator._KgPrevenu remis à nil).
--- Sur la table globale : ArkCreator.Open est à la limite des 60 upvalues.
-- Le message est centré en x = 1545 : au-delà de ~750 px de large (repère
-- 1920), il sort de l'écran à droite. La phrase complète en fait ~920 avec
-- la police du créateur : on prend la plus longue qui tient.
local KG_LARGEUR_MAX = 720
function ArkCreator._KgAvertir()
    if ArkCreator.Edition or ArkCreator.Animation then return false end
    if step ~= #STEPS then return false end
    local kgs = ArkCreator.KGS
    if not istable(kgs) or #kgs < 2 or (D.kg or 1) ~= 1 then return false end
    if ArkCreator._KgPrevenu then return false end
    ArkCreator._KgPrevenu = true

    local noms = {}
    for i = 2, #kgs do noms[#noms + 1] = tostring(kgs[i]) end
    local liste = table.concat(noms, ", ")
    local fin = (#noms == 1) and "Choisis-le, ou reclique sur Terminer pour créer sans."
        or "Choisis-en un, ou reclique sur Terminer pour créer sans."
    local essais = {
        string.format("Kekkei Genkai %s : %s. %s", #noms == 1 and "libre" or "libres", liste, fin),
        string.format("KG %s : %s. %s", #noms == 1 and "libre" or "libres", liste, fin),
        #noms == 1 and ("Tu as un KG libre. " .. fin) or string.format("Tu as %d KG libres. %s", #noms, fin),
    }
    surface.SetFont("ArkCr_Err")
    local msg = essais[#essais]
    for _, e in ipairs(essais) do
        if surface.GetTextSize(e) <= L(KG_LARGEUR_MAX) then msg = e break end
    end
    Erreur(msg)
    return true
end

--- Chez le chirurgien, le joueur a-t-il touché à son nom ? Rien à valider ni
--- à envoyer s'il ne l'a pas fait : un vieux nom qui ne passerait plus les
--- règles d'aujourd'hui ne doit pas bloquer une retouche de coiffure.
--- Sur la table globale : ArkCreator.Open est à la limite des upvalues.
function ArkCreator._Renomme()
    if not ArkCreator.Edition then return false end
    syncIdentite()
    local voulu = string.Trim((D.prenom or "") .. " " .. (D.nom or ""))
    return voulu ~= (ArkCreator.NomOrigine or "")
end

local function identiteOk()
    -- Chez le chirurgien, le nom ne se valide que s'il a changé.
    if ArkCreator.Edition and not ArkCreator._Renomme() then return true end
    syncIdentite()
    if string.len(D.prenom) < 2 or string.len(D.nom) < 2 then
        Erreur("Nom et prenom : 2 caracteres minimum.")
        return false
    end
    local complet = D.prenom .. " " .. D.nom
    if #complet > 48 then
        Erreur("Nom complet trop long (48 caracteres maximum).")
        return false
    end
    if not string.match(complet, NOM_MOTIF) then
        Erreur("Lettres, espaces, tirets et apostrophes uniquement.")
        return false
    end
    return true
end

-- ══════════════════════════════════════════════════════════════
--  APERÇUS 3D DES COIFFURES
-- ══════════════════════════════════════════════════════════════
--
-- Un numéro ne dit rien d'une coiffure. L'ancien écran montrait une vraie tête
-- par vignette, et c'est ce qu'il faut ; ce qu'il ne faut pas reprendre, c'est
-- d'en créer UNE PAR ENTRÉE — 176 têtes clientside chargées d'un coup pour 28
-- visibles.
--
-- On garde donc un POOL de 28 panneaux qui se recyclent au défilement. Ce sont
-- des DModelPanel : le rendu, l'éclairage et le rognage au cadre parent sont
-- déjà écrits, et le parent (`hairBox`) coupe ses enfants — une rangée à moitié
-- sortie est donc proprement tranchée pendant le glissement.

local HAIR_ROWS_VIS = 5     -- 4 rangées pleines + celle qui entre par le bas
local HAIR_BUDGET   = 3     -- têtes recomposées par image, au maximum
local TETE_DEFAUT   = "models/arkaia/slayn/2/naruto_head/head_01.mdl"
local hairBox, hairPool = nil, {}
-- Dernières teintes posées sur le pool, pour ne repeindre que quand ça change.
local teinte1, teinte2, teinte3, teinte4 = -1, -1, -1, -1
-- Les couleurs LIBRES ne sont pas des index. On les replie en UN NOMBRE par
-- pilosite — drapeau, teinte, saturation, luminosite — parce que cette
-- comparaison tourne a chaque image et qu'une chaine assemblee y serait une
-- allocation par image (OPTIMISATION.md §2). Les bornes tiennent : H < 360,
-- S et V <= 100.
local teinte5, teinte6, teinte7 = -1, -1, -1

local function SigLibre(p)
    return (D[p .. "Libre"] and 1 or 0) * 1e9
         + (D[p .. "H"] or 0) * 1e6 + (D[p .. "S"] or 0) * 1e3 + (D[p .. "V"] or 0)
end

-- Index du bodygroup « Headgear », par modèle de tête. Le chercher coûte une
-- boucle sur les bodygroups : une fois par modèle, pas une fois par panneau.
local hairBG = {}
local function BodygroupCheveux(ent)
    local mdl = ent:GetModel()
    local idx = hairBG[mdl]
    if idx ~= nil then return idx end
    idx = -1
    for i = 0, ent:GetNumBodyGroups() - 1 do
        local nom = ent:GetBodygroupName(i)
        if nom and string.find(string.lower(nom), "headgear") then idx = i break end
    end
    hairBG[mdl] = idx
    return idx
end

-- Teinte et matériaux : les mêmes que l'aperçu grandeur nature, sinon la
-- vignette montrerait quelqu'un d'autre que le personnage en cours.
local function PeindreTete(ent)
    if not IsValid(ent) or not CAT then return end
    local cheveux = ArkCreator._CheveuxChoisis()
    -- Les vignettes de coiffure gardent l'oeil neutre : elles font 50 points de
    -- cote, l'iris n'y est pas lisible, et leur donner le materiau regle
    -- fabriquerait deux materiaux par vignette a chaque coup de curseur.
    local oeil    = (ARK_YEUX and ARK_YEUX.NEUTRE) or CAT.Pick(CAT.Pupilles, 1)
    -- ARK_PoserPilosite plutot que SetSubMaterial : la valeur peut etre une
    -- couleur libre. Le garde-fou couvre l'ordre de chargement — ark_characters
    -- passe avant nous, mais une vignette qui plante a chaque image se voit.
    local poser = _G.ARK_PoserPilosite
    if poser then
        poser(ent, 3, ArkCreator._SourcilsChoisis() or cheveux)
        poser(ent, 5, cheveux)
    else
        ent:SetSubMaterial(3, ArkCreator._SourcilsChoisis() or cheveux)
        ent:SetSubMaterial(5, cheveux)
    end
    ent:SetSubMaterial(0, oeil)
    ent:SetSubMaterial(1, oeil)
    if _G.ARK_PoserTeinte then
        _G.ARK_PoserTeinte(ent, 6, ArkCreator._BandeauChoisi(), true)
    else
        ent:SetSubMaterial(6, CAT.Pick(CAT.Bandeau, D.bandeau))
    end
    if _G.ARK_ApplyHeadSkinColor and _G.ARK_ToVector then
        _G.ARK_ApplyHeadSkinColor(ent, _G.ARK_ToVector(CAT.Pick(CAT.Peau, D.peau)))
    end
end

local function CreerPool()
    local g = P2.grille
    hairBox = vgui.Create("DPanel", frame)
    hairBox:SetPos(X(g.x), Y(g.y))
    hairBox:SetSize(L(g.w), L(g.h))
    hairBox:SetMouseInputEnabled(false)   -- les clics restent au cadre principal
    hairBox.Paint = function() end

    for i = 1, HAIR_ROWS_VIS * COLS do
        local p = vgui.Create("DModelPanel", hairBox)
        -- DModelPanel derive de DButton : sans ca, il peint un fond opaque
        -- par-dessus le cadre `ark_cr_slot_hair` deja dessine dessous.
        if p.SetPaintBackground then p:SetPaintBackground(false) end
        p:SetMouseInputEnabled(false)
        p:SetAnimated(false)
        p:SetFOV(24)
        p:SetCamPos(Vector(35, 0, 74))
        p:SetLookAt(Vector(0, 0, 74))
        p.LayoutEntity = function() end       -- pas de rotation automatique
        -- UN DModelPanel NE DESSINE QUE SON ENTITE. Les coiffures portees par un
        -- modele a part sont une SECONDE entite, parentee a la tete : le panneau
        -- l'ignore, et la vignette ne montrait que le crane. On la dessine donc
        -- a la main, juste apres, dans le meme contexte 3D.
        --
        -- Pas de bone merge ici : dans un panneau, la tete est au repos a
        -- l'origine, et les deux modeles partagent le meme squelette. Poser la
        -- meme transformation suffit, et evite de dependre d'une chaine de bone
        -- merge que le panneau ne met pas a jour.
        p.PostDrawModel = function(_, ent)
            if _G.ARK_DessinerCheveux then _G.ARK_DessinerCheveux(ent) end
        end
        p.ArkCell = -1
        hairPool[i] = p
    end
end

function ArkCreator._MajCheveux()
    -- Les apercus disparaissent tant que le nuancier est ouvert : ils sont
    -- vingt-huit rendus 3D qui continueraient a tourner sous le voile.
    local visible = IsValid(frame) and step == 3   -- etape pilosite
        and not ArkCreator._BarbeActive() and not ArkCreator._CouleursActive()
        and not (ArkCreator._NuancierOuvert and ArkCreator._NuancierOuvert())
    if not visible then
        if IsValid(hairBox) then hairBox:SetVisible(false) end
        return
    end
    if not IsValid(hairBox) then CreerPool() end
    hairBox:SetVisible(true)
    -- Une fenêtre redimensionnée pendant que l'écran est ouvert : le cadre est
    -- posé en pixels, il ne suit pas tout seul.
    if hairBox.ArkK ~= k then
        hairBox.ArkK = k
        hairBox:SetPos(X(P2.grille.x), Y(P2.grille.y))
        hairBox:SetSize(L(P2.grille.w), L(P2.grille.h))
        for _, p in ipairs(hairPool) do if IsValid(p) then p.ArkW = nil end end
    end

    local g   = P2.grille
    local off = Defilement("cheveux")
    local premiere = math.max(0, math.floor(off / g.py))
    local larg, haut = L(g.vw), L(g.vh)
    local budget = HAIR_BUDGET

    -- Les couleurs ont bougé : on repeint les 28, pas les 176. Quatre nombres
    -- comparés plutôt qu'une chaîne assemblée — cette fonction tourne à chaque
    -- image, et OPTIMISATION.md interdit d'allouer sur ce chemin-là.
    local ch, so = SigLibre("chev"), SigLibre("sourc")
    local repeindre = teinte1 ~= D.couleurCheveux or teinte2 ~= D.peau
                   or teinte3 ~= D.iris or teinte4 ~= D.bandeau
                   or teinte5 ~= ch or teinte6 ~= so
                   or teinte7 ~= D.couleurSourcils
    if ArkCreator._CouleursBouge() then repeindre = true end
    if repeindre then
        teinte1, teinte2, teinte3, teinte4 = D.couleurCheveux, D.peau, D.iris, D.bandeau
        teinte5, teinte6, teinte7 = ch, so, D.couleurSourcils
    end

    -- POOL EN ANNEAU. Le panneau d'une rangée est choisi par `ligne % 4`, pas
    -- par sa place à l'écran : descendre d'un cran ne périme donc que les SEPT
    -- cases de la rangée qui entre, au lieu des vingt-huit. Sans ça, le moindre
    -- coup de molette redemanderait la grille entière et le budget la ferait
    -- clignoter.
    for r = 0, HAIR_ROWS_VIS - 1 do
        local ligne = premiere + r
        local ly = L(8.5 + ligne * g.py) - L(off)
        for c = 0, COLS - 1 do
            local p = hairPool[(ligne % HAIR_ROWS_VIS) * COLS + c + 1]
            if IsValid(p) then
                local cell = ligne * COLS + c + 1

                if cell < 1 or cell > CR.cheveux then
                    p.ArkCell = -1
                    p:SetVisible(false)
                else
                    -- La position se repose à chaque image (elle glisse), la
                    -- taille non : SetSize relance une passe de layout.
                    p:SetPos(L(8.5 + c * g.px), ly)
                    if p.ArkW ~= larg then
                        p.ArkW = larg
                        p:SetSize(larg, haut)
                    end

                    if p.ArkCell ~= cell then
                        -- CHARGEMENT PAR PETITS PAQUETS. Au plus HAIR_BUDGET
                        -- têtes recomposées par image : en descendant vite, la
                        -- grille se remplit derrière le curseur au lieu de tenir
                        -- l'image le temps de refaire une page entière. Une case
                        -- pas encore prête reste vide — son cadre est déjà peint
                        -- dessous, ça se lit comme un chargement.
                        if budget <= 0 then
                            p:SetVisible(false)
                        else
                            budget = budget - 1
                            p.ArkCell = cell
                            p:SetVisible(true)

                            local glob = CAT.CoiffureGlobale(cell, D.sexe)
                            local mdl, bg = TETE_DEFAUT, glob
                            if _G.ARK_ResolveHeadByHairBodygroup then
                                mdl, bg = _G.ARK_ResolveHeadByHairBodygroup(glob)
                            end
                            -- SetModel détruit et recrée l'entité. Il n'y a que
                            -- DEUX têtes : on ne le paie qu'en franchissant la
                            -- frontière entre les deux. Le reste du temps, une
                            -- coiffure n'est qu'un changement de bodygroup.
                            if p:GetModel() ~= mdl then p:SetModel(mdl) end
                            local ent = p:GetEntity()
                            if IsValid(ent) then
                                -- Au-dela de la 184e, `bg` est un index global,
                                -- pas un bodygroup : le crane reste nu et
                                -- l'entite de cheveux fait le reste. Elle est
                                -- parentee a la TETE ici : la vignette n'a pas
                                -- de corps, et elle meurt avec son modele.
                                local idx = BodygroupCheveux(ent)
                                if idx >= 0 then
                                    ent:SetBodygroup(idx,
                                        _G.ARK_BodygroupCraneNu and _G.ARK_BodygroupCraneNu(bg) or bg)
                                end
                                PeindreTete(ent)
                                -- APRES PeindreTete : elle ecrit sur le
                                -- materiau 5, qu'il faut effacer quand la
                                -- coiffure vient d'un modele a part.
                                if _G.ARK_PoserCheveuxEntite then
                                    ent.ArkCheveuxIdx = bg
                                    _G.ARK_PoserCheveuxEntite(ent, nil, bg, {
                                        hair = ArkCreator._CheveuxChoisis(),
                                        bandeau_base = ArkCreator._BandeauChoisi(),
                                    })
                                    -- L'entite d'une vignette ne se dessine pas
                                    -- toute seule : un ClientsideModel visible
                                    -- serait rendu DANS LE MONDE, a l'origine.
                                    -- PostDrawModel s'en charge, dans le panneau.
                                    if IsValid(ent.ArkCheveux) then
                                        ent.ArkCheveux:SetNoDraw(true)
                                    end
                                end
                            end
                        end
                    else
                        p:SetVisible(true)
                        if repeindre then
                            local e = p:GetEntity()
                            PeindreTete(e)
                            if IsValid(e) and IsValid(e.ArkCheveux) and _G.ARK_PoserCheveuxEntite then
                                _G.ARK_PoserCheveuxEntite(e, nil, e.ArkCheveuxIdx, {
                                    hair = ArkCreator._CheveuxChoisis(),
                                    bandeau_base = ArkCreator._BandeauChoisi(),
                                })
                                if IsValid(e.ArkCheveux) then e.ArkCheveux:SetNoDraw(true) end
                            end
                        end
                    end
                end
            end
        end
    end
end

-- Ces trois-la sont posees sur la table GLOBALE et pas en local : chaque nom
-- reference depuis ArkCreator.Open coute un upvalue, et son corps est deja a la
-- limite des 60 que LuaJIT autorise par fonction.

-- Offset REELLEMENT affiche de la grille (celui qui glisse), pour viser juste
-- au clic pendant le mouvement.
function ArkCreator._OffsetCheveux() return Defilement("cheveux") end

-- Le defilement AFFICHE d'une bande. Pose sur la table globale et pas lu en
-- direct : ArkCreator.Open est a soixante upvalues, la limite de LuaJIT, et une
-- fermeture de plus la ferait refuser de compiler.
function ArkCreator._Defile(cle) return Defilement(cle) end

-- Poser d'AUTORITE le defilement affiche, sans transition. A utiliser quand ce
-- qui defile n'est plus la meme liste : glisser de la 137e case des tatouages
-- vers une famille qui n'en a que 55 laissait la grille vide une seconde, et le
-- pouce de la barre partait cent-quarante points sous sa piste.
function ArkCreator._PoserDefile(cle, v) defile[cle] = v end

-- LA TEINTE CHOISIE DOIT ETRE VISIBLE. Les deux bandes defilent separement et
-- repartent a zero : un personnage dont les cheveux sont en teinte 20 ouvrait
-- l'etape 2 sur deux bandes sans le moindre anneau, sans rien pour dire ou
-- chercher. On les recale sur leur selection, d'un coup et sans transition.
function ArkCreator._CentrerBandes()
    local maxi = ArkCreator._MaxDefile("coul")
    for _, b in ipairs({ P2.coul, P2.coulS }) do
        local i = (b.cle == "ch") and D.couleurCheveux or D.couleurSourcils
        local v = math.Clamp((i - 1) * b.pas - (b.vw - b.w) / 2, 0, maxi)
        scrollCoul[b.cle] = v
        defile[b.defile]  = v
    end
    ArkCreator._BarbeCentrer()
    ArkCreator._CouleursCentrer()
end

-- Bornes de defilement, partagees entre la molette, le glissement de la barre
-- et le dessin. Une seule definition : trois copies finiraient par diverger.
function ArkCreator._MaxDefile(quoi)
    if quoi == "cheveux" then
        local rows = math.ceil(CR.cheveux / COLS)
        return math.max(0, rows * P2.grille.py + 10 - P2.grille.h)
    elseif quoi == "coul" then
        -- +1 : la case de couleur libre, au bout de la bande. Les deux bandes
        -- ont la meme geometrie et le meme contenu, une seule borne suffit.
        return math.max(0, (math.min(CR.couleurCheveux, VIG_CHEVEU) + 1) * P2.coul.pas - P2.coul.vw)
    elseif quoi == "marque" then
        -- +1 : la case « aucune » ouvre la grille. Le total est celui de la
        -- famille AFFICHEE : 56 cases d'un cote, 137 de l'autre.
        local n = (ArkCreator._MarqueTotal and ArkCreator._MarqueTotal() or 0) + 1
        local g = P4.grille
        return math.max(0, math.ceil(n / g.cols) * g.pas - g.rows * g.pas)
    end
    -- +1 : la case de couleur libre, au bout de la bande.
    return math.max(0, (math.min(CR.bandeau, VIG_BANDEAU) + 1) * P3.coul.pas - P3.coul.vw)
end

function ArkCreator._LibererCheveux()
    ArkCreator._BarbeLiberer()
    ArkCreator._CouleursLiberer()
    if IsValid(hairBox) then hairBox:Remove() end
    hairBox, hairPool = nil, {}
    teinte1, teinte2, teinte3, teinte4 = -1, -1, -1, -1
    teinte5, teinte6, teinte7 = -1, -1, -1
    for k in pairs(anim)   do anim[k]   = nil end
    for k in pairs(defile) do defile[k] = nil end
end

-- Changer de sexe change la LISTE des coiffures : la case 12 ne désigne plus
-- la même coupe. On périme tout le pool, sinon il garderait les têtes d'avant.
function ArkCreator._PerimerCheveux()
    for _, p in ipairs(hairPool) do
        if IsValid(p) then p.ArkCell = -1 end
    end
end

-- ═══════════════════════════════════════════════════════════════
--  ÉTAPE « PILOSITÉ », LA SECONDE COUPE (chirurgien seulement)
-- ═══════════════════════════════════════════════════════════════
--
-- Deux onglets sur la ligne de titre de la grille. En changer échange la coupe à l'écran et l'autre : la grille, les
-- bandes de teintes, le nuancier et le mannequin servent aux deux sans le savoir.
do
    -- Dans « Cheveux », après le titre imprimé ; dans « Couleurs », en tête du cadre.
    local O = { x = 1418, x2 = 1312, y = 304, w = 104, h = 30, pas = 110 }
    local function Gauche() return ArkCreator._CouleursActive() and O.x2 or O.x end
    -- Les sept premiers suffisent a une coupe d'une seule couleur.
    local CHAMPS = { "cheveux", "couleurCheveux", "chevLibre", "chevH", "chevS", "chevV", "chevMode",
                     "chevP1", "chevP2", "couleurCheveux2", "chev2Libre", "chev2H", "chev2S", "chev2V" }

    local function Pareilles()
        for i = 1, (D.chevMode == "") and 7 or #CHAMPS do
            if D[CHAMPS[i]] ~= D["c2_" .. CHAMPS[i]] then return false end
        end
        return true
    end

    --- Passe à la coupe `vue` (1, la portée ; 2, la seconde).
    function ArkCreator._CoupeVoir(vue)
        if D.c2_vue == vue then return end
        -- Des sourcils qui suivent les cheveux suivent la coupe affichée ; détachés, ils le sont pour les deux.
        local lies = ArkCreator._SourcilsChoisis() == nil
        -- Pas encore de seconde coupe : elle part de celle qu'on porte.
        local neuve = D.c2_cheveux == 0
        for _, c in ipairs(CHAMPS) do
            local autre = "c2_" .. c
            if neuve then D[autre] = D[c] else D[c], D[autre] = D[autre], D[c] end
        end
        if lies then
            D.couleurSourcils, D.sourcLibre = D.couleurCheveux, D.chevLibre
            D.sourcH, D.sourcS, D.sourcV = D.chevH, D.chevS, D.chevV
        else
            D.sourcDet = true
        end
        D.c2_vue = vue
        -- Ouverte puis refermée sans rien changer : ce n'est pas une seconde coupe.
        if vue == 1 and Pareilles() then D.c2_cheveux = 0 end
        ArkCreator._CentrerBandes()
        zonesSig = ""
        previewDirty = true
    end

    --- La seconde coupe de la fiche.
    function ArkCreator._CoupeDepuis(D2, fiche)
        local index, teinte = tonumber(fiche.ark_coupe2_index) or -1, fiche.ark_coupe2_teinte
        if not (ARK_COUPE and ARK_COUPE.Valide(index, teinte)) then return end
        D2.c2_cheveux        = CAT.CaseCoiffure(index, D2.sexe)
        ArkCreator._CheveuxDepuis(D2, "c2_", teinte)
    end

    --- Ce qui part au serveur, la coupe portée à l'écran : false = pas de seconde coupe.
    function ArkCreator._CoupeSeconde()
        if D.c2_cheveux == 0 or Pareilles() then return false end
        return ArkCreator._CouleursEnvoi({
            cheveux = D.c2_cheveux, couleurCheveux = D.c2_couleurCheveux,
            chevLibre = D.c2_chevLibre or nil,
            chevRGB = D.c2_chevLibre and { ArkCreator._NuancierRGB("c2_chev") } or nil,
        }, "c2_")
    end

    function ArkCreator._CoupeZones(z)
        if not ArkCreator.Edition then return end
        z("coupe1", Gauche(), O.y, O.w, O.h)
        z("coupe2", Gauche() + O.pas, O.y, O.w, O.h)
    end

    function ArkCreator._CoupeOnglets()
        if not ArkCreator.Edition then return end
        drawOnglet(Gauche(), O.y, O.w, O.h, "Coiffure 1", D.c2_vue == 1, "coupe1", true)
        drawOnglet(Gauche() + O.pas, O.y, O.w, O.h, "Coiffure 2", D.c2_vue == 2, "coupe2", D.c2_cheveux > 0)
    end

    function ArkCreator._CoupeClic(id)
        if id ~= "coupe1" and id ~= "coupe2" then return false end
        local vue = (id == "coupe2") and 2 or 1
        if D.c2_vue ~= vue then
            Snd("click")
            ArkCreator._CoupeVoir(vue)
        end
        return true
    end
end

-- ═══════════════════════════════════════════════════════════════
--  ÉTAPE « PILOSITÉ », ONGLETS « BARBE » ET « COULEURS » : cl_creator_pilosite.lua
-- ═══════════════════════════════════════════════════════════════
--
-- Dans leur propre fichier : celui-ci touchait la taille au-delà de laquelle le jeu du joueur ne le reçoit plus.
ArkCreator._Pilosite({
    CAT = CAT, M = M, L = L, X = X, Y = Y, Snd = Snd, img = img, imgC = imgC,
    C_W = C_W, C_GOLD = C_GOLD, C_PLACE = C_PLACE, C_TXT = C_TXT, P2 = P2, VIG_CHEVEU = VIG_CHEVEU, CR = CR, D = D,
    hoverAmt = hoverAmt, scrollCoul = scrollCoul, anim = anim, defile = defile, Suivre = Suivre, Pos = Pos, Defilement = Defilement, sliderX = sliderX,
    sliderFromMouse = sliderFromMouse, bandeTeintes = bandeTeintes, drawOnglet = drawOnglet, TETE_DEFAUT = TETE_DEFAUT, SigLibre = SigLibre, BodygroupCheveux = BodygroupCheveux, PeindreTete = PeindreTete,
    k     = function() return k end,
    frame = function() return frame end,
    step  = function() return step end,
    sale  = function() previewDirty = true end,
    zones = function(v) zonesSig = v end,
    drag  = function(id) drag = id end,
})

-- ═══════════════════════════════════════════════════════════════
--  ÉTAPE « VISAGE », ONGLET « TRAITS » (ark_traits)
-- ═══════════════════════════════════════════════════════════════
--
-- Quatre curseurs : joues creuses, pommettes, mâchoire, menton. Un onglet de
-- l'étape 4 et pas une étape de plus, comme la barbe : les numéros d'étapes
-- sont lus partout.
--
-- Dans D : tr_<cle> = 1..ARK_TRAITS.CRANS + 1, le premier cran = absent (le
-- visage d'avant) ; visOnglet = 1 (Visage) ou 2 (Traits).
--
-- AUCUN ASSET NEUF : le panneau de l'étape, recomposé en trois bandes (le
-- titre, le fond vide étiré, le bas du panneau). Même règle de locales que
-- l'onglet Barbe : tout est posé sur ArkCreator.
do
    local T = { onglet = { x = 1594, y = 203, w = 92, h = 30, pas = 97.5 }, y0 = 330, pas = 88, crans = 1 }
    local VALS = {}
    local ids

    -- La liste des curseurs et leurs libellés, assemblés une fois : ils sont
    -- lus à chaque image. ARK_TRAITS se lit à l'usage, son addon est chargé
    -- après celui-ci.
    local function Liste()
        if ids or not ARK_TRAITS then return ids end
        ids = {}
        for i, t in ipairs(ARK_TRAITS.LISTE) do ids[i] = { cle = t.cle, d = "tr_" .. t.cle, nom = t.nom } end
        T.crans = ARK_TRAITS.CRANS + 1
        for i = 1, T.crans do VALS[i] = (i - 1) .. "/" .. ARK_TRAITS.CRANS end
        return ids
    end

    function ArkCreator._TraitsActive()
        return step == 4 and D.visOnglet == 2 and Liste() ~= nil
    end

    function ArkCreator._TraitsReset(dest)
        for _, t in ipairs(Liste() or {}) do dest[t.d] = 1 end
        dest.visOnglet = 1
    end

    --- Ce qui part au serveur et sur le mannequin : TOUJOURS une table, des
    -- zéros quand rien n'est réglé. nil voudrait dire « écran d'avant » : le
    -- serveur garderait alors les traits de la fiche, on ne pourrait plus les
    -- retirer chez le chirurgien.
    function ArkCreator._Traits()
        local out = {}
        for _, t in ipairs(Liste() or {}) do out[t.cle] = math.Clamp((D[t.d] or 1) - 1, 0, T.crans - 1) end
        return out
    end

    --- Remplit l'écran depuis les formes d'un personnage (le chirurgien).
    function ArkCreator._TraitsDepuis(dest, flexes)
        local c = ARK_TRAITS and ARK_TRAITS.Lire(flexes)
        for _, t in ipairs(Liste() or {}) do dest[t.d] = (c and c[t.cle] or 0) + 1 end
    end

    --- Pose les zones de l'onglet ; vrai quand il remplace celles du visage.
    function ArkCreator._TraitsZones(z)
        if not Liste() then return false end
        local o = T.onglet
        for i = 1, 2 do z("trOng" .. i, o.x + (i - 1) * o.pas, o.y, o.w, o.h) end
        if D.visOnglet ~= 2 then return false end
        for i, t in ipairs(ids) do
            z(t.d, P3.piste.x - 8, T.y0 + (i - 1) * T.pas - 18, P3.piste.w + 16, 38)
        end
        return true
    end

    function ArkCreator._TraitsOnglets()
        if not Liste() then return end
        local o = T.onglet
        drawOnglet(o.x, o.y, o.w, o.h, "Visage", D.visOnglet ~= 2, "trOng1", true)
        drawOnglet(o.x + o.pas, o.y, o.w, o.h, "Traits", D.visOnglet == 2, "trOng2", true)
    end

    -- ark_cr_panel_visage.png (1205 x 1483 px, rendu à la moitié) : le titre
    -- (0..240), le fond vide entre « Forme des yeux » et « Pupilles » étiré
    -- (300..440), puis le bas du panneau sous la boîte du bandeau (1340..1483).
    -- Bords arrondis au pixel : des bords flottants laisseraient des joints.
    local BANDES = { { 0, 240 }, { 300, 440 }, { 1340, 1483 } }
    local BAS = 700
    local HAUTS = { P3.panel.y, P3.panel.y + 120, BAS - 71.5, BAS }
    local function Panneau()
        surface.SetMaterial(M("ark_cr_panel_visage"))
        surface.SetDrawColor(255, 255, 255, 255)
        local p = P3.panel
        local x0, x1 = math.floor(X(p.x)), math.floor(X(p.x + p.w))
        for i = 1, 3 do
            local b = BANDES[i]
            local ya, yb = math.floor(Y(HAUTS[i])), math.floor(Y(HAUTS[i + 1]))
            surface.DrawTexturedRectUV(x0, ya, x1 - x0, yb - ya, 0, b[1] / 1483, 1, b[2] / 1483)
        end
    end

    function ArkCreator._TraitsDessiner()
        Panneau()
        ArkCreator._TraitsOnglets()
        local pi = P3.piste
        for i, t in ipairs(ids) do
            local y = T.y0 + (i - 1) * T.pas
            local n = D[t.d] or 1
            draw.SimpleText(t.nom, "ArkCr_PLbl", X(pi.x - 4), Y(y - 36), C_W, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            img("ark_cr_piste", pi.x, y - 4.25, pi.w, 8.5)
            img("ark_cr_curseur", sliderX(pi.x, pi.w, Pos(t.d), T.crans) - 23.25, y - 24.5, 46.5, 49)
            draw.SimpleText(VALS[n] or "", "ArkCr_Val", X(pi.x + pi.w), Y(y - VAL_DECALE - 6),
                n > 1 and C_GOLD or C_PLACE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    --- clic ; vrai s'il a été traité
    function ArkCreator._TraitsClic(id)
        if id == "trOng1" or id == "trOng2" then
            local n = (id == "trOng2") and 2 or 1
            if D.visOnglet ~= n then
                Snd("click")
                D.visOnglet = n
                zonesSig = ""
            end
            return true
        end
        if string.sub(id, 1, 3) == "tr_" then
            drag = id
            return true
        end
        return false
    end

    --- glissement d'un curseur ; vrai s'il a été traité
    function ArkCreator._TraitsGlisse(quoi, mx)
        if not isstring(quoi) or string.sub(quoi, 1, 3) ~= "tr_" then return false end
        local n = math.Clamp(math.Round(sliderFromMouse(mx, P3.piste.x, P3.piste.w, T.crans)), 1, T.crans)
        if n ~= D[quoi] then
            D[quoi] = n
            previewDirty = true
            Snd("hover")
        end
        return true
    end

    function ArkCreator._TraitsAnimer()
        for _, t in ipairs(ids or {}) do Suivre(anim, t.d, D[t.d] or 1, 17) end
    end
end

-- ---------- cicatrices du corps (cl_creator_corps_page.lua) ----------
--
-- L'étape Cicatrice a deux onglets : « Visage », la page de toujours, et « Corps », une page à part (ARK_CORPS_PAGE) qui pose
-- ses zones, se dessine et répond aux clics elle-même. Sans elle, pas d'onglet et rien ne change.
(function()
    local ONG = { x = 1593, y = 230, w = 92, h = 30, pas = 97 }
    local LISTE = { "Visage", "Corps" }
    local branche, texte, ouvert = false, "", false
    local tourVu = 0

    local function Page() return _G.ARK_CORPS_PAGE end
    local function Actif() return step == 5 and D.corpsOnglet == 2 and Page() ~= nil end
    ArkCreator._CorpsActif = Actif

    local function Brancher()
        local p = Page()
        if not p or branche then return p end
        branche = true
        p.Brancher({
            X = X, Y = Y, L = L, M = M, img = img, imgC = imgC, Snd = Snd, Onglet = drawOnglet,
            hover    = function(id) return hoverAmt[id] or 0 end,
            drag     = function(id) drag = id end,
            sale     = function() previewDirty = true end,
            relancer = function() zonesSig = "" end,
            corps    = function() local iw = _G.ARK_CharCreator_InWorld return iw and iw.body end,
            sexe     = function() return D.sexe end,
            peau     = ArkCreator._FondPeau,
        })
        return p
    end

    --- Les cicatrices d'un personnage ("" pour un personnage neuf).
    function ArkCreator._CorpsDepuis(t)
        texte = isstring(t) and t or ""
        local p = Brancher()
        if p then p.Reset(texte) end
    end

    --- La chaîne à montrer et à envoyer. Sans la page, celle de la fiche repart telle quelle.
    function ArkCreator._CorpsTexte()
        local p = Page()
        return p and branche and p.Texte() or texte
    end

    --- Vrai quand l'onglet « Corps » remplace les zones du visage.
    function ArkCreator._CorpsZones(z)
        if not Page() then return false end
        for i = 1, 2 do z("coOng" .. i, ONG.x + (i - 1) * ONG.pas, ONG.y, ONG.w, ONG.h) end
        if not Actif() then return false end
        Brancher().Zones(z)
        return true
    end

    --- Les deux onglets, puis la page « Corps » si elle est ouverte ; vrai dans ce cas.
    function ArkCreator._CorpsDessiner()
        if not Page() then return false end
        for i = 1, 2 do
            drawOnglet(ONG.x + (i - 1) * ONG.pas, ONG.y, ONG.w, ONG.h, LISTE[i], (D.corpsOnglet == 2) == (i == 2), "coOng" .. i, true)
        end
        if not Actif() then return false end
        Brancher().Dessiner()
        return true
    end

    function ArkCreator._CorpsClic(id, mx, my)
        if id == "coOng1" or id == "coOng2" then
            local n = (id == "coOng2") and 2 or 1
            if D.corpsOnglet ~= n then
                Snd("click")
                D.corpsOnglet = n
                zonesSig = ""
            end
            return true
        end
        return Actif() and Brancher().Clic(id, mx, my) or false
    end

    function ArkCreator._CorpsGlisse(quoi, mx, my) return Actif() and Brancher().Glisse(quoi, mx, my) or false end
    function ArkCreator._CorpsMolette(id, delta)   return Actif() and Brancher().Molette(id, delta) or false end
    function ArkCreator._CorpsCamera()             return Actif() and Brancher().Camera() or nil end

    -- Le mannequin se retourne pour montrer le dos. L'angle de départ est relevé sur l'entité, qui change avec le sexe.
    local function Tourner(vise)
        local iw = _G.ARK_CharCreator_InWorld
        local corps = iw and iw.body
        if not IsValid(corps) then return end
        if tourVu == 0 and vise == 0 then return end
        tourVu = Lerp(math.min(1, FrameTime() * 7), tourVu, vise)
        if math.abs(tourVu - vise) < 0.2 then tourVu = vise end
        corps.ArkCrAngle = corps.ArkCrAngle or corps:GetAngles()
        corps:SetAngles(corps.ArkCrAngle + Angle(0, tourVu, 0))
    end

    function ArkCreator._CorpsAnimer()
        local ici = Actif()
        if ouvert and not ici then Page().Fermer() end
        ouvert = ici
        local c = ici and Brancher().Camera()
        Tourner(c and c.tour or 0)
    end

    --- L'écran se ferme : la page rend sa tenue au mannequin.
    function ArkCreator._CorpsFermer()
        if ouvert and Page() then Page().Fermer() end
        ouvert, branche, texte, tourVu = false, false, "", 0
    end
end)()

-- ---------- la camera suit ce qu'on regle ----------
--
-- Regler des sourcils en voyant le personnage en pied, c'est deviner. La camera
-- de creation de l'ecran de selection sait se rapprocher d'un point de la tete
-- (_G.ARK_CreatorCamFocus) et elle lerpe deja vers sa cible : il suffit de lui
-- dire OU regarder, le fondu vient tout seul.
--
-- On vise d'abord par ETAPE, puis plus finement quand le joueur attrape un
-- curseur precis — les sourcils sont plus haut que la machoire.
-- `hauteur` est en unites de MODELE, comptees depuis l'os de tete (la base du
-- crane) : la camera les remet a l'echelle du mannequin elle-meme. Une tete
-- fait une dizaine d'unites de haut, d'ou des valeurs a un chiffre.
-- `lateral` se regle PAR PLAN. En gros plan le visage remplit le cadre et un
-- fort decalage se lit bien ; en plan d'ensemble le meme chiffre plaque le
-- personnage contre le bord gauche. Moitie moins sur les deux etapes en pied.
local CAM_ETAPE = {
    [1] = { approche = 0.00, hauteur = 0.0, zoom =  0, lateral = 0.07 },   -- identite : en pied
    -- corps : RECUL et visee sur le tronc, pour voir ventre, hanches et jambes
    [2] = { approche = -0.55, hauteur = -16, zoom =  0, lateral = 0.07 },
    [3] = { approche = 0.46, hauteur = 4.0, zoom = 10, lateral = 0.20 },   -- pilosite
    [4] = { approche = 0.55, hauteur = 2.5, zoom = 14, lateral = 0.20 },   -- visage
    -- Cicatrice : le gros plan visage, tenu du début à la fin de l'étape.
    [5] = { approche = 0.66, hauteur = 3.0, zoom = 20, lateral = 0.20 },
    [6] = { approche = 0.00, hauteur = 0.0, zoom =  0, lateral = 0.07 },   -- faction : en pied
}

-- Le personnage se tient à GAUCHE, le menu occupe la droite. Fraction de la
-- distance à la tête, donc le cadrage tient de la même façon en plan large
-- comme en gros plan.
local CAM_LATERAL = 0.15
-- ÉTAPE 4 : AUCUNE ENTRÉE ICI, C'EST VOULU. Un cadrage par contrôle veut dire
-- un zoom à chaque fois que la souris passe de « Taille » à « Inclinaison », et
-- un dézoom dès qu'elle sort d'un contrôle. Sur une étape où l'on fait
-- constamment des allers-retours entre le pavé, les curseurs et les couleurs,
-- ça donne le mal de mer. L'étape entière garde donc UN cadrage, posé une fois
-- par CAM_ETAPE[5], et la caméra ne bouge plus tant qu'on y est.
local CAM_DETAIL = {
    sourcils = { approche = 0.62, hauteur =  3.5, zoom = 16, lateral = 0.20 },
    yeux     = { approche = 0.64, hauteur =  3.0, zoom = 18, lateral = 0.20 },
    pupilles = { approche = 0.66, hauteur =  3.0, zoom = 20, lateral = 0.20 },
    nez      = { approche = 0.64, hauteur =  2.0, zoom = 18, lateral = 0.20 },
    machoire = { approche = 0.62, hauteur =  0.5, zoom = 16, lateral = 0.20 },
    bandeau  = { approche = 0.58, hauteur =  4.5, zoom = 14, lateral = 0.20 },
    grille   = { approche = 0.50, hauteur =  5.0, zoom = 12, lateral = 0.20 },
    taille   = { approche = 0.00, hauteur =  0.0, zoom =  0, lateral = 0.07 },
}

-- Une seule table réutilisée : ce champ est lu par la caméra à chaque image,
-- en fabriquer une nouvelle serait une allocation par image.
local camFocus = { approche = 0, hauteur = 0, zoom = 0, lateral = 0 }

local function MajCamera()
    local z = CAM_DETAIL[drag or hoverId or ""] or CAM_ETAPE[step] or CAM_ETAPE[1]
    -- L'onglet « Barbe » garde un seul cadrage, sur le bas du visage.
    if ArkCreator._BarbeActive() then z = CAM_DETAIL.machoire end
    -- L'onglet « Traits » aussi : tout le visage, de face.
    if ArkCreator._TraitsActive() then z = CAM_DETAIL.nez end
    -- La page « Corps » dit elle-meme quoi montrer.
    z = ArkCreator._CorpsCamera() or z
    camFocus.approche = z.approche
    camFocus.hauteur  = z.hauteur
    camFocus.zoom     = z.zoom
    camFocus.lateral  = z.lateral or CAM_LATERAL
    camFocus.os       = z.os
    _G.ARK_CreatorCamFocus = camFocus
end

-- ---------- le pas d'animation, une fois par image ----------
--
-- Tout ce qui bouge sans qu'on le lui demande passe par ici : les curseurs qui
-- rejoignent leur cran, les bandes de couleurs qui glissent, la grille qui se
-- remplit. Une seule fonction, appelée par le Think — et posée sur la table
-- GLOBALE, parce que le corps d'ArkCreator.Open frôle les 60 upvalues que
-- LuaJIT autorise (voir ArkCreator.Reinitialiser).
--
-- Les curseurs restent CRANTÉS : `D` ne contient jamais qu'un entier, c'est lui
-- qui part au serveur. Seule la position dessinée est continue.
local GLISSE_CRAN   = 17   -- curseurs : vif, on doit sentir le cran
local GLISSE_DEFILE = 13   -- bandes et grille : plus posé, c'est du parcours

function ArkCreator._Animer()
    Suivre(anim, "taille",   D.taille,   GLISSE_CRAN)
    for _, id in ipairs(ArkCreator._SilIds) do Suivre(anim, id, D[id], GLISSE_CRAN) end
    Suivre(anim, "sourcils", D.sourcils, GLISSE_CRAN)
    Suivre(anim, "machoire", D.machoire, GLISSE_CRAN)
    Suivre(anim, "yeux",     D.yeux,     GLISSE_CRAN)

    Suivre(anim, "nez",      D.nez,      GLISSE_CRAN)
    Suivre(anim, "kg",       D.kg,       GLISSE_CRAN)
    Suivre(anim, "grade",    D.grade,    GLISSE_CRAN)
    Suivre(anim, "nature",   D.nature,   GLISSE_CRAN)
    Suivre(anim, "nature2",  D.nature2,  GLISSE_CRAN)
    Suivre(anim, "nature3",  D.nature3,  GLISSE_CRAN)

    Suivre(defile, "cheveux", scrollHair,     GLISSE_DEFILE)
    Suivre(defile, "coulCh",  scrollCoul.ch,  GLISSE_DEFILE)
    Suivre(defile, "coulSo",  scrollCoul.so,  GLISSE_DEFILE)
    Suivre(defile, "coulBa",  scrollCoul.ba,  GLISSE_DEFILE)
    ArkCreator._BarbeAnimer()
    ArkCreator._CouleursAnimer()
    ArkCreator._TraitsAnimer()
    Suivre(defile, "bandeau", scrollBandeau,  GLISSE_DEFILE)
    Suivre(defile, "marque",  scrollMarque,   GLISSE_DEFILE)

    MajCamera()
    ArkCreator._MajCheveux()
    ArkCreator._MajBarbe()
    ArkCreator._MajCouleurs()
    ArkCreator._CorpsAnimer()
end

-- ---------- préchargement étalé ----------
local WARM = { "ark_cr_bg", "ark_cr_panel_id", "ark_cr_panel_pilo", "ark_cr_panel_visage",
    "ark_cr_panel_cicatrice", "ark_cr_panel_faction", "ark_cr_champ", "ark_cr_piste",
    -- ark_cr_tatouages (3072) et ark_cr_peintures (2048) NE SONT PAS ICI : le
    -- prechargement tourne des l'ecran de selection, pour tout le monde et a
    -- chaque connexion, et ces deux-la valent cinquante mega-octets de memoire
    -- video qu'un joueur qui ne dessine aucune marque ne devrait pas payer. Ils
    -- se chargent au clic sur leur onglet.
    "ark_cr_marques", "ark_cr_uvface",
    "ark_cr_curseur", "ark_cr_homme", "ark_cr_femme", "ark_cr_suivant", "ark_cr_bar_back",
    "ark_cr_bar_fill", "ark_cr_bar_tip", "ark_cr_losange", "ark_cr_losange_off",
    "ark_cr_slot_hair", "ark_cr_sb_back", "ark_cr_sb_thumb", "ark_cr_piste_mini",
    "ark_cr_curseur_mini", "ark_cr_fac_konoha", "ark_cr_fac_kiri" }
for _, s in ipairs(STEPS) do
    WARM[#WARM + 1] = "ark_cr_ico_" .. s.ico
    WARM[#WARM + 1] = "ark_cr_ico_" .. s.ico .. "_on"
end
for i = 1, VIG_PEAU do WARM[#WARM + 1] = "ark_cr_peau" .. i end
for i = 1, VIG_CHEVEU do WARM[#WARM + 1] = "ark_cr_cheveu" .. i end
for i = 1, VIG_BANDEAU do WARM[#WARM + 1] = "ark_cr_bandeau" .. i end
-- PRÉCHARGEMENT À LA DEMANDE, PAS AU CHARGEMENT DE LA MAP.
--
-- Les 85 PNG de cet écran pèsent ~46 Mo une fois décodés en mémoire vidéo (un
-- .png donne une texture non compressée et sans mipmap : le fond fait 1920×1080
-- à lui seul, et chacun des cinq panneaux est exporté en 1205×1500). Les
-- charger dans InitPostEntity, c'était faire payer ça à TOUS les joueurs, à
-- chaque map, pour un écran qu'on ouvre une fois par personnage.
--
-- On les tire donc au moment où l'écran s'ouvre : le fond et le panneau de la
-- première étape tout de suite, le reste par petits paquets pendant que le
-- joueur tape son nom.
local warmDone = false

-- Appelé par l'écran de SÉLECTION dès qu'il s'ouvre. Le joueur regarde ses
-- personnages : la file a tout le temps de passer, et cliquer sur « + » ne
-- coûte plus rien. C'est là que se jouait l'à-coup à l'ouverture.
function ArkCreator.Precharger()
    if warmDone then return end
    warmDone = true
    local idx = 0
    timer.Create("ArkCr_Warm", 0.1, math.ceil(#WARM / 3), function()
        for n = 1, 3 do
            idx = idx + 1
            if WARM[idx] then M(WARM[idx]) end
        end
    end)
end

-- Filet, si l'écran s'ouvre sans que la sélection ait préchargé (console,
-- chirurgien) : on tire tout de suite les trois matériaux de la première image,
-- le reste suit par la file. Sans eux, la première frame serait un damier.
local function Warm()
    if warmDone then return end
    M("ark_cr_bg") M("ark_cr_panel_id") M("ark_cr_suivant")
    ArkCreator.Precharger()
end

-- ---------- ouverture / fermeture ----------
-- La liste arrive du serveur, « Aucun » en tête. On ne la tronque pas : un KG
-- gagné puis rendu invisible parce qu'il arrive en quatrième position, c'est un
-- ticket support. Le curseur s'étale sur autant de crans qu'il y a d'entrées.
function ArkCreator.SetKgs(liste)
    ArkCreator.KGS = (istable(liste) and #liste > 0) and liste or { "Aucun" }
    D.kg = 1
    ArkCreator._KgPrevenu = nil
    zonesSig = ""
end

-- Démontage commun à l'abandon et à la création réussie. `rendreLeSlot` remet
-- le mannequin de démonstration en place : à garder pour un abandon, à sauter
-- quand le personnage vient d'être créé (l'écran de sélection va se recharger
-- avec la vraie fiche).
local function Teardown(rendreLeSlot)
    camOn = false
    _G.ARK_CreatorScaleMul = nil
    _G.ARK_CreatorInWorld  = nil
    _G.ARK_CreatorCamFocus = nil
    if _G.ARK_CharacterCreator == frame then _G.ARK_CharacterCreator = nil end
    if IsValid(frame) then frame:Remove() end
    frame, eNom, ePrenom = nil, nil, nil
    ArkCreator._frame = nil
    inputActive, drag, hoverId = nil, nil, nil
    sortieAt = nil
    ArkCreator._LibererCheveux()
    ArkCreator._CorpsFermer()

    local edition = ArkCreator.Edition
    ArkCreator.Edition   = false
    ArkCreator.Animation = false
    -- Une naissance abandonnée reste en attente côté serveur : l'écran de
    -- sélection la reproposera. Gardée ici, elle préremplirait la création
    -- suivante, même ordinaire.
    ArkCreator.Naissance = nil

    -- Les deux drapeaux de l'ancien parcours. `ARK_CreatingAnimationChar`
    -- n'etait remis a false que par des ecrans qu'on ne construit plus : reste
    -- pose, il enverrait la creation SUIVANTE sur l'ancienne page. Et
    -- `ARK_REOPEN_ANIMATOR` ferait rouvrir l'ecran animateur par-dessus
    -- lui-meme a la prochaine liste.
    _G.ARK_IS_EDITING_MODE      = false
    _G.ARK_CreatingAnimationChar = false
    if rendreLeSlot then _G.ARK_REOPEN_ANIMATOR = false end

    local iw = _G.ARK_CharCreator_InWorld

    if edition then
        -- La mise en scène du chirurgien monte son propre décor et cache le
        -- joueur : la laisser debout, c'est un joueur invisible avec une caméra
        -- bloquée jusqu'à la reconnexion.
        if _G.ARK_CloseSurgeonInWorld then _G.ARK_CloseSurgeonInWorld() end
    elseif rendreLeSlot then
        -- Chaque écran reprend SA scène : l'animateur et la sélection ont chacun
        -- leur copie des slots, rendre l'une ne rend pas l'autre.
        if iw and iw.animMode then
            if _G.ARK_AnimExitCreation then _G.ARK_AnimExitCreation() end
        elseif _G.ARK_CharSelect_ExitCreation then
            _G.ARK_CharSelect_ExitCreation()
        end
    end
end

function ArkCreator.Close()
    if not IsValid(frame) then return end
    Emit("close")
    Teardown(true)
end

-- ═══════════════════════════════════════════════════════════════
--  MODE ÉDITION — le chirurgien
-- ═══════════════════════════════════════════════════════════════
--
-- Le même écran, rouvert sur un personnage qui existe. Trois différences, et
-- pas une de plus : le nom ne se change pas chez un chirurgien esthétique, le
-- village non plus, et « Terminer » met à jour au lieu de créer.
--
-- Le drapeau vit sur la table GLOBALE : ArkCreator.Open est à la limite des
-- 60 upvalues que LuaJIT autorise, une variable locale de plus ne compilerait
-- pas (voir ArkCreator.Reinitialiser).
ArkCreator.Edition = false

-- PERSONNAGE D'ANIMATION. Même écran, deux réglages de plus à la dernière
-- étape : le rang et l'affinité. Un joueur ne choisit ni l'un ni l'autre — il
-- les gagne — mais un personnage de scène n'est pas un joueur, et naître kage
-- sans nature n'a de sens pour personne.
--
-- Le drapeau ne donne AUCUN droit : le serveur revérifie que le demandeur est
-- bien animateur avant de créer quoi que ce soit dans ce pool.
ArkCreator.Animation = false

function ArkCreator.OuvrirAnimation()
    if IsValid(frame) then return end
    ArkCreator.Reinitialiser()
    ArkCreator.Animation = true
    ArkCreator.Open()
end

-- ═══════════════════════════════════════════════════════════════
--  OUTILS : AU HASARD, MES PERSONNAGES, CODE D'APPARENCE (12/12/2026)
-- ═══════════════════════════════════════════════════════════════
--
-- Trois petits boutons en bas a gauche, a cote de la fleche de retour :
--   * « Au hasard » tire ce que montre l'onglet ouvert (carnation et taille,
--     silhouette, coiffure, barbe, visage, traits) ; « Annuler » le reprend ;
--   * « Mes personnages » reprend l'apparence d'un autre personnage du compte
--     (la liste que l'ecran de selection a deja recue) ;
--   * « Code » copie l'apparence en un texte a partager, ou en colle un.
-- Tout reste dans l'ecran : rien ne part au serveur avant « Terminer », qui
-- reborne de toute facon chaque valeur (ark_creator_sv.lua).
--
-- Dans une fonction et pas dans un bloc `do` : ce fichier est pres du plafond
-- de 200 locales actives, et celles d'un bloc comptent avec celles du fichier.
(function()
    local O = { y = 960, h = 34, x0 = 176, ecart = 14 }
    local BOUTONS = {
        { id = "outHasard", txt = "Au hasard",        w = 132 },
        { id = "outPersos", txt = "Mes personnages",  w = 186 },
        { id = "outCode",   txt = "Code d'apparence", w = 196 },
    }
    local ANNULER = { x = 176, y = 1000, w = 132, h = 26 }
    -- les champs qui ne sont PAS de l'apparence : jamais tires, copies ni colles
    local HORS = { nom = true, prenom = true, faction = true, kg = true, grade = true, nature = true,
                   nature2 = true, nature3 = true, marqueSlot = true, famille = true, oeilSlot = true,
                   pilOnglet = true, visOnglet = true, corpsOnglet = true, pilOrigine = true, sourcDet = true }
    local avant, avantCorps, avantJusque = nil, "", 0
    local MAX_CODE = 4000

    local function R(a, b) return math.random(a, math.max(a, b)) end

    -- les cles de la barbe et des traits, relues dans leurs listes : une cle
    -- inventee dans un code colle n'entre pas dans D
    local function CleListe(cle)
        local z = string.match(cle, "^pill?_(.+)$")
        if z and ARK_PILOSITE then
            for _, zz in ipairs(ARK_PILOSITE.ZONES) do if zz.cle == z then return true end end
        end
        local t = string.match(cle, "^tr_(.+)$")
        if t and ARK_TRAITS then
            for _, tt in ipairs(ARK_TRAITS.LISTE) do if tt.cle == t then return true end end
        end
        return false
    end

    local function Garde(cle)
        -- c2_* : la seconde coupe, au chirurgien seulement
        if not isstring(cle) or HORS[cle] or string.sub(cle, 1, 3) == "c2_" then return false end
        return DEFAUT[cle] ~= nil or CleListe(cle)
    end

    local function Defaut(cle)
        if DEFAUT[cle] ~= nil then return DEFAUT[cle] end
        if string.match(cle, "^pill_") then return 10 end
        if string.match(cle, "^pil_") then return 0 end
        if string.match(cle, "^tr_") then return 1 end
    end

    -- le bouton n'apparait que si le compte a au moins un personnage
    function ArkCreator._APersos()
        local l = _G.ARK_MesPersos
        return istable(l) and l[1] ~= nil
    end

    -- « Au hasard » seulement sur les etapes d'apparence (1 a 4), « Mes
    -- personnages » seulement si le compte en a
    local function Montre(i)
        if i == 1 then return step <= 4 end
        if i == 2 then return ArkCreator._APersos() end
        return true
    end

    -- les boutons visibles se serrent a gauche : pas de trou quand l'un est cache
    local function Bouton(i)
        local b, x = BOUTONS[i], O.x0
        for j = 1, i - 1 do
            if Montre(j) then x = x + BOUTONS[j].w + O.ecart end
        end
        return b, x
    end

    function ArkCreator._OutilsZones(z)
        for i = 1, #BOUTONS do
            local b, x = Bouton(i)
            if Montre(i) then z(b.id, x, O.y, b.w, O.h) end
        end
        if avant then z("outAnnuler", ANNULER.x, ANNULER.y, ANNULER.w, ANNULER.h) end
    end

    function ArkCreator._OutilsDessiner()
        for i = 1, #BOUTONS do
            local b, x = Bouton(i)
            if Montre(i) then
                local hv = hoverAmt[b.id] or 0
                -- l'image du bouton « Suivant » a des marges : on la cale pour que
                -- sa partie pleine tombe exactement sur la zone cliquable
                local iw, ih = (b.w + 4 * hv) / 0.805, (O.h + 2 * hv) / 0.504
                img("ark_cr_suivant", x - 2 * hv - 0.0976 * iw, O.y - hv - 0.248 * ih, iw, ih)
                draw.SimpleText(b.txt, "ArkCr_Val", X(x + b.w / 2), Y(O.y + O.h / 2), C_INK,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        if avant and RealTime() < avantJusque then
            local hv = hoverAmt.outAnnuler or 0
            draw.SimpleText("Annuler", "ArkCr_Val", X(ANNULER.x + ANNULER.w / 2), Y(ANNULER.y + ANNULER.h / 2),
                hv > 0.5 and C_GOLD or C_W, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- ── avant / apres ──
    local function Retenir()
        avant = {}
        for k, v in pairs(D) do avant[k] = v end
        avantCorps = ArkCreator._CorpsTexte()   -- les cicatrices du corps vivent dans leur page, hors de D
        avantJusque = RealTime() + 30
        zonesSig = ""
    end

    local function Rafraichir()
        RefreshCounts()
        if ArkCreator._MajYeuxLabels then ArkCreator._MajYeuxLabels() end
        if ArkCreator._CentrerBandes then ArkCreator._CentrerBandes() end
        previewDirty = true
        zonesSig = ""
    end

    local function Remettre(aussiTaille)
        for k, v in pairs(DEFAUT) do
            if Garde(k) and (aussiTaille or k ~= "taille") then D[k] = v end
        end
        if ArkCreator._BarbeReset then ArkCreator._BarbeReset(D) end
        local onglet = D.visOnglet
        if ArkCreator._TraitsReset then ArkCreator._TraitsReset(D) end
        D.visOnglet = onglet
    end

    -- Rebornees comme le reste ; la page n'est touchee que si le texte change (elle reviendrait a sa premiere zone).
    local function CorpsEn(t)
        t = ARK_MARQUES_CORPS and ARK_MARQUES_CORPS.Propre(t) or ""
        if t ~= ArkCreator._CorpsTexte() then ArkCreator._CorpsDepuis(t) end
    end

    local function Annuler()
        if not avant then return end
        for k in pairs(D) do if avant[k] == nil then D[k] = nil end end
        for k, v in pairs(avant) do D[k] = v end
        avant = nil
        CorpsEn(avantCorps)
        Rafraichir()
    end

    -- ── au hasard ──
    local function TeinteYeux(slot, t)
        local h, s, v = ARK_YEUX.RGBversHSV(t.r, t.g, t.b)
        D["o" .. slot .. "h"], D["o" .. slot .. "s"], D["o" .. slot .. "v"] = math.Round(h), math.Round(s * 100), math.Round(v * 100)
    end

    local function Hasard()
        if step == 1 then
            D.peau   = R(1, math.min(CR.peau, VIG_PEAU))
            D.taille = R(1, CR.taille)
        elseif step == 2 then
            for _, id in ipairs(ArkCreator._SilIds) do
                D[id] = (math.random() < 0.6) and (11 + R(-5, 5)) or 11
            end
        elseif step == 3 and D.pilOnglet == 2 then
            if D.sexe ~= "homme" or not ARK_PILOSITE then return false end
            ArkCreator._BarbeReset(D)
            if math.random() < 0.8 then
                for _, z in ipairs(ARK_PILOSITE.ZONES) do
                    if math.random() < 0.45 then
                        D["pil_" .. z.cle]  = R(1, ARK_PILOSITE.NbChoix and ARK_PILOSITE.NbChoix(z) or #z.choix)
                        D["pill_" .. z.cle] = R(1, 10)
                    end
                end
            end
            D.pilCoul, D.pilLibre = 0, false
        elseif ArkCreator._CouleursActive() then
            return ArkCreator._CouleursHasard()
        elseif step == 3 then
            D.cheveux = R(1, CR.cheveux)
            -- 4 fois sur 5 une teinte naturelle (le debut du nuancier), sinon toutes
            local c = R(1, math.min(CR.couleurCheveux, VIG_CHEVEU, (math.random() < 0.8) and 10 or 99))
            D.couleurCheveux, D.couleurSourcils = c, c
            D.chevLibre, D.sourcLibre, D.chevMode = false, false, ""
            D.sourcils = R(1, CR.sourcils)
            D.machoire = R(1, CR.machoire)
        elseif step == 4 and D.visOnglet == 2 then
            if not ARK_TRAITS then return false end
            for _, t in ipairs(ARK_TRAITS.LISTE) do
                D["tr_" .. t.cle] = (math.random() < 0.5) and 1 or R(2, ARK_TRAITS.CRANS + 1)
            end
        elseif step == 4 then
            D.facePreset = ""
            local preset = (D.sexe == "femme" and ARK_FACE and math.random() < 0.5)
                and ARK_FACE.Presets[R(1, #ARK_FACE.Presets)] or nil
            if preset then
                D.facePreset = preset.id
                for _, c in ipairs({ "yeux", "sourcils", "machoire", "nez" }) do
                    D[c] = CAT.IndexMorph(c, D.sexe, preset.flexes)
                end
            else
                D.yeux, D.nez = R(1, CR.yeux), R(1, CR.nez)
            end
            if ARK_YEUX then
                local t = ARK_YEUX.TEINTES[R(1, #ARK_YEUX.TEINTES)]
                TeinteYeux(1, t)
                TeinteYeux(2, (math.random() < 0.05) and ARK_YEUX.TEINTES[R(1, #ARK_YEUX.TEINTES)] or t)
                D.iris, D.pupille = R(2, 4), R(2, 4)
            end
        else
            return false
        end
        return true
    end

    -- ── le code d'apparence ──
    local function Arrondi(v)
        if math.floor(v) == v then return v end
        return math.Round(v, 3)
    end

    function ArkCreator._CodeApparence()
        local t = { v = 1 }
        for k, v in pairs(D) do
            if Garde(k) and v ~= Defaut(k) and (isnumber(v) or isbool(v) or isstring(v)) then
                t[k] = isnumber(v) and Arrondi(v) or v
            end
        end
        local corps = ArkCreator._CorpsTexte()
        if corps ~= "" then t.corps = corps end
        local z = util.Compress(util.TableToJSON(t))
        if not z then return nil end
        return "ARK1-" .. string.gsub(util.Base64Encode(z, true) or "", "%s", "")
    end

    local function Lire(code)
        code = string.gsub(tostring(code or ""), "%s", "")
        local corps = string.match(code, "^ARK1%-([%w%+/=]+)$")
        if not corps or #corps > MAX_CODE then return nil end
        local z = util.Base64Decode(corps)
        if not z or z == "" then return nil end
        local json = util.Decompress(z, 32768)
        if not json or json == "" then return nil end
        local ok, t = pcall(util.JSONToTable, json)
        if not ok or not istable(t) then return nil end
        return t
    end

    -- Chaque valeur collee est rebornee comme si un curseur l'avait posee.
    local function Nombre(v)
        v = tonumber(v)
        if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
        return v
    end

    local function Borne(cle, v)
        if cle == "sexe" then return (v == "femme" or v == "homme") and v or nil end
        if cle == "facePreset" then
            if v == "" then return "" end
            return (isstring(v) and ARK_FACE and ARK_FACE.ById[v]) and v or nil
        end
        if isbool(Defaut(cle)) then return v == true end
        if cle == "chevMode" then return ARK_CHEVEUX2 and ARK_CHEVEUX2.Ouvert(v) and v or nil end
        v = Nombre(v)
        if not v then return nil end
        local lo, hi, entier = 1, nil, true
        local m = string.match
        if CR[cle] then hi = CR[cle]
        elseif cle == "couleurSourcils" or cle == "couleurCheveux2" then hi = CR.couleurCheveux
        elseif cle == "chevP1" or cle == "chevP2" then return math.Clamp(math.Round(v / 5) * 5, 0, 100)
        elseif m(cle, "^sil_") then hi = 21
        elseif m(cle, "^tr_") then hi = ARK_TRAITS and ARK_TRAITS.CRANS + 1 or 1
        elseif m(cle, "^pill_") then hi = 10
        elseif m(cle, "^pil_") then
            lo, hi = 0, 0
            for _, z in ipairs(ARK_PILOSITE and ARK_PILOSITE.ZONES or {}) do
                if "pil_" .. z.cle == cle then hi = ARK_PILOSITE.NbChoix and ARK_PILOSITE.NbChoix(z) or #z.choix end
            end
        elseif cle == "pilCoul" then lo, hi = 0, #(CAT.Cheveux or {})
        elseif cle == "iris" then hi = ARK_YEUX and #ARK_YEUX.IRIS or 5
        elseif cle == "pupille" then hi = ARK_YEUX and #ARK_YEUX.PUPILLE or 5
        elseif m(cle, "^o%d+f$") then lo, hi = 0, ARK_YEUX and ARK_YEUX.FORMES and #ARK_YEUX.FORMES or 0
        elseif m(cle, "^m%d+id$") then lo, hi = 0, 100000
        elseif m(cle, "^m%d+f$") then hi = ARK_MARQUES and ARK_MARQUES.NbFamilles() or 1
        elseif m(cle, "^m%d+[xy]$") then lo, hi, entier = 0, 1, false
        elseif m(cle, "^m%d+t$") then
            lo, hi = ARK_MARQUES and ARK_MARQUES.TAILLE_MIN or 18, ARK_MARQUES and ARK_MARQUES.TAILLE_MAX or 220
        elseif m(cle, "^m%d+a$") then lo, hi = 0, 359
        elseif m(cle, "^[om]%d+h$") or m(cle, "H$") then lo, hi = 0, 360
        elseif m(cle, "^[om]%d+[sv]$") or m(cle, "[SV]$") then lo, hi = 0, 100
        else return nil end
        v = math.Clamp(v, lo, hi)
        return entier and math.Round(v) or v
    end

    local function Coller(code)
        local t = Lire(code)
        if not t then Erreur("Code d'apparence illisible.") return end
        -- chez le chirurgien le sexe ne change pas (la retouche ne l'enregistre pas)
        local s = Borne("sexe", t.sexe) or "homme"
        if ArkCreator.Edition and s ~= D.sexe then Erreur("Ce code est celui d'un autre sexe.") return end
        Retenir()
        Remettre(true)   -- un code porte aussi la taille
        D.sexe = s
        RefreshCounts()                       -- les bornes du visage suivent le sexe
        for k, v in pairs(t) do
            if k ~= "sexe" and Garde(k) then
                local b = Borne(k, v)
                if b ~= nil then D[k] = b end
            end
        end
        CorpsEn(t.corps)
        -- une marque hors de la liste de sa famille ne part pas
        if ARK_MARQUES then
            for i = 1, ARK_MARQUES.NB_MARQUES do
                local id, f = D["m" .. i .. "id"] or 0, D["m" .. i .. "f"] or 1
                if id > 0 and not ARK_MARQUES.Entree(f, id) then D["m" .. i .. "id"] = 0 end
            end
        end
        Rafraichir()
        Snd("click")
    end

    -- ── mes personnages ──
    local function Reprendre(fiche)
        if not istable(fiche) then return end
        local f = {}
        for k, v in pairs(fiche) do f[k] = v end
        -- une liste recue avant que le serveur n'envoie le sexe : on garde celui de l'ecran
        if f.ark_sex == nil then f.ark_sex = (D.sexe == "femme") and "Femme" or "Homme" end
        local s = (f.ark_sex == "Femme") and "femme" or "homme"
        if ArkCreator.Edition and s ~= D.sexe then Erreur("Ce personnage est d'un autre sexe.") return end
        Retenir()
        Remettre()
        ArkCreator._ApparenceDepuis(D, f, "")
        CorpsEn(f.ark_marques_corps)
        Rafraichir()
        Snd("click")
    end

    local function MenuPersos()
        local liste = _G.ARK_MesPersos
        if not istable(liste) or #liste == 0 then Erreur("Aucun autre personnage sur ce compte.") return end
        -- chez le chirurgien, seulement les personnages du meme sexe
        local ok = {}
        for _, c in ipairs(liste) do
            local s = (c.ark_sex == "Femme") and "femme" or "homme"
            if not ArkCreator.Edition or c.ark_sex == nil or s == D.sexe then ok[#ok + 1] = c end
        end
        if #ok == 0 then Erreur("Aucun personnage a reprendre.") return end
        local menu = DermaMenu()
        for _, c in ipairs(ok) do
            local nom = string.Trim(tostring(c.ark_firstname or ""))
            if nom == "" then nom = "Sans nom" end
            if tonumber(c.ark_is_dead) == 1 then nom = nom .. " (mort)" end
            menu:AddOption(nom, function() Reprendre(c) end)
        end
        menu:Open()
    end

    local function MenuCode()
        local menu = DermaMenu()
        menu:AddOption("Copier mon code", function()
            local code = ArkCreator._CodeApparence()
            if not code then return end
            SetClipboardText(code)
            if ARK_ShowLocalNotification then
                ARK_ShowLocalNotification("CODE COPIÉ", "Collez-le pour le partager.", "info", 4)
            end
        end)
        menu:AddOption("Coller un code", function()
            if not ARK_UI or not ARK_UI.Prompt then return end
            ARK_UI.Prompt{ title = "CODE D'APPARENCE", text = "Collez le code (Ctrl+V).",
                           placeholder = "ARK1-...", confirm = "APPLIQUER",
                           onConfirm = function(v) Coller(v) end }
        end)
        menu:Open()
    end

    function ArkCreator._OutilsClic(id)
        if id == "outHasard" then
            if step > 4 then return true end
            Retenir()
            if Hasard() then Rafraichir() Snd("click") else avant = nil end
            return true
        elseif id == "outPersos" then
            MenuPersos()
            return true
        elseif id == "outCode" then
            MenuCode()
            return true
        elseif id == "outAnnuler" then
            if avant and RealTime() < avantJusque then Annuler() Snd("back") end
            return true
        end
        return false
    end

    -- pour les essais hors jeu
    ArkCreator._OutilsColler = Coller
    ArkCreator._OutilsReprendre = Reprendre
end)()

function ArkCreator.OuvrirEdition(fiche)
    if not istable(fiche) or not CAT then return end
    if IsValid(frame) then return end

    local D2 = ArkCreator.Data
    ArkCreator.Reinitialiser()

    D2.faction = string.lower(fiche.ark_faction or "kiri")
    if not CAT.Factions[D2.faction] then D2.faction = "kiri" end
    ArkCreator.GradeEdition = fiche.ark_grade or "genin"
    D2.taille         = CAT.CranTaille(fiche.ark_scale, ArkCreator.GradeEdition)

    -- LE NOM, MODIFIABLE CHEZ LE CHIRURGIEN. La fiche le garde en une chaîne,
    -- « Prénom Nom » : le premier mot est le prénom, le reste le nom.
    local complet = string.Trim(tostring(fiche.ark_firstname or ""))
    ArkCreator.NomOrigine = complet
    D2.prenom = string.match(complet, "^(%S+)") or ""
    D2.nom    = string.Trim(string.match(complet, "^%S+%s+(.+)$") or "")

    -- la silhouette de la fiche, sinon celle que le serveur diffuse pour soi
    ArkCreator._ApparenceDepuis(D2, fiche, LocalPlayer():GetNWString("CharacterSilhouette", ""))
    ArkCreator._CoupeDepuis(D2, fiche)

    ArkCreator.Edition = true
    ArkCreator.Open()

    -- UNE PUPILLE DE BOUTIQUE EQUIPEE MASQUE L'IRIS : le reglage d'ici
    -- s'enregistre, mais ne se verra qu'une fois la pupille retiree depuis la
    -- boutique (Reroll pupilles, carte « Ma pupille »). On le dit en entrant
    -- plutot que de laisser le joueur regler dans le vide.
    local RP = ARK_REROLL_PUPILS
    if RP and RP.EstPupille and ARK_ShowLocalNotification
       and (RP.EstPupille(fiche.ark_eye_submat_left) or RP.EstPupille(fiche.ark_eye_submat_right)) then
        ARK_ShowLocalNotification("IRIS MASQUÉ", "Retirez votre pupille en boutique.", "info", 8)
    end
end

--- L'APPARENCE D'UNE FICHE, sans le nom, le village ni la taille : le
-- chirurgien (ci-dessus) et « Mes personnages » (outils, plus bas) la lisent
-- de la meme facon. `silRepli` sert quand la fiche n'a pas de silhouette.
function ArkCreator._ApparenceDepuis(D2, fiche, silRepli)
    D2.sexe    = (fiche.ark_sex == "Femme") and "femme" or "homme"

    D2.peau           = CAT.IndexPeau(fiche.ark_skin_color)
    ArkCreator._CheveuxDepuis(D2, "", fiche.ark_hair_submat)
    -- Vide, les sourcils suivent les cheveux, une couleur libre comprise. Ecrits et pareils aux cheveux, ils sont
    -- detaches quand meme : c'est l'autre coupe qui n'a pas la meme teinte.
    local brow = (fiche.ark_brow_submat or "") ~= "" and fiche.ark_brow_submat or fiche.ark_hair_submat
    ArkCreator._ReprendreCouleur(D2, "sourc", brow)
    D2.sourcDet = (fiche.ark_brow_submat or "") ~= "" and fiche.ark_brow_submat == fiche.ark_hair_submat
    ArkCreator._ReprendreCouleur(D2, "band",  fiche.ark_bandeau_submat)
    D2.couleurSourcils = CAT.IndexCouleurCheveux(brow)
    -- Deux couleurs : les sourcils suivent la premiere.
    if D2.chevMode ~= "" and brow == fiche.ark_hair_submat then ArkCreator._SourcilsSuivent(D2) end
    -- L'IRIS DEJA PORTE. Vide pour les personnages d'avant : ils gardent le
    -- reglage par defaut, et leur ancien materiau d'oeil tant qu'ils ne
    -- touchent a rien.
    if ARK_YEUX then
        local y = ARK_YEUX.Decoder(fiche.ark_yeux)
        if y then
            D2.iris, D2.pupille = y.i, y.p
            D2.o1f, D2.o2f = y.fg or 0, y.fd or 0
            for i, c in ipairs({ y.g, y.d }) do
                local hh, ss, vv = ARK_YEUX.RGBversHSV(c[1], c[2], c[3])
                D2["o" .. i .. "h"] = math.Round(hh)
                D2["o" .. i .. "s"] = math.Round(ss * 100)
                D2["o" .. i .. "v"] = math.Round(vv * 100)
            end
        end
    end
    D2.bandeau        = CAT.IndexBandeau(fiche.ark_bandeau_submat)
    ArkCreator._SilDepuis(D2, isstring(fiche.ark_silhouette) and fiche.ark_silhouette or silRepli or "")

    -- La coiffure est stockée en bodygroup LOCAL plus modèle de tête ; la grille
    -- parle en position. On repasse par l'index global pour faire le chemin.
    local bgLocal = tonumber(fiche.ark_hair_bodygroup) or 0
    local glob    = bgLocal
    if _G.ARK_GetGlobalHairIndex then
        glob = _G.ARK_GetGlobalHairIndex(fiche.ark_head_model, bgLocal)
    end
    D2.cheveux = CAT.CaseCoiffure(glob, D2.sexe)

    local flexs = fiche.flex
    if not istable(flexs) then
        flexs = util.JSONToTable(fiche.ark_flex_data or "") or {}
    end
    D2.facePreset = ARK_FACE and ARK_FACE.Read(flexs) or ""
    ArkCreator._BarbeDepuis(D2, flexs)
    ArkCreator._TraitsDepuis(D2, flexs)
    D2.yeux     = CAT.IndexMorph("yeux",     D2.sexe, flexs)
    D2.sourcils = CAT.IndexMorph("sourcils", D2.sexe, flexs)
    D2.machoire = CAT.IndexMorph("machoire", D2.sexe, flexs)
    D2.nez      = CAT.IndexMorph("nez",      D2.sexe, flexs)

    ArkCreator._CorpsDepuis(fiche.ark_marques_corps)

    -- LES CICATRICES DEJA PORTEES. Sans ce report, une visite chez le
    -- chirurgien pour changer de coiffure repartirait avec un visage vierge et
    -- effacerait les balafres en silence : l'ecran renvoie TOUT le personnage,
    -- pas seulement ce qu'on a touche.
    if ARK_MARQUES then
        local liste = ARK_MARQUES.Decoder(fiche.ark_marques)
        for i = 1, ARK_MARQUES.NB_MARQUES do
            local m = liste[i]
            local p = "m" .. i
            D2[p .. "id"] = m and m.id or 0
            D2[p .. "f"]  = m and m.f or 1
            -- L'onglet s'ouvre sur la famille de la PREMIERE marque portee :
            -- sinon un personnage tatoue revient sur « Cicatrices », sans une
            -- seule case en surbrillance, et rien ne le lui dit.
            if i == 1 then D2.famille = D2[p .. "f"] end
            if m then
                D2[p .. "x"] = m.x
                D2[p .. "y"] = m.y
                D2[p .. "t"] = m.taille
                D2[p .. "a"] = m.angle
                local hh, ss, vv = ARK_MARQUES.RGBversHSV(m.r, m.g, m.b)
                D2[p .. "h"] = math.Round(hh)
                D2[p .. "s"] = math.Round(ss * 100)
                D2[p .. "v"] = math.Round(vv * 100)
                -- La couleur déjà portée devient celle que la retouche propose.
                if ArkCreator._MarqueRetenir and not ARK_MARQUES.Famille(m.f).peau then
                    ArkCreator._MarqueRetenir(D2[p .. "h"], D2[p .. "s"], D2[p .. "v"])
                end
            end
        end
    end
end

function ArkCreator.Open()
    if IsValid(frame) then return end
    if not ArkCreator.Edition then ArkCreator.Reinitialiser() end
    step, envoye, drag = 1, false, nil
    ArkCreator._KgPrevenu = nil
    scrollHair, scrollBandeau = 0, 0
    scrollCoul.ch, scrollCoul.so, scrollCoul.c2 = 0, 0, 0
    -- LE NUANCIER NE SURVIT PAS A LA FERMETURE. Laisse ouvert, il rouvrait
    -- l'ecran verrouille : zonesFor ne pose QUE ses zones, donc plus de champs,
    -- plus d'etapes, plus de bouton Suivant — et une fenetre que le joueur
    -- n'avait pas ouverte pour seule sortie.
    ArkCreator._NuancierFermer()
    -- La teinte reprise chez le chirurgien survit, elle : OuvrirEdition vient de
    -- la poser, et l'effacer ici ferait repartir chaque nouvelle marque sur la
    -- couleur du catalogue.
    ArkCreator._MarqueReset(ArkCreator.Edition)
    if not ArkCreator.Edition then ArkCreator._CorpsDepuis("") end
    ArkCreator._YeuxReset()
    erreur, lastHeadModel = nil, nil
    sortieAt = nil
    zonesSig = ""
    Rescale()
    Warm()
    RefreshCounts()
    ArkCreator._CentrerBandes()
    camOn = true
    _G.ARK_CreatorInWorld = true

    -- Sans cette demande, l'étape Faction affiche deux villages ouverts même
    -- quand le staff en a fermé un : le statut n'est diffusé qu'au moment de la
    -- bascule, et l'ancien écran qui le réclamait n'est plus construit. Le
    -- joueur irait au bout des cinq étapes pour se faire refuser à la fin.
    net.Start("ARK_RequestFactionStatus")
    net.SendToServer()
    -- Avec le statut deja connu d'une ouverture precedente, on part tout de
    -- suite sur un village ouvert ; sinon le hook ci-dessus corrigera.
    ArkCreator._FactionParDefaut()

    frame = vgui.Create("EditablePanel")   -- route le clavier vers les champs
    ArkCreator._frame = frame
    -- L'écran de sélection redemande sa liste toutes les 4 s tant qu'aucun
    -- menu connu n'est valide : sans ça il se rouvrirait par-dessus.
    _G.ARK_CharacterCreator = frame
    frame:SetSize(ScrW(), ScrH())
    frame:SetPos(0, 0)
    frame:MakePopup()
    frame.bornAt = RealTime()
    gui.HideGameUI()

    -- LE CHAMP NE PEINT QUE SON TEXTE. `SetPaintBackground(false)` ne suffit
    -- pas : le skin Derma du serveur repeint quand même sa boîte, et elle se
    -- superposait au cadre du graphiste. On reprend donc tout le Paint — le
    -- texte, l'invite, le curseur — et rien derrière.
    local function mkEntry(g, val, place)
        local e = vgui.Create("DTextEntry", frame)
        e:SetPaintBackground(false)
        e:SetTextColor(Color(255, 255, 255, 235))
        e:SetCursorColor(Color(255, 255, 255, 235))
        e:SetPlaceholderText(place)
        e:SetPlaceholderColor(C_PLACE)
        e:SetDrawLanguageID(false)
        e:SetUpdateOnType(true)
        e:SetFont("ArkCr_Input")
        e:SetPos(X(g.x + 14), Y(g.y + 4))
        e:SetSize(L(g.w - 28), L(g.h - 8))
        e:SetText(val or "")
        e.ArkPlace = place
        e.Paint = ArkCreator._PeindreChamp
        return e
    end
    eNom = mkEntry(P1.nom, D.nom, "Zetsu...")
    ePrenom = mkEntry(P1.prenom, D.prenom, "Kaguya...")
    -- Naissance de clan : le nom de famille est le clan, il ne se tape pas.
    if ArkCreator.Naissance then eNom:SetEditable(false) end
    eNom.OnValueChange = function(_, v) D.nom = string.Trim(v or "") end
    ePrenom.OnValueChange = function(_, v) D.prenom = string.Trim(v or "") end
    eNom.OnGetFocus = function() inputActive = "nom" end
    ePrenom.OnGetFocus = function() inputActive = "prenom" end

    frame.Paint = function(_, w, h)
        -- LE FOND LIVRÉ EST UNE CAPTURE DE LA SCÈNE, pas un décor. Il montre un
        -- personnage assis sur une branche du lobby, vu depuis la caméra de
        -- création : c'est la maquette de ce que l'écran doit donner, pas ce
        -- qu'il doit dessiner. Le peindre par-dessus le monde masquerait
        -- justement le mannequin qu'on vient d'habiller — 1920×1080 sans un
        -- seul pixel translucide.
        --
        -- On ne le pose donc que quand il n'y a rien derrière : l'écran ouvert
        -- à la console, hors du lobby.
        local iw = _G.ARK_CharCreator_InWorld
        if not (iw and IsValid(iw.body)) then
            -- COUVRIR SANS DEFORMER. Etire sur toute la surface, ce fond
            -- 1920x1080 s'ecrasait sur un ecran 21/9 et s'etirait en hauteur sur
            -- un 4/3. On prend le plus GRAND des deux rapports et on laisse le
            -- debordement se faire rogner : les proportions sont gardees, et il
            -- ne reste aucun vide.
            local kf = math.max(w / 1920, h / 1080)
            local bw, bh = 1920 * kf, 1080 * kf
            surface.SetMaterial(M("ark_cr_bg"))
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect((w - bw) * 0.5, (h - bh) * 0.5, bw, bh)
        end

        -- La matrice de secousse n'existe QUE pendant la secousse : Matrix()
        -- et Vector() allouent, et ce Paint tourne à chaque image. Trois
        -- dixièmes de seconde de refus ne justifient pas d'en payer deux par
        -- image toute la session.
        local secoue = RealTime() < shakeUntil
        if secoue then
            local m = Matrix()
            m:Translate(Vector(math.Rand(-4, 4) * k, math.Rand(-2, 2) * k, 0))
            cam.PushModelMatrix(m, true)
        end

        drawTimeline()
        -- 1 identite, 2 corps, 3 pilosite, 4 visage, 5 cicatrice, 6 faction
        if step == 1 then drawEtape1()
        elseif step == 2 then ArkCreator._SilDessiner()
        elseif step == 3 then drawEtape2()
        elseif step == 4 then drawEtape3()
        elseif step == 5 then drawEtape4()
        else drawEtape5() end
        drawSuivant()

        if secoue then cam.PopModelMatrix() end

        if erreur and RealTime() < erreurUntil then
            draw.SimpleText(erreur, "ArkCr_Err", X(1545), Y(BTN_HAUT - 26), C_ERR,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- Bandeau de naissance de clan. Par la globale : le corps d'Open est a
        -- la limite des 60 upvalues de LuaJIT.
        if ArkCreator.Naissance then ArkCreator._PeindreNaissance(w, h) end

        -- Fondu au noir de sortie : il couvre le remplacement de l'écran de
        -- sélection par sa version rechargée, qui passe par une destruction de
        -- panneau et un respawn de mannequins.
        if sortieAt then
            local t = math.Clamp((RealTime() - sortieAt) / SORTIE_DUREE, 0, 1)
            surface.SetDrawColor(0, 0, 0, math.floor(255 * t))
            surface.DrawRect(0, 0, w, h)
        end
    end

    -- LE NUANCIER SE PEINT EN DERNIER, ET PAINT NE SUFFIT PAS.
    --
    -- VGUI dessine dans cet ordre : Paint du panneau, puis SES ENFANTS, puis
    -- PaintOver. Les vingt-huit apercus de coiffure sont des DModelPanel
    -- enfants du cadre : une modale dessinee dans Paint passait donc DERRIERE
    -- les tetes. Les clics, eux, arrivaient bien (les apercus sont en
    -- SetMouseInputEnabled(false)) — on cliquait juste a l'aveugle.
    frame.PaintOver = function()
        ArkCreator._DessinerNuancier()
    end

    frame.OnMousePressed = function(_, mc)
        if mc ~= MOUSE_LEFT then return end
        local mx, my = frame:CursorPos()
        local zn = zoneAt(mx, my)
        local id = zn and zn.id or nil
        if ArkCreator._NuancierClic(id) then return end
        if id ~= "nom" and IsValid(eNom) then eNom:KillFocus() end
        if id ~= "prenom" and IsValid(ePrenom) then ePrenom:KillFocus() end
        if not id then inputActive = nil return end

        if id == "nom" then inputActive = "nom" return end
        if id == "prenom" then inputActive = "prenom" return end
        inputActive = nil

        for i = 1, #STEPS do
            if id == "step" .. i then
                if i == step then return end
                if i > 1 and not identiteOk() then return end
                Snd(i < step and "back" or "click")
                step = i
                ArkCreator._KgPrevenu = nil
                zonesSig = ""
                Emit("etape", STEPS[i].id)
                return
            end
        end

        if id == "facePrev" or id == "faceNext" then
            ArkCreator._ChangerVisage(id == "faceNext" and 1 or -1)
            return
        end

        if id == "retour" then
            Snd("back")
            ArkCreator.Close()
            return
        end

        if id == "suivant" then
            if not identiteOk() then return end
            -- LA FERMETURE NE VISE QUE LES NOUVEAUX ARRIVANTS, comme le dit le
            -- message lui-meme. Chez le chirurgien on ne cree personne : on
            -- retouche un visage deja inscrit dans ce village. Sans ce test,
            -- fermer Konoha empechait tout Konoha de changer de coiffure — et
            -- le refus tombait au dernier ecran, apres tout le parcours.
            if step == #STEPS and not ArkCreator.Edition
               and not FactionOuverte(D.faction) then
                Erreur("Ce village est ferme aux nouveaux arrivants.")
                return
            end
            -- KG libre laissé sur « Aucun » : prévenir une fois avant de créer.
            if ArkCreator._KgAvertir() then return end
            Snd("next")
            if step < #STEPS then
                step = step + 1
                ArkCreator._KgPrevenu = nil
                zonesSig = ""
                Emit("etape", STEPS[step].id)
            elseif not envoye then
                envoye = true
                syncIdentite()
                ArkCreator._CoupeVoir(1)
                local out = {
                    nom = D.nom, prenom = D.prenom, taille = D.taille, sexe = D.sexe,
                    silhouette = ArkCreator._SilCode(),
                    -- chirurgien : le nom n'est appliqué que s'il a changé
                    renommer = ArkCreator._Renomme() or nil,
                    peau = D.peau,
                    chevLibre  = D.chevLibre  or nil,
                    chevRGB    = D.chevLibre  and { ArkCreator._NuancierRGB("chev") }  or nil,
                    sourcLibre = D.sourcLibre or nil,
                    sourcRGB   = D.sourcLibre and { ArkCreator._NuancierRGB("sourc") } or nil,
                    cheveux = D.cheveux, sourcils = D.sourcils,
                    machoire = D.machoire, couleurCheveux = D.couleurCheveux,
                    couleurSourcils = D.couleurSourcils, sourcDet = D.sourcDet or nil,
                    yeux = D.yeux, nez = D.nez,
                    facePreset = D.facePreset,
                    pilosite = ArkCreator._BarbeChoix(),
                    traits = ArkCreator._Traits(),
                    iris = ArkCreator._Yeux(),
                    bandeau = D.bandeau,
                    bandLibre = D.bandLibre or nil,
                    bandRGB   = D.bandLibre and { ArkCreator._NuancierRGB("band") } or nil,
                    faction = D.faction, kg = D.kg,
                    kgNom = ArkCreator.KGS[D.kg] or "",
                    marques = ArkCreator._MarquesListe(),
                    marques_corps = ArkCreator._CorpsTexte(),
                }
                -- Le numéro de la naissance de clan : le serveur relit tout le
                -- reste dans sa propre ligne (ark_creator_sv.lua).
                if ArkCreator.Naissance then out.naissance = ArkCreator.Naissance.id end
                ArkCreator._CouleursEnvoi(out)
                if ArkCreator.Edition then out.coupe2 = ArkCreator._CoupeSeconde() end
                if ArkCreator.Animation then
                    out.anim    = true
                    out.grade   = D.grade
                    out.natures = { D.nature, D.nature2, D.nature3 }
                    -- On ne transmet que ce que le rang autorise : le serveur
                    -- reborne de toute facon, mais autant ne pas lui envoyer un
                    -- choix qu'aucun curseur n'a montre au joueur.
                    for i = ArkCreator._NbNatures() + 1, 3 do out.natures[i] = 1 end
                end
                Snd("done")
                Emit(ArkCreator.Edition and "editer" or "terminer", util.TableToJSON(out))
            end
            return
        end

        if ArkCreator._OutilsClic(id) then return end
        if ArkCreator._SilClic(id) then return end
        if ArkCreator._CouleursClic(id, mx) then return end
        if ArkCreator._BarbeClic(id, mx) then return end
        if ArkCreator._CoupeClic(id) then return end
        if ArkCreator._TraitsClic(id) then return end
        if ArkCreator._CorpsClic(id, mx, my) then return end
        -- sliders : on démarre le glissement
        if id == "taille" or id == "sourcils" or id == "machoire"
           or id == "yeux" or id == "nez" or id == "kg"
           or id == "grade" or ArkCreator._EstNature(id) or string.sub(id, 1, 4) == "sil_" then
            drag = id
            return
        end
        if id == "homme" or id == "femme" then
            if D.sexe ~= id then
                Snd("click")
                D.sexe = id
                RefreshCounts()
                Emit("sexe", id)
            end
            return
        end
        if id == "kiri" or id == "konoha" then
            if ArkCreator.Edition then
                Erreur("On ne change pas de village chez le chirurgien.")
                return
            end
            if not FactionOuverte(id) then
                Erreur("Ce village est ferme aux nouveaux arrivants.")
                return
            end
            Snd("click") D.faction = id previewDirty = true Emit("faction", id) return
        end
        if string.sub(id, 1, 4) == "peau" then
            Snd("click") D.peau = tonumber(string.sub(id, 5)) or 1
            previewDirty = true Emit("peau", D.peau) return
        end
        if id == "grille" then
            local g = P2.grille
            local col = math.floor((mx - X(g.x + 8.5)) / L(g.px))
            -- On teste contre l'offset AFFICHÉ : pendant le glissement, la
            -- cible et l'image ne sont pas au même endroit, et le joueur clique
            -- sur ce qu'il voit.
            local row = math.floor((my - Y(g.y + 8.5) + L(ArkCreator._OffsetCheveux())) / L(g.py))
            local n = row * COLS + col + 1
            if col >= 0 and col < COLS and n >= 1 and n <= CR.cheveux then
                Snd("click") D.cheveux = n previewDirty = true Emit("cheveux", n)
            end
            return
        end
        local fl, dir = string.match(id or "", "^(%a%a)Fl([GD])$")
        if fl then
            local pas  = P2.coul.pas * 3
            local sens = (dir == "G") and -1 or 1
            local v = math.Clamp(scrollCoul[fl] + sens * pas, 0,
                ArkCreator._MaxDefile("coul"))
            -- Un bouton en butee le dit. Le son de validation sur un clic qui ne
            -- bouge rien, c'est ce qui fait cliquer trois fois de plus.
            Snd((v == scrollCoul[fl]) and "error" or "click")
            scrollCoul[fl] = v
            return
        end
        if id == "coulSourcils" then
            local nb = math.min(CR.couleurCheveux, VIG_CHEVEU)
            -- Defilement() et pas scrollCoul.so : la bande GLISSE vers sa cible,
            -- et une fleche saute trois cases d'un coup. Lire la cible ferait
            -- cliquer sur la teinte qui va arriver, pas sur celle qu'on voit.
            local i = math.floor((mx - X(P2.coulS.x) + L(ArkCreator._Defile("coulSo"))) / L(P2.coulS.pas)) + 1
            if i == nb + 1 then
                Snd("click")
                ArkCreator._NuancierOuvrir("sourc", "COULEUR DES SOURCILS")
            elseif i >= 1 and i <= nb then
                Snd("click")
                D.couleurSourcils = i
                D.sourcLibre, D.sourcDet = false, false
                previewDirty = true
            end
            return
        end
        if id == "coulCheveux" then
            local nb = math.min(CR.couleurCheveux, VIG_CHEVEU)
            local i = math.floor((mx - X(P2.coul.x) + L(ArkCreator._Defile("coulCh"))) / L(P2.coul.pas)) + 1
            if i == nb + 1 then
                Snd("click")
                ArkCreator._NuancierOuvrir("chev", "COULEUR DES CHEVEUX")
            elseif i >= 1 and i <= nb then
                Snd("click")
                -- LES SOURCILS SUIVENT TANT QU'ILS SONT PAREILS. Personne ne
                -- veut regler deux fois la meme teinte ; celui qui les veut
                -- differents deplace l'autre bande, et ils cessent d'etre lies.
                --
                -- Le lien tient MEME quand les sourcils sont en couleur libre :
                -- il porte sur les pastilles, et c'est lui qui decidera ou ils
                -- retombent le jour ou on clique « Revenir aux teintes ».
                if ArkCreator._SourcilsChoisis() == nil then
                    D.couleurSourcils, D.sourcLibre = i, false
                elseif D.couleurSourcils == D.couleurCheveux and not D.sourcDet then
                    D.couleurSourcils = i
                end
                D.couleurCheveux = i
                D.chevLibre = false
                previewDirty = true
                Emit("couleur_cheveux", i)
            end
            return
        end
        if id == "bandeau" then
            if not ArkCreator._BandeauUtile() then Snd("error") return end
            local nb = math.min(CR.bandeau, VIG_BANDEAU)
            local i = math.floor((mx - X(P3.coul.x) + L(ArkCreator._Defile("bandeau"))) / L(P3.coul.pas)) + 1
            if i == nb + 1 then
                Snd("click")
                ArkCreator._NuancierOuvrir("band", "COULEUR DU BANDEAU")
            elseif i >= 1 and i <= nb then
                Snd("click")
                D.bandeau = i
                D.bandLibre = false
                previewDirty = true
                Emit("bandeau", i)
            end
            return
        end
        if id == "bandeauBar" then drag = "bandeauBar" return end
        if ArkCreator._MarqueClic(id, mx, my) then return end
        if ArkCreator._YeuxClic(id, mx, my) then return end
    end

    frame.OnMouseReleased = function()
        if drag then
            local evtMap = { taille = "taille", sourcils = "sourcils", machoire = "machoire",
                             yeux = "yeux", pupilles = "pupilles", nez = "nez" }
            if evtMap[drag] then Emit(evtMap[drag], D[drag])
            elseif drag == "kg" then Emit("kg", ArkCreator.KGS[D.kg] or "") end
            drag = nil
        end
    end

    frame.OnMouseWheeled = function(_, delta)
        local mx, my = frame:CursorPos()
        local zn = zoneAt(mx, my)
        if not zn then return end
        if zn.id == "grille" then
            scrollHair = math.Clamp(scrollHair - delta * P2.grille.py, 0, ArkCreator._MaxDefile("cheveux"))
        elseif zn.id == "coulCheveux" or zn.id == "chFlG" or zn.id == "chFlD" then
            scrollCoul.ch = math.Clamp(scrollCoul.ch - delta * P2.coul.pas, 0,
                ArkCreator._MaxDefile("coul"))
        elseif zn.id == "coulSourcils" or zn.id == "soFlG" or zn.id == "soFlD" then
            scrollCoul.so = math.Clamp(scrollCoul.so - delta * P2.coulS.pas, 0,
                ArkCreator._MaxDefile("coul"))
        elseif zn.id == "bandeau" or zn.id == "bandeauBar" then
            scrollBandeau = math.Clamp(scrollBandeau - delta * P3.coul.pas, 0, ArkCreator._MaxDefile("bandeau"))
        elseif not ArkCreator._BarbeMolette(zn.id, delta) and not ArkCreator._CouleursMolette(zn.id, delta)
               and not ArkCreator._CorpsMolette(zn.id, delta) then
            ArkCreator._MarqueMolette(zn.id, delta)
        end
    end

    frame.Think = function()
        if gui.IsGameUIVisible() and not gui.IsConsoleVisible() and RealTime() - frame.bornAt > 0.5 then
            gui.HideGameUI()
            ArkCreator.Close()
            return
        end
        -- saisie : on garde le focus tant que le champ est actif
        if inputActive then
            local e = (inputActive == "nom") and eNom or ePrenom
            if IsValid(e) and not e:HasFocus() then e:RequestFocus() end
        end
        local mx, my = frame:CursorPos()
        -- glissement en cours
        if drag then
            if not input.IsMouseDown(MOUSE_LEFT) then
                frame:OnMouseReleased()
            elseif ArkCreator._NuancierGlisse(drag, mx) then
                -- rien de plus : le nuancier a pose sa valeur
            elseif drag == "taille" then
                sliderSet("taille", sliderFromMouse(mx, P1.piste.x, P1.piste.w, CR.taille), CR.taille)
            elseif ArkCreator._SilGlisse(drag, mx) then
                -- rien de plus : la silhouette a pose sa valeur
            elseif ArkCreator._BarbeGlisse(drag, mx) then
                -- rien de plus : la barbe a pose sa valeur
            elseif ArkCreator._CouleursGlisse(drag, mx) then
                -- rien de plus : les couleurs ont pose leur valeur
            elseif ArkCreator._TraitsGlisse(drag, mx) then
                -- rien de plus : les traits ont pose leur valeur
            elseif ArkCreator._CorpsGlisse(drag, mx, my) then
                -- rien de plus : la page « Corps » a pose sa valeur
            elseif drag == "sourcils" or drag == "machoire" then
                sliderSet(drag, sliderFromMouse(mx, P2.pisteMini.x, P2.pisteMini.w, CR[drag]), CR[drag])
            elseif drag == "yeux" or drag == "nez" then
                sliderSet(drag, sliderFromMouse(mx, P3.piste.x, P3.piste.w, CR[drag]), CR[drag])
            elseif drag == "kg" then
                local n = #ArkCreator.KGS
                if n > 1 then sliderSet("kg", sliderFromMouse(mx, P5.kgPiste.x, P5.kgPiste.w, n), n) end
            elseif drag == "grade" then
                sliderSet("grade", sliderFromMouse(mx, P5.gradePiste.x, P5.gradePiste.w, CR.grade), CR.grade)
            elseif ArkCreator._EstNature(drag) then
                sliderSet(drag, sliderFromMouse(mx, P5.natPiste.x, P5.natPiste.w, CR[drag]), CR[drag])
            elseif drag == "bandeauBar" then
                scrollBandeau = math.Clamp((mx - X(P3.coulBar.x)) / L(P3.coulBar.w), 0, 1)
                    * ArkCreator._MaxDefile("bandeau")
            elseif not ArkCreator._YeuxGlisse(drag, mx, my) then
                ArkCreator._MarqueGlisse(drag, mx, my)
            end
        end
        -- survols
        local zn = zoneAt(mx, my)
        local id = zn and zn.id or nil
        if id ~= hoverId then
            hoverId = id
            if id and id ~= "nom" and id ~= "prenom" then Snd("hover") end
        end
        local ft = FrameTime()
        for _, z2 in ipairs(zonesFor()) do
            local cur = hoverAmt[z2.id] or 0
            local tgt = (z2.id == hoverId) and 1 or 0
            hoverAmt[z2.id] = cur + (tgt - cur) * math.min(1, ft * 12)
        end
        -- les champs ne servent qu'à l'étape 1
        -- (chez le chirurgien aussi : le nom s'y change)
        local champs = (step == 1)
        if IsValid(eNom) then eNom:SetVisible(champs) end
        if IsValid(ePrenom) then ePrenom:SetVisible(champs) end

        -- aperçu : uniquement quand un choix a bougé. ApplyDraftToEntities
        -- recrée des matériaux et recalcule les os — ce n'est pas un travail
        -- de frame.
        if previewDirty then
            previewDirty = false
            ApplyPreview()
        end

        -- Le pas d'animation : curseurs qui rejoignent leur cran, bandes qui
        -- glissent, grille de coiffures qui se remplit par petits paquets.
        -- Passe par la table globale : le corps d'Open est a la limite des 60
        -- upvalues de LuaJIT, une reference locale de plus ne compilerait pas.
        ArkCreator._Animer()
    end

    Emit("open")
    ApplyPreview()
end

-- ÉCHAP. L'écran de sélection s'est enregistré dans ARK_MENU en mode VERROUILLÉ
-- (`ARK_MENU:Set(menu, true)`), et ce verrou existe précisément pour qu'on ne
-- sorte pas de la création d'un coup d'ÉCHAP. Le créateur se pose par-dessus
-- sans pouvoir prendre sa place : `ARK_MENU:Set` refuse tant que l'autre est
-- verrouillé, et la pile d'`ark_ui` renonce elle aussi dès qu'un menu ARK_MENU
-- est valide.
--
-- Reste `ARK_EscapeCapture`, que `ARK_MENU_PreventPause` interroge AVANT de
-- regarder son propre menu courant : c'est la seule porte qui ne dépende pas de
-- l'ordre des hooks. On la prend, et seulement tant que notre écran existe.
hook.Add("ARK_EscapeCapture", "ArkCr_Echap", function()
    if not IsValid(frame) then return end
    if sortieAt then return true end   -- déjà en train de sortir : on avale, sans rien faire
    ArkCreator.Close()
    return true
end)

concommand.Add("ark_creator", function()
    if IsValid(frame) then ArkCreator.Close() else ArkCreator.Open() end
end)
concommand.Add("ark_cr_etape", function(_, _, args)
    if not IsValid(frame) then ArkCreator.Open() end
    local n = math.Clamp(math.floor(tonumber(args[1]) or 1), 1, #STEPS)
    step = n
    ArkCreator._KgPrevenu = nil
    zonesSig = ""
end)

-- ---------- réseau ----------
net.Receive("Ark_CrOpen", function() ArkCreator.Open() end)
net.Receive("Ark_CrKgs", function()
    ArkCreator.SetKgs(util.JSONToTable(net.ReadString() or ""))
end)

-- Le chemin historique ne répond RIEN au client en cas de refus : il
-- ChatPrint et renvoie au menu. On garde donc l'écran ouvert tant qu'un
-- accusé n'est pas arrivé, et on rend la main au joueur si ça a échoué.
net.Receive("Ark_CrResult", function()
    local ok  = net.ReadBool()
    local msg = net.ReadString()

    if not ok then
        envoye = false
        if IsValid(frame) then
            Erreur(msg ~= "" and msg or "Creation refusee.")
        end
        return
    end

    -- En édition, il n'y a pas d'écran de sélection derrière : on referme, la
    -- scène du chirurgien se démonte dans Teardown et le joueur reprend la main.
    if ArkCreator.Edition then
        Teardown(false)
        return
    end

    -- SUCCÈS : il faut RETIRER L'ÉCRAN DE SÉLECTION, pas seulement le nôtre.
    -- Le serveur renvoie la liste rafraîchie dans la foulée, et son récepteur
    -- commence par `if IsValid(_G.ARK_CharacterSelectMenu) then return end` :
    -- tant que l'ancien écran est là, le nouveau personnage n'apparaît jamais
    -- et le lobby reste figé en mode création, hors de portée de la souris.
    --
    -- On a le temps de le faire : ce message part AVANT la liste, dont les deux
    -- requêtes SQL sont encore en vol.
    if not IsValid(frame) then
        if _G.ARK_CharSelect_ExitCreation then _G.ARK_CharSelect_ExitCreation() end
        if IsValid(_G.ARK_CharacterSelectMenu) then
            _G.ARK_CharacterSelectMenu:Remove()
            _G.ARK_CharacterSelectMenu = nil
        end
        net.Start("Ark_RequestCharacters")
        net.SendToServer()
        return
    end

    -- Fondu au noir : la sélection se reconstruit en détruisant ses panneaux et
    -- en respawnant ses mannequins, ce qui se voit. On couvre le raccord.
    sortieAt = RealTime()
    frame:SetMouseInputEnabled(false)
    frame:SetKeyboardInputEnabled(false)

    -- Relevé MAINTENANT : Teardown efface cette table, et le timer ci-dessous
    -- s'exécute après.
    local iw   = _G.ARK_CharCreator_InWorld
    local anim = iw and iw.animMode

    timer.Simple(SORTIE_DUREE, function()
        if anim then
            -- L'écran ANIMATEUR se recharge par le même chemin que la sélection :
            -- il faut le retirer pour que la liste qui revient soit acceptée, et
            -- ARK_REOPEN_ANIMATOR le rouvrira dessus.
            if _G.ARK_AnimExitCreation then _G.ARK_AnimExitCreation() end
            if IsValid(_G.ARK_AnimatorMenu) then
                _G.ARK_AnimatorMenu:Remove()
                _G.ARK_AnimatorMenu = nil
            end
        else
            if _G.ARK_CharSelect_ExitCreation then _G.ARK_CharSelect_ExitCreation() end
        end
        if IsValid(_G.ARK_CharacterSelectMenu) then
            _G.ARK_CharacterSelectMenu:Remove()
            _G.ARK_CharacterSelectMenu = nil
        end

        -- ET ON REDEMANDE LA LISTE. Celle que le serveur a poussée juste après
        -- la création est probablement déjà passée — et elle a été jetée, parce
        -- que l'écran de sélection était encore valide à ce moment-là. Attendre
        -- qu'elle revienne toute seule, c'est parier sur un ordre d'arrivée ;
        -- redemander coûte un message et ne dépend de rien.
        net.Start("Ark_RequestCharacters")
        net.SendToServer()
    end)

    -- L'écran reste au noir le temps que la liste revienne et que la sélection
    -- se reconstruise dessous.
    timer.Simple(SORTIE_DUREE + 0.7, function() Teardown(false) end)
end)

