-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_ecrou.lua
--[[-------------------------------------------------------------------------
    lp_police : fenêtre de l'officier de garde — mise en cellule (client)
    1. choisir un menotté proche  2. cocher les infractions  3. écrouer.
    Le récapitulatif est indicatif : le serveur recalcule tout à la validation.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C = U.C
local S = U.S
local B = LPPolice.Bareme

LPPolice.Recu.ecrou = function(d)
    local P, LH = U.P, U.LH
    local cfgP = LPPolice.Config.Prison
    local suspects = d.suspects or {}
    local choisi = suspects[1]
    local ids = {}

    local voile, f = U.Ouvrir(S(1200), S(720), { garder = function() return LPPolice.EstAgent(LocalPlayer()) end })
    local pad = S(24)
    local W, Ht = f:GetWide(), f:GetTall()
    local gW, dW = S(270), S(270)
    local corpsY = S(96)

    local function calcul()
        local r = B.Calculer(ids)
        local impayes = choisi and B.Conversion(choisi.impayes or 0) or 0
        local paye = math.min(d.plafond or cfgP.PlafondMin, r.cellulePleine + impayes)
        local nonPaye = math.min(d.plafond or cfgP.PlafondMin, r.cellulePleine + impayes + (r.amende > 0 and B.Conversion(r.amende) or 0))
        return r, paye, nonPaye
    end

    f.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(22), C.Fond, C.Bord)
        U.Embleme(pad, pad - S(2), S(44))
        H.Texte("Officier de garde · mise en cellule", P.Titre, pad + S(58), pad, C.Texte)
        H.Texte(LocalPlayer():GetNW2String("LPPol_Grade", "") .. " " .. H.NomVisible(LocalPlayer()) .. " · " .. LocalPlayer():GetNW2String("LPPol_Matricule", ""),
            P.Petit, pad + S(58), pad + LH.Titre + S(2), C.Gris)
        local t = (d.libres or 0) .. " cellule(s) libre(s) sur " .. (d.total or 0)
        local tw = H.Largeur(t, P.Label) + S(16)
        U.Pastille(t, w - pad - tw, pad + S(10), (d.libres or 0) > 0 and C.VertF or C.AmbreF, (d.libres or 0) > 0 and C.VertC or C.Ambre)
    end

    ------------------------------------------------------------ gauche : menottés
    local gauche = vgui.Create("EditablePanel", f)
    gauche:SetPos(pad, corpsY)
    gauche:SetSize(gW, Ht - corpsY - pad)
    gauche.Paint = function(_, w, h)
        H.Texte("MENOTTÉS À PROXIMITÉ", P.Label, 0, 0, C.Doux)
        if not choisi then return end
        -- fiche courte du suspect choisi
        local y = h - S(150)
        H.BoiteBord(0, y, w, S(150), S(14), C.Carte, C.Bord)
        H.Texte("DOSSIER", P.Label, S(14), y + S(14), C.Doux)
        local permis = choisi.permis == "valide" and (choisi.points .. " / " .. LPPolice.Config.Permis.Points .. " points")
            or (choisi.permis == "suspendu" and "Suspendu" or "Aucun")
        H.Texte("Permis", P.Texte, S(14), y + S(38), C.Gris)
        H.Texte(permis, P.Gras, w - S(14), y + S(38), choisi.permis == "valide" and C.BleuC or C.RougeC, 255, 2)
        H.Texte("Amendes impayées", P.Texte, S(14), y + S(66), C.Gris)
        H.Texte(choisi.impayes > 0 and H.Argent(choisi.impayes) or "Aucune", P.Gras, w - S(14), y + S(66), choisi.impayes > 0 and C.Ambre or C.VertC, 255, 2)
        if choisi.impayes > 0 then
            H.Texte("+" .. B.Conversion(choisi.impayes) .. " min ajoutées à la peine", P.Petit, S(14), y + S(94), C.Ambre)
        end
        H.Texte("Fouille : confisque avant l'écrou (G).", P.Petit, S(14), y + S(120), C.Doux)
    end
    local lst = U.Defilement(gauche)
    lst:SetPos(0, LH.Label + S(10))
    lst:SetSize(gW, Ht - corpsY - pad - LH.Label - S(10) - S(162))
    for i, s in ipairs(suspects) do
        local b = lst:Add("DButton")
        b:SetText("")
        b:Dock(TOP)
        b:SetTall(S(64))
        b:DockMargin(0, 0, S(8), S(8))
        b.v = 0
        U.Echelonner(b, i)
        b.Paint = function(self, w, h)
            local pr = U.Progression(self)
            local a, dy = 255 * pr, (1 - pr) * S(10)
            self.v = U.Approche(self.v, choisi == s and 1 or 0, 14)
            H.Boite(0, dy, w, h, S(14), H.Melange(C.Bord, C.Bleu, self.v), a)
            H.Boite(1, dy + 1, w - 2, h - 2, S(13), H.Melange(C.Carte, { 32, 46, 78 }, self.v), a)
            local r = S(20)
            H.Rond(S(14) + r, dy + h / 2, r, C.Actif, a)
            local ini = ""
            for mot in string.gmatch(s.nom, "%S+") do ini = ini .. string.upper(string.sub(mot, 1, 1)) end
            H.Texte(string.sub(ini, 1, 2), P.Gras, S(14) + r, dy + (h - LH.Gras) / 2, C.Gris, a, 1)
            H.Texte(H.Couper(s.nom, P.Gras, w - S(70)), P.Gras, S(62), dy + S(13), C.Texte, a)
            H.Texte(H.Couper(s.par .. " · " .. s.dist .. " m", P.Petit, w - S(70)), P.Petit, S(62), dy + S(13) + LH.Gras + S(3), C.Gris, a)
        end
        b.DoClick = function() choisi = s surface.PlaySound("ui/buttonclick.wav") end
    end

    ------------------------------------------------------------ centre : infractions
    local cX = pad + gW + S(18)
    local cW = W - cX - dW - S(18) - pad
    local precisions
    local centre = vgui.Create("EditablePanel", f)
    centre:SetPos(cX, corpsY)
    centre:SetSize(cW, Ht - corpsY - pad)
    local sel = U.Selecteur(centre, { change = function(l) ids = l end })
    sel:Dock(FILL)
    local bas = vgui.Create("EditablePanel", centre)
    bas:Dock(BOTTOM)
    bas:SetTall(S(86))
    bas:DockMargin(0, S(10), 0, 0)
    bas.Paint = function() H.Texte("PRÉCISIONS (VISIBLES DANS SA FICHE)", P.Label, 0, 0, C.Doux) end
    precisions = U.Champ(bas, "Circonstances, lieu, objets saisis…", true)
    precisions:SetPos(0, LH.Label + S(8))
    precisions:SetSize(cW, S(86) - LH.Label - S(8))

    ------------------------------------------------------------ droite : récapitulatif
    local droite = vgui.Create("EditablePanel", f)
    droite:SetPos(W - pad - dW, corpsY)
    droite:SetSize(dW, Ht - corpsY - pad)
    droite.Paint = function(self, w, h)
        local r, paye, nonPaye = calcul()
        local bh = S(250)
        H.BoiteBord(0, 0, w, bh, S(16), C.Carte, C.Bord)
        local y = S(16)
        H.Texte("AMENDE", P.Label, S(16), y, C.Doux)
        H.Texte(H.Argent(U.Compteur(self, "a", r.amende)), P.Grand, S(16), y + LH.Label + S(4), C.Ambre)
        y = y + LH.Label + LH.Grand + S(14)
        H.Texte("CELLULE (AU PLUS)", P.Label, S(16), y, C.Doux)
        H.Texte(U.Compteur(self, "c", nonPaye) .. " min", P.Grand, S(16), y + LH.Label + S(4), C.RougeC)
        y = y + LH.Label + LH.Grand + S(14)
        H.Texte("POINTS RETIRÉS", P.Label, S(16), y, C.Doux)
        local pts = r.route and r.points or 0
        local reste = choisi and choisi.permis == "valide" and math.max(0, choisi.points - pts) or nil
        H.Texte((pts > 0 and ("−" .. pts) or "0") .. (reste and (" · reste " .. reste) or ""), P.Moyen, S(16), y + LH.Label + S(4), C.BleuC)

        -- paiement
        local y2 = bh + S(12)
        H.Boite(0, y2, w, S(96), S(14), C.Champ)
        local l1 = r.cellulePleine > 0 and "Amende et impayés prélevés d'office (poche puis banque). S'il manque de l'argent, le reste devient de la cellule."
            or "La cellule est réservée aux délits graves et aux crimes. Pour une contravention ou un délit sans prison, dresse un PV (G)."
        local lignes = H.Lignes(l1, P.Petit, w - S(28), 2)
        for i, l in ipairs(lignes) do H.Texte(l, P.Petit, S(14), y2 + S(12) + (i - 1) * (LH.Petit + S(2)), C.Gris) end
        local yy = y2 + S(12) + #lignes * (LH.Petit + S(2)) + S(6)
        if r.amende > 0 then
            local w1 = H.Texte("Fonds suffisants : ", P.Gras, S(14), yy, C.VertC)
            H.Texte(paye .. " min", P.Gras, S(14) + w1, yy, C.Texte)
            yy = yy + LH.Gras + S(4)
            local w2 = H.Texte("Sans fonds : ", P.Gras, S(14), yy, C.RougeC)
            H.Texte(nonPaye .. " min" .. (nonPaye >= (d.plafond or 15) and " (plafond)" or ""), P.Gras, S(14) + w2, yy, C.Texte)
        else
            H.Texte("Pas d'amende : " .. paye .. " min.", P.Gras, S(14), yy, C.Texte)
        end
    end

    local annuler = U.Bouton(droite, "Annuler", "neutre", function() voile:Fermer() end)
    annuler:SetSize(dW, S(44))
    annuler:SetPos(0, droite:GetTall() - S(44))
    local ecrouer = U.Bouton(droite, "Écrouer", "danger", function(self)
        if not choisi or #ids == 0 then return end
        local cible = Entity(choisi.ent)
        if not IsValid(cible) then return end
        net.Start("LPPolice.Ecrouer")
            net.WriteEntity(cible)
            net.WriteUInt(math.min(#ids, 24), 5)
            for i = 1, math.min(#ids, 24) do net.WriteString(ids[i]) end
            net.WriteString(string.sub(precisions:GetText() or "", 1, 200))
        net.SendToServer()
        surface.PlaySound("doors/door_metal_medium_close1.wav")
        voile:Fermer()
    end)
    ecrouer:SetSize(dW, S(48))
    ecrouer:SetPos(0, droite:GetTall() - S(44) - S(10) - S(48))
    ecrouer.Think = function(self)
        local r, paye, nonPaye = calcul()
        local prison = r.cellulePleine > 0   -- 1.16.0 : délit grave ou crime obligatoire (vérifié aussi par le serveur)
        self:SetActif(choisi ~= nil and #ids > 0 and prison)
        self.texte = #ids == 0 and "Coche des infractions" or not prison and "Aucun délit grave ni crime"
            or ("Écrouer · " .. (paye == nonPaye and (paye .. " min") or (paye .. " à " .. nonPaye .. " min")))
    end
end

