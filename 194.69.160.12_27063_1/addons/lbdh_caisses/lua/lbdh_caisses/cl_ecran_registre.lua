-- oink.industries
-- lua source: addons/lbdh_caisses/lua/lbdh_caisses/cl_ecran_registre.lua
--[[
    LBDH - Intendance : ecran « Registre » : mes dernieres operations (journal du
    serveur, sv_registre.lua) en lignes, et l'etat de service dans la colonne de
    gauche (caisses ouvertes, meilleure piece, depense / recupere, repartition des
    tirages). Direction E.
]]

local C = LBDH_Caisses.Config
local ST = LBDH_Caisses.Style
local P = ST.P
local S, M, Police, Titre, Maj = ST.S, ST.M, ST.Police, ST.Titre, ST.Maj
local Nombre, Pct = LBDH_Caisses.Nombre, LBDH_Caisses.Pct
local ETAT = LBDH_Caisses.Etat

local FILTRES = { { nil, "Tout" }, { "ouverture", "Ouvertures" }, { "vente", "Ventes" }, { "achat", "Achats" }, { "points", "Points" }, { "echange", "Échanges" } }

-- Une ligne du journal -> { t, genre, source, objet (catalogue) ou texte, libelle, delta }.
function LBDH_Caisses.LireLigneRegistre(l)
    local a, d = l.action or "", l.detail or ""
    local out = { t = l.t or 0, action = a, delta = l.delta or 0, source = "Caisses", texte = d, genre = "autre", libelle = a }
    local function Objet(id)
        out.objet = id and LBDH_Caisses.ObjetParId[id] or nil
        if not out.objet then out.texte = id or d end
    end
    if a == "ouverture" then
        local cid, oid = string.match(d, "^(%S+) %-> (%S+)$")
        local c = cid and LBDH_Caisses.CaisseInfo(cid)
        -- une caisse retiree du menu (gamme du 01/10) garde son nom dans le Registre
        out.source = c and c.nom or (C.AnciennesCaisses or {})[cid or ""] or (cid or "Caisse")
        out.genre, out.libelle = "ouverture", "Ouverture"
        Objet(oid)
    elseif a == "vente" then
        out.genre, out.libelle = "vente", "Vendu"
        Objet(string.match(d, "^(%S+)"))
    elseif a == "annonce" then
        out.source, out.genre, out.libelle = "Marché", "vente", "Mise en vente"
        Objet(string.match(d, "^(%S+)"))
    elseif a == "retrait_annonce" then
        out.source, out.genre, out.libelle = "Marché", "vente", "Annonce retirée"
        Objet(string.match(d, "^(%S+)"))
    elseif a == "vente_marche" then
        out.source, out.genre, out.libelle = "Marché", "vente", "Vendu au marché"
        Objet(string.match(d, "^(%S+)"))
    elseif a == "achat" then
        out.source, out.genre, out.libelle = "Marché", "achat", "Acheté"
        Objet(string.match(d, "^(%S+)"))
    elseif a == "points" then
        out.source = string.find(d, "tebex", 1, true) and "Boutique"
            or d == "temps de jeu" and "Temps de jeu" or "Administration"
        out.genre, out.libelle, out.texte = "points", "Points crédités", "Points"
    elseif a == "change" then
        -- « 500 000 $ » : argent du serveur converti en points (onglet Conversion, 22/11)
        out.source, out.genre, out.libelle, out.texte = "Conversion", "points", "Argent converti", d
    elseif a == "retrait_points" then
        out.genre, out.libelle, out.texte = "points", "Points retirés", "Points"
    elseif a == "don_objet" then
        out.libelle = "Don"
        Objet(string.match(d, "^(%S+)"))
    elseif a == "retrait_objet" then
        out.libelle = "Retiré"
        Objet(string.match(d, "^(%S+)"))
    elseif a == "echange_donne" or a == "echange_recu" then
        -- echanges entre joueurs (23/10) : « id (à 7656...) » / « id (de 7656...) »
        out.source, out.genre = "Échange", "echange"
        out.libelle = a == "echange_donne" and "Échangé" or "Reçu en échange"
        Objet(string.match(d, "^(%S+)"))
    elseif a == "caisse_offerte" then
        -- « tresor x2 » : caisses offertes par la Gestion ou la console (02/10)
        local cid, n = string.match(d, "^(%S+) x(%d+)$")
        local c = cid and LBDH_Caisses.CaisseInfo(cid)
        out.source, out.libelle = "Administration", "Caisse offerte"
        out.texte = (tonumber(n) or 1) .. " × " .. (c and c.nom or (C.AnciennesCaisses or {})[cid or ""] or cid or d)
    elseif a == "reclamation" then
        -- « lot:argent1000 x3 » : gain d'une caisse reclame (01/10)
        local id, n = string.match(d, "^(%S+) x(%d+)$")
        n = tonumber(n) or 1
        out.libelle = "Réclamé" .. (n > 1 and (" × " .. n) or "")
        out.objet = id and LBDH_Caisses.ObjetParId[id] or nil
        if not out.objet then out.texte = (id and string.sub(id, 1, 6) == "repli:") and "Lot de repli" or (id or d) end
    end
    -- (03/10) le nom de l'autre joueur : vendeur, acheteur, ou membre de la direction qui a donne
    local qui = l.qui or ""
    if qui ~= "" then
        if a == "achat" then out.source = "Vendu par " .. qui
        elseif a == "vente_marche" then out.source = "Acheté par " .. qui
        else out.source = out.source .. " · " .. qui end
    end
    return out
end

