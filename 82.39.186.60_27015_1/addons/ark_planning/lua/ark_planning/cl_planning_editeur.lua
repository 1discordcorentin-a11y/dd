-- oink.industries
-- lua source: addons/ark_planning/lua/ark_planning/cl_planning_editeur.lua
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

-- Le remplissage du planning, au bureau.
--
--   Bureau du Kage    onglet « Planning » (droit « planning ») : toutes les
--                     categories, encre de nuit.
--   Bureau academie   onglet « PLANNING » (directeur et professeurs) : cours,
--                     examens et reunions, sur le papier de l'academie.
--
-- On clique une case vide pour y poser un evenement, un bloc pour le modifier
-- ou le retirer. La fiche se pose du cote oppose au jour choisi ; le bloc en
-- preparation se dessine dans la grille, rouge s'il chevauche un autre.
--
-- Le client previent (memes controles que le serveur, sh_planning.lua) ; le
-- serveur decide et revalide tout : droit, bureau a portee, textes, cases.

if not CLIENT then return end

local P = ARK_PLANNING
local G = P.Grille
local NET = P.NET

local FOND_FICHE = Color(23, 28, 37)
local FOND_CHAMP = Color(12, 15, 20)
local BORD_CHAMP = Color(52, 63, 82)

local editeur              -- le remplissage ouvert (un seul a la fois)

local function Papier()
    local A = ARK_ACADEMY
    local PAP = A and A.Papier
    if PAP and PAP.Charte and PAP.Charte() then return PAP end
    return nil
end

--- Les encres du remplissage : nuit (Kage) ou papier (academie).
local function Encres(PAP)
    local UI = ARK_UI
    if PAP then
        return { texte = PAP.ENCRE_FORT, label = PAP.ENCRE_PALE, pale = PAP.ENCRE_PALE, mort = PAP.ENCRE_MORTE,
                 accent = PAP.ROUGE, danger = PAP.ROUGE, ok = PAP.BLEU, ligne = PAP.ENCRE }
    end
    return { texte = G.TEXTE, label = G.GLACE, pale = G.MUET, mort = G.TERNE,
             accent = G.OR, danger = UI.DANGER, ok = G.GLACE_TXT, ligne = G.BLANC }
end

--- Un choix (jour, semaine) : encre rouge pleine sur le papier ; la nuit, un
--- fond clair encadre d'or. Rend la couleur du texte.
local function Choix(PAP, r, x, y, w, h)
    local UI = ARK_UI
    if PAP then
        UI.Draw(r, x, y, w, h, PAP.ROUGE)
        return PAP.PAPIER
    end
    UI.Draw(r, x, y, w, h, G.C(G.BLANC, 18))
    UI.Out(r, x, y, w, h, G.OR, 1)
    return G.TEXTE
end

