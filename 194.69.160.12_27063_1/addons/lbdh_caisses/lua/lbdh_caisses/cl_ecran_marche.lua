-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_ecran_marche.lua
--[[
    LBDH - Intendance : ecran « Marche » (annonces des joueurs, mes annonces,
    historique) en lignes, colonne « Mon activite » a gauche. Achat et retrait
    passent par le serveur (sv_marche.lua) ; l'etat du marche vit dans
    LBDH_Caisses.Marche (cl_caisses.lua). Direction E.
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P
local S, M, Police, Titre, Maj = ST.S, ST.M, ST.Police, ST.Titre, ST.Maj
local Nombre = LBDH_Caisses.Nombre
local ETAT = LBDH_Caisses.Etat

local TRIS = { { "recent", "Récentes" }, { "prix", "Moins chères" }, { "prix_desc", "Plus chères" } }

local function Moi()
    local ply = LocalPlayer()
    return IsValid(ply) and ply.SteamID64 and ply:SteamID64() or ""
end

local function Acheter(a)
    local p = LBDH_Caisses.Dialogue(M(660), M(360))
    if not IsValid(p) then return end
    local col = ST.CouleurRarete(a.o.rarete)
    p.Contenu = function(s, w, h)
        local x = M(34)
        local y = LBDH_Caisses.TitreDialogue("Acheter cette pièce ?", x, M(30))
        local ox, oy = s:LocalToScreen(0, 0)
        local ah = M(120)
        ST.Cadre(x, y, w - x * 2, ah, P.noir, P.i10)
        ST.Rect(x, y + ah - M(3), w - x * 2, M(3), col)
        ST.Lueur(x + M(120), y + ah / 2, M(320), ah * 1.6, P.texte, 30, { ox + x, oy + y, ox + w - x, oy + y + ah })
        LBDH_Caisses.DessinerVisuel(a.o, ox + x + M(14), oy + y + M(10), M(210), ah - M(24), { ox, oy, ox + w, oy + h }, 1, x + M(14), y + M(10))
        local tx = x + M(244)
        local arme, nom = LBDH_Caisses.ArmeEtNom(a.o)
        ST.Etiquette(ST.Rarete(a.o.rarete).nom, Police(11, 600), tx, y + M(20), col, M(2.6))
        ST.Texte(ST.Tronquer(arme and (arme .. " · " .. nom) or nom, Titre(22, 500), w - tx - x - M(14)), Titre(22, 500), tx, y + M(38), P.texte)
        ST.Texte("Vendu par", Police(15, 400), tx, y + M(70), P.dim)
        ST.Texte(ST.Tronquer(a.nom ~= "" and a.nom or "?", Titre(18, 600), w - tx - x - M(14)), Titre(18, 600), tx, y + M(90), P.texte)
        local by = h - M(30) - M(25)
        ST.Sur("Prix", x, by - M(24), P.dim)
        ST.Texte(Nombre(a.prix) .. " pts", Titre(30, 600), x, by - M(8), P.accent)
    end
    LBDH_Caisses.BoutonsDialogue(p, "Acheter · " .. Nombre(a.prix) .. " pts", "plein", function()
        net.Start("lbdh_caisses_acheter")
        net.WriteUInt(a.id, 32)
        net.SendToServer()
        LBDH_Caisses.FermerDialogue()
    end)
end

LBDH_Caisses.DialogueAchat = Acheter

local function Retirer(a)
    net.Start("lbdh_caisses_retirer_annonce")
    net.WriteUInt(a.id, 32)
    net.SendToServer()
end

-- Ce qui empeche d'acheter (nil : rien).
local function Empechement(a)
    if a.sid == Moi() then return "Ton annonce" end
    if LBDH_Caisses.JePossede(a.objet) then return "Déjà possédée" end
    local manque = a.prix - (LBDH_Caisses.Moi.points or 0)
    if manque > 0 then return "Il te manque " .. Nombre(manque) .. " pts" end
    return nil
end

local ETATS = { en_vente = "En vente", vendue = "Vendue", retiree = "Retirée", fermee = "Fermée" }

LBDH_Caisses.Ecrans.marche = function(corps, fr)
    ETAT.onglet = ETAT.onglet or "annonces"
    ETAT.triMarche = ETAT.triMarche or "recent"
    local MA = LBDH_Caisses.Marche
    local Rafraichir = LBDH_Caisses.Rafraichir
    local moi = Moi()

    -- mon activite (colonne)
    local enVente, vendu, nbVendu, achete, nbAchete = 0, 0, 0, 0, 0
    for _, a in ipairs(MA.miennes) do if a.etat == "en_vente" then enVente = enVente + 1 end end
    for _, a in ipairs(MA.historique) do
        if a.etat == "vendue" then
            if a.sid == moi then vendu = vendu + a.prix - math.floor(a.prix * C.Marche.Commission) nbVendu = nbVendu + 1
            else achete = achete + a.prix nbAchete = nbAchete + 1 end
        end
    end
    local col, zone = LBDH_Caisses.DeuxZones(corps)
    LBDH_Caisses.CarteValeur(col, "Vendu sur le marché", Nombre(vendu) .. " pts", nbVendu .. " vente" .. (nbVendu > 1 and "s" or "") .. " · commission déduite", "accent")
    LBDH_Caisses.CarteValeur(col, "Annonces en cours", enVente .. " / " .. C.Marche.MaxAnnonces, "au plus " .. C.Marche.MaxAnnonces .. " à la fois", nil, enVente / math.max(C.Marche.MaxAnnonces, 1))
    LBDH_Caisses.CarteValeur(col, "Acheté sur le marché", Nombre(achete) .. " pts", nbAchete .. " achat" .. (nbAchete > 1 and "s" or ""))
    local vendreUne = LBDH_Caisses.BoutonTexte(col, "Vendre une pièce", "plein", 15, function() LBDH_Caisses.Aller("inventaire") end)
    vendreUne:Dock(BOTTOM)
    vendreUne:SetTall(M(48))
    LBDH_Caisses.Aide(col, "La pièce mise en vente quitte ton paquetage jusqu'à la vente ou au retrait. À la vente, " .. math.Round(C.Marche.Commission * 100) .. " % du prix sont détruits, le reste t'est crédité.", BOTTOM)

    -- droite : titre, outils, onglets, lignes
    local tete = LBDH_Caisses.Tete(zone, "Marché", #MA.annonces .. " annonce" .. (#MA.annonces > 1 and "s" or "") .. " · paiement en points")
    tete:Ajouter(LBDH_Caisses.Recherche(nil, M(250), "Chercher une arme, un skin…", function() Rafraichir() end))
    tete:Ajouter(LBDH_Caisses.Puces(nil, TRIS, function() return ETAT.triMarche end, function(v) ETAT.triMarche = v Rafraichir() end))

    local onglets = LBDH_Caisses.Puces(zone, {
        { "annonces", "Annonces · " .. #MA.annonces }, { "miennes", "Mes annonces · " .. enVente }, { "historique", "Historique · " .. #MA.historique },
    }, function() return ETAT.onglet end, function(v) ETAT.onglet = v Rafraichir() end)
    onglets:Dock(TOP)
    onglets:DockMargin(0, 0, 0, M(18))

    local source = MA[ETAT.onglet] or MA.annonces
    local liste = {}
    for _, a in ipairs(source) do
        if a.o and LBDH_Caisses.Correspond(a.o, ETAT.recherche) then liste[#liste + 1] = a end
    end
    if ETAT.onglet == "annonces" then
        table.sort(liste, function(x, y)
            if ETAT.triMarche == "prix" then if x.prix ~= y.prix then return x.prix < y.prix end
            elseif ETAT.triMarche == "prix_desc" then if x.prix ~= y.prix then return x.prix > y.prix end
            else if x.t ~= y.t then return x.t > y.t end end
            return x.id > y.id
        end)
    end

    local mode = ETAT.onglet
    local colonnes = {
        { nom = "", w = 150 }, { nom = "Pièce" },
        { nom = mode == "annonces" and "Vendeur" or (mode == "miennes" and "État" or "Avec"), w = 250 },
        { nom = "Rareté", w = 130 }, { nom = "Prix", w = 140 }, { nom = "", w = 170, droite = true },
    }
    local tab = LBDH_Caisses.Tableau(zone, colonnes, 84)
    if #liste == 0 then
        local msg = ({ annonces = "Aucune annonce pour l'instant : sois le premier à vendre une pièce.",
            miennes = "Tu n'as aucune annonce. Depuis le paquetage, « Marché » sur une pièce.",
            historique = "Aucune vente ni aucun achat pour l'instant." })[mode] or ""
        if #source > 0 then msg = "Aucune annonce ne correspond à cette recherche." end
        tab.Vide(msg)
        return
    end

    for _, a in ipairs(liste) do
        local o = a.o
        local rc = ST.CouleurRarete(o.rarete)
        local mien = a.sid == moi
        -- (03/10) le vendeur en grand (annonces) ; ailleurs l'etat ou l'autre joueur
        local ligne, quand
        if mode == "historique" then
            if a.etat == "retiree" then ligne = "Retirée · " .. LBDH_Caisses.IlYA(a.t_fin)
            elseif mien then ligne = "Vendue à " .. (a.acheteur ~= "" and a.acheteur or "?") .. " · " .. LBDH_Caisses.IlYA(a.t_fin)
            else ligne = "Achetée à " .. a.nom .. " · " .. LBDH_Caisses.IlYA(a.t_fin) end
        elseif mode == "miennes" then
            ligne = (ETATS[a.etat] or a.etat) .. (a.etat == "vendue" and a.acheteur ~= "" and (" à " .. a.acheteur) or "") .. " · " .. LBDH_Caisses.IlYA(a.etat == "en_vente" and a.t or a.t_fin)
        else
            ligne, quand = (a.nom ~= "" and a.nom or "?"), "en vente " .. LBDH_Caisses.IlYA(a.t)
        end
        local arme, nom = LBDH_Caisses.ArmeEtNom(o)
        local r = tab.Ligne(rc, function(s, w, h, cols)
            local ox, oy = s:LocalToScreen(0, 0)
            LBDH_Caisses.DessinerVisuel(o, ox + cols[1].x, oy + M(8), cols[1].w, h - M(16), LBDH_Caisses.Clip(tab.defil), 1, cols[1].x, M(8))
            local c2 = cols[2]
            ST.Texte(ST.Tronquer(arme or nom, Titre(19, 500), c2.w), Titre(19, 500), c2.x, h / 2 - M(12), P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte(ST.Tronquer(arme and nom or "Extra", Police(15, 400), c2.w), Police(15, 400), c2.x, h / 2 + M(14), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if quand then
                ST.Texte(ST.Tronquer(ligne, Titre(18, 600), cols[3].w), Titre(18, 600), cols[3].x, h / 2 - M(11), mien and P.accent or P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                ST.Texte(ST.Tronquer(quand, Police(13, 400), cols[3].w), Police(13, 400), cols[3].x, h / 2 + M(13), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            else
                ST.Texte(ST.Tronquer(ligne, Police(15, 400), cols[3].w), Police(15, 400), cols[3].x, h / 2, P.texte2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            ST.Etiquette(ST.Rarete(o.rarete).nom, Police(11, 600), cols[4].x, h / 2, rc, M(2.4), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local fp = Titre(21, 600)
            local tp = Nombre(a.prix)
            ST.Texte(tp, fp, cols[5].x, h / 2, P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Etiquette("pts", Titre(12, 500), cols[5].x + ST.Largeur(tp, fp) + M(6), h / 2 + M(4), P.dim, M(1.2), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if mode == "annonces" then
                local emp = Empechement(a)
                if emp then ST.Texte(emp, Police(14, 400), cols[6].x + cols[6].w, h / 2, P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
            elseif mode == "miennes" and a.etat ~= "en_vente" then
                ST.Texte(ETATS[a.etat] or a.etat, Police(14, 400), cols[6].x + cols[6].w, h / 2, P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end)
        if mode == "annonces" then
            local b = LBDH_Caisses.BoutonTexte(r, "Acheter", "contour", 14, function() Acheter(a) end)
            b:SetSize(M(140), M(42))
            r.PerformLayout = function(s, w, h) b:SetPos(w - M(20) - b:GetWide(), h / 2 - M(21)) end
            r.Think = function() b:SetVisible(Empechement(a) == nil) end
        elseif mode == "miennes" and a.etat == "en_vente" then
            local b = LBDH_Caisses.BoutonTexte(r, "Retirer", "gris", 14, function() Retirer(a) end)
            b:SetSize(M(140), M(42))
            r.PerformLayout = function(s, w, h) b:SetPos(w - M(20) - b:GetWide(), h / 2 - M(21)) end
        end
    end
end