local DernierDemande = 0
local function Demander()
    if CurTime() - DernierDemande < 1 then return end
    DernierDemande = CurTime()
    LBDH_Caisses.DemanderRegistre()
end

LBDH_Caisses.Ecrans.registre = function(corps, fr)
    local R = LBDH_Caisses.Registre
    local Rafraichir = LBDH_Caisses.Rafraichir
    if not R.recu or R.perime then Demander() end

    -- etat de service (colonne)
    local st = R.stats or {}
    local col, zone = LBDH_Caisses.DeuxZones(corps)
    LBDH_Caisses.CarteValeur(col, "Caisses ouvertes", Nombre(st.ouvertures or 0), "depuis le début", "accent")
    local meilleure = st.meilleure and st.meilleure ~= "" and LBDH_Caisses.ObjetParId[st.meilleure]
    if meilleure then
        local caisse = LBDH_Caisses.CaisseInfo(st.meilleureCaisse or "")
        local arme, nom = LBDH_Caisses.ArmeEtNom(meilleure)
        LBDH_Caisses.CarteValeur(col, "Meilleure pièce", arme or nom,
            (arme and (nom .. " · ") or "") .. ST.Rarete(meilleure.rarete).nom)
    else
        LBDH_Caisses.CarteValeur(col, "Meilleure pièce", "—", "aucune ouverture pour l'instant")
    end
    LBDH_Caisses.CarteValeur(col, "Dépensé / récupéré", Nombre(st.depense or 0) .. " / " .. Nombre(st.recupere or 0), "pts en caisses · pts gagnés en vendant")
    local rep = vgui.Create("DPanel", col)
    rep:Dock(TOP)
    rep:SetTall(M(30) + #C.Raretes * M(36))
    rep.t0 = LBDH_Caisses.DebutCascade()
    rep.Paint = function(s, w, h)
        ST.Sur("Répartition des tirages", 0, M(2), P.dim)
        local e = ST.Ease((CurTime() - s.t0) / 0.8)
        local y = M(30)
        local total = 0
        for _, r in ipairs(C.Raretes) do total = total + ((st.repartition or {})[r.id] or 0) end
        for _, r in ipairs(C.Raretes) do
            local n = (st.repartition or {})[r.id] or 0
            local rc = ST.CouleurRarete(r.id)
            ST.Texte(r.nom, Police(15, 400), 0, y, P.texte2)
            ST.Texte(total > 0 and Pct(n / total) or "—", Police(15, 500), w, y, P.texte, TEXT_ALIGN_RIGHT)
            ST.Texte(tostring(n), Police(14, 400), w - M(64), y + M(1), P.dim, TEXT_ALIGN_RIGHT)
            -- une jauge fine par rarete
            ST.Rect(0, y + M(27), w, M(2), P.i10)
            if total > 0 and n > 0 then ST.Rect(0, y + M(27), math.max(M(2), w * n / total * e), M(2), rc) end
            y = y + M(36)
        end
    end

    -- droite : titre, filtres, lignes
    local lignes = {}
    for _, l in ipairs(R.lignes or {}) do lignes[#lignes + 1] = LBDH_Caisses.LireLigneRegistre(l) end
    local tete = LBDH_Caisses.Tete(zone, "Registre", #lignes .. " dernière" .. (#lignes > 1 and "s" or "") .. " opération" .. (#lignes > 1 and "s" or ""))
    tete:Ajouter(LBDH_Caisses.Puces(nil, FILTRES, function() return ETAT.filtreRegistre end, function(v) ETAT.filtreRegistre = v Rafraichir() end))

    local colonnes = {
        { nom = "Date", w = 170 }, { nom = "Source", w = 280 }, { nom = "Pièce" }, { nom = "Rareté", w = 140 },
        { nom = "Points", w = 110, droite = true }, { nom = "Opération", w = 170, droite = true },
    }
    local tab = LBDH_Caisses.Tableau(zone, colonnes, 52)
    if not R.recu then
        tab.Vide("Chargement du registre…")
        return
    end
    local liste = {}
    for _, l in ipairs(lignes) do
        if ETAT.filtreRegistre == nil or l.genre == ETAT.filtreRegistre then liste[#liste + 1] = l end
    end
    if #liste == 0 then
        tab.Vide(#lignes == 0 and "Aucune opération pour l'instant : ouvre une caisse." or "Aucune opération de ce type.")
        return
    end
    for _, l in ipairs(liste) do
        local o = l.objet
        local rc = o and ST.CouleurRarete(o.rarete) or (l.genre == "points" and P.accent or P.dim)
        tab.Ligne(rc, function(s, w, h, cols)
            ST.Texte(LBDH_Caisses.DateCourte(l.t), Police(15, 400), cols[1].x, h / 2, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            ST.Texte(ST.Tronquer(l.source, Police(15, 400), cols[2].w), Police(15, 400), cols[2].x, h / 2, P.texte2, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local nom = o and LBDH_Caisses.NomComplet(o) or l.texte
            ST.Texte(ST.Tronquer(nom, Titre(18, 500), cols[3].w), Titre(18, 500), cols[3].x, h / 2, P.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if o then ST.Etiquette(ST.Rarete(o.rarete).nom, Police(11, 600), cols[4].x, h / 2, rc, M(2.4), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
            local d = l.delta or 0
            local td = d == 0 and "—" or ((d > 0 and "+" or "−") .. Nombre(math.abs(d)))
            ST.Texte(td, Titre(18, 500), cols[5].x + cols[5].w, h / 2, d > 0 and P.accent or (d < 0 and P.texte or P.dim), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            ST.Texte(l.libelle, Police(15, 400), cols[6].x + cols[6].w, h / 2, P.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end)
    end
end

