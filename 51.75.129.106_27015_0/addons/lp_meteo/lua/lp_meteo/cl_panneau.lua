-- oink.industries
-- lua source: addons/lp_meteo/lua/lp_meteo/cl_panneau.lua
--[[-------------------------------------------------------------------------
    lp_meteo : page « Météo » du panneau staff (lp_moderation) + réglage joueur (menu C)
    Visible avec la permission ULX Config.Acces (superadmin par défaut). Le serveur revérifie tout.
---------------------------------------------------------------------------]]
local H = LPHud
if not H then return end
local cfg = LPMeteo.Config
local E = LPMeteo.Etat
local C = H.Config.Couleurs
local S = H.S
local floor, max, min = math.floor, math.max, math.min
local AMBRE = C.Faim
local OP = { HEURE = 1, FIGER = 2, VITESSE = 3, TEMPS = 4, AUTO = 5, INTENSITE = 7 }

local P, L = {}, {}
local function polices()
    P.Grand  = H.Police("MtGrand", 800, 38)
    P.Titre  = H.Police("MtTitre", 800, 14)
    P.Texte  = H.Police("MtTexte", 600, 12)
    P.Petit  = H.Police("MtPetit", 600, 11)
    P.Bouton = H.Police("MtBouton", 700, 12)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPMeteo.Panneau", polices)

local GLY = { sun = 57720, cloud = 57480, ["cloud-fog"] = 57876, ["cloud-rain"] = 57486, ["cloud-lightning"] = 57484,
              moon = 57630, pause = 57646, play = 57660, clock = 57479, gauge = 57791, auto = 57668 }
local car, pol = {}, {}
for k, v in pairs(GLY) do car[k] = utf8.char(v) end
local function icone(nom, cx, cy, t, c, a)
    local g = car[nom]
    if not g then return end
    t = max(6, floor(t + 0.5))
    if not pol[t] then
        surface.CreateFont("LPMeteo.Ico" .. t, { font = H.Config.PoliceIcones or "LP Icones", size = t, weight = 400, extended = true, antialias = true })
        pol[t] = "LPMeteo.Ico" .. t
    end
    surface.SetFont(pol[t])
    local w, h = surface.GetTextSize(g)
    surface.SetTextColor(c[1], c[2], c[3], a or 255)
    surface.SetTextPos(floor(cx - w / 2 + 0.5), floor(cy - h / 2 + 0.5))
    surface.DrawText(g)
end

local function envoyer(op, ecrire)
    net.Start("LPMeteo.Admin")
        net.WriteUInt(op, 3)
        if ecrire then ecrire() end
    net.SendToServer()
end

local function bouton(parent, x, y, w, h, texte, actif, fn, ico)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetPos(x, y)
    b:SetSize(w, h)
    b.Paint = function(self, bw, bh)
        local on = actif and actif()
        H.Boite(0, 0, bw, bh, S(8), on and C.Actif or (self:IsHovered() and C.Survol or C.Champ))
        if on then H.Boite(S(8), bh - S(3), bw - S(16), S(2), S(1), AMBRE) end
        local tx = bw / 2
        if ico then
            local tw = H.Largeur(texte, P.Bouton)
            local x0 = bw / 2 - (S(16) + S(6) + tw) / 2
            icone(ico, x0 + S(8), bh / 2, S(14), on and AMBRE or C.TexteGris)
            H.Texte(texte, P.Bouton, x0 + S(22), (bh - L.Bouton) / 2, C.Texte)
        else
            H.Texte(texte, P.Bouton, tx, (bh - L.Bouton) / 2, on and C.Texte or C.TexteGris, 255, 1)
        end
    end
    b.DoClick = function() fn() end
    return b
end

local st = { int = 100, duree = 90, glisse = nil }
local VITESSES = { 0.5, 1, 2, 5, 10 }
local FONDUS = { { 5, "5 s" }, { 60, "1 min" }, { 90, "1 min 30" }, { 180, "3 min" } }

