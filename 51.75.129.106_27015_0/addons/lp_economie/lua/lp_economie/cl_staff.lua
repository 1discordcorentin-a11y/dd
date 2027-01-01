-- oink.industries
-- lua source: addons/lp_economie/lua/lp_economie/cl_staff.lua
--[[-------------------------------------------------------------------------
    lp_economie : vue staff (client)
    Page « Économie » du panneau staff (lp_moderation) — ou lp_banque_staff :
    joueurs connectés avec leur argent en poche et en banque, recherche, tri ;
    clic : dernières opérations. Lecture seule. Le serveur vérifie la permission.
    La fiche d'un joueur (page Joueurs du panneau) affiche aussi poche et banque.
---------------------------------------------------------------------------]]
local B = LPBanque.UI
local C = B.C
local cfg = LPBanque.Config
local donnees = {}
local fenetre
local cible   -- vue ouverte (fenêtre ou page du panneau) qui reçoit les mises à jour


local prochainHistorique = 0
local function demander(typ, persoId)
    if typ == 2 then
        -- Le serveur espace les consultations de 0,5 s. Garder le dernier clic.
        timer.Remove("LPBanque.StaffHistorique")
        if not persoId or persoId == 0 then return end
        local attente = prochainHistorique - CurTime()
        if attente > 0 then
            timer.Create("LPBanque.StaffHistorique", attente, 1, function()
                if IsValid(cible) and cible.PersoHistorique == persoId then demander(2, persoId) end
            end)
            return
        end
        prochainHistorique = CurTime() + 0.55
    end
    net.Start("LPBanque.Staff")
        net.WriteUInt(typ, 2)
        if persoId then net.WriteUInt(persoId, 32) end
    net.SendToServer()
end

net.Receive("LPBanque.StaffDonnees", function()
    local typ = net.ReadString()
    local n = net.ReadUInt(16)
    local json = util.Decompress(net.ReadData(n) or "")
    local t = json and util.JSONToTable(json)
    if not t then return end
    if typ == "operations" and (not IsValid(cible) or cible.PersoHistorique ~= t.perso) then return end
    donnees[typ] = t
    if IsValid(cible) and cible.Maj then cible:Maj(typ) end
end)

-- même règle que le serveur (sv_staff.lua) : superadmin, accès au panneau staff, ou permission lp_banque_voir
local function peutVoir()
    local moi = LocalPlayer()
    if not IsValid(moi) then return false end
    if moi:IsSuperAdmin() then return true end
    if LPMod and LPMod.Peut and LPMod.Acces and LPMod.Peut(moi, LPMod.Acces.economie or LPMod.Acces.panel) then return true end
    if ULib and ULib.ucl and ULib.ucl.query then return ULib.ucl.query(moi, cfg.AccesVoir) == true end
    return false
end

