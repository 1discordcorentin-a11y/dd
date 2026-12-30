-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_papier.lua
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
--  ARK_ACADEMY — LE PAPIER
--
--  L'académie ne s'affiche pas sur le même fond que le reste du serveur. Ses
--  écrans sont des DOCUMENTS : un registre d'équipes, un bulletin, un cahier.
--  Ce fichier fournit la matière — papier, encre, cire, sons — et rhabille les
--  composants d'ARK_UI plutôt que d'en écrire de nouveaux.
--
--  POURQUOI ON NE FAIT PAS UN DEUXIÈME ARK_UI. La charte reste la source :
--  `UI.Frame` garde son animation d'ouverture, sa croix, sa touche ÉCHAP, son
--  voile ; `UI.Button` garde son survol, son enfoncement, son clic. On ne
--  remplace QUE la fonction de peinture. Un composant qu'ARK_UI corrigera
--  demain restera corrigé ici.
--
--  ZÉRO ALLOCATION PAR IMAGE (OPTIMISATION.md §2) : les couleurs de travail
--  sont réécrites sur place, jamais recréées, et aucun `Material` n'est demandé
--  ailleurs qu'au chargement du fichier.
-- ============================================================================

if SERVER then return end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.Papier = ARK_ACADEMY.Papier or {}

local PAP = ARK_ACADEMY.Papier

-- ── La matière ──────────────────────────────────────────────────────────────
--
--  `noclamp` sur la tuile : c'est ce qui autorise des coordonnées de texture
--  au-delà de 1, donc la répétition. Sans lui, le fond serait un seul carreau
--  étiré sur toute la fenêtre et le grain deviendrait de la bouillie.
-- 08/12 (chargement du jeu) : ces images etaient decodees par chaque joueur au chargement. Chacune l'est
-- maintenant a son premier dessin.
local CHEMINS_PARESSEUX = {
    M_TUILE = { "slayn/arkaia/arkaia_papier/arkaia_papier_tuile.png", "noclamp smooth" },
    M_PANNEAU = { "slayn/arkaia/arkaia_papier/arkaia_papier_panneau.png", "smooth" },
    M_PARCHE = { "slayn/arkaia/arkaia_papier/arkaia_papier_parchemin.png", "smooth" },
    M_SCEAU = { "slayn/arkaia/arkaia_papier/arkaia_sceau.png", "smooth" },
    M_COIN = { "slayn/arkaia/arkaia_papier/arkaia_papier_coin.png", "smooth" },
    M_BANDE_G = { "slayn/arkaia/arkaia_papier/arkaia_papier_bande_g.png", "smooth" },
    M_BANDE_M = { "slayn/arkaia/arkaia_papier/arkaia_papier_bande_m.png", "smooth" },
    M_BANDE_D = { "slayn/arkaia/arkaia_papier/arkaia_papier_bande_d.png", "smooth" },
}
local MATS_PARESSEUX = setmetatable({}, { __index = function(t, k)
    local c = CHEMINS_PARESSEUX[k]
    if not c then return nil end
    local m = Material(c[1], c[2])
    rawset(t, k, m)
    return m
end })

-- PAP.MAT (lu aussi par cl_academy_papier_composants et ark_fs/cl_tablette) : meme chargement au premier usage.
local NOMS_PAP_MAT = { tuile = "M_TUILE", panneau = "M_PANNEAU", parchemin = "M_PARCHE", sceau = "M_SCEAU", coin = "M_COIN" }
PAP.MAT = setmetatable({}, { __index = function(t, k)
    local n = NOMS_PAP_MAT[k]
    if not n then return nil end
    local m = MATS_PARESSEUX[n]
    rawset(t, k, m)
    return m
end })

-- Marge inextensible du panneau, EN FRACTION DE LA TEXTURE : le fichier fait
-- 256 px et sa frange déchirée occupe les 34 premiers.
local U_PAN = 34 / 256

-- Le parchemin : rouleau à gauche, cadre à droite, papier étirable entre les
-- deux. Mesuré sur le fichier (1920x1080).
local U_PAR_G, U_PAR_D = 300 / 1920, 1820 / 1920
local RATIO_PAR_G, RATIO_PAR_D = 300 / 1080, 100 / 1080

