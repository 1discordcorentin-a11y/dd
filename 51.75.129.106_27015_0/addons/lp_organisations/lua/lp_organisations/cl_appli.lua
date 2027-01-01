-- oink.industries
-- lua source: addons/lp_organisations/lua/lp_organisations/cl_appli.lua
--[[-------------------------------------------------------------------------
    lp_organisations : appli « Organisation » du téléphone (CLIENT) — 1.1.0 : onglets Accueil · Membres · Caisse · Rivalités
    Écrans (boîte à outils de lp_telephone, LPTel.UI) :
      reseau            accueil : mon organisation (ou invitations / créer), menu
      reseau_creer      nom, sigle, couleur, emblème
      reseau_fil        fil de l'organisation + écrire
      reseau_membres    membres, inviter le joueur visé  ·  reseau_membre : grade, exclure, transmettre
      reseau_caisse     solde, déposer (transfert 2 min), retirer, historique
      reseau_points     points de deal, lancer une prise
      reseau_diplo      alliances, guerres, propositions, autres organisations
      reseau_grades     grades (ordre)  ·  reseau_grade : nom, plafond, permissions
      reseau_classement · reseau_lots (armes de saison) · reseau_orga (apparence, niveau, quitter, dissoudre)
    Le serveur vérifie tout : l'interface ne fait que proposer.
---------------------------------------------------------------------------]]
local cfg = LPOrg.Config
local OP, DIPLO, PERM = LPOrg.OP, LPOrg.DIPLO, LPOrg.PERM

LPOrg.E = LPOrg.E or nil
LPOrg.Badge = LPOrg.Badge or 0

