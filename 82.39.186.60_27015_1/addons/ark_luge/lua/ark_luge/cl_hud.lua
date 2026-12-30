-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/cl_hud.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LE HUD DE LA COURSE : place, écarts, avancée, vitesse, dérapage, compte à rebours. Posé à même l'écran, sans cadre.
-- Les mêmes nombres pour le coureur et pour le spectateur. Le HUD de combat se retire pendant ce temps.

if SERVER then return end

local L = ARK_LUGE
local S, COL = L.S, L.COL
local G, K = L.GLISSE, L.COURSE
local max, min, floor, abs = math.max, math.min, math.floor, math.abs
local GA, DR, CE, HA, BA = TEXT_ALIGN_LEFT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, TEXT_ALIGN_BOTTOM

-- ── Le HUD de combat se retire ──────────────────────────────────────────────
-- Une liste de simples affichages, jamais tout HUDPaint : les effets d'écran (encre, flash, KO) restent.
local CACHES = { "Arkaia_HUD_Figma", "Arkaia_HUD_Custom", "ArkCombat_DrawHUD", "ARK_BuffHUD", "ARK_DrawMovementCD", "ARK_Combo_HUD",
    "ARK_ComboHUD_Draw", "ARK_DrawDurationHUD", "ARK_MISSIONS_DrawTracker", "ARK_Guerre_HUD", "ARK_FlagOps_HUD", "ARK_Accueil_Suivi",
    "ARK_Accueil_Guide", "ARK_Accueil_Invite", "ArkCuisine_Suivi", "ARK_KUNAI_HUD", "ARK_Kenjutsu_AbilityHUD", "Arkaia_ServerLogo" }
local poses, origine = {}, {}
local function Cacher()
    local t = hook.GetTable().HUDPaint
    if not t then return end
    for i = 1, #CACHES do
        local nom = CACHES[i]
        local f = t[nom]
        if f ~= nil and f ~= poses[nom] then
            local function e(...)
                if L.HudAllume then return end
                return f(...)
            end
            origine[nom], poses[nom] = f, e
            t[nom] = e
        end
    end
end
local function Rendre()
    local t = hook.GetTable().HUDPaint
    for nom, e in pairs(poses) do if t and t[nom] == e then t[nom] = origine[nom] end end
    poses, origine = {}, {}
end

-- ── Les lignes du classement, refaites quand les places arrivent ────────────

local lignes, faitesPour, faitesVu, faitesA = {}, nil, nil, 0
local function Ecart(d)
    if abs(d) < 0.05 then return "0,0" end
    return (d < 0 and "-" or "+") .. string.Replace(string.format("%.1f", abs(d)), ".", ",")
end
local function Lignes(vu)
    if faitesPour == L.Rangs and faitesVu == vu and RealTime() - faitesA < 2 then return lignes end
    faitesPour, faitesVu, faitesA = L.Rangs, vu, RealTime()
    local t, moi = {}, nil
    for i, r in ipairs(L.Rangs) do if r.n == vu.n then moi = i end end
    local n = #L.Rangs
    -- huit lignes au plus : le premier, puis ceux qui m'entourent
    local a = moi and max(1, min(moi - 3, n - 7)) or 1
    for i = a, min(n, a + 7) do
        local r = L.Rangs[i]
        t[#t + 1] = { rang = tostring(i), nom = L.NomDe(L.EntDe[r.cle] or 0), moi = i == moi, voisin = moi and abs(i - moi) == 1,
            ecart = i == moi and "" or Ecart(r.re - (moi and L.Rangs[moi].re or 0)), fini = r.fini }
    end
    lignes = t
    return t
end

-- ── Morceaux ────────────────────────────────────────────────────────────────

local function Barre(x, y, w, h, col, a)
    surface.SetDrawColor(col.r, col.g, col.b, a)
    surface.DrawRect(x, y, w, h)
end

