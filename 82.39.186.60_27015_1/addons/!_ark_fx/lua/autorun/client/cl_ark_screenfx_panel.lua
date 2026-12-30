-- oink.industries
-- lua source: addons/!_ark_fx/lua/autorun/client/cl_ark_screenfx_panel.lua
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

--
-- LES EFFETS D'ECRAN — L'ATELIER.
--
-- On ne regle pas un effet d'ecran en lisant des nombres : il faut le VOIR.
-- Cet atelier liste le catalogue, joue n'importe quelle entree d'un clic, et
-- montre en direct ce que la composition produit reellement — parce qu'un effet
-- seul et le meme effet par-dessus deux autres ne donnent pas la meme image.
--
-- DEUX CONTRAINTES DE FORME, et elles ne sont pas cosmetiques :
--
--   1. PAS DE VOILE PLEIN ECRAN. Nos fenetres en posent un par defaut, a 190
--      d'opacite. Ici il masquerait exactement ce qu'on est venu regarder. On
--      le coupe (dim = false), et c'est le seul endroit du serveur ou c'est
--      justifie.
--   2. LA FENETRE SE RANGE SUR LE COTE. Elle ne peut pas etre centree : le
--      centre de l'ecran est le sujet. Elle se colle a droite, etroite.
--
-- ARK_UI n'existe PAS au chargement de ce fichier — cet addon se charge en
-- premier, l'interface en avant-dernier. On ne le lit donc qu'a l'ouverture,
-- ou tout est charge depuis longtemps.

if not CLIENT then return end

ARK_FX = ARK_FX or {}

local PANEL