-- construit la vue dans « f » (W × Ht) ; avecTitre : en-tête (fenêtre seule)
local function construire(f, W, Ht, avecTitre)
    local H, S, P, LH = LPHud, B.S, B.P, B.LH
    donnees.liste, donnees.operations, donnees.bilan = nil, nil, nil
    demander(1)
    local tri, filtre, choisi = "total", "", nil
    local pad = S(24)
    local utile = W - pad * 2
    local dW = math.min(S(380), math.floor(utile * 0.42))
    local haut = avecTitre and S(84) or S(80)

    f.Paint = function(_, w, h)
        if avecTitre then
            H.BoiteBord(0, 0, w, h, S(22), C.Fond, C.Bord)
            H.Texte("Économie du serveur", P.Titre, pad, pad, C.Texte)
            H.Texte("Joueurs connectés · Lecture seule · Consultations journalisées", P.Petit, pad, pad + LH.Titre + S(2), C.Gris)
        else
            H.Texte("Joueurs connectés · Lecture seule · Consultations journalisées", P.Petit, pad, S(26), C.Gris)
        end
        local d = donnees.liste
        if d then
            local x = w - pad
            for _, t in ipairs({ { "BANQUE", d.banque }, { "POCHE", d.poche }, { "JOUEURS", #d.joueurs, true } }) do
                local v = t[3] and tostring(t[2]) or B.Argent(t[2])
                local tw = math.max(H.Largeur(v, P.Moyen), H.Largeur(t[1], P.Label)) + S(28)
                x = x - tw
                local ty = avecTitre and (pad - S(4)) or S(12)
                H.Boite(x, ty, tw, S(48), S(12), C.Carte)
                H.Texte(t[1], P.Label, x + S(14), ty + S(6), C.Doux)
                H.Texte(v, P.Moyen, x + S(14), ty + S(6) + LH.Label + S(2), C.Texte)
                x = x - S(8)
            end
        end
    end

    -- recherche + tri
    local rech = B.Champ(f, "Rechercher un joueur…")
    rech:SetPos(pad, haut)
    local listeW = utile - dW - S(16)
    local largeurTri = 0
    local tris = { { "total", "Total" }, { "banque", "Banque" }, { "poche", "Poche" }, { "nom", "Nom" } }
    for _, t in ipairs(tris) do
        t.largeur = math.ceil(H.Largeur(t[2], P.Gras)) + S(28)
        largeurTri = largeurTri + t.largeur + S(6)
    end
    -- Réserver la place des deux actions avant de dimensionner la recherche.
    local majW = math.max(S(104), math.ceil(H.Largeur("Actualiser", P.Bouton)) + S(28))
    local bilanMin = math.ceil(H.Largeur("Bilan du serveur", P.Bouton)) + S(32)
    local fixe = largeurTri + S(12) + S(6) + majW
    local deuxLignes = utile - S(16) - bilanMin - fixe < S(175)
    local bilanW = deuxLignes and dW or math.Clamp(utile - S(16) - fixe - S(200), bilanMin, dW)
    local barreW = utile - S(16) - bilanW
    local rechercheW = deuxLignes and barreW or barreW - fixe
    local triY = haut + (deuxLignes and S(44) or 0)
    rech:SetSize(rechercheW, S(36))
    rech.OnChange = function(self) filtre = string.lower(self:GetText() or "") f:Remplir() end

    local tx = deuxLignes and pad or pad + rechercheW + S(12)
    for _, t in ipairs(tris) do
        local o = vgui.Create("DButton", f)
        o:SetText("")
        o:SetPos(tx, triY)
        o:SetSize(t.largeur, S(36))
        tx = tx + o:GetWide() + S(6)
        o.v = 0
        o.Paint = function(self, w, h)
            self.v = B.Approche(self.v, tri == t[1] and 1 or (self:IsHovered() and 0.25 or 0), 14)
            H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, C.Blanc, self.v * 0.92))
            H.Texte(t[2], P.Gras, w / 2, (h - LH.Gras) / 2, H.Melange(C.Gris, { 17, 17, 17 }, self.v), 255, 1)
        end
        o.DoClick = function() tri = t[1] f:Remplir() end
    end
    local maj = B.Bouton(f, "Actualiser", "neutre", function() demander(1) if choisi then demander(2, choisi.perso) end end)
    maj:SetSize(majW, S(36))
    maj:SetPos(pad + (deuxLignes and utile or barreW) - majW, triY)

    local liste = vgui.Create("DScrollPanel", f)
    liste:SetPos(pad, triY + S(50))
    liste:SetSize(listeW, Ht - (triY + S(50)) - pad)
    local barre = liste:GetVBar()
    barre:SetWide(S(6))
    barre.Paint = function() end
    barre.btnUp.Paint, barre.btnDown.Paint = function() end, function() end
    barre.btnGrip.Paint = H.Poignee

    local historique
    local retour = B.Bouton(f, "Bilan du serveur", "neutre", function()
        choisi = nil
        f.PersoHistorique = nil
        historique:SetVisible(false)
        demander(1)
    end)
    retour:SetPos(W - pad - bilanW, haut)
    retour:SetSize(bilanW, S(36))
    local detail = vgui.Create("DPanel", f)
    detail:SetPos(W - pad - dW, triY + S(50))
    detail:SetSize(dW, Ht - triY - pad - S(50))
    local soldesY = S(16) + LH.Moyen + LH.Petit * 2 + S(18)
    local titreY = soldesY + LH.Label + LH.Moyen + S(18)
    local debut = titreY + LH.Label + S(8)
    historique = vgui.Create("DScrollPanel", detail)
    historique:SetPos(S(18), debut)
    historique:SetSize(dW - S(30), math.max(1, detail:GetTall() - debut - S(14)))
    historique:SetVisible(false)
    local asc = historique:GetVBar()
    asc:SetWide(S(6))
    asc.Paint, asc.btnUp.Paint, asc.btnDown.Paint = function() end, function() end, function() end
    asc.btnGrip.Paint = H.Poignee

    local function remplirHistorique(d)
        if not choisi or d.perso ~= choisi.perso then return end
        historique:Clear()
        asc:SetScroll(0)
        historique:SetVisible(#d.ops > 0)
        for _, o in ipairs(d.ops) do
            local montant = (o.m >= 0 and "+" or "") .. B.Argent(o.m)
            local couleur = o.m >= 0 and C.VertC or C.RougeC
            local motif = o.motif ~= "" and o.motif or "Opération"
            local reserve = H.Largeur(montant, P.Gras) + S(12)
            local ligne = historique:Add("DPanel")
            ligne:Dock(TOP)
            ligne:SetTall(LH.Gras + S(10))
            ligne:SetMouseInputEnabled(false)
            ligne.Paint = function(_, w)
                local droite = w - S(6)
                H.Texte(H.Couper(motif, P.Gras, math.max(0, droite - reserve)), P.Gras, 0, S(3), C.Texte)
                H.Texte(montant, P.Gras, droite, S(3), couleur, 255, 2)
            end
        end
        historique:InvalidateLayout(true)
    end
    detail.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
        if not choisi then
            local b = donnees.bilan
            local x = S(18)
            H.Texte("Tous les personnages · Hors ligne inclus", P.Gras, x, x, C.Texte)
            if not b or b.erreur then
                H.Texte(b and "Bilan indisponible · Réessaie plus tard" or "Calcul du bilan…", P.Texte, x, S(52), C.Gris)
                return
            end
            local complet = b.orgs ~= nil and b.mairie ~= nil
            H.Texte(complet and "TOTAL DU SERVEUR" or "TOTAL PARTIEL", P.Label, x, S(56), C.Doux)
            local montant = B.Argent(b.total)
            local police = H.Largeur(montant, P.Grand) <= w - x * 2 and P.Grand or P.Titre
            H.Texte(montant, police, x, S(74), C.Ambre)
            H.Texte(b.personnages .. " personnages · " .. b.heure, P.Petit, x, S(120), C.Gris)
            local y = S(158)
            local function ligne(nom, valeur)
                H.Texte(nom, P.Texte, x, y, C.Doux)
                H.Texte(valeur and B.Argent(valeur) or "Indisponible", P.Gras, w - x, y, C.Texte, 255, 2)
                y = y + S(34)
            end
            ligne("En poche", b.poche)
            ligne("Comptes personnels", b.banque)
            ligne("Comptes de groupe", b.groupes)
            ligne("Organisations", b.orgs)
            ligne("Trésor municipal", b.mairie)
            H.Texte("Bilan conservé 60 s · Hors biens et véhicules", P.Petit, x, y + S(10), C.Gris)
            return
        end
        H.Texte(H.Couper(choisi.nom, P.Moyen, w - S(36)), P.Moyen, S(18), S(16), C.Texte)
        H.Texte(choisi.steam .. " · " .. choisi.metier, P.Petit, S(18), S(16) + LH.Moyen + S(2), C.Gris)
        H.Texte(choisi.numero ~= "" and choisi.numero or "Pas de compte chargé", P.Petit, S(18), S(16) + LH.Moyen + LH.Petit + S(6), C.Doux)
        local y = soldesY
        H.Texte("POCHE", P.Label, S(18), y, C.Doux)
        H.Texte("BANQUE", P.Label, w / 2, y, C.Doux)
        H.Texte(B.Argent(choisi.poche), P.Moyen, S(18), y + LH.Label + S(2), C.Texte)
        H.Texte(choisi.banque >= 0 and B.Argent(choisi.banque) or "—", P.Moyen, w / 2, y + LH.Label + S(2), C.Texte)
        H.Texte("DERNIÈRES OPÉRATIONS", P.Label, S(18), titreY, C.Doux)
        local ops = donnees.operations
        if not ops or ops.perso ~= choisi.perso then
            H.Texte(choisi.perso == 0 and "Aucun personnage chargé." or "Chargement…", P.Petit, S(18), debut, C.Gris)
            return
        end
        if #ops.ops == 0 then H.Texte("Aucune opération.", P.Petit, S(18), debut, C.Gris) end
    end

    function f:Remplir()
        liste:Clear()
        local d = donnees.liste
        if not d then return end
        local l = {}
        for _, j in ipairs(d.joueurs) do
            if filtre == "" or string.find(string.lower(j.nom .. " " .. j.steam .. " " .. j.metier), filtre, 1, true) then l[#l + 1] = j end
        end
        table.sort(l, function(a, b)
            if tri == "nom" then return a.nom < b.nom end
            local va = tri == "poche" and a.poche or (tri == "banque" and a.banque or a.poche + math.max(0, a.banque))
            local vb = tri == "poche" and b.poche or (tri == "banque" and b.banque or b.poche + math.max(0, b.banque))
            return va > vb
        end)
        for _, j in ipairs(l) do
            local r = liste:Add("DButton")
            r:SetText("")
            r:Dock(TOP) r:SetTall(S(52)) r:DockMargin(0, 0, S(8), S(4))
            r.v = 0
            r.Paint = function(self, w, h)
                self.v = B.Approche(self.v, (choisi and choisi.sid == j.sid) and 1 or (self:IsHovered() and 0.4 or 0), 14)
                H.Boite(0, 0, w, h, S(12), H.Melange(C.Carte, C.Actif, self.v))
                H.Texte(H.Couper(j.nom, P.Gras, w * 0.3), P.Gras, S(16), S(9), C.Texte)
                H.Texte(H.Couper(j.steam .. " · " .. j.metier, P.Petit, w * 0.3), P.Petit, S(16), S(9) + LH.Gras + S(2), C.Doux)
                local function col(titre, v, x, c)
                    H.Texte(titre, P.Label, x, S(9), C.Doux, 255, 2)
                    H.Texte(v, P.Gras, x, S(9) + LH.Label + S(3), c or C.Texte, 255, 2)
                end
                col("POCHE", B.Argent(j.poche), w * 0.58)
                col("BANQUE", j.banque >= 0 and B.Argent(j.banque) or "—", w * 0.78)
                col("TOTAL", B.Argent(j.poche + math.max(0, j.banque)), w - S(16), C.Ambre)
            end
            if not avecTitre then LPMod.Panneau.LierLigneJoueur(r, j.sid, j.nom) end
            r.DoClick = function()
                choisi = j
                f.PersoHistorique = j.perso
                historique:SetVisible(false)
                donnees.operations = nil
                demander(2, j.perso)
                surface.PlaySound("ui/buttonclick.wav")
            end
        end
    end

    function f:Maj(typ)
        if typ == "operations" then
            remplirHistorique(donnees.operations)
        elseif typ == "liste" then
            if choisi then
                for _, j in ipairs(donnees.liste.joueurs) do
                    if j.sid == choisi.sid and j.perso == choisi.perso then choisi = j end
                end
            end
            f:Remplir()
        end
    end
end

local function ouvrirFenetre()
    if not B.Pret() then return end
    if IsValid(fenetre) then fenetre:Fermer() end
    local voile, f = B.Ouvrir(B.S(1100), B.S(680), { fermer = function() fenetre = nil cible = nil end })
    fenetre = voile
    construire(f, f:GetWide(), f:GetTall(), true)
    cible = f
end
concommand.Add("lp_banque_staff", function() if peutVoir() then ouvrirFenetre() end end)

-- page « Économie » du panneau staff (lp_moderation), enregistrée une fois le panneau chargé
local function enregistrerPage()
    local M = LPMod and LPMod.Panneau
    if not M then return end
    M.PagesExtra = M.PagesExtra or {}
    local def = {
        id = "economie", titre = "Économie", icone = "wallet",
        acces = (LPMod.Acces and (LPMod.Acces.economie or LPMod.Acces.panel)) or cfg.AccesVoir,   -- 2.2.0 : lp_mod_economie (resp. modo et +)
        construire = function(zone)
            if not B.Pret() then return end
            zone.Paint = nil
            local zw, zh = zone:GetSize()
            local p = vgui.Create("EditablePanel", zone)
            p:SetSize(zw, zh)
            construire(p, zw, zh, false)
            cible = p
        end,
    }
    for i, pe in ipairs(M.PagesExtra) do if pe.id == def.id then M.PagesExtra[i] = def return end end
    M.PagesExtra[#M.PagesExtra + 1] = def
end
hook.Add("InitPostEntity", "LPBanque.PageStaff", enregistrerPage)
hook.Add("OnReloaded", "LPBanque.PageStaff", enregistrerPage)
-- Réinscrire la page avant la navigation si le panneau a été chargé tardivement.
hook.Add("LPMod_PreparerPages", "LPBanque.PageStaff", enregistrerPage)
