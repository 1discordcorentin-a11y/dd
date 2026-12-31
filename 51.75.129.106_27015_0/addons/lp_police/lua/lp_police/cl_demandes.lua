-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_demandes.lua
--[[-------------------------------------------------------------------------
    lp_police : demandes oui / non (paiement d'amende, délivrance du permis)
    Carte en bas à droite, souris libre, clavier libre (on peut continuer à
    bouger). Sans réponse avant la fin de la barre : refus côté serveur.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C = U.C
local S = U.S

local carte

local function repondre(id, oui)
    net.Start("LPPolice.Reponse")
        net.WriteUInt(id, 16)
        net.WriteBool(oui)
    net.SendToServer()
end

local function fermer()
    if not IsValid(carte) then return end
    local c = carte
    carte = nil
    c.sortie = RealTime()
    c:SetMouseInputEnabled(false)
    c:AlphaTo(0, 0.15, 0, function() if IsValid(c) then c:Remove() end end)
end

net.Receive("LPPolice.Demande", function()
    local id = net.ReadUInt(16)
    local titre, texte = net.ReadString(), net.ReadString()
    local montant, delai = net.ReadUInt(32), net.ReadUInt(10)
    local accepter = net.ReadString()
    fermer()

    local P, LH = U.P, U.LH
    local w = S(400)
    local lignes = H.Lignes(texte, P.Texte, w - S(40), 4)
    local h = S(20) + LH.Label + S(6) + LH.Moyen + S(10) + #lignes * (LH.Texte + S(3)) + (montant > 0 and (LH.Grand + S(12)) or 0) + S(16) + S(42) + S(20)

    local c = vgui.Create("EditablePanel")
    carte = c
    c:SetSize(w, h)
    c.x0, c.y0 = ScrW() - w - S(28), ScrH() - h - S(120)
    c:SetPos(c.x0 + S(30), c.y0)
    c:MakePopup()
    c:SetKeyboardInputEnabled(false)
    c.t0, c.fin = RealTime(), RealTime() + delai
    surface.PlaySound("buttons/button17.wav")

    c.Think = function(self)
        local p = U.Rebond((RealTime() - self.t0) / 0.4)
        self:SetPos(self.x0 + S(30) * (1 - p), self.y0)
        if RealTime() > self.fin and not self.sortie then fermer() end
    end
    c.Paint = function(self, pw, ph)
        H.BoiteBord(0, 0, pw, ph, S(18), C.Fond, C.Bord)
        local y = S(20)
        H.Texte("DEMANDE", P.Label, S(20), y, C.Ambre)
        y = y + LH.Label + S(6)
        H.Texte(H.Couper(titre, P.Moyen, pw - S(40)), P.Moyen, S(20), y, C.Texte)
        y = y + LH.Moyen + S(10)
        for _, l in ipairs(lignes) do
            H.Texte(l, P.Texte, S(20), y, C.Gris)
            y = y + LH.Texte + S(3)
        end
        if montant > 0 then
            y = y + S(6)
            H.Texte(H.Argent(montant), P.Grand, S(20), y, C.Ambre)
        end
        -- temps restant
        local p = math.Clamp((self.fin - RealTime()) / delai, 0, 1)
        H.Boite(S(20), ph - S(10), pw - S(40), S(3), S(2), C.Champ)
        H.Boite(S(20), ph - S(10), (pw - S(40)) * p, S(3), S(2), p > 0.25 and C.Bleu or C.Rouge)
    end

    local oui = U.Bouton(c, accepter ~= "" and accepter or "Accepter", "succes", function() repondre(id, true) fermer() end)
    oui:SetSize((w - S(50)) * 0.6, S(42))
    oui:SetPos(S(20), h - S(20) - S(42))
    local non = U.Bouton(c, "Refuser", "neutre", function() repondre(id, false) fermer() end)
    non:SetSize((w - S(50)) * 0.4, S(42))
    non:SetPos(S(30) + (w - S(50)) * 0.6, h - S(20) - S(42))
    c.id = id
end)

net.Receive("LPPolice.DemandeFin", function()
    local id = net.ReadUInt(16)
    if IsValid(carte) and carte.id == id then fermer() end
end)

