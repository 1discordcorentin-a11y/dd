-- oink.industries
-- lua source: addons/lp_telephone/lua/lp_telephone/cl_ville.lua
--[[-------------------------------------------------------------------------
    lp_telephone : annonces, GPS, numéros reçus, position partagée (CLIENT) — v1.4
      annonces            fil des annonces de la ville (Appeler / Écrire, supprimer les siennes)
      annonce_nouvelle    publier : catégorie, texte, anonyme (prix affiché)
      gps                 lieux du staff par catégorie, triés par distance ; itinéraire = repère à l'écran
    LPTel.AllerA(nom, pos) lance le GPS (aussi depuis une position partagée dans un message).
---------------------------------------------------------------------------]]
local cfg = LPTel.Config
local CA, CG = cfg.Annonces, cfg.GPS
local OP = LPTel.OP
local UI = LPTel.UI
local E = UI.Ecrans
local H = LPHud
local U, C, F = UI.U, UI.C, UI.F
local floor, min, max, sin = math.floor, math.min, math.max, math.sin
local Sortie, Ressort, Melange = UI.Sortie, UI.Ressort, UI.Melange

---------------------------------------------------------------- distance lisible
local POINTS = { "est", "nord-est", "nord", "nord-ouest", "ouest", "sud-ouest", "sud", "sud-est" }
local function metres(pos)
    local lp = LocalPlayer()
    if not IsValid(lp) then return 0, "" end
    local d = pos - lp:GetPos()
    local m = d:Length() * 0.01905
    local a = math.deg(math.atan2(d.y, d.x)) % 360
    return m, POINTS[floor(((a + 22.5) % 360) / 45) + 1]
end
local function distanceTexte(pos)
    local m, dir = metres(pos)
    if m < 15 then return "ici" end
    return (m >= 1000 and string.format("%.1f km", m / 1000) or (floor(m / 5 + 0.5) * 5 .. " m")) .. " · " .. dir
end
LPTel.DistanceTexte = distanceTexte

---------------------------------------------------------------- numéros reçus (partage)
LPTel.NumerosRecus = LPTel.NumerosRecus or {}
function LPTel.NumeroRecu(numero)
    numero = LPTel.Normaliser(numero)
    if not numero then return end
    for i = #LPTel.NumerosRecus, 1, -1 do if LPTel.NumerosRecus[i].numero == numero then table.remove(LPTel.NumerosRecus, i) end end
    table.insert(LPTel.NumerosRecus, 1, { numero = numero, t = RealTime() })
    while #LPTel.NumerosRecus > 5 do table.remove(LPTel.NumerosRecus) end
    local nom, connu = LPTel.NomPour(numero)
    if UI.Ouvert() then
        UI.Ile({ titre = "Numéro reçu", texte = connu and (nom .. " · déjà dans tes contacts") or (LPTel.Formater(numero) .. " · toucher pour l'enregistrer"),
            icone = "send", couleur = C.Vert, duree = 6,
            clic = function()
                local t = LPTel.Actuel()
                if t and not t.verrouille and not connu then UI.Aller("contact", { numero = numero }) end
            end })
        UI.Son("Toucher")
    else
        LPTel.Info("Numéro reçu : " .. LPTel.Formater(numero) .. (connu and (" (" .. nom .. ")") or " · ouvre Contacts pour l'enregistrer"))
    end
end

---------------------------------------------------------------- GPS : lieux et itinéraire
LPTel.Lieux = LPTel.Lieux or {}
net.Receive("LPTel.GPS", function()
    local n = net.ReadUInt(10)
    local l = {}
    for i = 1, n do
        l[i] = { id = net.ReadUInt(16), nom = net.ReadString(), cat = net.ReadString(), pos = net.ReadVector() }
    end
    LPTel.Lieux = l
    hook.Run("LPTel_Lieux")
end)

