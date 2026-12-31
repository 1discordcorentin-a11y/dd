-- oink.industries
-- lua source: addons/lp_garage/lua/lp_garage/cl_garage.lua
--[[-------------------------------------------------------------------------
    lp_garage : fenêtre du garage personnel (client) — sortir, ranger, revendre
    v1.9.0 : liste à gauche, aperçu 3D du véhicule choisi à droite (clic sur une ligne = le voir, avec sa teinte).
---------------------------------------------------------------------------]]
local G = LPGarage
local H = LPHud
local U = G.UI
if not H or not U then return end
local S = H.S
local C, P, L = U.C, U.P, U.L

local confirmerVente = {}   -- id → fin de la fenêtre de confirmation
local choisi                -- id du véhicule affiché dans l'aperçu

local function envoyer(msg, id)
    net.Start(msg)
    net.WriteUInt(id, 32)
    net.SendToServer()
end

function G.OuvrirGarage(d)
    local liste = d.v or {}
    for k, m in pairs(d.mo or {}) do if m then G.Modeles[k] = m end end
    for k, a in pairs(d.ap or {}) do if istable(a) then G.Apparences = G.Apparences or {} G.Apparences[k] = a end end      -- 1.9.2
    local hLigne = S(84)
    local wListe, wApercu = S(552), S(420)
    local w = S(24) + wListe + S(16) + wApercu + S(24)
    local hListe = math.max(math.Clamp(#liste, 1, 5) * (hLigne + S(8)), S(392))
    local h = S(88) + S(34) + hListe + S(24)
    local sous = (d.ns or 0) .. " / " .. (d.ms or 1) .. ((d.ms or 1) > 1 and " véhicules sortis · " or " véhicule sorti · ") .. #liste .. " possédé(s)"
    local p, neuve = U.Cadre("garage", w, h, d.nom or "Garage", sous, "pin", d.e)
    if not neuve then
        p:SetTall(h)
        if IsValid(p.Liste) then p.Liste:Remove() end
    end
    p.D = d

    -- aperçu 3D : véhicule choisi, sinon celui sorti, sinon le premier
    local function trouver(id) for _, v in ipairs(liste) do if v.i == id then return v end end end
    if not trouver(choisi) then
        choisi = nil
        for _, v in ipairs(liste) do if v.s == 1 then choisi = v.i break end end
        choisi = choisi or (liste[1] and liste[1].i)
    end
    if not IsValid(p.Apercu) then
        p.Apercu = G.ApercuVehicule(p)
        p.Apercu:SetPos(S(24) + wListe + S(16), S(88))
    end
    p.Apercu:SetSize(wApercu, h - S(88) - S(24))
    local function montrer(v)
        if not v then return end
        choisi = v.i
        local etatTxt = v.s == 1 and "Sorti" or ((v.fo or 0) > 0 and "En fourrière" or "Au garage")
        p.Apercu:Charger(v.c, { v.r or 255, v.g or 255, v.b or 255 }, v.n, etatTxt)
    end
    montrer(trouver(choisi))

    function p:PaintPlus(pw, ph, a)
        local max = d.ms or 1
        H.Texte((max > 1 and ("Jusqu'à " .. max .. " véhicules sortis à la fois.") or "Un seul véhicule personnel sorti à la fois.") .. " Un véhicule détruit revient ici, sans frais.", P.Petit, S(24), S(88), C.Doux, a)
        if #liste == 0 then
            H.Texte("Aucun véhicule. Passe dans une concession pour en acheter un.", P.Texte, S(24) + wListe / 2, S(88) + S(34) + hListe / 2 - L.Texte / 2, C.Gris, a, 1)
        end
    end

    local sl = vgui.Create("DScrollPanel", p)
    p.Liste = sl
    sl:SetPos(S(24), S(88) + S(30))
    sl:SetSize(wListe, hListe)
    local vbar = sl:GetVBar()
    vbar:SetWide(S(6))
    function vbar:Paint() end
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    function vbar.btnGrip:Paint(bw, bh) H.Boite(0, 0, bw, bh, S(3), C.Bord, 255) end

    local peutSortir = (d.ns or 0) < (d.ms or 1) and d.ok == 1
    for _, v in ipairs(liste) do
        local ligne = vgui.Create("DPanel", sl)
        ligne:Dock(TOP)
        ligne:DockMargin(0, 0, #liste > 5 and S(10) or 0, S(8))
        ligne:SetTall(hLigne)
        local sorti = v.s == 1
        ligne:SetCursor("hand")
        function ligne:OnMousePressed(code) if code == MOUSE_LEFT and choisi ~= v.i then surface.PlaySound("ui/buttonclick.wav") montrer(v) end end
        function ligne:Paint(lw, lh)
            H.Boite(0, 0, lw, lh, S(12), choisi == v.i and C.Bord or C.Carte, 255)
            if choisi == v.i then H.Boite(0, S(14), S(3), lh - S(28), S(2), C.Or, 255) end
            H.Rond(S(30), lh / 2, S(13), C.Bord, 255)
            H.Rond(S(30), lh / 2, S(10), { v.r, v.g, v.b }, 255)
            H.Texte(H.Couper(v.n, P.Gras, lw * 0.42), P.Gras, S(54), S(14), C.Ivoire, 255)
            H.Rond(S(58), S(20) + L.Gras + L.Petit / 2, S(4), sorti and C.Or or C.Vert, 255)
            local fo = not sorti and (v.fo or 0) > 0
            H.Texte(sorti and "Sorti" or (fo and ("En fourrière · " .. U.Argent(v.fo)) or "Au garage"), P.Petit, S(68), S(18) + L.Gras,
                sorti and C.Or or (fo and C.Rouge or C.Gris), 255)
        end
        local bw = S(118)
        local x = wListe - bw - S(14) - (#liste > 5 and S(10) or 0)
        if sorti then
            local b = U.Bouton(ligne, "Ranger", true, function() envoyer("LPGarage.Ranger", v.i) end)
            b:SetPos(x, (hLigne - S(38)) / 2)
            b:SetSize(bw, S(38))
        else
            local b = U.Bouton(ligne, (v.fo or 0) > 0 and ("Sortir · " .. U.Argent(v.fo)) or "Sortir", true, function() envoyer("LPGarage.Sortir", v.i) end)
            b:SetPos(x, S(10))
            b:SetSize(bw, S(30))
            b:SetEnabled(peutSortir)
            if not peutSortir then b:SetTooltip((d.ms or 1) > 1 and ("Tu as déjà " .. d.ms .. " véhicules sortis : ranges-en un.") or "Range d'abord ton véhicule sorti.") end
            local r = U.Bouton(ligne, "", false, function()
                if (confirmerVente[v.i] or 0) < RealTime() then confirmerVente[v.i] = RealTime() + 4 return end
                confirmerVente[v.i] = nil
                envoyer("LPGarage.Revendre", v.i)
            end)
            r:SetPos(x - S(60), S(46))
            r:SetSize(bw + S(60), S(28))
            function r:Think()
                local conf = (confirmerVente[v.i] or 0) > RealTime()
                self.Texte = conf and ("Confirmer (coffre vidé) · " .. U.Argent(v.rv)) or ("Revendre · " .. U.Argent(v.rv))
                self.Couleur = conf and C.Rouge or nil
            end
        end
    end
end

