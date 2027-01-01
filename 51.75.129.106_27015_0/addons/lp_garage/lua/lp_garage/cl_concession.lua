-- oink.industries
-- lua source: addons/lp_garage/lua/lp_garage/cl_concession.lua
--[[-------------------------------------------------------------------------
    lp_garage : fenêtre de concession (client)
    Catalogue à gauche, aperçu 3D tournant au centre (glisser : tourner, molette : zoom),
    fiche, teinte et paiement à droite. Le serveur relit tout (prix, concession, règles).
---------------------------------------------------------------------------]]
local G = LPGarage
local H = LPHud
local U = G.UI
if not H or not U then return end
local S = H.S
local C, P, L = U.C, U.P, U.L
local cfg = G.Config

local CATEGORIES = { citadine = "Citadine", berline = "Berline", suv = "SUV / 4x4", sport = "Sportive", utilitaire = "Utilitaire", moto = "Deux-roues" }

local etat = { classe = nil, couleur = 1, banque = false, confirmer = 0 }
local function peinture()
    return etat.essai or cfg.Couleurs[etat.couleur] or etat.perso or cfg.Couleurs[1]
end

-- modèle envoyé par le serveur (fiable), sinon lu dans la classe côté client
local modelesServeur = {}
local function modeleDe(classe)
    if modelesServeur[classe] then return modelesServeur[classe] end
    local t = scripted_ents.Get(classe)
    return t and t.ChassisModel or nil
end

---------------------------------------------------------------- aperçu 3D
local function apercu(parent)
    local mp = vgui.Create("DModelPanel", parent)
    mp:SetFOV(38)
    mp.zoom, mp.lacet, mp.glisse = 1, 30, nil
    mp:SetAmbientLight(Color(70, 75, 90))
    mp:SetDirectionalLight(BOX_TOP, Color(255, 250, 240))
    mp:SetDirectionalLight(BOX_FRONT, Color(170, 175, 190))
    mp:SetDirectionalLight(BOX_RIGHT, Color(110, 115, 130))
    function mp:Charger(classe)
        self.classe = classe
        local m = modeleDe(classe)
        self.manque = not m or m == "" or not file.Exists(m, "GAME")
        self.chemin = m
        if self.manque then
            if IsValid(self.Entity) then self.Entity:Remove() end
            self.Entity, self.centre = nil, nil
            return
        end
        self:SetModel(m)
        local ent = self.Entity
        if not IsValid(ent) then return end
        if G.AppliquerApparence then G.AppliquerApparence(self, ent, classe) end      -- 1.9.2 : livrée du véhicule
        local mins, maxs = ent:GetRenderBounds()
        self.centre = (mins + maxs) / 2
        self.rayon = math.max(mins:Distance(maxs) / 2, 40)
    end
    local dessinBase = mp.DrawModel
    function mp:DrawModel()
        dessinBase(self)
        if G.DessinerAccessoires then G.DessinerAccessoires(self, self.Entity) end
    end
    function mp:OnRemove() if G.RetirerAccessoires then G.RetirerAccessoires(self) end end
    function mp:LayoutEntity(ent)
        if not self.centre then return end
        if self.glisse then
            local x = gui.MouseX()
            self.lacet = self.lacet + (x - self.glisse) * 0.5
            self.glisse = x
        else
            self.lacet = self.lacet + FrameTime() * 14
        end
        ent:SetAngles(Angle(0, self.lacet % 360, 0))
        local c = peinture()
        if self.teinte ~= c then
            self.teinte = c
            self:SetColor(Color(c[2], c[3], c[4]))
        end
        local dist = self.rayon / math.tan(math.rad(self:GetFOV() / 2)) * self.zoom
        self:SetCamPos(self.centre + Vector(dist * 0.86, 0, dist * 0.32))
        self:SetLookAt(self.centre + Vector(0, 0, -self.rayon * 0.05))
    end
    function mp:OnMousePressed(code) if code == MOUSE_LEFT then self.glisse = gui.MouseX() self:MouseCapture(true) end end
    function mp:OnMouseReleased(code) if code == MOUSE_LEFT then self.glisse = nil self:MouseCapture(false) end end
    function mp:OnMouseWheeled(d) self.zoom = math.Clamp(self.zoom - d * 0.08, 0.6, 1.5) return true end
    local paintBase = mp.Paint
    function mp:Paint(w, h)
        H.Boite(0, 0, w, h, S(14), C.Carte, 255)
        -- sol : ellipse douce sous le véhicule
        H.Boite(w * 0.12, h * 0.72, w * 0.76, S(18), S(9), C.Marine, 140)
        if self.manque then
            H.Texte("Aperçu indisponible", P.Gras, w / 2, h / 2 - L.Gras, C.Doux, 255, 1)
            H.Texte(self.chemin and ("Modèle introuvable : " .. self.chemin) or "Modèle inconnu pour cette classe", P.Petit, w / 2, h / 2 + S(4), C.Doux, 255, 1)
            return
        end
        paintBase(self, w, h)
        H.Texte("Glisser pour tourner · molette pour zoomer", P.Petit, w / 2, h - L.Petit - S(10), C.Doux, 200, 1)
    end
    return mp