--- Un champ de saisie. Papier : celui de l'academie (le clavier suit `host`).
--- Nuit : un champ a nous (le bureau du Kage garde deja le clavier).
local function Champ(parent, invite, max, PAP, host)
    local UI = ARK_UI
    local S = UI.S
    local e
    local boite
    if PAP and PAP.Champ then
        e = PAP.Champ(parent, invite, { host = host })
        boite = e
    else
        boite = vgui.Create("DPanel", parent)
        boite.Paint = function(self, w, h)
            local f = IsValid(self.Entree) and self.Entree.Focus or 0
            UI.Draw(S(8), 0, 0, w, h, FOND_CHAMP)
            UI.Out(S(8), 0, 0, w, h, G.Mix(BORD_CHAMP, G.GLACE, f), 1)
        end
        e = vgui.Create("DTextEntry", boite)
        boite.Entree = e
        e:Dock(FILL)
        e:DockMargin(S(12), S(2), S(10), S(2))
        e:SetFont(G.F("Corps"))
        e:SetPaintBackground(false)
        e:SetDrawLanguageID(false)
        e.Focus = 0
        e.Paint = function(self, w, h)
            self.Focus = UI.Approach(self.Focus, self:HasFocus() and 1 or 0, FrameTime(), 14)
            if not self:HasFocus() and (self:GetValue() or "") == "" then
                draw.SimpleText(invite, G.F("Corps"), 0, h * 0.5, G.TERNE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            self:DrawTextEntryText(G.TEXTE, G.C(G.GLACE, 90), G.TEXTE)
        end
    end
    -- au-dela de `max` caracteres, la touche ne s'ecrit pas (le serveur borne aussi)
    e.AllowInput = function(self)
        local n = P.Longueur(self:GetValue() or "")
        return n ~= nil and n >= max
    end
    return boite, e
end

local function Bouton(parent, texte, style, PAP, onClick)
    if PAP and PAP.Bouton then
        return PAP.Bouton(parent, texte, { style = style, h = 42, onClick = onClick })
    end
    return ARK_UI.Button(parent, texte, { style = style, h = 42, onClick = onClick })
end

--- La duree en clair : « 30 min », « 1 h », « 1 h 30 ».
local function Duree(cases)
    local m = cases * P.Pas
    local h = math.floor(m / 60)
    local r = m % 60
    if h == 0 then return r .. " min" end
    if r == 0 then return h .. " h" end
    return h .. " h " .. r
end

--- Ouvre le remplissage dans `parent` (il le remplit).
---   o.source  « kage » (o.faction) ou « academie » (o.bureau, o.host)
function P.OuvrirEditeur(parent, o)
    local UI = ARK_UI
    if not UI or not IsValid(parent) then return end
    local S = UI.S
    o = o or {}
    local PAP = (o.source == "academie") and Papier() or nil
    local E = Encres(PAP)

    local p = vgui.Create("EditablePanel", parent)
    p:Dock(FILL)
    p.O = o
    p.G = G.Nouvelle(PAP and "papier" or "nuit")
    p.Onglet = 0
    p.Masque = 0
    p.Legende = {}
    p.Segments = { { lib = "Cette semaine" }, { lib = "Semaine prochaine" } }
    p.Attente = "Un instant…"
    p.Minute = -1
    editeur = p

    local function EcrireSource()
        if o.source == "academie" then
            net.WriteUInt(P.SOURCE_ACADEMIE, 2)
            net.WriteEntity(o.bureau)
        else
            net.WriteUInt(P.SOURCE_KAGE, 2)
            net.WriteString(o.faction or "")
        end
    end

    net.Start(NET.DEMANDER)
    EcrireSource()
    net.SendToServer()

    -- ── La fiche ────────────────────────────────────────────────────────────

    local F = { ouverte = false }
    p.F = F
    local fiche = vgui.Create("EditablePanel", p)
    fiche:SetVisible(false)
    fiche:SetWide(S(340))
    fiche:DockPadding(S(20), S(16), S(20), S(16))
    fiche.Paint = function(self, w, h)
        if PAP then
            UI.Shadow(S(10), 0, 0, w, h, G.C(UI.SHADOW, 120), S(14), S(18))
            PAP.Feuille(0, 0, w, h)
        else
            UI.Shadow(S(12), 0, 0, w, h, G.C(UI.SHADOW, 220), S(22), S(28))
            UI.Draw(S(12), 0, 0, w, h, FOND_FICHE)
            UI.Out(S(12), 0, 0, w, h, G.C(G.BLANC, 18), 1)
        end
    end
    p.Fiche = fiche

    local hauteur = S(32)
    local function Rang(panneau, tall, marge)
        panneau:SetParent(fiche)
        panneau:Dock(TOP)
        panneau:SetTall(tall)
        panneau:DockMargin(0, marge or 0, 0, 0)
        hauteur = hauteur + tall + (marge or 0)
        return panneau
    end
    local function Etiquette(texte, marge)
        local l = vgui.Create("DPanel")
        l.Paint = function(_, w, h)
            draw.SimpleText(texte, UI.F("Tiny"), 0, h, E.label, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        end
        return Rang(l, S(18), marge or S(10))
    end

    -- l'entete de la fiche
    local entete = vgui.Create("DPanel")
    entete.Paint = function(_, w, h)
        draw.SimpleText(F.titre or "", G.F("Grand"), 0, h * 0.5, E.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    Rang(entete, S(34))
    local croix = vgui.Create("DButton", entete)
    croix:SetText("")
    croix:Dock(RIGHT)
    croix:SetWide(S(30))
    croix.Paint = function(self, w, h)
        draw.SimpleText("×", G.F("Grand"), w * 0.5, h * 0.5, self:IsHovered() and E.texte or E.mort,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    croix.DoClick = function() p:FermerFiche() end

    -- les categories permises, en pastilles
    p.Cats = {}
    Etiquette("CATÉGORIE")
    local cats = vgui.Create("DPanel")
    cats.Paint = function(self, w, h)
        local n = #p.Cats
        local cw = (w - S(8)) * 0.5
        local ch = S(28)
        for i = 1, n do
            local c = p.Cats[i]
            local cx = ((i - 1) % 2) * (cw + S(8))
            local cy = math.floor((i - 1) / 2) * (ch + S(5))
            local choisi = (F.cat == c.index)
            if choisi and PAP then
                UI.Draw(S(7), cx, cy, cw, ch, c.couleur)
                draw.SimpleText(c.nom, UI.F("Small"), cx + S(12), cy + ch * 0.5, c.encre, TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER)
            elseif choisi then
                -- la nuit : le choix encadre d'or, la couleur reste a sa pastille
                local encre = Choix(nil, S(7), cx, cy, cw, ch)
                UI.Draw(S(3), cx + S(10), cy + ch * 0.5 - S(5), S(10), S(10), c.couleur)
                draw.SimpleText(c.nom, UI.F("Small"), cx + S(28), cy + ch * 0.5, encre, TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER)
            else
                UI.Out(S(7), cx, cy, cw, ch, G.C(E.ligne, self.Survol == i and (PAP and 110 or 60) or (PAP and 50 or 22)), 1)
                UI.Draw(S(3), cx + S(10), cy + ch * 0.5 - S(5), S(10), S(10), c.couleur)
                draw.SimpleText(c.nom, UI.F("Small"), cx + S(28), cy + ch * 0.5, E.texte, TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER)
            end
        end
    end
    local function CatSous(self)
        local mx, my = self:CursorPos()
        local cw = (self:GetWide() - S(8)) * 0.5
        local col = mx > cw + S(4) and 1 or 0
        local rang = math.floor(my / (S(28) + S(5)))
        local i = rang * 2 + col + 1
        return p.Cats[i] and i or nil
    end
    cats.Think = function(self) self.Survol = self:IsHovered() and CatSous(self) or nil end
    cats.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT then return end
        local i = CatSous(self)
        if i then
            F.cat = p.Cats[i].index
            p:MajFiche()
        end
    end
    cats:SetCursor("hand")
    p.CatsPanneau = cats
    Rang(cats, S(28))

    Etiquette("TITRE")
    local boiteTitre, titre = Champ(fiche, "Examens Genin → Chunin", P.TitreMax, PAP, o.host)
    Rang(boiteTitre, S(38), S(4))
    Etiquette("DESCRIPTION")
    local boiteDesc, desc = Champ(fiche, "Facultative", P.DescMax, PAP, o.host)
    Rang(boiteDesc, S(38), S(4))

    -- le jour
    Etiquette("JOUR")
    local jours = vgui.Create("DPanel")
    jours.Paint = function(self, w, h)
        local jw = (w - S(4) * 6) / 7
        for j = 0, 6 do
            local x = math.floor(j * (jw + S(4)))
            local encre = E.texte
            if F.jour == j then
                encre = Choix(PAP, S(6), x, 0, math.floor(jw), h)
            else
                UI.Out(S(6), x, 0, math.floor(jw), h, G.C(E.ligne, self.Survol == j and (PAP and 110 or 60) or (PAP and 50 or 22)), 1)
            end
            draw.SimpleText(P.JOURS_COURTS[j + 1], UI.F("Tiny"), x + jw * 0.5, h * 0.5,
                encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    local function JourSous(self)
        local mx = self:CursorPos()
        local jw = (self:GetWide() - S(4) * 6) / 7
        local j = math.floor(mx / (jw + S(4)))
        return (j >= 0 and j <= 6) and j or nil
    end
    jours.Think = function(self) self.Survol = self:IsHovered() and JourSous(self) or nil end
    jours.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT then return end
        local j = JourSous(self)
        if j then
            F.jour = j
            p:MajFiche()
        end
    end
    jours:SetCursor("hand")
    Rang(jours, S(30), S(4))

    -- l'horaire : debut et duree, chacun avec ses fleches
    Etiquette("HORAIRE")
    local horaire = vgui.Create("DPanel")
    horaire.Paint = function(self, w, h)
        local dw = (w - S(10)) * 0.5
        for k = 0, 1 do
            local x = k * (dw + S(10))
            UI.Out(S(7), x, 0, dw, h, G.C(E.ligne, PAP and 50 or 22), 1)
            local sv = self.Survol
            draw.SimpleText("‹", G.F("Titre"), x + S(16), h * 0.5 - S(2),
                (sv == k * 2 + 1) and E.texte or E.mort, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("›", G.F("Titre"), x + dw - S(16), h * 0.5 - S(2),
                (sv == k * 2 + 2) and E.texte or E.mort, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(k == 0 and (F.debutTxt or "") or (F.dureeTxt or ""), G.F("Jour"),
                x + dw * 0.5, h * 0.5, E.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    local function FlecheSous(self)
        local mx = self:CursorPos()
        local dw = (self:GetWide() - S(10)) * 0.5
        local k = mx > dw + S(5) and 1 or 0
        local lx = mx - k * (dw + S(10))
        if lx >= 0 and lx <= S(34) then return k * 2 + 1 end
        if lx >= dw - S(34) and lx <= dw then return k * 2 + 2 end
        return nil
    end
    horaire.Think = function(self) self.Survol = self:IsHovered() and FlecheSous(self) or nil end
    horaire.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT then return end
        local z = FlecheSous(self)
        if not z then return end
        local fin = P.Debut + P.Cases * P.Pas
        if z == 1 then
            F.minute = math.max(P.Debut, F.minute - P.Pas)
        elseif z == 2 then
            F.minute = math.min(fin - P.Pas, F.minute + P.Pas)
            F.cases = math.min(F.cases, (fin - F.minute) / P.Pas)
        elseif z == 3 then
            F.cases = math.max(1, F.cases - 1)
        else
            F.cases = math.min(F.cases + 1, (fin - F.minute) / P.Pas)
        end
        surface.PlaySound("ui/buttonrollover.wav")
        p:MajFiche()
    end
    horaire:SetCursor("hand")
    Rang(horaire, S(38), S(4))

    -- le message (refus, conseil)
    local message = vgui.Create("DPanel")
    message.Paint = function(_, w, h)
        if F.msg then
            draw.SimpleText(F.msg, UI.F("Small"), 0, h * 0.5, F.msgOk and E.ok or E.danger,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    Rang(message, S(26), S(6))

    -- les boutons
    local rangee = vgui.Create("DPanel")
    rangee.Paint = function() end
    Rang(rangee, S(42), S(4))
    local enregistrer = Bouton(rangee, "ENREGISTRER", "primary", PAP, function() p:Envoyer(P.AJOUT) end)
    enregistrer:Dock(FILL)
    local retirer = Bouton(rangee, "RETIRER", "danger", PAP, function() p:Envoyer(P.RETRAIT) end)
    retirer:Dock(RIGHT)
    retirer:SetWide(S(120))
    retirer:DockMargin(S(8), 0, 0, 0)
    fiche:SetTall(hauteur)

    -- ── Les gestes ──────────────────────────────────────────────────────────

    --- Ouvre la fiche : `e` (evenement a modifier) ou `case` = { jour, minute }.
    function p:OuvrirFiche(e, jour, minute)
        F.ouverte = true
        F.msg, F.msgOk = nil, nil
        F.attente = false
        if e then
            F.id, F.titre = e.id, "Modifier l'événement"
            F.jour, F.minute, F.cases, F.cat = e.jour, e.minute, e.cases, e.cat
            titre:SetValue(e.titre)
            desc:SetValue(e.desc or "")
        else
            F.id, F.titre = nil, "Nouvel événement"
            F.jour, F.minute = jour, minute
            local fin = P.Debut + P.Cases * P.Pas
            F.cases = math.min(2, (fin - minute) / P.Pas)
            if not (F.cat and P.DansMasque(self.Masque, F.cat)) then F.cat = self.Cats[1] and self.Cats[1].index end
            titre:SetValue("")
            desc:SetValue("")
        end
        retirer:SetVisible(F.id ~= nil)
        enregistrer.Label = F.id and "ENREGISTRER" or "INSCRIRE"
        fiche:SetVisible(true)
        p:MajFiche()
        p:InvalidateLayout()
        surface.PlaySound("ui/buttonrollover.wav")
    end

    function p:FermerFiche()
        F.ouverte = false
        F.id = nil
        fiche:SetVisible(false)
        self.G.fantome = nil
    end

    --- Les textes de la fiche et le bloc en preparation.
    function p:MajFiche()
        if not F.ouverte then return end
        F.debutTxt = P.Heure(F.minute)
        F.dureeTxt = Duree(F.cases) .. "  ·  " .. P.Heure(F.minute + F.cases * P.Pas)
        local fa = self.G.fantome or {}
        fa.jour, fa.minute, fa.cases, fa.cat = F.jour, F.minute, F.cases, F.cat
        -- pendant l'envoi, les donnees nouvelles contiennent deja l'evenement
        -- inscrit : il chevaucherait sa propre preparation
        fa.gene = not F.attente and P.Chevauche(self.G.liste, F, F.id) ~= nil
        self.G.fantome = fa
        if fa.gene then
            F.msg, F.msgOk = "Ce créneau chevauche un autre.", false
        elseif F.msg == "Ce créneau chevauche un autre." then
            F.msg = nil
        end
        self:InvalidateLayout()
    end

    --- Envoie l'ecriture. `action` : P.AJOUT (ajout ou modification) ou P.RETRAIT.
    function p:Envoyer(action)
        if not F.ouverte or F.attente or not self.D then return end
        local e = {
            jour = F.jour, minute = F.minute, cases = F.cases, cat = F.cat,
            titre = P.Nettoyer(titre:GetValue()), desc = P.Nettoyer(desc:GetValue()),
        }
        if action ~= P.RETRAIT then
            action = F.id and P.MODIF or P.AJOUT
            local raison = P.Valider(e)
            if not raison and not P.DansMasque(self.Masque, e.cat) then raison = "Catégorie réservée au bureau du Kage." end
            if not raison and P.Chevauche(self.G.liste, e, F.id) then raison = "Ce créneau chevauche un autre." end
            if not raison then
                local _, fin = P.Bornes(self.G.semaine, e)
                if fin <= P.Locale() then raison = "Ce créneau est déjà passé." end
            end
            if raison then
                F.msg, F.msgOk = raison, false
                surface.PlaySound("common/wpn_denyselect.wav")
                return
            end
        elseif not F.id then
            return
        end
        F.attente = true
        F.msg, F.msgOk = "Un instant…", true
        net.Start(NET.EDITER)
        EcrireSource()
        net.WriteUInt(action, 2)
        net.WriteUInt(F.id or 0, 32)
        net.WriteUInt(self.Onglet, 1)
        net.WriteUInt(e.jour or 0, 3)
        net.WriteUInt(e.minute or 0, 11)
        net.WriteUInt(e.cases or 0, 5)
        net.WriteUInt(e.cat or 0, 4)
        net.WriteString(e.titre)
        net.WriteString(e.desc)
        net.SendToServer()
    end

    --- La reponse du serveur.
    function p:Retour(ok, msg)
        F.attente = false
        if ok then
            F.msg, F.msgOk = nil, nil
            p:FermerFiche()
            self.Notice, self.NoticeOk, self.NoticeT = msg, true, RealTime()
        elseif not self.D then
            self.Attente = msg ~= "" and msg or "Accès refusé."
        elseif F.ouverte then
            F.msg, F.msgOk = msg, false
        else
            self.Notice, self.NoticeOk, self.NoticeT = msg, false, RealTime()
        end
    end

    --- Les donnees du village (a l'ouverture, puis a chaque ecriture).
    function p:Donnees(d, masque)
        self.D = d
        if masque then
            self.Masque = masque
            self.Cats = {}
            for i, c in ipairs(P.Categories) do
                if P.DansMasque(masque, i) then
                    local col = c.couleur
                    self.Cats[#self.Cats + 1] = {
                        index = i, nom = c.nom, couleur = col,
                        encre = (col.r * 0.299 + col.g * 0.587 + col.b * 0.114) > 150 and G.ENCRE or G.CLAIR,
                    }
                end
            end
            local rangs = math.ceil(#self.Cats / 2)
            local avant = self.CatsPanneau:GetTall()
            local apres = rangs * S(28) + (rangs - 1) * S(5)
            self.CatsPanneau:SetTall(apres)
            fiche:SetTall(fiche:GetTall() + apres - avant)
        end
        self.Attente = nil
        -- l'evenement en cours de modification a disparu : la fiche se ferme
        if F.ouverte and F.id then
            local la = false
            for _, e in ipairs(d.semaines[self.Onglet] or {}) do
                if e.id == F.id then la = true break end
            end
            if not la then self:FermerFiche() end
        end
        self:Disposer()
    end

    function p:Disposer()
        if not self.D then return end
        local w, h = self:GetSize()
        if w <= 0 or h <= 0 then return end
        -- la barre du haut : semaines, periode
        surface.SetFont(G.F("Bouton"))
        local x = 0
        for i = 1, 2 do
            local sg = self.Segments[i]
            sg.w = surface.GetTextSize(sg.lib) + S(30)
            sg.x, sg.y, sg.h = x + S(4), S(4), S(36)
            x = x + sg.w
        end
        self.SegCadre = { 0, 0, x + S(8), S(44) }
        local sem = self.D.semaine + 7 * self.Onglet
        self.Periode = "Semaine " .. P.Periode(sem)
        -- la grille
        local g = self.G
        g.semaine = sem
        g.liste = self.D.semaines[self.Onglet] or {}
        G.Disposer(g, 0, S(60), w, h - S(60) - S(34))
        local lw = G.DisposerLegende(self.Legende, 0, 0)
        G.DisposerLegende(self.Legende, math.floor((w - lw) * 0.5), h - S(14))
        self.Minute = -1
        if F.ouverte then self:MajFiche() end
    end

    function p:PerformLayout(w, h)
        if IsValid(self.Ajouter) then
            self.Ajouter:SetPos(w - self.Ajouter:GetWide(), S(1))
        end
        if self.D and (self.LargeurVue ~= w or self.HauteurVue ~= h) then
            self.LargeurVue, self.HauteurVue = w, h
            self:Disposer()
        end
        if F.ouverte and self.G.colW then
            local g = self.G
            local fw = fiche:GetWide()
            local droite = (F.jour or 0) <= 3
            local fx = droite and (g.x + g.w - fw - S(8)) or (g.x + g.colH + S(8))
            local fy = math.min(g.y + S(6), h - fiche:GetTall() - S(4))
            fiche:SetPos(math.floor(fx), math.max(0, math.floor(fy)))
        end
    end

    function p:Semaine(k)
        if k == self.Onglet or k < 0 or k > 1 then return end
        self.Onglet = k
        self:FermerFiche()
        self:Disposer()
        surface.PlaySound("ui/buttonrollover.wav")
    end

    -- « + AJOUTER » : la fiche s'ouvre sur ce soir (ou le lundi), a 20:00.
    local ajouter = Bouton(p, "+ AJOUTER", "primary", PAP, function()
        if not p.D then return end
        local _, jour = P.Instant(P.Locale())
        local j = (p.Onglet == 0 and p.G.auj) and jour or 0
        p:OuvrirFiche(nil, j, 20 * 60)
    end)
    ajouter:SetWide(S(150))
    p.Ajouter = ajouter

    function p:OnMousePressed(mc)
        if mc ~= MOUSE_LEFT or not self.D then return end
        local mx, my = self:CursorPos()
        for i = 1, 2 do
            local sg = self.Segments[i]
            if sg.x and mx >= sg.x and mx <= sg.x + sg.w and my >= sg.y and my <= sg.y + sg.h then
                self:Semaine(i - 1)
                return
            end
        end
        local b = G.BlocSous(self.G, mx, my)
        if b then
            if P.DansMasque(self.Masque, b.e.cat) then
                self:OuvrirFiche(b.e)
            else
                self:FermerFiche()
                self.Choisi = b.e.id
                self.Notice, self.NoticeOk, self.NoticeT = "Réservé au bureau du Kage.", false, RealTime()
            end
            return
        end
        local j, minute = G.CaseSous(self.G, mx, my)
        if j then
            self.Choisi = nil
            self:OuvrirFiche(nil, j, minute)
        end
    end

    function p:OnRemove()
        if editeur == self then editeur = nil end
    end

    function p:Think()
        if not self.D then return end
        local locale = P.Locale()
        local minute = math.floor(locale / 60)
        if minute ~= self.Minute then
            self.Minute = minute
            G.Temps(self.G, locale)
        end
        local mx, my = self:CursorPos()
        local b = G.BlocSous(self.G, mx, my)
        self.Survol = b
        local main = b ~= nil or (G.CaseSous(self.G, mx, my) ~= nil)
        if not main then
            for i = 1, 2 do
                local sg = self.Segments[i]
                if sg.x and mx >= sg.x and mx <= sg.x + sg.w and my >= sg.y and my <= sg.y + sg.h then main = true end
            end
        end
        if main ~= self.Main then
            self.Main = main
            self:SetCursor(main and "hand" or "arrow")
        end
        if self.Notice and RealTime() - self.NoticeT > 4 then self.Notice = nil end
    end

    function p:Paint(w, h)
        if not self.D then
            draw.SimpleText(self.Attente or "", G.F("Corps"), w * 0.5, h * 0.45, E.mort,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            return
        end
        -- les semaines
        local sc = self.SegCadre
        if not PAP then
            UI.Draw(S(12), sc[1], sc[2], sc[3], sc[4], G.C(G.BLANC, 6))
        end
        UI.Out(S(12), sc[1], sc[2], sc[3], sc[4], G.C(E.ligne, PAP and 70 or 16), 1)
        for i = 1, 2 do
            local sg = self.Segments[i]
            local encre = E.pale
            if i - 1 == self.Onglet then encre = Choix(PAP, S(9), sg.x, sg.y, sg.w, sg.h) end
            draw.SimpleText(sg.lib, G.F("Bouton"), sg.x + sg.w * 0.5, sg.y + sg.h * 0.5,
                encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        draw.SimpleText(self.Notice or self.Periode, UI.F("Small"), sc[1] + sc[3] + S(18), sc[2] + sc[4] * 0.5,
            self.Notice and (self.NoticeOk and E.ok or E.danger) or E.pale, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        G.Dessiner(self.G, 1, self.Survol, F.id or self.Choisi, nil)
        G.DessinerLegende(self.Legende, 1, self.G.pal)
    end

    return p
end

-- Les donnees arrivent (cl_planning.lua les recoit et les passe ici).
function P.EditeurRecu(d)
    if not IsValid(editeur) then return end
    local o = editeur.O
    if o.source == "kage" and o.faction ~= d.village then return end
    editeur:Donnees(d, d.masque)
end

function P.EditeurMaj(d)
    if not IsValid(editeur) or not editeur.D or editeur.D.village ~= d.village then return end
    editeur:Donnees(d, nil)
end

net.Receive(NET.RETOUR, function()
    local ok = net.ReadBool()
    local msg = net.ReadString()
    if IsValid(editeur) then
        editeur:Retour(ok, msg)
    elseif msg ~= "" and ARK_SendNotification then
        ARK_SendNotification("Planning", msg, ok and "success" or "error")
    end
end)

-- L'onglet « Planning » du bureau du Kage (cl_village_ui.lua l'appelle).
function _G.ShowPlanningView(content, faction)
    return P.OuvrirEditeur(content, { source = "kage", faction = faction })
end

