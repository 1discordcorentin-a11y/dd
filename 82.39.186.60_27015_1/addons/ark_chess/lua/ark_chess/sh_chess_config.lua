-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/sh_chess_config.lua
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

-- Configuration du système d'échecs : TOUTES les valeurs (temps, cotes, distances, textes).
-- Rien de ce fichier n'est une règle de jeu : on peut tout régler ici sans toucher au code.
-- Les cotes des modèles viennent du fichier de cotes des modèles (MODELES.lua, outil de construction) (fichier généré à partir des modèles
-- compilés) : elles sont COPIÉES ici (le test H les compare à ce fichier). Les caméras restent à régler au banc.
-- Les vecteurs sont des tableaux { x, y, z } pour que ce fichier reste neutre.
--
-- Repère de la table : origine au centre, au sol ; X = axe des joueurs (siège 1 en -X, siège 2 en +X),
-- Y = axe court, Z = haut. Les modèles du plateau (coffret, pièces, cases, coussins, bacs) sont construits
-- dans ce repère : on les pose avec l'angle de la table, sans rotation d'appoint.

ArkChess = ArkChess or {}

local C = ArkChess.Config or {}
ArkChess.Config = C

C.Version = "M2a"
C.Debug = false

-- ---------------------------------------------------------------------------
-- Temps (secondes)
-- ---------------------------------------------------------------------------
C.Time = {
    MoveTime         = 60,    -- temps par coup ; qui dépasse perd
    Tolerance        = 0.5,   -- marge de latence à la réception d'un coup / au contrôle du minuteur
    TickInterval     = 0.25,  -- cadence du contrôle serveur de la table
    DrawDuration     = 1.5,   -- tirage des couleurs avant la partie
    OverDuration     = 8,     -- écran de fin avant le retour à « Libre »
    RematchWindow    = 15,    -- délai pour accepter une revanche
    DisconnectGrace  = 60,    -- déconnecté : abandon après ce délai
    HostGrace        = 10,    -- hôte parti hors partie : table renvoyée après ce délai
    IdleFree         = 300,   -- table libre sans activité : renvoyée
    IdleBusy         = 600,   -- table occupée sans coup : renvoyée (hors partie en cours)
    RequestExpire    = 30,    -- demande « X veut jouer contre vous »
    MoveRateLimit    = 0.1,   -- un coup toutes les 100 ms au plus par joueur
    SummonCooldown   = 20,    -- recharge, comptée depuis le renvoi de la table
}

-- Règles de partie
C.Rules = {
    MaxDrawOffers  = 3,   -- propositions de nulle par joueur et par partie
    DrawOfferGap   = 10,  -- demi-coups à attendre entre deux propositions du même joueur
    AutoStart      = true,-- l'invité est accepté sans fenêtre (la fenêtre « Accepter ? » arrive avec l'interface complète)
    ColorChoice    = "random", -- "random" | "host_white" | "host_black"
}

-- ---------------------------------------------------------------------------
-- Invocation
-- ---------------------------------------------------------------------------
-- Mini classement Élo (sv_chess_elo.lua) : départ, coefficients, plancher ; les bots ne comptent pas (sauf au banc)
C.Elo = { Enabled = true, Start = 1000, K = 32, KNew = 40, NewGames = 10, Floor = 100, AllowBots = false, TopCount = 10, TopCooldown = 2,
    -- 08/11/2026 : une partie n'est classee qu'au-dela de MinPlies demi-coups, et au plus PairPerDay fois par paire et par 24 h
    MinPlies = 10, PairPerDay = 3 }

-- Mise en ryos (08/11/2026, sv_chess_mise.lua) : fixee par l'hote (touche M) avant la partie,
-- bloquee au debut, versee au gagnant ; nulle ou annulation = chacun recupere la sienne.
C.Mise = {
    Enabled = true,
    Max     = 5000,     -- plafond de la mise de CHAQUE joueur (le gagnant emporte le double)
    Accord  = 20,       -- secondes pour confirmer qu'on s'assoit a une table a mise
}

