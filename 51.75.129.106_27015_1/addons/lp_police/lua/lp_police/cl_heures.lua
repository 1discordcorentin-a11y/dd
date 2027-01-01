-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_heures.lua
--[[-------------------------------------------------------------------------
    lp_police : page « Heures de service » de la tablette (client) — 1.20.0 (19/12)
    Visible par l'état-major seulement (direction : commissaires, Chef du RAID). Le serveur revérifie (sv_heures.lua).
    Liste : agent, grade, en service (depuis), aujourd'hui, 7 jours, 30 jours, total ; tri au clic sur une colonne ;
    filtre par corps. Détail à droite : heures par jour (barres), moyenne, dernière présence.
---------------------------------------------------------------------------]]
local H = LPHud
local T = LPPolice.TabletteUI
if not H or not T or not T.Constructeurs then return end
local U = LPPolice.UI
local C = U.C
local S = U.S
local O = T.Outils

local function hm(s)
    s = math.floor(s or 0)
    if s < 60 then return s > 0 and "< 1 min" or "—" end
    local h, m = math.floor(s / 3600), math.floor((s % 3600) / 60)
    if h == 0 then return m .. " min" end
    return h .. " h " .. string.format("%02d", m)
end
LPPolice.HeuresTexte = hm

local COLONNES = {
    { id = "j",     nom = "AUJOURD'HUI", l = 0.11 },
    { id = "s7",    nom = "7 JOURS",     l = 0.11 },
    { id = "s30",   nom = "30 JOURS",    l = 0.11 },
    { id = "total", nom = "TOTAL",       l = 0.12 },
}