local function categorie(id)
    for i, c in ipairs(CG.Categories) do if c.id == id then return c, i end end
    return CG.Categories[#CG.Categories], #CG.Categories
end

-- LPTel.Destination = { nom, pos, cat, t }
function LPTel.AllerA(nom, pos, cat)
    LPTel.Destination = { nom = nom, pos = pos, cat = cat or "autre", t = RealTime() }
    if UI.Ouvert() then UI.Bandeau("Itinéraire vers " .. nom) end
    surface.PlaySound("buttons/button15.wav")
end
function LPTel.ArreterGPS() LPTel.Destination = nil end

hook.Add("HUDPaint", "LPTel.GPS", function()
    local d = LPTel.Destination
    if not d then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if lp:GetPos():DistToSqr(d.pos) <= CG.Arrivee * CG.Arrivee then
        LPTel.Destination = nil
        LPTel.Info("GPS : tu es arrivé (" .. d.nom .. ").")
        surface.PlaySound("buttons/button9.wav")
        return
    end
    local c = categorie(d.cat).couleur
    local t = RealTime()
    -- repère dans le monde (au bord de l'écran quand il est hors champ)
    local sc = (d.pos + Vector(0, 0, 60)):ToScreen()
    local x, y = sc.x, sc.y
    if not sc.visible then x, y = ScrW() - x, ScrH() - y end
    local bord = U(46)
    x, y = math.Clamp(x, bord, ScrW() - bord), math.Clamp(y, bord, ScrH() - U(140))
    local r = U(12) + U(2) * sin(t * 4)
    UI.Boite(x - r - U(5), y - r - U(5), (r + U(5)) * 2, (r + U(5)) * 2, r + U(5), c, 60)
    UI.Boite(x - r, y - r, r * 2, r * 2, r, c)
    UI.Ico("nav", x, y, 13, C.Blanc)
    -- pastille en bas : destination, distance, direction
    local texte = d.nom .. " · " .. distanceTexte(d.pos)
    local w = UI.Larg(texte, F.Nom) + U(70)
    local px, py = ScrW() / 2 - w / 2, ScrH() - U(96)
    UI.Boite(px, py, w, U(40), U(20), { 11, 20, 40 }, 225)
    UI.Boite(px + U(8), py + U(8), U(24), U(24), U(12), c)
    UI.Ico("nav", px + U(20), py + U(20), 12, C.Blanc)
    UI.TexteV(texte, F.Nom, px + U(42), py + U(20), C.Texte)
end)

---------------------------------------------------------------- bulle « position partagée » (conversation)
function E.BullePosition(p, m)
    local pos = LPTel.LirePosition(m.texte)
    local liste = p.liste
    local bw, bh = U(230), U(66)
    local b = vgui.Create("DButton")
    b:SetText("")
    b:SetTall(bh + U(9) + (m.separateur and U(34) or 0))
    b:Dock(TOP)
    b.t0 = RealTime()
    b.Paint = function(self, w)
        local e = Sortie((RealTime() - self.t0) / 0.35)
        local y0 = 0
        if m.separateur then UI.TexteV(m.separateur, F.Micro, w / 2, U(16), C.Doux, 255, 1) y0 = U(34) end
        local x = m.moi and (w - bw - U(6)) or U(6)
        local fond = m.moi and Melange(C.Bleu, C.BleuF, 0.3) or C.BulleAutre
        UI.Boite(x, y0, bw, bh, U(19), Melange(fond, C.Blanc, self:IsHovered() and 0.06 or 0), 255 * e)
        UI.Boite(x + U(12), y0 + U(12), U(42), U(42), U(12), cfg.Partage.CouleurPosition or { 255, 99, 71 }, 255 * e)
        UI.Ico("map", x + U(33), y0 + U(33), 20, C.Blanc, 255 * e)
        UI.TexteV("Position partagée", F.Nom, x + U(64), y0 + U(22), C.Texte, 255 * e)
        UI.TexteV(distanceTexte(pos) .. " · GPS", F.Petit, x + U(64), y0 + U(44), { 210, 220, 240 }, 255 * e)
    end
    b.DoClick = function()
        local nom = m.moi and "Ma position partagée" or ("Position de " .. (LPTel.NomPour(p.numero)))
        LPTel.AllerA(nom, pos, "autre")
    end
    liste:AddItem(b)
    return b
end

---------------------------------------------------------------- appli GPS
E.gps = {
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        local y = UI.Entete(p, nil, "GPS")
        -- itinéraire en cours
        local carte = vgui.Create("DPanel", p)
        carte:SetPos(U(18), y - U(8))
        carte:SetSize(w - U(36), U(64))
        carte.Paint = function(self, cw, chh)
            local d = LPTel.Destination
            if not d then
                UI.Boite(0, 0, cw, chh, U(18), C.Carte)
                UI.TexteV("Choisis une destination", F.Nom, U(18), chh / 2 - U(9), C.Texte)
                UI.TexteV("Un repère s'affiche à l'écran jusqu'à l'arrivée", F.Petit, U(18), chh / 2 + U(11), C.Gris)
                return
            end
            local c = categorie(d.cat).couleur
            UI.Boite(0, 0, cw, chh, U(18), Melange(C.Carte, c, 0.25))
            UI.Brillant(U(12), U(12), U(40), U(40), U(12), c)
            UI.Ico("nav", U(32), U(32), 18, C.Blanc)
            UI.TexteV(UI.Couper(d.nom, F.Nom, cw - U(170)), F.Nom, U(64), chh / 2 - U(9), C.Texte)
            UI.TexteV(distanceTexte(d.pos), F.Petit, U(64), chh / 2 + U(11), C.Gris)
        end
        local arreter = UI.Bouton(carte, "Arrêter", "danger", function() LPTel.ArreterGPS() end)
        arreter:SetSize(U(92), U(36))
        arreter:SetPos(carte:GetWide() - U(104), U(14))
        arreter.Think = function(self) self:SetVisible(LPTel.Destination ~= nil) end
        local rech = UI.Champ(p, "Rechercher un lieu", 40)
        rech:SetPos(U(18), y + U(66))
        rech:SetSize(w - U(36), U(40))
        rech.OnValueChange = function() E.gps.Remplir(p) end
        p.rech = rech
        p.liste = UI.Defiler(p, U(10), y + U(116), w - U(20), h - y - U(116) - U(30))
        E.gps.Remplir(p)
    end,
    Remplir = function(p)
        p.liste:Clear()
        p.liste.n = 0
        local filtre = string.lower(string.Trim(p.rech:GetText()))
        local groupes = {}
        for _, l in ipairs(LPTel.Lieux) do
            if filtre == "" or string.find(string.lower(l.nom), filtre, 1, true) then
                local _, i = categorie(l.cat)
                groupes[i] = groupes[i] or {}
                table.insert(groupes[i], { l = l, m = (metres(l.pos)) })
            end
        end
        local n = 0
        for i, c in ipairs(CG.Categories) do
            local g = groupes[i]
            if g then
                table.sort(g, function(a, b) return a.m < b.m end)
                local en = vgui.Create("DPanel")
                en:SetTall(U(30))
                en:Dock(TOP)
                en.Paint = function(self, ew, eh) UI.TexteV(string.upper(c.nom), F.Micro, U(14), eh / 2 + U(4), C.Gris) end
                p.liste:AddItem(en)
                for _, x in ipairs(g) do
                    n = n + 1
                    local l = x.l
                    UI.Ligne(p.liste, U(58), function(self, lw, lh)
                        UI.Brillant(U(12), lh / 2 - U(18), U(36), U(36), U(10), c.couleur)
                        UI.Ico(c.icone, U(30), lh / 2, 17, C.Blanc)
                        UI.TexteV(UI.Couper(l.nom, F.Nom, lw - U(90)), F.Nom, U(60), lh / 2 - U(9), C.Texte)
                        UI.TexteV(distanceTexte(l.pos), F.Petit, U(60), lh / 2 + U(11), C.Gris)
                        local actif = LPTel.Destination and LPTel.Destination.pos == l.pos
                        UI.Ico(actif and "check" or "right", lw - U(18), lh / 2, 15, actif and C.Vert or C.Doux)
                        UI.Boite(U(60), lh - 1, lw - U(60), 1, 0, C.Ligne)
                    end, function() LPTel.AllerA(l.nom, l.pos, l.cat) end)
                end
            end
        end
        if n == 0 then
            UI.Ligne(p.liste, U(70), function(self, lw, lh)
                UI.TexteV(#LPTel.Lieux == 0 and "Aucun lieu enregistré" or "Aucun résultat", F.Nom, lw / 2, lh / 2 - U(10), C.Texte, 255, 1)
                UI.TexteV(#LPTel.Lieux == 0 and "Le staff les place en jeu (lp_tel_gps_ajouter)" or "", F.Petit, lw / 2, lh / 2 + U(12), C.Gris, 255, 1)
            end)
        end
    end,
}
hook.Add("LPTel_Lieux", "LPTel.Ecrans", function()
    local c = UI.Courant()
    if UI.Ouvert() and IsValid(c) and c.nom == "gps" then E.gps.Remplir(c) end
end)

---------------------------------------------------------------- appli Annonces
local function carteCat(i) return CA.Categories[i] or CA.Categories[#CA.Categories] end

E.annonces = {
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        LPTel.AnnoncesNouvelles = 0
        local y = UI.Entete(p, nil, "Annonces", { { icone = "plus", nom = "Publier une annonce", fond = { 224, 162, 74 }, fn = function() UI.Aller("annonce_nouvelle") end } })
        local sous = vgui.Create("DPanel", p)
        sous:SetPos(U(26), y - U(14))
        sous:SetSize(w - U(52), U(20))
        sous:SetMouseInputEnabled(false)
        sous.Paint = function(self, sw, sh) UI.TexteV("Visibles par toute la ville pendant 24 h", F.Petit, 0, sh / 2, C.Gris) end
        p.liste = UI.Defiler(p, U(10), y + U(10), w - U(20), h - y - U(10) - U(30))
        p.vide = vgui.Create("DPanel", p)
        p.vide:SetPos(0, y + U(120))
        p.vide:SetSize(w, U(80))
        p.vide:SetMouseInputEnabled(false)
        p.vide.titre = "Chargement…"
        p.vide.Paint = function(self, vw)
            if self.titre == "" then return end
            UI.TexteV(self.titre, F.Moyen, vw / 2, U(20), C.Texte, 255, 1)
            if self.texte then UI.TexteV(self.texte, F.Petit, vw / 2, U(46), C.Gris, 255, 1) end
        end
        E.annonces.Charger(p)
    end,
    Charger = function(p)
        LPTel.Action(OP.ANNONCES, nil, function(ok, message, d)
            if not IsValid(p) then return end
            if not ok then p.vide.titre, p.vide.texte = "Impossible de charger", message return end
            LPTel.PrixAnnonces = { d.prix, d.prixAnonyme }
            p.annonces = d.liste or {}
            E.annonces.Remplir(p)
        end)
    end,
    Remplir = function(p)
        p.liste:Clear()
        p.liste.n = 0
        local lw0 = p.liste:GetWide() - U(10)
        for _, a in ipairs(p.annonces or {}) do
            local cat = carteCat(a.cat)
            local nom = a.anonyme and "Anonyme" or (LPTel.NomPour(a.numero))
            local lignes = UI.Lignes(a.texte, F.Texte, lw0 - U(40), 8)
            local boutons = not a.anonyme and not a.moi
            local hauteur = U(64) + #lignes * UI.Haut(F.Texte) + (boutons and U(44) or U(10)) + (a.auteur ~= "" and U(20) or 0)
            local ligne = UI.Ligne(p.liste, hauteur, function(self, lw, lh)
                UI.Boite(U(6), U(4), lw - U(12), lh - U(8), U(18), C.Carte)
                if a.anonyme then UI.Avatar(U(36), U(34), U(36), "", "anonyme") else UI.Avatar(U(36), U(34), U(36), nom, a.numero) end
                UI.TexteV(UI.Couper(nom .. (a.moi and " (toi)" or ""), F.Nom, lw - U(190)), F.Nom, U(62), U(26), C.Texte)
                UI.TexteV(UI.Quand(a.d), F.Petit, U(62), U(44), C.Gris)
                local pw = UI.Larg(cat.nom, F.Badge) + U(18)
                UI.Boite(lw - U(18) - pw, U(24), pw, U(22), U(11), cat.fond)
                UI.TexteV(cat.nom, F.Badge, lw - U(18) - pw / 2, U(35), cat.texte, 255, 1)
                local ty = U(58)
                for _, l in ipairs(lignes) do UI.Texte(l, F.Texte, U(20), ty, { 227, 230, 236 }) ty = ty + UI.Haut(F.Texte) end
                if a.auteur ~= "" then UI.TexteV("Staff · auteur : " .. a.auteur, F.Petit, U(20), ty + U(10), { 255, 150, 160 }) end
            end)
            local function petitBouton(texte, icone, x, fn)
                local b = UI.Bouton(ligne, texte, "neutre", fn, icone)
                b:SetSize(U(104), U(32))
                b.x0 = x
                return b
            end
            local bl = {}
            if boutons then
                bl[#bl + 1] = petitBouton("Appeler", "phone", U(16), function() UI.Composer(a.numero) end)
                bl[#bl + 1] = petitBouton("Écrire", "message", U(126), function() UI.Aller("conversation", { numero = a.numero }) end)
            end
            if a.supprimer then
                local sup = UI.Bouton(ligne, "Supprimer", "danger", function(self)
                    if not self.confirme then self.confirme = true return UI.Bandeau("Clique encore pour supprimer l'annonce.", "erreur") end
                    LPTel.Action(OP.ANNONCE_SUPPRIMER, function() net.WriteUInt(a.id, 32) end, function(ok, message)
                        if message ~= "" then UI.Bandeau(message, not ok and "erreur" or nil) end
                        if ok and IsValid(p) then E.annonces.Charger(p) end
                    end)
                end, "trash")
                sup:SetSize(U(116), U(32))
                sup.droite = true
                bl[#bl + 1] = sup
            end
            ligne.PerformLayout = function(self, lw, lh)
                for _, b in ipairs(bl) do
                    if b.droite then b:SetPos(lw - U(132), lh - U(42)) else b:SetPos(b.x0, lh - U(42)) end
                end
            end
        end
        local vide = #(p.annonces or {}) == 0
        p.vide.titre = vide and "Aucune annonce" or ""
        p.vide.texte = vide and "Publie la première avec +" or nil
    end,
    Annonce = function(p) E.annonces.Charger(p) LPTel.AnnoncesNouvelles = 0 end,
}
hook.Add("LPTel_Annonce", "LPTel.Ecrans", function(id, supprimee)
    local c = UI.Courant()
    if UI.Ouvert() and IsValid(c) and c.nom == "annonces" then
        c.def.Annonce(c)
    elseif UI.Ouvert() and not supprimee then
        UI.Ile({ titre = "Nouvelle annonce", texte = "Ouvre Annonces pour la lire", icone = "megaphone", couleur = { 224, 162, 74 }, duree = 3,
            clic = function()
                local t = LPTel.Actuel()
                if t and not t.verrouille then UI.OuvrirApp("annonces") end
            end })
    end
end)

E.annonce_nouvelle = {
    Construire = function(p)
        local w, h = p:GetWide(), p:GetTall()
        local y = UI.Entete(p, "Annonces", "Publier")
        p.cat, p.anonyme = 1, false
        local prix = LPTel.PrixAnnonces or { CA.Prix, CA.PrixAnonyme }
        -- catégories
        local zone = vgui.Create("DPanel", p)
        zone:SetPos(U(18), y)
        zone:SetSize(w - U(36), U(72))
        zone.Paint = function() end
        local x, yy = 0, 0
        for i, c in ipairs(CA.Categories) do
            local bw = UI.Larg(c.nom, F.PetitG) + U(26)
            if x + bw > zone:GetWide() then x, yy = 0, yy + U(38) end
            local b = vgui.Create("DButton", zone)
            b:SetText("")
            b:SetPos(x, yy)
            b:SetSize(bw, U(32))
            b.v = 0
            b.Paint = function(self, cw, ch)
                self.v = H.Lisser(self.v, p.cat == i and 1 or (self:IsHovered() and 0.3 or 0), 14)
                UI.Boite(0, 0, cw, ch, ch / 2, Melange({ 27, 41, 66 }, c.fond, self.v))
                UI.TexteV(c.nom, F.PetitG, cw / 2, ch / 2, Melange({ 201, 209, 222 }, c.texte, self.v), 255, 1)
            end
            b.DoClick = function() UI.Son("Toucher") p.cat = i end
            x = x + bw + U(6)
        end
        local champ = UI.Champ(p, "Ton annonce (" .. CA.MaxTexte .. " caractères)", CA.MaxTexte)
        champ:SetMultiline(true)
        champ:SetPos(U(18), y + U(82))
        champ:SetSize(w - U(36), U(150))
        champ:SetTextInset(U(16), U(10))
        -- anonyme
        local ano = vgui.Create("DPanel", p)
        ano:SetPos(U(18), y + U(244))
        ano:SetSize(w - U(36), U(64))
        ano.Paint = function(self, aw, ah)
            UI.Boite(0, 0, aw, ah, U(18), C.Carte)
            UI.TexteV("Annonce anonyme", F.TexteG, U(18), ah / 2 - U(9), C.Texte)
            UI.TexteV("Ton numéro est caché · " .. UI.Argent(prix[2]) .. " au lieu de " .. UI.Argent(prix[1]), F.Petit, U(18), ah / 2 + U(11), C.Gris)
        end
        local sw = UI.Interrupteur(ano, false, function(v) p.anonyme = v end)
        sw:SetPos(ano:GetWide() - U(66), U(17))
        local lp = LocalPlayer()
        local publier = UI.Bouton(p, function() return "Publier · " .. UI.Argent(p.anonyme and prix[2] or prix[1]) end, "primaire", function(self)
            local texte = string.Trim(champ:GetText())
            if texte == "" then return UI.Bandeau("Écris le texte de l'annonce.", "erreur") end
            self.actif = false
            local cat, anonyme = p.cat, p.anonyme
            LPTel.Action(OP.ANNONCE_PUBLIER, function() net.WriteUInt(cat, 3) net.WriteString(texte) net.WriteBool(anonyme) end, function(ok, message)
                if IsValid(self) then self.actif = true end
                if message ~= "" then UI.Bandeau(message, not ok and "erreur" or nil) end
                if ok and IsValid(p) then UI.Son("Envoi") UI.Retour() end
            end)
        end, "megaphone")
        publier:SetPos(U(18), y + U(322))
        publier:SetSize(w - U(36), U(50))
        local info = vgui.Create("DPanel", p)
        info:SetPos(U(18), y + U(382))
        info:SetSize(w - U(36), U(40))
        info:SetMouseInputEnabled(false)
        info.Paint = function(self, iw)
            local argent = lp.getDarkRPVar and lp:getDarkRPVar("money") or 0
            UI.TexteV("Payé en liquide · tu as " .. UI.Argent(argent), F.Petit, iw / 2, U(10), C.Gris, 255, 1)
            UI.TexteV("Le staff voit toujours l'auteur d'une annonce", F.Petit, iw / 2, U(30), C.Doux, 255, 1)
        end
    end,
}

