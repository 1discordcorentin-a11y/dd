-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_ecran_inventaire.lua
--[[
    LBDH - Intendance : ecrans « Paquetage » (mes pieces : vente instantanee, mise en
    vente, selection multiple) et « Collection » (tout le catalogue, les manquantes
    en retrait). Direction E : colonne a gauche (total, raretes, vente), grille de
    six cartes a droite ; au survol d'une carte, la barre Vendre / Marche monte.
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P
local S, M, Police, Titre, Maj = ST.S, ST.M, ST.Police, ST.Titre, ST.Maj
local Nombre, Pct = LBDH_Caisses.Nombre, LBDH_Caisses.Pct
local ETAT = LBDH_Caisses.Etat

local ARMES = { { nil, "Tous" }, { "fusils", "Fusils" }, { "pm", "PM" }, { "pistolets", "Pistolets" }, { "lourdes", "Lourdes" }, { "extras", "Extras" } }
local TRIS = { { "valeur", "Plus rares" }, { "valeur_asc", "Moins rares" }, { "nom", "Par arme" } }
local POSSESSION = { { nil, "Tout" }, { "possedes", "Possédées" }, { "manquantes", "Manquantes" } }

-- Filtre de rarete d'une colonne, avec le nombre de pieces de `liste` par rarete.
local function Raretes(liste, compter)
    local nb = {}
    for _, o in ipairs(liste) do nb[o.rarete] = (nb[o.rarete] or 0) + 1 end
    local out = { { nil, "Toutes", nil, compter and compter(nil) or #liste } }
    for _, r in ipairs(C.Raretes) do
        out[#out + 1] = { r.id, r.nom, ST.CouleurRarete(r.id), compter and compter(r.id) or (nb[r.id] or 0) }
    end
    return out
end

local function GardeFiltres(o)
    if ETAT.arme == "extras" then
        if o.type == "skin" then return false end
    elseif ETAT.arme and o.filtre ~= ETAT.arme then
        return false
    end
    if ETAT.rarete and o.rarete ~= ETAT.rarete then return false end
    return LBDH_Caisses.Correspond(o, ETAT.recherche)
end

-- Puce de tri : un clic passe au tri suivant.
local function PuceTri(parent)
    local larg = 0
    for _, t in ipairs(TRIS) do larg = math.max(larg, ST.LargeurChip(t[2])) end
    local b = LBDH_Caisses.Bouton(parent, function(s, w, h)
        local nom = TRIS[1][2]
        for _, t in ipairs(TRIS) do if t[1] == ETAT.tri then nom = t[2] end end
        ST.Chip(s, w, h, nom, true)
    end, function()
        local idx = 1
        for i, t in ipairs(TRIS) do if t[1] == ETAT.tri then idx = i end end
        ETAT.tri = TRIS[idx % #TRIS + 1][1]
        LBDH_Caisses.Rafraichir()
    end)
    b:SetSize(larg, M(36))
    return b
end

-- Rangee d'en-tete d'une rarete dans une grille (nom, nombre, filet).
function LBDH_Caisses.EnTeteRarete(grille, largeur, rarete, liste)
    local n = 0
    for _, o in ipairs(liste) do if o.rarete == rarete then n = n + 1 end end
    local tete = grille:Add("DPanel")
    tete:SetSize(largeur, M(26))
    tete.Paint = function(_, w, h)
        local col = ST.CouleurRarete(rarete)
        ST.Carre(0, h / 2 - M(5), M(10), col)
        local x = M(22)
        x = x + ST.Etiquette(ST.Rarete(rarete).nom, Titre(14, 500), x, h / 2, col, M(3.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + M(14)
        local t = n .. " pièce" .. (n > 1 and "s" or "")
        ST.Texte(t, Police(14, 400), x, h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + ST.Largeur(t, Police(14, 400)) + M(16)
        ST.Rect(x, h / 2, w - x, 1, P.i10)
    end
    return tete
end

-- Grille de cartes qui defile (six par rangee, une rangee d'en-tete par rarete si
-- groupes) ; construire(o, defil) -> carte. Les cartes arrivent en cascade.
-- Par lots (25/09) : les 834 cartes de la Collection prenaient ~100 ms a creer d'un coup, a chaque
-- onglet, filtre, tri ou recherche. Les rangees visibles d'abord, le reste a raison de LOT_BUDGET
-- secondes par image. Chaque carte est posee a sa place en arrivant (plus de DIconLayout : il
-- replacait TOUTES les cartes a chaque lot, 150 ms au total sur la Collection) ; memes ecarts que lui,
-- un en-tete de rarete prend une rangee entiere.
local LOT_BUDGET = 0.004
local function Grille(parent, liste, groupes, construire)
    local defil = ST.Defilement(parent)
    defil:Dock(FILL)
    local grille = defil:Add("DPanel")
    grille:SetPaintBackground(false)
    local t0 = LBDH_Caisses.DebutCascade()
    timer.Simple(0, function()
        if not IsValid(grille) then return end
        -- tailles definitives de la zone (du menu jusqu'a elle, pas au-dela : la racine VGUI entiere
        -- n'a pas a etre recalculee)
        local chaine, p = {}, defil
        while IsValid(p) do
            table.insert(chaine, 1, p)
            if p == LBDH_Caisses.Menu then break end
            p = p:GetParent()
        end
        for _, x in ipairs(chaine) do x:InvalidateLayout(true) end
        local largeur = defil:GetWide() - defil:GetVBar():GetWide() - M(14)
        local colonnes = math.max(2, math.Round(ST.Design.colonnes or 6))
        local ecart = M(16)
        local cw = math.floor((largeur - ecart * (colonnes - 1)) / colonnes)
        local ch = M(ST.Design.carteHauteur or 262)
        local derniere
        local i, col, y = 0, 0, 0
        -- premier lot : de quoi remplir la hauteur visible (plus une rangee), sans compter le temps
        local visibles = colonnes * (math.ceil(defil:GetTall() / (ch + ecart)) + 1)
        local function Lot(premier)
            local debut = SysTime()
            while i < #liste do
                i = i + 1
                local o = liste[i]
                if groupes and o.rarete ~= derniere then
                    derniere = o.rarete
                    if col > 0 then col, y = 0, y + ch + ecart end
                    local tete = LBDH_Caisses.EnTeteRarete(grille, largeur, o.rarete, liste)
                    tete:SetPos(0, y)
                    y = y + tete:GetTall() + ecart
                end
                local carte = construire(o, defil)
                carte:SetParent(grille)
                carte:SetSize(cw, ch)
                carte:SetPos(col * (cw + ecart), y)
                col = col + 1
                if col >= colonnes then col, y = 0, y + ch + ecart end
                -- arrivee en cascade (les 24 premieres, les suivantes sont hors ecran)
                carte.t0, carte.rang = t0, math.min(i - 1, 24)
                if premier then
                    if i >= visibles then break end
                elseif SysTime() - debut > LOT_BUDGET then
                    break
                end
            end
            grille:SetSize(largeur, col > 0 and (y + ch) or math.max(0, y - ecart))
            defil:InvalidateLayout()
        end
        Lot(true)
        -- la suite, un lot par image. PAS un timer.Simple(0) relance depuis le lot : GMod l'execute
        -- dans la meme passe de timers, tous les lots partaient dans la meme image (mesure du 25/09)
        if i < #liste then
            grille.Think = function(s)
                Lot(false)
                if i >= #liste then s.Think = nil end
            end
        end
    end)
    return defil
end
LBDH_Caisses.Grille = Grille

local function NomComplet(o) return LBDH_Caisses.NomComplet and LBDH_Caisses.NomComplet(o) or o.nom end

--------------------------------------------------------------------------------
--                          CONFIRMATION DE VENTE                              --
--------------------------------------------------------------------------------
-- Vente instantanee : on confirme toujours (irreversible, le verrou ARC9 se referme).
function LBDH_Caisses.ConfirmerVente(ids)
    local objets, total = {}, 0
    for _, id in ipairs(ids) do
        local o = LBDH_Caisses.ObjetParId[id]
        if o and LBDH_Caisses.Vendable(o) then
            objets[#objets + 1] = o
            total = total + LBDH_Caisses.ValeurObjet(o)
        end
    end
    if #objets == 0 then return end
    local n = #objets
    local p = LBDH_Caisses.Dialogue(M(660), M(310))
    if not IsValid(p) then return end
    p.Contenu = function(_, w, h)
        local x = M(34)
        local y = LBDH_Caisses.TitreDialogue(n == 1 and "Vendre cette pièce ?" or ("Vendre " .. n .. " pièces ?"), x, M(30))
        local noms = {}
        for i, o in ipairs(objets) do
            if i > 3 then noms[#noms + 1] = "et " .. (n - 3) .. " autre" .. (n - 3 > 1 and "s" or "") break end
            noms[#noms + 1] = NomComplet(o)
        end
        for ligne in string.gmatch(ST.Couper(table.concat(noms, ", "), Police(17, 500), w - x * 2), "[^\n]+") do
            ST.Texte(ligne, Police(17, 500), x, y, P.texte)
            y = y + M(23)
        end
        y = y + M(8)
        for ligne in string.gmatch(ST.Couper("La pièce est reprise à sa valeur. Le skin n'est plus équipable : c'est définitif.", Police(15, 400), w - x * 2), "[^\n]+") do
            ST.Texte(ligne, Police(15, 400), x, y, P.dim)
            y = y + M(20)
        end
        local by = h - M(30) - M(25)
        ST.Sur("Tu recevras", x, by - M(24), P.dim)
        ST.Texte(Nombre(total) .. " pts", Titre(30, 600), x, by - M(8), P.accent)
    end
    LBDH_Caisses.BoutonsDialogue(p, "Vendre · " .. Nombre(total) .. " pts", "plein", function()
        LBDH_Caisses.VendreIds(ids)
        ETAT.selection = {}
        LBDH_Caisses.FermerDialogue()
        LBDH_Caisses.FermerGain()
    end)
end

--------------------------------------------------------------------------------
--                              MISE EN VENTE                                  --
--------------------------------------------------------------------------------
function LBDH_Caisses.DialogueVente(o)
    if not LBDH_Caisses.Vendable(o) then return end
    local MC = C.Marche
    local valeur = LBDH_Caisses.ValeurObjet(o)
    -- annonces en cours pour la meme piece, pour se situer
    local nb, mini, maxi = 0, nil, nil
    for _, a in ipairs(LBDH_Caisses.Marche.annonces) do
        if a.objet == o.id then
            nb = nb + 1
            mini, maxi = math.min(mini or a.prix, a.prix), math.max(maxi or a.prix, a.prix)
        end
    end
    local p = LBDH_Caisses.Dialogue(M(700), M(600))
    if not IsValid(p) then return end
    -- (03/10) plus de cote : le joueur fixe son prix, le champ part vide
    local prix
    local erreur
    local col = ST.CouleurRarete(o.rarete)
    local champ

    p.Contenu = function(s, w, h)
        local x = M(34)
        local y = LBDH_Caisses.TitreDialogue("Mettre en vente", x, M(30))
        ST.Texte("L'annonce reste visible jusqu'à la vente ou son retrait. " .. MC.MaxAnnonces .. " annonces au plus par joueur.", Police(15, 400), x, y, P.dim)
        -- apercu
        y = y + M(30)
        local ah = M(130)
        ST.Cadre(x, y, w - x * 2, ah, P.noir, P.i10)
        ST.Rect(x, y + ah - M(3), w - x * 2, M(3), col)
        local ox, oy = s:LocalToScreen(0, 0)
        ST.Lueur(x + M(130), y + ah / 2, M(340), ah * 1.6, P.texte, 30, { ox + x, oy + y, ox + w - x, oy + y + ah })
        LBDH_Caisses.DessinerVisuel(o, ox + x + M(14), oy + y + M(10), M(230), ah - M(24), { ox, oy, ox + w, oy + h }, 1, x + M(14), y + M(10))
        local tx = x + M(264)
        local arme, nom = LBDH_Caisses.ArmeEtNom(o)
        ST.Etiquette(ST.Rarete(o.rarete).nom, Police(11, 600), tx, y + M(20), col, M(2.6))
        ST.Texte(ST.Tronquer(arme and (arme .. " · " .. nom) or nom, Titre(22, 500), w - tx - x - M(14)), Titre(22, 500), tx, y + M(38), P.texte)
        ST.Texte(nb == 0 and "Aucune annonce en cours pour cette pièce" or (nb .. " annonce" .. (nb > 1 and "s" or "") .. " en cours, de " .. Nombre(mini) .. " à " .. Nombre(maxi) .. " pts"),
            Police(14, 400), tx, y + M(94), P.dim)
        -- champ (dessine derriere le DTextEntry)
        y = y + ah + M(16)
        local focus = IsValid(champ) and champ:HasFocus()
        ST.Cadre(x, y, w - x * 2, M(64), P.noir, erreur and P.rouge or (focus and P.accent or P.a40))
        ST.Sur("Prix de vente · pts", w - x - M(18), y + M(32), P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        -- lignes
        y = y + M(64) + M(12)
        local commission = math.floor((prix or 0) * MC.Commission)
        local lignes = {
            { "Commission du marché (" .. math.Round(MC.Commission * 100) .. " %), détruite", "− " .. Nombre(commission) .. " pts" },
        }
        -- (plus de reprise a comparer depuis le 25/09, C.VenteInstantanee)
        if C.VenteInstantanee then lignes[2] = { "Vente instantanée, pour comparer", Nombre(valeur) .. " pts" } end
        for _, l in ipairs(lignes) do
            ST.Texte(l[1], Police(15, 400), x, y + M(20), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte(l[2], Police(15, 500), w - x, y + M(20), P.texte, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            y = y + M(40)
            ST.Rect(x, y, w - x * 2, 1, P.i10)
        end
        ST.Sur("Tu recevras à la vente", x, y + M(28), P.texte2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        ST.Texte(prix and (Nombre(math.max(0, prix - commission)) .. " pts") or "—", Titre(30, 600), w - x, y + M(28), P.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        if erreur then ST.Texte(erreur, Police(15, 500), x, h - M(30) - M(25), P.rouge, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end

    champ = vgui.Create("DTextEntry", p)
    champ:SetPos(M(34) + M(18), M(30) + M(44) + M(30) + M(130) + M(16) + M(8))
    champ:SetSize(M(300), M(48))
    champ:SetFont(ST.TitreChamp(34, 600))   -- (dessinee telle quelle : taille Manrope saine)
    champ:SetTextColor(P.texte)
    champ:SetCursorColor(P.accent)
    champ:SetHighlightColor(Color(P.accent.r, P.accent.g, P.accent.b, 40))
    champ:SetPaintBackground(false)
    champ:SetDrawLanguageID(false)
    champ:SetNumeric(true)
    champ:SetValue("")
    champ:SetPlaceholderText("ton prix")
    champ:SetPlaceholderColor(P.dim)
    champ.OnChange = function(ch)
        local v = tonumber(ch:GetValue())
        if not v then erreur = "Entre un nombre de points." prix = 0 return end
        prix = math.floor(v)
        if prix < MC.PrixMin or prix > MC.PrixMax then
            erreur = "Prix entre " .. Nombre(MC.PrixMin) .. " et " .. Nombre(MC.PrixMax) .. " points."
        else
            erreur = nil
        end
    end
    champ:RequestFocus()

    LBDH_Caisses.BoutonsDialogue(p, "Publier l'annonce", "plein", function()
        if erreur or not prix or prix < MC.PrixMin or prix > MC.PrixMax then
            erreur = erreur or ("Prix entre " .. Nombre(MC.PrixMin) .. " et " .. Nombre(MC.PrixMax) .. " points.")
            ST.Son("erreur", 0.5)
            return
        end
        net.Start("lbdh_caisses_annoncer")
        net.WriteString(o.id)
        net.WriteUInt(prix, 32)
        net.SendToServer()
        ETAT.selection = {}
    end, function() return erreur == nil and prix ~= nil end)
end

--------------------------------------------------------------------------------
--                                PAQUETAGE                                    --
--------------------------------------------------------------------------------
-- Moitie de la barre de survol d'une carte (Vendre : laiton ; Marche : ivoire).
local function DemiBarre(parent, texte, plein, clic)
    return LBDH_Caisses.Bouton(parent, function(s, w, h)
        local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
        if plein then ST.Rect(0, 0, w, h, ST.Melange(P.accent, P.accent2, e))
        else ST.Rect(0, 0, w, h, P.panneau) ST.Rect(0, 0, w, h, ST.V(P.texte, 0.16 + 0.12 * e)) end
        ST.Etiquette(texte, Titre(14, 600), w / 2, h / 2, plein and P.accentFg or P.texte, M(2), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end, clic)
end

--------------------------------------------------------------------------------
--                              GAINS A RECLAMER                               --
--------------------------------------------------------------------------------
-- Libelle court d'un lot : « +1 000 $ », « +2 niveaux », « Affichage de médaille ».
local function LibelleGain(o)
    local v = o.valeur or 0
    if o.lot == "medaille" then return "Affichage de médaille" end
    if o.lot == "biere" then return "Bière" end
    if o.lot == "niveaux" then return "+" .. v .. " niveau" .. (v > 1 and "x" or "") end
    if o.lot == "xp" then return "+" .. Nombre(v) .. " XP" end
    return "+" .. Nombre(v) .. " $"
end

-- Ce que valent des gains regroupes : « +13 000 $ · +2 niveaux · 1 affichage de médaille ».
function LBDH_Caisses.ResumeGains(gains)
    local argent, niveaux, xp, med, bieres = 0, 0, 0, 0, 0
    for _, g in ipairs(gains) do
        local o, n = g.o, g.n
        if o.lot == "medaille" then med = med + n
        elseif o.lot == "biere" then bieres = bieres + n
        elseif o.lot == "niveaux" then niveaux = niveaux + (o.valeur or 1) * n
        elseif o.lot == "xp" then xp = xp + (o.valeur or 0) * n
        else argent = argent + (o.valeur or 0) * n end
    end
    local parts = {}
    if argent > 0 then parts[#parts + 1] = "+" .. Nombre(argent) .. " $" end
    if niveaux > 0 then parts[#parts + 1] = "+" .. niveaux .. " niveau" .. (niveaux > 1 and "x" or "") end
    if xp > 0 then parts[#parts + 1] = "+" .. Nombre(xp) .. " XP" end
    if med > 0 then parts[#parts + 1] = med .. " affichage" .. (med > 1 and "s" or "") .. " de médaille" end
    if bieres > 0 then parts[#parts + 1] = bieres .. " bière" .. (bieres > 1 and "s" or "") end
    return table.concat(parts, " · ")
end

-- Un gain (regroupe) : clic = le reclamer.
local function TuileGain(parent, g)
    local texte = LibelleGain(g.o)
    local fois = g.n > 1 and ("× " .. g.n) or ""
    local f, f2 = Police(16, 500), Police(14, 400)
    local t = LBDH_Caisses.Bouton(parent, function(s, w, h)
        local e = ST.Lisser(s, "survolE", s:IsHovered() and 1 or 0, 14)
        local col = ST.CouleurRarete(g.o.rarete)
        ST.Cadre(0, 0, w, h, ST.V(P.texte, 0.04 + 0.06 * e), ST.Melange(P.i16, P.accent, e))
        if ST.V3() then ST.Point(M(19), h / 2, M(10), col) else ST.Carre(M(14), h / 2 - M(5), M(10), col) end
        local x = M(34)
        ST.Texte(texte, f, x, h / 2, P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        -- au survol, le nombre laisse la place a l'action
        local fin = e > 0.5 and "Réclamer" or fois
        ST.Texte(fin, f2, w - M(14), h / 2, e > 0.5 and P.accent or P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end, function() LBDH_Caisses.Reclamer({ g.o.id }) end)
    local fin = math.max(ST.Largeur(fois, f2), ST.Largeur("Réclamer", f2))
    t:SetSize(M(34) + ST.Largeur(texte, f) + M(14) + fin + M(14), M(40))
    return t
end

-- Bandeau en tete du Paquetage, tant qu'il reste des gains a reclamer.
function LBDH_Caisses.BandeauGains(zone)
    local gains = LBDH_Caisses.Moi.gains or {}
    if #gains == 0 then return end
    local total = LBDH_Caisses.NbGains()
    local resume = LBDH_Caisses.ResumeGains(gains)
    local b = vgui.Create("DPanel", zone)
    b:Dock(TOP)
    b:SetTall(M(112))
    b:DockMargin(0, 0, 0, M(22))
    b.t0 = LBDH_Caisses.DebutCascade()
    b.reste = 0
    local tout = LBDH_Caisses.BoutonTexte(b, "Tout réclamer", "plein", 16, function() LBDH_Caisses.Reclamer(nil) end)
    local tuiles = {}
    for i, g in ipairs(gains) do tuiles[i] = TuileGain(b, g) end
    b.Paint = function(s, w, h)
        local e = ST.Ease((CurTime() - s.t0) / 0.45)
        if ST.V3() then
            -- v3 : bandeau opaque a coins ronds, teinte d'or (plus de degrade additif ni de cadre droit)
            ST.BoiteFilet(0, 0, w, h, ST.Melange(P.s1, P.accent, 0.08 * e), ST.Melange(P.ligne, P.accent, 0.55 * e), M(10))
        else
            ST.DegradeH(0, 0, w * 0.7, h, ST.V(P.accent, 0.14 * e))
            ST.Contour(0, 0, w, h, P.a60)
        end
        local x = M(24)
        x = x + ST.Sur("À réclamer · " .. total .. " gain" .. (total > 1 and "s" or ""), x, M(28), P.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) + M(18)
        local dispo = w - x - tout:GetWide() - M(48)
        ST.Texte(ST.Tronquer(resume, Police(16, 500), dispo), Police(16, 500), x, M(28), P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if s.reste > 0 then
            ST.Texte("+ " .. s.reste .. " autre" .. (s.reste > 1 and "s" or ""), Police(14, 400), s.xReste, M(52) + M(20), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    b.PerformLayout = function(s, w, h)
        tout:SetPos(w - M(24) - tout:GetWide(), math.floor((h - tout:GetTall()) / 2))
        local x, limite = M(24), w - M(24) - tout:GetWide() - M(24)
        s.reste = 0
        for i, t in ipairs(tuiles) do
            -- de la place pour « + N autres » si d'autres suivent
            local besoin = t:GetWide() + (i < #tuiles and M(90) or 0)
            if s.reste > 0 or x + besoin > limite then
                t:SetVisible(false)
                s.reste = s.reste + 1
            else
                t:SetVisible(true)
                t:SetPos(x, M(52))
                x = x + t:GetWide() + M(10)
            end
        end
        s.xReste = x + M(4)
    end
    return b
end

LBDH_Caisses.Ecrans.inventaire = function(corps, fr)
    -- vente instantanee coupee le 25/09 (C.VenteInstantanee) : plus de selection ni de bouton de vente, la
    -- carte s'ouvre en grand au clic et la barre de survol ne propose plus que le marche et « Voir »
    local reprise = C.VenteInstantanee == true
    ETAT.selection = reprise and (ETAT.selection or {}) or {}
    ETAT.tri = ETAT.tri or "valeur"
    local mes = LBDH_Caisses.MesObjets()
    local possede = {}
    for _, o in ipairs(mes) do possede[o.id] = true end
    for id in pairs(ETAT.selection) do if not possede[id] then ETAT.selection[id] = nil end end
    local total = LBDH_Caisses.ValeurInventaire()
    local Rafraichir = LBDH_Caisses.Rafraichir

    local function Selection()
        local ids, somme = {}, 0
        for _, o in ipairs(mes) do
            if ETAT.selection[o.id] then
                ids[#ids + 1] = o.id
                somme = somme + LBDH_Caisses.ValeurObjet(o)
            end
        end
        return ids, somme
    end
    local function Vendables()
        local ids = {}
        for _, o in ipairs(mes) do if LBDH_Caisses.Vendable(o) then ids[#ids + 1] = o.id end end
        return ids
    end

    -- colonne de gauche : valeur, raretes, vente
    local col, zone = LBDH_Caisses.DeuxZones(corps)
    -- (03/10) plus de cote : le nombre de pieces
    LBDH_Caisses.CarteValeur(col, "Paquetage", #mes .. " pièce" .. (#mes > 1 and "s" or ""), "gagnées ou achetées", "accent")
    LBDH_Caisses.Section(col, "Rareté")
    LBDH_Caisses.ListeFiltre(col, Raretes(mes), function() return ETAT.rarete end, function(v) ETAT.rarete = v Rafraichir() end)

    local tenir = LimuleLib and LimuleLib.UI and LimuleLib.UI.CreateHoldButton
    if reprise then
    local toutSel = LBDH_Caisses.Bouton(col, function(s, w, h)
        ST.Bouton(s, w, h, next(ETAT.selection) == nil and "Tout sélectionner" or "Tout désélectionner", "gris", 15)
    end, function()
        if next(ETAT.selection) == nil then
            for _, o in ipairs(mes) do if LBDH_Caisses.Vendable(o) and GardeFiltres(o) then ETAT.selection[o.id] = true end end
        else
            ETAT.selection = {}
        end
    end, true)
    toutSel:Dock(BOTTOM)
    toutSel:SetTall(M(48))
    -- Vendre la SELECTION : bouton a maintenir de LimuleLib (choix du 17/09 : plus de fenetre, on
    -- maintient 0,9 s, on relache pour annuler). On garde sa mecanique (Progress, Think, func) et on le
    -- redessine au style E. SANS selection le meme bouton reste « Tout vendre » : un simple clic, et
    -- TOUJOURS la fenetre de confirmation (tout le paquetage, irreversible, des pieces achetees).
    -- Sans LimuleLib : l'ancien bouton, la fenetre dans les deux cas.
    local function ToutVendre()
        local ids = Vendables()
        if #ids > 0 then LBDH_Caisses.ConfirmerVente(ids) end
    end
    local vendre
    if tenir then
        vendre = tenir(col, "", function(s)
            local ids, somme = Selection()
            if #ids == 0 then return end
            -- dans ETAT, pas sur le bouton : la vente fait reconstruire l'ecran, ce bouton-ci disparait
            -- souris encore enfoncee et un bouton neuf prend sa place (vu en jeu le 17/09)
            ETAT.venteTenue = CurTime()
            LBDH_Caisses.VendreIds(ids)
            ETAT.selection = {}
            if LBDH_Caisses.PointsVersSolde then LBDH_Caisses.PointsVersSolde(s, somme) end
        end, 0.9)
        local Penser = vendre.Think
        vendre.Think = function(s)
            -- rien a maintenir sans selection ; aTenu : le relachement d'un appui long n'est pas un clic
            if #Selection() == 0 then s.Progress = 0 s.PressedEffect = false return end
            Penser(s)
            if s.Progress > 0.05 then s.aTenu = true end
        end
        vendre.DoClick = function(s)
            local tenu = s.aTenu or (ETAT.venteTenue and CurTime() - ETAT.venteTenue < 0.6)
            s.aTenu = nil
            -- piege : la vente part souris ENFONCEE et vide la selection ; sans cette garde, le
            -- relachement ouvrirait « Tout vendre » juste apres, quel que soit le bouton qui le recoit
            if tenu or #Selection() > 0 then return end
            ST.Son("clic")
            ToutVendre()
        end
        vendre.Paint = function(s, w, h)
            local ids, somme = Selection()
            if #ids == 0 then
                ST.Bouton(s, w, h, "Tout vendre · " .. Nombre(total) .. " pts", "gris", 15, total > 0)
                return
            end
            ST.Bouton(s, w, h, "Maintenir pour vendre · " .. Nombre(somme) .. " pts", "plein", 15)
            -- la jauge : un voile clair qui avance sur le laiton
            if s.Progress > 0 then ST.Rect(0, 0, w * s.Progress, h, ST.V(P.texte, 0.34)) end
        end
    else
        vendre = LBDH_Caisses.Bouton(col, function(s, w, h)
            local ids, somme = Selection()
            if #ids > 0 then
                ST.Bouton(s, w, h, "Vendre · " .. Nombre(somme) .. " pts", "plein", 15)
            else
                ST.Bouton(s, w, h, "Tout vendre · " .. Nombre(total) .. " pts", "gris", 15, total > 0)
            end
        end, function()
            local ids = Selection()
            if #ids > 0 then LBDH_Caisses.ConfirmerVente(ids) else ToutVendre() end
        end, true)
    end
    vendre:Dock(BOTTOM)
    vendre:SetTall(M(48))
    vendre:DockMargin(0, 0, 0, M(10))
    local compte = vgui.Create("DPanel", col)
    compte:Dock(BOTTOM)
    compte:SetTall(M(30))
    compte.Paint = function(s, w, h)
        local ids = Selection()
        local e = ST.Lisser(s, "e", #ids > 0 and 1 or 0, 12)
        if e < 0.02 then return end
        s.n = #ids > 0 and #ids or (s.n or 0)
        ST.Sur(s.n .. " pièce" .. (s.n > 1 and "s" or "") .. " sélectionnée" .. (s.n > 1 and "s" or ""), 0, M(4), ST.A(P.accent, 255 * e))
    end
    LBDH_Caisses.Aide(col, tenir and "Clic : sélectionner pour vendre (puis maintiens le bouton). « Voir », au survol : la pièce en grand. Pour l'équiper : menu de l'arme (C), onglet Personnalise."
        or "Clic : sélectionner. « Voir », au survol : la pièce en grand. Pour l'équiper : menu de l'arme (C), onglet Personnalise.", BOTTOM)
    else
        LBDH_Caisses.Aide(col, "« Marché », au survol : mettre la pièce en vente pour un autre joueur. Clic ou « Voir » : la pièce en grand. Pour l'équiper : menu de l'arme (C), onglet Personnalise.", BOTTOM)
    end

    -- droite : titre, outils, grille
    local tete = LBDH_Caisses.Tete(zone, "Paquetage")
    tete:Ajouter(LBDH_Caisses.Recherche(nil, M(250), "Chercher une arme, un skin…", function() Rafraichir() end))
    tete:Ajouter(PuceTri(nil))
    tete:Ajouter(LBDH_Caisses.Puces(nil, ARMES, function() return ETAT.arme end, function(v) ETAT.arme = v Rafraichir() end))
    LBDH_Caisses.BandeauGains(zone)

    local liste = {}
    for _, o in ipairs(mes) do if GardeFiltres(o) then liste[#liste + 1] = o end end
    LBDH_Caisses.TrierObjets(liste, ETAT.tri)
    if #liste == 0 then
        LBDH_Caisses.MessageVide(zone, #mes == 0 and "Ton paquetage est vide : ouvre une caisse, ou achète une pièce sur le marché." or "Aucune pièce ne correspond à ces filtres.")
        return
    end

    Grille(zone, liste, false, function(o, defil)
        local carte = LBDH_Caisses.Bouton(nil, nil, nil)
        local vendable = LBDH_Caisses.Vendable(o)
        local b1, b2, b3
        carte.Paint = function(s, w, h)
            local ox, oy = s:LocalToScreen(0, 0)
            local ap = ST.Entree(s, 0.36, 0.03)
            local e = ST.Lisser(s, "survolE", (s:IsHovered() or s:IsChildHovered()) and 1 or 0, 12)
            ST.CarteObjet(o, 0, (1 - ap) * M(14), w, h, ox, oy, {
                sel = reprise and ETAT.selection[o.id] == true, survolE = e, barre = vendable and e or 0, alpha = ap, clip = LBDH_Caisses.Clip(defil),
            })
            -- au survol : un reflet traverse la carte une fois. (L'infobulle du 17/09 a ete retiree a la
            -- demande du proprietaire : la visionneuse, au clic droit, montre la piece et ses details.)
            local survol = s:IsHovered() or s:IsChildHovered()
            if survol and not s.survolDepuis then s.survolDepuis = CurTime() elseif not survol then s.survolDepuis = nil end
            if s.survolDepuis and ST.Design.animations ~= false then ST.Reflet(0, 0, w, h, (CurTime() - s.survolDepuis) / 0.7) end
            if b2 then
                -- la barre monte du bas de la carte : [Vendre,] Marche, Voir (la visionneuse)
                local bh = M(42)
                local y = h - M(3) - bh * e
                local l1 = b1 and math.floor((w - 4) * 0.38) or 0
                local l3 = math.floor((w - 4) * (b1 and 0.24 or 0.36))
                local l2 = w - 4 - l1 - l3 + (b1 and 0 or 1)
                -- (pas { b1, b2, b3 } : sans b1, ipairs s'arreterait sur le trou)
                for _, b in ipairs(b1 and { b1, b2, b3 } or { b2, b3 }) do
                    b:SetVisible(e > 0.03)
                    b:SetAlpha(255 * e)
                end
                local x = 1
                if b1 then b1:SetPos(x, y) b1:SetSize(l1, bh) x = x + l1 + 1 end
                b2:SetPos(x, y) b2:SetSize(l2, bh)
                b3:SetPos(x + l2 + 1, y) b3:SetSize(l3, bh)
            end
        end
        carte.DoClick = function()
            -- une piece qui ne se vend pas, ou plus de vente instantanee : rien a selectionner, le clic l'ouvre en grand
            if not vendable or not reprise then
                if LBDH_Caisses.OuvrirVisionneuse then LBDH_Caisses.OuvrirVisionneuse(o, liste, "paquetage") end
                return
            end
            ST.Son("clic")
            ETAT.selection[o.id] = (not ETAT.selection[o.id]) or nil
        end
        -- la visionneuse : case « Voir » de la barre de survol (choix du 17/09) ; le clic droit l'ouvre aussi
        carte.DoRightClick = function()
            if LBDH_Caisses.OuvrirVisionneuse then LBDH_Caisses.OuvrirVisionneuse(o, liste, "paquetage") end
        end
        if vendable then
            if reprise then
                b1 = DemiBarre(carte, "Vendre", true, function()
                    if not tenir then LBDH_Caisses.ConfirmerVente({ o.id }) return end
                    ETAT.selection = { [o.id] = true }   -- cette piece seule : le bouton a maintenir affiche sa valeur
                end)
            end
            -- sans vente instantanee, le marche prend le laiton (c'est la seule facon de vendre)
            b2 = DemiBarre(carte, "Marché", not reprise, function() LBDH_Caisses.DialogueVente(o) end)
            b3 = DemiBarre(carte, "Voir", false, function()
                if LBDH_Caisses.OuvrirVisionneuse then LBDH_Caisses.OuvrirVisionneuse(o, liste, "paquetage") end
            end)
            if b1 then b1:SetVisible(false) end
            b2:SetVisible(false) b3:SetVisible(false)
        end
        return carte
    end)
end

--------------------------------------------------------------------------------
--                                COLLECTION                                   --
--------------------------------------------------------------------------------
LBDH_Caisses.Ecrans.collection = function(corps, fr)
    ETAT.tri = ETAT.tri or "valeur"
    -- (23/10) un skin retire par la Gestion quitte la Collection, sauf les heroiques ; ceux qui
    -- l'ont le gardent dans le Paquetage
    local tous, mes = {}, {}
    for _, o in ipairs(LBDH_Caisses.Collectionnables()) do
        if not o.retire or o.rarete == "heroique" then
            tous[#tous + 1] = o
            if LBDH_Caisses.JePossede(o.id) then mes[#mes + 1] = o end
        end
    end
    local Rafraichir = LBDH_Caisses.Rafraichir

    local parRarete, euParRarete = {}, {}
    for _, o in ipairs(tous) do parRarete[o.rarete] = (parRarete[o.rarete] or 0) + 1 end
    for _, o in ipairs(mes) do euParRarete[o.rarete] = (euParRarete[o.rarete] or 0) + 1 end

    local col, zone = LBDH_Caisses.DeuxZones(corps)
    local part = #tous > 0 and #mes / #tous or 0
    LBDH_Caisses.CarteValeur(col, "Progression", #mes .. " / " .. #tous, Pct(part) .. " du catalogue", "accent", part)
    LBDH_Caisses.Section(col, "État")
    LBDH_Caisses.ListeFiltre(col, POSSESSION, function() return ETAT.possession end, function(v) ETAT.possession = v Rafraichir() end)
    LBDH_Caisses.Section(col, "Rareté", M(16))
    LBDH_Caisses.ListeFiltre(col, Raretes(tous, function(id)
        if not id then return #mes .. " / " .. #tous end
        return (euParRarete[id] or 0) .. " / " .. (parRarete[id] or 0)
    end), function() return ETAT.rarete end, function(v) ETAT.rarete = v Rafraichir() end)
    LBDH_Caisses.Aide(col, "Clique une pièce pour la voir en grand et la faire tourner. Les manquantes sont en retrait.", BOTTOM)

    local tete = LBDH_Caisses.Tete(zone, "Collection")
    tete:Ajouter(LBDH_Caisses.Recherche(nil, M(250), "Chercher une arme, un skin…", function() Rafraichir() end))
    tete:Ajouter(PuceTri(nil))
    tete:Ajouter(LBDH_Caisses.Puces(nil, ARMES, function() return ETAT.arme end, function(v) ETAT.arme = v Rafraichir() end))

    local liste = {}
    for _, o in ipairs(tous) do
        local eu = LBDH_Caisses.JePossede(o.id)
        if GardeFiltres(o) and (ETAT.possession == nil or (ETAT.possession == "possedes") == eu) then liste[#liste + 1] = o end
    end
    LBDH_Caisses.TrierObjets(liste, ETAT.tri)
    if #liste == 0 then
        LBDH_Caisses.MessageVide(zone, "Aucune pièce ne correspond à ces filtres.")
        return
    end

    Grille(zone, liste, ETAT.tri ~= "nom", function(o, defil)
        -- un clic ouvre la piece en grand (visionneuse) ; pas de description au survol
        local carte = LBDH_Caisses.Bouton(nil, nil, function()
            if LBDH_Caisses.OuvrirVisionneuse then LBDH_Caisses.OuvrirVisionneuse(o, liste, "collection") end
        end)
        local eu = LBDH_Caisses.JePossede(o.id)
        carte.Paint = function(s, w, h)
            local ox, oy = s:LocalToScreen(0, 0)
            local ap = ST.Entree(s, 0.36, 0.03)
            local survol = s:IsHovered()
            -- une manquante se rallume un peu sous la souris : on voit qu'elle s'ouvre aussi
            local e = ST.Lisser(s, "survolE", survol and 1 or 0, 12)
            ST.CarteObjet(o, 0, (1 - ap) * M(14), w, h, ox, oy, { possede = eu, alpha = ap * (eu and 1 or (0.4 + 0.3 * e)),
                survolE = e, clip = LBDH_Caisses.Clip(defil) })
            if survol and not s.survolDepuis then s.survolDepuis = CurTime() elseif not survol then s.survolDepuis = nil end
            if s.survolDepuis and ST.Design.animations ~= false then ST.Reflet(0, 0, w, h, (CurTime() - s.survolDepuis) / 0.7) end
        end
        return carte
    end)
end

