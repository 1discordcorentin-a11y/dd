-- oink.industries
-- lua source: addons/lbdh_accueil/lua/lbdh_accueil/cl_liste.lua
--[[ LBDH Accueil — liste « Premiers pas » à l'écran. CLIENT.

     Refaite le 10/11 avec les primitives de LimuleLib v3 seulement : textes en UI.TextMid avec UI.Font aux tailles
     sûres (13, 14), icônes Phosphor (UI.DrawIcon : coche, rond, losange), filet en UI.RoundRect, pastilles des
     touches et détail en paragraphe A.Riche (cl_style.lua), tailles en UI.S, couleurs d'accent lues dans UI.Colors.
     Avant : polices Windows en double, capitales espacées lettre par lettre, icônes et voile en maillage.

     Le style validé ne change pas : à gauche de l'écran (x 40, y 300 en 1080p), SANS boîte, un filet de la couleur
     d'accent, le texte posé sur le jeu avec son ombre portée. Le voile en dégradé qui passait dessous est retiré
     (il demandait un maillage et un matériau maison) : le texte tient par son ombre, comme le cadre du front.
     Le serveur coche les étapes ; seule l'étape en cours montre son détail.

     Une étape qui vient d'être cochée : sa coche apparaît (0,4 s) avec un son, à la première image où la liste se
     voit. Une étape faite pendant que le F4 ou la fenêtre de nom est ouvert s'anime donc à leur fermeture, sous
     les yeux du joueur. Toutes faites : « Tu es prêt. Bon courage, soldat. » 8 s, puis plus rien.

     Affichage en jeu : dessiné dans HUDPaint (rien avec cl_drawhud 0). Sans la lib v3 : l'étape en cours sur une
     ligne, police du jeu. ]]

local A = LBDH_Accueil

-- État d'animation, gardé au rechargement à chaud.
local L = A.ListeEtat or {}
A.ListeEtat = L
L.coches = L.coches or {}         -- id d'étape → { t = début de l'apparition (nil : liste encore cachée) }
L.ouverture = L.ouverture or {}   -- id d'étape → détail déplié 0-1
L.alpha = L.alpha or 0
-- L.fini = { t, son } : message de fin en cours

local Clamp = math.Clamp

local MESSAGE_FIN = "Tu es prêt. Bon courage, soldat."

-- Texte posé sur le jeu, pas sur une surface du thème : blancs et gris fixes (comme le cadre du front).
local BLANC = Color(255, 255, 255)
local GRIS_AFAIRE = Color(205, 205, 205)
local GRIS_FAIT = Color(165, 165, 165)
local ST_DETAIL = { taille = 13, graisse = 500, interligne = 22, col = Color(226, 226, 226), fort = BLANC,
                    attenue = Color(170, 170, 170) }

local function Doux(t) return t * t * (3 - 2 * t) end

--[[---------------------------------------------------------------------------
    Visibilité
-----------------------------------------------------------------------------]]

local function ListeActive()
    return A.Cfg().Liste ~= false and not A.Etat.masquee
end