end

---------------------------------------------------------------- fenêtre
function G.OuvrirConcession(d)
    local conc = G.Concession(d.ref)
    if not conc then return end
    local w, h = S(1040), S(620)
    local p, neuve = U.Cadre("concession", w, h, d.nom or conc.nom, conc.sous or "Concession", "card", d.e)
    p.D = d
    for k, m in pairs(d.mo or {}) do modelesServeur[k] = m end
    for k, ap in pairs(d.ap or {}) do if istable(ap) and G.Apparences then G.Apparences[k] = ap end end      -- 1.9.2
    if neuve then
        etat.classe, etat.essai, etat.perso = nil, nil, nil
        etat.couleur, etat.banque, etat.confirmer = 1, false, 0
    end
    if not etat.classe or not G.Vehicule(etat.classe) or G.Vehicule(etat.classe).conc ~= conc.id then
        etat.classe = conc.vehicules[1] and conc.vehicules[1][1]
    end
    if not neuve then
        if IsValid(p.Apercu) and (p.Apercu.classe ~= etat.classe or p.Apercu.manque) then p.Apercu:Charger(etat.classe) end
        return
    end

    local top, bas = S(88), S(24)
    local colG, colD = S(290), S(250)
    local hCorps = h - top - bas

    -- catalogue
    local liste = vgui.Create("DScrollPanel", p)
    liste:SetPos(S(24), top)
    liste:SetSize(colG, hCorps)
    local vbar = liste:GetVBar()
    vbar:SetWide(S(6))
    function vbar:Paint() end
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    function vbar.btnGrip:Paint(bw, bh) H.Boite(0, 0, bw, bh, S(3), C.Bord, 255) end
    local typeCourant
    for _, v in ipairs(conc.vehicules) do
        local classe = v[1]
        -- titre de rubrique (Voitures, Deux-roues, Utilitaires) à chaque changement de type
        if (v[5] or "voiture") ~= typeCourant then
            typeCourant = v[5] or "voiture"
            local titre = G.NomType(typeCourant)
            local t = vgui.Create("DPanel", liste)
            t:Dock(TOP)
            t:DockMargin(0, typeCourant == (conc.vehicules[1][5] or "voiture") and 0 or S(8), S(8), S(6))
            t:SetTall(L.Gras + S(6))
            function t:Paint(tw, th)
                H.Texte(string.upper(titre), P.Petit, S(4), (th - L.Petit) / 2, C.Or, 255)
                H.Rect(S(8) + H.Largeur(string.upper(titre), P.Petit) + S(8), th / 2, tw - H.Largeur(string.upper(titre), P.Petit) - S(24), 1, C.Bord, 255)
            end
        end
        local b = vgui.Create("DButton", liste)
        b:SetText("")
        b:Dock(TOP)
        b:DockMargin(0, 0, S(8), S(6))
        b:SetTall(S(58))
        b.survol = 0
        function b:Paint(bw, bh)
            local on = etat.classe == classe
            self.survol = H.Lisser(self.survol, (self:IsHovered() or on) and 1 or 0, 14)
            H.Boite(0, 0, bw, bh, S(10), H.Melange(C.Carte, C.Bord, self.survol), 255)
            if on then H.Boite(0, S(10), S(3), bh - S(20), S(2), C.Or, 255) end
            H.Texte(H.Couper(G.NomVehicule(classe), P.Gras, bw - S(110)), P.Gras, S(14), S(9), C.Ivoire, 255)
            H.Texte(CATEGORIES[v[4]] or "", P.Petit, S(14), S(11) + L.Gras, C.Doux, 255)
            local possede = p.D.po and p.D.po[classe]
            H.Texte(possede and "Possédé" or U.Argent(v[3]), P.Gras, bw - S(14), S(11) + L.Gras - S(2), possede and C.Vert or C.Or, 255, 2)
            return true
        end
        b.DoClick = function()
            if etat.classe == classe then return end
            surface.PlaySound("ui/buttonclick.wav")
            etat.classe, etat.confirmer = classe, 0
            if IsValid(p.Apercu) then p.Apercu:Charger(classe) end
        end
    end

    -- aperçu
    local ax = S(24) + colG + S(16)
    local aw = w - ax - colD - S(40)
    p.Apercu = apercu(p)
    p.Apercu:SetPos(ax, top)
    p.Apercu:SetSize(aw, hCorps)
    p.Apercu:Charger(etat.classe)

    -- fiche (dessinée) + teintes + paiement + achat
    local fx = w - S(24) - colD
    local nuancier = vgui.Create("DPanel", p)
    local pas, taille = S(36), S(28)
    local parLigne = 6
    nuancier:SetPos(fx, top + S(172))
    nuancier:SetSize(colD, math.ceil(#cfg.Couleurs / parLigne) * pas)
    function nuancier:Paint() end
    for i, c in ipairs(cfg.Couleurs) do
        local s = vgui.Create("DButton", nuancier)
        s:SetText("")
        s:SetSize(taille, taille)
        s:SetPos(math.floor(((i - 1) % parLigne) * (colD - taille) / (parLigne - 1)), math.floor((i - 1) / parLigne) * pas)
        s:SetTooltip(c[1])
        function s:Paint(bw, bh)
            local on = etat.couleur == i
            if on then H.Boite(0, 0, bw, bh, bw / 2, C.Or, 255) end
            H.Boite(S(3), S(3), bw - S(6), bh - S(6), (bw - S(6)) / 2, { c[2], c[3], c[4] }, 255)
            if i == 1 then H.Icone("star", bw / 2, bh / 2, S(10), C.Marine, 200) end
            return true
        end
        s.DoClick = function() surface.PlaySound("ui/buttonclick.wav") etat.couleur, etat.confirmer = i, 0 end
    end

    local yPerso = top + S(172) + nuancier:GetTall()
    local personnaliser = U.Bouton(p, "", false, function()
        if etat.essai then return end
        etat.confirmer = 0
        G.Palette(p, fx, top, colD, hCorps, peinture(), function(c)
            etat.essai = c
        end, function(c)
            if c then etat.couleur, etat.perso = 0, c end
            etat.essai = nil
        end)
    end)
    personnaliser:SetPos(fx, yPerso)
    personnaliser:SetSize(colD, S(38))
    function personnaliser:Paint(bw, bh)
        local c = peinture()
        H.BoiteBord(0, 0, bw, bh, S(10), self:IsHovered() and C.Bord or C.Carte, etat.couleur == 0 and C.Or or C.Bord)
        H.BoiteBord(S(11), S(9), S(20), S(20), S(6), { c[2], c[3], c[4] }, C.Gris)
        H.Texte("Personnaliser", P.Bouton, S(40), (bh-L.Bouton)/2, C.Ivoire)
        H.Texte("RVB / HEX", P.Petit, bw-S(12), (bh-L.Petit)/2, C.Or, 255, 2)
    end
    local yPaie = yPerso + S(78)
    local bw2 = (colD - S(8)) / 2
    local function choixPaiement(banque, x)
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetPos(x, yPaie)
        b:SetSize(bw2, S(52))
        function b:Paint(bw, bh)
            local on = etat.banque == banque
            local dispo = not banque or (p.D.bq or -1) >= 0
            H.BoiteBord(0, 0, bw, bh, S(10), on and C.Bord or C.Carte, on and C.Or or C.Bord, dispo and 255 or 120)
            H.Texte(banque and "Banque" or "Liquide", P.Petit, S(10), S(8), on and C.Or or C.Doux, 255)
            local solde = banque and ((p.D.bq or -1) >= 0 and U.Argent(p.D.bq) or "Indisponible")
                or U.Argent(LocalPlayer():getDarkRPVar("money") or 0)
            H.Texte(H.Couper(solde, P.Gras, bw - S(16)), P.Gras, S(10), S(10) + L.Petit, C.Ivoire, dispo and 255 or 120)
            return true
        end
        b.DoClick = function()
            if banque and (p.D.bq or -1) < 0 then return end
            surface.PlaySound("ui/buttonclick.wav")
            etat.banque, etat.confirmer = banque, 0
        end
    end
    choixPaiement(false, fx)
    choixPaiement(true, fx + bw2 + S(8))

    local acheter = U.Bouton(p, "", true, function(self)
        local v = G.Vehicule(etat.classe)
        if not v then return end
        if etat.confirmer < RealTime() then etat.confirmer = RealTime() + 4 return end
        etat.confirmer = 0
        net.Start("LPGarage.Acheter")
        net.WriteString(v.classe)
        net.WriteUInt(etat.couleur, 5)
        net.WriteBool(etat.banque)
        if etat.couleur == 0 then
            for i = 2, 4 do net.WriteUInt(etat.perso[i], 8) end
        end
        net.SendToServer()
    end)
    acheter:SetPos(fx, h - bas - S(44))
    acheter:SetSize(colD, S(44))
    function acheter:Think()
        local v = G.Vehicule(etat.classe)
        local plein = (p.D.np or 0) >= (p.D.mp or cfg.MaxPossedes)
        local possede = v and p.D.po and p.D.po[v.classe]
        self:SetEnabled(not etat.essai and v ~= nil and not plein and not possede and p.D.ok == 1)
        if possede then self.Texte = "Déjà dans ton garage"
        elseif plein then self.Texte = "Garage plein (" .. p.D.mp .. " véhicules)"
        elseif etat.confirmer > RealTime() then self.Texte = "Confirmer l'achat · " .. U.Argent(v and v.prix or 0)
        else self.Texte = "Acheter · " .. U.Argent(v and v.prix or 0) end
        self.Couleur = etat.confirmer > RealTime() and C.Vert or nil
    end

    function p:PaintPlus(pw, ph, a)
        if etat.essai then return end
        local v = G.Vehicule(etat.classe)
        if not v then return end
        local y = top
        local lignes = H.Lignes(G.NomVehicule(v.classe), P.Titre, colD, 2)
        for _, l in ipairs(lignes) do H.Texte(l, P.Titre, fx, y, C.Ivoire, a) y = y + L.Titre end
        H.Texte(G.NomType(v.type) .. (CATEGORIES[v.cat] and v.cat ~= "moto" and v.cat ~= "utilitaire" and (" · " .. CATEGORIES[v.cat]) or ""), P.Sous, fx, y + S(2), C.Gris, a)
        y = y + L.Sous + S(14)
        local nb = self.D.pl and self.D.pl[v.classe] or 0
        local cases = { { "Places", nb > 0 and tostring(nb) or "—" }, { "Prix", U.Argent(v.prix) } }
        local cw = (colD - S(8)) / 2
        for i, c in ipairs(cases) do
            local cx = fx + (i - 1) * (cw + S(8))
            H.Boite(cx, y, cw, S(46), S(10), C.Carte, a)
            H.Texte(c[1], P.Petit, cx + S(10), y + S(6), C.Doux, a)
            H.Texte(c[2], P.Gras, cx + S(10), y + S(8) + L.Petit, i == 2 and C.Or or C.Ivoire, a)
        end
        -- titres des blocs
        local coul = peinture()
        H.Texte("Teinte · " .. (coul and coul[1] or ""), P.Gras, fx, top + S(172) - L.Gras - S(8), C.Ivoire, a)
        H.Texte("Paiement", P.Gras, fx, yPaie - L.Gras - S(8), C.Ivoire, a)
        H.Texte("Véhicules possédés : " .. (self.D.np or 0) .. " / " .. (self.D.mp or cfg.MaxPossedes), P.Petit, fx, h - bas - S(44) - L.Petit - S(10), C.Doux, a)
    end
end