local function Place(vu, x, y, a)
    local rang = L.RangDe[vu.n]
    if not rang then return y end
    local dec = 0
    local ch = L.PlaceChange
    if ch and RealTime() - ch[2] < 0.45 then
        local k = 1 - (RealTime() - ch[2]) / 0.45
        dec = S(16) * k * k * ch[1]
    end
    local w = L.Texte(tostring(rang), "ARK_Luge_Place", x, y + dec, COL.BLANC, GA, HA, a)
    L.Texte(rang == 1 and "er" or "e", "ARK_Luge_Moyen", x + w + S(3), y + dec + S(22), COL.BLANC, GA, HA, a)
    L.Texte("sur " .. #L.Rangs, "ARK_Luge_Corps", x + w + S(5), y + S(68), COL.TEXTE, GA, HA, a)
    return y + S(112)
end

local function Classement(vu, x, y, a)
    local h = S(27)
    for _, l in ipairs(Lignes(vu)) do
        local col = l.moi and COL.GLACE_T or (l.voisin and COL.BLANC or COL.TEXTE)
        if l.moi then Barre(x - S(12), y + S(3), S(2), h - S(6), COL.GLACE, 230 * a / 255) end
        L.Texte(l.rang, "ARK_Luge_Chiffre", x + S(18), y, col, DR, HA, a)
        L.Nom(l.nom, "ARK_Luge_Corps", "ARK_Luge_CorpsB", x + S(30), y, col, S(172), a)
        L.Texte(l.fini and "arrivé" or l.ecart, l.fini and "ARK_Luge_Petit" or "ARK_Luge_Chiffre", x + S(262), y, col, DR, HA, a)
        y = y + h
    end
end

-- Le nom du passage où l'on entre, deux secondes et demie sous la ligne d'avance.
local passage, passageA, passageDe = 0, 0, nil
local function Passage(vu, av, cx, y, a)
    local T, k = vu.T, 0
    for i = 1, T.nb - 1 do if T.portes[i].s <= av * T.fin + 1 then k = i end end
    if passageDe ~= vu.cle then passage, passageDe = k, vu.cle end
    if k > passage then passageA = RealTime() end
    passage = k
    local d = RealTime() - passageA
    local nom = k > 0 and T.portes[k].nom
    if not nom or d > 2.5 then return end
    local f = min(1, d / 0.25) * min(1, (2.5 - d) / 0.5)
    L.Texte(string.upper(string.sub(nom, 1, 1)) .. string.sub(nom, 2), "ARK_Luge_Fort", cx, y, COL.BLANC, CE, HA, a * f)
end

local function Avancee(vu, cx, y, a)
    local w = S(560)
    local x = cx - w / 2
    for i = 1, vu.T.nb - 1 do Barre(x + w * vu.T.portes[i].s / vu.T.fin, y - S(3), 1, S(8), COL.BLANC, 70 * a / 255) end
    Barre(x, y, w, S(2), COL.NOIR, 120 * a / 255)
    Barre(x, y, w, S(2), COL.BLANC, 70 * a / 255)
    Barre(x + w - S(2), y - S(6), S(2), S(14), COL.BLANC, 200 * a / 255)
    local moi
    for _, r in ipairs(L.Rangs) do
        local px = x + w * r.av
        if r.n == vu.n then moi = r.av else Barre(px - S(2), y - S(3), S(5), S(8), COL.TEXTE, 150 * a / 255) end
    end
    if moi then
        L.avLisse = Lerp(min(1, RealFrameTime() * 8), L.avLisse or moi, moi)
        local px = x + w * L.avLisse
        Barre(x, y, px - x, S(2), COL.GLACE, 255 * a / 255)
        Barre(px - S(3), y - S(6), S(6), S(14), COL.GLACE, 255 * a / 255)
        Passage(vu, moi, cx, y + S(44), a)
    end
end

local function Vitesse(vu, cx, y, a)
    local v = vu.v and vu.v.vit or 0
    local kmh = tostring(floor(v * L.KMH + 0.5))
    local w = L.Large(kmh, "ARK_Luge_Place")
    L.Texte(kmh, "ARK_Luge_Place", cx, y, COL.BLANC, CE, BA, a)
    L.Texte("km/h", "ARK_Luge_Corps", cx + w / 2 + S(8), y - S(26), COL.TEXTE, GA, BA, a)
    if not vu.moi then return end
    -- le dérapage se charge : deux crans, deux élans
    local st = vu.st
    local bw, bx = S(220), cx - S(110)
    Barre(bx, y, bw, S(3), COL.NOIR, 110 * a / 255)
    Barre(bx, y, bw, S(3), COL.BLANC, 46 * a / 255)
    local cran = bw * G.derape_1 / G.derape_2
    if st.b > 0 then
        Barre(bx, y, bw * min(1, st.b / max(0.1, st.bt)), S(3), COL.OR, a)
    elseif st.d ~= 0 then
        Barre(bx, y, bw * min(1, st.c / G.derape_2), S(3), st.c >= G.derape_1 and COL.OR or COL.GLACE, a)
    end
    Barre(bx + cran, y - S(2), S(1), S(7), COL.BLANC, 170 * a / 255)
    Barre(bx + bw - S(1), y - S(2), S(1), S(7), COL.BLANC, 170 * a / 255)
end

--- Les coureurs d'une course qui n'est pas celle du comptoir.
local function Combien(salle)
    local n = 0
    for _, c in pairs(L.Piste) do if c.salle == salle then n = n + 1 end end
    return n
end

-- ── Les touches, le temps de la grille ──────────────────────────────────────

local AIDE
local function Aide(vu, x, y, a)
    AIDE = AIDE or {
        { L.ToucheDe("+moveleft", "Q") .. "  " .. L.ToucheDe("+moveright", "D"), "tourner" },
        { L.ToucheDe("+forward", "Z"), "pousser, puis se coucher" },
        { L.ToucheDe("+back", "S"), "freiner" },
        { L.ToucheDe("+jump", "ESPACE"), "maintenu dans un virage : déraper, puis lâcher pour l'élan" },
        { L.ToucheDe("+reload", "R"), "revenir à la dernière porte" },
        { L.ToucheDe("+use", "E"), "maintenu : quitter la course" },
    }
    if vu.kart and not AIDE.kart then
        AIDE.kart = true
        table.insert(AIDE, 5, { L.ToucheDe("+jump", "ESPACE"), "juste après l'envol : une figure, et l'élan à l'arrivée" })
        table.insert(AIDE, 6, { L.ToucheDe("+attack", "CLIC"), "se servir de l'objet tiré d'un paquet" })
    end
    local h = S(24)
    for i = #AIDE, 1, -1 do
        local l = AIDE[i]
        L.Touche(l[1], x, y - h, h, a)
        L.Texte(l[2], "ARK_Luge_Corps", x + S(92), y - h / 2 - 1, COL.TEXTE, GA, CE, a)
        y = y - h - S(8)
    end
end

-- ── Le compte à rebours ─────────────────────────────────────────────────────

local dernierBip
local function Compte(vu, cx, cy)
    local r = vu.go - CurTime()
    if r > K.COMPTE or r < -1 then return end
    local n = math.ceil(r)
    if dernierBip ~= n and vu.moi ~= nil then
        dernierBip = n
        surface.PlaySound(n > 0 and "buttons/blip1.wav" or "buttons/bell1.wav")
    end
    local k = n > 0 and r - (n - 1) or 1 + r                 -- 1 au début de la seconde, 0 à la fin
    local a = 255 * min(1, k * 2.4)
    L.Texte(n > 0 and tostring(n) or "Partez", "ARK_Luge_Compte", cx, cy - S(14) * (1 - k), n > 0 and COL.BLANC or COL.OR, CE, CE, a)
    if n > 0 and vu.moi then
        L.Texte("Appuie sur " .. L.ToucheDe("+forward", "Z") .. " juste avant le signal", "ARK_Luge_Moyen", cx, ScrH() - S(96), COL.BLANC, CE, HA, 255)
    end
end

--- Les voiles sombres : le ciel clair et la neige ne mangent plus les chiffres. Jamais un cadre, les bords se fondent.
local MG, MH, MB = Material("vgui/gradient-l"), Material("vgui/gradient-u"), Material("vgui/gradient-d")
local halo
--- Une couche de voile : pleine sur `w` x `h`, fondue ensuite sur `bx` et `by`.
local function Couche(w, h, bx, by, H, bas)
    local y, yb, v0, v1 = 0, h, 0.5, 1
    if bas then y, yb, v0, v1 = H - h, H - h - by, 0, 0.5 end
    surface.DrawRect(0, y, w, h)
    surface.SetMaterial(halo)
    surface.DrawTexturedRectUV(w, y, bx, h, 0.5, 0.5, 1, 0.5)
    surface.DrawTexturedRectUV(0, yb, w, by, 0.5, v0, 0.5, v1)
    surface.DrawTexturedRectUV(w, yb, bx, by, 0.5, v0, 1, v1)
end
--- Un voile posé dans le coin gauche de l'écran, en haut ou en bas, éteint à `w` x `h`. Trois couches de plus en plus
--- larges : une seule laisserait voir où commence son fondu.
local function Coin(w, h, a, bas)
    if halo == nil then
        local m = Material("ark_peche/ui/halo.png", "smooth")
        halo = m and not m:IsError() and m or false
    end
    local H = ScrH()
    surface.SetDrawColor(8, 12, 20, a)
    if not halo then
        surface.SetMaterial(MG)
        surface.DrawTexturedRect(0, bas and H - h or 0, w, h)
        return
    end
    surface.SetDrawColor(8, 12, 20, a * 0.42)
    for k = 1, 3 do
        local p = 0.14 + k * 0.16
        local lw, lh = floor(w * p), floor(h * p)
        Couche(lw, lh, w - lw, h - lh, H, bas)
    end
end
-- `titre` : l'attente sur la grille, avant le compte à rebours. Ensuite, la bande du bas porte la consigne du départ.
local function Voiles(w, h, a, course, moi, titre)
    if course then
        Coin(S(640), S(330) + S(27) * min(8, #L.Rangs), 215 * a / 255)
        surface.SetDrawColor(8, 12, 20, 120 * a / 255)
        surface.SetMaterial(MH)
        surface.DrawTexturedRect(0, 0, w, S(150))
    else
        if titre then Coin(S(640), S(300), 190 * a / 255) end
        if moi then
            Coin(S(1000), S(470), 215 * a / 255, true)
            if titre then return end
        end
    end
    surface.SetMaterial(MB)
    surface.SetDrawColor(8, 12, 20, 190 * a / 255)
    surface.DrawTexturedRect(0, h - S(230), w, S(230))
end

--- Comment le départ a été pris : dit une fois, sous le compte à rebours.
local DEPARTS = { "Bon départ", "Trop tôt, la luge patine" }
local function Depart(vu, cx, cy)
    if not vu.moi then return end
    local t = CurTime() - vu.go
    if t < 0.15 or t > 1.8 then return end
    local txt = DEPARTS[vu.st.dep]
    if txt then L.Texte(txt, "ARK_Luge_Fort", cx, cy + S(112), vu.st.dep == 1 and COL.OR or COL.MUET, CE, HA, 255 * min(1, (1.8 - t) * 2)) end
end

-- ── L'écran ─────────────────────────────────────────────────────────────────

local apparu = 0
local function Dessiner()
    if _G.ARK_ECRAN_VIDE then return end
    local vu, moi = L.Vu()
    if not vu then return end
    Cacher()
    local w, h = ScrW(), ScrH()
    local m = S(40)
    local t = CurTime()
    local a = 255 * min(1, (RealTime() - apparu) / 0.5)
    local course = t >= vu.go
    local podium = L.Podium ~= nil
    if not podium then Voiles(w, h, a, course, moi, vu.go - t > K.COMPTE) end

    if course and #L.Rangs > 0 and not podium then
        local y = Place(vu, m, m, a)
        Classement(vu, m, y, a)
        Avancee(vu, w / 2, m + S(8), a)
        if not vu.fini then
            vu.chrono = t - vu.go
            Vitesse(vu, w / 2, h - m - S(6), a)
        end
        -- course à pouvoirs : arrivé, seul le temps du serveur s'affiche (annonce, podium), celui d'ici a un dixième de retard
        if not (vu.kart and vu.fini) then
            L.Texte(L.Chrono(vu.chrono or 0), "ARK_Luge_Moyen", w / 2, m + S(22), vu.fini and COL.OR or COL.TEXTE, CE, HA, a)
        end
    end
    if not course then
        local r = vu.go - t
        if r > K.COMPTE then
            L.Texte(vu.salle > 0 and vu.T.titre or "Course de luge", "ARK_Luge_Titre", m, m, COL.BLANC, GA, HA, a)
            L.Texte((vu.salle > 0 and Combien(vu.salle) or #L.Etat.inscrits) .. " coureurs" .. (vu.salle == 0 and L.Etat.pot > 0 and (", pot de " .. L.Ryos(L.Etat.pot) .. " ryos") or ""), "ARK_Luge_Fort",
                m, m + S(50), COL.TEXTE, GA, HA, a)
        end
        if moi then Aide(vu, m, h - m, a) end
    end
    if course and vu.kart and not podium then L.DessinerKart(vu, moi, w, h, m, a) end
    Compte(vu, w / 2, h * 0.3)
    Depart(vu, w / 2, h * 0.3)

    if not moi and not podium then
        local nom = L.NomDe(vu.ent)
        local p, n = L.Couper(nom)
        local y = h - m - S(course and not vu.fini and 128 or 52)
        local tw = L.Large(p .. " ", "ARK_Luge_Fort") + L.Large(n, "ARK_Luge_Fort")
        L.Nom(nom, "ARK_Luge_Fort", "ARK_Luge_Fort", w / 2 - tw / 2, y, COL.BLANC, nil, a)
        local x, yk, hk = w - m, h - m - S(24), S(24)
        local function Indice(touche, texte)
            local lt = L.Large(texte, "ARK_Luge_Corps")
            L.Texte(texte, "ARK_Luge_Corps", x - lt, yk + hk / 2 - 1, COL.TEXTE, GA, CE, a)
            local wt = max(hk * 1.1, L.Large(touche, "ARK_Luge_Touche") + S(14))
            L.Touche(touche, x - lt - S(10) - wt, yk, hk, a)
            yk = yk - hk - S(8)
        end
        Indice(L.ToucheDe("+use", "E"), "reprendre la main")
        Indice("CLIC", "coureur suivant")
    end
end

function L.AllumerHud(il)
    if il == (L.HudAllume == true) then return end
    L.HudAllume = il
    if il then
        apparu, dernierBip, L.avLisse, AIDE = RealTime(), nil, nil, nil
        hook.Add("HUDPaint", "ARK_Luge_HUD", Dessiner)
        hook.Add("HUDShouldDraw", "ARK_Luge_HUD", function(nom) if nom == "CHudCrosshair" or nom == "CHudWeaponSelection" then return false end end)
    else
        hook.Remove("HUDPaint", "ARK_Luge_HUD")
        hook.Remove("HUDShouldDraw", "ARK_Luge_HUD")
        Rendre()
    end
end