-- ── L'encre ─────────────────────────────────────────────────────────────────
--
--  Les jetons d'ARK_UI sont calibrés pour du fond sombre : `UI.TEXT` est un
--  blanc bleuté, illisible sur du papier. On pose donc une palette d'encre, et
--  c'est la SEULE de tout l'addon — aucune couleur au jugé dans les écrans.
PAP.ENCRE      = Color( 38,  31,  24)   -- le texte courant
PAP.ENCRE_FORT = Color( 22,  17,  13)   -- les titres
--  TOUTES LES ENCRES DE TEXTE TIENNENT 4,5:1 SUR LE PAPIER REEL (L = 0,66,
--  et 0,62 dans le grain sombre de la texture — c'est la qu'on mesure, pas sur
--  l'aplat de repli). ENCRE_PALE porte les libelles en petites capitales,
--  ENCRE_MORTE les mentions secondaires : « Dernier cours jamais » a 3,1:1 en
--  15 px, c'etait un gris qu'on devinait. On ne fait plus de texte sous 4,5:1.
PAP.ENCRE_PALE = Color( 84,  70,  54)   -- les surtitres, les mentions
PAP.ENCRE_MORTE= Color(104,  90,  72)   -- ce qui est vide ou désactivé
--  LA TRAME N'EST PAS UNE ENCRE DE TEXTE : c'est la couleur des points de
--  conduite et du sceau des etats vides. Elle garde l'ancienne valeur de
--  ENCRE_MORTE — un trait decoratif n'a pas a tenir un contraste de lecture,
--  et l'assombrir aurait durci toute la page.
PAP.TRAME      = Color(132, 118,  96)
PAP.ROUGE      = Color(158,  44,  38)   -- la correction, la marge, le refus
PAP.BLEU       = Color( 46,  62, 104)   -- la seconde encre
PAP.PAPIER     = Color(226, 216, 198)
PAP.LIGNE      = Color( 96, 110, 128,  52)   -- la réglure
PAP.MARGE      = Color(168,  62,  52,  76)   -- le filet rouge de la marge
PAP.OMBRE      = Color( 52,  40,  26, 150)

-- Le parchemin est gris froid dans son fichier ; teinté, il rentre dans la
-- famille du papier au lieu de trancher comme une plaque de métal.
PAP.PLAQUE     = Color(214, 200, 178)

-- ── L'écriture ──────────────────────────────────────────────────────────────
--
--  DE LA VRAIE ÉCRITURE. Les trois familles de la charte sont une display
--  industrielle, une géométrique d'écran et une technique : aucune ne dit
--  « papier », et tout le poids de l'identité retombait sur les textures.
--
--  Deux mains, comme sur un vrai formulaire :
--    · CAVEAT       — la main qui écrit : titres, noms d'equipe, signature ;
--    · PATRICK HAND — la main appliquée : ce que le joueur ecrit dans son cahier ;
--    · POPPINS      — l'imprime : tout ce qui se LIT (noms, valeurs, mentions).
--
--  Les LIBELLÉS IMPRIMÉS (« CAISSE DU VILLAGE »), les boutons et les chiffres
--  gardent les polices de la charte : sur un formulaire, ce qui est imprimé
--  d'avance n'est pas écrit à la main. C'est ce contraste qui fait document.
--
--  Les polices (Caveat, Patrick Hand) partent par l'item Workshop 1
--  (resource/fonts), comme tout le contenu du serveur. Une police manquante ne
--  dégrade pas : elle fait retomber tout l'écran sur la police système du
--  client — d'où l'importance de republier l'item quand on en ajoute une.
--  L'IMPRIME SE LIT, LA MAIN SE REGARDE — et c'est la regle que ce fichier
--  enoncait deja sans l'appliquer. Tout le CONTENU etait manuscrit : noms,
--  notes, corps des dialogues, sur plusieurs lignes, en Patrick Hand a un pixel
--  de trait sur un fond texture. Le proprietaire a dit « on ne lit rien » ; la
--  mesure dit pourquoi : hauteur d'x de 9 px et un trait de 1 px.
--
--  La main reste la ou on la REGARDE : titres de fenetre, noms d'equipe,
--  signatures, et ce que le joueur ecrit lui-meme (cahier). Tout ce qu'on lit
--  passe en Poppins, la police de corps de la charte — le trait triple.
local POLICES = {
    -- la main : decor
    Titre     = { "Caveat",       54, 700 },   -- titres de fenêtre, noms d'équipe
    Signature = { "Caveat",       34, 700 },   -- signatures, mentions de la main
    Manuscrit = { "Patrick Hand", 28, 500 },   -- ce que le JOUEUR ecrit (cahier)

    -- l'imprime : tout ce qui se lit
    Main      = { "Poppins",      26, 500 },   -- le corps : noms, valeurs
    MainB     = { "Poppins",      27, 700 },   -- le corps qui compte
    Petit     = { "Poppins",      21, 500 },   -- les mentions
    Sous      = { "Poppins",      22, 500 },   -- sous-titres de fenetre
    Label     = { "Poppins",      16, 700 },   -- petites capitales, numeros
}

local function BatirPolices()
    local e = ScrH() / 1080
    for nom, d in pairs(POLICES) do
        surface.CreateFont("ArkPapier_" .. nom, {
            font = d[1], size = math.max(1, math.floor(d[2] * e)),
            weight = d[3], antialias = true, extended = true,
        })
    end
end
BatirPolices()
hook.Add("OnScreenSizeChanged", "ARK_Academie_Polices", BatirPolices)

--- Le nom GMod d'une police de papier.
function PAP.F(nom) return "ArkPapier_" .. nom end

-- couleurs de travail : réécrites, jamais recréées
local sc1 = Color(255, 255, 255)
local sc2 = Color(255, 255, 255)
-- Le troisième appartient au cachet SEUL. Il reçoit une couleur qui vient
-- souvent de `PAP.C`, donc de `sc1` : s'il réécrivait `sc1` pour son ombre, il
-- détruirait la couleur qu'on est en train de lui passer.
local sc3 = Color(255, 255, 255)

--- Teinte d'une couleur, sans allouer.
function PAP.C(col, a)
    sc1.r, sc1.g, sc1.b, sc1.a = col.r, col.g, col.b, a or col.a
    return sc1
end

--- Mélange, sans allouer. `t` = 0 → `a`, 1 → `b`.
function PAP.Mix(a, b, t)
    t = math.Clamp(t, 0, 1)
    sc2.r = a.r + (b.r - a.r) * t
    sc2.g = a.g + (b.g - a.g) * t
    sc2.b = a.b + (b.b - a.b) * t
    sc2.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * t
    return sc2
end

-- ── Les sons ────────────────────────────────────────────────────────────────
--
--  Ils sont synthétisés à partir de la même matière (bruit filtré + enveloppe),
--  c'est pour ça qu'ils sonnent de la même famille. Chaque événement a
--  plusieurs prises : rejouer trois fois le MÊME fichier de page s'entend
--  immédiatement comme une machine.
local RACINE = "slayn/arkaia/arkaia_papier/"

--  { prises, volume, écart de hauteur, délai minimal entre deux }
--  REFAITS, ET MOINS FORTS. La mesure de l'ancienne serie disait tout :
--  cachet et registre etaient des oscillateurs sinus balayes (99 % de l'energie
--  sous 500 Hz — la recette d'une grosse caisse), la page gardait une seconde
--  attaque au milieu du son (la « culasse »), et les prises etaient des clones
--  au meme tirage. La nouvelle serie est tout en bruit filtre, une prise = un
--  tirage, des durees qui varient, aucune pente raide apres le pic.
--
--  Et on en JOUE MOINS : plus de son par caractere tape, plus de son sur une
--  selection ni sur un bouton desactive. Un son par geste.
--  ET PLUS BAS ENCORE. « Trop agressifs » : un son d'interface est un
--  accompagnement, il ne doit jamais se faire remarquer. On les joue a peine
--  au-dessus du seuil ou on les entend.
local SONS = {
    page    = { { "page_1.wav", "page_2.wav", "page_3.wav" },          0.18, 4, 0.20 },
    feuille = { { "feuille_1.wav", "feuille_2.wav", "feuille_3.wav" }, 0.14, 6, 0.15 },
    plume   = { { "plume_1.wav", "plume_2.wav" },                      0.12, 6, 0.12 },
    rature  = { { "rature.wav" },                                      0.20, 4, 0.25 },
    cachet  = { { "cachet_1.wav", "cachet_2.wav" },                    0.24, 3, 0.15 },
    ouvre   = { { "registre_ouvre.wav" },                              0.20, 2, 0.40 },
    ferme   = { { "registre_ferme.wav" },                              0.20, 2, 0.40 },
}

local dernier = {}
local precedent = {}

--- Joue un son de papier.
---
--- `EmitSound` sur le joueur local, et pas `surface.PlaySound` : c'est le seul
--- des deux qui accepte un volume et une HAUTEUR. Sans variation de hauteur,
--- quatre traits de plume d'affilée s'entendent comme un échantillon rejoué —
--- c'est le pattern d'`ark_qte`, pour la même raison.
---
--- On ne rejoue jamais deux fois de suite la même prise.
function PAP.Son(nom)
    local def = SONS[nom]
    if not def then return end

    local t = RealTime()
    if t - (dernier[nom] or 0) < def[4] then return end
    dernier[nom] = t

    local liste = def[1]
    local i = math.random(#liste)
    if #liste > 1 and i == precedent[nom] then i = i % #liste + 1 end
    precedent[nom] = i

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    lp:EmitSound(RACINE .. liste[i], 60,
        100 + math.random(-def[3], def[3]), def[2], CHAN_STATIC)
end

--- Comme `PAP.Son`, mais on impose la hauteur et le volume. Sert quand le même
--- bruit doit dire autre chose : une rature grave, c'est une équipe dissoute.
function PAP.SonEx(nom, hauteur, volume)
    local def = SONS[nom]
    if not def then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local liste = def[1]
    lp:EmitSound(RACINE .. liste[math.random(#liste)], 60,
        hauteur or 100, volume or def[2], CHAN_STATIC)
end

-- ── Le dessin ───────────────────────────────────────────────────────────────
--
--  LE CONTENU PEUT NE PAS ÊTRE LÀ. Le dépôt ne distribue rien par
--  `resource.AddFile` : ces PNG arrivent par la collection workshop. Tant que
--  l'item n'est pas republié, `Material` rend la texture d'erreur — et un damier
--  rose fluo sur toute la fenêtre est bien pire qu'un aplat beige. On teste donc
--  une fois, et tout le module retombe sur un rendu plat mais correct.
local DISPO = not (MATS_PARESSEUX.M_PANNEAU:IsError() or MATS_PARESSEUX.M_TUILE:IsError() or MATS_PARESSEUX.M_SCEAU:IsError())

function PAP.Dispo() return DISPO end

--- Le repli : du papier plat, cerné d'un filet. Moche, mais lisible.
local function Replique(x, y, w, h)
    surface.SetDrawColor(PAP.PAPIER)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(PAP.C(PAP.ENCRE, 60))
    surface.DrawOutlinedRect(x, y, w, h, 1)
end

--- Neuf morceaux : les quatre coins restent à leur taille, les quatre bords ne
--- s'étirent que dans un sens, et seul le centre s'étire dans les deux.
---
--- C'EST CE QUI FAIT QU'UNE FEUILLE RESTE UNE FEUILLE. Étirée d'un bloc, sa
--- frange déchirée s'allonge en traînées et le papier devient un aplat beige.
--- `sansCentre` : ne peint que la bordure. Sert quand on veut poser autre chose
--- au milieu (le grain tuilé d'une grande fenêtre, par exemple) sans que le
--- centre étiré du panneau vienne l'écraser.
function PAP.Neuf(mat, x, y, w, h, marge, col, sansCentre)
    if w <= 0 or h <= 0 then return end
    if not DISPO then Replique(x, y, w, h) return end

    local m = math.min(marge or 0, w * 0.5, h * 0.5)
    surface.SetDrawColor(col or color_white)
    surface.SetMaterial(mat)

    local u0, u1 = U_PAN, 1 - U_PAN
    local cw, ch = w - m * 2, h - m * 2

    -- coins
    surface.DrawTexturedRectUV(x,         y,         m, m, 0,  0,  u0, u0)
    surface.DrawTexturedRectUV(x + w - m, y,         m, m, u1, 0,  1,  u0)
    surface.DrawTexturedRectUV(x,         y + h - m, m, m, 0,  u1, u0, 1)
    surface.DrawTexturedRectUV(x + w - m, y + h - m, m, m, u1, u1, 1,  1)

    -- bords
    if cw > 0 then
        surface.DrawTexturedRectUV(x + m, y,         cw, m, u0, 0,  u1, u0)
        surface.DrawTexturedRectUV(x + m, y + h - m, cw, m, u0, u1, u1, 1)
    end
    if ch > 0 then
        surface.DrawTexturedRectUV(x,         y + m, m, ch, 0,  u0, u0, u1)
        surface.DrawTexturedRectUV(x + w - m, y + m, m, ch, u1, u0, 1,  u1)
    end

    -- centre
    if not sansCentre and cw > 0 and ch > 0 then
        surface.DrawTexturedRectUV(x + m, y + m, cw, ch, u0, u0, u1, u1)
    end
end

--- Une feuille : le panneau déchiré, avec sa marge par défaut.
function PAP.Feuille(x, y, w, h, col)
    local S = ARK_UI and ARK_UI.S
    PAP.Neuf(MATS_PARESSEUX.M_PANNEAU, x, y, w, h, S and S(20) or 20, col)
end

--- Le fond tuilé. `echelle` = taille d'un carreau à l'écran, en pixels.
---
--- On ne passe PAS par `Neuf` : un fond n'a pas de bord, il se répète. Les
--- coordonnées de texture au-delà de 1 rebouclent (d'où le `noclamp`).
function PAP.Fond(x, y, w, h, echelle, col)
    if not DISPO then return end
    echelle = echelle or 420
    surface.SetDrawColor(col or color_white)
    surface.SetMaterial(MATS_PARESSEUX.M_TUILE)
    surface.DrawTexturedRectUV(x, y, w, h, 0, 0, w / echelle, h / echelle)
end

--- Le parchemin déroulé, en trois morceaux : rouleau, papier, cadre.
--- Les deux extrémités gardent leurs proportions, seul le milieu s'étire.
function PAP.Parchemin(x, y, w, h, col)
    if w <= 0 or h <= 0 then return end
    if not DISPO then Replique(x, y, w, h) return end

    local lg = math.min(h * RATIO_PAR_G, w * 0.45)
    local ld = math.min(h * RATIO_PAR_D, w * 0.45)
    local lm = math.max(0, w - lg - ld)

    surface.SetDrawColor(col or color_white)
    surface.SetMaterial(MATS_PARESSEUX.M_PARCHE)
    surface.DrawTexturedRectUV(x,           y, lg, h, 0,       0, U_PAR_G, 1)
    if lm > 0 then
        surface.DrawTexturedRectUV(x + lg,   y, lm, h, U_PAR_G, 0, U_PAR_D, 1)
    end
    surface.DrawTexturedRectUV(x + lg + lm, y, ld, h, U_PAR_D, 0, 1,       1)
end

--- La bande de papier déchiré (les trois fichiers d'origine, en 3 morceaux).
function PAP.Bande(x, y, w, h, col)
    if w <= 0 or h <= 0 then return end
    if not DISPO then Replique(x, y, w, h) return end

    local lg = math.min(h * (43 / 166), w * 0.45)
    local ld = math.min(h * (95 / 175), w * 0.45)
    local lm = math.max(0, w - lg - ld)

    surface.SetDrawColor(col or color_white)
    surface.SetMaterial(MATS_PARESSEUX.M_BANDE_G)
    surface.DrawTexturedRect(x, y, lg, h)
    if lm > 0 then
        surface.SetMaterial(MATS_PARESSEUX.M_BANDE_M)
        surface.DrawTexturedRect(x + lg, y, lm, h)
    end
    surface.SetMaterial(MATS_PARESSEUX.M_BANDE_D)
    surface.DrawTexturedRect(x + lg + lm, y, ld, h)
end

--- Le cachet de cire, en UNE passe. La texture est BLANCHE : c'est
--- `SetDrawColor` qui lui donne la couleur de l'équipe — un fichier par couleur
--- aurait été vingt et un fichiers pour la même forme.
---
--- `angle` en degrés : deux sceaux posés dans le même sens ont l'air imprimés,
--- pas apposés.
function PAP.Sceau(cx, cy, taille, col, angle)
    if not DISPO then
        surface.SetDrawColor(col or color_white)
        surface.DrawRect(cx - taille * 0.4, cy - taille * 0.4, taille * 0.8, taille * 0.8)
        return
    end
    surface.SetDrawColor(col or color_white)
    surface.SetMaterial(MATS_PARESSEUX.M_SCEAU)
    surface.DrawTexturedRectRotated(cx, cy, taille, taille, angle or 0)
end

--- Le cachet POSÉ : ombre portée, bord assombri, corps.
---
--- LE BORD SOMBRE N'EST PAS DÉCORATIF. Sur du papier crème, un brassard blanc
--- ou jaune peint en une seule passe disparaît purement et simplement — on voit
--- un trou dans la page à la place du sceau. Le liseré foncé lui rend sa forme
--- quelle que soit sa couleur.
function PAP.Cachet(cx, cy, taille, col, angle)
    angle = angle or 0
    if not DISPO then
        surface.SetDrawColor(col)
        surface.DrawRect(cx - taille * 0.4, cy - taille * 0.4, taille * 0.8, taille * 0.8)
        surface.SetDrawColor(PAP.C(PAP.ENCRE, 150))
        surface.DrawOutlinedRect(cx - taille * 0.4, cy - taille * 0.4,
            taille * 0.8, taille * 0.8, 1)
        return
    end

    surface.SetMaterial(MATS_PARESSEUX.M_SCEAU)

    -- l'ombre, décalée : le sceau repose SUR la page
    sc3.r, sc3.g, sc3.b, sc3.a = PAP.OMBRE.r, PAP.OMBRE.g, PAP.OMBRE.b, 70
    surface.SetDrawColor(sc3)
    surface.DrawTexturedRectRotated(cx + taille * 0.05, cy + taille * 0.06,
        taille, taille, angle)

    -- le bord : la même forme, un peu plus grande, en version foncée
    sc3.r, sc3.g, sc3.b, sc3.a = col.r * 0.42, col.g * 0.42, col.b * 0.42, 255
    surface.SetDrawColor(sc3)
    surface.DrawTexturedRectRotated(cx, cy, taille * 1.07, taille * 1.07, angle)

    surface.SetDrawColor(col)
    surface.DrawTexturedRectRotated(cx, cy, taille, taille, angle)
end

--- Le coin corné, posé en haut à droite d'une feuille.
function PAP.Coin(x, y, taille)
    if not DISPO then return end
    surface.SetDrawColor(color_white)
    surface.SetMaterial(MATS_PARESSEUX.M_COIN)
    surface.DrawTexturedRect(x, y, taille, taille)
end

--- La réglure d'un cahier : le filet de marge et les lignes d'écriture.
--- Rend l'ordonnée de la première ligne, pour poser le texte dessus.
function PAP.Reglure(x, y, w, h, marge, pas, premiere)
    surface.SetDrawColor(PAP.MARGE)
    surface.DrawRect(x + marge, y, 1, h)

    surface.SetDrawColor(PAP.LIGNE)
    local ly = y + (premiere or pas)
    while ly < y + h - 2 do
        surface.DrawRect(x + marge + 2, ly, w - marge - 6, 1)
        ly = ly + pas
    end
    return y + (premiere or pas)
end

