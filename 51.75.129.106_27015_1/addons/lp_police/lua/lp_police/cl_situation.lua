-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_situation.lua
--[[-------------------------------------------------------------------------
    lp_police : page « Situation » de la tablette (client) — v1.4
    Carte de paris_rp (même image que la mini-carte du HUD) avec, en direct :
      - chaque agent en service : point à la couleur de sa patrouille, cap, indicatif ;
      - les appels 17 ouverts (losange rouge qui pulse, vert une fois pris en charge).
    Molette : zoom autour du curseur · clic gauche maintenu : déplacer la carte ·
    clic sur un agent de la liste : centrer dessus. Les positions n'arrivent que
    tant que la page est ouverte (abonnement au serveur, Config.Situation.Intervalle).

    v1.3 — positions en direct :
      - tout est calculé en coordonnées du MONDE puis converti à l'écran à chaque image :
        les points restent fixés à la carte quand on la déplace ou qu'on zoome
        (la v1.2 lissait à l'écran, d'où les points qui « glissaient ») ;
      - un agent visible par mon jeu (moi, ou un joueur non dormant) est dessiné à sa
        position réelle à chaque image ; les autres sont interpolés entre deux envois
        du serveur (mouvement continu, avec un retard d'un envoi au plus) ;
      - v1.4 : alerte panique = point rouge FIXE à la dernière position (celle du déclenchement),
        l'agent garde son point normal ; agent sous serflex = absent (filtré par le serveur).
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local T = LPPolice.TabletteUI
if not T or not T.Outils then return end
local U = LPPolice.UI
local C, S = U.C, U.S
local cfg = LPPolice.Config
local CS = cfg.Situation
local O = T.Outils
local rad, cos, sin, floor = math.rad, math.cos, math.sin, math.floor

---------------------------------------------------------------- données
local D = { a = {}, s = {}, k = {}, recu = 0 }
local pistes = {}    -- [uid] = { px, py, pc (départ), tx, ty, tc (arrivée), t0 } en coordonnées du monde
local SAUT = 2000 ^ 2   -- au-delà (téléportation, réapparition) : pas d'interpolation

-- position interpolée d'une piste à l'instant t (monde)
local function interpoler(p, t)
    local f = math.Clamp((t - p.t0) / (CS.Intervalle or 1), 0, 1)
    return p.px + (p.tx - p.px) * f, p.py + (p.ty - p.py) * f, p.pc + math.AngleDifference(p.tc, p.pc) * f
end

-- position à dessiner pour un agent : réelle si mon jeu voit le joueur, sinon interpolée
local function positionAgent(a, t)
    local p = pistes[a.u]
    local ent = Player(a.u)
    if IsValid(ent) and (ent == LocalPlayer() or not ent:IsDormant()) then
        local pos = ent:GetPos()
        local x, y, c = pos.x, pos.y, ent:EyeAngles().y
        if p then   -- la piste suit : pas de saut si le joueur sort de mon champ
            p.px, p.py, p.pc, p.tx, p.ty, p.tc, p.t0 = x, y, c, x, y, c, t
        end
        return x, y, c
    end
    if p then return interpoler(p, t) end
    return a.x, a.y, a.c
end
LPPolice.SituationPosition = positionAgent

function LPPolice.SituationAbonner(oui)
    net.Start("LPPolice.Situation")
        net.WriteBool(oui and true or false)
    net.SendToServer()
end

net.Receive("LPPolice.SituationDonnees", function()
    local n = net.ReadUInt(16)
    local s = util.Decompress(net.ReadData(n) or "")
    local d = s and util.JSONToTable(s)
    if not d then return end
    local t = RealTime()
    local vus = {}
    for _, a in ipairs(d.a or {}) do
        local p = pistes[a.u]
        if p then
            p.px, p.py, p.pc = interpoler(p, t)   -- repart de là où le point est affiché
            if (a.x - p.px) ^ 2 + (a.y - p.py) ^ 2 > SAUT then p.px, p.py, p.pc = a.x, a.y, a.c end
        else
            p = { px = a.x, py = a.y, pc = a.c }
            pistes[a.u] = p
        end
        p.tx, p.ty, p.tc, p.t0 = a.x, a.y, a.c, t
        vus[a.u] = true
    end
    for u in pairs(pistes) do if not vus[u] then pistes[u] = nil end end
    D.a, D.s, D.k, D.m, D.recu = d.a or {}, d.s or {}, d.k or {}, d.m or {}, t
    hook.Run("LPPolice_Situation")
end)

local matCarte
local function carte()
    if matCarte == nil then
        local m = Material(CS.Texture, "smooth mips")
        matCarte = (m and not m:IsError()) and m or false
    end
    return matCarte
end

local function couleurPatrouille(id)
    local d = id ~= "" and LPPolice.Patrouille(id)
    return d and d.couleur or C.Gris, d and d.nom or ""
end

---------------------------------------------------------------- page
local function pageSituation(p)
    local P, LH = U.P, U.LH
    O.entete(p, "Situation", "Positions des effectifs en direct · appels 17 ouverts · molette : zoom, glisser : déplacer")
    p.Paint = function(self, w) self.PaintEntete(w) end
    LPPolice.SituationAbonner(true)
    p.OnRemove = function() LPPolice.SituationAbonner(false) end

    local mins, maxs = CS.Mins, CS.Maxs
    local vue = { z = nil, cx = 0, cy = 0 }     -- z : pixels par unité du monde ; cx, cy : centre (monde)
    local appels = true

    local zone = vgui.Create("DPanel", p)
    zone:SetPos(0, S(58))
    local cote = vgui.Create("EditablePanel", p)
    p.PerformLayout = function(self, w, h)
        local cw = S(290)
        zone:SetSize(w - cw - S(16), h - S(58))
        cote:SetPos(w - cw, S(58))
        cote:SetSize(cw, h - S(58))
        if not vue.z and zone:GetWide() > 0 then
            -- première ouverture : centré sur moi, environ 9 000 unités dans la largeur
            local moi = LocalPlayer():GetPos()
            vue.z = zone:GetWide() / 9000
            vue.cx, vue.cy = moi.x, moi.y
        end
    end

    local function versEcran(x, y, w, h) return w / 2 + (x - vue.cx) * vue.z, h / 2 - (y - vue.cy) * vue.z end
    local function versMonde(sx, sy, w, h) return vue.cx + (sx - w / 2) / vue.z, vue.cy - (sy - h / 2) / vue.z end
    local function borner()
        local w = zone:GetWide()
        local zmin = w / ((maxs.x - mins.x) * 1.1)
        vue.z = math.Clamp(vue.z or zmin, zmin, w / 600)
        vue.cx = math.Clamp(vue.cx, mins.x, maxs.x)
        vue.cy = math.Clamp(vue.cy, mins.y, maxs.y)
    end
    function p:Centrer(x, y, zoom)
        vue.cx, vue.cy = x, y
        if zoom then vue.z = zone:GetWide() / zoom end
        borner()
    end

    zone.OnMouseWheeled = function(self, delta)
        if not vue.z then return end
        local w, h = self:GetSize()
        local mx, my = self:CursorPos()
        local wx, wy = versMonde(mx, my, w, h)
        vue.z = vue.z * (delta > 0 and 1.25 or 0.8)
        borner()
        -- le point sous le curseur reste sous le curseur
        local nx, ny = versMonde(mx, my, w, h)
        vue.cx, vue.cy = vue.cx + (wx - nx), vue.cy + (wy - ny)
        borner()
        return true
    end
    zone.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        self.glisse = { self:CursorPos() }
        self.depart = { vue.cx, vue.cy }
        self:MouseCapture(true)
    end
    zone.OnMouseReleased = function(self)
        self.glisse = nil
        self:MouseCapture(false)
    end
    zone.Think = function(self)
        if self.glisse and vue.z then
            if not input.IsMouseDown(MOUSE_LEFT) then self.glisse = nil self:MouseCapture(false) return end
            local mx, my = self:CursorPos()
            vue.cx = self.depart[1] - (mx - self.glisse[1]) / vue.z
            vue.cy = self.depart[2] + (my - self.glisse[2]) / vue.z
            borner()
        end
    end

    zone.Paint = function(self, w, h)
        if not vue.z then return end
        H.Boite(0, 0, w, h, S(16), { 11, 20, 40 })
        local mat = carte()
        if mat then
            local x0, y0 = versEcran(mins.x, maxs.y, w, h)
            local x1, y1 = versEcran(maxs.x, mins.y, w, h)
            surface.SetMaterial(mat)
            surface.SetDrawColor(170, 175, 190, 255)
            surface.DrawTexturedRect(x0, y0, x1 - x0, y1 - y0)
            draw.NoTexture()
            surface.SetDrawColor(8, 12, 22, 90)
            surface.DrawRect(0, 0, w, h)
        else
            H.Texte("Image de la carte absente : pack Workshop « Liberty Paris - Polices » (lp_hud/carte_paris.jpg).", P.Petit, w / 2, h / 2, C.Doux, 255, 1)
        end
        local mx, my = self:CursorPos()
        local survol, dSurvol = nil, S(14) ^ 2
        local t = RealTime()

        -- appels 17
        if appels then
            for _, s in ipairs(D.s) do
                local x, y = versEcran(s.x, s.y, w, h)
                local pris = s.p ~= ""
                local c = pris and C.Ambre or C.Rouge
                local r = S(8)
                if not pris then
                    local o = (t * 0.8) % 1
                    H.Rond(x, y, r + S(14) * o, c, 110 * (1 - o))
                end
                surface.SetDrawColor(c[1], c[2], c[3], 255)
                draw.NoTexture()
                surface.DrawPoly({ { x = x, y = y - r }, { x = x + r, y = y }, { x = x, y = y + r }, { x = x - r, y = y } })
                local d2 = (mx - x) ^ 2 + (my - y) ^ 2
                if d2 < dSurvol then survol, dSurvol = { appel = s, x = x, y = y }, d2 end
            end
        end
        -- alertes panique : point fixe à la dernière position connue
        for _, k in ipairs(D.k or {}) do
            local x, y = versEcran(k.x, k.y, w, h)
            local o = (t * 1.4) % 1
            H.Rond(x, y, S(10) + S(24) * o, C.Rouge, 170 * (1 - o))
            H.Rond(x, y, S(10), { 11, 20, 40 }, 255)
            H.Rond(x, y, S(8), C.Rouge, 255)
            H.Icone("siren", x, y, S(10), C.Blanc)
            local d2 = (mx - x) ^ 2 + (my - y) ^ 2
            if d2 < dSurvol then survol, dSurvol = { panique = k, x = x, y = y }, d2 end
        end
        -- marqueurs d'autres systèmes (caméras routières, véhicule suivi…)
        for _, m in ipairs(D.m or {}) do
            local x, y = versEcran(m.x, m.y, w, h)
            local c = m.r == 1 and C.Rouge or C.Ambre
            local o = (t * 1.1) % 1
            H.Rond(x, y, S(9) + S(18) * o, c, 140 * (1 - o))
            H.Rond(x, y, S(10), { 11, 20, 40 }, 255)
            H.Rond(x, y, S(8), c, 255)
            H.Icone(m.i or "pin", x, y, S(10), { 11, 20, 40 })
            local d2 = (mx - x) ^ 2 + (my - y) ^ 2
            if d2 < dSurvol then survol, dSurvol = { marqueur = m, x = x, y = y }, d2 end
        end
        -- agents : position du monde (réelle ou interpolée) → écran, à chaque image
        local moi = LocalPlayer():UserID()
        for _, a in ipairs(D.a) do
            local wx, wy, wc = positionAgent(a, t)
            local x, y = versEcran(wx, wy, w, h)
            local c, ind = couleurPatrouille(a.p)
            if a.d == 1 then c = { 110, 110, 116 } end
            -- cap
            local ca = rad(wc)
            local dx, dy = cos(ca), -sin(ca)
            surface.SetDrawColor(c[1], c[2], c[3], 200)
            draw.NoTexture()
            surface.DrawPoly({ { x = x + dx * S(14), y = y + dy * S(14) }, { x = x - dy * S(5), y = y + dx * S(5) }, { x = x + dy * S(5), y = y - dx * S(5) } })
            if a.u == moi then H.Rond(x, y, S(10), C.Blanc, 255) end
            H.Rond(x, y, S(7), { 11, 20, 40 }, 255)
            H.Rond(x, y, S(5.5), c, 255)
            if a.v == 1 then H.Rond(x, y, S(2), { 11, 20, 40 }, 255) end
            if vue.z > zone:GetWide() / 5000 or a.u == moi then
                local lib = ind ~= "" and ind or a.m
                H.Texte(lib, P.Label, x, y - S(12) - LH.Label, a.u == moi and C.Blanc or c, 230, 1)
            end
            local d2 = (mx - x) ^ 2 + (my - y) ^ 2
            if d2 < dSurvol then survol, dSurvol = { agent = a, x = x, y = y }, d2 end
        end
        -- infobulle
        if survol and self:IsHovered() then
            local lignes
            if survol.agent then
                local a = survol.agent
                local _, ind = couleurPatrouille(a.p)
                lignes = { a.n, a.g .. " · " .. a.m, (ind ~= "" and ind or "Sans patrouille") .. (a.v == 1 and " · en véhicule" or "") .. (a.d == 1 and " · à terre" or "") }
            elseif survol.marqueur then
                local m = survol.marqueur
                lignes = { m.t }
                if m.d and m.d ~= "" then lignes[2] = m.d end
            elseif survol.panique then
                local k = survol.panique
                lignes = { "ALERTE PANIQUE" .. (k.i ~= "" and (" · " .. k.i) or ""), string.Trim(k.g .. " " .. k.n), "Dernière position connue" }
            else
                local s = survol.appel
                lignes = { "Appel 17 · " .. s.c, s.p ~= "" and ("Pris en charge par " .. ((LPPolice.Patrouille(s.p) or {}).nom or s.p)) or "À prendre" }
            end
            local bw = S(20)
            for _, l in ipairs(lignes) do bw = math.max(bw, H.Largeur(l, P.Gras) + S(24)) end
            local bh = #lignes * (LH.Gras + S(3)) + S(16)
            local bx, by = math.min(survol.x + S(14), w - bw - S(6)), math.max(S(6), survol.y - bh - S(10))
            H.BoiteBord(bx, by, bw, bh, S(10), C.Fond, C.Bord, 240)
            for i, l in ipairs(lignes) do H.Texte(l, i == 1 and P.Gras or P.Petit, bx + S(12), by + S(8) + (i - 1) * (LH.Gras + S(3)), i == 1 and C.Texte or C.Gris) end
        end
        -- boussole et état
        H.Boite(w - S(46), S(12), S(34), S(34), S(17), C.Fond, 220)
        H.Texte("N", P.Gras, w - S(29), S(12) + (S(34) - LH.Gras) / 2, C.Texte, 255, 1)
        local age = RealTime() - D.recu
        H.Texte(D.recu == 0 and "Connexion…" or (age < 3 and "En direct" or "Signal perdu"), P.Label, S(14), h - S(22),
            age < 3 and C.VertC or C.Ambre, 255)
    end

    -- boutons sur la carte
    local function boutonCarte(texte, fn)
        local b = U.Bouton(zone, texte, "neutre", fn)
        return b
    end
    local plus = boutonCarte("+", function() vue.z = vue.z * 1.4 borner() end)
    local moins = boutonCarte("−", function() vue.z = vue.z / 1.4 borner() end)
    local moiB = boutonCarte("Me centrer", function() local m = LocalPlayer():GetPos() p:Centrer(m.x, m.y) end)
    local tout = boutonCarte("Toute la carte", function() p:Centrer((mins.x + maxs.x) / 2, (mins.y + maxs.y) / 2, (maxs.x - mins.x) * 1.05) end)
    local filtre = boutonCarte("Appels : oui", function(b) appels = not appels b.texte = appels and "Appels : oui" or "Appels : non" end)
    zone.PerformLayout = function(self, w, h)
        plus:SetPos(S(12), S(12)) plus:SetSize(S(36), S(34))
        moins:SetPos(S(12), S(52)) moins:SetSize(S(36), S(34))
        local x = S(56)
        for _, b in ipairs({ moiB, tout, filtre }) do
            local bw = H.Largeur(b.texte, U.P.Bouton) + S(28)
            b:SetPos(x, S(12)) b:SetSize(bw, S(34))
            x = x + bw + S(6)
        end
    end

    ---------------------------------------------------------------- colonne : effectifs par patrouille
    local liste = U.Defilement(cote)
    liste:Dock(FILL)
    local function remplir()
        liste:Clear()
        local groupes, ordre = {}, {}
        for _, a in ipairs(D.a) do
            local k = a.p ~= "" and a.p or "_"
            if not groupes[k] then groupes[k] = {} ordre[#ordre + 1] = k end
            table.insert(groupes[k], a)
        end
        table.sort(ordre, function(x, y)
            if x == "_" then return false elseif y == "_" then return true end
            local _, ix = LPPolice.Patrouille(x)
            local _, iy = LPPolice.Patrouille(y)
            return (ix or 99) < (iy or 99)
        end)
        local titre = liste:Add("DPanel")
        titre:Dock(TOP)
        titre:SetTall(S(44))
        titre.Paint = function()
            H.Texte("Effectifs en service · " .. #D.a, P.Moyen, 0, 0, C.Texte)
            H.Texte(#D.s .. " appel(s) 17 ouvert(s)", P.Petit, 0, LH.Moyen + S(2), #D.s > 0 and C.RougeC or C.Gris)
        end
        for _, k in ipairs(ordre) do
            local c, nom = couleurPatrouille(k == "_" and "" or k)
            local en = liste:Add("DPanel")
            en:Dock(TOP)
            en:DockMargin(0, S(6), S(6), S(4))
            en:SetTall(S(24))
            en.Paint = function(_, w, h)
                H.Boite(0, S(6), S(4), h - S(12), S(2), c)
                H.Texte(k == "_" and "Sans patrouille" or nom, P.Gras, S(12), (h - LH.Gras) / 2, k == "_" and C.Gris or c)
                H.Texte(tostring(#groupes[k]), P.Petit, w, (h - LH.Petit) / 2, C.Doux, 255, 2)
            end
            for _, a in ipairs(groupes[k]) do
                local b = liste:Add("DButton")
                b:SetText("")
                b:Dock(TOP)
                b:DockMargin(0, 0, S(6), S(4))
                b:SetTall(S(40))
                b.v = 0
                b.Paint = function(self, w, h)
                    self.v = U.Approche(self.v, self:IsHovered() and 1 or 0, 14)
                    H.Boite(0, 0, w, h, S(10), H.Melange(C.Carte, C.Actif, self.v))
                    H.Rond(S(16), h / 2, S(5), a.d == 1 and C.Doux or c)
                    H.Texte(H.Couper(a.n, P.Gras, w - S(40)), P.Gras, S(30), S(4), C.Texte)
                    H.Texte(H.Couper(a.g .. " · " .. a.m .. (a.v == 1 and " · véhicule" or ""), P.Petit, w - S(40)), P.Petit, S(30), S(4) + LH.Gras + S(1), C.Gris)
                end
                b.DoClick = function()
                    local x, y = positionAgent(a, RealTime())
                    p:Centrer(x, y, 3500)
                    surface.PlaySound("ui/buttonclick.wav")
                end
            end
        end
    end
    -- la liste n'est reconstruite que si la composition change (pas à chaque seconde)
    local empreinte = ""
    hook.Add("LPPolice_Situation", p, function()
        local e = {}
        for _, a in ipairs(D.a) do e[#e + 1] = a.u .. a.p .. a.v .. a.d end
        local s = table.concat(e, ",") .. "|" .. #D.s
        if s ~= empreinte then empreinte = s remplir() end
    end)
    remplir()
end

T.Constructeurs.situation = pageSituation