local function installer()
    if not (LPTel and LPTel.UI and LPTel.UI.Ecrans and LPTel.Action) then return false end
    local UI = LPTel.UI
    if not UI.LigneG then
        print("[LP:organisations] lp_telephone 1.7.0 requis : appli Organisation inactive")
        return true
    end
    local E = UI.Ecrans
    local U, C, F = UI.U, UI.C, UI.F
    local Melange, Sortie = UI.Melange, UI.Sortie
    local floor, max, min = math.floor, math.max, math.min
    local FOND = { 175, 82, 222 }

    ---------------------------------------------------------------- données
    local function courantReseau()
        local c = UI.Courant()
        return UI.Ouvert() and IsValid(c) and string.sub(c.nom or "", 1, 6) == "reseau" and c or nil
    end
    local enCharge, majDemandee = false, false
    local prochainEnvoi = 0
    local rappels = {}
    local function envoyerEtat()
        if enCharge or not majDemandee then return end
        local attente = prochainEnvoi - CurTime()
        if attente > 0 then
            timer.Create("LPOrg.Recharger", attente, 1, envoyerEtat)
            return
        end

        local aRappeler = rappels
        rappels = {}
        majDemandee = false
        enCharge = true
        LPTel.Action(OP.ETAT, nil, function(ok, message, d)
            enCharge = false
            -- Laisser passer le délai serveur de 0,3 s à partir de la réponse.
            prochainEnvoi = CurTime() + 0.5
            envoyerEtat()
            if ok then LPOrg.E = d end
            local c = courantReseau()
            if c and c.def.Remplir then c.def.Remplir(c) end
            for _, rappel in ipairs(aRappeler) do rappel(ok, d) end
        end)
    end
    local function recharger(rappel)
        if rappel then rappels[#rappels + 1] = rappel end
        majDemandee = true
        envoyerEtat()
    end
    LPOrg.Recharger = recharger
    hook.Add("LPOrg_Maj", "LPOrg.Appli", function()
        if courantReseau() then recharger() end
    end)
    hook.Add("LPOrg_Points", "LPOrg.Appli", function()
        local c = courantReseau()
        if c and (c.nom == "reseau_points" or (c.nom == "reseau" and c.params and c.params.onglet == "rivalites")) then recharger() end
    end)

    -- action → bandeau du message, puis rechargement
    local function action(op, ecrire, apres)
        LPTel.Action(op, ecrire, function(ok, message, d)
            if message and message ~= "" then UI.Bandeau(message, not ok and "erreur" or nil) end
            if apres then apres(ok, d) end
            recharger()
        end)
    end

    local function org() return LPOrg.E and LPOrg.E.org end
    local function moi() return LPOrg.E and LPOrg.E.moi end
    local function peut(nom)
        local m = moi()
        return m ~= nil and (m.chef or LPOrg.APerm(m.perms, nom))
    end
    local function il(s)
        s = tonumber(s) or 0
        if s < 60 then return "à l'instant" end
        return "il y a " .. LPOrg.Duree(s)
    end
    local function couleurOrg(i) return LPOrg.Couleur(i) end
    local TROPHEES = { ["or"] = { 240, 200, 70 }, argent = { 200, 205, 215 }, bronze = { 205, 127, 50 } }

    ---------------------------------------------------------------- éléments communs (style iOS groupé)
    -- listes en retrait de 16 px, blocs C.Carte arrondis, sections en petites capitales grises
    local function liste(p, y, bas)
        local w, h = p:GetWide(), p:GetTall()
        return UI.Defiler(p, U(16), y, w - U(32), h - y - U(30) - (bas or 0))
    end
    local function titreSection(l, texte) return UI.Section(l, texte, (l.n or 0) == 0) end
    local function vide(l, titre, texte)
        UI.Ligne(l, U(80), function(self, lw, lh)
            UI.TexteV(titre, F.Nom, lw / 2, lh / 2 - (texte and U(10) or 0), C.Texte, 255, 1)
            if texte then UI.TexteV(texte, F.Petit, lw / 2, lh / 2 + U(12), C.Gris, 255, 1) end
        end)
    end
    local function largeur(t, f) surface.SetFont(f) return (surface.GetTextSize(t)) end
    -- pastille d'icône carrée arrondie (comme Réglages sur iPhone)
    local function pastille(x, cy, fond, icone, d)
        d = d or U(30)
        UI.Brillant(x, cy - d / 2, d, d, d * 0.26, fond)
        UI.Ico(icone, x + d / 2, cy, d / UI.Facteur() * 0.53, C.Blanc)
    end
    -- ligne de menu groupée : pastille + titre (+ sous-titre) + valeur + chevron
    local function menu(l, icone, fond, titre, sous, clic, droite)
        local s0 = isfunction(sous) and sous() or sous
        return UI.LigneG(l, s0 and U(58) or U(48), function(self, lw, lh)
            pastille(U(14), lh / 2, fond, icone)
            local s = isfunction(sous) and sous() or sous
            local d = isfunction(droite) and droite() or droite
            local fin = clic and lw - U(34) or lw - U(16)
            local dl = d and (largeur(d, F.Texte) + U(10)) or 0
            UI.TexteV(UI.Couper(titre, F.Nom, fin - U(58) - dl), F.Nom, U(58), lh / 2 - (s and U(9) or 0), C.Texte)
            if s then UI.TexteV(UI.Couper(s, F.Petit, fin - U(58) - dl), F.Petit, U(58), lh / 2 + U(11), C.Gris) end
            if d then UI.TexteV(d, F.Texte, fin, lh / 2, C.Gris, 255, 2) end
            if clic then UI.Chevron(lw - U(18), lh / 2) end
        end, clic, U(58))
    end
    -- carte isolée (non cliquable) ; teinte = bandeau coloré (alerte, info)
    local function carte(l, hauteur, peindre, teinte)
        local c = UI.Ligne(l, hauteur, function(self, lw, lh)
            UI.Boite(0, U(4), lw, lh - U(8), U(14), teinte and Melange(C.Carte, teinte, 0.16) or C.Carte)
            peindre(self, lw, lh)
        end)
        c:SetMouseInputEnabled(true)
        return c
    end
    -- bouton dans une ligne (positionné à chaque mise en page)
    local function boutonDans(ligne, texte, style, fn, icone, place)
        local b = UI.Bouton(ligne, texte, style, fn, icone)
        b.place = place
        local avant = ligne.PerformLayout
        ligne.PerformLayout = function(self, lw, lh)
            if avant then avant(self, lw, lh) end
            local x, y, w, h = b.place(lw, lh)
            b:SetPos(x, y)
            b:SetSize(w, h)
        end
        return b
    end
    local function emblemeRond(cx, cy, d, coul, emb, a)
        UI.Brillant(cx - d / 2, cy - d / 2, d, d, d * 0.3, coul, a)
        UI.Ico(LPOrg.Embleme(emb), cx, cy, d / UI.Facteur() * 0.5, C.Blanc, a)
    end
    local function confirmer(self, texte)
        if self.confirme and RealTime() - self.confirme < 4 then return true end
        self.confirme = RealTime()
        UI.Bandeau(texte, "erreur")
        return false
    end
    -- champ numérique
    local function champMontant(p, indication)
        local c = UI.Champ(p, indication, 9)
        c:SetNumeric(true)
        return c
    end

    local construireCaisse   -- défini avec l'écran Caisse (utilisé aussi par l'onglet Caisse)
    local ICONES_FIL = { message = "message", depot = "wallet", retrait = "wallet", saisie = "siren", taxe = "wallet", arrivee = "userplus",
        depart = "user", exclusion = "user", prise = "map", perte = "map", prise_debut = "map", prise_ratee = "map", attaque = "map", defense = "shield",
        guerre = "shield", guerre_fin = "shield", alliance = "shield", niveau = "etoile", saison = "etoile", lot = "etoile", ecrou = "lock",
        grade = "key", chef = "key", creation = "plus", staff = "info", erosion = "info", valide = "check", depot_perdu = "wallet", dissolution = "x" }

    ---------------------------------------------------------------- accueil à onglets (1.1.0)
    -- Un seul écran « reseau » avec une barre d'onglets en bas, comme une appli iPhone :
    --   Accueil (carte, alertes, activité) · Membres (+ grades) · Caisse · Rivalités (points, alliances, classement)
    -- Changer d'onglet reconstruit l'écran sur place (pas de pile) ; les détails (fiche membre, grade, fil…) s'empilent.
    local ONGLETS = {
        { id = "accueil",   nom = "Accueil",   icone = "shield" },
        { id = "membres",   nom = "Membres",   icone = "users" },
        { id = "caisse",    nom = "Caisse",    icone = "wallet" },
        { id = "rivalites", nom = "Rivalités", icone = "etoile" },
    }
    local VUES = { { id = "points", nom = "Points" }, { id = "diplo", nom = "Alliances" }, { id = "classement", nom = "Classement" } }
    local function hauteurBarre() return U(86) end

    -- barre d'onglets (fond sombre translucide, icône + libellé, actif en bleu)
    local function barreOnglets(p)
        local w, h = p:GetWide(), p:GetTall()
        local hb = hauteurBarre()
        local b = vgui.Create("DPanel", p)
        b:SetPos(0, h - hb)
        b:SetSize(w, hb)
        b.Paint = function(self, bw, bh)
            UI.Boite(0, 0, bw, bh, 0, { 11, 20, 40 }, 245)
            UI.Boite(0, 0, bw, 1, 0, C.Ligne)
        end
        local cw = w / #ONGLETS
        for i, o in ipairs(ONGLETS) do
            local t = vgui.Create("DButton", b)
            t:SetText("")
            t:SetPos(floor((i - 1) * cw), 0)
            t:SetSize(floor(cw), hb - U(30))
            t.Paint = function(self, tw, th)
                local actif = p.params.onglet == o.id
                local c = actif and C.Bleu or C.Gris
                local a = self:IsDown() and 140 or 255
                if actif then UI.IcoGras(o.icone, tw / 2, U(22), 22, c, a) else UI.Ico(o.icone, tw / 2, U(22), 22, c, a) end
                UI.TexteV(o.nom, F.Micro, tw / 2, U(44), c, a, 1)
            end
            t.DoClick = function()
                if p.params.onglet == o.id then return end
                UI.Son("Toucher")
                p.params.onglet = o.id
                E.reseau.Batir(p)
            end
        end
        return b
    end

    -- sélecteur à segments (iOS) : choix = liste { id, nom } ; lire() / ecrire(id)
    local function segments(p, x, y, w, choix, lire, ecrire)
        local seg = vgui.Create("DPanel", p)
        seg:SetPos(x, y)
        seg:SetSize(w, U(34))
        local function rang() for i, c in ipairs(choix) do if c.id == lire() then return i - 1 end end return 0 end
        seg.x0 = rang()
        seg.Paint = function(self, sw, sh)
            self.x0 = LPHud.Lisser(self.x0, rang(), 14)
            UI.Boite(0, 0, sw, sh, U(9), C.Carte)
            local bw = (sw - U(4)) / #choix
            UI.Boite(U(2) + bw * self.x0, U(2), bw, sh - U(4), U(7), { 155, 164, 185 })
            for i, c in ipairs(choix) do
                UI.TexteV(c.nom, F.Bouton, U(2) + bw * (i - 0.5), sh / 2, lire() == c.id and C.Texte or C.Gris, 255, 1)
            end
        end
        for i, c in ipairs(choix) do
            local b = vgui.Create("DButton", seg)
            b:SetText("")
            b:SetPos(floor(U(2) + (i - 1) * (w - U(4)) / #choix), 0)
            b:SetSize(floor((w - U(4)) / #choix), U(34))
            b.Paint = function() end
            b.DoClick = function()
                if lire() == c.id then return end
                UI.Son("Toucher")
                ecrire(c.id)
            end
        end
        return seg
    end

    -- bandeau d'alerte (teinté) : icône, titre, sous-titre ; clic facultatif (chevron)
    local function alerte(l, couleur, icone, titre, sous, clic)
        local hauteur = sous and U(66) or U(52)
        local c = UI.Ligne(l, hauteur, function(self, lw, lh)
            UI.Boite(0, U(4), lw, lh - U(8), U(14), Melange(C.Carte, couleur, 0.16))
            if clic and self:IsHovered() then UI.Boite(0, U(4), lw, lh - U(8), U(14), C.Blanc, 8) end
            UI.IcoGras(icone, U(28), lh / 2, 17, couleur)
            local fin = lw - (clic and U(40) or U(16))
            UI.TexteV(UI.Couper(titre, F.Nom, fin - U(50)), F.Nom, U(50), lh / 2 - (sous and U(10) or 0), couleur)
            if sous then UI.TexteV(UI.Couper(sous, F.Petit, fin - U(50)), F.Petit, U(50), lh / 2 + U(11), C.Gris) end
            if clic then UI.Chevron(lw - U(20), lh / 2) end
        end, clic)
        c:SetMouseInputEnabled(true)
        return c
    end

    -- carte de l'organisation : dégradé dans sa couleur, emblème sur verre, trois chiffres
    local function carteOrg(l, o)
        local coul = couleurOrg(o.couleur)
        local c = UI.Ligne(l, U(150), function(self, lw, lh)
            UI.DegradeArrondi(0, U(4), lw, lh - U(8), U(18), Melange(coul, C.Ecran, 0.18), Melange(coul, C.Ecran, 0.62))
            UI.Boite(U(16), U(20), U(52), U(52), U(15), C.Blanc, 40)
            UI.IcoGras(LPOrg.Embleme(o.embleme), U(42), U(46), 24, C.Blanc)
            UI.TexteV(UI.Couper(o.nom, F.Moyen, lw - U(130)), F.Moyen, U(82), U(36), C.Blanc)
            UI.TexteV("[" .. o.sigle .. "] · " .. o.niveauNom .. (o.rang > 0 and (" · " .. o.rang .. (o.rang == 1 and "er" or "e") .. " au classement") or ""), F.Petit, U(82), U(58), C.Blanc, 190)
            if o.trophee ~= "" and TROPHEES[o.trophee] then UI.IcoGras("etoile", lw - U(28), U(34), 18, TROPHEES[o.trophee]) end
            UI.Boite(U(16), U(86), lw - U(32), 1, 0, C.Blanc, 45)
            local col = (lw - U(32)) / 3
            local stats = { { "INFLUENCE", tostring(o.influence) }, { "CAISSE", LPOrg.Argent(o.caisse) }, { "MEMBRES", #o.membres .. " / " .. o.membresMax } }
            for i, s in ipairs(stats) do
                local x = U(16) + col * (i - 1)
                UI.TexteV(s[1], F.Micro, x, U(106), C.Blanc, 165)
                UI.TexteV(UI.Couper(s[2], F.TexteG, col - U(8)), F.TexteG, x, U(127), C.Blanc)
            end
        end)
        c:SetMouseInputEnabled(true)
        return c
    end

    -- une ligne d'activité (fil) compacte
    local function ligneFil(l, f)
        local message = f.type == "message"
        return UI.LigneG(l, U(58), function(self, lw, lh)
            UI.Ico(ICONES_FIL[f.type] or "info", U(26), lh / 2, 15, message and C.Bleu or C.Gris)
            local avecMontant = f.montant and f.montant ~= 0
            local fin = lw - U(16) - (avecMontant and U(96) or 0)
            UI.TexteV(UI.Couper(f.texte, F.Texte, fin - U(48)), F.Texte, U(48), lh / 2 - U(9), C.Texte)
            UI.TexteV(UI.Couper((f.nom ~= "" and (f.nom .. " · ") or "") .. il(f.il), F.Petit, fin - U(48)), F.Petit, U(48), lh / 2 + U(11), C.Gris)
            if avecMontant then
                UI.TexteV((f.montant > 0 and "+" or "") .. LPOrg.Argent(f.montant), F.PetitG, lw - U(16), lh / 2, f.montant > 0 and C.Vert or C.Texte, 255, 2)
            end
        end, nil, U(48))
    end

    -- quel affichage pour l'état actuel
    local function modeVoulu()
        local e = LPOrg.E
        if not e then return "charge" end
        if not e.org then return "sans" end
        if e.service then return "service" end
        return "org"
    end

    local REMPLIR = {}       -- [onglet] = function(p)

    E.reseau = {
        Construire = function(p, params)
            LPOrg.Badge = 0
            p.params = params or {}
            p.params.onglet = p.params.onglet or "accueil"
            p.params.vue = p.params.vue or "points"
            E.reseau.Batir(p)
            recharger()
        end,
        -- (re)construit tout l'écran : en-tête, contenu de l'onglet, barre d'onglets
        Batir = function(p)
            for _, c in ipairs(p:GetChildren()) do c:Remove() end
            p.liste = nil
            p.mode = modeVoulu()
            local w = p:GetWide()
            if p.mode ~= "org" then
                local y = UI.Entete(p, nil, "Organisation")
                p.liste = liste(p, y)
                return E.reseau.Remplir(p)
            end
            local ong = p.params.onglet
            local bas = hauteurBarre() - U(30)
            local y
            if ong == "accueil" then
                local boutons = {}
                if peut("MESSAGES") then boutons[#boutons + 1] = { icone = "pencil", nom = "Écrire à l'organisation", fn = function() UI.Aller("reseau_fil") end } end
                boutons[#boutons + 1] = { icone = "settings", nom = "Réglages", fn = function() UI.Aller("reseau_orga") end }
                y = UI.Entete(p, nil, "Organisation", boutons)
            elseif ong == "membres" then
                y = UI.Entete(p, nil, "Membres", peut("INVITER") and {
                    { icone = "userplus", nom = "Inviter le joueur visé", fn = function() action(OP.INVITER) end } } or nil)
            elseif ong == "caisse" then
                y = UI.Entete(p, nil, "Caisse")
                p.liste = construireCaisse(p, y, bas)
            else
                y = UI.Entete(p, nil, "Rivalités")
                segments(p, U(16), y - U(6), w - U(32), VUES, function() return p.params.vue end, function(id)
                    p.params.vue = id
                    E.reseau.Remplir(p)
                end)
                y = y + U(40)
            end
            p.liste = p.liste or liste(p, y, bas)
            barreOnglets(p)
            E.reseau.Remplir(p)
        end,
        Remplir = function(p)
            if modeVoulu() ~= p.mode then return E.reseau.Batir(p) end
            local l = p.liste
            if not IsValid(l) then return end
            l:Clear() l.n = 0
            local e = LPOrg.E
            if p.mode == "charge" then return vide(l, "Chargement…") end
            if p.mode == "sans" then return REMPLIR.sans(p) end
            if p.mode == "service" then
                carteOrg(l, e.org)
                alerte(l, C.Ambre, "info", "Indisponible pendant ton service", "Tu restes membre, mais tu ne peux rien faire")
                return
            end
            REMPLIR[p.params.onglet](p)
        end,
    }

    -- sans organisation : invitations, créer, classement
    REMPLIR.sans = function(p)
        local l, e = p.liste, LPOrg.E
        carte(l, U(e.attente and 200 or 176), function(self, lw, lh)
            UI.DegradeArrondi(lw / 2 - U(32), U(26), U(64), U(64), U(18), Melange(FOND, C.Blanc, 0.12), Melange(FOND, C.Ecran, 0.25))
            UI.IcoGras("users", lw / 2, U(58), 28, C.Blanc)
            UI.TexteV("Aucune organisation", F.Moyen, lw / 2, U(114), C.Texte, 255, 1)
            UI.TexteV(e.service and "Indisponible pendant ton service" or "Crée la tienne ou accepte une invitation", F.Petit, lw / 2, U(140), C.Gris, 255, 1)
            if e.attente then UI.TexteV("Tu pourras en rejoindre une dans " .. LPOrg.Duree(e.attente), F.Petit, lw / 2, U(164), C.Ambre, 255, 1) end
        end)
        if #(e.invitations or {}) > 0 then
            titreSection(l, "Invitations")
            for _, inv in ipairs(e.invitations) do
                local ligne = UI.LigneG(l, U(110), function(self, lw, lh)
                    emblemeRond(U(34), U(34), U(40), couleurOrg(inv.couleur), inv.embleme)
                    UI.TexteV(UI.Couper("[" .. inv.sigle .. "] " .. inv.nom, F.Nom, lw - U(80)), F.Nom, U(64), U(25), C.Texte)
                    UI.TexteV(LPOrg.Niveau(inv.niveau).nom .. " · " .. inv.membres .. " membre(s)", F.Petit, U(64), U(45), C.Gris)
                end, nil, U(16))
                boutonDans(ligne, "Rejoindre", "succes", function()
                    action(OP.INVITATION, function() net.WriteUInt(inv.id, 32) net.WriteBool(true) end)
                end, "check", function(lw, lh) return U(14), lh - U(48), (lw - U(38)) / 2, U(36) end)
                boutonDans(ligne, "Refuser", "neutre", function()
                    action(OP.INVITATION, function() net.WriteUInt(inv.id, 32) net.WriteBool(false) end)
                end, "x", function(lw, lh) return U(24) + (lw - U(38)) / 2, lh - U(48), (lw - U(38)) / 2, U(36) end)
            end
        end
        if not e.service then
            local lc = UI.Ligne(l, U(66), function() end)
            boutonDans(lc, "Créer une organisation · " .. LPOrg.Argent(e.cout), "primaire", function() UI.Aller("reseau_creer") end,
                "plus", function(lw, lh) return 0, U(12), lw, U(48) end)
        end
        titreSection(l, "Toutes les organisations")
        menu(l, "etoile", C.Ambre, "Classement", nil, function() UI.Aller("reseau_classement") end)
    end

    -- Accueil : carte, alertes (ce qui demande une action), activité récente
    REMPLIR.accueil = function(p)
        local l, e = p.liste, LPOrg.E
        local o = e.org
        carteOrg(l, o)
        if o.etat == "gelee" then
            alerte(l, C.Rouge, "lock", "Organisation gelée par le staff", "Plus aucune action possible")
        elseif not o.valide then
            alerte(l, C.Ambre, "info", "À confirmer : " .. cfg.Creation.MembresMin .. " membres requis",
                "Encore " .. LPOrg.Duree(o.confirmerAvant) .. ", sinon dissolution (50 % remboursés)",
                peut("INVITER") and function() p.params.onglet = "membres" E.reseau.Batir(p) end or nil)
        end
        for _, pr in ipairs(e.prises or {}) do
            local att = pr.attaquant == o.id
            local nom = "?"
            for _, pt in ipairs(o.points) do if pt.id == pr.point then nom = pt.nom end end
            carte(l, U(74), function(self, lw, lh)
                UI.TexteV(UI.Couper((att and "Prise en cours : " or "Votre point est attaqué : ") .. nom, F.Nom, lw - U(36)), F.Nom, U(18), U(28), att and C.Rouge or C.BleuC)
                local bw = lw - U(36)
                UI.Boite(U(18), U(48), bw, U(6), U(3), C.Ligne)
                UI.Boite(U(18), U(48), bw * math.Clamp(pr.progres / math.max(1, pr.duree), 0, 1), U(6), U(3), att and C.Rouge or C.Bleu)
            end, att and C.Rouge or C.Bleu)
        end
        for _, r in ipairs(o.relations) do
            if r.type == "guerre" then
                alerte(l, C.Rouge, "siren", (r.etat == "preavis" and "Guerre dans " .. LPOrg.Duree(r.debut) or "En guerre") .. " contre " .. r.nom,
                    "Score " .. r.nous .. " - " .. r.eux, function() p.params.onglet, p.params.vue = "rivalites", "diplo" E.reseau.Batir(p) end)
            end
        end
        if #o.propositions > 0 and peut("DIPLO") then
            alerte(l, C.Vert, "shield", #o.propositions .. " proposition(s) d'alliance", "Touche pour répondre",
                function() p.params.onglet, p.params.vue = "rivalites", "diplo" E.reseau.Batir(p) end)
        end
        if #o.lots > 0 then
            alerte(l, C.Jaune, "etoile", #o.lots .. " arme(s) de saison à retirer", "Récompense du classement", function() UI.Aller("reseau_lots") end)
        end
        titreSection(l, "Activité")
        if #o.fil == 0 then return vide(l, "Rien pour l'instant") end
        for i = 1, math.min(5, #o.fil) do ligneFil(l, o.fil[i]) end
        UI.LigneG(l, U(46), function(self, lw, lh)
            UI.TexteV(peut("MESSAGES") and "Tout le fil · écrire" or "Tout le fil", F.Nom, U(16), lh / 2, C.Bleu)
            UI.Chevron(lw - U(18), lh / 2)
        end, function() UI.Aller("reseau_fil") end)
    end

    -- Membres : la liste, puis les grades
    REMPLIR.membres = function(p)
        E.reseau_membres.Remplir(p)
        local o = org()
        if o and peut("GRADES") then
            titreSection(p.liste, "Gestion")
            menu(p.liste, "key", C.GrisSys, "Grades et permissions", #o.grades .. " grade(s)", function() UI.Aller("reseau_grades") end)
        end
    end

    REMPLIR.caisse = function(p) E.reseau_caisse.Remplir(p) end

    -- Rivalités : points de deal, alliances et guerres, classement (sélecteur en haut)
    REMPLIR.rivalites = function(p)
        local vue = p.params.vue
        if vue == "points" then return E.reseau_points.Remplir(p) end
        if vue == "diplo" then
            if not p.autresCharges then
                p.autresCharges = true
                LPTel.Action(OP.CLASSEMENT, nil, function(ok, _, d)
                    if not IsValid(p) then return end
                    p.autres = ok and d.liste or {}
                    p.donnees = ok and d or p.donnees
                    if p.params.onglet == "rivalites" and IsValid(p.liste) then E.reseau.Remplir(p) end
                end)
            end
            return E.reseau_diplo.Remplir(p)
        end
        if not p.donnees then
            vide(p.liste, "Chargement…")
            if not p.classementDemande then
                p.classementDemande = true
                LPTel.Action(OP.CLASSEMENT, nil, function(ok, _, d)
                    if not IsValid(p) then return end
                    p.donnees = ok and d or { liste = {} }
                    if ok then p.autres = d.liste or {} end
                    if p.params.onglet == "rivalites" and IsValid(p.liste) then E.reseau.Remplir(p) end
                end)
            end
            return
        end
        E.reseau_classement.Remplir(p)
    end

    ---------------------------------------------------------------- créer
    E.reseau_creer = {
        Construire = function(p)
            local w = p:GetWide()
            local y = UI.Entete(p, "Organisation", "Créer")
            p.couleur, p.embleme = 1, 1
            local nom = UI.Champ(p, "Nom de l'organisation", 40)
            nom:SetPos(U(16), y) nom:SetSize(w - U(32), U(44))
            local sigle = UI.Champ(p, "Sigle (2 à 4 lettres)", 4)
            sigle:SetPos(U(16), y + U(52)) sigle:SetSize(w - U(32), U(44))
            -- couleurs
            local zc = vgui.Create("DPanel", p)
            zc:SetPos(U(16), y + U(108)) zc:SetSize(w - U(32), U(70))
            zc.Paint = function() end
            local pas = (w - U(32)) / 5
            for i, c in ipairs(cfg.Couleurs) do
                local b = vgui.Create("DButton", zc)
                b:SetText("")
                b:SetPos(floor(pas * ((i - 1) % 5) + pas / 2 - U(15)), (i > 5) and U(38) or 0)
                b:SetSize(U(30), U(30))
                b.Paint = function(self, bw, bh)
                    if p.couleur == i then UI.Boite(0, 0, bw, bh, bh / 2, C.Blanc) end
                    UI.Boite(U(3), U(3), bw - U(6), bh - U(6), (bh - U(6)) / 2, c)
                end
                b.DoClick = function() UI.Son("Toucher") p.couleur = i end
            end
            -- emblèmes
            local ze = vgui.Create("DPanel", p)
            ze:SetPos(U(16), y + U(188)) ze:SetSize(w - U(32), U(84))
            ze.Paint = function() end
            for i in ipairs(cfg.Emblemes) do
                local b = vgui.Create("DButton", ze)
                b:SetText("")
                b:SetPos(floor(pas * ((i - 1) % 5) + pas / 2 - U(19)), (i > 5) and U(44) or 0)
                b:SetSize(U(38), U(38))
                b.Paint = function(self, bw, bh)
                    local sel = p.embleme == i
                    UI.Boite(0, 0, bw, bh, U(11), sel and LPOrg.Couleur(p.couleur) or C.Carte)
                    UI.Ico(LPOrg.Embleme(i), bw / 2, bh / 2, 18, sel and C.Blanc or C.Gris)
                end
                b.DoClick = function() UI.Son("Toucher") p.embleme = i end
            end
            -- aperçu + création
            local ap = vgui.Create("DPanel", p)
            ap:SetPos(U(16), y + U(284)) ap:SetSize(w - U(32), U(64))
            ap.Paint = function(self, aw, ah)
                UI.Boite(0, 0, aw, ah, U(14), C.Carte)
                emblemeRond(U(34), ah / 2, U(40), LPOrg.Couleur(p.couleur), p.embleme)
                local n = string.Trim(nom:GetText())
                UI.TexteV(UI.Couper(n ~= "" and n or "Nom", F.Nom, aw - U(80)), F.Nom, U(64), ah / 2 - U(9), C.Texte)
                UI.TexteV("[" .. (sigle:GetText() ~= "" and string.upper(sigle:GetText()) or "SIGLE") .. "] · Bande", F.Petit, U(64), ah / 2 + U(11), C.Gris)
            end
            local cout = LPOrg.E and LPOrg.E.cout or cfg.Creation.Cout
            local creer = UI.Bouton(p, "Créer · " .. LPOrg.Argent(cout), "primaire", function(self)
                local n, err = LPOrg.ValiderNom(nom:GetText())
                if not n then return UI.Bandeau(err, "erreur") end
                local s, err2 = LPOrg.ValiderSigle(sigle:GetText())
                if not s then return UI.Bandeau(err2, "erreur") end
                self.actif = false
                LPTel.Action(OP.CREER, function() net.WriteString(n) net.WriteString(s) net.WriteUInt(p.couleur, 5) net.WriteUInt(p.embleme, 5) end, function(ok, message)
                    if IsValid(self) then self.actif = true end
                    if message ~= "" then UI.Bandeau(message, not ok and "erreur" or nil) end
                    if ok then recharger(function() if IsValid(p) then UI.Retour() end end) end
                end)
            end, "plus")
            creer:SetPos(U(16), y + U(360)) creer:SetSize(w - U(32), U(50))
            local info = vgui.Create("DPanel", p)
            info:SetPos(U(16), y + U(418)) info:SetSize(w - U(32), U(40))
            info:SetMouseInputEnabled(false)
            info.Paint = function(self, iw)
                UI.TexteV("Payé en liquide · " .. cfg.Creation.MembresMin .. " membres à réunir en " .. LPOrg.Duree(cfg.Creation.DelaiMembres), F.Petit, iw / 2, U(10), C.Gris, 255, 1)
                UI.TexteV("Sinon dissolution et " .. floor(cfg.Creation.Remboursement * 100) .. " % remboursés", F.Petit, iw / 2, U(30), C.Doux, 255, 1)
            end
        end,
    }

    ---------------------------------------------------------------- fil
    E.reseau_fil = {
        Construire = function(p)
            local w, h = p:GetWide(), p:GetTall()
            local y = UI.Entete(p, "Organisation", "Fil")
            local bas = peut("MESSAGES") and U(64) or 0
            p.liste = liste(p, y, bas)
            if bas > 0 then
                local champ = UI.Champ(p, "Écrire à l'organisation…", cfg.Messages.Max)
                champ:SetPos(U(16), h - U(30) - U(50)) champ:SetSize(w - U(76), U(42))
                local function envoyer()
                    local t = string.Trim(champ:GetText())
                    if t == "" then return end
                    champ:SetText("")
                    action(OP.MESSAGE, function() net.WriteString(t) end)
                    UI.Son("Envoi")
                end
                local b = UI.Rond(p, "send", C.Bleu, envoyer, "Envoyer", 42, nil, "plein")
                b:SetPos(w - U(56), h - U(30) - U(50))
                local avant = champ.OnKeyCodeTyped
                champ.OnKeyCodeTyped = function(self, code)
                    if code == KEY_ENTER or code == KEY_PAD_ENTER then envoyer() return true end
                    return avant(self, code)
                end
            end
            E.reseau_fil.Remplir(p)
        end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            local o = org()
            if not o then return vide(l, "Aucune organisation") end
            if #o.fil == 0 then return vide(l, "Rien pour l'instant") end
            local lw0 = l:GetWide()
            for _, f in ipairs(o.fil) do
                local message = f.type == "message"
                local avecMontant = f.montant and f.montant ~= 0
                local lignes = UI.Lignes(f.texte, F.Texte, lw0 - U(68) - (avecMontant and U(96) or 0), 4)
                local hauteur = U(34) + #lignes * UI.Haut(F.Texte) + U(12)
                UI.LigneG(l, hauteur, function(self, lw, lh)
                    UI.Ico(ICONES_FIL[f.type] or "info", U(28), U(21), 15, message and C.Bleu or C.Gris)
                    UI.TexteV(UI.Couper(f.nom ~= "" and f.nom or "Organisation", F.PetitG, lw - U(180)), F.PetitG, U(52), U(20), message and C.Texte or C.Gris)
                    UI.TexteV(il(f.il), F.Petit, lw - U(16), U(20), C.Doux, 255, 2)
                    local ty = U(32)
                    for _, li in ipairs(lignes) do UI.Texte(li, F.Texte, U(52), ty, message and C.Texte or { 210, 210, 215 }) ty = ty + UI.Haut(F.Texte) end
                    if f.montant and f.montant ~= 0 then
                        UI.TexteV((f.montant > 0 and "+" or "") .. LPOrg.Argent(f.montant), F.PetitG, lw - U(16), U(40), f.montant > 0 and C.Vert or C.Rouge, 255, 2)
                    end
                end)
            end
        end,
    }

    ---------------------------------------------------------------- membres
    E.reseau_membres = {
        Construire = function(p)
            local y = UI.Entete(p, "Organisation", "Membres", peut("INVITER") and {
                { icone = "userplus", nom = "Inviter le joueur visé", fn = function() action(OP.INVITER) end } } or nil)
            p.liste = liste(p, y)
            E.reseau_membres.Remplir(p)
        end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            local o = org()
            if not o then return vide(l, "Aucune organisation") end
            if peut("INVITER") then
                carte(l, U(54), function(self, lw, lh)
                    UI.IcoGras("userplus", U(26), lh / 2, 15, C.Bleu)
                    UI.TexteV("Vise la personne de près, puis touche +", F.Petit, U(46), lh / 2, C.Gris)
                end, C.Bleu)
                UI.Espace(l, U(8))
            end
            local noms = {}
            for _, g in ipairs(o.grades) do noms[g.id] = g.nom end
            titreSection(l, "Membres · " .. #o.membres .. " / " .. o.membresMax)
            for _, mm in ipairs(o.membres) do
                menu(l, mm.chef and "key" or "user", mm.enLigne and (mm.suspendu and C.Ambre or C.Vert) or C.Doux, mm.nom,
                    (noms[mm.grade] or "?") .. " · " .. (mm.enLigne and (mm.suspendu and "en service public" or "en ligne") or ("vu " .. il(mm.vu))),
                    function() UI.Aller("reseau_membre", { perso = mm.perso }) end)
            end
        end,
    }

    E.reseau_membre = {
        Construire = function(p, params)
            local y = UI.Entete(p, "Membres", "Membre")
            p.liste = liste(p, y)
            E.reseau_membre.Remplir(p)
        end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            local o, m = org(), moi()
            if not o then return vide(l, "Aucune organisation") end
            local mm
            for _, x in ipairs(o.membres) do if x.perso == p.params.perso then mm = x end end
            if not mm then return vide(l, "Ce membre n'est plus là") end
            local noms = {}
            for _, g in ipairs(o.grades) do noms[g.id] = g.nom end
            carte(l, U(176), function(self, lw, lh)
                UI.Avatar(lw / 2, U(58), U(76), mm.nom, "org" .. mm.perso)
                UI.TexteV(UI.Couper(mm.nom, F.Moyen, lw - U(40)), F.Moyen, lw / 2, U(122), C.Texte, 255, 1)
                local etat = mm.enLigne and (mm.suspendu and "en service public" or "en ligne") or ("vu " .. il(mm.vu))
                UI.TexteV((noms[mm.grade] or "?") .. (mm.chef and " · chef" or "") .. " · " .. etat, F.Petit, lw / 2, U(148), C.Gris, 255, 1)
            end)
            local superieur = m.rang < mm.rang and not mm.chef
            if peut("GRADES") and superieur then
                titreSection(l, "Grade")
                for _, g in ipairs(o.grades) do
                    if g.rang > m.rang and g.rang > 1 then
                        UI.LigneG(l, U(46), function(self, lw, lh)
                            UI.TexteV(g.nom, F.Nom, U(16), lh / 2, C.Texte)
                            if mm.grade == g.id then UI.IcoGras("check", lw - U(22), lh / 2, 16, C.Bleu) end
                        end, function() action(OP.GRADE_MEMBRE, function() net.WriteUInt(mm.perso, 32) net.WriteUInt(g.id, 32) end) end)
                    end
                end
            end
            if (peut("EXCLURE") and superieur) or (m.chef and not mm.chef) then
                titreSection(l, "Actions")
                local ligne = UI.Ligne(l, U(114), function() end)
                if peut("EXCLURE") and superieur then
                    boutonDans(ligne, "Exclure", "danger", function(self)
                        if not confirmer(self, "Touche encore pour exclure " .. mm.nom .. ".") then return end
                        action(OP.EXCLURE, function() net.WriteUInt(mm.perso, 32) end, function(ok) if ok and IsValid(p) then UI.Retour() end end)
                    end, "x", function(lw, lh) return 0, U(4), lw, U(46) end)
                end
                if m.chef and not mm.chef then
                    boutonDans(ligne, "Transmettre la direction", "neutre", function(self)
                        if not confirmer(self, "Touche encore : " .. mm.nom .. " deviendra chef.") then return end
                        action(OP.CHEF, function() net.WriteUInt(mm.perso, 32) end)
                    end, "key", function(lw, lh) return 0, U(60), lw, U(46) end)
                end
            end
        end,
    }

    ---------------------------------------------------------------- caisse
    local TYPES_CAISSE = { depot = true, retrait = true, saisie = true, taxe = true, tribut = true, niveau = true, guerre = true,
        guerre_fin = true, saison = true, depot_perdu = true, creation = true }
    -- carte du solde, montant, Déposer / Retirer, puis la liste des mouvements (renvoyée) ; bas = place réservée en dessous
    construireCaisse = function(p, y, bas)
            local w = p:GetWide()
            local haut = vgui.Create("DPanel", p)
            haut:SetPos(U(16), y - U(4)) haut:SetSize(w - U(32), U(124))
            haut.Paint = function(self, hw, hh)
                local o, m = org(), moi()
                if not o then return end
                local vb = { 16, 168, 112 }
                UI.DegradeArrondi(0, 0, hw, hh, U(18), Melange(vb, C.Ecran, 0.2), Melange(vb, C.Ecran, 0.68))
                UI.TexteV("Caisse de l'organisation", F.Petit, U(18), U(22), C.Blanc, 190)
                UI.TexteV(LPOrg.Argent(UI.Compteur(self, "solde", o.caisse)), F.Grand, U(18), U(54), C.Blanc)
                local plaf = math.Clamp(o.caisse / math.max(1, o.plafondCaisse), 0, 1)
                UI.Boite(U(18), U(78), hw - U(36), U(4), U(2), C.Blanc, 50)
                UI.Boite(U(18), U(78), (hw - U(36)) * plaf, U(4), U(2), C.Blanc, 220)
                UI.TexteV("Plafond " .. LPOrg.Argent(o.plafondCaisse), F.Petit, U(18), U(98), C.Blanc, 170)
                UI.TexteV("Liquide " .. LPOrg.Argent(LocalPlayer():getDarkRPVar("money") or 0), F.Petit, hw - U(18), U(98), C.Blanc, 170, 2)
                if m and m.transfert then
                    UI.TexteV("Dépôt en cours : " .. LPOrg.Argent(m.transfert.montant) .. " · reste en vie et libre", F.Petit, U(18), U(114), C.Ambre)
                end
            end
            local champ = champMontant(p, "Montant en €")
            champ:SetPos(U(16), y + U(132)) champ:SetSize(w - U(32), U(44))
            local function montant() return math.floor(tonumber(champ:GetText()) or 0) end
            local bw = (w - U(42)) / 2
            local dep = UI.Bouton(p, "Déposer", "succes", function()
                local n = montant()
                if n <= 0 then return UI.Bandeau("Indique un montant.", "erreur") end
                action(OP.DEPOSER, function() net.WriteUInt(n, 32) end, function(ok) if ok then champ:SetText("") end end)
            end, "down")
            dep:SetPos(U(16), y + U(186)) dep:SetSize(bw, U(44))
            dep.Think = function(self) self.actif = peut("DEPOSER") end
            local ret = UI.Bouton(p, "Retirer", "teinte", function()
                local n = montant()
                if n <= 0 then return UI.Bandeau("Indique un montant.", "erreur") end
                action(OP.RETIRER, function() net.WriteUInt(n, 32) end, function(ok) if ok then champ:SetText("") end end)
            end, "up")
            ret:SetPos(U(26) + bw, y + U(186)) ret:SetSize(bw, U(44))
            ret.Think = function(self) self.actif = peut("RETIRER") end
            return UI.Defiler(p, U(16), y + U(236), w - U(32), p:GetTall() - y - U(236) - U(30) - (bas or 0))
    end
    E.reseau_caisse = {
        Construire = function(p)
            p.liste = construireCaisse(p, UI.Entete(p, "Organisation", "Caisse"))
            E.reseau_caisse.Remplir(p)
        end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            local o = org()
            if not o then return end
            local m = moi()
            titreSection(l, "Mouvements")
            local n = 0
            for _, f in ipairs(o.fil) do
                if TYPES_CAISSE[f.type] and f.montant ~= 0 then
                    n = n + 1
                    local entree = f.montant > 0
                    UI.LigneG(l, U(56), function(self, lw, lh)
                        UI.Boite(U(14), lh / 2 - U(15), U(30), U(30), U(15), entree and C.Vert or C.Rouge, 40)
                        UI.Ico(entree and "down" or "up", U(29), lh / 2, 14, entree and C.Vert or C.Rouge)
                        UI.TexteV(UI.Couper(f.texte, F.Texte, lw - U(170)), F.Texte, U(56), lh / 2 - U(9), C.Texte)
                        UI.TexteV(il(f.il), F.Petit, U(56), lh / 2 + U(11), C.Gris)
                        UI.TexteV((entree and "+" or "") .. LPOrg.Argent(f.montant), F.PetitG, lw - U(16), lh / 2, entree and C.Vert or C.Texte, 255, 2)
                    end, nil, U(56))
                end
            end
            if n == 0 then vide(l, "Aucun mouvement récent") end
            if m and not m.transfert then
                UI.Pied(l, m.retraitReste < 0 and "Retraits sans plafond (chef)." or ("Tu peux encore retirer " .. LPOrg.Argent(m.retraitReste) .. " aujourd'hui."))
            end
        end,
    }

    ---------------------------------------------------------------- points de deal
    E.reseau_points = {
        Construire = function(p)
            local y = UI.Entete(p, "Organisation", "Points de deal")
            p.liste = liste(p, y)
            E.reseau_points.Remplir(p)
        end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            local o = org()
            if not o then return vide(l, "Aucune organisation") end
            if #o.points == 0 then vide(l, "Aucun point de deal", "Le staff les place en ville") end
            if #o.points > 0 then titreSection(l, "En ville") end
            for _, pt in ipairs(o.points) do
                local nous = pt.org == o.id
                UI.LigneG(l, U(58), function(self, lw, lh)
                    local c = pt.org > 0 and couleurOrg(pt.couleur) or C.GrisSys
                    pastille(U(14), U(29), c, "map")
                    UI.TexteV(UI.Couper(pt.nom, F.Nom, lw - U(130)), F.Nom, U(58), U(20), C.Texte)
                    local s = pt.org == 0 and "Libre" or (nous and "À vous" or ("Tenu par [" .. pt.sigle .. "] " .. pt.proprio))
                    if pt.protege > 0 then s = s .. " · protégé " .. LPOrg.Duree(pt.protege) end
                    UI.TexteV(UI.Couper(s, F.Petit, lw - U(110)), F.Petit, U(58), U(40), nous and C.Vert or C.Gris)
                    if pt.ici then
                        UI.Boite(lw - U(52), U(19), U(38), U(20), U(10), C.Ambre, 45)
                        UI.TexteV("ICI", F.Badge, lw - U(33), U(29), C.Ambre, 255, 1)
                    end
                end, nil, U(58))
            end
            -- 1.3.0 : la prise se fait en jeu, au drapeau
            UI.Pied(l, "Au moins " .. cfg.Points.AttaquantsMin .. " membres armés sont nécessaires. Appuyez deux fois sur E au pied du mât. "
                .. "Soyez plus nombreux que les défenseurs dans la zone pendant " .. LPOrg.Duree(cfg.Points.PriseDuree) .. ". "
                .. "Votre organisation peut prendre et tenir plusieurs points. "
                .. "Un point tenu prend " .. floor(cfg.Points.Taxe * 100) .. " % sur les ventes de drogue des autres dans sa zone.")
        end,
    }

    ---------------------------------------------------------------- diplomatie
    E.reseau_diplo = {
        Construire = function(p)
            local y = UI.Entete(p, "Organisation", "Diplomatie")
            p.liste = liste(p, y)
            p.autres = {}
            LPTel.Action(OP.CLASSEMENT, nil, function(ok, _, d)
                if ok and IsValid(p) then p.autres = d.liste or {} E.reseau_diplo.Remplir(p) end
            end)
            E.reseau_diplo.Remplir(p)
        end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            local o = org()
            if not o then return vide(l, "Aucune organisation") end
            local liees = {}
            -- propositions reçues
            if #o.propositions > 0 then
                titreSection(l, "Propositions d'alliance")
                for _, pr in ipairs(o.propositions) do
                    local ligne = UI.LigneG(l, peut("DIPLO") and U(100) or U(50), function(self, lw, lh)
                        pastille(U(14), U(25), C.Vert, "shield")
                        UI.TexteV(UI.Couper("[" .. pr.sigle .. "] " .. pr.nom, F.Nom, lw - U(72)), F.Nom, U(58), U(25), C.Texte)
                    end, nil, U(16))
                    if peut("DIPLO") then
                        boutonDans(ligne, "Accepter", "succes", function() action(OP.DIPLO, function() net.WriteUInt(pr.org, 32) net.WriteUInt(DIPLO.ACCEPTER, 4) end) end,
                            "check", function(lw, lh) return U(14), lh - U(48), (lw - U(38)) / 2, U(36) end)
                        boutonDans(ligne, "Refuser", "neutre", function() action(OP.DIPLO, function() net.WriteUInt(pr.org, 32) net.WriteUInt(DIPLO.REFUSER, 4) end) end,
                            "x", function(lw, lh) return U(24) + (lw - U(38)) / 2, lh - U(48), (lw - U(38)) / 2, U(36) end)
                    end
                end
            end
            -- relations en cours
            titreSection(l, "Relations")
            if #o.relations == 0 then vide(l, "Aucune alliance, aucune guerre") end
            for _, r in ipairs(o.relations) do
                liees[r.org] = true
                local guerre = r.type == "guerre"
                local bouton = (guerre and peut("GUERRE")) or (not guerre and peut("DIPLO"))
                local ligne = UI.LigneG(l, bouton and U(108) or U(60), function(self, lw, lh)
                    pastille(U(14), U(30), guerre and C.Rouge or C.Vert, guerre and "siren" or "shield")
                    UI.TexteV(UI.Couper((guerre and "Guerre · " or "Alliance · ") .. "[" .. r.sigle .. "] " .. r.nom, F.Nom, lw - U(72)), F.Nom, U(58), U(21), C.Texte)
                    local s
                    if guerre then
                        s = (r.etat == "preavis" and ("Commence dans " .. LPOrg.Duree(r.debut)) or ("Fin dans " .. LPOrg.Duree(r.fin))) .. " · score " .. r.nous .. " - " .. r.eux
                    else s = "Pas de taxe entre vous, pas de prise de leurs points" end
                    UI.TexteV(UI.Couper(s, F.Petit, lw - U(72)), F.Petit, U(58), U(41), C.Gris)
                end, nil, U(16))
                if guerre and peut("GUERRE") then
                    boutonDans(ligne, r.etat == "preavis" and "Renoncer" or "Se rendre", "danger", function(self)
                        if not confirmer(self, "Touche encore : " .. (r.etat == "preavis" and "la guerre sera évitée." or "défaite et tribut versé.")) then return end
                        action(OP.DIPLO, function() net.WriteUInt(r.org, 32) net.WriteUInt(DIPLO.RENDRE, 4) end)
                    end, "x", function(lw, lh) return U(14), lh - U(48), lw - U(28), U(36) end)
                elseif not guerre and peut("DIPLO") then
                    boutonDans(ligne, "Rompre l'alliance", "neutre", function(self)
                        if not confirmer(self, "Touche encore pour rompre l'alliance.") then return end
                        action(OP.DIPLO, function() net.WriteUInt(r.org, 32) net.WriteUInt(DIPLO.ROMPRE, 4) end)
                    end, "x", function(lw, lh) return U(14), lh - U(48), lw - U(28), U(36) end)
                end
            end
            -- autres organisations
            if peut("DIPLO") or peut("GUERRE") then
                titreSection(l, "Autres organisations")
                local guerreCout = LPOrg.E.guerre and LPOrg.E.guerre.cout or cfg.Guerre.Cout
                local n = 0
                for _, x in ipairs(p.autres or {}) do
                    if x.id ~= o.id and not liees[x.id] then
                        n = n + 1
                        local ligne = UI.LigneG(l, U(106), function(self, lw, lh)
                            emblemeRond(U(29), U(30), U(30), couleurOrg(x.couleur), x.embleme)
                            UI.TexteV(UI.Couper("[" .. x.sigle .. "] " .. x.nom, F.Nom, lw - U(72)), F.Nom, U(58), U(21), C.Texte)
                            UI.TexteV(UI.Couper(LPOrg.Niveau(x.niveau).nom .. " · " .. x.rang .. (x.rang == 1 and "er" or "e") .. " · influence " .. x.influence, F.Petit, lw - U(72)), F.Petit, U(58), U(41), C.Gris)
                        end, nil, U(16))
                        local larg = function(lw) return (lw - U(38)) / 2 end
                        if peut("DIPLO") then
                            boutonDans(ligne, "Alliance", "teinte", function()
                                action(OP.DIPLO, function() net.WriteUInt(x.id, 32) net.WriteUInt(DIPLO.PROPOSER, 4) end)
                            end, "shield", function(lw, lh) return U(14), lh - U(48), larg(lw), U(36) end)
                        end
                        if peut("GUERRE") then
                            boutonDans(ligne, "Guerre", "danger", function(self)
                                if not confirmer(self, "Touche encore : guerre déclarée pour " .. LPOrg.Argent(guerreCout) .. " (caisse).") then return end
                                action(OP.DIPLO, function() net.WriteUInt(x.id, 32) net.WriteUInt(DIPLO.GUERRE, 4) end)
                            end, "siren", function(lw, lh) return U(24) + larg(lw), lh - U(48), larg(lw), U(36) end)
                        end
                    end
                end
                if n == 0 then vide(l, "Aucune autre organisation") end
            end
        end,
    }

    ---------------------------------------------------------------- grades
    E.reseau_grades = {
        Construire = function(p)
            local y = UI.Entete(p, "Membres", "Grades", { { icone = "plus", nom = "Nouveau grade", fn = function() UI.Aller("reseau_grade", { id = 0 }) end } })
            p.liste = liste(p, y)
            E.reseau_grades.Remplir(p)
        end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            local o, m = org(), moi()
            if not o then return vide(l, "Aucune organisation") end
            for _, g in ipairs(o.grades) do
                local nb = 0
                for _, mm in ipairs(o.membres) do if mm.grade == g.id then nb = nb + 1 end end
                local modifiable = g.rang > m.rang or (g.rang == 1 and m.chef)
                local ligne = menu(l, g.rang == 1 and "key" or "user", g.rang == 1 and C.Ambre or C.GrisSys, g.nom,
                    nb .. " membre(s)" .. (g.rang > 1 and (" · retrait " .. LPOrg.Argent(g.plafond) .. "/jour") or " · tous les droits"),
                    modifiable and function() UI.Aller("reseau_grade", { id = g.id }) end or nil)
                if g.rang > m.rang and g.rang > 1 then
                    local haut = UI.Rond(ligne, "up", C.CarteClaire, function() action(OP.GRADE_ORDRE, function() net.WriteUInt(g.id, 32) net.WriteBool(true) end) end, "Monter", 28)
                    local bas = UI.Rond(ligne, "down", C.CarteClaire, function() action(OP.GRADE_ORDRE, function() net.WriteUInt(g.id, 32) net.WriteBool(false) end) end, "Descendre", 28)
                    ligne.PerformLayout = function(self, lw, lh)
                        haut:SetPos(lw - U(108), lh / 2 - U(14))
                        bas:SetPos(lw - U(74), lh / 2 - U(14))
                    end
                end
            end
        end,
    }

    E.reseau_grade = {
        Construire = function(p, params)
            local w = p:GetWide()
            local o, m = org(), moi()
            local g = { nom = "", perms = 0, plafond = 0, rang = 99 }
            if params.id ~= 0 and o then for _, x in ipairs(o.grades) do if x.id == params.id then g = x end end end
            local y = UI.Entete(p, "Grades", params.id == 0 and "Nouveau grade" or "Grade")
            p.perms = g.perms
            local nom = UI.Champ(p, "Nom du grade", 20)
            nom:SetText(g.nom)
            nom:SetPos(U(16), y) nom:SetSize(w - U(32), U(44))
            local chefGrade = g.rang == 1
            local plafond = champMontant(p, "Retrait maximal par jour (€)")
            plafond:SetText(tostring(g.plafond or 0))
            plafond:SetPos(U(16), y + U(54)) plafond:SetSize(w - U(32), U(44))
            plafond:SetVisible(not chefGrade)
            local l = UI.Defiler(p, U(16), y + U(106), w - U(32), p:GetTall() - y - U(106) - U(150))
            if not chefGrade then titreSection(l, "Permissions") end
            if not chefGrade then
                for _, d in ipairs(LPOrg.PERM_NOMS) do
                    local bitp = PERM[d[1]]
                    local permis = m.chef or LPOrg.APerm(m.perms, d[1])
                    local ligne = UI.LigneG(l, U(58), function(self, lw, lh)
                        UI.TexteV(d[2], F.Nom, U(16), lh / 2 - U(9), permis and C.Texte or C.Doux)
                        UI.TexteV(UI.Couper(d[3], F.Petit, lw - U(96)), F.Petit, U(16), lh / 2 + U(11), C.Gris)
                    end, nil, U(16))
                    if permis then
                        local sw = UI.Interrupteur(ligne, bit.band(p.perms, bitp) ~= 0, function(v)
                            p.perms = v and bit.bor(p.perms, bitp) or bit.band(p.perms, bit.bnot(bitp))
                        end)
                        ligne.PerformLayout = function(self, lw, lh) sw:SetPos(lw - U(64), lh / 2 - U(15)) end
                    end
                end
            else
                vide(l, "Grade du chef", "Tous les droits, non modifiables")
            end
            local sauver = UI.Bouton(p, "Enregistrer", "primaire", function()
                local n, err = LPOrg.ValiderNomGrade(nom:GetText())
                if not n then return UI.Bandeau(err, "erreur") end
                action(OP.GRADE_SAUVER, function()
                    net.WriteUInt(params.id, 32) net.WriteString(n) net.WriteUInt(p.perms % 65536, 16) net.WriteUInt(math.floor(tonumber(plafond:GetText()) or 0), 32)
                end, function(ok) if ok and IsValid(p) then UI.Retour() end end)
            end, "check")
            sauver:SetPos(U(16), p:GetTall() - U(30) - U(108)) sauver:SetSize(w - U(32), U(46))
            if params.id ~= 0 and not chefGrade then
                local sup = UI.Bouton(p, "Supprimer le grade", "danger", function(self)
                    if not confirmer(self, "Touche encore pour supprimer ce grade.") then return end
                    action(OP.GRADE_SUPPRIMER, function() net.WriteUInt(params.id, 32) end, function(ok) if ok and IsValid(p) then UI.Retour() end end)
                end, "trash")
                sup:SetPos(U(16), p:GetTall() - U(30) - U(54)) sup:SetSize(w - U(32), U(44))
            end
        end,
    }

    ---------------------------------------------------------------- classement
    E.reseau_classement = {
        Construire = function(p)
            local y = UI.Entete(p, "Organisation", "Classement")
            p.liste = liste(p, y)
            vide(p.liste, "Chargement…")
            LPTel.Action(OP.CLASSEMENT, nil, function(ok, message, d)
                if not IsValid(p) then return end
                p.donnees = ok and d or { liste = {} }
                E.reseau_classement.Remplir(p)
            end)
        end,
        Remplir = function(p)
            if not p.donnees then return end
            local l = p.liste
            l:Clear() l.n = 0
            local d = p.donnees
            carte(l, U(66), function(self, lw, lh)
                pastille(U(14), lh / 2, C.Ambre, "etoile", U(34))
                UI.TexteV("Saison " .. tostring(d.saison or ""), F.Nom, U(60), lh / 2 - U(9), C.Texte)
                UI.TexteV(UI.Couper("Podium récompensé à la fin du mois", F.Petit, lw - U(72)), F.Petit, U(60), lh / 2 + U(11), C.Gris)
            end)
            if #(d.liste or {}) == 0 then return vide(l, "Aucune organisation", "Sois la première") end
            titreSection(l, "Influence")
            for _, x in ipairs(d.liste) do
                local nous = x.id == d.moi
                UI.LigneG(l, U(62), function(self, lw, lh)
                    local cr = x.rang == 1 and { 240, 200, 70 } or (x.rang == 2 and { 200, 205, 215 } or (x.rang == 3 and { 205, 127, 50 } or C.Gris))
                    UI.TexteV(tostring(x.rang), F.TexteG, U(24), lh / 2, cr, 255, 1)
                    emblemeRond(U(62), lh / 2, U(34), couleurOrg(x.couleur), x.embleme)
                    UI.TexteV(UI.Couper("[" .. x.sigle .. "] " .. x.nom, F.Nom, lw - U(190)), F.Nom, U(90), lh / 2 - U(9), nous and C.BleuC or C.Texte)
                    UI.TexteV(UI.Couper(LPOrg.Niveau(x.niveau).nom .. " · " .. x.membres .. " membres", F.Petit, lw - U(190)), F.Petit, U(90), lh / 2 + U(11), C.Gris)
                    UI.TexteV(tostring(x.influence), F.TexteG, lw - U(16), lh / 2 - U(9), C.Texte, 255, 2)
                    local ev = x.evolution or 0
                    UI.TexteV((ev >= 0 and "+" or "") .. ev .. " / 7 j", F.Petit, lw - U(16), lh / 2 + U(11), ev > 0 and C.Vert or (ev < 0 and C.Rouge or C.Doux), 255, 2)
                    if x.trophee ~= "" and TROPHEES[x.trophee] then UI.IcoGras("etoile", U(77), lh / 2 - U(15), 10, TROPHEES[x.trophee]) end
                end, nil, U(90))
            end
        end,
    }

    ---------------------------------------------------------------- lots de saison
    E.reseau_lots = {
        Construire = function(p)
            local y = UI.Entete(p, "Organisation", "Récompenses")
            p.liste = liste(p, y)
            E.reseau_lots.Remplir(p)
        end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            local o = org()
            if not o then return vide(l, "Aucune organisation") end
            if #o.lots == 0 then return vide(l, "Plus rien à retirer") end
            titreSection(l, "Armes de saison")
            for _, x in ipairs(o.lots) do
                local ligne = UI.LigneG(l, U(60), function(self, lw, lh)
                    pastille(U(14), lh / 2, C.Jaune, "etoile")
                    UI.TexteV(UI.Couper(x.nom, F.Nom, lw - U(170)), F.Nom, U(58), lh / 2 - U(9), C.Texte)
                    UI.TexteV(UI.Couper("Saison " .. x.saison .. " · expire dans " .. LPOrg.Duree(x.expire), F.Petit, lw - U(170)), F.Petit, U(58), lh / 2 + U(11), C.Gris)
                end, nil, U(58))
                if peut("RETIRER") then
                    boutonDans(ligne, "Retirer", "teinte", function() action(OP.LOT, function() net.WriteUInt(x.id, 32) end) end,
                        nil, function(lw, lh) return lw - U(98), lh / 2 - U(16), U(84), U(32) end)
                end
            end
            UI.Pied(l, "Chaque arme va dans le sac à dos de celui qui la retire.")
        end,
    }

    ---------------------------------------------------------------- organisation (chef) / appartenance
    E.reseau_orga = {
        Construire = function(p)
            local m = moi()
            local y = UI.Entete(p, "Organisation", "Réglages")
            p.liste = liste(p, y)
            local o = org()
            p.couleur, p.embleme = o and o.couleur or 1, o and o.embleme or 1
            E.reseau_orga.Remplir(p)
        end,
        Remplir = function(p)
            local l = p.liste
            l:Clear() l.n = 0
            local o, m = org(), moi()
            if not o then return vide(l, "Aucune organisation") end
            if m.chef then
                titreSection(l, "Apparence")
                local zone = UI.LigneG(l, U(196), function() end)
                local pas = (l:GetWide() - U(40)) / 5
                for i, c in ipairs(cfg.Couleurs) do
                    local b = vgui.Create("DButton", zone)
                    b:SetText("")
                    b:SetPos(floor(U(14) + pas * ((i - 1) % 5) + pas / 2 - U(14)), (i > 5 and U(52) or U(16)))
                    b:SetSize(U(28), U(28))
                    b.Paint = function(self, bw, bh)
                        if p.couleur == i then UI.Boite(0, 0, bw, bh, bh / 2, C.Blanc) end
                        UI.Boite(U(3), U(3), bw - U(6), bh - U(6), (bh - U(6)) / 2, c)
                    end
                    b.DoClick = function() UI.Son("Toucher") p.couleur = i end
                end
                for i in ipairs(cfg.Emblemes) do
                    local b = vgui.Create("DButton", zone)
                    b:SetText("")
                    b:SetPos(floor(U(14) + pas * ((i - 1) % 5) + pas / 2 - U(17)), (i > 5 and U(140) or U(96)))
                    b:SetSize(U(34), U(34))
                    b.Paint = function(self, bw, bh)
                        local sel = p.embleme == i
                        UI.Boite(0, 0, bw, bh, U(10), sel and LPOrg.Couleur(p.couleur) or C.CarteClaire)
                        UI.Ico(LPOrg.Embleme(i), bw / 2, bh / 2, 16, sel and C.Blanc or C.Gris)
                    end
                    b.DoClick = function() UI.Son("Toucher") p.embleme = i end
                end
                local l2 = UI.Ligne(l, U(58), function() end)
                boutonDans(l2, "Enregistrer l'apparence", "primaire", function()
                    action(OP.REGLAGES, function() net.WriteUInt(p.couleur, 5) net.WriteUInt(p.embleme, 5) end)
                end, "palette", function(lw, lh) return 0, U(10), lw, U(44) end)
                titreSection(l, "Niveau")
                local s = o.suivant
                local ln = carte(l, s and U(156) or U(70), function(self, lw, lh)
                    UI.TexteV(o.niveauNom, F.Nom, U(18), U(28), C.Texte)
                    UI.TexteV(o.membresMax .. " membres", F.Texte, lw - U(18), U(28), C.Gris, 255, 2)
                    if s then
                        local t = math.Clamp(o.influence / math.max(1, s.influence), 0, 1)
                        UI.Boite(U(18), U(48), lw - U(36), U(6), U(3), C.Ligne)
                        UI.Boite(U(18), U(48), (lw - U(36)) * t, U(6), U(3), t >= 1 and C.Vert or C.Bleu)
                        UI.TexteV(UI.Couper("Suivant : " .. s.nom .. " · influence " .. o.influence .. " / " .. s.influence, F.Petit, lw - U(36)), F.Petit, U(18), U(70), C.Gris)
                        UI.TexteV("Coût : " .. LPOrg.Argent(s.cout) .. " pris dans la caisse", F.Petit, U(18), U(90), C.Gris)
                    else
                        UI.TexteV("Niveau maximal", F.Petit, U(18), U(50), C.Gris)
                    end
                end)
                if s then
                    boutonDans(ln, "Passer « " .. s.nom .. " »", "succes", function(self)
                        if not confirmer(self, "Touche encore : " .. LPOrg.Argent(s.cout) .. " pris dans la caisse.") then return end
                        action(OP.NIVEAU)
                    end, "up", function(lw, lh) return U(14), lh - U(52), lw - U(28), U(40) end)
                end
                titreSection(l, "Dissolution")
                local ld = carte(l, U(116), function(self, lw, lh)
                    UI.TexteV("Dissoudre l'organisation", F.Nom, U(18), U(28), C.Texte)
                    UI.TexteV(UI.Couper("La caisse t'est versée, les membres sont libérés", F.Petit, lw - U(36)), F.Petit, U(18), U(50), C.Gris)
                end)
                boutonDans(ld, "Dissoudre", "danger", function(self)
                    if not confirmer(self, "Touche encore : l'organisation sera dissoute définitivement.") then return end
                    action(OP.DISSOUDRE, nil, function(ok) if ok then UI.Remplacer("reseau") end end)
                end, "trash", function(lw, lh) return U(14), lh - U(52), lw - U(28), U(40) end)
            else
                local lq = carte(l, U(130), function(self, lw, lh)
                    UI.TexteV(UI.Couper("Quitter « " .. o.nom .. " »", F.Nom, lw - U(36)), F.Nom, U(18), U(28), C.Texte)
                    UI.TexteV("Tu ne pourras pas rejoindre d'organisation", F.Petit, U(18), U(50), C.Gris)
                    UI.TexteV("pendant " .. LPOrg.Duree(cfg.Creation.DelaiChangement), F.Petit, U(18), U(68), C.Gris)
                end)
                boutonDans(lq, "Quitter", "danger", function(self)
                    if not confirmer(self, "Touche encore pour quitter l'organisation.") then return end
                    action(OP.QUITTER, nil, function(ok) if ok then UI.Remplacer("reseau") end end)
                end, "x", function(lw, lh) return U(14), lh - U(52), lw - U(28), U(40) end)
            end
        end,
    }

    ---------------------------------------------------------------- icône sur l'accueil
    if LPTel.AjouterAppli then
        LPTel.AjouterAppli("reseau", { nom = "Organisation", ecran = "reseau", icone = "users", fond = FOND,
            badge = function() return LPOrg.Badge or 0 end })
    else
        print("[LP:organisations] lp_telephone 1.7.0 requis pour l'icône de l'appli Organisation")
    end
    return true
end

hook.Add("Initialize", "LPOrg.Appli", function()
    if not installer() then
        timer.Simple(3, function() if not installer() then print("[LP:organisations] téléphone introuvable : appli Organisation inactive") end end)
    end
end)
if GAMEMODE and LPTel and LPTel.UI then installer() end