local function couleurHeure(h)
    local j = LPMeteo.Jour(h)
    local n = { 11, 20, 40 }
    local d = { 120, 168, 214 }
    local cr = (j > 0 and j < 1) and (1 - math.abs(j * 2 - 1)) or 0
    local c = H.Melange(n, d, j)
    return H.Melange(c, { 214, 136, 88 }, cr * 0.6)
end

local function page(zone)
    local zw, zh = zone:GetSize()
    local pad = S(24)
    local gap = S(16)
    local cw = floor((zw - pad * 2 - gap) / 2)
    local ch = S(330)
    local x1, x2, y0 = pad, pad + cw + gap, S(18)

    ---------------------------------------------------------------- carte « Heure »
    local barX, barY, barW, barH = x1 + S(20), y0 + S(126), cw - S(40), S(30)
    local function heureSouris(mx) return math.Clamp((mx - barX) / barW, 0, 0.9999) * 24 end
    local zoneBarre = vgui.Create("DButton", zone)
    zoneBarre:SetText("")
    zoneBarre:SetPos(barX, barY)
    zoneBarre:SetSize(barW, barH)
    zoneBarre.Paint = function() end
    zoneBarre.OnMousePressed = function(self) st.glisse = heureSouris(select(1, self:CursorPos()) + barX) self:MouseCapture(true) end
    zoneBarre.Think = function(self) if st.glisse then st.glisse = heureSouris(select(1, self:CursorPos()) + barX) end end
    zoneBarre.OnMouseReleased = function(self)
        self:MouseCapture(false)
        if st.glisse then
            local h = st.glisse
            st.glisse = nil
            envoyer(OP.HEURE, function() net.WriteFloat(h) end)
        end
    end

    local by = y0 + S(196)
    bouton(zone, x1 + S(20), by, S(120), S(32), "Figer", function() return E.fige end, function()
        envoyer(OP.FIGER, function() net.WriteBool(not E.fige) end)
    end, "pause")
    local vx = x1 + S(20) + S(130)
    local vw = floor((cw - S(40) - S(130) - S(6) * (#VITESSES - 1)) / #VITESSES)
    for i, v in ipairs(VITESSES) do
        bouton(zone, vx + (i - 1) * (vw + S(6)), by, vw, S(32), "×" .. v, function() return math.abs(E.vit - v) < 0.01 end, function()
            envoyer(OP.VITESSE, function() net.WriteFloat(v) end)
        end)
    end
    local raccourcis = { { 6.5, "Aube" }, { 12, "Midi" }, { 19.8, "Soir" }, { 23.5, "Nuit" } }
    local rw = floor((cw - S(40) - S(6) * 3) / 4)
    for i, r in ipairs(raccourcis) do
        bouton(zone, x1 + S(20) + (i - 1) * (rw + S(6)), by + S(42), rw, S(32), r[2] .. " · " .. LPMeteo.Format(r[1]), nil, function()
            envoyer(OP.HEURE, function() net.WriteFloat(r[1]) end)
        end)
    end

    ---------------------------------------------------------------- carte « Météo »
    local tw = floor((cw - S(40) - S(6) * (#cfg.Temps - 1)) / #cfg.Temps)   -- 1.5.0 : 7 temps (neige, tempête)
    for i, t in ipairs(cfg.Temps) do
        local b = vgui.Create("DButton", zone)
        b:SetText("")
        b:SetPos(x2 + S(20) + (i - 1) * (tw + S(6)), y0 + S(112))
        b:SetSize(tw, S(64))
        b.Paint = function(self, bw, bh)
            local on = E.temps == i
            H.Boite(0, 0, bw, bh, S(10), on and C.Actif or (self:IsHovered() and C.Survol or C.Champ))
            if on then H.Boite(S(10), bh - S(3), bw - S(20), S(2), S(1), AMBRE) end
            icone(t.icone, bw / 2, S(22), S(20), on and AMBRE or C.Texte)
            H.Texte(H.Couper(t.court or t.nom, P.Petit, bw - S(8)), P.Petit, bw / 2, bh - S(10) - L.Petit, on and C.Texte or C.TexteGris, 255, 1)
        end
        b.DoClick = function()
            envoyer(OP.TEMPS, function() net.WriteUInt(i, 3) net.WriteUInt(st.int, 7) net.WriteUInt(st.duree, 9) end)
        end
    end
    local iy = y0 + S(196)
    local iw = floor((cw - S(40) - S(110) - S(6) * 3) / 4)
    for i, v in ipairs({ 25, 50, 75, 100 }) do
        -- 1.3.0 : appliqué tout de suite au temps actuel (avec le fondu choisi) ; sert aussi pour le prochain temps cliqué
        bouton(zone, x2 + S(20) + S(110) + (i - 1) * (iw + S(6)), iy, iw, S(30), v .. " %", function() return floor(E.int * 100 + 0.5) == v end, function()
            st.int = v
            envoyer(OP.INTENSITE, function() net.WriteUInt(v, 7) net.WriteUInt(st.duree, 9) end)
        end)
    end
    local fw = floor((cw - S(40) - S(110) - S(6) * 3) / 4)
    for i, f in ipairs(FONDUS) do
        bouton(zone, x2 + S(20) + S(110) + (i - 1) * (fw + S(6)), iy + S(38), fw, S(30), f[2], function() return st.duree == f[1] end, function() st.duree = f[1] end)
    end
    bouton(zone, x2 + S(20), iy + S(80), cw - S(40), S(34), "Météo automatique", function() return E.auto end, function()
        envoyer(OP.AUTO, function() net.WriteBool(not E.auto) end)
    end, "auto")

    ---------------------------------------------------------------- bas : performances
    local yb = y0 + ch + gap
    bouton(zone, x1 + S(20), yb + S(44), S(230), S(32), "Recharger la lumière (mesure)", nil, function()
        LPMeteo.RechargerLumiere()
    end)

    zone.Paint = function(_, w, h)
        -- Heure
        H.BoiteBord(x1, y0, cw, ch, S(14), C.Carte, C.CarteBord)
        H.Texte("HEURE DU JEU", P.Petit, x1 + S(20), y0 + S(18), C.TexteDoux)
        local hh = st.glisse or LPMeteo.Heure()
        local j = LPMeteo.Jour(hh)
        H.Texte(LPMeteo.Format(hh), P.Grand, x1 + S(20), y0 + S(36), C.Texte)
        icone(j >= 0.5 and "sun" or "moon", x1 + cw - S(40), y0 + S(58), S(26), j >= 0.5 and AMBRE or C.TexteGris)
        local etat = (E.fige and "Figée" or ("Vitesse ×" .. (math.floor(E.vit * 100 + 0.5) / 100))) .. " · journée de " .. (cfg.JourMinutes + cfg.NuitMinutes) .. " min"
        H.Texte(etat, P.Texte, x1 + S(20), y0 + S(36) + L.Grand + S(2), C.TexteGris)
        -- frise 0-24 h
        local n = 48
        for i = 0, n - 1 do
            local c = couleurHeure((i + 0.5) / n * 24)
            H.Rect(barX + i / n * barW, barY, barW / n + 1, barH, c)
        end
        local mx = barX + hh / 24 * barW
        H.Boite(mx - S(2), barY - S(5), S(4), barH + S(10), S(2), C.Texte)
        for _, hl in ipairs({ 0, 6, 12, 18, 24 }) do
            H.Texte(hl .. " h", P.Petit, barX + hl / 24 * barW, barY + barH + S(6), C.TexteDoux, 255, hl == 0 and 0 or (hl == 24 and 2 or 1))
        end
        -- Météo
        H.BoiteBord(x2, y0, cw, ch, S(14), C.Carte, C.CarteBord)
        H.Texte("MÉTÉO", P.Petit, x2 + S(20), y0 + S(18), C.TexteDoux)
        local t = cfg.Temps[E.temps] or cfg.Temps[1]
        icone(t.icone, x2 + S(38), y0 + S(60), S(30), AMBRE)
        H.Texte(t.nom .. " · " .. floor(E.int * 100 + 0.5) .. " %", P.Titre, x2 + S(64), y0 + S(42), C.Texte)
        local sous
        local tt = CurTime()
        if E.tr1 > tt then
            sous = "Transition depuis « " .. LPMeteo.NomTemps(E.prec) .. " » : " .. floor((tt - E.tr0) / max(1, E.tr1 - E.tr0) * 100) .. " %"
        elseif E.auto then
            sous = "Prochain changement automatique dans " .. max(0, math.ceil((E.prochain - tt) / 60)) .. " min"
        else
            sous = "Météo automatique coupée"
        end
        H.Texte(sous, P.Texte, x2 + S(64), y0 + S(42) + L.Titre + S(4), C.TexteGris)
        H.Texte("Intensité", P.Texte, x2 + S(20), y0 + S(196) + (S(30) - L.Texte) / 2, C.TexteGris)
        H.Texte("Fondu", P.Texte, x2 + S(20), y0 + S(196) + S(38) + (S(30) - L.Texte) / 2, C.TexteGris)
        -- bas
        H.BoiteBord(x1, yb, cw * 2 + gap, S(92), S(14), C.Carte, C.CarteBord)
        H.Texte("PERFORMANCES", P.Petit, x1 + S(20), yb + S(16), C.TexteDoux)
        local d = LPMeteo.DerniereLumiere
        local txt = "Lumière de la carte : " .. (cfg.LumiereCarte and ("paliers " .. table.concat(cfg.Paliers, " ")) or "désactivée (teinte seule)")
            .. " · dernier rechargement chez toi : " .. (d and (floor(d + 0.5) .. " ms") or "pas encore")
        H.Texte(txt, P.Texte, x1 + S(270), yb + S(44) + (S(32) - L.Texte) / 2, C.TexteGris)
    end
end

-- enregistrement dans le panneau staff (lp_moderation se charge après lp_meteo)
local function inscrire()
    local M = LPMod and LPMod.Panneau
    if not M then return end
    M.PagesExtra = M.PagesExtra or {}
    local def = { id = "meteo", titre = "Météo", icone = "meteo", acces = cfg.Acces, construire = page }
    for i, p in ipairs(M.PagesExtra) do if p.id == "meteo" then M.PagesExtra[i] = def return end end
    M.PagesExtra[#M.PagesExtra + 1] = def
end
hook.Add("InitPostEntity", "LPMeteo.Panneau", inscrire)
timer.Simple(0, inscrire)
-- la page se redessine seule (Paint) ; un nouvel état suffit
hook.Add("LPMeteo_Etat", "LPMeteo.Panneau", function() end)

---------------------------------------------------------------- joueurs : qualité de la pluie (menu C)
local NOMS = { [0] = "Coupée", [1] = "Basse", [2] = "Normale", [3] = "Haute" }
hook.Add("LPHud_MenuC", "LPMeteo.Qualite", function(items)
    local cv = GetConVar("lp_meteo_qualite")
    if not cv then return end
    items[#items + 1] = {
        label = "Pluie : " .. (NOMS[cv:GetInt()] or "Normale"), icone = "eye",
        fn = function()
            local q = (cv:GetInt() + 1) % 4
            RunConsoleCommand("lp_meteo_qualite", tostring(q))
            H.Notifier("Qualité de la pluie : " .. NOMS[q], 4, 2)
        end,
    }
    -- 1.3.1 : volume des sons de pluie et d'orage (100 → 75 → 50 → 25 → coupé → 100)
    local cvV = GetConVar("lp_meteo_volume")
    if cvV then
        local PALIERS = { 100, 75, 50, 25, 0 }
        local function nomV(v) return v <= 0 and "coupé" or (v .. " %") end
        items[#items + 1] = {
            label = "Son pluie / orage : " .. nomV(math.floor(cvV:GetFloat() + 0.5)), icone = "mute",
            fn = function()
                local v, suivant = math.floor(cvV:GetFloat() + 0.5), 100      -- palier juste en dessous ; coupé → 100 %
                if v > 0 then
                    for _, p in ipairs(PALIERS) do if p < v then suivant = p break end end
                end
                RunConsoleCommand("lp_meteo_volume", tostring(suivant))
                H.Notifier("Son de la pluie et de l'orage : " .. nomV(suivant), 4, 2)
            end,
        }
    end
end)