C.Summon = {
    MaxSlopeDeg     = 20,
    MaxHeightDelta  = 6,     -- écart de hauteur maximal entre le centre et les coins
    CircleDuration  = 1.0,
    SmokeDelay      = 0.85,  -- la fumée part 0,85 s après le début du sceau (0,43 s dans les kits : trop bref pour bien voir le sceau)
    GrowTime        = 0.35,  -- la table grandit de 5 % à 100 %
    SitDelay        = 0.7,   -- l'hôte s'assoit ce temps après la sortie de la table
    DismissDelay    = 0.12,  -- renvoi : la fumée part, la table disparaît d'un coup dans la fumée
    -- apparition (M3, version rapide) : UNE séquence (signes enchaînés sur la main posée au sol), jouée accélérée ; à l'impact de la main, sceau,
    -- fumée, son et la table entière apparaissent au même instant
    Ground          = "arkaia_ninjutsu_attack_summoning",  -- signes puis main au sol (séquence de la collection d'Arkaïa, déjà sur les modèles des joueurs)
    GroundTime      = 2.9,     -- durée jouée de la séquence (s) : sa vitesse d'origine (2,9 s)
    GroundHit       = 0.49,    -- la main droite touche le sol à 49 % de la séquence (mesuré au banc : hauteur de la main 84 u à 44 %, 11 u à 48 %, 7 u à 50 %) : 1,42 s
    MudraSound      = 0.10,    -- le son des signes part à ce moment (s)
    TableLead       = 0.06,    -- la fumée part un peu avant l'apparition de la table (elle la cache)
    PerPlayer       = 1,
    PerServer       = 8,
    PerZone         = 3,
    ZoneRadius      = 1000,
    UseDistance     = 250,   -- pour rejoindre / utiliser une table
    -- Distance, SideOffset, Footprint, ReachX, ReachY, ClearHeight, MinDistance, CircleScale, SmokeScale : voir ApplyGeometry
}

-- ---------------------------------------------------------------------------
-- Géométrie : modèles, table, sièges, plateau, bacs, caméras (unités Source)
-- ---------------------------------------------------------------------------
-- Toutes les cotes qui dépendent de l'ÉCHELLE des modèles sont dans le bloc G ci-dessous, écrit par
-- l'outil de construction à partir des cotes mesurées (MODELES.json) (cotes mesurées sur les modèles
-- compilés) et des mesures (mesures faites sur les vrais modèles de joueur assis). Ne pas le modifier
-- à la main : changer l'échelle = reconstruire les modèles (construire_modeles.py, FACTEUR) puis relancer ce script.
-- <<GEOMETRIE_DEBUT>>
local G = {
    Variante = "",
    Facteur = 0.76, K = 0.25333,
    TopZ = 9, TableHalf = 13.933, SurfaceZ = 13.477,
    BoardThickness = 4.477, Pas = 2.161,
    Pieces = { { 2.459, 0.693 }, { 4.145, 1.08 }, { 4.409, 0.767 }, { 3.702, 0.844 }, { 5.052, 0.978 }, { 5.98, 1.08 } },
    SeatX = 31.533, SeatZ = 4,
    TrayX = 6.08, TrayY = 17.073, TrayFloor = 9, TrayScale = 0.7,
    Slots = { { -3.547, -1.773 }, { -3.547, 0 }, { -3.547, 1.773 }, { -1.773, -1.773 }, { -1.773, 0 }, { -1.773, 1.773 }, { 0, -1.773 }, { 0, 0 }, { 0, 1.773 }, { 1.773, -1.773 }, { 1.773, 0 }, { 1.773, 1.773 }, { 3.547, -1.773 }, { 3.547, 0 }, { 3.547, 1.773 } },
    CaseLift = 0.076, MarkerLift = 0.127, StackUnit = 0.0076,
    PieceLift = 0.633, ArcHeight = 1.773, CaptureArc = 6.08,
    ReachX = 43.533, ReachY = 20.62, Footprint = 51.533, ClearHeight = 70,
    SummonDistance = 91.533, SummonSide = 15.2, MinDistance = 103.067, CircleScale = 0.426, SmokeScale = 0.615,
    EyeHeight = 28.8, EyeForward = 3.2,
    BoardDistance = 38, BoardLookOffset = 1.52,
}
-- <<GEOMETRIE_FIN>>

local function mdl(dir, name) return "models/slayn/arkaia/" .. dir .. "arkaia_chess_" .. name .. "/arkaia_chess_" .. name .. ".mdl" end

