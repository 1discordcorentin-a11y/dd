-- oink.industries
-- lua source: addons/lp_presse/lua/lp_presse/cl_redaction.lua
--[[-------------------------------------------------------------------------
    lp_presse : client — fenêtre « Liberty Info » (!presse, touche R avec la caméra, bouton de l'appli)
    Onglets : À la une (articles + lecture) · Directs · et pour les journalistes : Écrire · Flash info · Sujets
---------------------------------------------------------------------------]]
local P = LPPresse
local cfg = P.Config
local CA, OP = cfg.Article, P.OP
local C, S = P.C, P.S
local floor, min, max, Clamp = math.floor, math.min, math.max, math.Clamp

local fen
local function bouton(parent, texte, couleur, fn, police)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.Texte, b.Couleur, b.Actif = texte, couleur or C.Carte2, true
    b.Paint = function(self, w, h)
        local c = self.Couleur
        if self:IsHovered() and self.Actif then c = Color(min(255, c.r + 16), min(255, c.g + 16), min(255, c.b + 16)) end
        draw.RoundedBox(S(8), 0, 0, w, h, self.Actif and c or C.Carte)
        draw.SimpleText(isfunction(self.Texte) and self.Texte() or self.Texte, police or "LPPresse.TexteG", w / 2, h / 2,
            self.Actif and (self.Couleur == C.Or and C.Fond or C.Texte) or C.Doux, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function(self) if self.Actif and fn then surface.PlaySound("ui/buttonclick.wav") fn(self) end end
    return b
end

local function champ(parent, indication, multi)
    local e = vgui.Create("DTextEntry", parent)
    e:SetFont("LPPresse.Texte")
    e:SetMultiline(multi == true)
    e:SetPlaceholderText(indication)
    e:SetPaintBackground(false)
    e.Paint = function(self, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, self:HasFocus() and C.Or or C.Ligne)
        draw.RoundedBox(S(8)-1, 1, 1, w-2, h-2, C.Carte)
        self:DrawTextEntryText(C.Texte, C.Ligne, C.Or)
        if self:GetValue() == "" and not self:HasFocus() then draw.SimpleText(indication, "LPPresse.Texte", S(8), S(6), C.Doux) end
    end
    return e
end

local function compteur(e) return utf8.len(e:GetValue()) or #e:GetValue() end

---------------------------------------------------------------- onglets
local ONGLETS = {}

-- À la une : liste à gauche, lecture à droite
ONGLETS.une = { nom = "À la une", Construire = function(p)
    local w, h = p:GetWide(), p:GetTall()
    local liste = vgui.Create("DScrollPanel", p)
    if LPHud and LPHud.StyliserListe then LPHud.StyliserListe(liste) end
    liste:SetPos(0, 0)
    liste:SetSize(S(330), h)
    local lecture = vgui.Create("DScrollPanel", p)
    if LPHud and LPHud.StyliserListe then LPHud.StyliserListe(lecture) end
    lecture:SetPos(S(346), 0)
    lecture:SetSize(w - S(346), h)
    local choisi
    local function lire(a)
        choisi = a
        lecture:Clear()
        local zone = vgui.Create("DPanel", lecture)
        zone:Dock(TOP)
        zone:SetTall(h)
        zone.Paint = function(self, zw)
            local c = cfg.Categories[a.cat] or cfg.Categories[1]
            local corps = P.Corps[a.id]
            if self.cleCache ~= (corps and corps.texte or "") .. zw then      -- découpe faite une fois, pas à chaque image
                self.cleCache = (corps and corps.texte or "") .. zw
                self.lTitre = P.Lignes(a.titre, "LPPresse.Titre", zw - S(20), 3)
                self.lChapo = a.chapo ~= "" and P.Lignes(a.chapo, "LPPresse.Moyen", zw - S(20)) or {}
                self.lCorps = corps and P.Lignes(corps.texte, "LPPresse.Lecture", zw - S(20)) or {}
            end
            draw.SimpleText(c.nom:upper(), "LPPresse.Badge", S(4), S(4), Color(c.couleur[1], c.couleur[2], c.couleur[3]))
            local y = S(24)
            for _, l in ipairs(self.lTitre) do draw.SimpleText(l, "LPPresse.Titre", S(2), y, C.Texte) y = y + S(32) end
            draw.SimpleText("Par " .. a.auteur .. " · " .. P.Quand(a.publie) .. " · " .. a.vues .. " lecture" .. (a.vues > 1 and "s" or ""), "LPPresse.Petit", S(4), y + S(4), C.Gris)
            y = y + S(34)
            if #self.lChapo > 0 then
                for _, l in ipairs(self.lChapo) do draw.SimpleText(l, "LPPresse.Moyen", S(4), y, C.Texte) y = y + S(24) end
                y = y + S(12)
            end
            if not corps then draw.SimpleText("Chargement…", "LPPresse.Texte", S(4), y, C.Gris) return end
            for _, l in ipairs(self.lCorps) do
                draw.SimpleText(l, "LPPresse.Lecture", S(4), y, corps.ok and Color(214, 218, 226) or C.Ambre)
                y = y + S(26)
            end
            if self:GetTall() ~= y + S(60) then self:SetTall(y + S(60)) end
            if IsValid(self.retirer) then self.retirer:SetPos(S(4), y + S(14)) self.retirer:SetVisible(corps.retirer == true) end
        end
        zone.retirer = bouton(zone, "Retirer l'article", C.RougeF, function(b)
            if not b.confirme then b.confirme = true b.Texte = "Confirmer le retrait" return end
            P.Action(OP.RETIRER, function() net.WriteUInt(a.id, 32) end)
            timer.Simple(0.6, P.DemanderListe)
        end)
        zone.retirer:SetSize(S(190), S(34))
        zone.retirer:SetVisible(false)
        if not P.Corps[a.id] then P.Lire(a.id) end
    end
    local function remplir()
        liste:Clear()
        if #P.Liste == 0 then
            local v = vgui.Create("DPanel", liste)
            v:Dock(TOP) v:SetTall(S(80))
            v.Paint = function() draw.SimpleText("Aucun article pour le moment.", "LPPresse.Texte", S(10), S(20), C.Gris) end
            return
        end
        for _, a in ipairs(P.Liste) do
            local b = vgui.Create("DButton", liste)
            b:SetText("")
            b:Dock(TOP)
            b:DockMargin(0, 0, S(8), S(8))
            local lignes = P.Lignes(a.titre, "LPPresse.Moyen", S(290), 3)
            b:SetTall(S(46) + #lignes * S(22))
            b.Paint = function(self, bw, bh)
                draw.RoundedBox(S(10), 0, 0, bw, bh, (choisi == a) and C.Carte2 or (self:IsHovered() and Color(19, 30, 54) or C.Carte))
                local c = cfg.Categories[a.cat] or cfg.Categories[1]
                draw.RoundedBox(S(2), 0, S(12), S(4), bh - S(24), Color(c.couleur[1], c.couleur[2], c.couleur[3]))
                draw.SimpleText(c.nom:upper() .. " · " .. P.Quand(a.publie), "LPPresse.Badge", S(14), S(10), C.Gris)
                local y = S(28)
                for _, l in ipairs(lignes) do draw.SimpleText(l, "LPPresse.Moyen", S(14), y, C.Texte) y = y + S(22) end
            end
            b.DoClick = function() lire(a) end
        end
        if not choisi and P.Liste[1] then lire(P.Liste[1]) end
    end
    remplir()
    hook.Add("LPPresse_Liste", p, function() choisi = nil remplir() end)
    P.DemanderListe()
end }

-- Directs en cours
ONGLETS.directs = { nom = "Directs", Construire = function(p)
    local w, h = p:GetWide(), p:GetTall()
    local zone = vgui.Create("DPanel", p)
    zone:SetPos(0, 0)
    zone:SetSize(w, h)
    zone.Paint = function(self, zw, zh)
        local l = P.DirectsEnCours()
        if #l == 0 then draw.SimpleText("Aucun direct en ce moment.", "LPPresse.Moyen", S(6), S(10), C.Gris) end
    end
    local boutons = {}
    zone.Think = function(self)
        local l = P.DirectsEnCours()
        if #l == #boutons then return end
        for _, b in ipairs(boutons) do b:Remove() end
        boutons = {}
        for i, j in ipairs(l) do
            local b = vgui.Create("DButton", zone)
            b:SetText("")
            b:SetPos(0, (i - 1) * S(96))
            b:SetSize(w, S(86))
            b.Paint = function(self, bw, bh)
                if not IsValid(j) then return end
                draw.RoundedBox(S(10), 0, 0, bw, bh, self:IsHovered() and C.Carte2 or C.Carte)
                draw.RoundedBox(S(6), S(16), S(18), S(12), S(12), C.Rouge)
                draw.SimpleText("EN DIRECT", "LPPresse.Badge", S(36), S(18), C.Rouge)
                draw.SimpleText(j:GetNW2String("lpp_titre", ""), "LPPresse.Grand", S(16), S(38), C.Texte)
                local n = j:GetNW2Int("lpp_spect", 0)
                draw.SimpleText(P.Duree(CurTime() - j:GetNW2Float("lpp_debut", CurTime())) .. " · " .. n .. " spectateur" .. (n > 1 and "s" or ""),
                    "LPPresse.Petit", bw - S(16), S(18), C.Gris, TEXT_ALIGN_RIGHT)
                draw.SimpleText("Regarder ›", "LPPresse.TexteG", bw - S(16), S(50), C.Blanc, TEXT_ALIGN_RIGHT)
            end
            b.DoClick = function()
                if j == LocalPlayer() then return notification.AddLegacy("C'est ton direct.", NOTIFY_HINT, 3) end
                P.Regarder(j)
                if IsValid(fen) then fen:Remove() end
                timer.Simple(0.3, function() if P.JRegarde() then P.PleinEcran() end end)
            end
            boutons[#boutons + 1] = b
        end
    end
end }

-- Écrire un article (journalistes)
ONGLETS.ecrire = { nom = "Écrire", journaliste = true, Construire = function(p)
    local w = p:GetWide()
    p.cat = p.cat or 1
    local x = 0
    for i, c in ipairs(cfg.Categories) do
        surface.SetFont("LPPresse.Petit")
        local bw = surface.GetTextSize(c.nom) + S(26)
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(x, 0)
        b:SetSize(bw, S(30))
        local col = Color(c.couleur[1], c.couleur[2], c.couleur[3])
        b.Paint = function(self, cw, ch)
            draw.RoundedBox(ch / 2, 0, 0, cw, ch, p.cat == i and col or C.Carte)
            draw.SimpleText(c.nom, "LPPresse.Petit", cw / 2, ch / 2, p.cat == i and C.Blanc or C.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() p.cat = i end
        x = x + bw + S(6)
    end
    local titre = champ(p, "Titre (" .. CA.TitreMin .. " à " .. CA.TitreMax .. " caractères)")
    titre:SetPos(0, S(42)) titre:SetSize(w, S(38))
    titre:SetFont("LPPresse.Moyen")
    local chapo = champ(p, "Chapô : une ou deux phrases qui résument l'article (facultatif)", true)
    chapo:SetPos(0, S(88)) chapo:SetSize(w, S(58))
    local corps = champ(p, "Ton article…", true)
    corps:SetPos(0, S(154)) corps:SetSize(w, p:GetTall() - S(154) - S(56))
    local info = vgui.Create("DPanel", p)
    info:SetPos(0, p:GetTall() - S(44)) info:SetSize(w - S(220), S(40))
    info.Paint = function()
        local nt, nc, nb = compteur(titre), compteur(chapo), compteur(corps)
        draw.SimpleText(string.format("Titre %d/%d · Chapô %d/%d · Texte %d/%d", nt, CA.TitreMax, nc, CA.ChapoMax, nb, CA.CorpsMax),
            "LPPresse.Petit", 0, S(4), (nt > CA.TitreMax or nc > CA.ChapoMax or nb > CA.CorpsMax) and C.Rouge or C.Gris)
        draw.SimpleText("Publié tout de suite dans l'appli et sur Discord. Le staff peut le retirer.", "LPPresse.Petit", 0, S(22), C.Doux)
    end
    local pub = bouton(p, "Publier l'article", C.Or, function(b)
        b.Actif = false
        P.Action(OP.PUBLIER, function()
            net.WriteUInt(p.cat, 3) net.WriteString(titre:GetValue()) net.WriteString(chapo:GetValue()) net.WriteString(corps:GetValue())
        end)
        timer.Simple(3, function() if IsValid(b) then b.Actif = true end end)
    end)
    pub:SetPos(w - S(210), p:GetTall() - S(44)) pub:SetSize(S(210), S(40))
    hook.Add("LPPresse_Redaction", p, function(_, ok)
        if ok and IsValid(titre) then titre:SetValue("") chapo:SetValue("") corps:SetValue("") P.DemanderListe() end
    end)
end }

-- Flash info
ONGLETS.flash = { nom = "Flash info", journaliste = true, Construire = function(p)
    local w = p:GetWide()
    local z = vgui.Create("DPanel", p)
    z:SetPos(0, 0) z:SetSize(w, S(90))
    z.Paint = function()
        draw.SimpleText("Un bandeau rouge en haut de l'écran de TOUS les joueurs pendant " .. cfg.Flash.Duree .. " s.", "LPPresse.Texte", 0, S(4), C.Texte)
        draw.SimpleText(string.format("Au plus un flash toutes les %d min sur le serveur, et un toutes les %d min par journaliste.",
            cfg.Flash.DelaiGlobal / 60, cfg.Flash.DelaiJournaliste / 60), "LPPresse.Petit", 0, S(30), C.Gris)
        draw.SimpleText("À réserver aux vraies nouvelles : braquage en cours, résultat d'élection, incendie…", "LPPresse.Petit", 0, S(50), C.Gris)
    end
    local e = champ(p, "Ex. : Prise d'otages en cours à la banque centrale")
    e:SetPos(0, S(96)) e:SetSize(w, S(40))
    e:SetFont("LPPresse.Moyen")
    local n = vgui.Create("DPanel", p)
    n:SetPos(0, S(142)) n:SetSize(w, S(20))
    n.Paint = function() draw.SimpleText(compteur(e) .. " / " .. cfg.Flash.Max, "LPPresse.Petit", 0, 0, compteur(e) > cfg.Flash.Max and C.Rouge or C.Gris) end
    local b = bouton(p, "Diffuser le flash", C.Or, function(bt)
        bt.Actif = false
        P.Action(OP.FLASH, function() net.WriteString(e:GetValue()) end)
        timer.Simple(3, function() if IsValid(bt) then bt.Actif = true end end)
    end)
    b:SetPos(0, S(170)) b:SetSize(S(240), S(40))
    hook.Add("LPPresse_Redaction", p, function(_, ok) if ok and IsValid(e) then e:SetValue("") end end)
end }

-- Sujets à couvrir
ONGLETS.sujets = { nom = "Sujets", journaliste = true, Construire = function(p)
    local w = p:GetWide()
    P.Action(OP.SUJETS)
    local z = vgui.Create("DPanel", p)
    z:SetPos(0, 0) z:SetSize(w, p:GetTall())
    z.Paint = function(self, zw)
        draw.SimpleText(string.format("Rends-toi sur place et filme en direct %d s à moins de %d m : %d € par sujet (plafond %d €/h avec l'audience et les lectures).",
            cfg.Sujets.Temps, math.Round(cfg.Sujets.Rayon * 0.0254), cfg.Paie.Sujet, cfg.Paie.PlafondHeure), "LPPresse.Petit", 0, 0, C.Gris)
        draw.SimpleText("Les sujets arrivent " .. math.floor(cfg.Sujets.Retard / 60) .. " min après l'appel à la police ou aux pompiers ; le lieu est approximatif (repère LI à l'écran).",
            "LPPresse.Petit", 0, S(18), C.Doux)
        local y = S(48)
        if #P.SujetsCl == 0 then draw.SimpleText("Aucun sujet pour le moment.", "LPPresse.Moyen", 0, y, C.Gris) return end
        local pos = LocalPlayer():GetPos()
        for _, s in ipairs(P.SujetsCl) do
            draw.RoundedBox(S(10), 0, y, zw, S(62), C.Carte)
            draw.RoundedBox(S(2), 0, y + S(12), S(4), S(38), s.paye and C.Vert or C.Rouge)
            draw.SimpleText(s.titre, "LPPresse.Moyen", S(16), y + S(10), C.Texte)
            local age = s.age + math.floor(CurTime() - s.recu)
            draw.SimpleText(string.format("il y a %d min · à %d m · %d €", math.floor(age / 60), math.Round(pos:Distance(s.pos) * 0.0254), s.prime),
                "LPPresse.Petit", S(16), y + S(36), C.Gris)
            draw.SimpleText(s.paye and "Couvert ✓" or (s.couvert .. " / " .. cfg.Sujets.Temps .. " s"), "LPPresse.TexteG", zw - S(16), y + S(20),
                s.paye and C.Vert or C.Texte, TEXT_ALIGN_RIGHT)
            y = y + S(70)
        end
    end
end }

local ORDRE = { "une", "directs", "ecrire", "flash", "sujets" }

---------------------------------------------------------------- fenêtre
function P.OuvrirRedaction(onglet)
    if IsValid(fen) then fen:Remove() end
    local W, H = min(ScrW() - S(60), S(1080)), min(ScrH() - S(60), S(700))
    fen = vgui.Create("DFrame")
    fen:SetSize(W, H)
    fen:Center()
    fen:SetTitle("")
    fen:ShowCloseButton(false)
    fen:MakePopup()
    fen:SetAlpha(0)
    fen:AlphaTo(255, 0.15)
    fen.Paint = function(self, w, h)
        draw.RoundedBox(S(14), 0, 0, w, h, C.Fond)
        P.Logo(S(22), S(20), S(30))
        draw.SimpleText(P.EstJournaliste(LocalPlayer()) and "Rédaction" or "L'info de Liberty Paris", "LPPresse.Petit", S(22), S(58), C.Gris)
    end
    local fermer = bouton(fen, "✕", C.Carte, function() fen:Remove() end)
    fermer:SetPos(W - S(52), S(18)) fermer:SetSize(S(34), S(34))

    local contenu = vgui.Create("DPanel", fen)
    contenu:SetPos(S(22), S(132))
    contenu:SetSize(W - S(44), H - S(154))
    contenu.Paint = function() end
    local actif
    local onglets = {}
    local function choisir(cle)
        actif = cle
        contenu:Clear()
        local p = vgui.Create("DPanel", contenu)
        p:SetPos(0, 0)
        p:SetSize(contenu:GetWide(), contenu:GetTall())
        p.Paint = function() end
        ONGLETS[cle].Construire(p)
    end
    local x = S(22)
    local journaliste = P.EstJournaliste(LocalPlayer())
    for _, cle in ipairs(ORDRE) do
        local o = ONGLETS[cle]
        if not o.journaliste or journaliste then
            surface.SetFont("LPPresse.TexteG")
            local bw = surface.GetTextSize(o.nom) + S(30)
            local b = vgui.Create("DButton", fen)
            b:SetText("")
            b:SetPos(x, S(84))
            b:SetSize(bw, S(34))
            b.Paint = function(self, w, h)
                draw.RoundedBox(S(8), 0, 0, w, h, actif == cle and C.Rouge or (self:IsHovered() and C.Carte2 or C.Carte))
                draw.SimpleText(o.nom, "LPPresse.TexteG", w / 2, h / 2, actif == cle and C.Blanc or C.Gris, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") choisir(cle) end
            onglets[#onglets + 1] = b
            x = x + bw + S(8)
        end
    end
    choisir((onglet and ONGLETS[onglet] and (not ONGLETS[onglet].journaliste or journaliste)) and onglet or "une")
end