local function pageHeures(p)
    O.entete(p, "Heures de service", "État-major · temps passé en service par agent (mis à jour toutes les 5 min)")
    U.Requete(6)
    local P, LH = U.P, U.LH
    local filtre, tri = "tous", "s7"
    local choisi

    p.Paint = function(self, w, h)
        self.PaintEntete(w)
        if not T.donnees.heures then O.chargement(w, h) end
    end

    local filtres = vgui.Create("EditablePanel", p)
    filtres:SetPos(0, S(58))
    filtres:SetTall(S(32))
    for _, f in ipairs({ { "tous", "Tous" }, { "police", "Police" }, { "commissaire", "Commissaires" }, { "raid", "RAID" } }) do
        local o = vgui.Create("DButton", filtres)
        o:SetText("")
        o:Dock(LEFT) o:DockMargin(0, 0, S(6), 0)
        o:SetWide(H.Largeur(f[2], P.Gras) + S(28))
        o.v = 0
        o.Paint = function(self, w, h)
            self.v = U.Approche(self.v, filtre == f[1] and 1 or (self:IsHovered() and 0.25 or 0), 14)
            H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, C.Blanc, self.v * 0.92))
            H.Texte(f[2], P.Gras, w / 2, (h - LH.Gras) / 2, H.Melange(C.Gris, { 17, 17, 17 }, self.v), 255, 1)
        end
        o.DoClick = function() filtre = f[1] p:Remplir() end
    end
    local actualiser = U.Bouton(filtres, "Actualiser", "fantome", function() T.donnees.heures = nil U.Requete(6) end)
    actualiser:Dock(RIGHT) actualiser:SetWide(S(110))

    -- en-têtes de colonnes (clic = tri)
    local entetes = vgui.Create("EditablePanel", p)
    entetes:SetPos(0, S(100))
    entetes:SetTall(S(26))
    local liste = U.Defilement(p)
    liste:SetPos(0, S(128))
    local detail = vgui.Create("EditablePanel", p)
    p.PerformLayout = function(self, w, h)
        local dW = S(300)
        filtres:SetWide(w - dW - S(16))
        entetes:SetWide(w - dW - S(16) - S(8))
        liste:SetSize(w - dW - S(16), h - S(128))
        detail:SetPos(w - dW, S(58))
        detail:SetSize(dW, h - S(58))
        entetes:Construire()
    end

    -- position x (droite) de chaque colonne de chiffres
    local function colonnesX(w)
        local xs, x = {}, w - S(14)
        for i = #COLONNES, 1, -1 do
            xs[i] = x
            x = x - w * COLONNES[i].l
        end
        return xs, x
    end

    function entetes:Construire()
        self:Clear()
        local w = self:GetWide()
        local xs = colonnesX(w)
        for i, c in ipairs(COLONNES) do
            local b = vgui.Create("DButton", self)
            b:SetText("")
            local bw = w * c.l
            b:SetPos(xs[i] - bw + S(4), 0) b:SetSize(bw, S(26))
            b.Paint = function(s, bw2, bh)
                local actif = tri == c.id
                local tw = H.Largeur(c.nom, P.Label)
                H.Texte(c.nom, P.Label, bw2 - S(4), (bh - LH.Label) / 2, actif and C.BleuC or (s:IsHovered() and C.Gris or C.Doux), 255, 2)
                if actif then H.Boite(bw2 - S(4) - tw, bh - S(3), tw, S(2), S(1), C.Bleu) end   -- colonne de tri soulignée
            end
            b.DoClick = function() tri = c.id surface.PlaySound("ui/buttonclick.wav") p:Remplir() end
        end
        local n = vgui.Create("DPanel", self)
        n:SetPos(S(16), 0) n:SetSize(w * 0.4, S(26))
        n.Paint = function(_, _, bh) H.Texte("AGENT", P.Label, 0, (bh - LH.Label) / 2, C.Doux) end
    end

    local function construireDetail()
        detail:Clear()
        local d = T.donnees.heures
        if not d or not choisi then
            detail.Paint = function(_, w, h)
                H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord)
                local l = H.Lignes("Choisis un agent pour voir ses heures jour par jour.", P.Texte, w - S(40), 3)
                for i, t in ipairs(l) do H.Texte(t, P.Texte, w / 2, h / 2 - S(20) + (i - 1) * (LH.Texte + S(3)), C.Gris, 255, 1) end
            end
            return
        end
        local ag = choisi
        local recu = RealTime()
        U.Requete(7, function() net.WriteUInt(ag.id, 32) end)
        detail.Paint = function(_, w, h)
            local pr = U.Sortie((RealTime() - recu) / 0.3)
            local a = 255 * pr
            H.BoiteBord(0, 0, w, h, S(16), C.Carte, C.Bord, a)
            H.Texte(H.Couper(ag.nom, P.Moyen, w - S(36)), P.Moyen, S(18), S(18), C.Texte, a)
            H.Texte(ag.mat .. " · " .. LPPolice.NomGrade(ag.corps, ag.grade, ag.chefRaid), P.Petit, S(18), S(18) + LH.Moyen + S(3), C.Gris, a)
            local y = S(18) + LH.Moyen + LH.Petit + S(18)
            if ag.enService then
                U.Pastille("En service depuis " .. hm((d.maintenant or os.time()) - (ag.depuis or d.maintenant or os.time())), S(18), y, C.VertF, C.VertC, a)
            else
                H.Texte("Dernière présence : " .. (ag.vu and U.Date(ag.vu) or "—"), P.Petit, S(18), y + S(3), C.Doux, a)
            end
            y = y + S(36)
            -- chiffres
            local cw = (w - S(36)) / 2
            local cases = { { "AUJOURD'HUI", ag.j }, { "7 JOURS", ag.s7 }, { "30 JOURS", ag.s30 }, { "TOTAL", ag.total } }
            for i, c in ipairs(cases) do
                local cx = S(18) + ((i - 1) % 2) * cw
                local cy = y + math.floor((i - 1) / 2) * (LH.Label + LH.Moyen + S(16))
                H.Texte(c[1], P.Label, cx, cy, C.Doux, a)
                H.Texte(hm(c[2]), P.Moyen, cx, cy + LH.Label + S(4), C.Texte, a)
            end
            y = y + 2 * (LH.Label + LH.Moyen + S(16)) + S(6)
            H.Texte("MOYENNE SUR 7 JOURS : " .. hm((ag.s7 or 0) / 7) .. " / jour", P.Label, S(18), y, C.Doux, a)
            y = y + LH.Label + S(16)
            -- barres par jour
            local dj = T.donnees.heures_detail
            H.Texte("JOUR PAR JOUR", P.Label, S(18), y, C.Doux, a)
            y = y + LH.Label + S(10)
            local bh = h - y - S(44)
            if not dj or dj.id ~= ag.id then O.chargement(w, 2 * y + bh) return end
            local n = #dj.jours
            local maxS = 3600
            for _, j in ipairs(dj.jours) do maxS = math.max(maxS, j.s) end
            local bw = (w - S(36)) / n
            for i, j in ipairs(dj.jours) do
                local x = S(18) + (i - 1) * bw
                local hh = math.max(S(2), (bh - LH.Petit - S(6)) * j.s / maxS)
                local auj = i == n
                H.Boite(x + bw * 0.15, y + bh - LH.Petit - S(6) - hh, bw * 0.7, hh, S(3), j.s > 0 and (auj and C.Vert or C.Bleu) or C.Bord, a)
                if i % 2 == n % 2 then
                    H.Texte(os.date("%d", j.d), P.Petit, x + bw / 2, y + bh - LH.Petit, auj and C.Texte or C.Doux, a, 1)
                end
            end
            H.Texte("Max : " .. hm(maxS) .. " · le vert est aujourd'hui", P.Petit, S(18), h - S(28), C.Doux, a)
        end
    end

    function p:Remplir()
        liste:Clear()
        local d = T.donnees.heures
        if not d then return end
        local agents = {}
        if filtre == "tous" then
            -- une ligne par personnage : la fiche en service, sinon celle qui a le plus d'heures sur 7 jours
            local meilleur = {}
            local function score(ag) return (ag.enService and 1e12 or 0) + (ag.s7 or 0) * 10 + (ag.vu or 0) / 1e9 end
            for _, ag in ipairs(d.agents or {}) do
                local m = meilleur[ag.perso]
                if not m or score(ag) > score(m) then meilleur[ag.perso] = ag end
            end
            for _, ag in ipairs(d.agents or {}) do if meilleur[ag.perso] == ag then agents[#agents + 1] = ag end end
        else
            for _, ag in ipairs(d.agents or {}) do if ag.corps == filtre then agents[#agents + 1] = ag end end
        end
        table.sort(agents, function(x, y)
            local a, b = x[tri] or 0, y[tri] or 0
            if a ~= b then return a > b end
            return x.nom < y.nom
        end)
        if #agents == 0 then
            local v = liste:Add("DPanel")
            v:Dock(TOP) v:SetTall(S(60))
            v.Paint = function(_, w, h) H.Texte("Aucun agent.", P.Texte, w / 2, (h - LH.Texte) / 2, C.Doux, 255, 1) end
            return
        end
        for rang, ag in ipairs(agents) do
            local l = liste:Add("DButton")
            l:SetText("")
            l:Dock(TOP) l:SetTall(S(50)) l:DockMargin(0, 0, S(8), S(4))
            l.v = 0
            U.Echelonner(l, math.min(rang, 16))
            l.Paint = function(self, w, h)
                local pr = U.Progression(self)
                local a, dx = 255 * pr, (1 - pr) * S(14)
                self.v = U.Approche(self.v, (choisi and choisi.id == ag.id) and 1 or (self:IsHovered() and 0.4 or 0), 14)
                H.Boite(dx, 0, w - dx, h, S(12), H.Melange(C.Carte, C.Actif, self.v), a)
                local coul = ag.corps == "raid" and C.Blanc or (ag.corps == "commissaire" and C.Ambre or C.Bleu)
                H.Boite(dx, S(12), S(3), h - S(24), S(2), coul, a)
                local xs, xNum = colonnesX(w)
                local largNom = xNum - dx - S(30)
                H.Texte(H.Couper(ag.nom, P.Gras, largNom - S(16)), P.Gras, dx + S(16), S(8), C.Texte, a)
                local sous = ag.mat .. " · " .. LPPolice.NomGrade(ag.corps, ag.grade, ag.chefRaid)
                H.Texte(H.Couper(sous, P.Petit, largNom - S(40)), P.Petit, dx + S(16), S(8) + LH.Gras + S(3), C.Doux, a)
                if ag.enService then H.Rond(xNum - S(6), h / 2, S(4), C.Vert, a) end
                for i, c in ipairs(COLONNES) do
                    local v = ag[c.id] or 0
                    H.Texte(hm(v), tri == c.id and P.Gras or P.Texte, xs[i], (h - LH.Texte) / 2, v > 0 and (tri == c.id and C.Texte or C.Gris) or C.Doux, a, 2)
                end
            end
            l.DoClick = function() choisi = ag construireDetail() surface.PlaySound("ui/buttonclick.wav") end
        end
    end

    function p:Maj(typ)
        if typ == "heures" then
            -- garder l'agent choisi après une actualisation
            if choisi then
                for _, ag in ipairs(T.donnees.heures.agents or {}) do if ag.id == choisi.id then choisi = ag end end
            end
            self:Remplir()
            construireDetail()
        end
    end
    construireDetail()
    p:Remplir()
end

T.Constructeurs.heures = pageHeures

for _, typ in ipairs({ "heures", "heures_detail" }) do
    LPPolice.Recu[typ] = function(d)
        T.donnees[typ] = d
        if typ == "heures" and IsValid(T.panneau) and T.panneau.Maj then T.panneau:Maj(typ) end
    end
end

