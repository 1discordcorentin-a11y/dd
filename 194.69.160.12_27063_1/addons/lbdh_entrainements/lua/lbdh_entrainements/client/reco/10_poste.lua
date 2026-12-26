-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/reco/10_poste.lua
-- client/reco/10_poste.lua : fenêtre du stand de tir (message lbdh_entr.reco.ouvrir). Choix de l'exercice
-- (stand, repérage, épreuve complète) et du niveau, déroulé du choix, état du terrain (silhouettes que le stand a
-- plantées, secteur du repérage), commandes du staff (recalculer, tester, aperçu, retirer). Le client ne fait que
-- demander : le serveur revérifie tout.
local E = LBDH_ENTR
local K = E.UI
local R = E.Reco
local UI = Limule.UI
local A = E.A
local S = UI.S

R.Cl = R.Cl or { phase = 0, rapports = {}, ordre = {} }
local memo = R.Cl.memo or { mode = 1, niveau = 1 }
R.Cl.memo = memo

local ICONES_MODE = { "crosshair", "binoculars", "medal" }

-- === Carte de choix (bouton dessiné) =============================================

local CHOIX = {}

function CHOIX:Init()
    self:SetText("")
    self.noClickSound = true
end

function CHOIX:Paint(w, h)
    local C = UI.Colors
    local actif = self.actif ~= false
    local hov = UI.Anim(self, "h", (actif and self:IsHovered() and not self.sel) and 1 or 0, 18)
    local sel = UI.Anim(self, "s", self.sel and 1 or 0, 16)
    local fond = UI.LerpColor(UI.PC(self, "f"), hov, C.Surface1, C.Surface2)
    if sel > 0 then fond = UI.LerpColor(UI.PC(self, "f2"), sel, fond, UI.Mix(C.Surface1, C.Accent, 0.10)) end
    local bord = UI.LerpColor(UI.PC(self, "b"), sel, C.Line, C.Accent)
    K.Cadre(0, 0, w, h, S(10), fond, bord)
    if self.PaintContenu then self:PaintContenu(w, h, actif, sel) end
    return true
end

function CHOIX:DoClick()
    if self.actif == false then
        K.Son("refus")
        return
    end
    if self.sel then return end
    K.Son("choix")
    if self.OnChoisi then self:OnChoisi() end
end

vgui.Register("LBDH_ENTR_RecoChoix", CHOIX, "DButton")
R.ClasseChoix = "LBDH_ENTR_RecoChoix"

-- === Déroulé d'un choix ==========================================================