-- Aperçu (lbdh_accueil_apercu liste n) : la liste avec n étapes faites, 20 s, pour la juger en jeu.
-- Rien n'est envoyé au serveur.
function A.ApercuListe(n)
    local masque = 0
    for i = 1, Clamp(math.floor(tonumber(n) or 1), 0, #A.ETAPES) do
        masque = masque + A.ETAPES[i].bit
    end
    L.apercu = { etapes = masque, fin = RealTime() + 20 }
end

local function Apercu()
    if L.apercu and RealTime() >= L.apercu.fin then L.apercu = nil end
    return L.apercu
end

local function Etapes()
    local ap = Apercu()
    return ap and ap.etapes or A.Etat.etapes
end

-- Première étape pas encore faite (nil si tout est fait).
local function Courante(etapes)
    for _, e in ipairs(A.ETAPES) do
        if not A.Fait(etapes, e.bit) then return e end
    end
    return nil
end

-- Ni mort, ni à terre, ni menu plein écran, ni fenêtre d'arrivée.
local function EcranLibre(ply)
    if not ply:Alive() then return false end
    if LBDH_REA and LBDH_REA.EstAuSol and LBDH_REA.EstAuSol(ply) then return false end
    if A.EcranOccupe() then return false end
    if A.AccueilOuvert and A.AccueilOuvert() then return false end
    return true
end

-- Ce que le serveur vient de cocher (les écouteurs ne renvoient rien).
hook.Add("LBDH_Accueil_Etat", "LBDH_Accueil_Liste", function(nouveau, ancien)
    if not (ancien and ancien.recu) then return end   -- 1re réception : rien à animer
    for _, e in ipairs(A.ETAPES) do
        if A.Fait(nouveau.etapes, e.bit) and not A.Fait(ancien.etapes, e.bit) then
            L.coches[e.id] = {}
        end
    end
    if nouveau.fini and not ancien.fini and nouveau.nouveau then
        L.fini = {}
    end
end)

--[[---------------------------------------------------------------------------
    Détail de l'étape en cours : « Appuie sur [F4] · Alliés ou Axe · poste Recrue ».
    Coupé une fois, gardé 2 s (la touche du joueur, la langue ou l'échelle peuvent changer).
-----------------------------------------------------------------------------]]

local details = {}

local function Detail(UI, e)
    local d = details[e.id]
    local now = RealTime()
    if d and now < d.fin then return d.bloc end
    -- traduit en entier d'abord, puis points séparateurs atténués et commandes du chat en gras
    local texte = A.GrasCommandes((string.gsub(A.T(e.detail), " · ", " ~~·~~ ")))
    d = { bloc = A.Riche(UI, texte, ST_DETAIL, UI.S(520), true), fin = now + 2 }
    details[e.id] = d
    return d.bloc
end

--[[---------------------------------------------------------------------------
    Liste
    En-tête, puis une ligne de S(26) par étape (icône, titre) ; le détail de l'étape en cours se déplie dessous ;
    pied « !guide · aide complète » ; filet d'accent à gauche sur toute la hauteur.
-----------------------------------------------------------------------------]]

-- montrer : la liste apparaît ou reste (faux pendant son fondu de sortie).
local function DessinerListe(UI, alpha, montrer)
    local S, C = UI.S, UI.Colors
    local now = RealTime()
    local fini = L.fini

    -- la liste se voit : les coches en attente apparaissent maintenant, un seul son
    if montrer and alpha >= 0.6 then
        local son = false
        for _, c in pairs(L.coches) do
            if not c.t then
                c.t = now
                son = true
            end
        end
        if son then A.Son("etape") end
        if fini and not fini.t then fini.t = now end
    end
    for id, c in pairs(L.coches) do
        if c.t and now - c.t > 0.6 then L.coches[id] = nil end
    end

    -- fin du guide : la dernière coche (0,4 s), le message 8 s, puis un fondu
    local a = alpha
    if fini and fini.t then
        local age = now - fini.t
        if age >= 0.4 and not fini.son then
            fini.son = true
            A.Son("fini")
        end
        if age >= 9.2 then
            L.fini = nil
            L.alpha = 0
            return
        end
        if age > 8.4 then a = a * (1 - (age - 8.4) / 0.8) end
    end

    local base = surface.GetAlphaMultiplier()
    surface.SetAlphaMultiplier(base * a)

    local xF, xI, xT = S(40), S(60), S(86)
    local etapes = Etapes()
    local courante = not fini and Courante(etapes) or nil
    local total = #A.ETAPES

    -- en-tête : « Premiers pas » dans la couleur d'accent, puis l'avancement
    local haut = S(300)
    local cy = haut + S(10)
    local w = A.TexteOmbre(UI, "Premiers pas", UI.Font(14, 700), xI, cy, C.Accent)
    local avance = fini and (total .. " / " .. total)
        or string.format("Étape %d / %d", courante and courante.index or total, total)
    A.TexteOmbre(UI, avance, UI.Font(13, 600), xI + w + S(12), cy, GRIS_AFAIRE)

    -- étapes
    local y = haut + S(30)
    local pas = RealFrameTime() / 0.25
    local immediat = L.alpha < 0.05   -- la liste apparaît : détail déjà en place, sans dépliage
    local pTitre = UI.Font(14, 600)
    for _, e in ipairs(A.ETAPES) do
        local fait = A.Fait(etapes, e.bit)
        local cible = (e == courante and e.detail) and 1 or 0
        local o = L.ouverture[e.id]
        o = (immediat or o == nil) and cible or math.Approach(o, cible, pas)
        L.ouverture[e.id] = o
        local od = Doux(o)

        local ly = y + S(13)
        local ix = xI + S(8)
        local colTitre
        if fait then
            -- la coche apparaît, le titre passe du blanc « en cours » au gris « fait »
            local c = L.coches[e.id]
            local p = 1
            if c then p = c.t and Clamp((now - c.t) / 0.4, 0, 1) or 0 end
            p = Doux(p)
            if p < 1 then
                surface.SetAlphaMultiplier(base * a * (1 - p))
                UI.DrawIcon("diamond", ix, ly, 14, C.Accent, "fill")
            end
            surface.SetAlphaMultiplier(base * a * p)
            UI.DrawIcon("check", ix + 1, ly + 1, 16, UI.Alpha(color_black, 190), "bold")
            UI.DrawIcon("check", ix, ly, 16, C.Ok, "bold")
            surface.SetAlphaMultiplier(base * a)
            colTitre = UI.Alpha(BLANC, 255 - 90 * p)
        else
            if od < 0.999 then
                surface.SetAlphaMultiplier(base * a * (1 - od))
                UI.DrawIcon("circle", ix + 1, ly + 1, 14, UI.Alpha(color_black, 190))
                UI.DrawIcon("circle", ix, ly, 14, GRIS_FAIT)
            end
            if od > 0.001 then
                surface.SetAlphaMultiplier(base * a * od)
                UI.DrawIcon("diamond", ix + 1, ly + 1, 14, UI.Alpha(color_black, 190), "fill")
                UI.DrawIcon("diamond", ix, ly, 14, C.Accent, "fill")
            end
            surface.SetAlphaMultiplier(base * a)
            colTitre = od > 0.5 and BLANC or GRIS_AFAIRE
        end
        A.TexteOmbre(UI, e.titre, pTitre, xT, ly, colTitre)
        y = y + S(26)

        if od > 0.004 and e.detail then
            local bloc = Detail(UI, e)
            surface.SetAlphaMultiplier(base * a * od * od)
            A.DessinerRiche(UI, bloc, xT, y, true)
            surface.SetAlphaMultiplier(base * a)
            y = y + (bloc.h + S(6)) * od
        end
    end

    -- pied (ou le message de fin à sa place)
    y = y + S(8)
    if fini then
        local fa = fini.t and Clamp((now - fini.t - 0.4) / 0.3, 0, 1) or 0
        surface.SetAlphaMultiplier(base * a * fa)
        A.TexteOmbre(UI, MESSAGE_FIN, UI.Font(14, 700), xI, y + S(10), BLANC)
        surface.SetAlphaMultiplier(base * a)
    else
        -- la commande en chasse fixe : en gras, le « ! » se lit comme un « l »
        local wc = A.TexteOmbre(UI, "!guide", UI.Font(13, 500, { mono = true }), xI, y + S(10), GRIS_AFAIRE)
        A.TexteOmbre(UI, " · aide complète", UI.Font(13, 500), xI + wc, y + S(10), GRIS_FAIT)
    end
    y = y + S(20)

    -- filet d'accent sur toute la hauteur, avec son ombre
    local fw = math.max(2, S(2))
    local d = math.max(1, S(1))
    UI.RoundRect(xF + d, haut + d, fw, y - haut, fw, UI.Alpha(color_black, 150))
    UI.RoundRect(xF, haut, fw, y - haut, fw, C.Accent)

    surface.SetAlphaMultiplier(base)
end

-- Sans LimuleLib v3 : l'étape en cours sur une ligne, police du jeu.
local function DessinerSansLib(alpha)
    local e = Courante(Etapes())
    if not e then return end
    draw.SimpleTextOutlined(A.T("Premiers pas") .. " : " .. A.T(e.titre), "Trebuchet24", 40, ScrH() * 300 / 1080,
        Color(255, 255, 255, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 255 * alpha))
end

--[[---------------------------------------------------------------------------
    Dessin (fondus d'apparition 0,25 s)
-----------------------------------------------------------------------------]]

local erreurVue = false

hook.Add("HUDPaint", "LBDH_Accueil_Liste", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or A.HudCoupe() then return end
    local apercu = Apercu() ~= nil
    -- Joueur qui ne suit pas le guide (le cas de presque tout le monde) : rien à faire à chaque image une fois
    -- les fondus terminés.
    if not (A.Guide() or L.fini ~= nil or apercu) and L.alpha <= 0.004 then return end
    local pas = RealFrameTime() / 0.25
    local libre = EcranLibre(ply)
    local active = ListeActive() or apercu

    local montrer = (A.Guide() or L.fini ~= nil or apercu) and active and libre and not A.ConseilEnCours
    L.alpha = math.Approach(L.alpha, montrer and 1 or 0, pas)
    if L.alpha <= 0.004 then return end

    local UI = A.UIv3()
    if not UI then
        DessinerSansLib(Doux(L.alpha))
        return
    end
    -- une erreur de dessin ne doit pas laisser l'écran atténué jusqu'à la fin de l'image
    local base = surface.GetAlphaMultiplier()
    local ok, err = pcall(DessinerListe, UI, Doux(L.alpha), montrer)
    if not ok then
        surface.SetAlphaMultiplier(base)
        if not erreurVue then
            erreurVue = true
            ErrorNoHalt("[LBDH Accueil] liste : " .. tostring(err) .. "\n")
        end
    end
end)

