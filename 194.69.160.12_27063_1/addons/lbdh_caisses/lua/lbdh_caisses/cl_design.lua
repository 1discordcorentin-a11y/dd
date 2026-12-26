-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_design.lua
--[[
    LBDH - Intendance : editeur de design en jeu (proprietaires seulement).

    Bouton « Design » dans la barre du menu, ou commande console lbdh_design. Un
    panneau a droite regle a chaud ce qui fait le style (ST.Design, cl_style.lua) :
    echelle, texte, marges, colonnes, roulette, fond, halos, polices et
    couleurs. Chaque changement s'applique tout de suite au menu ouvert et
    s'enregistre dans data/lbdh_caisses_design_e.json (relu au chargement). Les
    valeurs retenues sont ensuite figees dans ST.DEFAUT et le fichier supprime.
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P
local M, Police, Titre = ST.M, ST.Police, ST.Titre
local D = ST.Design

local LARGEUR = 440

-- structure : tout le menu est reconstruit ; direct : rien a reconstruire (lu au dessin).
local CONTROLES = {
    { titre = "Général" },
    { id = "echelle", nom = "Échelle générale", min = 0.7, max = 1.3, dec = 2, structure = true },
    { id = "texte", nom = "Taille du texte", min = 0.8, max = 1.25, dec = 2, structure = true },
    { id = "marge", nom = "Marges de l'écran", min = 24, max = 140, dec = 0, structure = true },
    { titre = "Fond" },
    { id = "flou", nom = "Flou du jeu derrière", bool = true, direct = true },
    { id = "fondAlpha", nom = "Opacité du voile", min = 120, max = 255, dec = 0, direct = true },
    { id = "lueurs", nom = "Intensité des halos", min = 0, max = 2, dec = 2, direct = true },
    { titre = "Cartes et colonnes" },
    { id = "colonnes", nom = "Colonnes de la grille", min = 4, max = 8, dec = 0 },
    { id = "carteHauteur", nom = "Hauteur des cartes", min = 200, max = 340, dec = 0 },
    { id = "bandeCarte", nom = "Cartes de la roulette", min = 200, max = 340, dec = 0 },
    { id = "bandeH", nom = "Hauteur de la roulette", min = 260, max = 440, dec = 0 },
    { id = "colonneGauche", nom = "Colonne de gauche", min = 240, max = 400, dec = 0 },
    { titre = "Polices" },
    { id = "polices.texte", nom = "Texte", genre = "texte", structure = true },
    { id = "polices.titre", nom = "Titres", genre = "titre", structure = true },
    { titre = "Couleurs" },
    -- allume : accent, fonds, textes et rouge viennent de LimuleLib.UI.Colors, les reglages ci-dessous
    -- ne servent qu'aux raretes (et a tout le reste si la lib manque)
    { id = "couleursLib", nom = "Couleurs de LimuleLib", bool = true, structure = true },
    { id = "couleurs.accent", nom = "Accent (laiton)", couleur = true },
    { id = "couleurs.accentFg", nom = "Texte sur l'accent", couleur = true },
    { id = "couleurs.fond", nom = "Fond", couleur = true },
    { id = "couleurs.panneau", nom = "Dialogues", couleur = true },
    { id = "couleurs.texte", nom = "Texte (ivoire)", couleur = true },
    { id = "couleurs.texte2", nom = "Texte secondaire", couleur = true },
    { id = "couleurs.dim", nom = "Texte atténué", couleur = true },
    { id = "couleurs.rouge", nom = "Erreur", couleur = true },
    { titre = "Raretés" },
    { id = "couleurs.reglementaire", nom = "Réglementaire", couleur = true },
    { id = "couleurs.soigne", nom = "Soigné", couleur = true },
    { id = "couleurs.rare", nom = "Rare", couleur = true },
    { id = "couleurs.distinction", nom = "Distinction", couleur = true },
    { id = "couleurs.legendaire", nom = "Légendaire", couleur = true },
    { id = "couleurs.heroique", nom = "Héroïque", couleur = true },
}

local function Lire(id)
    local a, b = string.match(id, "^(%w+)%.(%w+)$")
    if a then return D[a][b] end
    return D[id]
end

local function Ecrire(id, v)
    local a, b = string.match(id, "^(%w+)%.(%w+)$")
    if a then D[a][b] = v else D[id] = v end
end

local function Sauver()
    file.Write(ST.FICHIER_DESIGN, util.TableToJSON(D, true))
end

-- Applique un changement : couleurs, fond et lueurs sont lus au dessin ; le reste
-- reconstruit l'ecran, ou tout le menu (echelle, retraits, polices). Un court delai
-- evite de reconstruire a chaque pixel de curseur.
local function Appliquer(ctrl)
    ST.AppliquerDesign()
    Sauver()
    if ctrl.couleur or ctrl.direct then return end
    timer.Create("lbdh_design_maj", 0.12, 1, function()
        if not IsValid(LBDH_Caisses.Menu) then return end
        if ctrl.structure then LBDH_Caisses.OuvrirMenu(true) else LBDH_Caisses.Rafraichir() end
    end)
end

local function Format(ctrl, v)
    if ctrl.dec == 0 then return tostring(math.Round(v)) end
    return (string.gsub(string.format("%." .. ctrl.dec .. "f", v), "%.", ","))
end

--------------------------------------------------------------------------------
--                                 LIGNES                                      --
--------------------------------------------------------------------------------
local function Section(parent, texte)
    local e = vgui.Create("DPanel", parent)
    e:Dock(TOP)
    e:SetTall(M(34))
    e:DockMargin(0, M(11), 0, M(5.6))
    e.Paint = function(_, w, h)
        ST.Etiquette(texte, Police(15, 700), 0, h / 2, P.accent, M(2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Rect(0, h - 1, w, 1, P.i10)
    end
end

-- Curseur : la piste occupe la droite de la ligne, la valeur est ecrite a droite.
local function Curseur(ligne, ctrl)
    local fv = Police(15, 500)
    local function Piste(w) return M(182), w - M(70) end
    ligne.Paint = function(s, w, h)
        if s:IsHovered() or s.glisse then ST.Rect(0, 0, w, h, P.i4) end
        ST.Texte(ctrl.nom, Police(15, 400), M(11), h / 2, s:IsHovered() and P.texte or P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local x1, x2 = Piste(w)
        local v = Lire(ctrl.id) or ctrl.min
        local f = math.Clamp((v - ctrl.min) / (ctrl.max - ctrl.min), 0, 1)
        ST.Rect(x1, h / 2 - M(2), x2 - x1, M(4), P.i16)
        ST.Rect(x1, h / 2 - M(2), (x2 - x1) * f, M(4), P.accent)
        ST.Rect(x1 + (x2 - x1) * f - M(5.6), h / 2 - M(8), M(11), M(17), s.glisse and P.accent2 or P.accent)
        ST.Texte(Format(ctrl, v), fv, w - M(8), h / 2, P.texte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    local function Depuis(s)
        local mx = s:ScreenToLocal(gui.MouseX(), 0)
        local x1, x2 = Piste(s:GetWide())
        local f = math.Clamp((mx - x1) / (x2 - x1), 0, 1)
        local v = ctrl.min + (ctrl.max - ctrl.min) * f
        if ctrl.dec == 0 then v = math.Round(v) else v = math.Round(v * 10 ^ ctrl.dec) / 10 ^ ctrl.dec end
        if v ~= Lire(ctrl.id) then
            Ecrire(ctrl.id, v)
            Appliquer(ctrl)
        end
    end
    ligne.OnMousePressed = function(s, code)
        if code ~= MOUSE_LEFT then return end
        s.glisse = true
        s:MouseCapture(true)
        Depuis(s)
    end
    ligne.OnMouseReleased = function(s)
        s.glisse = false
        s:MouseCapture(false)
    end
    ligne.OnCursorMoved = function(s) if s.glisse then Depuis(s) end end
end

local function Interrupteur(ligne, ctrl)
    ligne.Paint = function(s, w, h)
        if s:IsHovered() then ST.Rect(0, 0, w, h, P.i4) end
        ST.Texte(ctrl.nom, Police(15, 400), M(11), h / 2, s:IsHovered() and P.texte or P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Interrupteur(w - M(8) - M(44), h / 2 - M(11), Lire(ctrl.id) == true)
    end
    ligne.OnMousePressed = function()
        Ecrire(ctrl.id, not Lire(ctrl.id))
        ST.Son("clic")
        Appliquer(ctrl)
    end
end

local function Choix(ligne, ctrl)
    local choix = ST.ChoixPolices(ctrl.genre)
    local function Nom()
        for _, c in ipairs(choix) do if c[1] == Lire(ctrl.id) then return c[2] end end
        return tostring(Lire(ctrl.id))
    end
    ligne.Paint = function(s, w, h)
        if s:IsHovered() then ST.Rect(0, 0, w, h, P.i4) end
        ST.Texte(ctrl.nom, Police(15, 400), M(11), h / 2, s:IsHovered() and P.texte or P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Texte("‹  " .. Nom() .. "  ›", Police(15, 600), w - M(8), h / 2, P.texte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    ligne.OnMousePressed = function(s, code)
        if #choix == 0 then return end
        local idx = 1
        for i, c in ipairs(choix) do if c[1] == Lire(ctrl.id) then idx = i end end
        idx = (code == MOUSE_RIGHT) and ((idx - 2) % #choix + 1) or (idx % #choix + 1)
        Ecrire(ctrl.id, choix[idx][1])
        ST.Son("clic")
        Appliquer(ctrl)
    end
end

local function Couleur(ligne, ctrl, editeur)
    ligne.Paint = function(s, w, h)
        if s:IsHovered() then ST.Rect(0, 0, w, h, P.i4) end
        ST.Texte(ctrl.nom, Police(15, 400), M(11), h / 2, s:IsHovered() and P.texte or P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local hex = Lire(ctrl.id) or "#ffffff"
        local r, g, b = ST.Hex(hex)
        ST.Texte(hex, Police(15, 500), w - M(8) - M(36), h / 2, P.texte2, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        ST.Cadre(w - M(8) - M(28), h / 2 - M(14), M(28), M(28), Color(r, g, b), P.i30)
    end
    ligne.OnMousePressed = function(s)
        if IsValid(editeur.popup) then
            local meme = editeur.popup.ctrl == ctrl
            editeur.popup:Remove()
            if meme then return end
        end
        local pop = vgui.Create("DPanel", editeur)
        editeur.popup = pop
        pop.ctrl = ctrl
        pop:SetSize(editeur:GetWide() - M(22), M(210))
        local _, ly = s:LocalToScreen(0, 0)
        local _, ey = editeur:LocalToScreen(0, 0)
        local y = ly - ey + s:GetTall() + M(3)
        if y + pop:GetTall() > editeur:GetTall() - M(70) then y = ly - ey - pop:GetTall() - M(3) end
        pop:SetPos(M(11), y)
        pop:MoveToFront()
        pop.Paint = function(_, w, h) ST.Cadre(0, 0, w, h, Color(6, 8, 4, 250), P.a60) end
        local mix = vgui.Create("DColorMixer", pop)
        mix:Dock(FILL)
        mix:DockMargin(M(8), M(8), M(8), M(8))
        mix:SetPalette(false)
        mix:SetAlphaBar(false)
        mix:SetWangs(true)
        local r, g, b = ST.Hex(Lire(ctrl.id))
        mix:SetColor(Color(r, g, b))
        mix.ValueChanged = function(_, col)
            Ecrire(ctrl.id, ST.VersHex(col))
            Appliquer(ctrl)
        end
    end
end

--------------------------------------------------------------------------------
--                                 PANNEAU                                     --
--------------------------------------------------------------------------------
-- L'editeur est un enfant du menu : toujours peint apres lui, donc au-dessus. Le menu
-- reconstruit le recree (hook plus bas). forcer : ouvrir sans basculer.
function LBDH_Caisses.OuvrirDesign(forcer)
    if IsValid(LBDH_Caisses.Editeur) then
        if forcer then return end
        LBDH_Caisses.EditeurOuvert = false
        LBDH_Caisses.Editeur:Remove()
        return
    end
    if not LBDH_Caisses.EstProprietaire(LocalPlayer()) then return end
    local fr = LBDH_Caisses.Menu
    if not IsValid(fr) then
        LBDH_Caisses.EditeurOuvert = true
        RunConsoleCommand("lbdh_caisses")
        return
    end
    LBDH_Caisses.EditeurOuvert = true

    local ed = vgui.Create("DPanel", fr)
    LBDH_Caisses.Editeur = ed
    ed:SetSize(M(LARGEUR), ScrH() - M(28))
    local pos = LBDH_Caisses.EditeurPos or { ScrW() - M(LARGEUR) - M(14), M(14) }
    ed:SetPos(pos[1], pos[2])
    ed:MoveToFront()
    ed.Paint = function(_, w, h)
        ST.Cadre(0, 0, w, h, Color(10, 12, 8, 250), P.i16)
    end

    -- titre, deplacable
    local titre = vgui.Create("DPanel", ed)
    titre:Dock(TOP)
    titre:SetTall(M(53))
    titre:SetCursor("sizeall")
    titre.Paint = function(s, w, h)
        ST.Rect(0, h - 1, w, 1, P.i10)
        ST.Etiquette("Design", Titre(20, 600), M(17), h / 2, P.accent, M(2.5), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Texte("à chaud · enregistré à chaque réglage", Police(12, 400), M(134), h / 2 + M(1.4), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    titre.OnMousePressed = function(s)
        local x, y = ed:GetPos()
        s.saisie = { gui.MouseX() - x, gui.MouseY() - y }
        s:MouseCapture(true)
    end
    titre.OnMouseReleased = function(s) s.saisie = nil s:MouseCapture(false) end
    titre.Think = function(s)
        if s.saisie then
            ed:SetPos(math.Clamp(gui.MouseX() - s.saisie[1], 0, ScrW() - ed:GetWide()), math.Clamp(gui.MouseY() - s.saisie[2], 0, ScrH() - ed:GetTall()))
            LBDH_Caisses.EditeurPos = { ed:GetPos() }
        end
    end
    local fermer = LBDH_Caisses.Bouton(titre, function(s, w, h)
        ST.Texte("✕", Police(16, 400), w / 2, h / 2, s:IsHovered() and P.texte or P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end, function() LBDH_Caisses.OuvrirDesign() end)
    fermer:Dock(RIGHT)
    fermer:SetWide(M(42))

    -- bas : reinitialiser, enregistrer
    local bas = vgui.Create("DPanel", ed)
    bas:Dock(BOTTOM)
    bas:SetTall(M(64))
    bas:DockPadding(M(11), M(11), M(11), M(11))
    bas.Paint = function(_, w) ST.Rect(0, 0, w, 1, P.i10) end
    local reinit = LBDH_Caisses.BoutonTexte(bas, "Réinitialiser", "gris", 14, function()
        for k in pairs(D) do D[k] = nil end
        ST.Fusionner(D, table.Copy(ST.DEFAUT))
        ST.AppliquerDesign()
        Sauver()
        if IsValid(LBDH_Caisses.Menu) then LBDH_Caisses.OuvrirMenu(true) end
    end)
    reinit:Dock(LEFT)
    reinit:SetWide(M(154))
    local enregistrer = LBDH_Caisses.BoutonTexte(bas, "Enregistrer", "plein", 14, function()
        Sauver()
        LBDH_Caisses.Toast("Design enregistré : data/" .. ST.FICHIER_DESIGN, true)
        print("[Caisses] design : data/" .. ST.FICHIER_DESIGN)
        print(util.TableToJSON(D, true))
    end)
    enregistrer:Dock(RIGHT)
    enregistrer:SetWide(M(154))

    -- controles
    local defil = ST.Defilement(ed)
    defil:Dock(FILL)
    defil:DockMargin(M(11), M(5.6), M(5.6), M(5.6))
    for _, ctrl in ipairs(CONTROLES) do
        if ctrl.titre then
            Section(defil, ctrl.titre)
        else
            local ligne = vgui.Create("DPanel", defil)
            ligne:Dock(TOP)
            ligne:SetTall(M(42))
            ligne:DockMargin(0, 0, M(5.6), M(3))
            ligne:SetCursor("hand")
            if ctrl.bool then Interrupteur(ligne, ctrl)
            elseif ctrl.genre then Choix(ligne, ctrl)
            elseif ctrl.couleur then Couleur(ligne, ctrl, ed)
            else Curseur(ligne, ctrl) end
        end
    end
end

concommand.Add("lbdh_design", function() LBDH_Caisses.OuvrirDesign() end)

-- Le menu reconstruit emporte l'editeur (enfant) : on le recree s'il etait ouvert.
hook.Add("LBDH_Caisses_MenuOuvert", "lbdh_caisses_design", function()
    if LBDH_Caisses.EditeurOuvert then LBDH_Caisses.OuvrirDesign(true) end
end)

