-- oink.industries
-- lua source: addons/ark_planning/lua/ark_planning/cl_planning.lua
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


-- Le planning du village a l'ecran : a l'arrivee en jeu, et par `!planning`.
--
-- IL PASSE APRES LE JOURNAL. Le serveur l'envoie quand le personnage est
-- choisi. A l'arrivee, le journal (cl_journal.lua) lui passe la main en se
-- refermant ; sans journal, l'arrivee (cl_characters_select.lua) la lui donne
-- directement. Il prend alors la place de l'ecran noir, et l'avertissement
-- d'epilepsie passe quand on le referme. Filet : s'il ne s'ouvre pas dans les
-- secondes qui suivent, l'arrivee reprend sans lui.
--
-- 15 SECONDES DE LECTURE (P.Lecture, envoye par le serveur) : le bouton du bas du panneau compte, puis passe a
-- l'or et fait entrer dans le jeu (ou ENTREE, ESPACE, ECHAP). Le serveur ne
-- note « lu » qu'apres ce temps. `!planning` le rouvre sans attente.
--
-- Le rendu est la maquette 2 choisie par Slayn le 12/12 : le jeu flou en
-- plein ecran sous un voile bleu nuit leger et une vignette ; au centre, un
-- panneau bleu nuit PLEIN ; la semaine en grille horaire, les heures a gauche.
-- Les infos sont nettes, sur des cartes opaques : ni le jeu ni un filet ne
-- passe sous un texte. Cyan glace a plat pour informer, or pour agir. Un clic
-- sur une carte ouvre son detail a cote d'elle (re-clic, croix, ECHAP ou clic
-- ailleurs le referme). GAUCHE / DROITE : l'autre semaine. Les bureaux
-- (cl_planning_editeur.lua) gardent leur propre grille.
--
-- Les mesures sont celles de la maquette, en pixels 1080p. Une police GMod
-- se cree a la hauteur de sa CELLULE, pas a la taille CSS : chaque famille a
-- son facteur (mesures par l'accueil des nouveaux joueurs).
--
-- Rien n'est alloue par image : tout le texte est coupe a la mise en page,
-- les couleurs sont des couleurs de travail. Le panneau est detruit a la
-- fermeture ; aucun crochet de dessin permanent.

if not CLIENT then return end

local P = ARK_PLANNING
local G = P.Grille
local NET = P.NET

-- Ce qui occupe encore l'ecran juste apres la selection d'un personnage.
local ECRANS = {
    "ARK_CharacterSelectMenu", "ARK_CharacterCreator", "ARK_PersistentBG",
    "ARK_LoadingScreen", "ARK_CharSelectBlackout", "ARK_AnimatorMenu",
}

local VOILE, APPARITION, SORTIE = 0.5, 0.6, 0.4
local GARDE_CLIC = 0.5
local SECOURS_ARRIVEE = 6      -- comme le journal : jamais plus long que lui

-- ── Les couleurs de la maquette ─────────────────────────────────────────────

local GLACE         = Color(143, 208, 255)   -- #8FD0FF : l'info
local GLACE_TXT     = Color(191, 229, 255)   -- #BFE5FF
local TEXTE         = Color(232, 238, 246)
local TITRE         = Color(242, 246, 251)   -- #F2F6FB
local MUET          = Color(146, 160, 181)   -- UI.MUTED
local PASSE_TXT     = Color(185, 195, 210)   -- #B9C3D2
local SUR_GLACE     = Color(11, 22, 38)      -- #0B1626 : texte sur glace plein
local BLANC         = Color(255, 255, 255)
local NOIR          = Color(0, 0, 0)
local VOILE_COL     = Color(8, 16, 30)       -- le voile bleu nuit sur le jeu
local VIGNETTE      = Color(3, 7, 14)        -- les bords, plus sombres
local PANNEAU       = Color(14, 24, 40)      -- #0E1828 : plein, jamais translucide
local BULLE         = Color(19, 32, 52)      -- le detail d'un evenement
local CARTE         = Color(24, 37, 59)      -- #18253B
local CARTE_PASSE   = Color(19, 30, 48)      -- #131E30 : plein, plus sombre
local CARTE_ENCOURS = Color(26, 44, 70)      -- #1A2C46

local VOILE_A, VIGNETTE_A = 56, 158          -- 22 %, 62 %

local MAT_GAUCHE = Material("gui/gradient")       -- opaque a gauche
local MAT_HAUT   = Material("gui/gradient_down")  -- opaque en haut
local MAT_BAS    = Material("gui/gradient_up")    -- opaque en bas

-- ── Les polices : { famille, px de la maquette, graisse } ───────────────────

local FACTEUR = { Poppins = 1.762, ["Chakra Petch"] = 1.814 }
local POLICES = {
    Sur     = { "Poppins", 13, 700 },        -- surtitre espace, en cyan glace
    Titre   = { "Poppins", 26, 700 },
    Etendue = { "Poppins", 15, 500 },
    Fleche  = { "Poppins", 22, 600 },
    Jour    = { "Poppins", 16, 700 },
    Date    = { "Poppins", 13, 500 },
    Heure   = { "Chakra Petch", 14, 700 },   -- les heures, a gauche
    Maint   = { "Chakra Petch", 13, 700 },   -- l'heure presente
    Puce    = { "Chakra Petch", 12.5, 700 }, -- l'horaire d'une carte
    Carte   = { "Poppins", 14, 700 },         -- 14.5 a la maquette : le jeu arrondit chaque lettre au pixel
    Cat     = { "Poppins", 12, 500 },
    EnCours = { "Poppins", 11.5, 700 },
    Cmd     = { "Chakra Petch", 13, 700 },
    Pied    = { "Poppins", 13, 400 },
    Bouton  = { "Poppins", 16, 600 },
    Grand   = { "Poppins", 18, 700 },        -- titre du detail
    Corps   = { "Poppins", 13.5, 400 },
}
local GEN = 0   -- change a chaque jeu de polices : un planning ouvert se remesure
local function CreerPolices()
    GEN = GEN + 1
    local k = ScrH() / 1080
    for nom, d in pairs(POLICES) do
        surface.CreateFont("ArkPlanA_" .. nom, {
            font = d[1], size = math.max(1, math.floor(d[2] * FACTEUR[d[1]] * k + 0.5)),
            weight = d[3], antialias = true, extended = true,
        })
    end
end
CreerPolices()
hook.Add("OnScreenSizeChanged", "ARK_PlanningArrivee_Polices", CreerPolices)

local NOMS = {}
for nom in pairs(POLICES) do NOMS[nom] = "ArkPlanA_" .. nom end
local function F(nom) return NOMS[nom] end

--- Une mesure de la maquette (pixels 1080p) a l'ecran.
local function Z(v) return math.floor(v * ScrH() / 1080 + 0.5) end

local C, Mix = G.C, G.Mix

P.Donnees = P.Donnees or {}    -- [village] = le dernier planning recu
local enAttente                -- { d, lecture, relecture } recu, pas encore ouvert
local cadre                    -- le planning a l'ecran
local arrivee = false          -- il a pris la place de l'ecran noir de l'arrivee

local function EaseOut(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    local u = 1 - t
    return 1 - u * u * u
end

local function Dans(r, mx, my)
    return r and mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4]
end

-- ── L'arrivee : apres le journal, avant l'avertissement ─────────────────────

local function RendreArrivee()
    timer.Remove("ARK_Planning_SecoursArrivee")
    if not arrivee then return end
    arrivee = false
    if _G.ARK_MontrerAvertissementEpilepsie then
        _G.ARK_MontrerAvertissementEpilepsie()
    elseif _G.ARK_FadeOutCharSelectBlackout then
        _G.ARK_FadeOutCharSelectBlackout(false)
    end
end

local function EcranLibre(relecture)
    if _G.ARK_CINEMA_ACTIVE then return false end
    for i = 1, #ECRANS do
        local nom = ECRANS[i]
        -- l'ecran noir de l'arrivee, il le remplace
        if not (arrivee and nom == "ARK_CharSelectBlackout") and IsValid(_G[nom]) then return false end
    end
    if arrivee then return true end
    -- hors de l'arrivee : jamais par-dessus le journal ni un autre menu
    if _G.ARK_JournalOccupe and _G.ARK_JournalOccupe() then return false end
    if not relecture and (gui.IsGameUIVisible() or vgui.CursorVisible()) then return false end
    return true
end

local gardeJusqua = 0
local function GarderClics()
    gardeJusqua = RealTime() + GARDE_CLIC
    hook.Add("CreateMove", "ARK_Planning_GardeClic", function(cmd)
        if RealTime() > gardeJusqua then
            hook.Remove("CreateMove", "ARK_Planning_GardeClic")
            return
        end
        cmd:RemoveKey(IN_ATTACK)
        cmd:RemoveKey(IN_ATTACK2)
    end)
end

-- ── Les textes ──────────────────────────────────────────────────────────────

--- « Samedi 12 déc. »
local function Quand(semaine, e)
    local d, m = P.Date(semaine, e.jour)
    return P.JOURS[e.jour + 1] .. " " .. d .. " " .. G.MOIS_COURTS[m]
end
P.Quand = Quand

--- « 7 – 13 décembre », « 28 sept. – 4 oct. »
local function Etendue(semaine)
    local d1, m1 = P.Date(semaine, 0)
    local d2, m2 = P.Date(semaine, 6)
    if m1 == m2 then return d1 .. " – " .. d2 .. " " .. G.MOIS[m2] end
    return d1 .. " " .. G.MOIS_COURTS[m1] .. " – " .. d2 .. " " .. G.MOIS_COURTS[m2]
end

-- ── Une carte de la grille ──────────────────────────────────────────────────

--- Coupe le texte de la carte `b` (x, y, w, h deja poses) : l'horaire en
--- pastille, puis le titre (deux lignes au plus), puis la categorie si elle
--- tient. Une carte basse met l'horaire et le titre sur une seule rangee.
--- Les ecarts sont ceux que la maquette 2 rend : pastille a 10 px du haut,
--- titre 4 px dessous, categorie 3 px sous le titre.
local function MesurerCarte(b)
    local fP, fT = F("Puce"), F("Carte")
    local iw = b.w - Z(13) - Z(8)
    b.lh = Z(18)
    b.puce = G.Couper(G.Horaire(b.e), fP, math.max(Z(20), iw - Z(14)))
    b.puceW = G.Large(fP, b.puce) + Z(14)
    b.puceH = Z(20)
    b.puceX = b.x + Z(13)
    b.chipW = G.Large(F("EnCours"), "En cours") + Z(12)
    b.chipX = b.puceX + b.puceW + Z(4)
    b.catTxt = nil
    if b.h < Z(53) then
        b.puceY = b.y + math.floor((b.h - b.puceH) * 0.5)
        b.chipOk = false
        b.tx = b.puceX + b.puceW + Z(6)
        local reste = b.x + b.w - Z(8) - b.tx
        b.lignes = reste >= Z(30) and { G.Couper(b.e.titre, fT, reste) } or {}
        b.ty = b.puceY + math.floor(b.puceH * 0.5)
        return
    end
    b.chipOk = b.chipX + b.chipW <= b.x + b.w - Z(5)
    b.puceY = b.y + Z(10)
    b.tx = b.x + Z(13)
    local haut = b.puceY + b.puceH + Z(4)
    local nl = math.max(1, math.min(2, math.floor((b.y + b.h - Z(4) - haut) / b.lh)))
    b.lignes = G.Lignes(b.e.titre, fT, iw, nl)
    b.ty = haut + math.floor(b.lh * 0.5)
    local bas = haut + #b.lignes * b.lh
    local lc = Z(16)
    if bas + Z(3) + lc <= b.y + b.h - Z(3) then
        b.catTxt = G.Couper(b.cat.nom, F("Cat"), iw - Z(13))
        b.cy = bas + Z(3) + math.floor(lc * 0.5)
    end
end

--- Une carte : fond plein, bande de la categorie, horaire, titre, categorie.
--- La bande suit l'arrondi de la carte : la carte entiere a la couleur de la
--- categorie, puis le fond par-dessus, decale de la largeur de la bande.
local function DessinerCarte(R, b, f, survol, choisi)
    local UI = ARK_UI
    local r = R.carte
    local base = b.passe and CARTE_PASSE or (b.encours and CARTE_ENCOURS or CARTE)
    if survol then base = Mix(base, BLANC, 0.05) end   -- Mix et C ont chacun leur couleur de travail
    UI.Draw(r, b.x, b.y, b.w, b.h, C(base, 255 * f))
    UI.Draw(r, b.x, b.y, b.w, b.h, C(b.cat.couleur, (b.passe and 115 or 255) * f))
    UI.Draw(r, b.x + R.bande, b.y, b.w - R.bande, b.h, C(base, 255 * f), R.gauche)
    if choisi then
        UI.Out(r, b.x, b.y, b.w, b.h, C(G.OR, 255 * f), 1)
    elseif b.encours then
        UI.Out(r, b.x, b.y, b.w, b.h, C(GLACE, 166 * f), 1)
    else
        UI.Out(r, b.x, b.y, b.w, b.h, C(BLANC, (b.passe and 10 or 18) * f), 1)
    end
    -- l'horaire, en pastille ; « En cours » a cote
    local px, py, pw, ph = b.puceX, b.puceY, b.puceW, b.puceH
    if b.passe then
        UI.Draw(R.puce, px, py, pw, ph, C(BLANC, 15 * f))
        draw.SimpleText(b.puce, F("Puce"), px + pw * 0.5, py + ph * 0.5, C(MUET, 255 * f),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        UI.Draw(R.puce, px, py, pw, ph, C(GLACE, 38 * f))
        draw.SimpleText(b.puce, F("Puce"), px + pw * 0.5, py + ph * 0.5, C(GLACE_TXT, 255 * f),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    if b.encours and b.chipOk then
        UI.Draw(R.puce, b.chipX, py, b.chipW, ph, C(GLACE, 255 * f))
        draw.SimpleText("En cours", F("EnCours"), b.chipX + b.chipW * 0.5, py + ph * 0.5, C(SUR_GLACE, 255 * f),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    local lignes = b.lignes
    local txt = C(b.passe and PASSE_TXT or TITRE, 255 * f)
    for i = 1, #lignes do
        draw.SimpleText(lignes[i], F("Carte"), b.tx, b.ty + (i - 1) * b.lh, txt, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    if b.catTxt then
        UI.Draw(R.point, b.tx, b.cy - math.floor(R.point * 0.5), R.point, R.point,
            C(b.cat.couleur, (b.passe and 128 or 255) * f))
        draw.SimpleText(b.catTxt, F("Cat"), b.tx + R.point + Z(6), b.cy, C(MUET, 255 * f),
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

-- ── Le planning ─────────────────────────────────────────────────────────────

local Essayer

--- Ouvre le planning : `a` = { d (donnees du village), lecture, relecture }.
local function Ouvrir(a)
    local UI = ARK_UI
    if not UI or not G then
        RendreArrivee()
        return
    end
    if IsValid(cadre) then cadre:Remove() end

    local p = vgui.Create("EditablePanel")
    cadre = p
    _G.ARK_PlanningCadre = p
    p:SetPos(0, 0)
    p:SetSize(ScrW(), ScrH())
    p:MakePopup()
    p:SetKeyboardInputEnabled(true)
    p.D = a.d
    p.Village = a.d.village
    p.Lecture = a.relecture and 0 or (a.lecture or 15)
    p.Relecture = a.relecture and true or false
    p.Empreinte = a.d.empreinte
    p.Debut = RealTime()
    p.Libre = false
    p.Sortie = nil
    p.Seconde = -1
    p.Arrivee = arrivee
    p.Minute = -1
    p.Sem = { blocs = {}, heures = {}, tetes = {} }   -- la grille de la semaine
    p.Survol = nil         -- la carte sous la souris
    p.SurvolZone = nil     -- « avant », « apres », « bouton », « croix »
    p.BoutonSurv = 0

    -- Il remplace l'ecran noir de l'arrivee : on le retire SOUS un noir a
    -- nous, qui se leve ensuite sur le monde floute.
    p.DepuisNoir = false
    if arrivee then
        timer.Remove("ARK_Planning_SecoursArrivee")
        if IsValid(_G.ARK_CharSelectBlackout) then
            _G.ARK_CharSelectBlackout:Remove()
            _G.ARK_CharSelectBlackout = nil
            p.DepuisNoir = true
        end
    end

    -- La semaine ouverte : celle-ci, sauf si elle n'a plus rien a venir et que
    -- la suivante a quelque chose.
    local function AVenir(k)
        local locale = P.Locale()
        local sem = p.D.semaine + 7 * k
        for _, e in ipairs(p.D.semaines[k] or {}) do
            local _, fin = P.Bornes(sem, e)
            if fin > locale then return true end
        end
        return false
    end
    p.Onglet = (not AVenir(0) and AVenir(1)) and 1 or 0

    local function Fermer()
        if not IsValid(p) or not p.Libre or p.Sortie then return end
        p.Sortie = RealTime()
        if not p.Relecture and p.Empreinte then
            net.Start(NET.LU)
            net.WriteString(p.Empreinte)
            net.SendToServer()
        end
        surface.PlaySound("ui/buttonclickrelease.wav")
        -- l'avertissement d'epilepsie de l'arrivee passe sous le planning qui s'efface
        if p.Arrivee then
            p.Arrivee = false
            RendreArrivee()
        end
    end
    p.Fermer = Fermer

    -- ECHAP : referme d'abord le detail ouvert, puis le planning (une fois la
    -- lecture finie) ; jamais le menu du jeu par-dessus.
    if UI.PrendreEchap then
        UI.PrendreEchap(p, function()
            if p.Detail then p:FermerDetail() return end
            Fermer()
        end)
    end

    --- La mise en page entiere (ouverture, donnees nouvelles, semaine changee,
    --- ecran redimensionne). Toutes les mesures sont celles de la maquette.
    function p:Disposer()
        local W = math.min(Z(1520), ScrW() - Z(48))
        local H = math.min(Z(928), ScrH() - Z(48))
        local x0 = math.floor((ScrW() - W) * 0.5)
        local y0 = math.floor((ScrH() - H) * 0.5)
        local pad = Z(34)
        self.Feuille = { x0, y0, W, H }
        self.Pad = pad
        self.EW, self.EH, self.Gen = ScrW(), ScrH(), GEN
        self.R = { panneau = Z(16), carte = Z(9), bande = Z(4), puce = Z(6), point = Z(7), fleche = Z(10),
                   bouton = Z(11), cmd = Z(7), bulle = Z(12),
                   gauche = bit.bor(UI.NO_TL, UI.NO_BL) }     -- coins gauches droits (ARK_UI se charge apres)

        -- l'entete : surtitre glace, titre, etendue, fleches
        local v = P.Villages[self.Village]
        local nomVillage = v and v.titre or self.Village
        self.Sur = G.Espacer(string.upper(nomVillage) .. " · PLANNING", F("Sur"), 1.6 * ScrH() / 1080)
        self.SurXY = { x0 + pad, y0 + Z(37.75) }
        local sem = self.D.semaine + 7 * self.Onglet
        self.TitreTxt = self.Onglet == 0 and "Cette semaine" or "Semaine prochaine"
        self.TitreXY = { x0 + pad, y0 + Z(69.5) }
        self.EtendueTxt = Etendue(sem)
        self.EtendueXY = { x0 + pad + G.Large(F("Titre"), self.TitreTxt) + Z(14), y0 + Z(73.4) }
        local fl = Z(40)
        self.Apres = { x0 + W - pad - fl, y0 + Z(36), fl, fl }
        self.Avant = { x0 + W - pad - fl * 2 - Z(8), y0 + Z(36), fl, fl }

        -- le pied : filet, rappel a gauche, bouton a droite
        self.SepY = y0 + H - Z(88)
        local piedY = self.SepY + Z(18)
        local bw, bh = Z(280), Z(48)
        self.Bouton = { x0 + W - pad - bw, piedY, bw, bh }
        self.PiedCY = piedY + math.floor(bh * 0.5)
        self.CmdTxt = "!planning"
        self.CmdW = G.Large(F("Cmd"), self.CmdTxt) + Z(18)
        self.CmdH = Z(26)
        self.CmdX = x0 + pad

        -- la semaine : heures a gauche, un jour par colonne
        local g = self.Sem
        g.semaine = sem
        g.liste = self.D.semaines[self.Onglet] or {}
        g.x, g.y = x0 + Z(30), y0 + Z(112)
        g.w = W - Z(64)
        g.h = self.SepY - Z(24) - g.y
        g.colH, g.teteH = Z(62), Z(56)
        g.colW = (g.w - g.colH) / 7
        g.lignesY = g.y + g.teteH
        g.caseH = (g.h - g.teteH) / P.Cases
        g.filetX = g.x + g.colH - Z(6)
        g.filetW = g.x + g.w - g.filetX

        local fJ, fD = F("Jour"), F("Date")
        g.tetes = {}
        for j = 0, 6 do
            local cx = math.floor(g.x + g.colH + j * g.colW)
            local nom = P.JOURS[j + 1]
            if G.Large(fJ, nom) > g.colW - Z(20) then nom = P.JOURS_COURTS[j + 1] end
            local d, m = P.Date(sem, j)
            local date = d .. " " .. G.MOIS_COURTS[m]
            g.tetes[j] = { x = cx, nom = nom, date = date,
                           dateAuj = G.Couper("Aujourd'hui · " .. date, fD, g.colW - Z(20)) }
        end
        g.heures, g.filets = {}, {}
        for i = 0, P.Cases do
            local m = P.Debut + i * P.Pas
            local y = math.floor(g.lignesY + i * g.caseH)
            g.filets[#g.filets + 1] = { y = y, plein = m % 60 == 0 }
            if m % 60 == 0 then g.heures[#g.heures + 1] = { y = y, txt = P.Heure(m) } end
        end

        -- les cartes
        g.blocs = {}
        local fin = P.Debut + P.Cases * P.Pas
        for _, e in ipairs(g.liste) do
            local ef = e.minute + e.cases * P.Pas
            if ef > P.Debut and e.minute < fin then
                local d0 = math.max(e.minute, P.Debut)
                local nb = (math.min(ef, fin) - d0) / P.Pas
                local b = { e = e, cat = P.Categories[e.cat] or P.Categories[1] }
                b.x = math.floor(g.x + g.colH + e.jour * g.colW + Z(5))
                b.y = math.floor(g.lignesY + (d0 - P.Debut) / P.Pas * g.caseH + Z(2))
                b.w = math.floor(g.colW - Z(10))
                b.h = math.floor(nb * g.caseH - Z(4))
                MesurerCarte(b)
                g.blocs[#g.blocs + 1] = b
            end
        end
        self.Vide = (#g.liste == 0) and (self.Onglet == 0 and "Rien d'inscrit cette semaine."
            or "Rien d'inscrit la semaine prochaine.") or nil

        self.Detail = nil
        self.Choisi = nil
        self.Minute = -1
    end

    --- L'instant present : aujourd'hui, l'heure presente, ce qui est passe ou
    --- en cours. A chaque minute qui change.
    function p:Temps(locale)
        local g = self.Sem
        local sem, jour, minute = P.Instant(locale)
        g.auj = (sem == g.semaine) and jour or nil
        g.nowY = nil
        if g.auj and minute >= P.Debut and minute < P.Debut + P.Cases * P.Pas then
            g.nowY = math.floor(g.lignesY + (minute - P.Debut) / P.Pas * g.caseH)
            g.nowTxt = P.Heure(minute)
            g.nowW = G.Large(F("Maint"), g.nowTxt) + Z(12)
        end
        -- l'heure que la pastille de l'heure presente recouvrirait se tait
        for _, hr in ipairs(g.heures) do
            hr.cache = g.nowY ~= nil and math.abs(hr.y - g.nowY) < Z(18)
        end
        for _, b in ipairs(g.blocs) do
            local d, f = P.Bornes(g.semaine, b.e)
            b.passe = f <= locale
            b.encours = d <= locale and locale < f
        end
    end

    --- Le detail d'un evenement : une bulle pleine a cote de sa carte.
    function p:OuvrirDetail(b, muet)
        local e = b.e
        local F0 = self.Feuille
        local bw = Z(340)
        local ip = Z(18)
        local iw = bw - ip * 2
        local fG, fC, fT, fP = F("Grand"), F("Corps"), F("Cat"), F("Puce")
        local sem = self.Sem.semaine
        local d, f = P.Bornes(sem, e)
        local locale = P.Locale()
        local dt = { e = e, cat = b.cat }
        dt.catTxt = G.Couper(b.cat.nom, fT, iw - Z(50))
        dt.hG, dt.hC, dt.hT = Z(25), Z(20), Z(18)
        dt.titre = G.Lignes(e.titre, fG, iw, 3)
        local puces = {}
        local function Puce(txt, glace)
            puces[#puces + 1] = { txt = txt, w = G.Large(glace and F("EnCours") or fP, txt) + Z(14), glace = glace }
        end
        Puce(Quand(sem, e))
        Puce(G.Horaire(e))
        if d <= locale and locale < f then Puce("En cours", true)
        elseif f <= locale then Puce("Terminé") end
        -- la hauteur, puis la place : a droite de la carte, sinon a gauche
        local yT = ip + Z(26)
        local yP = yT + #dt.titre * dt.hG + Z(10)
        local ph = Z(22)
        local px = 0
        for _, pc in ipairs(puces) do
            if px > 0 and px + pc.w > iw then px, yP = 0, yP + ph + Z(6) end
            pc.dx, pc.dy = px, yP
            px = px + pc.w + Z(6)
        end
        local yD = yP + ph + Z(12)
        dt.desc = (e.desc ~= "" and G.Lignes(e.desc, fC, iw, 8)) or {}
        dt.auteur = e.auteur ~= "" and G.Couper("Inscrit par " .. e.auteur, fT, iw) or nil
        local bas = (#dt.desc > 0) and (yD + #dt.desc * dt.hC) or (yP + ph)
        local yA = bas + Z(10)
        if dt.auteur then bas = yA + dt.hT end
        local bh = bas + ip
        local bx = b.x + b.w + Z(8)
        if bx + bw > F0[1] + F0[3] - self.Pad then bx = b.x - Z(8) - bw end
        local by = math.Clamp(b.y, self.Sem.y, self.SepY - Z(8) - bh)
        dt.r = { bx, by, bw, bh }
        dt.ip = ip
        dt.titreY = by + yT
        for _, pc in ipairs(puces) do pc.x, pc.y = bx + ip + pc.dx, by + pc.dy end
        dt.puces, dt.ph = puces, ph
        dt.descY = by + yD
        dt.auteurY = by + yA
        dt.croix = { bx + bw - Z(12) - Z(28), by + Z(12), Z(28), Z(28) }
        self.Detail = dt
        self.Choisi = e.id
        if not muet then surface.PlaySound("ui/buttonrollover.wav") end
    end

    --- La page se refait a la nouvelle taille ; le detail ouvert reste ouvert.
    function p:Refaire()
        local id = self.Choisi
        p:Disposer()
        if not id then return end
        for _, b in ipairs(self.Sem.blocs) do
            if b.e.id == id then p:OuvrirDetail(b, true) return end
        end
    end

    function p:FermerDetail()
        self.Detail = nil
        self.Choisi = nil
    end

    function p:Semaine(k)
        if k == self.Onglet or k < 0 or k > 1 then return end
        self.Onglet = k
        p:Disposer()
        surface.PlaySound("ui/buttonrollover.wav")
    end

    --- Donnees nouvelles du serveur (un bureau a ecrit) : la page se refait.
    function p:Maj(d)
        self.D = d
        p:Disposer()
    end

    function p:OnMousePressed(mc)
        if mc ~= MOUSE_LEFT or self.Sortie then return end
        local mx, my = self:CursorPos()
        if Dans(self.Bouton, mx, my) then
            if self.Libre then Fermer() else surface.PlaySound("common/wpn_denyselect.wav") end
            return
        end
        if Dans(self.Avant, mx, my) then p:Semaine(0) return end
        if Dans(self.Apres, mx, my) then p:Semaine(1) return end
        local dt = self.Detail
        if dt and Dans(dt.croix, mx, my) then p:FermerDetail() return end
        -- un clic dans le detail le laisse ouvert
        if dt and Dans(dt.r, mx, my) then return end
        local b = G.BlocSous(self.Sem, mx, my)
        if b then
            if dt and dt.e.id == b.e.id then p:FermerDetail() else p:OuvrirDetail(b) end
            return
        end
        p:FermerDetail()
    end

    function p:OnKeyCodePressed(k)
        if k == KEY_ENTER or k == KEY_PAD_ENTER or k == KEY_SPACE then Fermer()
        elseif k == KEY_LEFT then p:Semaine(0)
        elseif k == KEY_RIGHT then p:Semaine(1) end
    end

    function p:OnRemove()
        if cadre == self then cadre = nil end
        if _G.ARK_PlanningCadre == self then _G.ARK_PlanningCadre = nil end
        GarderClics()
        if self.Arrivee then
            self.Arrivee = false
            RendreArrivee()
        end
    end

    function p:Think()
        local now = RealTime()
        if self.Sortie then
            if now - self.Sortie >= SORTIE then self:Remove() end
            return
        end
        -- l'ecran a change de taille, ou les polices ont ete refaites : la page
        -- se refait, puis une seconde fois un instant apres (juste apres un
        -- changement de mode, le jeu mesure les textes a zero)
        if ScrW() ~= self.EW or ScrH() ~= self.EH or self.Gen ~= GEN then
            self:SetSize(ScrW(), ScrH())
            p:Refaire()
            self.Remesure = now + 0.5
        elseif self.Remesure and now >= self.Remesure then
            self.Remesure = nil
            p:Refaire()
        end
        -- la minute change : aujourd'hui, l'heure presente, les etats
        local locale = P.Locale()
        local minute = math.floor(locale / 60)
        if minute ~= self.Minute then
            self.Minute = minute
            p:Temps(locale)
        end
        -- survol
        local mx, my = self:CursorPos()
        local dt = self.Detail
        local b = not (dt and Dans(dt.r, mx, my)) and G.BlocSous(self.Sem, mx, my) or nil
        local zone
        if Dans(self.Bouton, mx, my) then zone = "bouton"
        elseif Dans(self.Avant, mx, my) and self.Onglet ~= 0 then zone = "avant"
        elseif Dans(self.Apres, mx, my) and self.Onglet ~= 1 then zone = "apres"
        elseif dt and Dans(dt.croix, mx, my) then zone = "croix" end
        self.Survol = b
        self.SurvolZone = zone
        local main = b ~= nil or (zone ~= nil and (zone ~= "bouton" or self.Libre))
        if main ~= self.Main then
            self.Main = main
            self:SetCursor(main and "hand" or "arrow")
        end
        self.BoutonSurv = UI.Approach and UI.Approach(self.BoutonSurv, zone == "bouton" and self.Libre and 1 or 0,
            FrameTime(), 14) or 0
        -- le temps de lecture
        local reste = math.max(0, self.Lecture - (now - self.Debut))
        local s = math.ceil(reste)
        if s ~= self.Seconde then
            self.Seconde = s
            if s <= 0 then
                self.Libre = true
                self.BoutonTxt = self.Arrivee and "Entrer dans le jeu" or "Fermer"
            else
                self.BoutonTxt = "Lecture · " .. s .. " s"
            end
        end
    end

    function p:Paint(w, h)
        local now = RealTime()
        local t = now - self.Debut
        local reste = self.Sortie and EaseOut(1 - (now - self.Sortie) / SORTIE) or 1
        local entree = self.DepuisNoir and 1 or EaseOut(t / VOILE)
        local fond = entree * reste

        -- 1. Le jeu flou en plein ecran, un voile bleu nuit leger, et la
        -- vignette : les bords plus sombres.
        if fond > 0.02 then
            UI.Blur(0, 0, w, h)
            UI.Blur(0, 0, w, h)
        end
        surface.SetDrawColor(C(VOILE_COL, VOILE_A * fond))
        surface.DrawRect(0, 0, w, h)
        local vw, vh = math.floor(w * 0.3), math.floor(h * 0.32)
        surface.SetDrawColor(C(VIGNETTE, VIGNETTE_A * fond))
        surface.SetMaterial(MAT_GAUCHE)
        surface.DrawTexturedRect(0, 0, vw, h)
        surface.DrawTexturedRectUV(w - vw, 0, vw, h, 1, 0, 0, 1)
        surface.SetMaterial(MAT_HAUT)
        surface.DrawTexturedRect(0, 0, w, vh)
        surface.SetMaterial(MAT_BAS)
        surface.DrawTexturedRect(0, h - vh, w, vh)
        if self.DepuisNoir and t < VOILE then
            surface.SetDrawColor(0, 0, 0, 255 * (1 - EaseOut(t / VOILE)))
            surface.DrawRect(0, 0, w, h)
        end

        -- 2. Le panneau plein, son ombre et un filet glace d'un pixel.
        local f = EaseOut((t - 0.1) / APPARITION) * reste
        if f <= 0 then return end
        local F0 = self.Feuille
        local x0, y0, W, H = F0[1], F0[2], F0[3], F0[4]
        local R = self.R
        UI.Shadow(R.panneau, x0, y0, W, H, C(NOIR, 150 * f), Z(30), Z(40))
        UI.Draw(R.panneau, x0, y0, W, H, C(PANNEAU, 255 * f))
        UI.Out(R.panneau, x0, y0, W, H, C(GLACE, 41 * f), 1)

        -- l'entete
        G.DessinerEspace(self.Sur, self.SurXY[1], self.SurXY[2], C(GLACE, 255 * f), TEXT_ALIGN_CENTER)
        draw.SimpleText(self.TitreTxt, F("Titre"), self.TitreXY[1], self.TitreXY[2], C(TITRE, 255 * f),
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(self.EtendueTxt, F("Etendue"), self.EtendueXY[1], self.EtendueXY[2], C(MUET, 255 * f),
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        p:Fleche(self.Avant, "‹", self.Onglet ~= 0, self.SurvolZone == "avant", f)
        p:Fleche(self.Apres, "›", self.Onglet ~= 1, self.SurvolZone == "apres", f)

        -- la semaine
        p:DessinerSemaine(f)

        -- le pied
        surface.SetDrawColor(C(BLANC, 20 * f))
        surface.DrawRect(x0 + self.Pad, self.SepY, W - self.Pad * 2, 1)
        local cy = self.PiedCY
        local cx, cw, ch = self.CmdX, self.CmdW, self.CmdH
        UI.Draw(R.cmd, cx, cy - math.floor(ch * 0.5), cw, ch, C(GLACE, 26 * f))
        UI.Out(R.cmd, cx, cy - math.floor(ch * 0.5), cw, ch, C(GLACE, 89 * f), 1)
        draw.SimpleText(self.CmdTxt, F("Cmd"), cx + cw * 0.5, cy, C(GLACE_TXT, 255 * f),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("pour le revoir", F("Pied"), cx + cw + Z(10), cy, C(MUET, 255 * f),
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        p:DessinerBouton(f, t)

        -- le detail, par-dessus tout
        if self.Detail then p:DessinerDetail(f) end
    end

    function p:Fleche(r, txt, actif, survol, f)
        local R = self.R
        local k = actif and 1 or 0.35
        UI.Draw(R.fleche, r[1], r[2], r[3], r[4], C(GLACE, (survol and 46 or 20) * k * f))
        UI.Out(R.fleche, r[1], r[2], r[3], r[4], C(GLACE, 56 * k * f), 1)
        draw.SimpleText(txt, F("Fleche"), r[1] + r[3] * 0.5, r[2] + r[4] * 0.5 - Z(1), C(GLACE_TXT, 255 * k * f),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    --- La grille : aujourd'hui, filets, jours, heures, l'heure presente, puis
    --- les cartes par-dessus (le filet de l'heure passe dessous).
    function p:DessinerSemaine(f)
        local g = self.Sem
        local R = self.R
        local fin = g.lignesY + P.Cases * g.caseH
        local colW = g.colW

        -- aujourd'hui : une teinte glacee a plat
        local auj = g.auj
        if auj then
            local t = g.tetes[auj]
            UI.Draw(Z(10), t.x + Z(2), g.y - Z(6), colW - Z(4), fin - g.y + Z(10), C(GLACE, 14 * f))
        end
        -- les filets : heures pleines, demi-heures, jours
        local filets = g.filets
        for i = 1, #filets do
            local fl = filets[i]
            surface.SetDrawColor(C(BLANC, (fl.plein and 23 or 9) * f))
            surface.DrawRect(g.filetX, fl.y, g.filetW, 1)
        end
        surface.SetDrawColor(C(BLANC, 15 * f))
        for j = 1, 6 do
            surface.DrawRect(g.tetes[j].x, g.lignesY, 1, fin - g.lignesY)
        end
        -- les jours
        local fJ, fD = F("Jour"), F("Date")
        for j = 0, 6 do
            local t = g.tetes[j]
            local a = (j == auj)
            draw.SimpleText(t.nom, fJ, t.x + Z(10), g.y + Z(16), C(a and GLACE or TEXTE, 255 * f),
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(a and t.dateAuj or t.date, fD, t.x + Z(10), g.y + Z(36.75), C(a and GLACE_TXT or MUET, 255 * f),
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        if auj then
            local t = g.tetes[auj]
            UI.Draw(0, t.x + Z(10), g.y + g.teteH - Z(6), colW - Z(20), Z(2), C(GLACE, 255 * f))
        end
        -- les heures, a gauche, sur leur filet
        local heures = g.heures
        for k = 1, #heures do
            local hr = heures[k]
            if not hr.cache then
                draw.SimpleText(hr.txt, F("Heure"), g.x, hr.y, C(MUET, 255 * f), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        -- l'heure presente, sous les cartes
        local ny = g.nowY
        if ny then
            local t = g.tetes[auj]
            surface.SetDrawColor(C(GLACE, 89 * f))
            surface.DrawRect(g.filetX, ny, t.x - g.filetX, 1)
            UI.Draw(0, t.x, ny - 1, math.ceil(colW), Z(2), C(GLACE, 255 * f))
            local ph = Z(20)
            UI.Draw(R.puce, g.x, ny - math.floor(ph * 0.5), g.nowW, ph, C(GLACE, 255 * f))
            draw.SimpleText(g.nowTxt, F("Maint"), g.x + g.nowW * 0.5, ny, C(SUR_GLACE, 255 * f),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        -- les cartes
        local blocs = g.blocs
        for i = 1, #blocs do
            local b = blocs[i]
            DessinerCarte(R, b, f, self.Survol == b, self.Choisi ~= nil and self.Choisi == b.e.id)
        end
        if #blocs == 0 and self.Vide then
            draw.SimpleText(self.Vide, F("Corps"), g.x + g.colH + colW * 3.5, (g.lignesY + fin) * 0.5,
                C(MUET, 255 * f), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    --- Le bouton du pied : il compte la lecture, puis passe a l'or.
    function p:DessinerBouton(f, t)
        local r = self.Bouton
        local x, y, bw, bh = r[1], r[2], r[3], r[4]
        local rad = self.R.bouton
        if self.Libre then
            UI.Draw(rad, x, y, bw, bh, C(Mix(G.OR, BLANC, self.BoutonSurv * 0.14), 255 * f))
            draw.SimpleText(self.BoutonTxt or "", F("Bouton"), x + bw * 0.5, y + bh * 0.5, C(G.SUR_OR, 255 * f),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            local avance = math.Clamp(t / math.max(self.Lecture, 0.01), 0, 1)
            UI.Draw(rad, x, y, bw, bh, C(GLACE, 20 * f))
            if avance > 0 then
                UI.Draw(rad, x, y, math.max(rad * 2, bw * avance), bh, C(GLACE, 43 * f))
            end
            UI.Out(rad, x, y, bw, bh, C(GLACE, 97 * f), 1)
            draw.SimpleText(self.BoutonTxt or "", F("Bouton"), x + bw * 0.5, y + bh * 0.5, C(GLACE_TXT, 255 * f),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    function p:DessinerDetail(f)
        local dt = self.Detail
        local R = self.R
        local r = dt.r
        local bx, by, bw, bh = r[1], r[2], r[3], r[4]
        local ip = dt.ip
        local tx = bx + ip
        UI.Shadow(R.bulle, bx, by, bw, bh, C(NOIR, 170 * f), Z(20), Z(30))
        UI.Draw(R.bulle, bx, by, bw, bh, C(BULLE, 255 * f))
        UI.Out(R.bulle, bx, by, bw, bh, C(GLACE, 56 * f), 1)
        -- la categorie : sa pastille et son nom
        local cy = by + ip + math.floor(dt.hT * 0.5)
        UI.Draw(R.point, tx, cy - math.floor(R.point * 0.5), R.point, R.point, C(dt.cat.couleur, 255 * f))
        draw.SimpleText(dt.catTxt, F("Cat"), tx + R.point + Z(6), cy, C(MUET, 255 * f), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        -- la croix
        local cr = dt.croix
        UI.Draw(Z(8), cr[1], cr[2], cr[3], cr[4], C(GLACE, (self.SurvolZone == "croix" and 40 or 16) * f))
        draw.SimpleText("×", F("Grand"), cr[1] + cr[3] * 0.5, cr[2] + cr[4] * 0.5 - Z(1), C(GLACE_TXT, 255 * f),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        -- le titre
        for i = 1, #dt.titre do
            draw.SimpleText(dt.titre[i], F("Grand"), tx, dt.titreY + (i - 1) * dt.hG + math.floor(dt.hG * 0.5),
                C(TITRE, 255 * f), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        -- les pastilles
        local ph = dt.ph
        local puces = dt.puces
        for i = 1, #puces do
            local pc = puces[i]
            if pc.glace then
                UI.Draw(R.puce, pc.x, pc.y, pc.w, ph, C(GLACE, 255 * f))
                draw.SimpleText(pc.txt, F("EnCours"), pc.x + pc.w * 0.5, pc.y + ph * 0.5, C(SUR_GLACE, 255 * f),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                UI.Draw(R.puce, pc.x, pc.y, pc.w, ph, C(GLACE, 38 * f))
                draw.SimpleText(pc.txt, F("Puce"), pc.x + pc.w * 0.5, pc.y + ph * 0.5, C(GLACE_TXT, 255 * f),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        -- la description
        for i = 1, #dt.desc do
            draw.SimpleText(dt.desc[i], F("Corps"), tx, dt.descY + (i - 1) * dt.hC + math.floor(dt.hC * 0.5),
                C(TEXTE, 255 * f), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        if dt.auteur then
            draw.SimpleText(dt.auteur, F("Cat"), tx, dt.auteurY + math.floor(dt.hT * 0.5), C(MUET, 255 * f),
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    p:Disposer()
end


Essayer = function()
    if not enAttente then timer.Remove("ARK_Planning_Attente") return end
    -- un planning d'arrivee que personne n'a pu montrer en 10 min est oublie
    if enAttente.limite and not arrivee and RealTime() > enAttente.limite then
        enAttente = nil
        timer.Remove("ARK_Planning_Attente")
        return
    end
    if not EcranLibre(enAttente.relecture) then return end
    local a = enAttente
    enAttente = nil
    timer.Remove("ARK_Planning_Attente")
    Ouvrir(a)
end

-- ── Le reseau ───────────────────────────────────────────────────────────────

local function LireSemaine()
    local l = {}
    for i = 1, net.ReadUInt(7) do
        l[i] = {
            id = net.ReadUInt(32), jour = net.ReadUInt(3), minute = net.ReadUInt(11),
            cases = net.ReadUInt(5), cat = net.ReadUInt(4),
            titre = net.ReadString(), desc = net.ReadString(), auteur = net.ReadString(),
        }
    end
    return l
end

net.Receive(NET.DONNEES, function()
    local mode = net.ReadUInt(2)
    local village = net.ReadString()
    if village == "" then
        -- rien a montrer pour ce personnage : ce qui attendait est oublie
        if enAttente and not enAttente.relecture then enAttente = nil end
        return
    end
    local d = { village = village, semaine = net.ReadUInt(20), lecture = net.ReadUInt(8),
                masque = net.ReadUInt(8), empreinte = net.ReadString(), semaines = {} }
    d.semaines[0] = LireSemaine()
    d.semaines[1] = LireSemaine()
    P.Donnees[village] = d

    if mode == P.MODE_ARRIVEE then
        enAttente = { d = d, lecture = d.lecture, limite = RealTime() + 600 }
        timer.Create("ARK_Planning_Attente", 0.1, 0, Essayer)
    elseif mode == P.MODE_RELIRE then
        if not IsValid(cadre) then
            enAttente = { d = d, relecture = true }
            timer.Create("ARK_Planning_Attente", 0.1, 0, Essayer)
            Essayer()
        end
    elseif mode == P.MODE_EDITEUR then
        if P.EditeurRecu then P.EditeurRecu(d) end
        return
    end

    -- un planning ouvert du meme village se met a jour
    if IsValid(cadre) and cadre.Village == village and not cadre.Sortie and mode == P.MODE_MAJ then
        cadre:Maj(d)
    end
    if mode == P.MODE_MAJ and P.EditeurMaj then P.EditeurMaj(d) end
end)

--- L'ARRIVEE EN JEU DEMANDE : « un planning attend-il ? ». Oui : il prend la
--- place de l'ecran noir et l'avertissement d'epilepsie attendra sa fermeture.
--- Filet : s'il ne s'est pas ouvert dans les secondes qui suivent, l'arrivee
--- reprend sans lui.
function _G.ARK_PlanningPrendLaMain()
    if not enAttente or enAttente.relecture or IsValid(cadre) then return false end
    arrivee = true
    timer.Create("ARK_Planning_SecoursArrivee", SECOURS_ARRIVEE, 1, function()
        if arrivee and not IsValid(cadre) then RendreArrivee() end
    end)
    timer.Simple(0, Essayer)
    return true
end

--- Le planning occupe-t-il l'arrivee (ouvert, ou l'arrivee l'attend) ?
function _G.ARK_PlanningOccupe()
    return IsValid(cadre) or arrivee
end

