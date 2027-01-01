-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_fouille.lua
--[[-------------------------------------------------------------------------
    lp_police : fenêtre de fouille (client)
    Objets illégaux pré-cochés ; équipement de métier et argent non confiscables.
    Le serveur revérifie chaque objet (possédé, pas d'équipement de base/métier).
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local U = LPPolice.UI
local C = U.C
local S = U.S

LPPolice.Recu.fouille = function(d)
    local cible = Entity(d.cible or 0)
    if not IsValid(cible) then return end
    local P, LH = U.P, U.LH
    local coche = {}
    for _, o in ipairs(d.objets or {}) do if o.illegal and not o.metier then coche[o.id] = true end end
    local function nombre() local n = 0 for _ in pairs(coche) do n = n + 1 end return n end

    local voile, f = U.Ouvrir(S(460), S(600), {
        garder = function() return IsValid(cible) and LPPolice.EstMenottePolice(cible) and LocalPlayer():GetPos():DistToSqr(cible:GetPos()) < 200 * 200 end,
    })
    local pad = S(22)
    f.Paint = function(_, w, h)
        H.BoiteBord(0, 0, w, h, S(20), C.Fond, C.Bord)
        H.Texte("Fouille", P.Titre, pad, pad, C.Texte)
        H.Texte(d.nom or "", P.Petit, pad, pad + LH.Titre + S(2), C.Gris)
        local n = nombre()
        if n > 0 then
            local t = n .. " à confisquer"
            local tw = H.Largeur(t, P.Label) + S(16)
            U.Pastille(t, w - pad - tw, pad + S(6), C.RougeF, C.RougeC)
        end
        H.Texte("OBJET", P.Label, pad, S(88), C.Doux)
        H.Texte("CONFISQUER", P.Label, w - pad, S(88), C.Doux, 255, 2)
    end

    local liste = U.Defilement(f)
    liste:SetPos(pad, S(108))
    liste:SetSize(f:GetWide() - pad * 2 + S(8), f:GetTall() - S(108) - S(150))

    local function ligne(o, rang)
        local l = liste:Add("DButton")
        l:SetText("")
        l:Dock(TOP)
        l:SetTall(S(58))
        l:DockMargin(0, 0, S(8), S(6))
        l.c = coche[o.id] and 1 or 0
        U.Echelonner(l, rang)
        l.Paint = function(self, w, h)
            local pr = U.Progression(self)
            local a, dx = 255 * pr, (1 - pr) * S(24)
            self.c = U.Approche(self.c, coche[o.id] and 1 or 0, 16)
            H.Boite(dx, 0, w - dx, h, S(14), self:IsHovered() and not o.bloque and C.Survol or C.Champ, a)
            -- pictogramme : initiales de l'objet
            local ic = S(36)
            local fond = o.illegal and C.RougeF or C.Actif
            H.Boite(dx + S(10), (h - ic) / 2, ic, ic, S(10), fond, a)
            local ini = string.upper(string.sub(string.gsub(o.nom, "[^%w]", ""), 1, 2))
            if o.argent then ini = "€" end
            H.Texte(ini, P.Gras, dx + S(10) + ic / 2, (h - LH.Gras) / 2, o.illegal and C.RougeC or C.Gris, a, 1)
            H.Texte(H.Couper(o.nom, P.Gras, w - S(140)), P.Gras, dx + S(56), S(11), C.Texte, a)
            H.Texte(o.note or "", P.Petit, dx + S(56), S(11) + LH.Gras + S(3), o.illegal and C.RougeC or C.Gris, a)
            -- interrupteur
            if not o.bloque then
                local iw, ih = S(40), S(22)
                local ix, iy = w - S(14) - iw, (h - ih) / 2
                H.Boite(ix, iy, iw, ih, ih / 2, H.Melange({ 58, 69, 96 }, C.Rouge, self.c), a)
                H.Rond(ix + ih / 2 + (iw - ih) * self.c, iy + ih / 2, ih / 2 - S(3), C.Blanc, a)
            else
                H.Texte("—", P.Gras, w - S(30), (h - LH.Gras) / 2, C.Doux, a, 1)
            end
        end
        l.DoClick = function()
            if o.bloque then return end
            coche[o.id] = not coche[o.id] or nil
            surface.PlaySound("ui/buttonclick.wav")
        end
        if o.bloque then l:SetCursor("arrow") end
    end

    local rang = 0
    for _, o in ipairs(d.objets or {}) do
        rang = rang + 1
        if o.metier then o.bloque = true end
        ligne(o, rang)
    end
    rang = rang + 1
    ligne({ id = "", nom = "Argent liquide · " .. H.Argent(d.argent or 0), note = "Jamais confiscable", bloque = true, argent = true }, rang)
    if #(d.objets or {}) == 0 then
        local v = liste:Add("DPanel")
        v:Dock(TOP) v:SetTall(S(40))
        v.Paint = function(_, w) H.Texte("Aucune arme sur lui.", P.Texte, 0, S(10), C.Gris) end
    end

    local note = vgui.Create("DPanel", f)
    note:SetPos(pad, f:GetTall() - S(140))
    note:SetSize(f:GetWide() - pad * 2, S(62))
    local lignes = H.Lignes("Confisqué : part aux scellés et disparaît. Le reste est mis en consigne à l'écrou et rendu à la sortie.", P.Petit, note:GetWide() - S(24), 3)
    note.Paint = function(_, w, h)
        H.Boite(0, 0, w, h, S(12), C.Champ)
        for i, l in ipairs(lignes) do H.Texte(l, P.Petit, S(12), S(10) + (i - 1) * (LH.Petit + S(3)), C.Gris) end
    end

    local b = U.Bouton(f, "Confisquer la sélection", "danger", function()
        local ids = {}
        for id in pairs(coche) do ids[#ids + 1] = id end
        net.Start("LPPolice.Confisquer")
            net.WriteEntity(cible)
            net.WriteUInt(math.min(#ids, 40), 6)
            for i = 1, math.min(#ids, 40) do net.WriteString(ids[i]) end
        net.SendToServer()
        voile:Fermer()
    end)
    b:SetPos(pad, f:GetTall() - pad - S(46))
    b:SetSize(f:GetWide() - pad * 2, S(46))
    b.Think = function(self)
        local n = nombre()
        self.texte = n > 0 and ("Confisquer la sélection (" .. n .. ")") or "Terminer la fouille"
        self.style = n > 0 and "danger" or "neutre"
    end
end

