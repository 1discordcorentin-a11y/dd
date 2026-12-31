-- oink.industries
-- lua source: addons/lp_pompiers/lua/lp_pompiers/cl_tablette.lua
--[[-------------------------------------------------------------------------
    lp_pompiers : tablette des sapeurs-pompiers (client)
    Pages : tableau de bord · interventions (appels 18) · effectifs · radio (cl_radio.lua).
    Ouverture : menu C « Tablette pompiers », commande lp_pompiers_tablette.
    Toutes les données viennent du serveur, qui revérifie chaque action.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPompiers.UI
local C, S = U.C, U.S
local cfg = LPPompiers.Config

local T = { donnees = {}, page = "accueil", Constructeurs = {} }
LPPompiers.TabletteUI = T
local CONSTRUCTEURS = T.Constructeurs

local PAGES = {
    { id = "accueil",       nom = "Tableau de bord", icone = "info" },
    { id = "interventions", nom = "Interventions",   icone = "bell" },
    { id = "effectifs",     nom = "Effectifs",       icone = "users" },
    { id = "radio",         nom = "Radio",           icone = "mic" },
}

local function initiales(nom)
    local s = ""
    for mot in string.gmatch(nom or "", "%S+") do s = s .. string.upper(string.sub(mot, 1, 1)) end
    return string.sub(s, 1, 2)
end
local function entete(p, titre, sous)
    p.PaintEntete = function()
        H.Texte(titre, U.P.Titre, 0, 0, C.Texte)
        if sous then H.Texte(sous, U.P.Petit, 0, U.LH.Titre + S(2), C.Gris) end
    end
end
local function carte(x, y, w, h, a) H.BoiteBord(x, y, w, h, S(14), C.Carte, C.Bord, a) end
local function chargement(w, h)
    for i = 0, 2 do
        local p = (math.sin(RealTime() * 5 - i * 0.7) + 1) / 2
        H.Rond(w / 2 + (i - 1) * S(16), h / 2, S(4), C.Gris, 80 + 175 * p)
    end
end
local function couleurBranche(b) return b == "med" and C.Ambre or C.Accent end
T.Outils = { entete = entete, carte = carte, chargement = chargement }

---------------------------------------------------------------- tableau de bord
CONSTRUCTEURS.accueil = function(p)
    entete(p, "Tableau de bord", "Caserne · données en direct")
    U.Requete(1)
    local P, LH = U.P, U.LH
    p.Paint = function(self, w, h)
        self.PaintEntete()
        local d = T.donnees.accueil
        if not d then return chargement(w, h) end
        local pr = U.Sortie((RealTime() - (self.recu or 0)) / 0.4)
        local a = 255 * pr
        local y0 = S(58)
        local agents, moi = d.agents or {}, d.moi or {}
        local officiers, medecins = 0, 0
        for _, ag in ipairs(agents) do
            if ag.rang >= cfg.RangOfficier then officiers = officiers + 1 end
            if ag.branche == "med" then medecins = medecins + 1 end
        end
        local appels = LPTel and LPTel.BadgeUrgences and LPTel.BadgeUrgences() or (d.appels or 0)
        local stats = {
            { "POMPIERS EN SERVICE", tostring(#agents), officiers .. " officier(s) · " .. medecins .. " médecin(s)", C.Texte },
            { "APPELS 18 OUVERTS", tostring(d.appels or 0), appels > 0 and (appels .. " à prendre") or "Aucun appel en attente", C.AccentC },
            { "MON GRADE", moi.gradeNom or "—", moi.matricule or "", C.Texte },
            { "MON SERVICE", H.Duree(moi.temps or 0), moi.officier and "Officier : gestion des effectifs" or "Promotions par les officiers", C.Ambre },
        }
        local n, gap = #stats, S(12)
        local cw, ch = (w - gap * (n - 1)) / n, S(104)
        for i, s in ipairs(stats) do
            local x = (i - 1) * (cw + gap)
            local dy = (1 - U.Sortie((RealTime() - (self.recu or 0) - i * 0.05) / 0.35)) * S(12)
            carte(x, y0 + dy, cw, ch, a)
            H.Texte(s[1], P.Label, x + S(16), y0 + dy + S(16), C.Doux, a)
            local pol = H.Largeur(s[2], P.Grand) > cw - S(32) and P.Moyen or P.Grand
            H.Texte(H.Couper(s[2], pol, cw - S(32)), pol, x + S(16), y0 + dy + S(16) + LH.Label + S(4), s[4], a)
            H.Texte(H.Couper(s[3], P.Petit, cw - S(32)), P.Petit, x + S(16), y0 + dy + ch - S(16) - LH.Petit, C.Gris, a)
        end
        -- pompiers en service
        local y1 = y0 + ch + S(16)
        local hCol = h - y1
        carte(0, y1, w, hCol, a)
        H.Texte("Pompiers en service", P.Moyen, S(18), y1 + S(16), C.Texte, a)
        local yy = y1 + S(16) + LH.Moyen + S(12)
        if #agents == 0 then H.Texte("Personne n'est en service.", P.Texte, S(18), yy, C.Doux, a) end
        local colW = (w - S(36)) / 2
        for i, ag in ipairs(agents) do
            local col = (i - 1) % 2
            local ligne = math.floor((i - 1) / 2)
            local x = S(18) + col * colW
            local ly = yy + ligne * S(48)
            if ly + S(44) > y1 + hCol - S(8) then break end
            H.Boite(x, ly, colW - S(10), S(42), S(10), C.Champ, a)
            local m = U.Insigne(ag.branche, ag.n)
            if m then
                H.Masque(x + S(6), ly + S(5), S(32), S(32), S(7))
                U.Image(m, x + S(6), ly + S(5), S(32), S(32), a)
                H.FinMasque()
            else
                H.Texte(ag.court, P.Label, x + S(22), ly + (S(42) - LH.Label) / 2, couleurBranche(ag.branche), a, 1)
            end
            H.Texte(H.Couper(ag.nom, P.Gras, colW * 0.45), P.Gras, x + S(48), ly + S(6), C.Texte, a)
            H.Texte(H.Couper(ag.grade, P.Petit, colW * 0.5), P.Petit, x + S(48), ly + S(8) + LH.Gras, C.Gris, a)
            H.Texte(ag.mat, P.Petit, x + colW - S(22), ly + (S(42) - LH.Petit) / 2, C.Doux, a, 2)
        end
    end
    p.Maj = function(self, typ) if typ == "accueil" then self.recu = RealTime() end end
    p.Think = function(self)
        if (self.prochain or 0) < RealTime() then
            self.prochain = RealTime() + 15
            if self.recu then U.Requete(1) end
        end
    end
end

---------------------------------------------------------------- interventions (appels 18 du téléphone maison)
CONSTRUCTEURS.interventions = function(p)
    entete(p, "Interventions", "Appels 18 reçus des téléphones · position jointe · tout pompier en service peut prendre ou assigner")
    local P, LH = U.P, U.LH
    if not (LPTel and LPTel.Centrale and LPTel.CentraleAction) then
        p.Paint = function(self)
            self.PaintEntete()
            H.Texte("Le téléphone maison (lp_telephone) n'est pas installé sur le serveur.", P.Texte, 0, S(70), C.Doux)
        end
        return
    end
    local CEN, URG = LPTel.CENTRALE, LPTel.URG
    local ETATS = { [URG.ENVOYE] = "À prendre", [URG.PRIS] = "Pris en charge", [URG.SUR_PLACE] = "Sur place" }
    local function couleur(s) return s.etat == URG.ENVOYE and C.Accent or (s.etat == URG.PRIS and C.Ambre or C.Vert) end
    local choisi
    local function signalement(id)
        for _, s in ipairs(LPTel.Centrale.liste or {}) do if s.id == id then return s end end
    end
    p.Paint = function(self)
        self.PaintEntete()
        if #(LPTel.Centrale.liste or {}) == 0 then
            H.Texte("Aucun appel en cours.", P.Moyen, S(190), S(150), C.Texte, 255, 1)
            H.Texte("Les appels 18 arrivent ici dès qu'un témoin compose le 18.", P.Petit, S(190), S(150) + LH.Moyen + S(6), C.Gris, 255, 1)
        end
    end
    local liste = U.Defilement(p)
    liste:SetPos(0, S(58))
    local detail = vgui.Create("EditablePanel", p)
    p.PerformLayout = function(_, w, h)
        liste:SetSize(S(380), h - S(58))
        detail:SetPos(S(396), S(58))
        detail:SetSize(w - S(396), h - S(58))
    end

    local function remplirListe()
        liste:Clear()
        for i, s in ipairs(LPTel.Centrale.liste or {}) do
            local b = liste:Add("DButton")
            b:SetText("")
            b:Dock(TOP) b:SetTall(S(84)) b:DockMargin(0, 0, S(6), S(8))
            b.v = 0
            U.Echelonner(b, i)
            b.Paint = function(self, w, h)
                local pr = U.Progression(self)
                local a, dx = 255 * pr, (1 - pr) * S(12)
                self.v = U.Approche(self.v, choisi == s.id and 1 or (self:IsHovered() and 0.4 or 0), 14)
                H.Boite(dx, 0, w - dx, h, S(12), H.Melange(C.Carte, C.Actif, self.v), a)
                local c = couleur(s)
                if s.etat == URG.ENVOYE then H.Rond(dx + S(22), S(24), S(6) + S(4) * ((RealTime() * 1.2) % 1), c, 120 * a / 255) end
                H.Rond(dx + S(22), S(24), S(5), c, a)
                H.Texte("18 · " .. s.categorie, P.Gras, dx + S(38), S(14), C.Texte, a)
                H.Texte(os.date("%H:%M", s.cree), P.Petit, w - S(14), S(16), C.Gris, a, 2)
                H.Texte(H.Couper(s.texte, P.Petit, w - dx - S(52)), P.Petit, dx + S(38), S(14) + LH.Gras + S(4), { 214, 219, 228 }, a)
                local etat = ETATS[s.etat] .. (s.agent ~= "" and (" · " .. s.agent) or "")
                H.Texte(H.Couper(LPTel.Distance(s.x, s.y, s.z) .. " · " .. etat, P.Petit, w - dx - S(52)), P.Petit, dx + S(38), h - S(14) - LH.Petit, c, a)
            end
            b.DoClick = function() choisi = s.id p:Detail() surface.PlaySound("ui/buttonclick.wav") end
        end
    end

    local function empreinte(s)
        if not s then return "" end
        local d = LPTel.Centrale.droits or {}
        return s.id .. ":" .. s.etat .. ":" .. s.agent .. ":" .. #(s.fil or {}) .. ":" .. #(LPTel.Centrale.agents or {}) .. ":" .. tostring(d.prendre) .. tostring(d.assigner)
    end
    function p:Detail()
        local gardee = IsValid(self.saisie) and self.saisie:GetText() or ""
        detail:Clear()
        detail.Think, detail.PerformLayout = nil, nil
        local s = choisi and signalement(choisi)
        self.empreinte = empreinte(s)
        if not s then
            detail.Paint = function(_, w, h)
                if #(LPTel.Centrale.liste or {}) == 0 then return end
                H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
                H.Texte("Choisis un appel à gauche.", P.Texte, w / 2, h / 2 - LH.Texte / 2, C.Gris, 255, 1)
            end
            return
        end
        local recu = RealTime()
        local lignes = H.Lignes(s.texte, P.Texte, S(560), 4)
        detail.Paint = function(_, w)
            local sg = signalement(choisi) or s
            local a = 255 * U.Sortie((RealTime() - recu) / 0.3)
            carte(0, 0, w, S(196), a)
            H.Boite(S(18), S(18), S(44), S(44), S(12), H.Melange(C.Accent, C.Voile, 0.15), a)
            H.Icone("siren", S(40), S(40), S(22), C.Blanc, a)
            H.Texte("Appel 18 · " .. sg.categorie, P.Moyen, S(76), S(18), C.Texte, a)
            H.Texte("Reçu à " .. os.date("%H:%M", sg.cree) .. " · ligne " .. LPTel.Formater(sg.numero), P.Petit, S(76), S(18) + LH.Moyen + S(4), C.Gris, a)
            local pastille = ETATS[sg.etat] .. (sg.agent ~= "" and (" · " .. sg.agent) or "")
            U.Pastille(pastille, w - S(18) - H.Largeur(pastille, P.Label) - S(20), S(24), H.Melange(couleur(sg), C.Voile, 0.65), couleur(sg), a)
            for i, l in ipairs(lignes) do H.Texte(l, P.Texte, S(18), S(80) + (i - 1) * (LH.Texte + S(3)), { 226, 230, 238 }, a) end
            H.Icone("target", S(26), S(196) - S(22), S(14), C.BleuC, a)
            H.Texte(LPTel.Distance(sg.x, sg.y, sg.z), P.Gras, S(40), S(196) - S(22) - LH.Gras / 2, C.BleuC, a)
            H.Texte("ÉCHANGES AVEC L'APPELANT", P.Label, 0, S(342), C.Doux, a)
        end
        local x = 0
        local function bouton(texte, style, fn, larg)
            local b = U.Bouton(detail, texte, style, fn)
            b:SetPos(x, S(206)) b:SetSize(larg, S(38))
            x = x + larg + S(8)
            return b
        end
        local droits = LPTel.Centrale.droits or { prendre = true, assigner = true }
        local prendre = bouton("Prendre en charge", "succes", function() LPTel.CentraleAction(CEN.PRENDRE, function() net.WriteUInt(s.id, 32) end) end, S(190))
        prendre:SetActif(droits.prendre ~= false and s.agentUid ~= LocalPlayer():UserID())
        bouton(LPTel.Suivis[s.id] and "Repère affiché" or "Afficher le repère", "neutre", function(self)
            LPTel.Suivis[s.id] = not LPTel.Suivis[s.id] or nil
            self.texte = LPTel.Suivis[s.id] and "Repère affiché" or "Afficher le repère"
        end, S(170))
        local motifs = vgui.Create("EditablePanel", detail)
        motifs:SetPos(0, S(252)) motifs:SetSize(S(600), S(38))
        motifs:SetVisible(false)
        bouton("Clôturer", "danger", function() motifs:SetVisible(not motifs:IsVisible()) end, S(120))
        local mx = 0
        for i = 1, 3 do
            local b = U.Bouton(motifs, LPTel.MOTIF[i], i == 2 and "danger" or "neutre", function()
                LPTel.CentraleAction(CEN.CLORE, function() net.WriteUInt(s.id, 32) net.WriteUInt(i, 2) end)
            end)
            b:SetPos(mx, 0) b:SetSize(S(140), S(34))
            mx = mx + S(148)
        end
        -- assigner à un autre pompier en service
        local assign = vgui.Create("EditablePanel", detail)
        assign:SetPos(0, S(252))
        local ax = S(96)
        if droits.assigner ~= false then
            assign.Paint = function(_, w, h) H.Texte("ASSIGNER À", P.Label, 0, (h - LH.Label) / 2, C.Doux) end
            local maxW = detail:GetWide() > 0 and detail:GetWide() or S(640)
            for _, ag in ipairs(LPTel.Centrale.agents or {}) do
                if ag.uid ~= s.agentUid then
                    local bw = H.Largeur(ag.nom, P.Bouton) + S(28)
                    if ax + bw > maxW then break end
                    local b = U.Bouton(assign, ag.nom, "fantome", function()
                        LPTel.CentraleAction(CEN.ASSIGNER, function() net.WriteUInt(s.id, 32) net.WriteUInt(ag.uid, 16) end)
                    end)
                    b:SetPos(ax, 0) b:SetSize(bw, S(34))
                    ax = ax + bw + S(6)
                end
            end
        end
        assign:SetSize(math.max(ax, S(100)), S(34))
        detail.Think = function() if IsValid(assign) and IsValid(motifs) then assign:SetVisible(not motifs:IsVisible()) end end

        local fil = U.Defilement(detail)
        local saisie = U.Champ(detail, "Répondre à l'appelant (signé « Sapeurs-pompiers »)…")
        saisie:SetText(gardee)
        self.saisie = saisie
        local envoyer = U.Bouton(detail, "Envoyer", "primaire", function()
            local t = string.Trim(saisie:GetText())
            if t == "" then return end
            saisie:SetText("")
            LPTel.CentraleAction(CEN.MESSAGE, function() net.WriteUInt(s.id, 32) net.WriteString(t) end)
        end)
        saisie.OnEnter = function() envoyer:DoClick() end
        detail.PerformLayout = function(_, w, h)
            if not (IsValid(fil) and IsValid(saisie) and IsValid(envoyer)) then return end
            fil:SetPos(0, S(362)) fil:SetSize(w, h - S(362) - S(52))
            saisie:SetPos(0, h - S(40)) saisie:SetSize(w - S(130), S(40))
            envoyer:SetPos(w - S(120), h - S(40)) envoyer:SetSize(S(120), S(40))
        end
        local messages = { { s = false, t = s.texte } }
        for _, m in ipairs(s.fil or {}) do messages[#messages + 1] = m end
        for _, m in ipairs(messages) do
            local l = H.Lignes(m.t, P.Texte, S(460), 6)
            local pnl = fil:Add("DPanel")
            pnl:Dock(TOP)
            pnl:SetTall(#l * (LH.Texte + S(2)) + LH.Label + S(26))
            pnl:DockMargin(0, 0, S(8), S(6))
            pnl.Paint = function(_, w, h)
                local larg = S(40)
                for _, t in ipairs(l) do larg = math.max(larg, H.Largeur(t, P.Texte)) end
                larg = math.max(larg, H.Largeur(m.s and m.n or "Appelant", P.Label)) + S(28)
                local xx = m.s and (w - larg) or 0
                H.Boite(xx, 0, larg, h, S(14), m.s and C.AccentF or C.Champ)
                H.Texte(m.s and m.n or "Appelant", P.Label, xx + S(14), S(8), m.s and C.AccentC or C.BleuC)
                for i, t in ipairs(l) do H.Texte(t, P.Texte, xx + S(14), S(10) + LH.Label + (i - 1) * (LH.Texte + S(2)), C.Texte) end
            end
        end
        timer.Simple(0, function() if IsValid(fil) then fil:InvalidateLayout(true) fil:GetVBar():SetScroll(fil:GetCanvas():GetTall()) end end)
        detail:InvalidateLayout(true)
    end

    p.Centrale = function()
        if choisi and not signalement(choisi) then choisi = nil end
        remplirListe()
        if empreinte(choisi and signalement(choisi)) ~= p.empreinte or not choisi then p:Detail() end
    end
    hook.Add("LPTel_Centrale", p, function() if IsValid(p) then p.Centrale() end end)
    p.Centrale()
    LPTel.CentraleAction(CEN.LISTE)
end

---------------------------------------------------------------- effectifs
CONSTRUCTEURS.effectifs = function(p)
    entete(p, "Effectifs", "Tout pompier qui prend le métier apparaît ici · promotions par les officiers (dès Lieutenant)")
    U.Requete(2)
    local P, LH = U.P, U.LH
    local filtre, choisi = "tous", nil
    p.Paint = function(self, w, h)
        self.PaintEntete()
        if not T.donnees.effectifs then chargement(w, h) end
    end
    local filtres = vgui.Create("EditablePanel", p)
    filtres:SetPos(0, S(58)) filtres:SetTall(S(32))
    for _, f in ipairs({ { "tous", "Tous" }, { "service", "En service" }, { "officiers", "Officiers" }, { "med", "Médecins" } }) do
        local o = vgui.Create("DButton", filtres)
        o:SetText("")
        o:Dock(LEFT) o:DockMargin(0, 0, S(6), 0)
        o:SetWide(H.Largeur(f[2], P.Gras) + S(28))
        o.v = 0
        o.Paint = function(self, w, h)
            self.v = U.Approche(self.v, filtre == f[1] and 1 or (self:IsHovered() and 0.25 or 0), 14)
            H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, C.Blanc, self.v * 0.92))
            H.Texte(f[2], P.Gras, w / 2, (h - LH.Gras) / 2, H.Melange(C.Gris, { 17, 17, 17 }, self.v), 255, 1)
        end
        o.DoClick = function() filtre = f[1] p:Remplir() end
    end
    local liste = U.Defilement(p)
    liste:SetPos(0, S(102))
    local detail = vgui.Create("EditablePanel", p)
    p.PerformLayout = function(_, w, h)
        local dW = S(340)
        filtres:SetWide(w - dW - S(16))
        liste:SetSize(w - dW - S(16), h - S(102))
        detail:SetPos(w - dW, S(58))
        detail:SetSize(dW, h - S(58))
    end

    local function construireDetail()
        detail:Clear()
        local d = T.donnees.effectifs
        if not d or not choisi then
            detail.Paint = function(_, w, h)
                H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
                local l = H.Lignes("Choisis un pompier pour voir sa fiche et son grade.", P.Texte, w - S(40), 3)
                for i, t in ipairs(l) do H.Texte(t, P.Texte, w / 2, h / 2 - S(20) + (i - 1) * (LH.Texte + S(3)), C.Gris, 255, 1) end
            end
            return
        end
        local ag, moi = choisi, d.moi or {}
        local recu = RealTime()
        local soi = ag.id == moi.id
        local b, n = LPPompiers.Actif(ag)
        local gd = LPPompiers.GradeDef(b, n)
        local estMed = LPPompiers.EstMedecin(ag)
        local maintenant = d.maintenant or os.time()
        local suspendu = ag.susp and ag.susp > maintenant
        detail.Paint = function(_, w, h)
            local a = 255 * U.Sortie((RealTime() - recu) / 0.3)
            H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord, a)
            H.Rond(S(44), S(44), S(26), C.Actif, a)
            H.Texte(initiales(ag.nom), P.Moyen, S(44), S(44) - LH.Moyen / 2, C.Gris, a, 1)
            H.Texte(H.Couper(ag.nom, P.Moyen, w - S(96)), P.Moyen, S(82), S(24), C.Texte, a)
            H.Texte(ag.mat .. " · " .. H.Duree(ag.temps or 0) .. " de service", P.Petit, S(82), S(24) + LH.Moyen + S(3), C.Gris, a)
            H.Texte(estMed and "GRADE · SPÉCIALITÉ MÉDECIN" or "GRADE", P.Label, S(18), S(96), estMed and C.Ambre or C.Doux, a)
            local m = U.Insigne(b, n)
            local gx = S(18)
            if m then
                H.Masque(gx, S(96) + LH.Label + S(4), S(40), S(40), S(8))
                U.Image(m, gx, S(96) + LH.Label + S(4), S(40), S(40), a)
                H.FinMasque()
                gx = gx + S(48)
            end
            H.Texte(H.Couper(gd and gd.nom or "?", P.Moyen, w - gx - S(110)), P.Moyen, gx, S(96) + LH.Label + S(4) + (S(40) - LH.Moyen) / 2, C.Texte, a)
            if suspendu then
                H.Texte("Mis à pied jusqu'au " .. os.date("%d/%m à %H:%M", ag.susp), P.Petit, S(18), S(96) + LH.Label + S(52), C.AccentC, a)
            end
            if soi and not moi.staff then H.Texte("C'est ta fiche : un officier doit la modifier.", P.Petit, S(18), h - S(28), C.Doux, a) end
        end
        local function envoyer(action, valeur)
            net.Start("LPPompiers.Agent")
                net.WriteUInt(ag.id, 32)
                net.WriteUInt(action, 3)
                net.WriteString(valeur or "")
            net.SendToServer()
        end
        -- droits calculés comme sur le serveur (qui revérifie tout)
        local droits = soi and {} or LPPompiers.Droits({ grade = moi.grade, med = moi.med }, ag)
        local W = detail:GetWide()
        if droits.retrograder then
            local moins = U.Bouton(detail, "−", "neutre", function() envoyer(2) end)
            moins:SetPos(W - S(18) - S(84), S(110)) moins:SetSize(S(40), S(36))
        end
        if droits.promouvoir then
            local plus = U.Bouton(detail, "+", "primaire", function() envoyer(1) end)
            plus:SetPos(W - S(18) - S(40), S(110)) plus:SetSize(S(40), S(36))
        end
        local y = S(190)
        -- spécialité médecin (1.2.0 : le grade ne change pas)
        if (droits.branche or moi.staff) and not (soi and not moi.staff) then
            local donner = not estMed
            local bb = U.Bouton(detail, donner and "Affecter à la spécialité médecin" or "Retirer de la spécialité médecin", donner and "ambre" or "neutre",
                function() envoyer(3, donner and "1" or "0") end)
            bb:SetPos(S(18), y) bb:SetSize(W - S(36), S(38))
            y = y + S(50)
        end
        -- staff : grade au choix (13 grades ; la spécialité médecin se règle avec le bouton au-dessus)
        if moi.staff then
            local lab = vgui.Create("DPanel", detail)
            lab:SetPos(S(18), y) lab:SetSize(W - S(36), LH.Label + S(4))
            lab.Paint = function() H.Texte("STAFF · FIXER LE GRADE", P.Label, 0, 0, C.Ambre) end
            y = y + LH.Label + S(10)
            local function grille(br, liste, parLigne)
                local cw = (W - S(36) - S(6) * (parLigne - 1)) / parLigne
                for i, def in ipairs(liste) do
                    local col, ligne = (i - 1) % parLigne, math.floor((i - 1) / parLigne)
                    local c = vgui.Create("DButton", detail)
                    c:SetText("")
                    c:SetPos(S(18) + col * (cw + S(6)), y + ligne * S(36))
                    c:SetSize(cw, S(30))
                    c:SetTooltip(def.nom)
                    c.v = 0
                    c.Paint = function(self, w, hh)
                        local actuel = b == br and n == i
                        self.v = U.Approche(self.v, actuel and 1 or (self:IsHovered() and 0.35 or 0), 14)
                        H.Boite(0, 0, w, hh, hh / 2, H.Melange(C.Champ, br == "med" and C.AmbreF or C.AccentF, self.v))
                        H.Texte(def.court, P.Label, w / 2, (hh - LH.Label) / 2, H.Melange(C.Gris, br == "med" and C.Ambre or C.AccentC, self.v), 255, 1)
                    end
                    c.DoClick = function()
                        if b == br and n == i then return end
                        surface.PlaySound("ui/buttonclick.wav")
                        envoyer(7, br .. ":" .. i)
                    end
                end
                y = y + math.ceil(#liste / parLigne) * S(36)
            end
            grille("sp", cfg.Grades.sp, 5)
            y = y + S(10)
        end
        -- mise à pied (bas du panneau)
        if droits.sanctionner or (moi.staff and not soi) then
            local yb = detail:GetTall() - S(128)
            if moi.staff and yb < y then yb = y end
            local lab = vgui.Create("DPanel", detail)
            lab:SetPos(S(18), yb) lab:SetSize(W - S(36), LH.Label + S(4))
            lab.Paint = function() H.Texte("MISE À PIED", P.Label, 0, 0, C.Doux) end
            yb = yb + LH.Label + S(10)
            if suspendu then
                local bt = U.Bouton(detail, "Lever la mise à pied", "neutre", function() envoyer(6) end)
                bt:SetPos(S(18), yb) bt:SetSize(W - S(36), S(40))
            else
                local durees = cfg.DureesMiseAPied
                local duree = durees[1]
                local x = S(18)
                local cw = (W - S(36) - S(6) * (#durees - 1)) / #durees
                for _, hh in ipairs(durees) do
                    local c = vgui.Create("DButton", detail)
                    c:SetText("")
                    c:SetPos(x, yb) c:SetSize(cw, S(32))
                    c.v = 0
                    local t = hh >= 24 and ((hh / 24) .. " j") or (hh .. " h")
                    c.Paint = function(self, w, h2)
                        self.v = U.Approche(self.v, duree == hh and 1 or 0, 14)
                        H.Boite(0, 0, w, h2, h2 / 2, H.Melange(C.Champ, C.AccentF, self.v))
                        H.Texte(t, P.Gras, w / 2, (h2 - LH.Gras) / 2, H.Melange(C.Gris, C.AccentC, self.v), 255, 1)
                    end
                    c.DoClick = function() duree = hh surface.PlaySound("ui/buttonclick.wav") end
                    x = x + cw + S(6)
                end
                local bt = U.Bouton(detail, "Mettre à pied", "danger", function() envoyer(5, tostring(duree)) end)
                bt:SetPos(S(18), yb + S(40)) bt:SetSize(W - S(36), S(40))
            end
        end
    end

    function p:Remplir()
        liste:Clear()
        local d = T.donnees.effectifs
        if not d then return end
        local rang = 0
        for _, ag in ipairs(d.agents or {}) do
            local ok = filtre == "tous" or (filtre == "service" and ag.enService) or (filtre == "officiers" and LPPompiers.EstOfficier(ag))
                or (filtre == "med" and (ag.med or 0) > 0)
            if ok then
                rang = rang + 1
                local l = liste:Add("DButton")
                l:SetText("")
                l:Dock(TOP) l:SetTall(S(56)) l:DockMargin(0, 0, S(8), S(4))
                l.v = 0
                U.Echelonner(l, math.min(rang, 16))
                local b, n = LPPompiers.Actif(ag)
                local gd = LPPompiers.GradeDef(b, n)
                local coul = couleurBranche(LPPompiers.EstMedecin(ag) and "med" or "sp")
                l.Paint = function(self, w, h)
                    local pr = U.Progression(self)
                    local a, dx = 255 * pr, (1 - pr) * S(14)
                    self.v = U.Approche(self.v, (choisi and choisi.id == ag.id) and 1 or (self:IsHovered() and 0.4 or 0), 14)
                    H.Boite(dx, 0, w - dx, h, S(12), H.Melange(C.Carte, C.Actif, self.v), a)
                    H.Boite(dx, S(12), S(3), h - S(24), S(2), coul, a)
                    H.Texte(H.Couper(ag.nom, P.Gras, w * 0.3), P.Gras, dx + S(16), S(10), C.Texte, a)
                    H.Texte(ag.mat, P.Petit, dx + S(16), S(10) + LH.Gras + S(3), C.Doux, a)
                    local gx = dx + w * 0.34
                    local m = U.Insigne(b, n)
                    if m then
                        H.Masque(gx, (h - S(32)) / 2, S(32), S(32), S(7))
                        U.Image(m, gx, (h - S(32)) / 2, S(32), S(32), a)
                        H.FinMasque()
                        gx = gx + S(40)
                    end
                    H.Texte(H.Couper(gd and gd.nom or "?", P.Texte, w * 0.42), P.Texte, gx, (h - LH.Texte) / 2, C.Gris, a)
                    if ag.susp and ag.susp > (d.maintenant or os.time()) then
                        local t = "Mis à pied"
                        U.Pastille(t, w - S(14) - H.Largeur(t, P.Label) - S(16), (h - S(20)) / 2, C.AccentF, C.AccentC, a)
                    elseif ag.enService then
                        H.Rond(w - S(20), h / 2, S(4), C.Vert, a)
                    else
                        H.Texte(ag.vu and U.Date(ag.vu) or "—", P.Petit, w - S(14), (h - LH.Petit) / 2, C.Doux, a, 2)
                    end
                end
                l.DoClick = function() choisi = ag construireDetail() surface.PlaySound("ui/buttonclick.wav") end
            end
        end
    end

    p.Maj = function(self, typ)
        if typ ~= "effectifs" then return end
        if choisi then
            for _, ag in ipairs(T.donnees.effectifs.agents or {}) do if ag.id == choisi.id then choisi = ag end end
        end
        self:Remplir()
        construireDetail()
    end
    p:InvalidateLayout(true)
    if T.donnees.effectifs then p:Maj("effectifs") else construireDetail() end
end

---------------------------------------------------------------- tablette
function LPPompiers.OuvrirTablette(page)
    if not LPPompiers.EnService(LocalPlayer()) then return H.Notifier("La tablette est réservée aux pompiers en service.", 1) end
    if LocalPlayer():GetNW2Bool("LPPol_Menotte", false) then return H.Notifier("Impossible : tu as les mains attachées.", 1) end
    if IsValid(T.voile) then if page then T.Aller(page) end return end
    T.page = page or T.page or "accueil"
    local P, LH = U.P, U.LH
    local voile, f = U.Ouvrir(S(1320), S(840), {
        garder = function() return LPPompiers.EnService(LocalPlayer()) and not LocalPlayer():GetNW2Bool("LPPol_Menotte", false) end,
        fermer = function() T.voile = nil end,
    })
    T.voile = voile
    local cadre = S(16)
    local W, Ht = f:GetWide(), f:GetTall()
    f.Paint = function(_, w, h)
        H.Boite(0, 0, w, h, S(40), { 5, 7, 11 })
        H.Boite(1, 1, w - 2, h - 2, S(39), { 11, 20, 40 })
        H.Boite(cadre, cadre, w - cadre * 2, h - cadre * 2, S(26), C.Fond)
        H.Rond(w / 2, cadre / 2, S(3), { 27, 41, 66 })
    end
    local ecran = vgui.Create("EditablePanel", f)
    ecran:SetPos(cadre, cadre)
    ecran:SetSize(W - cadre * 2, Ht - cadre * 2)

    local navW = S(250)
    local nav = vgui.Create("EditablePanel", ecran)
    nav:SetPos(0, 0)
    nav:SetSize(navW, ecran:GetTall())
    nav.Paint = function(_, w, h)
        H.Boite(0, 0, w, h, S(26), C.Nav)
        H.Rect(w - S(26), 0, S(26), h, C.Nav)
        H.Rect(w - 1, 0, 1, h, { 27, 41, 66 })
        U.Embleme(S(20), S(22), S(44))
        H.Texte("Sapeurs-pompiers", P.Moyen, S(74), S(26), C.Texte)
        H.Texte("Liberty Paris", P.Petit, S(74), S(26) + LH.Moyen + S(2), C.Doux)
        U.CarteGrade(S(12), h - S(104), w - S(24), LocalPlayer(), 255)
    end
    local contenu = vgui.Create("EditablePanel", ecran)
    contenu:SetPos(navW + S(28), S(26))
    contenu:SetSize(ecran:GetWide() - navW - S(56), ecran:GetTall() - S(52))

    local y = S(96)
    for _, pg in ipairs(PAGES) do
        local b = vgui.Create("DButton", nav)
        b:SetText("")
        b:SetPos(S(14), y)
        b:SetSize(navW - S(28), S(42))
        b.v = 0
        b.Paint = function(self, w, h)
            local actif = T.page == pg.id
            self.v = U.Approche(self.v, actif and 1 or (self:IsHovered() and 0.45 or 0), 14)
            if self.v > 0.01 then H.Boite(0, 0, w, h, S(10), H.Melange(C.Nav, C.Actif, self.v)) end
            if actif then H.Boite(0, S(11), S(3), h - S(22), S(2), C.Accent) end
            local col = H.Melange(C.Gris, C.Texte, self.v)
            H.Icone(H.AIcone(pg.icone) and pg.icone or "info", S(26), h / 2, S(16), col)
            H.Texte(pg.nom, P.Gras, S(46), (h - LH.Gras) / 2, col)
            if pg.id == "interventions" and LPTel and LPTel.BadgeUrgences then
                local nb = LPTel.BadgeUrgences()
                if nb > 0 then
                    local t = tostring(nb)
                    local bw = math.max(S(22), H.Largeur(t, P.Petit) + S(12))
                    H.Boite(w - S(10) - bw, (h - S(22)) / 2, bw, S(22), S(11), C.Accent)
                    H.Texte(t, P.Petit, w - S(10) - bw / 2, (h - LH.Petit) / 2, C.Blanc, 255, 1)
                end
            end
        end
        b.DoClick = function() T.Aller(pg.id) surface.PlaySound("ui/buttonclick.wav") end
        y = y + S(46)
    end

    function T.Aller(id)
        if not CONSTRUCTEURS[id] then return end
        T.page = id
        local ancien = T.panneau
        if IsValid(ancien) then
            ancien:SetMouseInputEnabled(false)
            ancien:AlphaTo(0, 0.1, 0, function() if IsValid(ancien) then ancien:Remove() end end)
        end
        local p = vgui.Create("EditablePanel", contenu)
        p:SetSize(contenu:GetWide(), contenu:GetTall())
        p:SetPos(0, S(10))
        p:SetAlpha(0)
        p:AlphaTo(255, 0.22, 0.06)
        p:MoveTo(0, 0, 0.3, 0.06, 0.3)
        T.panneau = p
        CONSTRUCTEURS[id](p)
    end
    T.Aller(T.page)
end

for _, typ in ipairs({ "accueil", "effectifs" }) do
    LPPompiers.Recu[typ] = function(d)
        T.donnees[typ] = d
        if IsValid(T.panneau) and T.panneau.Maj then T.panneau:Maj(typ) end
    end
end

concommand.Add("lp_pompiers_tablette", function() LPPompiers.OuvrirTablette() end)

