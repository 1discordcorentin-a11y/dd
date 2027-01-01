-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_carte.lua
--[[-------------------------------------------------------------------------
    LP HUD 3.2 : grande carte (touche P par défaut, Config.Carte.Touche).
    Même plan et mêmes couleurs que la minimap (charte Cadran), nord en haut.
      - glisser : déplacer ; molette : zoomer sur le curseur ;
      - double-clic sur la carte ou sur un lieu : itinéraire GPS (cl_gps.lua) ;
      - clic droit : effacer l'itinéraire ; P ou Échap : fermer ;
      - clic molette : poser un repère personnel sous le curseur (ou retirer celui qu'on vise) ;
      - volet de gauche : lieux, repères, interrupteur « minimap », itinéraire en cours (molette : défiler).
    Le joueur garde ses touches de déplacement pendant que la carte est ouverte.
    Rien n'est envoyé au serveur.
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config
local M   = cfg.Minimap or {}
local CC  = cfg.Carte or {}
local S   = H.S
local floor, max, min, abs, sin, cos, rad, sqrt = math.floor, math.max, math.min, math.abs, math.sin, math.cos, math.rad, math.sqrt

if (cfg.Capsule.Style or "capsule") ~= "minimap" then return end

local K = {
    Encre  = { 11, 20, 40 },
    Tuile  = { 19, 30, 54 },
    Filet  = { 34, 48, 77 },
    Survol = { 27, 41, 66 },
    Ivoire = { 243, 239, 227 },
    Gris   = { 155, 164, 185 },
    Or     = { 198, 163, 94 },
    Fond   = { 26, 28, 32 },
    Rouge  = { 229, 72, 77 },
}

local P, L = {}, {}
local function polices()
    P.Titre  = H.Police("CtTitre", 700, 22)
    P.Sous   = H.Police("CtSous", 600, 12)
    P.Ligne  = H.Police("CtLigne", 600, 15)
    P.Petit  = H.Police("CtPetit", 500, 13)
    P.Lieu   = H.Police("CtLieu", 700, 13)
    P.Bouton = H.Police("CtBouton", 700, 13)
    for k, v in pairs(P) do L[k] = H.Hauteur(v) end
end
polices()
hook.Add("LPHud_Echelle", "LPHud.Carte", polices)

local OMBRE = { 0, 0, 0 }
local function texte(t, police, x, y, c, a, aligne)
    H.Texte(t, police, x + 1, y + 1, OMBRE, (a or 255) * 0.6, aligne)
    return H.Texte(t, police, x, y, c, a, aligne)
end
local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["î"] = "Î", ["ï"] = "Ï",
    ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["ç"] = "Ç", ["œ"] = "Œ", ["æ"] = "Æ" }
local function majuscules(t)
    t = string.upper(t)
    return (string.gsub(t, "[\195\197][\128-\191]", ACCENTS))
end

---------------------------------------------------------------- vue
local pan
local vue = { x = 0, y = 0, upp = 14 }
local zone = { x = 0, y = 0, w = 0, h = 0 }       -- partie de l'écran occupée par le plan
local glisse, dernierClic
local survolLieu, survolLigne, survolBouton, survolOption, survolCroix
local defile, defileMax = 0, 0

local function carte() return H.MinimapCarte end

local function uppMax()
    local c = carte()
    if not c then return 40 end
    return c.taille / max(1, min(zone.w, zone.h)) * 1.05
end

local function borner()
    local c = carte()
    vue.upp = math.Clamp(vue.upp, CC.ZoomMin or 2.5, uppMax())
    if not c then return end
    vue.x = math.Clamp(vue.x, c.x0, c.x0 + c.taille)
    vue.y = math.Clamp(vue.y, c.y0, c.y0 + c.taille)
end

local function versEcran(wx, wy)
    return zone.x + zone.w / 2 + (wx - vue.x) / vue.upp, zone.y + zone.h / 2 - (wy - vue.y) / vue.upp
end
local function versMonde(sx, sy)
    return vue.x + (sx - zone.x - zone.w / 2) * vue.upp, vue.y - (sy - zone.y - zone.h / 2) * vue.upp
end

local function dansPlan(wx, wy)
    local c = carte()
    return c and wx >= c.x0 and wx <= c.x0 + c.taille and wy >= c.y0 and wy <= c.y0 + c.taille
end

-- lieu ou repère sous le curseur (le repère passe devant)
local function lieuSous(sx, sy)
    local meilleur, md = nil, S(15) ^ 2
    local reperes = H.Reperes
    if reperes then
        for i = 1, #reperes do
            local r = reperes[i]
            local lx, ly = versEcran(r.x, r.y)
            local d = (lx - sx) ^ 2 + (ly - sy) ^ 2
            if d < md then meilleur, md = r, d end
        end
    end
    if meilleur then return meilleur end
    for _, l in ipairs(M.Lieux or {}) do
        if l.pos then
            local lx, ly = versEcran(l.pos.x, l.pos.y)
            local d = (lx - sx) ^ 2 + (ly - sy) ^ 2
            if d < md then meilleur, md = l, d end
        end
    end
    return meilleur
end

local function allerVers(wx, wy, nom)
    if not H.GPS then return end
    H.GPS.Aller(Vector(wx, wy, 0), nom)
    surface.PlaySound("buttons/lightswitch2.wav")
end

---------------------------------------------------------------- dessin du plan
local fleche, flecheOmbre = {}, {}
local couleurEquipe = { 255, 255, 255 }
local nomsMaj = setmetatable({}, { __mode = "k" })      -- lieu → nom en majuscules (calculé une fois)
local function nomMaj(l)
    local n = nomsMaj[l]
    if not n then n = majuscules(l.nom or "") nomsMaj[l] = n end
    return n
end
local FORME = { { 0, -11 }, { 8, 9 }, { 0, 4 }, { -8, 9 } }
local function poly(dest, cx, cy, ang, ech)
    local c, s = cos(ang), sin(ang)
    for i, v in ipairs(FORME) do
        local x, y = v[1] * ech, v[2] * ech
        local p = dest[i] or {}
        p.x, p.y = cx + x * c - y * s, cy + x * s + y * c
        dest[i] = p
    end
    return dest
end

local function dessinerPlan(ply, a255)
    local c = carte()
    local zx, zy, zw, zh = zone.x, zone.y, zone.w, zone.h
    H.Rect(zx, zy, zw, zh, K.Fond, a255)
    if not c or not H.MinimapTuile then
        H.Texte("Plan indisponible pour " .. game.GetMap(), P.Ligne, zx + zw / 2, zy + zh / 2, K.Gris, a255, 1)
        return
    end
    render.SetScissorRect(zx, zy, zx + zw, zy + zh, true)

    local ts = c.taille / c.grille
    local px = ts / vue.upp
    surface.SetDrawColor(255, 255, 255, a255)
    for ty = 0, c.grille - 1 do
        local _, sy = versEcran(0, c.y0 + c.taille - ty * ts)            -- bord haut de la tuile
        if sy < zy + zh and sy + px > zy then
            for tx = 0, c.grille - 1 do
                local sx = versEcran(c.x0 + tx * ts, 0)
                if sx < zx + zw and sx + px > zx then
                    local m = H.MinimapTuile(tx .. "_" .. ty)
                    if m then
                        surface.SetMaterial(m)
                        surface.DrawTexturedRect(floor(sx), floor(sy), math.ceil(px) + 1, math.ceil(px) + 1)
                    end
                end
            end
        end
    end
    draw.NoTexture()

    -- itinéraire
    local gps = H.GPS
    if gps and gps.Dest then gps.Tracer(versEcran, S(6), a255, zx, zy, zw, zh) end

    -- collègues (même métier, déjà connus du client)
    if IsValid(ply) and CC.Collegues ~= false then
        local equipe = ply:Team()
        local tc = team.GetColor(equipe)
        if tc then couleurEquipe[1], couleurEquipe[2], couleurEquipe[3] = tc.r, tc.g, tc.b end
        for _, o in ipairs(player.GetAll()) do
            if o ~= ply and LPHud.JoueurVisible(o) and o:Team() == equipe and o:Alive() and not o:IsDormant() then
                local op = o:GetPos()
                local sx, sy = versEcran(op.x, op.y)
                H.Rond(sx, sy, S(6), K.Encre, a255)
                H.Rond(sx, sy, S(4), couleurEquipe, a255)
            end
        end
    end

    -- lieux puis repères : marqueur illustré et nom (le nom des lieux disparaît quand on dézoome beaucoup)
    local noms = vue.upp <= (CC.ZoomNoms or 22)
    for passe = 1, 2 do
        local liste = (passe == 1) and (M.Lieux or {}) or (H.Reperes or {})
        for i = 1, #liste do
            local l = liste[i]
            local lp = l.pos
            if lp then
                local sx, sy = versEcran(lp.x, lp.y)
                if sx > zx - S(40) and sx < zx + zw + S(40) and sy > zy - S(40) and sy < zy + zh + S(40) then
                    local actif = (l == survolLieu) or (l == survolLigne)
                    local t = actif and S(44) or S(36)
                    H.DessinerMarqueur(l, sx, sy, t, a255)
                    if noms or actif or passe == 2 then
                        texte(nomMaj(l), P.Lieu, sx, sy + t * 0.42 + S(2), (passe == 2) and K.Or or K.Ivoire, a255, 1)
                    end
                end
            end
        end
    end

    -- destination du GPS
    if gps and gps.Dest then
        local sx, sy = versEcran(gps.Dest.x, gps.Dest.y)
        local pulse = 1 + 0.15 * sin(RealTime() * 4)
        H.Rond(sx, sy, S(11) * pulse, K.Encre, a255)
        H.Rond(sx, sy, S(9) * pulse, K.Or, a255)
        H.Rond(sx, sy, S(4), K.Encre, a255)
        if not gps.Dest.nom then
            texte("DESTINATION" .. (gps.Reste and ("  ·  " .. gps.TexteDistance(gps.Reste)) or ""), P.Lieu, sx, sy + S(16), K.Or, a255, 1)
        end
    end

    -- joueur
    if IsValid(ply) then
        local p = ply:GetPos()
        local sx, sy = versEcran(p.x, p.y)
        local ang = rad(90 - EyeAngles().y)
        local e = S(100) / 100 * 1.25
        draw.NoTexture()
        surface.SetDrawColor(K.Encre[1], K.Encre[2], K.Encre[3], a255)
        surface.DrawPoly(poly(flecheOmbre, sx, sy, ang, e * 1.35))
        surface.SetDrawColor(K.Ivoire[1], K.Ivoire[2], K.Ivoire[3], a255)
        surface.DrawPoly(poly(fleche, sx, sy, ang, e))
    end

    render.SetScissorRect(0, 0, 0, 0, false)

    -- N en haut à droite du plan
    H.Boite(zx + zw - S(54), zy + S(24), S(30), S(22), S(11), K.Encre, a255 * 0.9)
    H.Texte("N", P.Sous, zx + zw - S(39), zy + S(35) - L.Sous / 2, K.Ivoire, a255, 1)
end

---------------------------------------------------------------- volet de gauche : option, lieux, repères, itinéraire, aide
local lignes = {}        -- lignes dessinées (pour la souris) : { lieu, x, y, w, h }
local nbLignes = 0
local bouton, option = {}, {}
local zoneListe = { y1 = 0, y2 = 0 }
local AIDE = { "Double-clic : itinéraire GPS", "Clic molette : poser / retirer un repère", "Clic droit : effacer l'itinéraire", "Glisser : déplacer  ·  Molette : zoom" }

local function ligneLieu(l, x, y, pw, lh, pp, a255, y1, y2)
    if y + lh < y1 or y > y2 then return end                       -- hors de la zone visible de la liste
    local survol = (l == survolLigne) or (l == survolLieu)
    if survol then H.Boite(x - S(10), y, pw - S(36), lh, S(8), K.Survol, a255) end
    H.DessinerMarqueur(l, x + S(10), y + lh / 2, S(30), a255)
    H.Texte(l.nom or "", P.Ligne, x + S(32), y + (lh - L.Ligne) / 2, K.Ivoire, a255)
    local xd = pw - S(28)
    if l.repere then                                                 -- croix pour retirer le repère
        local sur = survol and survolCroix
        H.Icone("cross", pw - S(36), y + lh / 2, S(14), sur and K.Rouge or K.Gris, a255)
        xd = pw - S(52)
    end
    if pp and H.GPS then
        local d = sqrt((l.pos.x - pp.x) ^ 2 + (l.pos.y - pp.y) ^ 2)
        H.Texte(H.GPS.TexteDistance(d), P.Petit, xd, y + (lh - L.Petit) / 2, K.Gris, a255, 2)
    end
    nbLignes = nbLignes + 1
    local e = lignes[nbLignes] or {}
    e.lieu, e.x, e.y, e.w, e.h = l, x - S(10), y, pw - S(36), lh
    lignes[nbLignes] = e
end

local function dessinerVolet(ply, pw, a255)
    local h = ScrH()
    H.Rect(0, 0, pw, h, K.Encre, a255)
    H.Rect(pw, 0, 1, h, K.Filet, a255)
    local x, y = S(28), S(30)
    H.Texte("CARTE", P.Titre, x, y, K.Ivoire, a255)
    y = y + L.Titre + S(4)
    H.Texte("PARIS  ·  " .. (CC.NomTouche or "P") .. " POUR FERMER", P.Sous, x, y, K.Gris, a255)
    y = y + L.Sous + S(16)

    -- interrupteur : minimap affichée sur le HUD
    local oh = S(38)
    local allume = not H.MinimapAffichee or H.MinimapAffichee()
    H.Boite(x - S(10), y, pw - S(36), oh, S(10), survolOption and K.Survol or K.Tuile, a255)
    H.Texte("Minimap sur le HUD", P.Ligne, x + S(4), y + (oh - L.Ligne) / 2, K.Ivoire, a255)
    local iw, ih = S(38), S(20)
    local ix, iy = pw - S(26) - S(10) - iw, y + (oh - ih) / 2
    H.Boite(ix, iy, iw, ih, ih / 2, allume and K.Or or K.Filet, a255)
    H.Rond(allume and (ix + iw - ih / 2) or (ix + ih / 2), iy + ih / 2, ih / 2 - S(3), allume and K.Encre or K.Gris, a255)
    option.x, option.y, option.w, option.h = x - S(10), y, pw - S(36), oh
    y = y + oh + S(16)

    -- bas du volet (fixe) : itinéraire en cours et aide
    local gps = H.GPS
    local hBas = S(24) + #AIDE * (L.Petit + S(4))
    if gps and gps.Dest then hBas = hBas + S(92) + L.Sous + S(8) + S(16) end
    local y1, y2 = y, h - hBas - S(12)
    zoneListe.y1, zoneListe.y2 = y1, y2

    -- liste défilante : lieux puis repères
    nbLignes = 0
    local pp = IsValid(ply) and ply:GetPos() or nil
    local lh = S(36)
    render.SetScissorRect(0, y1, pw, y2, true)
    local yl = y1 - defile
    H.Texte("LIEUX", P.Sous, x, yl, K.Or, a255)
    yl = yl + L.Sous + S(8)
    for _, l in ipairs(M.Lieux or {}) do
        if l.pos then
            ligneLieu(l, x, yl, pw, lh, pp, a255, y1, y2)
            yl = yl + lh + S(2)
        end
    end
    yl = yl + S(14)
    local reperes = H.Reperes or {}
    H.Texte("MES REPÈRES  ·  " .. #reperes .. " / " .. (CC.ReperesMax or 20), P.Sous, x, yl, K.Or, a255)
    yl = yl + L.Sous + S(8)
    if #reperes == 0 then
        H.Texte("Clic molette sur la carte pour en poser un.", P.Petit, x, yl, K.Gris, a255)
        yl = yl + L.Petit + S(6)
    end
    for i = 1, #reperes do
        ligneLieu(reperes[i], x, yl, pw, lh, pp, a255, y1, y2)
        yl = yl + lh + S(2)
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    for i = nbLignes + 1, #lignes do lignes[i] = nil end
    defileMax = max(0, (yl + defile) - y2)
    if defile > defileMax then defile = defileMax end
    if defileMax > 0 then                                            -- ascenseur discret
        local hz = y2 - y1
        local hb = max(S(24), hz * hz / (hz + defileMax))
        H.Boite(pw - S(8), y1 + (hz - hb) * (defile / defileMax), S(3), hb, S(2), K.Filet, a255)
    end

    -- itinéraire en cours
    bouton.x = nil
    local yb = y2 + S(12)
    if gps and gps.Dest then
        H.Texte("ITINÉRAIRE", P.Sous, x, yb, K.Or, a255)
        yb = yb + L.Sous + S(8)
        H.Boite(x - S(10), yb, pw - S(36), S(92), S(10), K.Tuile, a255)
        H.Texte(gps.Dest.nom or "Point sur la carte", P.Ligne, x + S(4), yb + S(12), K.Ivoire, a255)
        local etat = gps.Reste and gps.TexteDistance(gps.Reste) or "Calcul…"
        if gps.Direct then etat = etat .. "  ·  à vol d'oiseau" end
        H.Texte(etat, P.Petit, x + S(4), yb + S(12) + L.Ligne + S(2), K.Gris, a255)
        local bw, bh = pw - S(36) - S(28), S(28)
        local bx, by = x + S(4), yb + S(92) - bh - S(10)
        H.Boite(bx, by, bw, bh, S(8), survolBouton and K.Rouge or K.Filet, a255)
        H.Texte("EFFACER L'ITINÉRAIRE", P.Bouton, bx + bw / 2, by + (bh - L.Bouton) / 2, K.Ivoire, a255, 1)
        bouton.x, bouton.y, bouton.w, bouton.h = bx, by, bw, bh
    end

    local ya = h - S(24) - #AIDE * (L.Petit + S(4))
    for i = 1, #AIDE do
        H.Texte(AIDE[i], P.Petit, x, ya, K.Gris, a255)
        ya = ya + L.Petit + S(4)
    end
end

---------------------------------------------------------------- panneau
local function fermer()
    if IsValid(pan) then pan:Remove() end
    pan, glisse = nil, nil
end

local function ouvrir()
    if IsValid(pan) then return end
    local ply = LocalPlayer()
    pan = vgui.Create("EditablePanel")
    pan:SetPos(0, 0)
    pan:SetSize(ScrW(), ScrH())
    pan:MakePopup()
    pan:SetKeyboardInputEnabled(false)       -- le joueur garde ses touches (déplacement, chat, micro)
    pan:SetAlpha(0)
    pan:AlphaTo(255, 0.12, 0)

    local pw = S(320)
    zone.x, zone.y, zone.w, zone.h = pw + 1, 0, ScrW() - pw - 1, ScrH()
    local p = IsValid(ply) and ply:GetPos() or Vector(0, 0, 0)
    vue.x, vue.y, vue.upp = p.x, p.y, CC.ZoomOuverture or 14
    borner()
    survolLieu, survolLigne, survolBouton, survolOption, survolCroix, dernierClic = nil, nil, false, false, false, nil

    function pan:Paint(w, h)
        local a255 = 255
        dessinerPlan(LocalPlayer(), a255)
        dessinerVolet(LocalPlayer(), pw, a255)
    end

    function pan:Think()
        local mx, my = self:CursorPos()
        if glisse then
            if not input.IsMouseDown(MOUSE_LEFT) then
                glisse = nil
                self:MouseCapture(false)
            else
                vue.x = glisse.vx - (mx - glisse.mx) * vue.upp
                vue.y = glisse.vy + (my - glisse.my) * vue.upp
                borner()
                if abs(mx - glisse.mx) + abs(my - glisse.my) > S(6) then glisse.bouge = true end
            end
        end
        survolLigne, survolLieu, survolBouton, survolOption, survolCroix = nil, nil, false, false, false
        if mx < pw then
            if my >= zoneListe.y1 and my <= zoneListe.y2 then
                for i = 1, #lignes do
                    local l = lignes[i]
                    if mx >= l.x and mx <= l.x + l.w and my >= l.y and my <= l.y + l.h then
                        survolLigne = l.lieu
                        survolCroix = l.lieu.repere == true and mx >= pw - S(48)
                        break
                    end
                end
            end
            survolBouton = bouton.x ~= nil and mx >= bouton.x and mx <= bouton.x + bouton.w and my >= bouton.y and my <= bouton.y + bouton.h
            survolOption = option.x ~= nil and mx >= option.x and mx <= option.x + option.w and my >= option.y and my <= option.y + option.h
        elseif not glisse then
            survolLieu = lieuSous(mx, my)
        end
        self:SetCursor((survolLigne or survolLieu or survolBouton or survolOption) and "hand" or (glisse and "sizeall" or "arrow"))
    end

    function pan:OnMousePressed(code)
        local mx, my = self:CursorPos()
        if code == MOUSE_RIGHT then
            if H.GPS and H.GPS.Dest then H.GPS.Effacer() end
            return
        end
        if code == MOUSE_MIDDLE then
            -- repère personnel : retire celui qu'on vise, sinon en pose un sous le curseur
            if mx < pw or not H.RepereAjouter then return end
            local vise = lieuSous(mx, my)
            if vise and vise.repere then
                H.RepereRetirer(vise)
                surface.PlaySound("buttons/lightswitch2.wav")
                return
            end
            local wx, wy = versMonde(mx, my)
            if not dansPlan(wx, wy) then return end
            local r, raison = H.RepereAjouter(wx, wy)
            if r then surface.PlaySound("buttons/button15.wav")
            elseif H.Notifier then H.Notifier(raison or "Repère impossible ici.", 1, 4) end
            return
        end
        if code ~= MOUSE_LEFT then return end
        local t = RealTime()
        local double = dernierClic and (t - dernierClic.t) < 0.35 and abs(mx - dernierClic.x) + abs(my - dernierClic.y) < S(10)
        dernierClic = double and nil or { t = t, x = mx, y = my }

        if mx < pw then
            if survolOption then
                if H.MinimapBasculer then H.MinimapBasculer() end
                surface.PlaySound("buttons/lightswitch2.wav")
                dernierClic = nil
            elseif survolBouton then
                if H.GPS then H.GPS.Effacer() end
            elseif survolLigne then
                local l = survolLigne
                if l.repere and survolCroix then
                    H.RepereRetirer(l)
                    dernierClic = nil
                elseif double then
                    allerVers(l.pos.x, l.pos.y, l.nom)
                else
                    vue.x, vue.y = l.pos.x, l.pos.y
                    vue.upp = min(vue.upp, 8)
                    borner()
                end
            end
            return
        end

        if double then
            local l = lieuSous(mx, my)
            if l then
                allerVers(l.pos.x, l.pos.y, l.nom)
            else
                local wx, wy = versMonde(mx, my)
                if dansPlan(wx, wy) then allerVers(wx, wy, nil) end
            end
            return
        end
        glisse = { mx = mx, my = my, vx = vue.x, vy = vue.y }
        self:MouseCapture(true)
    end

    function pan:OnMouseWheeled(delta)
        local mx, my = self:CursorPos()
        if mx < pw then                                   -- volet : la molette fait défiler la liste
            defile = math.Clamp(defile - delta * S(48), 0, defileMax)
            return true
        end
        local wx, wy = versMonde(mx, my)
        vue.upp = vue.upp * (0.85 ^ delta)
        borner()
        -- le point sous le curseur reste sous le curseur
        vue.x = wx - (mx - zone.x - zone.w / 2) * vue.upp
        vue.y = wy + (my - zone.y - zone.h / 2) * vue.upp
        borner()
        if glisse then glisse = { mx = mx, my = my, vx = vue.x, vy = vue.y, bouge = true } end
        return true
    end

    function pan:OnRemove() glisse = nil end
end

function H.CarteOuverte() return IsValid(pan) end
function H.CarteBasculer() if IsValid(pan) then fermer() else ouvrir() end end
concommand.Add("lp_carte", H.CarteBasculer)

---------------------------------------------------------------- touche (appui simple) et Échap
local enfoncee = false
hook.Add("Think", "LPHud.CarteTouche", function()
    local touche = CC.Touche
    if not touche then return end
    local bas = input.IsKeyDown(touche)
    if bas == enfoncee then return end
    enfoncee = bas
    if not bas then return end
    if IsValid(pan) then fermer() return end
    -- pas pendant la saisie (chat, console, champ de texte), ni dans le menu du jeu
    if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
    if IsValid(vgui.GetKeyboardFocus()) then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or ply:IsTyping() then return end
    ouvrir()
end)

hook.Add("OnPauseMenuShow", "LPHud.Carte", function()
    if IsValid(pan) then
        fermer()
        return false       -- Échap ferme la carte sans ouvrir le menu du jeu
    end
end)

hook.Add("OnScreenSizeChanged", "LPHud.Carte", function() if IsValid(pan) then fermer() end end)

