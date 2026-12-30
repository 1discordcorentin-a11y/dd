-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/client/cl_academy_poser.lua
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

--[[---------------------------------------------------------------------------
    RÉGLAGE DU TABLEAU — le panneau, pas des commandes

    Poser un tableau n'est pas un travail d'administrateur système : c'est du
    mobilier, posé par la gérance de l'académie. Des `concommand` à taper dans la
    console étaient donc un mauvais outil — personne ne les retiendrait.

    On l'attrape au physgun, on appuie sur R, on règle. Rien à mémoriser.
-----------------------------------------------------------------------------]]

local UI, S

local function Charte()
    if UI then return true end
    if ARK_UI then UI = ARK_UI S = UI.S return true end
    return false
end

local PAS_FIN, PAS_GROS = 4, 20

local fenetre

local function Envoyer(ent, action, l, h)
    if not IsValid(ent) then return end
    net.Start("ARK_Academy_TableauSet")
        net.WriteEntity(ent)
        net.WriteString(action)
        net.WriteUInt(math.Clamp(math.floor(l or 0), 0, 10000), 16)
        net.WriteUInt(math.Clamp(math.floor(h or 0), 0, 10000), 16)
    net.SendToServer()
end

net.Receive("ARK_Academy_TableauUI", function()
    local ent = net.ReadEntity()
    local l   = net.ReadUInt(16)
    local h   = net.ReadUInt(16)
    local couche = net.ReadBool()
    -- 21/11/2026 : taille permise a ce joueur (cinema pour un superadmin) et zone de son (0 = defaut)
    local maxi = net.ReadUInt(16)
    if maxi <= 0 then maxi = 260 end
    local son = net.ReadUInt(16)
    if not IsValid(ent) or not Charte() then return end
    if IsValid(fenetre) then fenetre:Remove() end

    local f = UI.Frame{
        title = "REGLAGE DU TABLEAU",
        sub = "Taille, position et zone de son — tu peux continuer a le deplacer au physgun",
        w = 560, h = (couche and 560 or 520) + 176, accent = UI.CYAN,
    }
    fenetre = f
    -- la sphere de la zone de son se dessine autour de ce tableau tant que la fenetre est ouverte (cl_init.lua)
    ARK_ACADEMY = ARK_ACADEMY or {}
    ARK_ACADEMY.ReglageOuvert = ent
    local fermer = f.OnRemove
    f.OnRemove = function(...)
        if ARK_ACADEMY.ReglageOuvert == ent then ARK_ACADEMY.ReglageOuvert = nil end
        if fermer then return fermer(...) end
    end
    -- un ecran de cinema se regle par grands pas
    local pasGros = maxi > 260 and 100 or PAS_GROS

    -- Le tableau couché est LE défaut qui coûte le plus cher : on entend la vidéo
    -- sans jamais la voir. On le dit tout de suite, avec le bouton qui le corrige.
    if couche then
        local alerte = UI.Card(f.Body, { h = 74, accent = UI.VIOLET })
        alerte:Dock(TOP)
        alerte:DockMargin(0, 0, 0, S(UI.SP.sm))
        alerte.PaintInner = function(_, w2)
            draw.SimpleText("CE TABLEAU EST COUCHE", UI.F("Tiny"), S(UI.SP.lg), S(UI.SP.md),
                UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText("A plat, la video se peint vers le sol : on l'entend sans la voir.",
                UI.F("Tiny"), S(UI.SP.lg), S(30), UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end

    -- ── taille ──────────────────────────────────────────────────────────────
    local carte = UI.Card(f.Body, { h = 232 })
    carte:Dock(TOP)
    carte:DockMargin(0, 0, 0, S(UI.SP.sm))

    local largeur, hauteur = l, h
    carte.PaintInner = function(_, w2)
        draw.SimpleText("TAILLE", UI.F("Tiny"), S(UI.SP.lg), S(UI.SP.md),
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(math.Round(largeur) .. "  x  " .. math.Round(hauteur),
            UI.F("NumBig"), w2 * 0.5, S(74), UI.TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    --- Une ligne « −− − <nom> + ++ ».
    local function Ligne(y, nom, lire, ecrire)
        local ligne = vgui.Create("EditablePanel", carte)
        ligne:Dock(TOP)
        ligne:SetTall(S(46))
        ligne:DockMargin(S(UI.SP.lg), y, S(UI.SP.lg), 0)

        local function bouton(texte, delta, largeurBouton, cote)
            local b = UI.Button(ligne, texte, { h = 40 })
            b:Dock(cote)
            b:SetWide(S(largeurBouton))
            b:DockMargin(S(4), 0, S(4), 0)
            b.DoClick = function()
                ecrire(lire() + delta)
                Envoyer(ent, "taille", largeur, hauteur)
            end
            return b
        end

        bouton("--", -pasGros, 56, LEFT)
        bouton("-",  -PAS_FIN,  56, LEFT)
        bouton("++",  pasGros, 56, RIGHT)
        bouton("+",   PAS_FIN,  56, RIGHT)

        local titre = vgui.Create("DPanel", ligne)
        titre:Dock(FILL)
        titre.Paint = function(_, w2, h2)
            draw.SimpleText(nom, UI.F("Small"), w2 * 0.5, h2 * 0.5, UI.DIM,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return ligne
    end

    Ligne(S(110), "LARGEUR", function() return largeur end,
        function(v) largeur = math.Clamp(v, 16, maxi) end)
    Ligne(S(6), "HAUTEUR", function() return hauteur end,
        function(v) hauteur = math.Clamp(v, 16, maxi) end)

    -- ── zone de son ─────────────────────────────────────────────────────────
    -- Jusqu'ou on entend ce tableau. Plein volume jusqu'a 70 % du rayon, fondu jusqu'au bord, silence au-dela.
    local B = ARK_ACADEMY.Board
    local defaut = (B and B.SON_DEFAUT) or 900
    local sMin, sMax = (B and B.SON_MIN) or 100, (B and B.SON_MAX) or 8000
    local rayon = son > 0 and son or defaut
    local cSon = UI.Card(f.Body, { h = 168, accent = UI.CYAN })
    cSon:Dock(TOP)
    cSon:DockMargin(0, 0, 0, S(UI.SP.sm))
    cSon.PaintInner = function(_, w2)
        draw.SimpleText("ZONE DE SON", UI.F("Tiny"), S(UI.SP.lg), S(UI.SP.md),
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(math.Round(rayon) .. " u  ·  environ " .. math.Round(rayon * 0.01905) .. " m"
            .. (son <= 0 and "  (defaut)" or ""), UI.F("BodyB"), w2 * 0.5, S(48), UI.TXT,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("La sphere bleue autour du tableau : au-dela, on n'entend plus rien.",
            UI.F("Tiny"), w2 * 0.5, S(76), UI.DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    local rSon = vgui.Create("EditablePanel", cSon)
    rSon:Dock(TOP)
    rSon:SetTall(S(46))
    rSon:DockMargin(S(UI.SP.lg), S(100), S(UI.SP.lg), 0)
    local function bSon(texte, delta, cote)
        local b = UI.Button(rSon, texte, { h = 40 })
        b:Dock(cote)
        b:SetWide(S(84))
        b:DockMargin(S(4), 0, S(4), 0)
        b.DoClick = function()
            if delta == 0 then
                son, rayon = 0, defaut
            else
                rayon = math.Clamp(rayon + delta, sMin, sMax)
                son = rayon
            end
            Envoyer(ent, "son", son, 0)
        end
    end
    bSon("-500", -500, LEFT)
    bSon("-100", -100, LEFT)
    bSon("+500",  500, RIGHT)
    bSon("+100",  100, RIGHT)
    bSon("DEFAUT", 0, FILL)

    -- ── position ────────────────────────────────────────────────────────────
    local pos = UI.Card(f.Body, { h = 128, accent = UI.VIOLET })
    pos:Dock(TOP)
    pos.PaintInner = function()
        draw.SimpleText("POSITION", UI.F("Tiny"), S(UI.SP.lg), S(UI.SP.md),
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Vise le mur ou doit aller le tableau, puis colle-le.",
            UI.F("Tiny"), S(UI.SP.lg), S(28), UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local rangee = vgui.Create("EditablePanel", pos)
    rangee:Dock(TOP)
    rangee:SetTall(S(48))
    rangee:DockMargin(S(UI.SP.lg), S(52), S(UI.SP.lg), 0)

    local coller = UI.Button(rangee, "COLLER AU MUR VISE", { style = "primary", h = 42 })
    coller:Dock(LEFT)
    coller:SetWide(S(200))
    coller.DoClick = function() Envoyer(ent, "poser") end

    local pivot = UI.Button(rangee, "PIVOTER 90", { h = 42 })
    pivot:Dock(RIGHT)
    pivot:SetWide(S(120))
    pivot.DoClick = function() Envoyer(ent, "pivot") end

    -- 21/11/2026 : orienter un ecran de cinema au physgun, de loin, etait penible — il se tourne face a toi
    local face = UI.Button(rangee, "VERS MOI", { h = 42 })
    face:Dock(FILL)
    face:DockMargin(S(8), 0, S(8), 0)
    face.DoClick = function() Envoyer(ent, "face") end

    local fini = UI.Button(f.Body, "TERMINER", { style = "ghost", h = 44 })
    fini:Dock(BOTTOM)
    fini.DoClick = function() f:Remove() end
end)

-- Rappel discret quand on tient le tableau : sans lui, personne ne devine que R règle.
net.Receive("ARK_Academy_TableauPris", function()
    if not Charte() then return end
    notification.AddLegacy("Tableau attrape — appuie sur R pour le regler", NOTIFY_HINT, 5)
    surface.PlaySound("buttons/button15.wav")
end)

