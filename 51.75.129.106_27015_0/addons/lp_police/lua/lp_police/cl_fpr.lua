-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_fpr.lua
--[[-------------------------------------------------------------------------
    lp_police : page FPR de la tablette (client) — v1.2
    Liste (actives / levées, recherche par nom, motif ou plaque), fiche détaillée
    (motif, conduite à tenir, signalement, véhicules, historique), émission,
    modification, contact signalé, observation, levée. Données du serveur (sv_fpr.lua).
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local T = LPPolice.TabletteUI
if not T or not T.Outils then return end
local U = LPPolice.UI
local C, S = U.C, U.S
local cfg = LPPolice.Config
local CF = cfg.FPR
local O = T.Outils

local function fpr(action, ecrire)
    net.Start("LPPolice.FPR")
        net.WriteUInt(action, 3)
        if ecrire then ecrire() end
    net.SendToServer()
end
LPPolice.FPRAction = fpr

local function niveau(n) return CF.Niveaux[n] or CF.Niveaux[1] end

-- bloc de texte : titre + lignes (hauteur calculée)
local function bloc(parent, titre, texte, couleur, vide)
    local P, LH = U.P, U.LH
    local l = vgui.Create("DPanel", parent)
    l:Dock(TOP)
    l:DockMargin(0, 0, S(6), S(10))
    l.Paint = function(self, w, h)
        O.carte(0, 0, w, h)
        H.Texte(titre, P.Label, S(16), S(14), C.Doux)
        local lignes = self.lignes or {}
        if #lignes == 0 then H.Texte(vide or "—", P.Texte, S(16), S(14) + LH.Label + S(6), C.Doux) end
        for i, t in ipairs(lignes) do H.Texte(t, P.Texte, S(16), S(14) + LH.Label + S(6) + (i - 1) * (LH.Texte + S(3)), couleur or C.Texte) end
    end
    l.PerformLayout = function(self, w)
        local t = isfunction(texte) and texte() or texte
        self.lignes = (t and t ~= "") and H.Lignes(t, P.Texte, w - S(32), 12) or {}
        self:SetTall(S(14) + LH.Label + S(6) + math.max(1, #self.lignes) * (LH.Texte + S(3)) + S(14))
    end
    return l
end

local function pageFPR(p)
    local P, LH = U.P, U.LH
    O.entete(p, "FPR", "Personnes recherchées · consultations tracées")
    local e = { filtre = "", levees = false }
    local gW = S(330)
    p.Paint = function(self, w) self.PaintEntete(w) end

    local function recharger() fpr(0, function() net.WriteString(e.filtre) net.WriteBool(e.levees) end) end

    local nouvelle = U.Bouton(p, "+ Nouvelle fiche", "primaire", function() p:Formulaire() end)
    local registre = U.Bouton(p, "Immatriculations", "secondaire", function()
        T.Aller("siv")
    end)
    local champ = U.Champ(p, "Nom, motif ou plaque…")
    champ:SetPos(0, S(58))
    champ.OnChange = function(self) self.attente = RealTime() + 0.45 end
    champ.Think = function(self)
        if self.attente and RealTime() > self.attente then
            self.attente = nil
            e.filtre = string.Trim(self:GetText())
            recharger()
        end
    end
    local onglets = vgui.Create("EditablePanel", p)
    onglets:SetPos(0, S(106))
    onglets:SetTall(S(32))
    for i, o in ipairs({ { false, "Actives" }, { true, "Levées" } }) do
        local b = vgui.Create("DButton", onglets)
        b:SetText("")
        b:Dock(LEFT) b:DockMargin(0, 0, S(6), 0)
        b:SetWide(H.Largeur(o[2], P.Gras) + S(30))
        b.v = 0
        b.Paint = function(self, w, h)
            self.v = U.Approche(self.v, e.levees == o[1] and 1 or (self:IsHovered() and 0.25 or 0), 14)
            H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, C.Blanc, self.v * 0.92))
            H.Texte(o[2], P.Gras, w / 2, (h - LH.Gras) / 2, H.Melange(C.Gris, { 17, 17, 17 }, self.v), 255, 1)
        end
        b.DoClick = function() e.levees = o[1] recharger() surface.PlaySound("ui/buttonclick.wav") end
    end
    local liste = U.Defilement(p)
    liste:SetPos(0, S(148))
    local droite = vgui.Create("EditablePanel", p)
    p.PerformLayout = function(self, w, h)
        nouvelle:SetPos(w - S(170), S(4))
        nouvelle:SetSize(S(170), S(38))
        registre:SetPos(w - S(350), S(4))
        registre:SetSize(S(170), S(38))
        champ:SetSize(gW, S(40))
        onglets:SetWide(gW)
        liste:SetSize(gW, h - S(148))
        droite:SetPos(gW + S(16), S(58))
        droite:SetSize(w - gW - S(16), h - S(58))
    end

    ---------------------------------------------------------------- liste
    local function remplir(d)
        liste:Clear()
        local choisi = T.donnees.fpr_fiche and T.donnees.fpr_fiche.id
        for i, f in ipairs(d.liste or {}) do
            local b = liste:Add("DButton")
            b:SetText("")
            b:Dock(TOP)
            b:SetTall(S(62))
            b:DockMargin(0, 0, S(6), S(6))
            b.v = 0
            U.Echelonner(b, i)
            b.Paint = function(self, w, h)
                local pr = U.Progression(self)
                local a, dx = 255 * pr, (1 - pr) * S(12)
                self.v = U.Approche(self.v, choisi == f.id and 1 or (self:IsHovered() and 0.4 or 0), 14)
                H.BoiteBord(dx, 0, w - dx, h, S(12), H.Melange(C.Carte, C.Actif, self.v), choisi == f.id and C.Bleu or C.Bord, a)
                H.Boite(dx + S(12), S(13), S(36), S(36), S(10), C.Actif, a)
                H.Texte(O.initiales(f.nom), P.Gras, dx + S(30), S(13) + (S(36) - LH.Gras) / 2, C.Gris, a, 1)
                H.Texte(H.Couper(f.nom, P.Gras, w - dx - S(160)), P.Gras, dx + S(58), S(12), C.Texte, a)
                H.Texte(H.Couper(f.motif, P.Petit, w - dx - S(70)), P.Petit, dx + S(58), S(12) + LH.Gras + S(4), C.Gris, a)
                local nv = niveau(f.niveau)
                U.Pastille(nv.nom, w - S(12) - H.Largeur(nv.nom, P.Label) - S(20), S(12), nv.fond, nv.texte, a)
            end
            b.DoClick = function() fpr(1, function() net.WriteUInt(f.id, 32) end) surface.PlaySound("ui/buttonclick.wav") end
        end
        if #(d.liste or {}) == 0 then
            local v = liste:Add("DPanel") v:Dock(TOP) v:SetTall(S(50))
            v.Paint = function() H.Texte(e.levees and "Aucune fiche levée." or "Aucune fiche active.", P.Texte, 0, S(14), C.Doux) end
        end
    end

    ---------------------------------------------------------------- fiche
    local function vide()
        droite:Clear()
        local v = vgui.Create("DPanel", droite)
        v:Dock(FILL)
        v.Paint = function(_, w, h)
            H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
            H.Icone("warning", w / 2, h / 2 - S(26), S(34), C.Doux)
            H.Texte("Choisis une fiche, ou « + Nouvelle fiche ».", P.Texte, w / 2, h / 2 + S(4), C.Gris, 255, 1)
        end
    end

    function p:Fiche(f)
        droite:Clear()
        local recu = RealTime()
        local nv = niveau(f.niveau)
        local active = f.etat == 1
        local haut = vgui.Create("EditablePanel", droite)
        haut:Dock(TOP)
        haut:SetTall(S(150))
        haut.Paint = function(_, w, h)
            local a = 255 * U.Sortie((RealTime() - recu) / 0.3)
            H.BoiteBord(0, 0, w, h, S(16), C.Carte, active and (f.niveau == 2 and C.Rouge or C.Bord) or C.Bord, a)
            H.Boite(S(18), S(18), S(70), S(84), S(12), C.Actif, a)
            H.Texte(O.initiales(f.nom), P.Grand, S(53), S(18) + (S(84) - LH.Grand) / 2, C.Gris, a, 1)
            local x = S(104)
            local px = x
            px = px + U.Pastille(f.numero, px, S(20), C.Champ, C.BleuC, a) + S(6)
            px = px + U.Pastille(nv.nom, px, S(20), nv.fond, nv.texte, a) + S(6)
            U.Pastille(active and "Active" or "Levée", px, S(20), active and C.VertF or C.Champ, active and C.VertC or C.Gris, a)
            H.Texte(H.Couper(f.nom, P.Grand, w - x - S(16)), P.Grand, x, S(46), C.Texte, a)
            local sous = f.perso > 0 and ("Né(e) le " .. (f.naissance or "?") .. (f.lieu and f.lieu ~= "" and (" à " .. f.lieu) or "") .. " · personnage #" .. f.perso
                .. (f.enLigne and " · en ville" or "")) or "Individu non identifié"
            H.Texte(H.Couper(sous, P.Petit, w - x - S(16)), P.Petit, x, S(46) + LH.Grand + S(4), C.Gris, a)
            if not active then
                H.Texte(H.Couper("Levée le " .. os.date("%d/%m à %H:%M", f.dl or os.time()) .. " par " .. f.levePar .. " : " .. f.leveMotif, P.Petit, w - S(36)),
                    P.Petit, S(18), h - S(28), C.Ambre, a)
            end
        end
        -- actions + saisie en ligne (contact, observation, levée)
        local barre = vgui.Create("EditablePanel", droite)
        barre:Dock(TOP)
        barre:DockMargin(0, S(10), 0, S(10))
        barre:SetTall(S(40))
        local saisie, valider, modeSaisie
        local function ouvrirSaisie(mode, indication)
            modeSaisie = mode
            saisie:SetVisible(true) valider:SetVisible(true)
            saisie:SetText("")
            saisie.indication = indication
            saisie:RequestFocus()
            barre:SetTall(S(88))
        end
        local x = 0
        local function bouton(texte, style, fn)
            local b = U.Bouton(barre, texte, style, fn)
            local bw = H.Largeur(texte, U.P.Bouton) + S(32)
            b:SetPos(x, 0)
            b:SetSize(bw, S(38))
            x = x + bw + S(8)
        end
        if active then
            bouton("Signaler un contact", "danger", function() ouvrirSaisie(4, "Où, quand, dans quelle direction ? (diffusé à tous les agents)") end)
            bouton("Observation", "neutre", function() ouvrirSaisie(3, "Ajoute une observation à la fiche") end)
            bouton("Modifier", "fantome", function() p:Formulaire(f) end)
            if f.peutLever then bouton("Lever la fiche", "fantome", function() ouvrirSaisie(5, "Motif de la levée (ex. interpellé, retrouvé)") end) end
        else
            barre.Paint = function(_, w, h) H.Texte("Fiche levée : lecture seule.", P.Petit, 0, (S(38) - LH.Petit) / 2, C.Doux) end
        end
        saisie = U.Champ(barre, "")
        saisie:SetVisible(false)
        valider = U.Bouton(barre, "Valider", "primaire", function()
            local t = string.Trim(saisie:GetText())
            if t == "" and modeSaisie ~= 5 then return end
            fpr(modeSaisie, function() net.WriteUInt(f.id, 32) net.WriteString(t) end)
            saisie:SetVisible(false) valider:SetVisible(false)
            barre:SetTall(S(40))
        end)
        valider:SetVisible(false)
        saisie.OnEnter = function() valider:DoClick() end
        barre.PerformLayout = function(self, w)
            saisie:SetPos(0, S(48))
            saisie:SetSize(w - S(130), S(38))
            valider:SetPos(w - S(120), S(48))
            valider:SetSize(S(120), S(38))
        end

        local defil = U.Defilement(droite)
        defil:Dock(FILL)
        local deux = vgui.Create("EditablePanel")
        deux:Dock(TOP)
        deux:DockMargin(0, 0, S(6), S(10))
        deux:SetTall(S(120))
        local motif = bloc(deux, "MOTIF", f.motif .. " — émise par " .. f.auteur .. " le " .. os.date("%d/%m à %H:%M", f.d or os.time()))
        local conduite = bloc(deux, "CONDUITE À TENIR", f.conduite, C.RougeC, "Aucune consigne particulière.")
        motif:Dock(NODOCK) conduite:Dock(NODOCK)
        deux.PerformLayout = function(self, w)
            local cw = (w - S(10)) / 2
            motif:SetPos(0, 0) motif:SetWide(cw)
            conduite:SetPos(cw + S(10), 0) conduite:SetWide(cw)
            motif:InvalidateLayout(true) conduite:InvalidateLayout(true)
            self:SetTall(math.max(motif:GetTall(), conduite:GetTall()))
        end
        defil:AddItem(deux)
        defil:AddItem(bloc(nil, "SIGNALEMENT ET OBSERVATIONS", f.signalement, nil, "Pas de signalement."))
        defil:AddItem(bloc(nil, "VÉHICULES LIÉS", f.vehicules, C.BleuC, "Aucun véhicule connu."))
        local hist = vgui.Create("DPanel")
        hist:Dock(TOP)
        hist:DockMargin(0, 0, S(6), S(10))
        hist:SetTall(S(50) + #(f.hist or {}) * (LH.Petit + S(8)))
        hist.Paint = function(_, w, h)
            O.carte(0, 0, w, h)
            H.Texte("HISTORIQUE DE LA FICHE", P.Label, S(16), S(14), C.Doux)
            local y = S(14) + LH.Label + S(8)
            for _, l in ipairs(f.hist or {}) do
                H.Texte(os.date("%d/%m %H:%M", l.d or 0), P.Petit, S(16), y, C.Doux)
                H.Texte(H.Couper(l.t, P.Petit, w - S(130)), P.Petit, S(110), y, C.Texte)
                y = y + LH.Petit + S(8)
            end
        end
        defil:AddItem(hist)
        local note = vgui.Create("DPanel")
        note:Dock(TOP)
        note:SetTall(S(26))
        note.Paint = function() H.Texte("Toute consultation de fiche est journalisée (agent, heure).", P.Petit, 0, S(4), C.Doux) end
        defil:AddItem(note)
    end

    ---------------------------------------------------------------- formulaire (nouvelle fiche ou modification)
    function p:Formulaire(f, prefill)
        droite:Clear()
        local modif = f ~= nil
        local form = { perso = prefill and prefill.perso or 0, nomPerso = prefill and prefill.nom or "", libre = false,
            niveau = f and f.niveau or 1 }
        self.formulaire = form
        local P2, LH2 = U.P, U.LH
        local cadre = vgui.Create("EditablePanel", droite)
        cadre:Dock(FILL)
        cadre.Paint = function(_, w, h)
            H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
            H.Texte(modif and ("Modifier " .. f.numero .. " · " .. f.nom) or "Nouvelle fiche", P2.Moyen, S(20), S(18), C.Texte)
            H.Texte("PERSONNE", P2.Label, S(20), S(58), C.Doux)
            H.Texte("NIVEAU", P2.Label, S(20), S(176), C.Doux)
            H.Texte("MOTIF", P2.Label, S(20), S(236), C.Doux)
            H.Texte("CONDUITE À TENIR", P2.Label, S(20), S(296), C.Doux)
            H.Texte("SIGNALEMENT (description, tenue, dernière position)", P2.Label, S(20), S(356), C.Doux)
            H.Texte("VÉHICULES LIÉS (plaque, modèle, couleur)", P2.Label, S(20), h - S(140), C.Doux)
        end
        -- personne : recherche dans les personnages, ou individu non identifié
        local choix = vgui.Create("EditablePanel", cadre)
        choix:SetPos(S(20), S(76))
        choix:SetTall(S(90))
        local rech, resultats, nomLibre, bascule
        if modif then
            choix.Paint = function(_, w) H.Texte(f.nom, P2.Gras, 0, S(8), C.Texte) end
        else
            rech = U.Champ(choix, "Chercher la personne (nom ou prénom)…")
            rech.OnChange = function(self) self.attente = RealTime() + 0.45 end
            rech.Think = function(self)
                if self.attente and RealTime() > self.attente then
                    self.attente = nil
                    local t = string.Trim(self:GetText())
                    if #t >= 2 then U.Requete(2, function() net.WriteString(t) end) end
                end
            end
            nomLibre = U.Champ(choix, "Individu non identifié : description courte (ex. « Homme au blouson rouge »)")
            nomLibre:SetVisible(false)
            bascule = U.Bouton(choix, "Non identifié", "fantome", function(b)
                form.libre = not form.libre
                b.texte = form.libre and "Personne connue" or "Non identifié"
                rech:SetVisible(not form.libre) nomLibre:SetVisible(form.libre)
                if IsValid(resultats) then resultats:SetVisible(not form.libre) end
            end)
            resultats = vgui.Create("EditablePanel", choix)
            resultats.Paint = function(_, w, h)
                if form.perso > 0 then
                    H.Texte("Sélection : " .. form.nomPerso .. "  (#" .. form.perso .. ")", P2.Gras, 0, h - LH2.Gras, C.VertC)
                end
            end
            choix.PerformLayout = function(self, w)
                rech:SetPos(0, 0) rech:SetSize(w - S(170), S(36))
                nomLibre:SetPos(0, 0) nomLibre:SetSize(w - S(170), S(36))
                bascule:SetPos(w - S(160), 0) bascule:SetSize(S(160), S(36))
                resultats:SetPos(0, S(42)) resultats:SetSize(w, S(46))
            end
            self.MajRecherche = function(d)
                if not IsValid(resultats) then return end
                resultats:Clear()
                local bx = 0
                for i, r in ipairs(d.resultats or {}) do
                    if i > 4 then break end
                    local b = U.Bouton(resultats, r.nom, "neutre", function()
                        form.perso, form.nomPerso = r.id, r.nom
                        resultats:Clear()
                    end)
                    local bw = H.Largeur(r.nom, U.P.Bouton) + S(28)
                    b:SetPos(bx, 0)
                    b:SetSize(bw, S(30))
                    bx = bx + bw + S(6)
                end
            end
        end
        -- niveau
        local niveaux = vgui.Create("EditablePanel", cadre)
        niveaux:SetPos(S(20), S(194))
        niveaux:SetSize(S(500), S(34))
        local nx = 0
        for i, d in ipairs(CF.Niveaux) do
            local b = vgui.Create("DButton", niveaux)
            b:SetText("")
            local bw = H.Largeur(d.nom, P2.Gras) + S(34)
            b:SetPos(nx, 0)
            b:SetSize(bw, S(32))
            nx = nx + bw + S(8)
            b.v = 0
            b.Paint = function(self, w, h)
                self.v = U.Approche(self.v, form.niveau == i and 1 or (self:IsHovered() and 0.3 or 0), 14)
                H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, d.fond, self.v))
                H.Texte(d.nom, P2.Gras, w / 2, (h - LH2.Gras) / 2, H.Melange(C.Gris, d.texte, self.v), 255, 1)
            end
            b.DoClick = function() form.niveau = i surface.PlaySound("ui/buttonclick.wav") end
        end
        local motif = U.Champ(cadre, "Ex. vol à main armée, bijouterie rue de Rivoli")
        local conduite = U.Champ(cadre, "Ex. interpeller · ne pas intervenir seul · prévenir le RAID")
        local signalement = U.Champ(cadre, "Homme, 1 m 80, veste en cuir noire…", true)
        local vehicules = U.Champ(cadre, "Ex. GH-552-TR · Golf noire (volée)")
        if modif then
            motif:SetText(f.motif) motif:SetEnabled(false)
            conduite:SetText(f.conduite or "") signalement:SetText(f.signalement or "") vehicules:SetText(f.vehicules or "")
        end
        local envoyer = U.Bouton(cadre, modif and "Enregistrer" or "Émettre la fiche", "danger", function()
            local M = CF.Max
            if modif then
                fpr(6, function()
                    net.WriteUInt(f.id, 32) net.WriteUInt(form.niveau, 2)
                    net.WriteString(string.sub(conduite:GetText(), 1, M.Conduite)) net.WriteString(string.sub(signalement:GetText(), 1, M.Signalement))
                    net.WriteString(string.sub(vehicules:GetText(), 1, M.Vehicules))
                end)
                return
            end
            local persoId = form.libre and 0 or form.perso
            local nom = form.libre and string.Trim(nomLibre:GetText()) or ""
            if persoId == 0 and nom == "" then return H.Notifier("Choisis la personne, ou décris l'individu non identifié.", 1) end
            if string.Trim(motif:GetText()) == "" then return H.Notifier("Indique le motif.", 1) end
            fpr(2, function()
                net.WriteUInt(persoId, 32) net.WriteString(string.sub(nom, 1, M.Nom)) net.WriteUInt(form.niveau, 2)
                net.WriteString(string.sub(motif:GetText(), 1, M.Motif)) net.WriteString(string.sub(conduite:GetText(), 1, M.Conduite))
                net.WriteString(string.sub(signalement:GetText(), 1, M.Signalement)) net.WriteString(string.sub(vehicules:GetText(), 1, M.Vehicules))
            end)
        end)
        local annuler = U.Bouton(cadre, "Annuler", "fantome", function()
            self.formulaire = nil
            if modif then self:Fiche(f) else vide() end
        end)
        cadre.PerformLayout = function(_, w, h)
            choix:SetWide(w - S(40))
            motif:SetPos(S(20), S(254)) motif:SetSize(w - S(40), S(36))
            conduite:SetPos(S(20), S(314)) conduite:SetSize(w - S(40), S(36))
            signalement:SetPos(S(20), S(374)) signalement:SetSize(w - S(40), math.max(S(60), h - S(140) - S(374) - S(12)))
            vehicules:SetPos(S(20), h - S(122)) vehicules:SetSize(w - S(40), S(36))
            envoyer:SetPos(w - S(20) - S(180), h - S(62)) envoyer:SetSize(S(180), S(40))
            annuler:SetPos(w - S(20) - S(180) - S(10) - S(120), h - S(62)) annuler:SetSize(S(120), S(40))
        end
    end

    p.Maj = function(self, typ)
        if typ == "fpr_liste" then remplir(T.donnees.fpr_liste)
        elseif typ == "fpr_fiche" then
            self.formulaire = nil
            self:Fiche(T.donnees.fpr_fiche)
            if T.donnees.fpr_liste then remplir(T.donnees.fpr_liste) end
        elseif typ == "fpr_maj" then recharger()
        elseif typ == "recherche" and self.formulaire and self.MajRecherche then self.MajRecherche(T.donnees.recherche) end
    end

    vide()
    recharger()
    if T.fprPrefill then
        local pf = T.fprPrefill
        T.fprPrefill = nil
        p:InvalidateLayout(true)
        p:Formulaire(nil, pf)
    elseif T.fprOuvrir then
        fpr(1, function() net.WriteUInt(T.fprOuvrir, 32) end)
        T.fprOuvrir = nil
    end
end

T.Constructeurs.fpr = pageFPR

