-- oink.industries
-- lua source: addons/lp_bar/lua/lp_bar/cl_bar.lua
--[[-------------------------------------------------------------------------
    lp_bar 2.0.0 : fenêtres (client)
    - CAISSE : écran tactile de caisse enregistreuse.
        Barman : ticket (lignes, total TTC), pavé numérique (quantité), touches colorées des boissons, client,
                 « Envoyer le ticket » ; tickets en attente ; écran « Gestion » (réassort, prix, cocktail, ouverture).
        Client : son ticket (lignes, total) → Espèces / Carte bancaire / Refuser ; sinon la carte.
    - STATION : préparation (boisson + client) pour le barman.
    N'affiche que ce que le serveur envoie (LPBar.Menu) ; chaque bouton envoie une demande revérifiée par le serveur.
---------------------------------------------------------------------------]]
local B = LPBar
local cfg = B.Config
local OP = B.OP
local H = LPHud
if not H then
    ErrorNoHalt("[lp_bar] lp_hud est introuvable : la caisse du bar ne sera pas affichée.\n")
    return
end
local S = H.S

---------------------------------------------------------------- couleurs
-- caisse : boîtier noir, écran clair, touches pastel par boisson (inspiré des caisses tactiles de commerce)
local K = {
    Boitier = { 24, 25, 28 }, BoitierBord = { 52, 54, 60 }, Ecran = { 244, 246, 249 }, Ligne = { 222, 226, 232 },
    Texte = { 32, 36, 44 }, Texte2 = { 112, 120, 134 }, Blanc = { 255, 255, 255 }, Barre = { 233, 237, 243 },
    Rouge = { 226, 76, 72 }, Vert = { 72, 172, 98 }, Bleu = { 62, 112, 204 }, Orange = { 244, 162, 58 },
    Jaune = { 246, 204, 72 }, Marron = { 132, 94, 64 }, Gris = { 206, 211, 219 },
}
local TOUCHE = {
    cafe = { 196, 156, 120 }, coca = { 236, 104, 98 }, diabolo = { 118, 206, 146 }, biere = { 247, 198, 86 },
    vin = { 204, 98, 128 }, pastis = { 249, 226, 128 }, whisky = { 220, 158, 92 }, cocktail = { 246, 146, 90 },
}
-- station : style du HUD (bleu nuit, ivoire, or)
local HC = H.Config and H.Config.Couleurs or {}
local C = {
    Marine = HC.Marine or { 11, 20, 40 }, Carte = HC.MarineCarte or { 19, 30, 54 }, Bord = HC.MarineBord or { 34, 48, 77 },
    Ivoire = HC.Ivoire or { 243, 239, 227 }, Or = HC.Or or { 198, 163, 94 }, Gris = HC.TexteMarine or { 155, 164, 185 },
    Rouge = { 217, 71, 77 }, Vert = { 92, 184, 120 },
}

local P, L = {}, {}
local function polices()
    P.Titre = H.Police("BarTitre", 800, 20)
    P.Texte = H.Police("BarTexte", 600, 14)
    P.Petit = H.Police("BarPetit", 500, 12)
    P.Bouton = H.Police("BarBouton", 700, 13)
    P.Touche = H.Police("BarTouche", 700, 15)
    P.Chiffre = H.Police("BarChiffre", 700, 20)
    P.Total = H.Police("BarTotal", 800, 24)
    P.Logo = H.Police("BarLogo", 900, 18)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()

local function envoyer(op, ent, ecrire)
    net.Start("LPBar.Action")
    net.WriteUInt(op, B.BITS)
    net.WriteEntity(ent)
    if ecrire then ecrire() end
    net.SendToServer()
end

local function argent(n) return (string.format("%d,00 €", n)) end