-- Quelles couches un preset met en jeu. Sert aux pastilles de la liste : d'un
-- coup d'oeil, on sait si un effet teinte, secoue, ou floute.
local function Couches(p)
    local c = {}
    if p.couleur  then c[#c + 1] = "TEINTE"   end
    if p.voile    then c[#c + 1] = "VOILE"    end
    if p.flou     then c[#c + 1] = "FLOU"     end
    if p.trainee  then c[#c + 1] = "TRAINEE"  end
    if p.halo     then c[#c + 1] = "HALO"     end
    if p.traits    then c[#c + 1] = "TRAITS"    end
    if p.surcouche then c[#c + 1] = "SURCOUCHE" end
    if p.secousse then c[#c + 1] = "SECOUSSE" end
    if p.recul    then c[#c + 1] = "CHAMP"    end
    return c
end

local NOM_COURBE = { [1] = "lineaire", [2] = "doux", [3] = "coup" }

-- Une valeur de la lecture en direct. AU NIVEAU DU FICHIER, pas dans le Paint :
-- une fonction declaree dans un chemin de rendu est une fermeture allouee a
-- chaque image (OPTIMISATION.md §2). Ecrite en gris quand elle est au neutre,
-- en clair des qu'elle bouge — l'oeil trouve tout de suite ce qui travaille.
local function Valeur(UI, S, i, nom, v, ref)
    local col = math.abs(v - ref) > 0.001 and UI.TEXT or UI.DIM
    local x = S(UI.SP.md) + (i % 4) * S(96)
    local y = S(34) + math.floor(i / 4) * S(28)
    draw.SimpleText(nom, UI.F("Tiny"), x, y, UI.C(UI.DIM, 255))
    draw.SimpleText(string.format("%.2f", v), UI.F("Tiny"), x + S(52), y, UI.C(col, 255))
end

-- Un curseur compact. ARK_UI n'en fournit pas, et une saisie au clavier ne
-- convient pas ici : on veut balayer la valeur en regardant l'ecran, pas taper
-- un nombre et valider.
local function Curseur(parent, UI, valeur, onChange)
    local S = UI.S
    local c = vgui.Create("DPanel", parent)
    c:SetTall(S(34))
    c:Dock(TOP)
    c:DockMargin(0, 0, 0, S(UI.SP.sm))
    c.Valeur = valeur
    c.Glisse = false

    local function Poser(self, x)
        local v = math.Clamp(x / math.max(1, self:GetWide()), 0, 1)
        self.Valeur = v
        if onChange then onChange(v) end
    end

    c.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        self.Glisse = true
        self:MouseCapture(true)
        Poser(self, self:CursorPos())
    end
    c.OnMouseReleased = function(self)
        self.Glisse = false
        self:MouseCapture(false)
    end
    c.Think = function(self)
        if self.Glisse then Poser(self, self:CursorPos()) end
    end

    c.Paint = function(self, w, h)
        local accent = parent.Accent or UI.ACCENT
        local rail = S(6)
        local y = h * 0.5 - rail * 0.5
        UI.Draw(S(UI.R.pill), 0, y, w, rail, UI.C(UI.INPUT, 255))
        UI.Draw(S(UI.R.pill), 0, y, w * self.Valeur, rail, UI.C(accent, 220))

        local px = math.Clamp(w * self.Valeur, S(8), w - S(8))
        UI.Draw(S(UI.R.pill), px - S(8), h * 0.5 - S(8), S(16), S(16), UI.C(accent, 255))

        draw.SimpleText(string.format("%.2f", self.Valeur), UI.F("Tiny"),
            w, y - S(4), UI.C(UI.MUTED, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end

    return c
end

function ARK_FX.OuvrirAtelier()
    local UI = ARK_UI
    if not UI then
        MsgC(Color(255, 120, 120), "[ARK_FX] l'interface n'est pas chargee.\n")
        return
    end

    if IsValid(PANEL) then PANEL:Remove() end

    local S = UI.S

    local f = UI.Frame{
        title  = "EFFETS D'ECRAN",
        sub    = "catalogue et reglage en direct",
        w      = 430,
        h      = 780,
        accent = UI.VIOLET,
        dim    = false,           -- <- on regarde l'ecran, pas la fenetre
    }
    PANEL = f

    -- Rangee a droite : le centre appartient a l'effet.
    f:SetPos(ScrW() - f:GetWide() - S(40), (ScrH() - f:GetTall()) * 0.5)

    local body = f.Body

    -- ── LES REGLAGES, EN BAS ───────────────────────────────────────────────
    -- Docke en premier pour que le reste occupe ce qui reste. On ne lit jamais
    -- la largeur d'un panel docke au moment ou on le remplit.

    local force, duree, boucle = 1, nil, false

    local pied = vgui.Create("DPanel", body)
    pied:SetTall(S(150))
    pied:Dock(BOTTOM)
    pied:DockMargin(0, S(UI.SP.md), 0, 0)
    pied.Accent = UI.VIOLET
    pied.Paint = function(self, w, h)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.C(UI.SURFACE_2, 255))
        draw.SimpleText("INTENSITE", UI.F("Tiny"), S(UI.SP.md), S(UI.SP.sm),
            UI.C(UI.MUTED, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local zone = vgui.Create("DPanel", pied)
    zone:Dock(FILL)
    zone:DockMargin(S(UI.SP.md), S(UI.SP.lg), S(UI.SP.md), S(UI.SP.md))
    zone.Paint = nil
    zone.Accent = UI.VIOLET

    Curseur(zone, UI, 1, function(v) force = v end)

    local ligne = vgui.Create("DPanel", zone)
    ligne:SetTall(S(44))
    ligne:Dock(TOP)
    ligne.Paint = nil
    ligne.Accent = UI.VIOLET

    local bBoucle
    bBoucle = UI.Button(ligne, "BOUCLE : NON", {
        style = "ghost",
        onClick = function()
            boucle = not boucle
            bBoucle.Label = boucle and "BOUCLE : OUI" or "BOUCLE : NON"
        end,
    })
    bBoucle:Dock(LEFT)
    bBoucle:SetWide(S(170))

    local bStop = UI.Button(ligne, "TOUT COUPER", {
        style = "danger",
        onClick = function() ARK_FX.ToutCouper() end,
    })
    bStop:Dock(FILL)
    bStop:DockMargin(S(UI.SP.sm), 0, 0, 0)

    -- ── LA LECTURE EN DIRECT, EN HAUT ──────────────────────────────────────
    --
    -- Ce que la frame dessine vraiment, apres melange. C'est la seule facon de
    -- comprendre pourquoi deux effets empiles ne font pas la somme des deux.

    local lecture = UI.Card(body, { h = 128, accent = UI.VIOLET })
    lecture:Dock(TOP)
    lecture:DockMargin(0, 0, 0, S(UI.SP.md))

    lecture.PaintInner = function(self, w, h)
        local br, ct, sa, flou, trainee, halo, traits, voile, sec, champ, n = ARK_FX.Etat()

        draw.SimpleText(n > 0 and (n .. " effet" .. (n > 1 and "s" or "") .. " en cours") or "au repos",
            UI.F("Small"), S(UI.SP.md), S(UI.SP.sm),
            UI.C(n > 0 and UI.VIOLET or UI.DIM, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        Valeur(UI, S, 0, "lum",    br,      0)
        Valeur(UI, S, 1, "contr",  ct,      1)
        Valeur(UI, S, 2, "satur",  sa,      1)
        Valeur(UI, S, 3, "voile",  voile,   0)
        Valeur(UI, S, 4, "flou",   flou,    0)
        Valeur(UI, S, 5, "halo",   halo,    0)
        Valeur(UI, S, 6, "traits", traits,  0)
        Valeur(UI, S, 7, "secou",  sec,     0)
        Valeur(UI, S, 8, "train",  trainee, 0)
        Valeur(UI, S, 9, "champ",  champ,   0)
    end

    -- ── LE CATALOGUE ───────────────────────────────────────────────────────

    local scroll = UI.Scroll(body)
    scroll:Dock(FILL)

    -- Le dernier effet joue, pour la boucle. Retenu au clic, la ou on le sait.
    local dernier

    for i = 1, #ARK_FX.ParNumero do
        local nom = ARK_FX.ParNumero[i]
        local p   = ARK_FX.Presets[nom]
        local couches = Couches(p)
        local duree0  = ARK_FX.Duree(nom)

        local r = UI.Row(scroll, { h = 74, clickable = true, accent = UI.VIOLET })
        r.Accent = UI.VIOLET

        r.PaintInner = function(self, w, h)
            local poids = ARK_FX.PoidsDe(nom)

            -- La jauge de poids court sous la ligne : on voit la montee, le
            -- plateau et la descente passer, en vrai.
            if poids > 0.001 then
                UI.Draw(S(UI.R.md), 0, h - S(4), w * poids, S(4), UI.C(UI.VIOLET, 230))
            end

            draw.SimpleText(nom, UI.F("BodyB"), S(UI.SP.md), S(UI.SP.sm),
                UI.C(poids > 0.001 and UI.VIOLET or UI.TEXT, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            draw.SimpleText(string.format("%.2f s  ·  %s", duree0, NOM_COURBE[p.courbe or 2]),
                UI.F("Tiny"), w - S(UI.SP.md), S(UI.SP.sm + 3),
                UI.C(UI.DIM, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

            local x = S(UI.SP.md)
            for j = 1, #couches do
                local pw = UI.Pill(x, S(38), couches[j], UI.MUTED)
                x = x + pw + S(5)
            end
        end

        r.DoClick = function()
            dernier = nom
            ARK_FX.JouerLocal(nom, force, duree)
        end
    end

    -- ── LA BOUCLE ──────────────────────────────────────────────────────────
    --
    -- Rejoue le dernier effet des qu'il s'est eteint. Sans ca, regler une
    -- descente demande de recliquer toutes les deux secondes, et on perd de vue
    -- ce qu'on voulait comparer.
    f.Think = function()
        if not boucle or not dernier then return end
        if ARK_FX.PoidsDe(dernier) > 0 then return end
        ARK_FX.JouerLocal(dernier, force, duree)
    end

    return f
end

concommand.Add("ark_fx_panel", function()
    ARK_FX.OuvrirAtelier()
end, nil, "Ouvre l'atelier des effets d'ecran.")