-- Pose toutes les cotes de géométrie dans la configuration (au chargement avec G ; le banc de comparaison d'échelles peut
-- la rappeler avec une autre table G : les tables existantes sont modifiées en place, jamais remplacées).
function ArkChess.ApplyGeometry(g)
    local dir = (g.Variante and g.Variante ~= "") and (g.Variante .. "/") or ""
    local function m(name) return mdl(dir, name) end

    local M = C.Models
    M.Table   = m("table")        -- table basse, collision en 2 boîtes (dans le .phy), origine au centre, au sol
    M.Board   = m("plateau")      -- coffret + damier, origine au centre de la surface de jeu, dessous à z = 0
    M.Cushion = m("coussin")      -- peau 0 tissu, peau 1 tissu à sceau brodé
    M.Tray    = m("bac")          -- bac à pièces prises, fond à la hauteur du dessus de table
    M.Square  = m("case")         -- plaque de surbrillance (8 peaux, voir Highlight.Skin)
    M.Marker  = m("marqueur")     -- anneau rouge sous le roi en échec

    local T = C.Table
    T.Model     = M.Table
    T.TopZ      = g.TopZ                                       -- dessus de table au-dessus du sol (u)
    T.BoxMins   = { -g.TableHalf, -g.TableHalf, 0 }            -- collision de repli, seulement si le modèle n'a pas de collision propre
    T.BoxMaxs   = { g.TableHalf, g.TableHalf, g.SurfaceZ }

    local S = C.Seats
    S[1] = { pos = { -g.SeatX, 0, g.SeatZ }, yaw = 0, skin = 0 }
    S[2] = { pos = { g.SeatX, 0, g.SeatZ }, yaw = 180, skin = 1 }     -- peau 1 : coussin à sceau brodé (celui de l'invité)
    S.EyeHeight  = g.EyeHeight                                 -- yeux au-dessus du coussin (vue assise)
    S.EyeForward = g.EyeForward                                -- yeux avancés vers le plateau (joueur penché sur la table basse)

    local B = C.Board
    B.Center      = { 0, 0, g.TopZ }                           -- origine du coffret dans le repère de la table (= dessus de table)
    B.Thickness   = g.BoardThickness                           -- surface de jeu au-dessus de cette origine
    B.SquareSize  = g.Pas
    B.PieceLift   = g.PieceLift                                -- hauteur de levée d'une pièce choisie
    B.ArcHeight   = g.ArcHeight                                -- arc d'un déplacement
    B.CaptureArc  = g.CaptureArc                               -- arc d'une prise : la pièce passe au-dessus du rebord du coffret avant de descendre dans le bac

    local names = { "Pion", "Cavalier", "Fou", "Tour", "Dame", "Roi" }
    local files = { "pion", "cavalier", "fou", "tour", "dame", "roi" }
    for i = 1, 6 do
        C.Pieces.Types[i] = { name = names[i], model = m(files[i]), h = g.Pieces[i][1], r = g.Pieces[i][2] }
    end
    C.Pieces.PickMargin = 0.5 * g.K                            -- marge de visée autour d'une pièce (rayon) : 0,5 u à l'échelle x3, proportionnelle à l'échelle ensuite
    C.Pieces.PickTop    = 1.0 * g.K                            -- marge de visée au-dessus d'une pièce

    local R = C.Trays
    R[1] = { pos = { -g.TrayX, -g.TrayY, 0 }, yaw = 0 }
    R[2] = { pos = { g.TrayX, g.TrayY, 0 }, yaw = 0 }
    R.FloorZ     = g.TrayFloor                                 -- fond du bac = hauteur du dessus de table
    R.PieceScale = g.TrayScale
    R.Slots      = g.Slots                                     -- relatifs à l'origine du bac

    local H = C.Highlight
    H.Lift       = g.CaseLift                                  -- plaque posée juste au-dessus de la surface de jeu
    H.MarkerLift = g.MarkerLift                                -- anneau d'échec, au-dessus d'une éventuelle case surlignée
    H.Stack      = { last = 0, selected = g.StackUnit, move = 2 * g.StackUnit, capture = 2 * g.StackUnit, hover = 3 * g.StackUnit }   -- étagement : jamais deux plaques au même niveau

    local V = C.View
    V.BoardDistance   = g.BoardDistance                        -- distance de la caméra au centre du plateau (vue plateau)
    V.BoardLookOffset = g.BoardLookOffset                      -- on vise un peu au-delà du centre : les grandes pièces du fond restent sous le bandeau

    local U = C.Summon
    U.Distance    = g.SummonDistance                           -- distance du centre du sceau devant le lanceur
    U.SideOffset  = g.SummonSide                               -- décalage latéral préféré (côté droit d'abord)
    U.Footprint   = g.Footprint                                -- demi-largeur testée au sol (u) autour du centre
    U.ReachX      = g.ReachX                                   -- emprise de l'ensemble sur l'axe des joueurs (coussin compris)
    U.ReachY      = g.ReachY                                   -- emprise sur l'axe court (bac compris, plus une marge)
    U.ClearHeight = g.ClearHeight                              -- hauteur libre exigée au-dessus du sol
    U.MinDistance = g.MinDistance                              -- entre deux tables
    U.CircleScale = g.CircleScale                              -- CP1.x du sceau commun (~ la largeur de l'emprise)
    U.SmokeScale  = g.SmokeScale                               -- CP1.x de la fumée commune
    C.Geometry = g
end

C.Models = {}
C.Table = { Class = "ark_chess_table", ModelScale = 1 }        -- taille naturelle ; l'invocation la fait grandir de 5 % à 100 %
C.Seats = {
    SeatUp      = 18,   -- le moteur d'assise relève le siège de 18 u : on le retire de la cote
    SeatDrop    = -6.0, -- réglage fin de la hauteur du bassin : -6 u pose le bassin sur le coussin avec la pose assis en tailleur (arkaia_sit7) du vrai modèle de joueur (mesuré au banc M2a ; avant : -1,5 pour la pose de siège de prison)
    YawOffset   = -90,  -- décalage de cap entre l'angle du siège et le regard du joueur : le joueur d'un siège de prison regarde à +90 degrés du siège avec une animation qui ne compense pas (celles de la collection d'Arkaïa), comme le fait le vrai système d'assise (ang.yaw - 90) ; mesuré au banc M2a
    FreeTint    = 150,  -- teinte du coussin libre (gris sur 255) : plus sombre qu'un coussin occupé
}
-- Pose assise : séquence d'animation de la collection d'Arkaïa (déjà sur le modèle des joueurs du serveur) ; jouée par sh_chess_pose.lua
-- pour les joueurs assis à une table. Choisie au catalogue du banc (M2a : assis en tailleur).
C.Pose = {
    Sequence = "arkaia_sit7",
}
C.Board = {
    MoveTime    = 0.35,               -- durée du déplacement d'une pièce
    CaptureTime = 0.4,                -- la pièce prise rapetisse et part dans le bac
}
-- Pièces : 6 modèles à 2 peaux (0 blanc, 1 noir) ; h = hauteur, r = rayon de visée conseillé (u).
-- Seul le cavalier a un avant visible (museau vers +X) : lacet 0 si le propriétaire est au siège 1, 180 au siège 2.
C.Pieces = { Skin = { white = 0, black = 1 }, Types = {} }
-- Bacs à pièces prises : le bac du siège N reçoit les pièces prises PAR le joueur du siège N (à droite et en bas de son point
-- de vue), à l'échelle PieceScale, 5 rangées (axe X) x 3 colonnes (axe Y) = 15 places : une couleur perd au plus 15 pièces.
C.Trays = {}
-- Surbrillances : un petit modèle plat (peau par usage) posé juste au-dessus de la surface de jeu.
-- Les formes s'ajoutent aux couleurs : choix = case pleine, coup = point, prise = anneau, dernier coup = case teintée.
-- L'alpha d'une entité n'agit que si RENDERMODE_TRANSCOLOR est posé AVANT SetColor (mesuré par le constructeur des modèles).
C.Highlight = {
    Skin  = { hover = 0, selected = 1, move = 2, capture = 3, last = 4 },
    Alpha = { hover = 255, selected = 255, move = 255, capture = 255, last = 255, check = 255 },
    FadeTime = 0.12,                  -- fondu d'apparition (alpha)
}
-- Caméras (à régler au banc)
C.View = {
    TransitionTime = 0.6,
    SeatLookLimit  = { yaw = 75, pitch = 35 },   -- liberté de la souris en vue assise : on tourne la tête (gauche / droite, haut / bas), limites naturelles
    HeadHideDist   = { 22, 48 }, -- caméra extérieure qui approche de mes yeux : ma tête se replie en douceur entre 48 et 22 u de l'os de la tête
    FirstPersonBody = true,     -- en vue assise et plateau, mon propre corps est dessiné (tête cachée) : je vois mes mains jouer
    Reticle        = { Radius = 10, RadiusHot = 13, Color = { r = 236, g = 230, b = 210 }, ColorHot = { r = 240, g = 196, b = 80 } },   -- réticule de visée (pixels)
    RulesFont      = { title = 34, body = 27 },   -- tailles (pixels à 1080p) du panneau des règles : plus grand que le texte courant
    HeadSend       = 0.12,      -- au plus un envoi de l'orientation de ma tête toutes les 0,12 s (l'adversaire voit ma tête suivre)
    SeatFov        = 78,    -- vue assise : le plateau ET l'adversaire (haut du corps, tête) doivent tenir dans l'image (champ vertical d'environ 60 degrés)
    SeatLook       = { x = 10, z = 20.7 },   -- point regardé en vue assise (repère de la table, côté du plateau pour ce siège) : entre le damier et la tête de l'adversaire
    BoardPitch     = 68,    -- plongée (degrés) ; plus c'est haut, moins les grandes pièces masquent les cases
    BoardFov       = 55,
    StartView      = "turn",    -- vue au début de la partie : "board", "seat" ou "turn" (plateau si c'est à moi de jouer, sinon assise)
    ReturnToSeatAfterMove = true,   -- après mon coup : retour à la vue assise (on regarde l'adversaire répondre)
    BoardOnMyTurn  = true,      -- quand c'est à moi de jouer : retour à la vue plateau (pour viser) une fois le geste de l'adversaire fini
    ToggleKey      = KEY_SPACE or 65,
    PromotionDefault = 1,       -- dame (utilisée seulement sans interface du serveur : le choix s'affiche à l'écran)
}

-- Regard et tête des joueurs assis (cl_chess_gaze.lua) : cou et tête tournent (les têtes n'ont pas de globes oculaires orientables).
-- Axes : composante de l'angle des os (p, y ou r) qui tourne la tête à gauche / droite (yaw) et qui la baisse / relève (pitch), avec leur signe ;
-- calibrés au banc sur le vrai modèle de joueur (scénario « m2tete »).
C.Gaze = {
    Enabled        = true,
    Smooth         = 7,            -- vitesse de rattrapage vers la cible (1/s) : mouvement doux
    YawLimit       = 60,           -- degrés de rotation maximale à gauche / à droite
    PitchDown      = 50,           -- regard vers le bas (le plateau est plus bas que les yeux)
    PitchUp        = 25,
    NeckShare      = 0.4,          -- part du mouvement donnée au cou (le reste à la tête)
    ScanTime       = { 1.1, 2.3 }, -- durée d'un regard sur une case pendant la réflexion (s)
    GlanceChance   = 0.12,         -- chance de lever les yeux vers l'adversaire entre deux cases
    GlanceTime     = 0.9,          -- durée de ce regard (s)
    Noise          = 1.2,          -- degrés de micro-mouvement lent
    RestPitch      = 0,            -- écart de la pose assise (degrés vers le bas) : la tête de la séquence n'est pas tout à fait de niveau
    -- calibrage (banc M2a, 08/11, corps man_shirt_07 assis en tailleur, séquence arkaia_sit7, paramètres de pose neutres) : +30 degrés sur Neck1 : p tourne vers
    -- la gauche (+26,7), y relève la tête (-30,4) ; sur Head1 : r tourne vers la gauche (+29,6), y relève la tête (-30,5). Les axes dépendent de la séquence
    -- d'assise : à refaire si C.Pose.Sequence change. La boucle fermée corrige les écarts de gain.
    Axes           = { neck = { yaw = "p", yawSign = 1, pitch = "y", pitchSign = -1 }, head = { yaw = "r", yawSign = 1, pitch = "y", pitchSign = -1 } },
    -- direction du visage dans le repère de l'os Head1 (x : avant de l'os, y : -droite, z : haut), mesurée au banc sur le point d'attache « eyes » de la tête
    Face           = { 0.172, -0.985, 0.0 },
    CmdLimit       = 80,           -- commande maximale (degrés) demandée au cou et à la tête : la boucle de correction ne s'emballe jamais
    SendInterval   = 0.2,          -- au plus un envoi de ma case visée toutes les 0,2 s
}

-- Main qui prend et déplace les pièces (cl_chess_hands.lua) : durées en secondes, hauteurs en unités
C.Hands = {
    Enabled    = true,
    Hand       = "R",            -- main qui joue (os « R » ou « L » du squelette)
    Times      = { reach = 0.22, down = 0.11, grasp = 0.13, lift = 0.10, carry = 0.27, place = 0.10, release = 0.11, retreat = 0.22 },
    Clear      = 6.5,            -- hauteur de passage au-dessus des pièces
    GripFrac   = 0.82,           -- fraction de la hauteur de la pièce où la main la tient
    Palm       = 3.5,            -- poignet -> centre de la paume
    CarryArc   = 3.0,            -- bosse en plus pendant le transport
    Pole       = { side = 0.8, down = 0.6 },   -- direction préférée du coude : vers l'extérieur et vers le bas
    ReachMargin = 0.97,          -- le bras ne se tend jamais complètement
    RestArms   = true,           -- les deux bras sont réglés par le système tant que le joueur est assis (mains sur les genoux)
    Rest       = { Up = 1.4, Back = 1.6, In = 1.6 },   -- poignet au repos : au-dessus du genou, un peu en arrière, un peu vers l'intérieur (u)
    RestBlend  = 0.5,            -- fondu de l'animation vers les mains sur les genoux à l'arrivée du joueur (s)
    -- doigts (degrés {p, y, r} par os de chaque doigt, relatifs à la pose de l'animation) : « Open » = main ouverte à l'approche, « Pinch » = pince à la prise.
    -- Réglés au banc (m2calib) ; Rate = vitesse de fermeture / d'ouverture (1/s).
    -- Mesures du banc (08/11) : pour tous les doigts l'axe de flexion est « y » (+ = on déplie, - = on plie) ; pouce : base (axe p : + écarte vers l'avant, axe y :
    -- + rapproche de la paume). Pose d'assise : le pouce et l'index forment déjà un cercle (pince).
    Fingers    = { Enabled = true, Rate = 14,
        Open  = { thumb = { { 20, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 } }, index = { { 0, 20, 0 }, { 0, 20, 0 }, { 0, 15, 0 } }, middle = { { 0, 20, 0 }, { 0, 20, 0 }, { 0, 15, 0 } },
            ring = { { 0, 15, 0 }, { 0, 15, 0 }, { 0, 10, 0 } }, pinky = { { 0, 15, 0 }, { 0, 15, 0 }, { 0, 10, 0 } } },
        -- Pinch = pose fermée - Open : pouce, index et majeur retrouvent la pose de l'animation (le cercle pouce-index) ; annulaire et auriculaire se replient doucement
        Pinch = { thumb = { { -20, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 } }, index = { { 0, -20, 0 }, { 0, -20, 0 }, { 0, -15, 0 } }, middle = { { 0, -20, 0 }, { 0, -20, 0 }, { 0, -15, 0 } },
            ring = { { 0, -25, 0 }, { 0, -25, 0 }, { 0, -20, 0 } }, pinky = { { 0, -25, 0 }, { 0, -25, 0 }, { 0, -20, 0 } } } },
    -- point de pince : décalage du poignet au point où la pièce est tenue entre le pouce et l'index, dans le repère de la main (d : doigts, l : latéral,
    -- n : sortie de paume), mesuré au banc sur la pose d'assise (u) ; Bias : paume un peu tournée vers le joueur ; RollMax : torsion maximale du poignet (degrés)
    Pinch      = { Enabled = true, d = 4.0, l = -0.8, n = 2.4, Pad = 0.9, Bias = 0.35, RollMax = 60, RollRate = 12 },
    -- prise adaptée à la pièce : hauteur de prise (fraction de la hauteur : cou / pied de la pièce) par type (pion, cavalier, fou, tour, dame, roi) ;
    -- serrage de la pince = clamp(a - b x largeur, min, 1) : moins fermée sur une grande pièce
    GripByType = { 0.74, 0.62, 0.70, 0.64, 0.72, 0.74 },
    GripClose  = { 1.15, 0.22, 0.62 },
    OverLift   = 6.0,            -- hauteur (u au-dessus du plateau) où la main repasse le rebord du coffret en revenant au genou
    OverFrac   = 0.45,           -- place de ce point entre le genou (0) et la case où la pièce vient d'être posée (1)
    -- attente pensive : poses tirées au hasard (poids), durées (s), cibles des mains autour de la tête (u : avant, droite, haut ; repère du buste),
    -- buste penché (degrés). Sans cible : la main reste sur son genou.
    Idle       = { Enabled = true, Blend = 2.6, ScratchRate = 2.2, ScratchAmp = 0.45,
        Weights  = { genoux = 3, menton = 3, menton2 = 2, joue = 1.5, penche = 2 },
        Duration = { genoux = { 3, 6 }, menton = { 4, 8 }, menton2 = { 3.5, 7 }, joue = { 1.8, 3 }, penche = { 3, 6 } },
        Poses    = {
            genoux  = { lean = 0 },
            menton  = { R = { 2.6, 0.6, -3.6 }, lean = 8 },                         -- menton dans la main droite, coude vers le genou
            menton2 = { R = { 2.8, 1.1, -3.8 }, L = { 2.8, -1.1, -3.8 }, lean = 10 }, -- deux mains sous le menton
            joue    = { R = { 0.6, 2.6, 0.4 }, scratch = true, lean = 3 },            -- se gratte la tempe
            penche  = { lean = 14 },                                                -- penché vers le plateau, mains sur les genoux
        } },
    SpeedVar   = 0.1,            -- la durée d'un geste varie de +/- 10 % d'un coup à l'autre
    Breath     = { Enabled = true, Rate = 0.25, Chest = 0.9 },     -- respiration au repos : fréquence (Hz), amplitude du haut du torse (degrés)
    -- effort d'atteinte (0 à 1), un seul réglage qui répartit le travail quand la main doit dépasser la portée du bras (cases du fond : à plus de 30 u de
    -- l'épaule, le bras en fait 21). Mesures du banc (08/11, séquence arkaia_sit7, +20 degrés) : buste (axe y) : Spine +4,5 u d'épaule vers l'avant,
    -- Spine1 +3,1, Spine2 +2,1 ; rotation du buste (axe r, + = épaule droite en avant) : environ +2,1 u par os ; clavicule droite (axe p, +25 degrés) : épaule +2,2 u.
    -- Le buste reste à peu près droit (Lean.Max) ; l'épaule et l'allongement du bras font le reste.
    Effort     = { Enabled = true, Target = 0.88, Gain = 0.05, Rate = 3.2,
        Lean     = { Max = 22, Axis = "y", Sign = 1, Weights = { Spine = 0.6, Spine1 = 0.3, Spine2 = 0.1 } },
        Twist    = { Max = 30, Axis = "r", Sign = 1, Weights = { Spine = 0.34, Spine1 = 0.33, Spine2 = 0.33 } },
        Shoulder = { Max = 30, Axis = "p", Sign = 1 },
        Stretch  = { Max = 1.35 } },
}

ArkChess.ApplyGeometry(G)

-- Portée d'affichage côté client
-- 08/11/2026 : le decor se cree sous CreateDistance et se detruit au-dela de DrawDistance (l'ecart
-- evite de recreer ~40 modeles a chaque pas a la limite). Au-dela de DetailDistance, les pieces et
-- les bacs ne sont plus dessines, et les mains et les regards (calcul d'os) s'arretent.
C.Client = {
    CreateDistance = 1400,
    DrawDistance   = 1600,
    DetailDistance = 700,
    PrunePeriod    = 2,
}

-- Sons (base du jeu pour l'instant ; les fichiers finis viendront avec les modèles)
C.Sounds = {
    Invocation = "slayn/arkaia/arkaia_chess/invocation.wav",            -- souffle à l'impact de la main (copié dans le contenu des échecs)
    InvocationEnd = "slayn/arkaia/arkaia_chess/invocation_inverse.wav", -- renvoi : le même son joué à l'envers (copie retournée, rien de synthétisé)
    -- sons d'Arkaïa (contenu du serveur, collection Arkaïa « son ») : utilisés tels quels, pas copiés
    Mudras     = "ark_sound/ark_mudras.wav",                            -- signes de main (son des signes des jutsus du serveur, 1,1 s)
    Poof       = "slayn/arkaia/arkaia_karatachi/smoke_1.wav",           -- « pouf » de fumée
    PoofTail   = "slayn/arkaia/arkaia_karatachi/entry_smoke.wav",       -- souffle de la fumée qui retombe
    Land       = "physics/wood/wood_box_impact_soft2.wav",              -- la table et ses pièces touchent le sol (jeu de base)
    -- 08/11/2026 : sons de partie, bois du jeu de base rejoues plus aigus (une piece, pas une caisse ;
    -- clics courts mesures : 0,1 a 0,2 s). Joues quand la piece TOUCHE le plateau ou le bac
    -- (cl_chess_fx.lua, F.Poser), pas a l'arrivee du coup : la main la porte encore.
    Pose       = { "physics/wood/wood_furniture_impact_soft1.wav", "physics/wood/wood_furniture_impact_soft3.wav",
                   "physics/wood/wood_plank_impact_soft1.wav" },
    Prise      = { "physics/wood/wood_solid_impact_hard1.wav", "physics/wood/wood_solid_impact_hard3.wav" },
    Bac        = { "physics/wood/wood_plank_impact_soft2.wav" },
    Check      = "plats/elevbell1.wav",                                -- cloche discrete, aigue (echec)
    Fin        = "plats/elevbell1.wav",                                -- la meme, grave (fin de partie)
    Illegal    = "buttons/button10.wav",
    -- Les deux joueurs entendent tout ; autour, seulement dans ce rayon (unites, ~3 m) et de plus
    -- en plus bas vers le bord.
    Rayon      = 160,
}

-- Effets (PCF communs, copiés dans le contenu du système)
C.Fx = {
    Circle = "arkaia_invocation_cercle",
    Smoke  = "arkaia_invocation_fumee",
    Seal   = "arkaia_chess_sceau",          -- le sceau se trace en un éclair (12 traits en 0,3 s) à l'impact de la main, puis s'efface (2,6 s en tout)
    SealEnd = "arkaia_chess_sceau_fin",     -- renvoi : le sceau entier, puis les traits s'effacent dans l'ordre inverse
    Particles = { "particles/arkaia_invocation_cercle.pcf", "particles/arkaia_invocation_fumee.pcf", "particles/arkaia_chess_sceau.pcf" },
}

-- ---------------------------------------------------------------------------
-- Textes (français)
-- ---------------------------------------------------------------------------
C.Text = {
    Title          = "Échecs",
    Free           = "Libre",
    Busy           = "Occupée",
    Playing        = "En cours",
    WaitOpponent   = "En attente d'un adversaire",
    Request        = "%s veut jouer contre vous.",
    Drawing        = "Tirage des couleurs...",
    YouWhite       = "Vous jouez les Blancs",
    YouBlack       = "Vous jouez les Noirs",
    YourTurn       = "À vous de jouer",
    TheirTurn      = "L'adversaire joue",
    Check          = "Échec !",
    White          = "Blancs",
    Black          = "Noirs",
    SwitchView     = "Espace : changer de vue",
    EloLine        = "%s  ·  %d",           -- nom et cote Élo
    EloNew         = "%s  ·  nouveau",
    TopTitle       = "Classement des échecs",
    TopSub         = "Les 10 meilleures cotes Élo du serveur",
    TopEmpty       = "Aucune partie classée pour l'instant.",
    TopRow         = "%d.   %s",
    TopGames       = "%d parties",
    TopGame1       = "%d partie",
    Keys           = "Clic gauche : choisir / jouer   |   Clic droit : annuler   |   Espace : changer de vue   |   R : règles   |   T : classement   |   N : proposer la nulle   |   E : abandonner   |   M : mise   |   Échap : fermer",
    SelectionLabel = "Sélection : %s",
    SquareLabel    = "Case %s",
    DrawOffered    = "L'adversaire propose la nulle.",
    DrawOfferTitle = "NULLE PROPOSÉE",
    DrawOfferText  = "Votre adversaire propose la nulle. Acceptez-vous ?",
    DrawAccept     = "ACCEPTER",
    DrawRefuse     = "REFUSER",
    ResignTitle    = "ABANDONNER ?",
    ResignText     = "Vous perdez la partie. Cette action est définitive.",
    ResignConfirm  = "ABANDONNER",
    ResignCancel   = "ANNULER",
    PromotionTitle = "Promotion",
    PromotionText  = "Choisissez la pièce qui remplace votre pion.",
    PromotionNames = { [1] = "Dame", [2] = "Tour", [3] = "Fou", [4] = "Cavalier" },
    SeatHint       = "Vue assise : Espace pour viser sur le plateau",
    RulesTitle     = "Règles des échecs",
    RulesSub       = "R ou Échap pour fermer",
    -- Règles (panneau « R ») : liste de sections { title, lines = { paragraphes } }
    Rules = {
        { title = "But du jeu", lines = {
            "Mettre le roi adverse en échec et mat : il est attaqué et aucun coup ne peut l'en sauver.",
            "Les Blancs jouent en premier, puis chacun son tour. Une pièce ne peut jamais se poser sur une pièce de sa couleur ; elle prend une pièce adverse en prenant sa place.",
        } },
        { title = "Le déplacement des pièces", lines = {
            "Le roi avance d'une case dans toutes les directions.",
            "La dame se déplace d'autant de cases qu'on veut, en ligne droite ou en diagonale.",
            "La tour se déplace d'autant de cases qu'on veut, en ligne droite (avant, arrière ou côté).",
            "Le fou se déplace d'autant de cases qu'on veut, en diagonale.",
            "Le cavalier saute en L : deux cases dans une direction puis une sur le côté. Il peut passer par-dessus les autres pièces.",
            "Le pion avance d'une case (de deux cases depuis sa case de départ) et prend en diagonale, d'une case vers l'avant.",
        } },
        { title = "Les coups spéciaux", lines = {
            "Le roque : le roi se déplace de deux cases vers une tour, et la tour passe de l'autre côté du roi. Il faut que ni le roi ni cette tour n'aient bougé, que les cases entre eux soient libres, que le roi ne soit pas en échec et qu'il ne traverse ni n'arrive sur une case attaquée.",
            "La prise en passant : si un pion adverse avance de deux cases et se retrouve à côté de votre pion, vous pouvez le prendre aussitôt, comme s'il n'avait avancé que d'une case. Ce droit ne dure qu'un coup.",
            "La promotion : un pion qui atteint la dernière rangée devient une dame, une tour, un fou ou un cavalier, au choix. Le choix s'affiche à l'écran.",
        } },
        { title = "Échec, mat et pat", lines = {
            "Échec : votre roi est attaqué. Vous devez parer l'attaque (bouger le roi, interposer une pièce ou prendre l'attaquant). Un coup qui laisse son propre roi en échec est refusé.",
            "Échec et mat : le roi est attaqué et aucun coup ne le sauve. La partie est perdue pour lui.",
            "Pat : le roi n'est pas attaqué mais aucun coup n'est possible. La partie est nulle.",
        } },
        { title = "La partie nulle", lines = {
            "Par accord : touche N pour proposer la nulle ; votre adversaire accepte ou refuse (3 propositions au plus par partie).",
            "Quand la même position se répète trois fois, après 50 coups de chaque camp sans prise ni coup de pion, ou quand il reste trop peu de pièces pour mater.",
        } },
        { title = "Le temps", lines = {
            "Chaque coup se joue en 60 secondes : le chrono repart de zéro après chaque coup. Qui dépasse le temps perd la partie.",
            "Abandonner : touche E, avec confirmation. Quitter la partie (déconnexion) plus d'une minute vaut abandon.",
        } },
        { title = "Les touches", lines = {
            "Clic gauche sur une de vos pièces pour la choisir, puis sur une case allumée pour jouer. Clic droit pour annuler.",
            "Espace : alterner entre la vue assise (on voit l'adversaire) et la vue plateau (on vise). R : ce panneau. N : proposer la nulle. E : abandonner. Échap : fermer.",
        } },
    },
    DrawSent       = "Nulle proposée.",
    DrawDeclined   = "Nulle refusée.",
    NoSpace        = "Pas assez de place ici.",
    TableBusy      = "Cette table est occupée.",
    TooFar         = "Vous êtes trop loin de la table.",
    Cooldown       = "Le sceau n'est pas encore rechargé.",
    TooMany        = "Trop de tables sont déjà posées.",
    NotAllowed     = "Vous ne pouvez pas invoquer de table maintenant.",
    NoContent      = "Les modèles de la table ne sont pas installés.",
    IllegalMove    = "Coup refusé.",
    Results = {
        mate               = "Échec et mat. %s gagnent.",
        stalemate          = "Pat : partie nulle.",
        draw_agreement     = "Nulle par accord.",
        draw_threefold     = "Nulle : même position trois fois.",
        draw_fifty         = "Nulle : 50 coups sans prise ni pion.",
        draw_insufficient  = "Nulle : matériel insuffisant.",
        timeout            = "Temps écoulé. %s gagnent.",
        resign             = "%s ont abandonné.",
        abandon            = "%s se sont déconnectés.",
        cancelled          = "Partie annulée.",
    },
}

-- ---------------------------------------------------------------------------
-- Codes partagés (serveur et client)
-- ---------------------------------------------------------------------------
ArkChess.STATE = { FREE = 0, REQUEST = 1, STAKE = 2, DRAW = 3, PLAYING = 4, OVER = 5 }
ArkChess.STATE_NAME = { [0] = "libre", [1] = "demande", [2] = "pari", [3] = "tirage", [4] = "en_cours", [5] = "fin" }

-- raisons de fin <-> code réseau (3 bits sur 4)
ArkChess.RESULT = { none = 0, mate = 1, stalemate = 2, draw_agreement = 3, draw_threefold = 4, draw_fifty = 5,
    draw_insufficient = 6, timeout = 7, resign = 8, abandon = 9, cancelled = 10 }
ArkChess.RESULT_NAME = {}
for k, v in pairs(ArkChess.RESULT) do ArkChess.RESULT_NAME[v] = k end

ArkChess.NET = {
    Summon = "Ark_Chess_Summon", Dismiss = "Ark_Chess_Dismiss", Join = "Ark_Chess_Join", Answer = "Ark_Chess_Answer",
    Option = "Ark_Chess_Option", Move = "Ark_Chess_Move", Resign = "Ark_Chess_Resign", DrawOffer = "Ark_Chess_DrawOffer",
    State = "Ark_Chess_State", Moves = "Ark_Chess_Moves", Event = "Ark_Chess_Event", Prompt = "Ark_Chess_Prompt",
    Fx = "Ark_Chess_Fx", Look = "Ark_Chess_Look", Head = "Ark_Chess_Head", Top = "Ark_Chess_Top",
    Mise = "Ark_Chess_Mise",
}

-- types de réponse (Ark_Chess_Answer)
ArkChess.ANSWER = { Join = 1, Stake = 2, Draw = 3, Rematch = 4 }

-- phases d'effet (Ark_Chess_Fx)
ArkChess.FX = { Circle = 1, Smoke = 2, SmokeDismiss = 3, SmokeSmall = 4, Seal = 5, SealEnd = 6 }

-- événements (Ark_Chess_Event)
ArkChess.EVENT = { Move = 1, Illegal = 2, Check = 3, End = 4, DrawOffer = 5, DrawAnswer = 6, Text = 7 }

-- ---------------------------------------------------------------------------
-- Aides communes (sans API graphique)
-- ---------------------------------------------------------------------------
-- Case (0..63) -> position dans le repère de la table (x, y) pour un plateau dont les blancs
-- sont du côté du siège whiteSeat (1 ou 2). Retourne x, y, z (surface de jeu).
function ArkChess.SquareToLocal(sq, whiteSeat)
    local B = ArkChess.Config.Board
    local f, r = sq % 8, math.floor(sq / 8)
    local s = B.SquareSize
    local x, y
    if whiteSeat == 2 then
        -- blancs au siège 2 (en +X), regardant vers -X : leur gauche est -Y
        x = (3.5 - r) * s
        y = (f - 3.5) * s
    else
        -- blancs au siège 1 (en -X), regardant vers +X : leur gauche est +Y
        x = (r - 3.5) * s
        y = (3.5 - f) * s
    end
    return B.Center[1] + x, B.Center[2] + y, B.Center[3] + B.Thickness
end

-- Inverse : (x, y) du repère de la table -> case 0..63, ou nil hors du plateau.
function ArkChess.LocalToSquare(x, y, whiteSeat)
    local B = ArkChess.Config.Board
    local s = B.SquareSize
    local dx, dy = x - B.Center[1], y - B.Center[2]
    local r, f
    if whiteSeat == 2 then
        r = math.floor(3.5 - dx / s + 0.5)
        f = math.floor(dy / s + 3.5 + 0.5)
    else
        r = math.floor(dx / s + 3.5 + 0.5)
        f = math.floor(3.5 - dy / s + 0.5)
    end
    if r < 0 or r > 7 or f < 0 or f > 7 then return nil end
    return r * 8 + f
end

function ArkChess.SquareName(sq) return string.char(97 + sq % 8) .. tostring(math.floor(sq / 8) + 1) end

-- « e4 » -> 0..63 (nil si le nom est invalide)
function ArkChess.NameToSquare(n)
    if type(n) ~= "string" or #n ~= 2 then return nil end
    local f, r = string.byte(n, 1) - 97, string.byte(n, 2) - 48
    if f < 0 or f > 7 or r < 1 or r > 8 then return nil end
    return (r - 1) * 8 + f
end


-- ---------------------------------------------------------------------------
-- Contenu : les modèles sont dans un addon de contenu (models/, materials/, particles/, sound/), séparé de l'addon de code
-- ---------------------------------------------------------------------------
-- Tous les modèles dont le système a besoin (sans doublon, triés)
function ArkChess.ModelList()
    local seen, out = {}, {}
    local function add(m)
        if m and not seen[m] then
            seen[m] = true
            out[#out + 1] = m
        end
    end
    for _, m in pairs(C.Models) do add(m) end
    for _, t in ipairs(C.Pieces.Types) do add(t.model) end
    table.sort(out)
    return out
end

-- Le contenu est-il installé (fichiers .mdl visibles par le jeu) ? Renvoie ok, liste des modèles manquants.
-- Un résultat positif est mémorisé ; un résultat négatif est recalculé à chaque appel.
function ArkChess.ContentStatus()
    if ArkChess._contentOK then return true, {} end
    local missing = {}
    for _, m in ipairs(ArkChess.ModelList()) do
        if not file.Exists(m, "GAME") then missing[#missing + 1] = m end
    end
    if #missing == 0 then ArkChess._contentOK = true end
    return #missing == 0, missing
end

return C

