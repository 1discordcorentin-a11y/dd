-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_pv.lua
--[[-------------------------------------------------------------------------
    lp_police : PV de rue (client) — action G « Dresser un PV »
    Seules les infractions sans cellule sont proposées ; le contrevenant
    reçoit une demande de paiement. Le serveur recalcule et revérifie tout.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C = U.C
local S = U.S
local B = LPPolice.Bareme

function LPPolice.OuvrirPV(cible)
    if not IsValid(cible) or not cible:IsPlayer() or not LPPolice.EstAgent(LocalPlayer()) then return end
    local P, LH = U.P, U.LH
    local ids = {}
    local distance = LPPolice.Config.Amendes.PVDistance

    local voile, f = U.Ouvrir(S(860), S(640), {
        garder = function() return IsValid(cible) and LPPolice.EstAgent(LocalPlayer()) and LocalPlayer():GetPos():DistToSqr(cible:GetPos()) < (distance + 100) ^ 2 end,
    })
    local pad = S(24)
    local W, Ht = f:GetWide(), f:GetTall()
    local dW = S(240)
    f.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(22), C.Fond, C.Bord)
        H.Texte("Procès-verbal", P.Titre, pad, pad, C.Texte)
        H.Texte("Contrevenant : " .. H.NomVisible(cible) .. " · infractions sans cellule", P.Petit, pad, pad + LH.Titre + S(2), C.Gris)
    end

    local centre = vgui.Create("EditablePanel", f)
    centre:SetPos(pad, S(90))
    centre:SetSize(W - pad * 2 - dW - S(18), Ht - S(90) - pad)
    local sel = U.Selecteur(centre, { filtre = function(inf) return inf.cellule == 0 end, change = function(l) ids = l end })
    sel:Dock(FILL)
    local precisions = U.Champ(centre, "Précisions (lieu, plaque, circonstances)…")
    precisions:Dock(BOTTOM)
    precisions:SetTall(S(40))
    precisions:DockMargin(0, S(10), 0, 0)

    local droite = vgui.Create("EditablePanel", f)
    droite:SetPos(W - pad - dW, S(90))
    droite:SetSize(dW, Ht - S(90) - pad)
    droite.Paint = function(self, w)
        local r = B.Calculer(ids)
        H.BoiteBord(0, 0, w, S(190), S(16), C.Carte, C.Bord)
        H.Texte("AMENDE", P.Label, S(16), S(16), C.Doux)
        H.Texte(H.Argent(U.Compteur(self, "a", r.amende)), P.Grand, S(16), S(16) + LH.Label + S(4), C.Ambre)
        local y = S(16) + LH.Label + LH.Grand + S(18)
        H.Texte("POINTS RETIRÉS", P.Label, S(16), y, C.Doux)
        H.Texte(r.points > 0 and ("−" .. r.points) or "0", P.Grand, S(16), y + LH.Label + S(4), C.BleuC)
        local lignes = H.Lignes("Contraventions et délits sans prison. L'amende est prélevée d'office (poche puis banque) ; un délit est inscrit au casier. Ce qui manque s'ajoutera à la peine d'un prochain écrou pour délit ou crime.", P.Petit, w - S(28), 4)
        for i, l in ipairs(lignes) do H.Texte(l, P.Petit, S(14), S(206) + (i - 1) * (LH.Petit + S(3)), C.Gris) end
    end
    local annuler = U.Bouton(droite, "Annuler", "neutre", function() voile:Fermer() end)
    annuler:SetSize(dW, S(44))
    annuler:SetPos(0, droite:GetTall() - S(44))
    local envoyer = U.Bouton(droite, "Dresser le PV", "primaire", function()
        if #ids == 0 then return end
        net.Start("LPPolice.PV")
            net.WriteEntity(cible)
            net.WriteUInt(math.min(#ids, 24), 5)
            for i = 1, math.min(#ids, 24) do net.WriteString(ids[i]) end
            net.WriteString(string.sub(precisions:GetText() or "", 1, 200))
        net.SendToServer()
        voile:Fermer()
    end)
    envoyer:SetSize(dW, S(48))
    envoyer:SetPos(0, droite:GetTall() - S(44) - S(10) - S(48))
    envoyer.Think = function(self) self:SetActif(#ids > 0) end
end

