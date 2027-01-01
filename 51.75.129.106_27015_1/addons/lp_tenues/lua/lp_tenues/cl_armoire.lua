-- oink.industries
-- lua source: addons/lp_tenues/lua/lp_tenues/cl_armoire.lua
--[[-------------------------------------------------------------------------
    lp_tenues : fenêtre d'une armoire (client, style lp_hud)
    Choix du modèle (groupes → sections → flèches) puis de la tenue (bodygroups).
---------------------------------------------------------------------------]]
local H = LPHud
LPTenues.Favoris = LPTenues.Favoris or {}       -- 1.5.0 : [type] = { { id, nom, index, skin, bg, ok } }

net.Receive("LPTenues.FavorisListe", function()
    local typ = net.ReadString()
    local l = {}
    for i = 1, net.ReadUInt(4) do
        l[i] = { id = net.ReadUInt(32), nom = net.ReadString(), index = net.ReadUInt(10), skin = net.ReadUInt(6), bg = net.ReadString(), ok = net.ReadBool() }
    end
    LPTenues.Favoris[typ] = l
    hook.Run("LPTenues_Favoris", typ)
end)

local function ouvrir(armoire, typ, indexActuel, skinActuel, bgActuel)
    if not H then return end
    local def = LPTenues.Armoires[typ]
    local complete = LPTenues.ListeArmoire(typ)
    if not def or not complete then return end
    -- seulement les groupes accessibles au joueur (le serveur revérifie)
    local liste = { modeles = complete.modeles, groupes = {} }
    for _, g in ipairs(complete.groupes) do
        if LPTenues.AccesGroupe(LocalPlayer(), typ, g) then liste.groupes[#liste.groupes + 1] = g end
    end
    if #liste.groupes == 0 then liste.modeles = {} end
    if IsValid(LPTenues.Fenetre) then LPTenues.Fenetre:Remove() end
    local C, S = H.Config.Couleurs, H.S
    local P = {
        Titre = H.Police("TnTitre", 800, 20), Texte = H.Police("TnTexte", 600, 14),
        Petit = H.Police("TnPetit", 600, 13), Bouton = H.Police("TnBouton", 700, 14),
    }
    local LH = { Titre = H.Hauteur(P.Titre), Petit = H.Hauteur(P.Petit), Bouton = H.Hauteur(P.Bouton), Texte = H.Hauteur(P.Texte) }

    local W, Ht = math.min(S(980), ScrW() - S(40)), math.min(S(680), ScrH() - S(40))
    local voile = vgui.Create("EditablePanel")
    voile:SetSize(ScrW(), ScrH())
    voile:MakePopup()
    voile:SetAlpha(0) voile:AlphaTo(255, 0.12, 0)
    voile.Paint = function(_, w, h) surface.SetDrawColor(6, 7, 9, 150) surface.DrawRect(0, 0, w, h) end
    voile.OnMousePressed = function() voile:Remove() end
    voile.Think = function()
        if input.IsKeyDown(KEY_ESCAPE) then if gui.IsGameUIVisible() then gui.HideGameUI() end voile:Remove() return end
        -- trop loin de l'armoire : on ferme
        if def.sansArmoire then return end      -- 1.4.2 : ouvert depuis le menu C, pas d'armoire
        if not IsValid(armoire) or LocalPlayer():GetPos():DistToSqr(armoire:GetPos()) > (LPTenues.ArmoireDistance + 50) ^ 2 then voile:Remove() end
    end
    LPTenues.Fenetre = voile

    local f = vgui.Create("EditablePanel", voile)
    f:SetSize(W, Ht) f:Center()
    f.OnMousePressed = function() end
    local pad = S(26)
    local apW = W * 0.4
    f.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(16), C.F4Fond, C.F4Bord)
        H.Texte(def.nom, P.Titre, pad, S(22), C.Texte)
        H.Texte((def.sousTitre or "") .. (def.source == "personnages" and " · devient l'apparence de ton personnage" or " · mémorisé pour ce métier"),
            P.Petit, pad, S(22) + LH.Titre + S(4), C.TexteGris)
        H.Boite(pad, S(86), apW, h - S(86) - pad, S(14), C.Apercu)
    end

    if #liste.modeles == 0 then
        local v = vgui.Create("DPanel", f)
        v:SetPos(pad + apW + S(20), S(86)) v:SetSize(W - apW - pad * 2 - S(20), S(80))
        v.Paint = function(_, w) H.Texte("Aucune tenue n'est encore configurée pour ce vestiaire.", P.Texte, 0, S(10), C.TexteGris) end
        local fe = vgui.Create("DButton", f) fe:SetText("")
        fe:SetPos(pad + apW + S(20), Ht - pad - S(44)) fe:SetSize(W - apW - pad * 2 - S(20), S(44))
        fe.Paint = function(self, bw, bh) H.Boite(0, 0, bw, bh, bh / 2, self:IsHovered() and C.Actif or C.Champ) H.Texte("Fermer", P.Bouton, bw / 2, (bh - LH.Bouton) / 2, C.Texte, 255, 1) end
        fe.DoClick = function() voile:Remove() end
        return
    end

    -- état du choix
    local etat = { index = 0, groupe = 1, section = 1 }
    local function section0(e) return liste.groupes[e.groupe].sections[e.section] end
    local function situer()          -- groupe / section contenant l'index courant
        for gi, g in ipairs(liste.groupes) do
            for si, sec in ipairs(g.sections) do
                if etat.index >= sec.debut and etat.index <= sec.fin then etat.groupe, etat.section = gi, si return end
            end
        end
    end
    etat.index = liste.groupes[1].sections[1].debut
    if indexActuel > 0 then
        local avant = etat.index
        etat.index = indexActuel
        situer()
        if not (liste.groupes[etat.groupe] and etat.index >= section0(etat).debut and etat.index <= section0(etat).fin) then etat.index = avant end
    end
    situer()
    local function section() return liste.groupes[etat.groupe].sections[etat.section] end

    -- aperçu
    local apercu = vgui.Create("DModelPanel", f)
    apercu:SetPos(pad, S(86)) apercu:SetSize(apW, Ht - S(86) - pad)
    apercu:SetFOV(30)
    apercu:SetCamPos(Vector(150, 0, 44))
    apercu:SetLookAt(Vector(0, 0, 38))
    apercu:SetAmbientLight(Color(70, 75, 90))
    apercu:SetDirectionalLight(BOX_FRONT, Color(255, 245, 230))
    apercu:SetDirectionalLight(BOX_TOP, Color(140, 150, 180))
    -- 1.5.1 : zoom à la molette (du corps entier jusqu'au visage) ; glisser à gauche / droite = tourner,
    -- en haut / en bas = monter / descendre quand on est zoomé ; double-clic = vue d'origine.
    local Z = { DistLoin = 150, DistPres = 38, HautLoin = 38, HautPres = 61, Pas = 0.2, Vitesse = 12 }
    apercu:SetCursor("sizeall")
    apercu.lacet = 20
    apercu.zoom, apercu.zoomCible = 0, 0           -- 0 = corps entier, 1 = visage
    apercu.decal, apercu.decalCible = 0, 0         -- décalage vertical (u) choisi en glissant
    local function borneDecal(self)
        local libre = 30 * self.zoomCible           -- plus on est près, plus on peut descendre le long du corps
        self.decalCible = math.Clamp(self.decalCible, -libre - 10 * self.zoomCible, math.min(6, libre))
    end
    apercu.LayoutEntity = function(self, ent)
        if self.glisse then
            local mx, my = gui.MouseX(), gui.MouseY()
            self.lacet = self.lacet + (mx - (self.dernierX or mx)) * 0.6
            if self.zoomCible > 0.05 then
                self.decalCible = self.decalCible - (my - (self.dernierY or my)) * 0.15
                borneDecal(self)
            end
            self.dernierX, self.dernierY = mx, my
        end
        local k = math.min(1, FrameTime() * Z.Vitesse)
        self.zoom = Lerp(k, self.zoom, self.zoomCible)
        self.decal = Lerp(k, self.decal, self.decalCible)
        local t = self.zoom
        local haut = Lerp(t, Z.HautLoin, Z.HautPres) + self.decal
        self:SetCamPos(Vector(Lerp(t, Z.DistLoin, Z.DistPres), 0, haut + 6 * (1 - t)))
        self:SetLookAt(Vector(0, 0, haut))
        ent:SetAngles(Angle(0, self.lacet, 0))
        self:RunAnimation()
    end
    apercu.OnMouseWheeled = function(self, delta)
        self.zoomCible = math.Clamp(self.zoomCible + delta * Z.Pas, 0, 1)
        if self.zoomCible <= 0 then self.decalCible = 0 end
        borneDecal(self)
        return true
    end
    apercu.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        local t = SysTime()
        if t - (self.dernierClic or 0) < 0.3 then self.zoomCible, self.decalCible = 0, 0 end   -- double-clic
        self.dernierClic = t
        self.glisse = true
        self.dernierX, self.dernierY = gui.MouseX(), gui.MouseY()
        self:MouseCapture(true)
    end
    apercu.OnMouseReleased = function(self) self.glisse = false self:MouseCapture(false) end
    apercu.PaintOver = function(self, w, h)
        local a = 255 * math.Clamp(1 - self.zoom * 3, 0.35, 1) * (self:IsHovered() and 1 or 0.6)
        H.Texte("Molette : zoom · glisser : tourner", P.Petit, w / 2, h - S(28), C.TexteGris, a, 1)
    end
    apercu.PostDrawModel = function(_, e) LPTenues.DessinerExtras(e) end      -- 1.6.0 : accessoires des modèles composés
    local function poser()
        apercu:SetModel(liste.modeles[etat.index])
        local ent = apercu:GetEntity()
        if IsValid(ent) then
            local seq = ent:LookupSequence("idle_all_01")
            if not seq or seq < 0 then seq = ent:SelectWeightedSequence(ACT_HL2MP_IDLE) end
            if seq and seq >= 0 then ent:ResetSequence(seq) end
        end
    end
    poser()

    local ex = pad + apW + S(20)
    local ew = W - ex - pad
    local y = S(86)

    -- puces : groupes (Homme / Femme…) puis sections (styles)
    local zonePuces = vgui.Create("DPanel", f)
    zonePuces:SetPos(ex, y) zonePuces:SetSize(ew, S(76))
    zonePuces.Paint = function() end
    local ed
    local function choisirModele()
        poser()
        if IsValid(ed) then ed:Reconstruire(false) end
    end
    local construirePuces
    local function puce(parent, x, py, texte, actif, fn, petit)
        local police = petit and P.Petit or P.Bouton
        local bw = H.Largeur(texte, police) + S(26)
        local b = vgui.Create("DButton", parent) b:SetText("")
        b:SetPos(x, py) b:SetSize(bw, S(32))
        b.Paint = function(self, w, h)
            local on = actif()
            H.Boite(0, 0, w, h, h / 2, on and C.Bouton or (self:IsHovered() and C.Actif or C.Champ))
            H.Texte(texte, police, w / 2, (h - H.Hauteur(police)) / 2, on and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = function() surface.PlaySound("garrysmod/ui_hover.wav") fn() end
        return bw
    end
    construirePuces = function()
        zonePuces:Clear()
        local x = 0
        if #liste.groupes > 1 then
            for gi, g in ipairs(liste.groupes) do
                x = x + puce(zonePuces, x, 0, g.nom, function() return etat.groupe == gi end, function()
                    if etat.groupe == gi then return end
                    etat.groupe, etat.section = gi, 1
                    etat.index = section().debut
                    construirePuces() choisirModele()
                end) + S(6)
            end
        end
        local secs = liste.groupes[etat.groupe].sections
        if #secs > 1 then
            x = 0
            for si, sec in ipairs(secs) do
                x = x + puce(zonePuces, x, #liste.groupes > 1 and S(40) or 0, sec.nom, function() return etat.section == si end, function()
                    if etat.section == si then return end
                    etat.section = si
                    etat.index = sec.debut
                    choisirModele()
                end, true) + S(6)
            end
        end
    end
    construirePuces()
    y = y + S(84)

    -- flèches du modèle
    local ligne = vgui.Create("DPanel", f)
    ligne:SetPos(ex, y) ligne:SetSize(ew, S(46))
    ligne.Paint = function(_, w, h)
        H.Boite(0, 0, w, h, S(10), C.Carte)
        local sec = section()
        H.Texte("Modèle", P.Texte, S(16), (h - LH.Texte) / 2, C.Texte)
        H.Texte((etat.index - sec.debut + 1) .. " / " .. (sec.fin - sec.debut + 1), P.Petit, w - S(16) - S(30) - S(70), (h - LH.Petit) / 2, C.TexteGris, 255, 1)
    end
    for i, sens in ipairs({ -1, 1 }) do
        local b = vgui.Create("DButton", ligne) b:SetText("")
        b:SetSize(S(30), S(30))
        b:SetPos(i == 1 and (ew - S(16) - S(30) - S(140)) or (ew - S(16) - S(30)), S(8))
        b.Paint = function(self, w, h)
            H.Boite(0, 0, w, h, h / 2, self:IsHovered() and C.Bouton or C.Champ)
            H.Texte(sens < 0 and "‹" or "›", P.Texte, w / 2, (h - LH.Texte) / 2 - 1, self:IsHovered() and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = function()
            surface.PlaySound("garrysmod/ui_hover.wav")
            local sec = section()
            local n = sec.fin - sec.debut + 1
            etat.index = sec.debut + (etat.index - sec.debut + sens) % n
            choisirModele()
        end
    end
    y = y + S(46) + S(14)

    -- 1.5.0 : « Mes tenues » (tenues enregistrées dans ce vestiaire) : clic = remettre dans l'aperçu,
    -- clic droit = supprimer (deux fois), « + Enregistrer cette tenue » = la garder sous un nom
    local zoneFav = vgui.Create("DPanel", f)
    zoneFav:SetPos(ex, y) zoneFav:SetSize(ew, S(70))
    zoneFav.Paint = function() H.Texte("MES TENUES", P.Petit, 0, 0, C.TexteGris) end
    y = y + S(70) + S(8)
    local function envoyerFav(action, ecrire)
        net.Start("LPTenues.Favori")
            net.WriteUInt(action, 2)
            net.WriteString(typ)
            if ecrire then ecrire() end
        net.SendToServer()
    end
    local construireFav
    local function demanderNom()
        local fond = vgui.Create("DPanel", f)
        fond:SetSize(W, Ht)
        fond.Paint = function(_, w, h) H.Boite(0, 0, w, h, S(16), { 6, 7, 9 }, 170) end
        local boite = vgui.Create("DPanel", fond)
        boite:SetSize(S(420), S(150)) boite:Center()
        boite.Paint = function(_, w, h)
            H.BoiteBord(0, 0, w, h, S(14), C.F4Fond, C.F4Bord)
            H.Texte("Nom de la tenue", P.Bouton, S(18), S(16), C.Texte)
        end
        local champ = vgui.Create("DTextEntry", boite)
        champ:SetPos(S(18), S(44)) champ:SetSize(S(384), S(36))
        champ:SetFont(P.Texte)
        champ:SetPlaceholderText("ex. BAC, CRS, Tenue de feu…")
        champ:RequestFocus()
        local function valider()
            local nom = string.Trim(champ:GetValue() or "")
            if nom == "" then return end
            local skin, t = ed:Valeurs()
            local paires = {}
            for id, val in pairs(t) do if #paires < 31 then paires[#paires + 1] = { id, val } end end
            envoyerFav(1, function()
                net.WriteEntity(IsValid(armoire) and armoire or NULL)
                net.WriteString(string.sub(nom, 1, 64))
                net.WriteUInt(etat.index, 10)
                net.WriteUInt(math.Clamp(skin, 0, 63), 6)
                net.WriteUInt(#paires, 5)
                for _, p in ipairs(paires) do net.WriteUInt(math.Clamp(p[1], 0, 63), 6) net.WriteUInt(math.Clamp(p[2], 0, 255), 8) end
            end)
            fond:Remove()
        end
        champ.OnEnter = valider
        for i, lib in ipairs({ "Annuler", "Enregistrer" }) do
            local b = vgui.Create("DButton", boite) b:SetText("")
            local bw2 = (S(384) - S(10)) / 2
            b:SetPos(S(18) + (i - 1) * (bw2 + S(10)), S(94)) b:SetSize(bw2, S(38))
            b.Paint = function(self, w, h)
                local clair = i == 2
                H.Boite(0, 0, w, h, h / 2, clair and C.Bouton or (self:IsHovered() and C.Actif or C.Champ))
                H.Texte(lib, P.Bouton, w / 2, (h - LH.Bouton) / 2, clair and C.BoutonTexte or C.Texte, 255, 1)
            end
            b.DoClick = function() if i == 1 then fond:Remove() else valider() end end
        end
    end
    construireFav = function()
        if not IsValid(zoneFav) then return end
        zoneFav:Clear()
        local favs = LPTenues.Favoris[typ] or {}
        local x, py = 0, LH.Petit + S(8)
        local function place(bw)
            if x + bw > ew and x > 0 then x, py = 0, py + S(36) end
            local px, ppy = x, py
            x = x + bw + S(6)
            return px, ppy
        end
        for _, fv in ipairs(favs) do
            local bw = H.Largeur(fv.nom, P.Petit) + S(26)
            local px, ppy = place(bw)
            if ppy > S(70) - S(30) then break end
            local b = vgui.Create("DButton", zoneFav) b:SetText("")
            b:SetPos(px, ppy) b:SetSize(bw, S(30))
            b:SetTooltip(fv.ok and "Clic : mettre dans l'aperçu · clic droit : supprimer" or "Plus accessible (spécialité ou grade) · clic droit : supprimer")
            b.Paint = function(self, w, h)
                local conf = self.suppr and self.suppr > CurTime()
                local fond = conf and { 120, 40, 46 } or (self:IsHovered() and fv.ok and C.Actif or C.Champ)
                H.Boite(0, 0, w, h, h / 2, fond)
                H.Texte(conf and "Supprimer ?" or fv.nom, P.Petit, w / 2, (h - LH.Petit) / 2, fv.ok and C.Texte or C.TexteGris, fv.ok and 255 or 150, 1)
            end
            b.DoClick = function()
                if not fv.ok or fv.index == 0 then return end
                surface.PlaySound("garrysmod/ui_hover.wav")
                etat.index = fv.index
                situer()
                construirePuces()
                poser()
                if IsValid(ed) then ed:Definir(fv.skin, LPTenues.Decoder(fv.bg)) end
            end
            b.DoRightClick = function(self)
                if self.suppr and self.suppr > CurTime() then envoyerFav(2, function() net.WriteUInt(fv.id, 32) end) return end
                self.suppr = CurTime() + 3
            end
        end
        local max = (LPTenues.Config.Favoris or {}).Max or 8
        if #favs < max then
            local lib = "+ Enregistrer cette tenue"
            local bw = H.Largeur(lib, P.Petit) + S(26)
            local px, ppy = place(bw)
            if ppy <= S(70) - S(30) then
                local b = vgui.Create("DButton", zoneFav) b:SetText("")
                b:SetPos(px, ppy) b:SetSize(bw, S(30))
                b.Paint = function(self, w, h)
                    H.Boite(0, 0, w, h, h / 2, self:IsHovered() and C.Bouton or C.Carte)
                    H.Texte(lib, P.Petit, w / 2, (h - LH.Petit) / 2, self:IsHovered() and C.BoutonTexte or C.Texte, 255, 1)
                end
                b.DoClick = demanderNom
            end
        end
    end
    hook.Add("LPTenues_Favoris", zoneFav, function(_, t) if t == typ then construireFav() end end)
    if def.sansArmoire then envoyerFav(0) end      -- menu C : liste demandée au serveur (armoire : envoyée à l'ouverture)
    -- construit une fois la fenêtre en place (éditeur créé plus bas)
    timer.Simple(0, function() if IsValid(zoneFav) then construireFav() end end)

    -- éditeur de tenue (bodygroups / skin)
    local groupesDepart = LPTenues.Decoder(bgActuel)
    ed = LPTenues.Editeur(f, {
        entite = function() return apercu:GetEntity() end,
        skin = (indexActuel == etat.index) and skinActuel or 0,
        groupes = (indexActuel == etat.index) and groupesDepart or {}, S = S,
        style = { police = P.Texte, policePetite = P.Petit, texte = C.Texte, texteDim = C.TexteGris,
            carte = C.Carte, carteSurvol = C.Survol, accent = C.Bouton, accentTexte = C.BoutonTexte },
    })
    ed:SetPos(ex, y) ed:SetSize(ew + S(8), Ht - y - pad - S(44) - S(14))

    local function bouton(label, clair, x, w, fn)
        local b = vgui.Create("DButton", f) b:SetText("")
        b:SetPos(x, Ht - pad - S(44)) b:SetSize(w, S(44))
        b.Paint = function(self, bw, bh)
            local fond = clair and C.Bouton or (self:IsHovered() and C.Actif or C.Champ)
            if clair and self:IsHovered() then fond = { 255, 255, 255 } end
            H.Boite(0, 0, bw, bh, bh / 2, fond)
            H.Texte(label, P.Bouton, bw / 2, (bh - LH.Bouton) / 2, clair and C.BoutonTexte or C.Texte, 255, 1)
        end
        b.DoClick = fn
    end
    local bw = (ew - S(10)) / 2
    bouton("Annuler", false, ex, bw, function() voile:Remove() end)
    bouton("Enregistrer", true, ex + bw + S(10), bw, function()
        local skin, t = ed:Valeurs()
        local paires = {}
        for id, val in pairs(t) do if #paires < 31 then paires[#paires + 1] = { id, val } end end
        net.Start("LPTenues.ArmoireChoisir")
            net.WriteEntity(IsValid(armoire) and armoire or NULL)
            net.WriteUInt(etat.index, 10)
            net.WriteUInt(math.Clamp(skin, 0, 63), 6)
            net.WriteUInt(#paires, 5)
            for _, p in ipairs(paires) do net.WriteUInt(math.Clamp(p[1], 0, 63), 6) net.WriteUInt(math.Clamp(p[2], 0, 255), 8) end
        net.SendToServer()
        voile:Remove()
    end)
end

net.Receive("LPTenues.ArmoireOuvrir", function()
    local armoire, typ = net.ReadEntity(), net.ReadString()
    local index, skin, bg = net.ReadUInt(10), net.ReadUInt(6), net.ReadString()
    if IsValid(armoire) then ouvrir(armoire, typ, index, skin, bg) end
end)

-- 1.4.2 : métier sans armoire (mairie) — même fenêtre, ouverte depuis le menu C, sur la tenue portée
function LPTenues.OuvrirSansArmoire(typ)
    local ply = LocalPlayer()
    local t = {}
    for _, bg in ipairs(ply:GetBodyGroups() or {}) do
        local v = ply:GetBodygroup(bg.id)
        if v and v > 0 then t[bg.id] = v end
    end
    ouvrir(NULL, typ, LPTenues.IndexModele(typ, ply:GetModel()), ply:GetSkin() or 0, LPTenues.Encoder(t))
end

-- Diagnostic : modèles des vestiaires (présents sur ce PC + animations de joueur)
-- Console du jeu : lp_tenues_test  →  garrysmod/data/lp_tenues_test.txt
concommand.Add("lp_tenues_test", function()
    local lignes = { "Test des vestiaires : " .. os.date("%d/%m/%Y %H:%M"), "" }
    local total, ko = 0, 0
    for _, typ in ipairs(LPTenues.OrdreArmoires) do
        local l = LPTenues.ListeArmoire(typ)
        if l and LPTenues.Armoires[typ].source ~= "personnages" then
            for _, g in ipairs(l.groupes) do
                local pb = {}
                for _, sec in ipairs(g.sections) do
                    for i = sec.debut, sec.fin do
                        local m = l.modeles[i]
                        total = total + 1
                        local ent = ClientsideModel(m, RENDERGROUP_OTHER)
                        local raison
                        if not IsValid(ent) then raison = "impossible de charger"
                        elseif string.lower(ent:GetModel() or "") ~= string.lower(m) or #(ent:GetSequenceList() or {}) == 0 then raison = "INTROUVABLE (absent du Workshop ou chemin faux)"
                        elseif (ent:LookupSequence("idle_all_01") or -1) < 0 or (ent:LookupSequence("run_all_01") or -1) < 0 then raison = "pas d'animations de joueur" end
                        if IsValid(ent) then ent:Remove() end
                        if raison then pb[#pb + 1] = "   CASSÉ  " .. m .. "  (" .. raison .. ")" end
                    end
                end
                ko = ko + #pb
                lignes[#lignes + 1] = string.format("==== %s / %s : %d problème(s)", typ, g.nom, #pb)
                for _, x in ipairs(pb) do lignes[#lignes + 1] = x end
            end
            lignes[#lignes + 1] = ""
        end
    end
    file.Write("lp_tenues_test.txt", table.concat(lignes, "\n"))
    print(string.format("[lp_tenues] %d modèles testés, %d problème(s) → garrysmod/data/lp_tenues_test.txt", total, ko))
end)