-- bouton générique : fond (couleur), texte (couleur), coins arrondis ; peint à la main
local function touche(parent, texte, fond, couleurTexte, fn, police)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.survol, b.texte, b.fond, b.ct, b.police = 0, texte, fond, couleurTexte or K.Texte, police or P.Touche
    function b:Paint(w, h)
        self.survol = H.Lisser(self.survol, (self:IsHovered() and self:IsEnabled()) and 1 or 0, 16)
        local f = self.fond
        local k = self:IsEnabled() and (1 - 0.12 * self.survol) or 0.55
        local col = { f[1] * k + (self:IsEnabled() and 0 or 120), f[2] * k + (self:IsEnabled() and 0 or 120), f[3] * k + (self:IsEnabled() and 0 or 120) }
        H.Boite(0, S(2), w, h - S(2), S(6), { f[1] * 0.7, f[2] * 0.7, f[3] * 0.7 }, 255)      -- ombre (touche en relief)
        H.Boite(0, self:IsDown() and S(2) or 0, w, h - S(2), S(6), col, 255)
        local t = self.texte
        if isfunction(t) then t = t() end
        local lignes = string.Explode("\n", t)
        local lh = H.Hauteur(self.police)
        local y0 = (h - S(2) - lh * #lignes) / 2 + (self:IsDown() and S(2) or 0)
        for i, l in ipairs(lignes) do H.Texte(l, self.police, w / 2, y0 + (i - 1) * lh, self.ct, self:IsEnabled() and 255 or 150, 1) end
        return true
    end
    b.DoClick = function(self) surface.PlaySound("buttons/lightswitch2.wav") fn(self) end
    return b
end

local fenetre, courant, donnees, barman, genre
-- état local de la caisse (gardé quand la fenêtre se met à jour)
local ticket, qte, client, vue, brouillon = {}, "", 0, "vente", nil
local prixSel, prixSaisie = nil, ""   -- saisie d'un prix au pavé (écran Gestion)
-- état local de la station
local destinataire = 0

local function nomJoueur(idx)
    local p = Entity(idx or 0)
    if not IsValid(p) or not p:IsPlayer() then return "?" end
    return H.NomVisible and H.NomVisible(p) or p:Nick()
end

-- joueurs au bar (autour de l'objet), triés par distance
local function procheDe(ent)
    local l = {}
    if not IsValid(ent) then return l end
    local pos = ent:GetPos()
    for _, pl in ipairs(player.GetAll()) do
        if pl ~= LocalPlayer() and pl:Alive() and pl:GetPos():DistToSqr(pos) <= cfg.DistanceClient ^ 2 then l[#l + 1] = pl end
    end
    table.sort(l, function(a, b) return a:GetPos():DistToSqr(pos) < b:GetPos():DistToSqr(pos) end)
    return l
end

local construire

---------------------------------------------------------------- CAISSE : barre d'état (haut de l'écran)
local function barreEtat(p, sx, sy, sw)
    local h = S(30)
    local ouvert = donnees.o == 1
    if barman then
        local b = touche(p, function() return ouvert and "Ouvert" or "Fermé" end, ouvert and K.Vert or K.Rouge, K.Blanc, function()
            envoyer(OP.OUVRIR, courant, function() net.WriteBool(not ouvert) end)
        end, P.Bouton)
        b:SetPos(sx + sw - S(96), sy + S(4)) b:SetSize(S(88), h - S(4))
    end
    return h
end

local function peindreBarre(sx, sy, sw)
    local h = S(30)
    H.Boite(sx, sy, sw, h, S(6), K.Barre, 255)
    H.Boite(sx + S(8), sy + S(6), S(18), S(18), S(4), K.Rouge, 255)
    H.Texte("L", P.Bouton, sx + S(17), sy + S(6) + (S(18) - L.Bouton) / 2, K.Blanc, 255, 1)
    H.Texte("LIBERTY BAR", P.Bouton, sx + S(32), sy + (h - L.Bouton) / 2, K.Texte, 255)
    local heure = os.date("%d/%m · %H:%M")
    H.Texte(heure, P.Petit, sx + sw / 2, sy + (h - L.Petit) / 2, K.Texte2, 255, 1)
    if not barman then
        local ouvert = donnees.o == 1
        H.Rond(sx + sw - S(70), sy + h / 2, S(4), ouvert and K.Vert or K.Rouge, 255)
        H.Texte(ouvert and "Ouvert" or "Fermé", P.Petit, sx + sw - S(60), sy + (h - L.Petit) / 2, K.Texte2, 255)
    end
    return h
end

---------------------------------------------------------------- CAISSE barman : ticket + pavé + touches
local function totalTicket()
    local t = 0
    for _, l in ipairs(ticket) do t = t + l.q * ((donnees.p or {})[l.i] or cfg.Boissons[l.i].prix) end
    return t
end

local function ajouter(i)
    local q = math.Clamp(tonumber(qte) or 1, 1, cfg.Ticket.QteMax)
    qte = ""
    for _, l in ipairs(ticket) do
        if l.i == i then l.q = math.min(cfg.Ticket.QteMax, l.q + q) return end
    end
    if #ticket >= cfg.Ticket.Lignes then return end
    ticket[#ticket + 1] = { i = i, q = q }
end

local function venteBarman(p, sx, sy, sw, sh)
    local gap = S(8)
    local lw = math.floor(sw * 0.36)
    -- colonne de gauche : ticket
    local ty, th = sy, math.floor(sh * 0.50)
    local zoneTicket = vgui.Create("DPanel", p)
    zoneTicket:SetPos(sx, ty) zoneTicket:SetSize(lw, th)
    function zoneTicket:Paint(w, h)
        H.BoiteBord(0, 0, w, h, S(6), K.Blanc, K.Ligne, 255)
        H.Texte("Ticket", P.Bouton, S(10), S(8), K.Texte, 255)
        local cl = client > 0 and nomJoueur(client) or "aucun client"
        H.Texte("Pour : " .. cl, P.Petit, w - S(10), S(9), client > 0 and K.Texte or K.Rouge, 255, 2)
        H.Boite(S(8), S(8) + L.Bouton + S(4), w - S(16), 1, 0, K.Ligne, 255)
        local y = S(14) + L.Bouton + S(4)
        if #ticket == 0 then H.Texte("Touchez une boisson pour l'ajouter.", P.Petit, w / 2, y + S(14), K.Texte2, 255, 1) end
        for _, l in ipairs(ticket) do
            local b = cfg.Boissons[l.i]
            local pu = (donnees.p or {})[l.i] or b.prix
            H.Texte(l.q .. " × " .. H.Couper(B.NomBoisson(b, courant), P.Texte, w - S(120)), P.Texte, S(10), y, K.Texte, 255)
            H.Texte(argent(l.q * pu), P.Texte, w - S(10), y, K.Texte, 255, 2)
            y = y + L.Texte + S(5)
        end
        H.Boite(S(8), h - S(40), w - S(16), 1, 0, K.Ligne, 255)
        H.Texte("Total TTC", P.Texte, S(10), h - S(34) + (S(30) - L.Texte) / 2, K.Texte, 255)
        H.Texte(argent(totalTicket()), P.Total, w - S(10), h - S(34) + (S(30) - L.Total) / 2, K.Texte, 255, 2)
    end
    -- pavé numérique (quantité) + touches de fonction (comme une caisse)
    local py = ty + th + gap
    local ph = sy + sh - py
    local colF = math.floor(lw * 0.30)
    local fonctions = {
        { "Gestion", K.Bleu, K.Blanc, function() vue = "gestion" construire() end },
        { "Effacer\nligne", K.Orange, K.Texte, function() table.remove(ticket) construire() end },
        { "CL", K.Orange, K.Texte, function() ticket, qte = {}, "" construire() end },
    }
    local fh = (ph - gap * (#fonctions - 1)) / #fonctions
    for k, f in ipairs(fonctions) do
        local b = touche(p, f[1], f[2], f[3], f[4], P.Bouton)
        b:SetPos(sx, py + (k - 1) * (fh + gap)) b:SetSize(colF, fh)
    end
    local nx, nw = sx + colF + gap, lw - colF - gap
    local affichage = vgui.Create("DPanel", p)
    affichage:SetPos(nx, py) affichage:SetSize(nw, S(30))
    function affichage:Paint(w, h)
        H.BoiteBord(0, 0, w, h, S(6), K.Blanc, K.Ligne, 255)
        H.Texte("Quantité", P.Petit, S(8), (h - L.Petit) / 2, K.Texte2, 255)
        H.Texte(qte == "" and "1" or qte, P.Chiffre, w - S(10), (h - L.Chiffre) / 2, K.Texte, 255, 2)
    end
    local cles = { "7", "8", "9", "4", "5", "6", "1", "2", "3", "", "0", "" }
    local ky = py + S(30) + gap
    local kw, kh = (nw - gap * 2) / 3, (sy + sh - ky - gap * 3) / 4
    for k, c in ipairs(cles) do
        if c ~= "" then
            local b = touche(p, c, K.Blanc, K.Texte, function()
                if #qte < 2 then qte = qte .. c end
                if (tonumber(qte) or 0) > cfg.Ticket.QteMax then qte = tostring(cfg.Ticket.QteMax) end
                if qte == "0" then qte = "" end
            end, P.Chiffre)
            b:SetPos(nx + ((k - 1) % 3) * (kw + gap), ky + math.floor((k - 1) / 3) * (kh + gap)) b:SetSize(kw, kh)
        end
    end

    -- droite : touches des boissons
    local rx, rw = sx + lw + gap * 2, sw - lw - gap * 2
    local cols = 4
    local tw = (rw - gap * (cols - 1)) / cols
    local thT = S(70)
    for i, b in ipairs(cfg.Boissons) do
        local dispo = (donnees.d or {})[i] == 1
        local prix = (donnees.p or {})[i] or b.prix
        local t = touche(p, B.NomBoisson(b, courant) .. "\n" .. argent(prix) .. (dispo and "" or "\n(épuisé)"), TOUCHE[b.id] or K.Gris, K.Texte,
            function() ajouter(i) construire() end, P.Touche)
        t:SetPos(rx + ((i - 1) % cols) * (tw + gap), sy + math.floor((i - 1) / cols) * (thT + gap)) t:SetSize(tw, thT)
    end
    -- tickets en attente
    local ay = sy + math.ceil(#cfg.Boissons / cols) * (thT + gap) + gap
    local attente = vgui.Create("DPanel", p)
    local bas = S(54)
    attente:SetPos(rx, ay) attente:SetSize(rw, sy + sh - bas - gap - ay)
    function attente:Paint(w, h)
        H.BoiteBord(0, 0, w, h, S(6), K.Blanc, K.Ligne, 255)
        H.Texte("Tickets en attente de paiement", P.Bouton, S(10), S(8), K.Texte, 255)
        if #(donnees.tk or {}) == 0 then H.Texte("Aucun.", P.Petit, S(10), S(14) + L.Bouton, K.Texte2, 255) end
        H.Texte(donnees.st == 1 and ((donnees.n or 0) .. " verre(s) sur la station") or "Pas de station posée", P.Petit, w - S(10), S(10), K.Texte2, 255, 2)
    end
    local y = S(14) + L.Bouton
    for _, tk in ipairs(donnees.tk or {}) do
        if y + S(26) > attente:GetTall() - S(6) then break end
        local l = vgui.Create("DPanel", attente)
        l:SetPos(S(8), y) l:SetSize(rw - S(16), S(26))
        function l:Paint(w, h)
            H.Boite(0, 0, w, h, S(5), K.Barre, 255)
            local reste = string.format("%d:%02d", math.floor(tk.r / 60), tk.r % 60)
            H.Texte(nomJoueur(tk.i) .. "  ·  " .. argent(tk.t) .. "  ·  " .. (tk.en == 1 and "paiement par carte en cours" or ("expire dans " .. reste)),
                P.Petit, S(8), (h - L.Petit) / 2, K.Texte, 255)
        end
        if tk.en ~= 1 then
            local a = touche(l, "Annuler", K.Rouge, K.Blanc, function()
                envoyer(OP.ANNULER_TICKET, courant, function() net.WriteUInt(tk.i, 8) end)
            end, P.Petit)
            a:SetPos(l:GetWide() - S(74), S(3)) a:SetSize(S(70), S(20))
        end
        y = y + S(30)
    end
    -- bas : client, annuler, envoyer
    local by = sy + sh - bas
    local proches = procheDe(courant)
    if client > 0 and not IsValid(Entity(client)) then client = 0 end
    if client == 0 and proches[1] then client = proches[1]:EntIndex() end
    local function tourner(sens)
        if #proches == 0 then client = 0 return end
        local k = 0
        for n, pl in ipairs(proches) do if pl:EntIndex() == client then k = n end end
        k = ((k - 1 + sens) % #proches) + 1
        client = proches[k]:EntIndex()
        construire()
    end
    local bw = (rw - gap * 2) / 3
    local cb = touche(p, function() return "Client (changer)\n" .. (client > 0 and nomJoueur(client) or "personne au bar") end, K.Jaune, K.Texte, function() tourner(1) end, P.Bouton)
    cb:SetPos(rx, by) cb:SetSize(bw, bas)
    cb.DoRightClick = function() tourner(-1) end
    local an = touche(p, "Annuler\nle ticket", K.Rouge, K.Blanc, function() ticket, qte = {}, "" construire() end, P.Bouton)
    an:SetPos(rx + bw + gap, by) an:SetSize(bw, bas)
    local ok = touche(p, function() return "Envoyer le ticket\n" .. argent(totalTicket()) end, K.Vert, K.Blanc, function()
        if #ticket == 0 or client == 0 then return end
        envoyer(OP.TICKET, courant, function()
            net.WriteUInt(client, 8)
            net.WriteUInt(#ticket, 4)
            for _, l in ipairs(ticket) do net.WriteUInt(l.i, 8) net.WriteUInt(l.q, 5) end
        end)
        ticket, qte = {}, ""
        construire()
    end, P.Bouton)
    ok:SetPos(rx + (bw + gap) * 2, by) ok:SetSize(bw, bas)
    ok:SetEnabled(#ticket > 0 and client > 0)
end

---------------------------------------------------------------- CAISSE barman : gestion (réassort, prix, cocktail)
local function gestion(p, sx, sy, sw, sh)
    local gap = S(8)
    local retour = touche(p, "‹ Vente", K.Bleu, K.Blanc, function() vue = "vente" construire() end, P.Bouton)
    retour:SetPos(sx, sy) retour:SetSize(S(110), S(34))
    -- réassort
    local lw = math.floor(sw * 0.42)
    local y = sy + S(34) + gap
    for fi, f in ipairs(cfg.Familles) do
        local carte = vgui.Create("DPanel", p)
        carte:SetPos(sx, y) carte:SetSize(lw, S(62))
        local stock = (donnees.s or {})[fi] or 0
        function carte:Paint(w, h)
            H.BoiteBord(0, 0, w, h, S(6), K.Blanc, K.Ligne, 255)
            H.Texte(f.nom, P.Texte, S(10), S(8), K.Texte, 255)
            H.Texte(stock .. " / " .. cfg.StockMax .. " doses", P.Petit, S(10), S(10) + L.Texte, K.Texte2, 255)
            H.Boite(S(10), h - S(14), w - S(150), S(6), S(3), K.Barre, 255)
            H.Boite(S(10), h - S(14), (w - S(150)) * math.Clamp(stock / cfg.StockMax, 0, 1), S(6), S(3), stock > 0 and K.Vert or K.Rouge, 255)
        end
        local b = touche(carte, "Commander\n" .. f.doses .. " doses · " .. f.prix .. " €", K.Vert, K.Blanc, function()
            envoyer(OP.REASSORT, courant, function() net.WriteUInt(fi, 4) end)
        end, P.Petit)
        b:SetPos(lw - S(132), S(8)) b:SetSize(S(124), S(46))
        b:SetEnabled(stock + f.doses <= cfg.StockMax)
        y = y + S(62) + gap
    end
    -- cocktail maison
    local champ = vgui.Create("DTextEntry", p)
    champ:SetPos(sx, y + S(18)) champ:SetSize(lw - S(104), S(34))
    champ:SetPlaceholderText("Nom du cocktail maison")
    local caisse = courant
    champ:SetValue(brouillon or (IsValid(caisse) and caisse:GetNW2String("lpbar_cocktail", "") or ""))
    champ.OnChange = function(self) brouillon = self:GetValue() end
    champ:SetFont(P.Texte)
    function champ:AllowInput() return #self:GetValue() >= cfg.NomCocktailMax * 2 end
    local titre = vgui.Create("DPanel", p)
    titre:SetPos(sx, y) titre:SetSize(lw, S(16))
    function titre:Paint() H.Texte("Cocktail maison", P.Petit, 0, 0, K.Texte2, 255) end
    local ren = touche(p, "Renommer", K.Bleu, K.Blanc, function()
        envoyer(OP.NOM, courant, function() net.WriteString(string.sub(champ:GetValue(), 1, cfg.NomCocktailMax * 2)) end)
        brouillon = nil
    end, P.Bouton)
    ren:SetPos(sx + lw - S(96), y + S(18)) ren:SetSize(S(96), S(34))
    -- prix : le barman fixe ses propres prix (ligne touchée → saisie au pavé, ou ± 10 €), bornés par boisson
    local rx, rw = sx + lw + gap * 2, sw - lw - gap * 2
    local tt = vgui.Create("DPanel", p)
    tt:SetPos(rx, sy) tt:SetSize(rw, S(34))
    function tt:Paint(w, h) H.Texte("Vos prix de vente : touchez une boisson pour taper son prix", P.Bouton, 0, (h - L.Bouton) / 2, K.Texte, 255) end
    local ly = sy + S(34) + gap
    local lh = (sy + sh - ly - gap * (#cfg.Boissons - 1)) / #cfg.Boissons
    for i, b in ipairs(cfg.Boissons) do
        local v = (donnees.p or {})[i] or b.prix
        local l = vgui.Create("DButton", p)
        l:SetText("")
        l:SetPos(rx, ly + (i - 1) * (lh + gap)) l:SetSize(rw, lh)
        function l:Paint(w, h)
            local choisi = prixSel == i
            H.BoiteBord(0, 0, w, h, S(6), choisi and { 232, 240, 255 } or K.Blanc, choisi and K.Bleu or K.Ligne, 255)
            H.Boite(S(6), S(6), S(6), h - S(12), S(3), TOUCHE[b.id] or K.Gris, 255)
            H.Texte(B.NomBoisson(b, courant), P.Texte, S(20), (h - L.Texte) / 2, K.Texte, 255)
            H.Texte(argent(v), P.Texte, w - S(112), (h - L.Texte) / 2, K.Texte, 255, 2)
            return true
        end
        l.DoClick = function() prixSel, prixSaisie = i, "" surface.PlaySound("buttons/lightswitch2.wav") construire() end
        local function changer(delta)
            envoyer(OP.PRIX, courant, function() net.WriteUInt(i, 8) net.WriteUInt(math.Clamp(v + delta, b.min, b.max), 16) end)
        end
        local moins = touche(l, "−", K.Gris, K.Texte, function() changer(-10) end, P.Chiffre)
        moins:SetPos(rw - S(96), (lh - S(28)) / 2) moins:SetSize(S(40), S(28))
        local plus = touche(l, "+", K.Gris, K.Texte, function() changer(10) end, P.Chiffre)
        plus:SetPos(rw - S(50), (lh - S(28)) / 2) plus:SetSize(S(40), S(28))
    end
    -- pavé de saisie du prix (sous le cocktail maison)
    local py = y + S(18) + S(34) + gap * 2
    local ph = sy + sh - py
    local bsel = cfg.Boissons[prixSel or 0]
    local ecran = vgui.Create("DPanel", p)
    ecran:SetPos(sx, py) ecran:SetSize(lw, S(52))
    function ecran:Paint(w, h)
        H.BoiteBord(0, 0, w, h, S(6), K.Blanc, K.Ligne, 255)
        if not bsel then
            H.Texte("Touchez une boisson à droite pour fixer son prix.", P.Petit, w / 2, (h - L.Petit) / 2, K.Texte2, 255, 1)
            return
        end
        H.Texte("Prix : " .. B.NomBoisson(bsel, courant), P.Texte, S(10), S(7), K.Texte, 255)
        H.Texte("entre " .. bsel.min .. " et " .. bsel.max .. " €", P.Petit, S(10), h - S(7) - L.Petit, K.Texte2, 255)
        local t = prixSaisie == "" and tostring((donnees.p or {})[prixSel] or bsel.prix) or prixSaisie
        local hors = prixSaisie ~= "" and ((tonumber(prixSaisie) or 0) < bsel.min or (tonumber(prixSaisie) or 0) > bsel.max)
        H.Texte(t .. " €", P.Total, w - S(10), (h - L.Total) / 2, hors and K.Rouge or (prixSaisie == "" and K.Texte2 or K.Texte), 255, 2)
    end
    local ky = py + S(52) + gap
    local kh = (sy + sh - ky - gap) / 2
    local kw = (lw - gap * 5) / 6
    local cles = { "1", "2", "3", "4", "5", "CL", "6", "7", "8", "9", "0", "OK" }
    for k, c in ipairs(cles) do
        local fond, ct, fn = K.Blanc, K.Texte, nil
        if c == "CL" then
            fond, fn = K.Orange, function() prixSaisie = "" end
        elseif c == "OK" then
            fond, ct = K.Vert, K.Blanc
            fn = function()
                local n = tonumber(prixSaisie)
                if not bsel or not n then return end
                n = math.Clamp(math.floor(n), bsel.min, bsel.max)
                envoyer(OP.PRIX, courant, function() net.WriteUInt(prixSel, 8) net.WriteUInt(n, 16) end)
                prixSaisie = ""
            end
        else
            fn = function()
                if not bsel or #prixSaisie >= 4 then return end
                prixSaisie = prixSaisie .. c
                if prixSaisie == "0" then prixSaisie = "" end
            end
        end
        local bt = touche(p, c == "OK" and "Valider" or c, fond, ct, fn, c == "OK" and P.Bouton or P.Chiffre)
        bt:SetPos(sx + ((k - 1) % 6) * (kw + gap), ky + math.floor((k - 1) / 6) * (kh + gap)) bt:SetSize(kw, kh)
        bt:SetEnabled(bsel ~= nil)
    end
end

---------------------------------------------------------------- CAISSE client : ticket à payer, sinon la carte
local function vueClient(p, sx, sy, sw, sh)
    local gap = S(8)
    local tk = donnees.t
    if tk then
        local recu = vgui.Create("DPanel", p)
        recu:SetPos(sx, sy) recu:SetSize(sw, sh - S(62) * 2 - gap * 2)
        function recu:Paint(w, h)
            H.BoiteBord(0, 0, w, h, S(6), K.Blanc, K.Ligne, 255)
            H.Texte("Ticket n° " .. (tk.n or 0), P.Bouton, w / 2, S(12), K.Texte, 255, 1)
            H.Texte(os.date("%d/%m/%Y  %H:%M"), P.Petit, w / 2, S(14) + L.Bouton, K.Texte2, 255, 1)
            local y = S(24) + L.Bouton + L.Petit
            for _, l in ipairs(tk.l or {}) do
                local b = cfg.Boissons[l[1]]
                if b then
                    H.Texte(l[2] .. " × " .. H.Couper(B.NomBoisson(b, courant), P.Texte, w - S(130)), P.Texte, S(16), y, K.Texte, 255)
                    H.Texte(argent(l[2] * l[3]), P.Texte, w - S(16), y, K.Texte, 255, 2)
                    y = y + L.Texte + S(6)
                end
            end
            H.Boite(S(12), h - S(52), w - S(24), 1, 0, K.Ligne, 255)
            H.Texte("Total TTC", P.Texte, S(16), h - S(46) + (S(40) - L.Texte) / 2, K.Texte, 255)
            H.Texte(argent(tk.t or 0), P.Total, w - S(16), h - S(46) + (S(40) - L.Total) / 2, K.Texte, 255, 2)
        end
        local by = sy + sh - S(62) * 2 - gap
        if tk.en == 1 then
            local att = vgui.Create("DPanel", p)
            att:SetPos(sx, by) att:SetSize(sw, S(62) * 2 + gap)
            function att:Paint(w, h) H.Texte("Paiement par carte en cours…", P.Touche, w / 2, (h - L.Touche) / 2, K.Texte2, 255, 1) end
            return
        end
        local bw = (sw - gap) / 2
        local es = touche(p, "Espèces", K.Vert, K.Blanc, function() envoyer(OP.PAYER, courant, function() net.WriteUInt(1, 2) end) end)
        es:SetPos(sx, by) es:SetSize(bw, S(62))
        local cb = touche(p, "Carte bancaire", K.Bleu, K.Blanc, function() envoyer(OP.PAYER, courant, function() net.WriteUInt(2, 2) end) end)
        cb:SetPos(sx + bw + gap, by) cb:SetSize(bw, S(62))
        local re = touche(p, "Refuser le ticket", K.Rouge, K.Blanc, function() envoyer(OP.REFUSER, courant) end)
        re:SetPos(sx, by + S(62) + gap) re:SetSize(sw, S(62))
        return
    end
    -- pas de ticket : la carte (lecture seule)
    local cols = 2
    local tw = (sw - gap) / cols
    local n = #cfg.Boissons
    local thT = math.min(S(64), (sh - S(40) - gap * (math.ceil(n / cols) - 1)) / math.ceil(n / cols))
    for i, b in ipairs(cfg.Boissons) do
        local dispo = (donnees.d or {})[i] == 1
        local prix = (donnees.p or {})[i] or b.prix
        local carte = vgui.Create("DPanel", p)
        carte:SetPos(sx + ((i - 1) % cols) * (tw + gap), sy + math.floor((i - 1) / cols) * (thT + gap)) carte:SetSize(tw, thT)
        function carte:Paint(w, h)
            local f = TOUCHE[b.id] or K.Gris
            H.Boite(0, 0, w, h, S(6), dispo and f or K.Gris, 255)
            H.Texte(B.NomBoisson(b, courant), P.Touche, S(10), h / 2 - L.Touche, K.Texte, 255)
            H.Texte(dispo and ((b.alcool or 0) > 0 and "Alcool" or "Sans alcool") or "Épuisé", P.Petit, S(10), h / 2 + S(2), K.Texte, 200)
            H.Texte(argent(prix), P.Touche, w - S(10), (h - L.Touche) / 2, K.Texte, 255, 2)
        end
    end
    local pied = vgui.Create("DPanel", p)
    pied:SetPos(sx, sy + sh - S(32)) pied:SetSize(sw, S(32))
    function pied:Paint(w, h)
        H.Texte(donnees.o == 1 and "Demandez votre boisson au barman : il vous enverra le ticket." or "Le bar est fermé pour le moment.",
            P.Petit, w / 2, (h - L.Petit) / 2, K.Texte2, 255, 1)
    end
end

---------------------------------------------------------------- STATION : préparation (barman)
local function station(p, w, h)
    local d, ent = donnees, courant
    local x, y, lw = S(20), S(74), w - S(40)
    if d.sc == 1 then
        local msg = vgui.Create("DPanel", p)
        msg:SetPos(x, y) msg:SetSize(lw, S(40))
        function msg:Paint(mw, mh)
            H.Boite(0, 0, mw, mh, S(8), C.Carte, 255)
            H.Texte("Pose d'abord ta caisse (F4) : elle garde le stock et les prix.", P.Texte, S(12), (mh - L.Texte) / 2, C.Rouge, 255)
        end
        y = y + S(48)
    end
    -- destinataire : « Au comptoir » ou un joueur au bar ; clic = suivant, clic droit = précédent
    local function liste()
        local l = { 0 }
        for _, pl in ipairs(procheDe(ent)) do l[#l + 1] = pl:EntIndex() end
        return l
    end
    local function tourner(sens)
        local l = liste()
        local k = 1
        for n, idx in ipairs(l) do if idx == destinataire then k = n end end
        destinataire = l[((k - 1 + sens) % #l) + 1]
    end
    local dest = touche(p, function()
        if destinataire ~= 0 and not IsValid(Entity(destinataire)) then destinataire = 0 end
        return destinataire == 0 and "Pour : au comptoir (le premier venu)   ·   changer" or ("Pour : " .. nomJoueur(destinataire) .. "   ·   changer")
    end, C.Bord, C.Ivoire, function() tourner(1) end, P.Bouton)
    dest:SetPos(x, y) dest:SetSize(lw, S(34))
    dest.DoRightClick = function() tourner(-1) end
    y = y + S(42)
    local enCours = vgui.Create("DPanel", p)
    enCours:SetPos(x, y) enCours:SetSize(lw, S(30))
    function enCours:Paint(bw, bh)
        local fin, dur = IsValid(ent) and ent:GetNW2Float("lpbar_prepfin", 0) or 0, IsValid(ent) and ent:GetNW2Float("lpbar_prepdur", 1) or 1
        H.Boite(0, 0, bw, bh, S(8), C.Carte, 255)
        if fin > CurTime() then
            local b = B.Boisson(IsValid(ent) and ent:GetNW2Int("lpbar_prepb", 0) or 0)
            local k = 1 - math.Clamp((fin - CurTime()) / math.max(dur, 0.1), 0, 1)
            H.Texte("En préparation : " .. (b and B.NomBoisson(b, ent) or "…"), P.Petit, S(12), S(5), C.Ivoire, 255)
            H.Boite(S(12), bh - S(8), bw - S(24), S(3), S(1), C.Marine, 255)
            H.Boite(S(12), bh - S(8), (bw - S(24)) * k, S(3), S(1), C.Or, 255)
        else
            H.Texte((d.n or 0) .. " verre(s) servi(s) sur la station · reste à côté pendant la préparation", P.Petit, S(12), (bh - L.Petit) / 2, C.Gris, 255)
        end
    end
    y = y + S(38)
    local grille = vgui.Create("DPanel", p)
    grille:SetPos(x, y) grille:SetSize(lw, h - y - S(20))
    grille.Paint = nil
    local cols, gap = 2, S(8)
    local tw = (lw - gap) / cols
    local th = math.min(S(64), (grille:GetTall() - gap * 3) / 4)
    for i, b in ipairs(cfg.Boissons) do
        local dispo = (d.d or {})[i] == 1
        local bt = touche(grille, function()
            return B.NomBoisson(b, ent) .. "\n" .. (dispo and ((b.alcool or 0) > 0 and "Alcool" or "Sans alcool") or "Plus de stock")
        end, dispo and C.Carte or { 40, 40, 46 }, C.Ivoire, function()
            envoyer(OP.PREPARER, ent, function() net.WriteUInt(i, 8) net.WriteUInt(math.Clamp(destinataire or 0, 0, 255), 8) end)
        end, P.Touche)
        bt:SetPos(((i - 1) % cols) * (tw + gap), math.floor((i - 1) / cols) * (th + gap)) bt:SetSize(tw, th)
        function bt:Think()
            local occupe = IsValid(ent) and ent:GetNW2Float("lpbar_prepfin", 0) > CurTime()
            self:SetEnabled(dispo and not occupe)
        end
    end
end

---------------------------------------------------------------- fenêtre
construire = function()
    if not IsValid(fenetre) then return end
    local p = fenetre
    for _, c in ipairs(p:GetChildren()) do c:Remove() end
    local w, h = p:GetWide(), p:GetTall()
    if genre == 2 then
        local fermer = touche(p, "Fermer", C.Bord, C.Ivoire, function() p:Remove() end, P.Bouton)
        fermer:SetPos(w - S(20) - S(80), S(22)) fermer:SetSize(S(80), S(30))
        return station(p, w, h)
    end
    -- caisse : boîtier + écran
    local m = S(18)
    local sx, sy, sw, sh = m, m, w - m * 2, h - m * 2 - S(16)
    local fermer = touche(p, "×", K.BoitierBord, K.Blanc, function() p:Remove() end, P.Chiffre)
    fermer:SetPos(w - S(40), h - S(30)) fermer:SetSize(S(30), S(24))
    local bh = barreEtat(p, sx + S(8), sy + S(8), sw - S(16))
    local zx, zy, zw, zh = sx + S(8), sy + S(8) + bh + S(8), sw - S(16), sh - S(16) - bh - S(8)
    if not barman then return vueClient(p, zx, zy, zw, zh) end
    if vue == "gestion" then return gestion(p, zx, zy, zw, zh) end
    venteBarman(p, zx, zy, zw, zh)
end

net.Receive("LPBar.Menu", function()
    local ent = net.ReadEntity()
    local typ = net.ReadUInt(2)
    local estBarman = net.ReadBool()
    local ouvrir = net.ReadBool()            -- 2.3.3 : vrai seulement quand ON vient d'appuyer sur E
    local n = net.ReadUInt(16)
    local d = util.JSONToTable(util.Decompress(net.ReadData(n)) or "") or {}
    if not IsValid(ent) then return end
    -- 2.3.3 : une mise à jour ne fait que rafraîchir la fenêtre déjà ouverte sur CET objet. Elle n'ouvre rien (la fenêtre
    -- revenait toute seule chez un client à chaque action du barman) et ne remplace pas la fenêtre d'un autre objet
    -- (caisse ↔ station du barman).
    local memeFenetre = IsValid(fenetre) and courant == ent
    if not ouvrir and not memeFenetre then return end
    local nouvelle = not (memeFenetre and barman == estBarman and genre == typ)
    courant, donnees, barman, genre = ent, d, estBarman, typ
    if nouvelle then
        if IsValid(fenetre) then
            if fenetre.LPEnt == ent then fenetre.LPGarder = true end     -- même objet : on reste abonné aux mises à jour
            fenetre:Remove()
        end
        brouillon, vue, prixSel, prixSaisie = nil, "vente", nil, ""
        if typ == 1 then ticket, qte, client = {}, "", 0 end
        local w, h
        if typ == 2 then w, h = S(560), S(470)
        elseif estBarman then w, h = S(1000), S(640)
        else w, h = S(540), S(600) end
        local p = vgui.Create("EditablePanel")
        fenetre = p
        p:SetSize(w, h) p:Center() p:MakePopup()
        p.t0 = RealTime()
        p.LPEnt = ent
        -- 2.3.3 : fenêtre fermée (bouton, Échap, éloignement) → le serveur arrête de nous envoyer les mises à jour
        function p:OnRemove()
            if not self.LPGarder and IsValid(self.LPEnt) then envoyer(B.OP.FERMER, self.LPEnt) end
        end
        function p:Paint(pw, ph)
            local k = math.Clamp((RealTime() - self.t0) / 0.18, 0, 1)
            if genre == 2 then
                H.BoiteBord(0, 0, pw, ph, S(16), C.Marine, C.Bord, 245 * k)
                H.Texte("Station de préparation", P.Titre, S(20), S(20), C.Ivoire, 255 * k)
                H.Texte("Choisis le client, puis la boisson : la préparation se fait sous les yeux de tous.", P.Petit, S(20), S(20) + L.Titre + S(2), C.Gris, 255 * k)
                return
            end
            -- boîtier de caisse : coque noire, écran clair encastré, petit logo en bas
            local m = S(18)
            H.Boite(0, 0, pw, ph, S(22), K.Boitier, 255 * k)
            H.Boite(S(2), S(2), pw - S(4), S(4), S(2), K.BoitierBord, 120 * k)
            H.Boite(m - S(3), m - S(3), pw - m * 2 + S(6), ph - m * 2 - S(16) + S(6), S(12), { 8, 8, 10 }, 255 * k)
            H.Boite(m, m, pw - m * 2, ph - m * 2 - S(16), S(10), K.Ecran, 255 * k)
            if genre == 1 then peindreBarre(m + S(8), m + S(8), pw - m * 2 - S(16)) end
            H.Texte("LIBERTY", P.Logo, m, ph - S(28), K.Rouge, 255 * k)
            H.Texte("ECR-1", P.Petit, m + H.Largeur("LIBERTY", P.Logo) + S(8), ph - S(24), K.Gris, 200 * k)
        end
        function p:Think()
            if input.IsKeyDown(KEY_ESCAPE) then self:Remove() gui.HideGameUI() return end
            local moi = LocalPlayer()
            if not IsValid(courant) or not IsValid(moi) or not moi:Alive() or moi:GetPos():DistToSqr(courant:GetPos()) > 260 * 260 then self:Remove() end
        end
    end
    construire()
end)

hook.Add("LPHud_Echelle", "LPBar", function()
    polices()
    if IsValid(fenetre) then construire() end
end)

---------------------------------------------------------------- 2.0.5 : icônes du F4 régénérées une fois
-- GMod garde les icônes des modèles en cache sur le disque du joueur (materials/spawnicons/…). Si le F4 a été ouvert
-- avant que le pack Workshop ne soit téléchargé, l'icône « ERROR » est restée en cache même une fois le modèle reçu.
-- On reconstruit une seule fois par version les icônes de la caisse et de la station (si le modèle est présent).
local VERSION_ICONES = "2.0.5"
timer.Simple(8, function()
    if cookie.GetString("lp_bar_icones", "") == VERSION_ICONES then return end
    local modeles = { cfg.Comptoir and cfg.Comptoir.Modele, cfg.StationObjet and cfg.StationObjet.Modele }
    local fait = false
    for _, m in ipairs(modeles) do
        if isstring(m) and util.IsValidModel(m) then
            local ic = vgui.Create("SpawnIcon")
            ic:SetSize(64, 64)
            ic:SetPos(-200, -200)
            ic:SetModel(m)
            ic:RebuildSpawnIcon()
            timer.Simple(5, function() if IsValid(ic) then ic:Remove() end end)
            fait = true
        end
    end
    if fait then cookie.Set("lp_bar_icones", VERSION_ICONES) end
end)