-- d = données de reco.ouvrir : les silhouettes du stand (triées par distance, déjà dans l'unité du stand).
local function lignesRegles(mode, niveau, u, d)
    local out = {}
    local function ajout(icone, texte, alerte) out[#out + 1] = { icone, texte, alerte } end
    if mode == 1 or mode == 3 then
        local c = R.Stand[niveau]
        local n = d and #d.stand or 0
        if n > 0 then
            -- les silhouettes servies à ce niveau : les plus proches à l'initiation, les plus lointaines à l'expert
            local i1, i2 = R.Tranche(n, niveau)
            ajout("target", Limule.Plural("lbdh_entr.reco.regle.cibles", c.cibles,
                { a = d.stand[i1].d, b = d.stand[i2].d, u = K.T(u and "lbdh_entr.reco.unite.yd" or "lbdh_entr.reco.unite.m") }))
        end
        ajout("timer", Limule.Plural("lbdh_entr.reco.regle.expo", c.coups, { s = c.expo }))
        ajout("map-pin", Limule.L("lbdh_entr.reco.regle.poste"))
        if R.Config.RendreMunitions then ajout("package", Limule.L("lbdh_entr.reco.regle.munitions")) end
        ajout("warning", Limule.L("lbdh_entr.reco.regle.fautes", { p = R.Config.PenaliteFaute }))
    end
    if mode == 2 or mode == 3 then
        local c = R.Reperage[niveau]
        ajout("eye", Limule.Plural("lbdh_entr.reco.regle.caches", c.cibles))
        ajout("hourglass", Limule.L("lbdh_entr.reco.regle.temps", { t = K.Duree(c.duree) }))
        ajout("binoculars", Limule.L("lbdh_entr.reco.regle.fixation", { f = R.Dec(c.fixation) }))
        ajout("compass", Limule.L("lbdh_entr.reco.regle.aide" .. c.aide))
        ajout("eye-slash", Limule.L("lbdh_entr.reco.regle.jumelles"))
        ajout("warning", Limule.L("lbdh_entr.reco.regle.telemetre"))
    end
    if mode == 3 then ajout("medal", Limule.L("lbdh_entr.reco.regle.epreuve")) end
    return out
end

local function lignesTerrain(d)
    local u = K.T(d.unite and "lbdh_entr.reco.unite.yd" or "lbdh_entr.reco.unite.m")
    local out = {}
    if #d.stand > 0 then
        local a, b = d.stand[1].d, d.stand[#d.stand].d
        out[#out + 1] = { "target", Limule.Plural("lbdh_entr.reco.terrain.stand", #d.stand, { a = a, b = b, u = u }), false }
    else
        out[#out + 1] = { "warning", Limule.L("lbdh_entr.reco.terrain.stand_0"), true }
    end
    if d.secteur > 0 then
        out[#out + 1] = { "eye", Limule.L("lbdh_entr.reco.terrain.caches"), false }
    else
        out[#out + 1] = { "warning", Limule.L("lbdh_entr.reco.terrain.caches_0"), true }
    end
    return out
end

-- Liste d'icônes + textes dans une carte. Renvoie la hauteur utilisée ; dessiner = false : mesure seulement.
local function dessinerLignes(lignes, x, y, w, dessiner)
    local C = UI.Colors
    local font = K.Font(19, 500)
    local lh = UI.LineH(font)
    local yy = y
    for _, l in ipairs(lignes) do
        local col = l[3] and C.Warn or C.Text
        if dessiner ~= false then UI.DrawIcon(l[1], x + S(10), yy + lh / 2, 18, l[3] and C.Warn or C.Accent, "bold") end
        local h = K.Paragraphe(l[2], 19, 500, x + S(30), yy, w - S(30), col, dessiner)
        yy = yy + math.max(h, lh) + S(8)
    end
    return yy - y - S(8)
end

-- === Fenêtre =====================================================================

local function disponible(d, mode)
    if mode == 1 then return #d.stand > 0 end
    if mode == 2 then return d.secteur > 0 end
    return #d.stand > 0 and d.secteur > 0
end

local function raisonIndispo(d, mode)
    if (mode == 1 or mode == 3) and #d.stand == 0 then return Limule.L("lbdh_entr.reco.poste.manque_stand") end
    return Limule.L("lbdh_entr.reco.poste.manque_cachee")
end

-- Le camp est celui du STAND (stand américain ou allemand), pas celui du joueur.
local function camp(d)
    return Limule.L(d.camp == 2 and "lbdh_entr.reco.poste.camp_de" or "lbdh_entr.reco.poste.camp_us")
end

-- Fenêtre réduite : exercice en cours (rapport, abandon) ou poste occupé.
local function fenetreSimple(d)
    local enCours = d.enCours
    local f = K.Fenetre({
        titre = Limule.L("lbdh_entr.reco.poste.titre"),
        sousTitre = Limule.L("lbdh_entr.reco.poste.sous", { camp = camp(d) }),
        icone = "crosshair", largeur = 620, hauteur = 330,
    })
    local corps = f:Corps()
    local info = vgui.Create("Panel", corps)
    info:Dock(FILL)
    info.Paint = function(_, w, h)
        local C = UI.Colors
        K.Carte(0, 0, w, h - S(56))
        local icone = enCours and "hourglass" or "user"
        UI.Dot(S(40), S(44), S(44), UI.Mix(C.Surface2, enCours and C.Accent or C.Warn, 0.18))
        UI.DrawIcon(icone, S(40), S(44), 22, enCours and C.Accent or C.Warn, "bold")
        local titre = enCours and Limule.L("lbdh_entr.reco.poste.en_cours") or Limule.L("lbdh_entr.reco.poste.occupe", { nom = d.occupant or "?" })
        K.Texte(titre, 25, 700, S(78), S(24), C.Text)
        if enCours then
            K.Paragraphe(Limule.L("lbdh_entr.reco.poste.en_cours_desc"), 19, 500, S(78), S(62), w - S(100), C.Text2)
        end
    end
    local pied = vgui.Create("Panel", info)
    pied:Dock(BOTTOM)
    pied:SetTall(S(42))
    local fermer = K.Bouton(pied, Limule.L("lbdh_entr.reco.poste.fermer"), function() f:Fermer() end, { variant = "ghost" })
    local boutons = { fermer }
    if enCours then
        local ab = K.Bouton(pied, Limule.L("lbdh_entr.abandonner"), function() f:Fermer() K.DemanderAbandon() end,
            { variant = "danger", icone = "flag" })
        boutons[#boutons + 1] = ab
        if R.Cl.PremierRapport and R.Cl.PremierRapport() then
            boutons[#boutons + 1] = K.Bouton(pied, Limule.L("lbdh_entr.reco.poste.rapport"), function()
                f:Fermer(true)
                R.OuvrirRapport()
            end, { variant = "primary", icone = "clipboard-text" })
        end
    end
    pied.PerformLayout = function(_, w, h)
        local x = w
        for i = #boutons, 1, -1 do
            local b = boutons[i]
            x = x - b:GetWide()
            b:SetPos(x, h - b:GetTall())
            x = x - S(10)
        end
    end
    return f
end

function R.OuvrirPoste(d)
    if d.enCours or d.occupant then return fenetreSimple(d) end
    if not disponible(d, memo.mode) then
        for m = 1, 3 do if disponible(d, m) then memo.mode = m break end end
    end

    local f = K.Fenetre({
        titre = Limule.L("lbdh_entr.reco.poste.titre"),
        sousTitre = Limule.L("lbdh_entr.reco.poste.sous", { camp = camp(d) }),
        icone = "crosshair", largeur = 1000, hauteur = d.staff and 810 or 680,
    })
    local corps = f:Corps()

    -- pied : staff à gauche, Fermer + Commencer à droite
    local pied = vgui.Create("Panel", corps)
    pied:Dock(BOTTOM)
    pied:SetTall(d.staff and S(136) or S(44))
    pied:DockMargin(0, S(14), 0, 0)
    local lancer = K.Bouton(pied, Limule.L("lbdh_entr.reco.poste.commencer"), function(b)
        if not IsValid(d.poste) then return end
        b:SetBusy(true)
        A.Net.SendToServer("reco.lancer", { poste = d.poste, mode = memo.mode, niveau = memo.niveau })
        f:Fermer()
    end, { variant = "primary", icone = "play" })
    local fermer = K.Bouton(pied, Limule.L("lbdh_entr.reco.poste.fermer"), function() f:Fermer() end, { variant = "ghost" })
    local staffB = {}
    if d.staff then
        local function reglage(action)
            if IsValid(d.poste) then A.Net.SendToServer("reco.reglage", { poste = d.poste, action = action }) end
        end
        -- recalculer : le serveur renvoie la fenêtre à jour
        staffB[1] = K.Bouton(pied, Limule.L("lbdh_entr.reco.staff.recalculer"), function(b)
            b:SetBusy(true)
            reglage(3)
        end, { variant = "secondary", icone = "arrows-clockwise", petit = true })
        staffB[2] = K.Bouton(pied, Limule.L("lbdh_entr.reco.staff.tester"), function() reglage(1) end,
            { variant = "secondary", icone = "arrows-out-cardinal", petit = true })
        staffB[3] = K.Bouton(pied, Limule.L("lbdh_entr.reco.staff.montrer"), function() reglage(2) end,
            { variant = "secondary", icone = "eye", petit = true })
        -- retirer : un second clic dans les 4 s confirme
        local confirme = 0
        staffB[4] = K.Bouton(pied, Limule.L("lbdh_entr.reco.staff.retirer"), function(b)
            if CurTime() > confirme then
                confirme = CurTime() + 4
                b:SetLabel(Limule.L("lbdh_entr.reco.staff.retirer_confirmer"))
                pied:InvalidateLayout()
                timer.Simple(4, function()
                    if IsValid(b) then
                        b:SetLabel(Limule.L("lbdh_entr.reco.staff.retirer"))
                        if IsValid(pied) then pied:InvalidateLayout() end
                    end
                end)
                return
            end
            reglage(4)
            f:Fermer()
        end, { variant = "danger", icone = "trash", petit = true })
    end
    pied.PerformLayout = function(_, w, h)
        lancer:SetPos(w - lancer:GetWide(), h - lancer:GetTall())
        fermer:SetPos(w - lancer:GetWide() - S(10) - fermer:GetWide(), h - fermer:GetTall())
        local x = S(16)
        for _, b in ipairs(staffB) do
            b:SetPos(x, h - b:GetTall() - S(12))
            x = x + b:GetWide() + S(8)
        end
    end
    pied.Paint = function(_, w, h)
        if not d.staff then return end
        local C = UI.Colors
        local lw = w - lancer:GetWide() - fermer:GetWide() - S(40)
        K.Carte(0, 0, lw, h, UI.Mix(C.Surface1, C.Info, 0.05))
        K.Texte(Limule.L("lbdh_entr.reco.staff.titre"), 15, 700, S(16), S(10), C.Info)
        K.Paragraphe(Limule.L("lbdh_entr.reco.staff.aide"), 15, 500, S(16), S(32), lw - S(32), C.Text2)
    end
    local function majLancer() lancer:SetEnabled(disponible(d, memo.mode)) end

    -- colonne gauche : exercices puis niveaux
    local gauche = vgui.Create("Panel", corps)
    gauche:Dock(LEFT)
    gauche:SetWide(S(470))
    gauche:DockMargin(0, 0, S(20), 0)
    local tExo = vgui.Create("Panel", gauche)
    tExo:Dock(TOP)
    tExo:SetTall(S(26))
    tExo.Paint = function() K.Texte(Limule.L("lbdh_entr.reco.poste.exercice"), 15, 700, 0, 0, UI.Colors.Text3) end

    local cartesMode, cartesNiv = {}, {}
    for m = 1, 3 do
        local c = vgui.Create(R.ClasseChoix, gauche)
        c:Dock(TOP)
        c:SetTall(S(112))
        c:DockMargin(0, 0, 0, S(10))
        c.mode = m
        c.actif = disponible(d, m)
        c.sel = memo.mode == m
        c.PaintContenu = function(s, w, h, actif)
            local C = UI.Colors
            local cle = "lbdh_entr.reco.mode." .. R.MODES[m]
            local cy = S(34)
            UI.Dot(S(34), cy, S(44), UI.Mix(C.Surface2, actif and C.Accent or C.Text3, 0.16))
            UI.DrawIcon(ICONES_MODE[m], S(34), cy, 22, actif and C.Accent or C.Text3, "bold")
            K.Texte(Limule.L(cle .. ".nom"), 20, 700, S(68), S(14), actif and C.Text or C.Text3)
            if actif then
                K.Paragraphe(Limule.L(cle .. ".desc"), 15, 500, S(68), S(44), w - S(84), C.Text2)
            else
                K.Paragraphe(raisonIndispo(d, m), 15, 600, S(68), S(44), w - S(84), C.Warn)
            end
        end
        c.OnChoisi = function()
            memo.mode = m
            for _, x in ipairs(cartesMode) do x.sel = x.mode == m end
            majLancer()
        end
        cartesMode[m] = c
    end

    local tNiv = vgui.Create("Panel", gauche)
    tNiv:Dock(TOP)
    tNiv:SetTall(S(30))
    tNiv:DockMargin(0, S(6), 0, 0)
    tNiv.Paint = function() K.Texte(Limule.L("lbdh_entr.reco.niveau.titre"), 15, 700, 0, S(4), UI.Colors.Text3) end
    local rangee = vgui.Create("Panel", gauche)
    rangee:Dock(TOP)
    rangee:SetTall(S(72))
    for n = 1, 3 do
        local c = vgui.Create(R.ClasseChoix, rangee)
        c.niveau = n
        c.sel = memo.niveau == n
        c.PaintContenu = function(_, w, h)
            local C = UI.Colors
            local on = memo.niveau == n
            K.TexteMid(tostring(n), 33, 700, S(30), h / 2, on and C.Accent or C.Text2, TEXT_ALIGN_CENTER)
            K.TexteMid(Limule.L("lbdh_entr.reco.niveau.n" .. n), 19, 600, S(56), h / 2, on and C.Text or C.Text2)
        end
        c.OnChoisi = function()
            memo.niveau = n
            for _, x in ipairs(cartesNiv) do x.sel = x.niveau == n end
        end
        cartesNiv[n] = c
    end
    rangee.PerformLayout = function(_, w, h)
        local gap = S(10)
        local cw = math.floor((w - gap * 2) / 3)
        for i, c in ipairs(cartesNiv) do
            c:SetPos((i - 1) * (cw + gap), 0)
            c:SetSize(i == 3 and (w - 2 * (cw + gap)) or cw, h)
        end
    end

    -- colonne droite : déroulé du choix, terrain, note d'exercice
    local droite = vgui.Create("Panel", corps)
    droite:Dock(FILL)
    local terrain = lignesTerrain(d)
    local cache = {}
    -- Déroulé, terrain, note d'exercice. dessiner = false : mesure seulement. Renvoie la hauteur totale.
    local function colonne(w, regles, dessiner)
        local C = UI.Colors
        local montrer = dessiner ~= false
        if montrer then K.Texte(Limule.L("lbdh_entr.reco.poste.regles"), 15, 700, 0, 0, C.Text3) end
        local y0 = S(26)
        local hR = dessinerLignes(regles, S(16), y0 + S(14), w - S(32), false)
        local hC = hR + S(28)
        if montrer then
            K.Carte(0, y0, w, hC)
            dessinerLignes(regles, S(16), y0 + S(14), w - S(32))
        end
        local y1 = y0 + hC + S(18)
        local hT = S(28) + dessinerLignes(terrain, S(16), 0, w - S(32), false)
        if montrer then
            K.Texte(Limule.L("lbdh_entr.reco.poste.terrain"), 15, 700, 0, y1, C.Text3)
            K.Carte(0, y1 + S(26), w, hT)
            dessinerLignes(terrain, S(16), y1 + S(26) + S(14), w - S(32))
        end
        local yN = y1 + S(26) + hT + S(14)
        if montrer then UI.DrawIcon("info", S(8), yN + S(10), 15, C.Text3) end
        local hN = K.Paragraphe(Limule.L("lbdh_entr.reco.poste.note"), 15, 500, S(24), yN, w - S(24), C.Text3, montrer)
        return yN + hN
    end
    -- La fenêtre prend la hauteur du plus long déroulé (épreuve complète au niveau 3, souvent) : rien n'est coupé et
    -- elle ne change pas de taille quand on change de choix. Mesuré une fois par largeur de colonne.
    local hauteurBase = f.opts.hauteur
    droite.PerformLayout = function(_, w, h)
        if w < S(200) or h <= 0 or droite._mesureW == w then return end
        droite._mesureW = w
        local besoin = 0
        for m = 1, 3 do
            for n = 1, 3 do besoin = math.max(besoin, colonne(w, lignesRegles(m, n, d.unite, d), false)) end
        end
        local px1080 = S(1000) / 1000
        local voulue = math.max(hauteurBase, f.opts.hauteur + math.ceil((besoin - h) / px1080) + 4)
        if voulue ~= f.opts.hauteur then
            f.opts.hauteur = voulue
            f:InvalidateLayout()   -- différé : pas de mise en page du parent au milieu de celle de l'enfant
        end
    end
    droite.Paint = function(_, w, h)
        local cle = memo.mode * 10 + memo.niveau
        if cache.cle ~= cle then cache.cle, cache.lignes = cle, lignesRegles(memo.mode, memo.niveau, d.unite, d) end
        colonne(w, cache.lignes)
    end
    majLancer()
    return f
end

A.Net.Receive("reco.ouvrir", function(d)
    R.OuvrirPoste(d)
end)

