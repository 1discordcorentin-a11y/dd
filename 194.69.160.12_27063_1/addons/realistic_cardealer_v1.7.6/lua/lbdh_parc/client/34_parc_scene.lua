-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/client/34_parc_scene.lua
--[[ LBDH : parc automobile, la scène 3D et ses repères, la pilule « Dehors » et le cadre du menu (RCD.ParcMenu), sortis de cl_parc.lua le 11/11 ]]

local P = RCD.Parc
local S = P.S
local I = P.I -- (partagé)
local A = Limule.GetAddon("lbdh_parc") -- messages réseau de la lib (shared/20_reseau.lua)
local E -- (partagé)
I.Lier("E", function(v) E = v end)
local Reconstruire -- (partagé)
I.Lier("Reconstruire", function(v) Reconstruire = v end)
local POINTS, Catalogue, Courant, Sorti, Peignable, CouperMoteur = I.POINTS, I.Catalogue, I.Courant, I.Sorti, I.Peignable, I.CouperMoteur -- (partagé)
local ViderModeles, PiecesDe, ValeurPiece, PieceSuivante = I.ViderModeles, I.PiecesDe, I.ValeurPiece, I.PieceSuivante -- (partagé)
local AncrePiece, CalculerUneAncre, DECOR, ChoisirDecor, CadreDecor = I.AncrePiece, I.CalculerUneAncre, I.DECOR, I.ChoisirDecor, I.CadreDecor -- (partagé)
local Fumees, Projeter, LibererLogoEdit, ViserLogo, RendreVehicule, RendreUneVignette = I.Fumees, I.Projeter, I.LibererLogoEdit, I.ViserLogo, I.RendreVehicule, I.RendreUneVignette -- (partagé)
local DemanderPlafonds, Plein, Choisir, ActionPrincipale, BoutonLib, Liste = I.DemanderPlafonds, I.Plein, I.Choisir, I.ActionPrincipale, I.BoutonLib, I.Liste -- (partagé)
local Pilules = I.Pilules -- (partagé)

--------------------------------------------------------------------------------
-- Scène : fond, véhicule, étiquettes / points, aide (panneau plein cadre, sous le reste)
--------------------------------------------------------------------------------
local function Ease(t) return 1 - (1 - t) ^ 3 end

local function PlacerColonnes(items, gauche, ecart, haut, bas)
    table.sort(items, function(a, b) return a.py < b.py end)
    for k, o in ipairs(items) do o.y = math.max(o.py, haut, k > 1 and items[k - 1].y + ecart or -1e9) end
    for k = #items, 1, -1 do
        local lim = k == #items and bas or items[k + 1].y - ecart
        if items[k].y > lim then items[k].y = lim end
    end
end

-- fil d'un repère : de l'étiquette au coude, puis au point posé sur le véhicule
local function DessinerFil(px, py, x0, y0, coude, actif)
    local UI = Limule.UI
    local C = UI.Colors
    local col = actif and C.Accent or UI.Alpha(C.Accent, 160)
    -- segment droit : rectangle arrondi de la lib ; segment oblique : P.Trait (la lib n'a pas de trait tourné)
    local e = S(2)
    UI.RoundRect(math.min(x0, coude), y0 - e / 2, math.abs(coude - x0), e, e / 2, col)
    P.Trait(coude, y0, px, py, e, col)
    P.Disque(px, py, S(8), C.Accent)
    P.Disque(px, py, S(5), C.Surface1)
end

local function Scene(f)
    local UI = Limule.UI
    local sc = vgui.Create("Panel", f)
    E.scene = sc
    sc:SetPos(0, 0)
    sc:SetSize(f:GetWide(), f:GetTall())
    sc.zones = {}
    sc.Paint = function(s, w, h)
        local C = UI.Colors
        local e = Courant()
        if not e then
            UI.TextMid("Aucun véhicule dans ce parc.", UI.Font(20, 600), w / 2, h / 2, C.Text2, TEXT_ALIGN_CENTER)
            return
        end
        s.zones = {}
        local peinture = E.mode == "peinture" and Peignable(e)
        local etiquettes = E.mode == "fiche" and #e.etiquettes >= 3
        local equipement = E.mode == "equipement" and PiecesDe(e)
        local boite = IsValid(E.boite)
        local decor = E.decor
        local vp
        if decor then
            -- décor : la caméra du rendu couvre tout l'écran, le véhicule est au centre
            E.cx = w / 2
            vp = { x = 0, y = 0, w = w, h = h }
        else
            -- place du véhicule : centre et diamètre, glissés quand la boîte s'ouvre ou se ferme
            local cxV = boite and (S(420) + w - S(480)) / 2 or (S(420) + w - S(40)) / 2
            local dV = boite and S(640) or S(800)
            E.cx = E.cx and Lerp(math.min(1, FrameTime() * 7), E.cx, cxV) or cxV
            E.d = E.d and Lerp(math.min(1, FrameTime() * 7), E.d, dV) or dV
            local demi = math.max(S(200), math.min(E.cx - S(400), w - E.cx))
            vp = { x = math.Round(E.cx - demi), y = S(60), w = math.Round(demi * 2), h = h - S(60) - S(150) }
        end
        E.vp = vp
        local geo0 = E.geo[e.id]
        local rayon = geo0 and (geo0.mx - geo0.mn):Length() * 0.5 or 100
        -- longueur du véhicule le long de son axe (entrée, sortie, échappement)
        local long = geo0 and (math.abs(geo0.avant.x) * (geo0.mx.x - geo0.mn.x) + math.abs(geo0.avant.y) * (geo0.mx.y - geo0.mn.y)) or 200
        -- entrée et sortie. Sans décor : il arrive par la droite, s'en va vers l'avant à gauche.
        -- Avec le décor : il avance depuis le fond jusqu'à sa place, et repart droit devant lui.
        local dx, blend, avance = 0, 1, 0
        if E.sortie then
            local t = math.Clamp((RealTime() - E.sortie) / 0.95, 0, 1)
            dx = (t ^ 2.2) * 3.2
            avance = (t ^ 2.2) * 1.6 * long
            blend = 1 - math.Clamp((t - 0.55) / 0.45, 0, 1)
            -- échappement : bouffées pendant le démarrage, au cul du véhicule
            if decor and geo0 and t < 0.7 and (not E.fumeeT or RealTime() - E.fumeeT > 0.05) then
                E.fumeeT = RealTime()
                E.fumees = E.fumees or {}
                local c = (geo0.mn + geo0.mx) * 0.5
                local cul = Vector(c.x, c.y, geo0.mn.z + (geo0.mx.z - geo0.mn.z) * 0.32) - geo0.avant * (long * 0.48)
                E.fumees[#E.fumees + 1] = { t = RealTime(), pos = cul + geo0.avant * avance + VectorRand() * 6,
                    vent = -geo0.avant * math.Rand(10, 26) + VectorRand() * 8, taille = math.max(30, long * math.Rand(0.12, 0.18)) }
            end
        elseif E.entree then
            local t = math.Clamp((RealTime() - E.entree) / (decor and 0.7 or 0.5), 0, 1)
            dx = -(1 - Ease(t)) * 0.9
            avance = -(1 - Ease(t)) * 0.8 * long
            blend = math.Clamp(t * 2.2, 0, 1)
        end
        -- ouverture : le véhicule finit un tour lent
        local tourne = 0
        if E.ouvre then tourne = -(1 - Ease(math.Clamp((RealTime() - E.ouvre) / 1.8, 0, 1))) * 75 end
        local lacet = E.lacet + tourne + (geo0 and math.deg(math.atan2(geo0.avant.y, geo0.avant.x)) or 0)
        local vue
        if decor then
            vue = { decor = true, fov = E.fovDecor or DECOR.fov, deplacement = geo0 and geo0.avant * avance or Vector(0, 0, 0), zoom = 1, tangage = DECOR.tangage }
        else
            vue = { zoom = vp.w / (0.95 * E.d * E.zoom), tangage = 18, dx = dx * rayon, dy = 0 }
        end
        local cam3, geo = RendreVehicule(e, vp, lacet, vue, blend)
        E.camAvant = cam3
        if decor and cam3 then Fumees(cam3, vue.deplacement) end
        if not cam3 or not geo then return end
        local camLocal = cam3.pos - cam3.centre
        local cote = (Vector(-geo.avant.y, geo.avant.x, 0)):Dot(camLocal) >= 0 and 1 or -1
        -- boîte du véhicule à l'écran (8 coins)
        local x0, x1, y0, y1 = 1e9, -1e9, 1e9, -1e9
        for _, cx in ipairs({ geo.mn.x, geo.mx.x }) do for _, cy in ipairs({ geo.mn.y, geo.mx.y }) do for _, cz in ipairs({ geo.mn.z, geo.mx.z }) do
            local px, py = Projeter(cam3, Vector(cx, cy, cz))
            if px then x0, x1, y0, y1 = math.min(x0, px), math.max(x1, px), math.min(y0, py), math.max(y1, py) end
        end end end
        local milieu = (x0 + x1) / 2
        -- étiquettes de la fiche ou points de peinture
        local items = peinture and POINTS or (etiquettes and e.etiquettes or nil)
        if equipement then
            -- un point par pièce, au centre de la pièce : son choix et son nom ; clic = choix suivant
            items = {}
            for _, pc in ipairs(equipement) do
                local a = AncrePiece(e, pc)
                if a then
                    local v, nomv = ValeurPiece(e, pc), ""
                    for _, c in ipairs(pc.choix) do if c.v == v then nomv = c.nom end end
                    items[#items + 1] = { pos = a, ico = pc.ico, v = nomv, l = pc.nom, pc = pc }
                end
            end
            if #items == 0 then items = nil end
        end
        local fVal, fLib, fPt = UI.Font(20, 600), UI.Font(13, 500), UI.Font(14, 600)
        if items and not E.sortie and blend > 0.6 then
            local haut_p = peinture and S(52) or S(62)
            local Lx = math.max(x0 - S(10), S(430) + S(230))
            local Rx = math.min(x1 + S(10), (boite and w - S(480) or w - S(40)) - S(230))
            local g1, d1 = {}, {}
            for i, it in ipairs(items) do
                -- le nom ne se peint que sur les véhicules à bandeaux (LBDH_Blindes.Plaques), pas sur les légers
                if it.plaque and not (LBDH_Blindes.Plaques and LBDH_Blindes.Plaques[e.vid]) then continue end
                local px, py = Projeter(cam3, it.pos or P.Ancre(geo, it.ou, cote))
                if px then
                    local o = { i = i, it = it, px = px, py = py }
                    -- côté gardé tant que le point ne passe pas nettement de l'autre côté (pas de saut en tournant)
                    local prec = E.cotes[i]
                    local gauche = px < milieu
                    if prec ~= nil and math.abs(px - milieu) < (x1 - x0) * 0.08 then gauche = prec end
                    E.cotes[i] = gauche
                    if gauche then g1[#g1 + 1] = o else d1[#d1 + 1] = o end
                end
            end
            local ecart = haut_p + S(12)
            PlacerColonnes(g1, true, ecart, S(130), h - S(200))
            PlacerColonnes(d1, false, ecart, S(130), h - S(200))
            for _, col in ipairs({ { g1, true }, { d1, false } }) do
                for _, o in ipairs(col[1]) do
                    local gauche = col[2]
                    local actif = peinture and E.pt == o.i
                    -- étiquette : sa largeur d'abord, puis son bord ; au-delà de S(300), la valeur est coupée
                    local lw, val, lib
                    if peinture then
                        lw = UI.TextW(o.it.nom, fPt) + S(16) + S(12) + haut_p
                    else
                        local place = S(300) - S(34) - haut_p
                        val = UI.Ellipsis(o.it.v, fVal, place)
                        lib = UI.Ellipsis(o.it.l, fLib, place)
                        lw = math.max(UI.TextW(val, fVal), UI.TextW(lib, fLib)) + S(20) + S(14) + haut_p
                    end
                    local bord = gauche and math.max(Lx, S(430) + lw) or math.min(Rx, (boite and w - S(480) or w - S(40)) - lw)
                    DessinerFil(o.px, o.py, bord, o.y, gauche and bord + S(26) or bord - S(26), actif)
                    local lx = gauche and bord - lw or bord
                    local ly = o.y - haut_p / 2
                    local survol = s:IsHovered() and (peinture or equipement) and gui.MouseX() >= lx and gui.MouseX() <= lx + lw and gui.MouseY() >= ly and gui.MouseY() <= ly + haut_p
                    local rx = gauche and lx + lw - haut_p / 2 or lx + haut_p / 2
                    -- bulle : bord fin, or au survol ou actif ; icône dorée dans un rond
                    P.Cadre(lx, ly, lw, haut_p, math.floor(haut_p / 2), survol and UI.Mix(C.Surface1, C.Text, 0.05) or C.Surface1, (actif or survol) and C.Accent or C.Line)
                    P.Disque(rx, o.y, haut_p / 2 - S(6), actif and C.Accent or UI.Mix(C.Surface2, C.Accent, 0.18))
                    P.Icone(o.it.ico, rx, o.y, 18, actif and C.OnAccent or C.Accent)
                    if peinture then
                        local tx = gauche and lx + S(16) or lx + haut_p + S(12)
                        UI.TextMid(o.it.nom, fPt, tx, o.y, actif and C.Accent or C.Text)
                        s.zones[#s.zones + 1] = { lx, ly, lw, haut_p, o.i }
                        s.zones[#s.zones + 1] = { o.px - S(12), o.py - S(12), S(24), S(24), o.i }
                    else
                        local tx = gauche and lx + lw - haut_p - S(14) or lx + haut_p + S(14)
                        local al = gauche and TEXT_ALIGN_RIGHT or TEXT_ALIGN_LEFT
                        UI.TextMid(val, fVal, tx, o.y - S(10), C.Text, al)
                        UI.TextMid(lib, fLib, tx, o.y + S(14), C.Text2, al)
                        if equipement then
                            s.zones[#s.zones + 1] = { lx, ly, lw, haut_p, o.i, o.it.pc }
                            s.zones[#s.zones + 1] = { o.px - S(12), o.py - S(12), S(24), S(24), o.i, o.it.pc }
                        end
                    end
                end
            end
        end
        -- nom du véhicule, plafond et moteur, sous le véhicule, sur une pilule opaque (lisible sur le décor)
        local yN = h - S(176)
        local fNom, fInfo = UI.Font(24, 700), UI.Font(14, 500)
        local morceaux = { { (e.fiche and e.fiche.sous) or e.groupe, C.Text2 } }
        local pl = E.plafonds[e.id]
        if pl and pl.max then morceaux[#morceaux + 1] = { "En jeu " .. (pl.en_jeu or 0) .. " / " .. pl.max, (pl.en_jeu or 0) >= pl.max and C.Bad or C.Accent } end
        if Sorti(e) then morceaux[#morceaux + 1] = { "Sorti", C.Accent } end
        local nj = E.enjeu and E.enjeu[e.id]
        if nj and nj > 0 and not (pl and pl.max) then morceaux[#morceaux + 1] = { nj .. " en jeu dans ton camp", C.Accent } end
        if E.son then morceaux[#morceaux + 1] = { "Moteur au ralenti", C.Text2, true } end
        local total, sep = 0, S(24)
        for _, m in ipairs(morceaux) do m.w = UI.TextW(m[1], fInfo) + (m[3] and S(22) or 0) total = total + m.w end
        total = total + sep * (#morceaux - 1)
        local cw = math.max(total, UI.TextW(e.nom, fNom)) + S(48)
        P.Cadre(E.cx - cw / 2, yN - S(26), cw, S(90), S(16), C.Surface1, C.Line)
        UI.TextMid(e.nom, fNom, E.cx, yN, e.acces and C.Text or C.Text2, TEXT_ALIGN_CENTER)
        local xx = E.cx - total / 2
        for k, m in ipairs(morceaux) do
            if m[3] then
                -- voyant : quatre barres qui battent au ralenti
                for b = 0, 3 do
                    local hb = S(4) + S(10) * (0.5 + 0.5 * math.sin(RealTime() * 7 + b * 0.9))
                    UI.Rect(xx + b * S(5), yN + S(36) - hb / 2, S(3), hb, C.Accent)
                end
                UI.TextMid(m[1], fInfo, xx + S(22), yN + S(36), m[2])
            else
                UI.TextMid(m[1], fInfo, xx, yN + S(36), m[2])
            end
            xx = xx + m.w
            if k < #morceaux then P.Disque(xx + sep / 2, yN + S(36), S(2), C.Text3) xx = xx + sep end
        end
        -- aide, composée selon l'état (Entrée rentre un véhicule déjà dehors, rien pour un véhicule d'un autre
        -- poste ; points cliquables en équipement aussi), flèches haut / bas en icônes
        local parts = { { t = "Glisser pour tourner" }, { t = "Molette pour zoomer" } }
        if peinture or equipement then parts[#parts + 1] = { t = "Cliquer un point pour changer" } end
        if e.acces and not E.sortie then
            if Sorti(e) then parts[#parts + 1] = { t = "Entrée : rentrer" }
            elseif not Plein(e) then parts[#parts + 1] = { t = "Entrée : sortir" } end
        end
        if #E.liste > 1 then parts[#parts + 1] = { ico = { "haut", "bas" }, t = "changer de véhicule" } end
        local fA = UI.Font(13, 500)
        local sepA, ti = S(22), S(14)
        local totalA = 0
        for _, pt in ipairs(parts) do
            pt.w = UI.TextW(pt.t, fA) + (pt.ico and (#pt.ico * (ti + S(2)) + S(4)) or 0)
            totalA = totalA + pt.w
        end
        totalA = totalA + sepA * (#parts - 1)
        local aw, ay = totalA + S(40), h - S(30) - S(18)
        P.Cadre(w / 2 - aw / 2, h - S(30) - S(36), aw, S(36), S(18), C.Surface1, C.Line)
        local xa = w / 2 - totalA / 2
        for k, pt in ipairs(parts) do
            local x = xa
            for _, ic in ipairs(pt.ico or {}) do
                P.Icone(ic, x + ti / 2, ay, 14, C.Text2)
                x = x + ti + S(2)
            end
            if pt.ico then x = x + S(4) end
            UI.TextMid(pt.t, fA, x, ay, C.Text2)
            xa = xa + pt.w
            if k < #parts then P.Disque(xa + sepA / 2, ay, S(2), C.Text3) xa = xa + sepA end
        end
    end
    sc.OnMousePressed = function(s, code)
        if code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT then return end
        local mx, my = gui.MouseX(), gui.MouseY()
        if code == MOUSE_LEFT then
            for _, z in ipairs(s.zones) do
                if mx >= z[1] and mx <= z[1] + z[3] and my >= z[2] and my <= z[2] + z[4] then
                    local e = Courant()
                    if z[6] then
                        if e and e.acces then PieceSuivante(e, z[6]) else P.Son("clic") end
                        return
                    end
                    E.pt = E.pt == z[5] and nil or z[5]
                    P.Son(E.pt and "ouvrir" or "fermer")
                    Reconstruire()
                    return
                end
            end
            -- point « Logo » ouvert avec un insigne choisi : le clic gauche le pose sur le véhicule (10/11) ; le clic
            -- droit garde la rotation
            local e, le = Courant(), E.logoEdit
            if E.mode == "peinture" and E.pt == 4 and e and le and le.id == e.id and le.insigne and E.vp then
                ViserLogo(e, mx - E.vp.x, my - E.vp.y)
                return
            end
        end
        E.glisse = mx
        s:MouseCapture(true)
        s:SetCursor("sizewe")
    end
    sc.OnMouseReleased = function(s)
        E.glisse = nil
        s:MouseCapture(false)
        s:SetCursor("arrow")
    end
    sc.OnMouseWheeled = function(_, d)
        -- point « Logo » : Maj + molette = taille, Ctrl + molette = rotation (comme dans l'ancien atelier)
        local le = E.logoEdit
        if E.mode == "peinture" and E.pt == 4 and le and le.insigne and LBDH_Blindes then
            if input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT) then
                local T = LBDH_Blindes.LogoTaille
                le.taille = math.Clamp(le.taille + d * 2, T.min, T.max)
                le.reprojeter = RealTime() + 0.2
                return true
            end
            if input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL) then
                le.rot = ((le.rot + d * 15 + 180) % 360) - 180
                le.reprojeter = RealTime() + 0.2
                return true
            end
        end
        E.zoom = math.Clamp(E.zoom * (d > 0 and 1.1 or 1 / 1.1), 0.75, 1.9)
        return true
    end
    sc.Think = function(s)
        if E.glisse then
            local mx = gui.MouseX()
            E.lacet = E.lacet + (mx - E.glisse) * 0.45
            E.glisse = mx
        end
        if #s.zones > 0 then
            local mx, my = gui.MouseX(), gui.MouseY()
            local main = false
            for _, z in ipairs(s.zones) do
                if mx >= z[1] and mx <= z[1] + z[3] and my >= z[2] and my <= z[2] + z[4] then main = true break end
            end
            if not E.glisse then s:SetCursor(main and "hand" or "arrow") end
        end
    end
end

-- Ton véhicule dehors : distance, état, Rentrer (s'il est assez près du parc) ; pilule sous les onglets
local function Dehors(f)
    local UI = Limule.UI
    local d0 = vgui.Create("Panel", f)
    d0:SetVisible(false)
    local bouton = BoutonLib(d0, 0, S(5), S(10), S(30), "Rentrer", nil, "primary", function()
        local d = E and E.dehors and E.dehors[1]
        if not d then return end
        if not d.proche then P.Son("clic") P.Notifier("Trop loin du parc pour le rentrer d'ici.", 4) return end
        P.Son("retour")
        A.Net.SendToServer("rentrer", { id = d.id })
    end)
    bouton.noClickSound = true
    d0.Paint = function(s, w, h)
        local d = E and E.dehors and E.dehors[1]
        if not d or not s.l1 then return end
        local C = UI.Colors
        P.Cadre(0, 0, w, h, math.floor(h / 2), C.Surface1, C.Line)
        local f13, f13m = UI.Font(13, 600), UI.Font(13, 500)
        local x = S(18)
        UI.TextMid("Dehors", f13, x, h / 2, C.Accent)
        x = x + s.l1
        UI.TextMid(s.nom, f13, x, h / 2, C.Text)
        x = x + s.l2
        UI.TextMid(s.info, f13m, x, h / 2, C.Text2)
        x = x + s.l3
        UI.Pill(x, h / 2 - S(3), S(46), S(6), C.Surface3)
        UI.Pill(x, h / 2 - S(3), math.max(S(6), S(46) * d.sante / 100), S(6), d.sante < 35 and C.Bad or C.Accent)
    end
    -- mis à jour par le Think du cadre : un panneau caché ne reçoit pas le sien
    d0.Maj = function(s)
        local d = E and E.dehors and E.dehors[1]
        if s:IsVisible() ~= (d ~= nil) then s:SetVisible(d ~= nil) end
        if not d then return end
        local v = RCD.ClientTable["vehiclesTable"] and RCD.ClientTable["vehiclesTable"][d.id]
        local f13, f13m = UI.Font(13, 600), UI.Font(13, 500)
        s.nom = (v and v.name or "Véhicule") .. ((#E.dehors > 1) and ("  +" .. (#E.dehors - 1)) or "")
        s.info = "à " .. d.m .. " m · état " .. d.sante .. " %"
        s.l1 = UI.TextW("Dehors", f13) + S(16)
        s.l2 = UI.TextW(s.nom, f13) + S(14)
        s.l3 = UI.TextW(s.info, f13m) + S(10)
        local cle = tostring(d.proche)
        if bouton.cle ~= cle then
            bouton.cle = cle
            local C = UI.Colors
            if d.proche then bouton.colors = nil else bouton:SetColors(C.Surface3, C.Surface3, C.Text2) end
            bouton:SetLabel(d.proche and "Rentrer" or "Trop loin")
        end
        local lb = math.max(bouton:GetWide(), S(90))
        local w = S(18) + s.l1 + s.l2 + s.l3 + S(46) + S(16) + lb + S(6)
        bouton:SetPos(w - S(6) - lb, S(5))
        bouton:SetSize(lb, S(30))
        s:SetSize(w, S(40))
        s:SetPos(math.Round((f:GetWide() - w) / 2), S(80))
    end
    return d0
end

-- Pour l'aperçu sans GMod et le diagnostic : l'état du menu ouvert, le choix d'un véhicule, d'un onglet
function P.Etat() return E end
function P.Choisir(id, sansSon) if E and IsValid(E.frame) then Choisir(id, sansSon) end end
function P.Mode(mode, point)
    if not (E and IsValid(E.frame)) then return end
    E.mode, E.pt, E.cotes = mode, point, {}
    local e = Courant()
    if mode == "peinture" and e and Peignable(e) then LBDH_Blindes.DemanderGarage(e.vid) end
    Reconstruire()
end

-- Fermeture : Échap (hook OnPauseMenuShow), la croix. Échap referme d'abord le point de peinture ouvert.
local function Fermer()
    local f = E and E.frame
    if not IsValid(f) or f.ferme then return end
    f.ferme = true
    P.Son("fermer")
    f:AlphaTo(0, 0.12, 0, function() if IsValid(f) then f:Remove() end end)
end
I.Poser("Fermer", Fermer) -- aussi appelé après une sortie confirmée (Sortir, 24_parc_rendu)

-- Ce que la fenêtre du parc laisse derrière elle (son du moteur, modèles client, crochets) : appelé à sa fermeture,
-- et pour l'ancienne fenêtre quand le parc est rouvert (son OnRemove, différé, ne voit plus son état).
local function Nettoyer(etat)
    hook.Remove("OnPauseMenuShow", "LBDH_Parc")
    timer.Remove("LBDH_Parc_Sortie")
    CouperMoteur(0.2)
    timer.Remove("LBDH_Parc_Plafonds")
    hook.Remove("LBDH_Blindes_Garage", "LBDH_Parc")
    ViderModeles()
    for _, x in ipairs(etat and etat.liste or {}) do
        for _, p in pairs(x.pistesCS or {}) do if IsValid(p) then p:Remove() end end
        for _, ro in ipairs(x.rouesCS or {}) do if IsValid(ro.ent) then ro.ent:Remove() end end
    end
    LibererLogoEdit()
    if LBDH_Blindes and LBDH_Blindes.OublierFormes then LBDH_Blindes.OublierFormes() end
end

function RCD.ParcMenu()
    local UI = P.UI()
    if not UI then P.SansLib() return end
    RCD.LocalPlayer = RCD.LocalPlayer or LocalPlayer()
    RCD.VehiclesList = RCD.VehiclesList or RCD.GetAllVehicles()
    -- catalogue lu avant de toucher à la fenêtre ouverte : vide, rien ne change
    local liste = Catalogue()
    if #liste == 0 then P.Notifier(RCD.GetSentence("carDealerNotConfigured"), 5) return end
    if E and IsValid(E.frame) then Nettoyer(E) end
    if IsValid(RCDMainFrame) then RCDMainFrame:Remove() end
    ViderModeles()
    E = { liste = liste, mode = "fiche", lacet = 0, zoom = 1, plafonds = {}, geo = {}, cotes = {}, decor = ChoisirDecor(), ouvre = RealTime() }
    I.Poser("E", E)
    local f = vgui.Create("EditablePanel")
    RCDMainFrame = f
    E.frame = f
    f:SetSize(ScrW(), ScrH())
    f:SetPos(0, 0)
    f:MakePopup()
    f:SetKeyboardInputEnabled(true)
    f.ouvert = RealTime()
    P.Son("ouvrir")
    f.Paint = function(s, w, h)
        local C = UI.Colors
        local t = math.Clamp((RealTime() - s.ouvert) / 0.3, 0, 1)
        if E and E.decor then
            -- zoom du décor : cadré sur la taille du véhicule (une jeep de près, un char plus large), puis molette ;
            -- calculé ici, avant la scène, pour que l'image et la 3D prennent le même cadre dans la même image
            local e = Courant()
            local g = e and E.geo[e.id]
            local r = g and (g.mx - g.mn):Length() * 0.5 or DECOR.rayon
            local cible = math.Clamp(math.Clamp(DECOR.rayon / math.max(r, 1), 1, 1.7) * E.zoom, 1, 2.2)
            E.zDecor = E.zDecor and Lerp(math.min(1, FrameTime() * 6), E.zDecor, cible) or cible
            local u0, v0, u1, v1, fov = CadreDecor(w, h, E.zDecor)
            E.fovDecor = fov
            surface.SetDrawColor(255, 255, 255, 255 * t)
            surface.SetMaterial(E.decor.mat)
            surface.DrawTexturedRectUV(0, 0, w, h, u0, v0, u1, v1)
        else
            -- sans image de décor : le fond du thème, plein
            surface.SetDrawColor(C.Bg.r, C.Bg.g, C.Bg.b, 255 * t)
            surface.DrawRect(0, 0, w, h)
        end
        RendreUneVignette()
        CalculerUneAncre()
    end
    f.PaintOver = function(s, w, h)
        -- bandeau doré (piste C du 06/11) : le véhicule choisi et son état. Deux bouts arrondis de la lib et le
        -- dégradé de la lib entre eux.
        local C = UI.Colors
        local lp = LocalPlayer()
        local x, y, bw, bh = S(60), S(30), S(358), S(160)
        local ra = S(10)
        local c1, c2 = UI.Mix(C.Surface1, C.Accent, 0.10), UI.Mix(C.Surface3, C.Accent, 0.30)
        UI.RoundRect(x, y, ra * 2, bh, ra, c1)
        UI.RoundRect(x + bw - ra * 2, y, ra * 2, bh, ra, c2)
        UI.HGradient(x + ra, y, bw - ra * 2, bh, c1, c2)
        local fE = UI.Font(13, 600)
        local etq = "Parc automobile"
        local ew = UI.TextW(etq, fE) + S(24)
        UI.Pill(x + S(18), y + S(16), ew, S(26), UI.Mix(C.Surface1, C.Accent, 0.26))
        UI.TextMid(etq, fE, x + S(18) + ew / 2, y + S(29), C.Accent, TEXT_ALIGN_CENTER)
        local e = Courant()
        local fN = UI.Font(24, 700)
        UI.TextMid(UI.Ellipsis(e and e.nom or "", fN, bw - S(72)), fN, x + S(18), y + S(68), C.Text)
        local etat = e and ((e.fiche and e.fiche.sous) or e.groupe) or ""
        local pl = e and E.plafonds and E.plafonds[e.id]
        if pl and pl.max then etat = etat .. "  ·  En jeu " .. (pl.en_jeu or 0) .. " / " .. pl.max end
        local f14, f13 = UI.Font(14, 500), UI.Font(13, 500)
        UI.TextMid(UI.Ellipsis(etat, f14, bw - S(36)), f14, x + S(18), y + S(104), C.Text2)
        UI.TextMid(UI.Ellipsis(lp:Nick() .. "  ·  " .. team.GetName(lp:Team()), f13, bw - S(36)), f13, x + S(18), y + S(132), C.Text3)
        P.Icone("garage", x + bw - S(34), y + S(29), 18, UI.Mix(C.Surface3, C.Accent, 0.55))
    end
    f.OnRemove = function(s)
        -- Remove() est différé : en rouvrant le parc, l'ANCIENNE fenêtre part après la création de la
        -- nouvelle, et effaçait son état (vu sur le test le 29/10)
        if E and E.frame ~= s then return end
        Nettoyer(E)
        E = nil
        I.Poser("E", nil)
    end
    -- Échap : referme le point de peinture ouvert, puis le parc ; le menu du jeu ne s'ouvre pas. L'atelier !camo
    -- ouvert par-dessus, ou une fenêtre de la lib, gardent leur Échap.
    hook.Add("OnPauseMenuShow", "LBDH_Parc", function()
        if not (E and IsValid(E.frame) and E.frame == f) then return end
        if LBDH_Blindes and IsValid(LBDH_Blindes.Fenetre) then return end
        if IsValid(UI.Dialog) then return end
        if E.mode == "peinture" and E.pt then
            E.pt, E.essai = nil, nil
            P.Son("fermer")
            Reconstruire()
        else
            Fermer()
        end
        return false
    end)
    f.Think = function(s)
        if not E or s.ferme then return end
        local atelier = LBDH_Blindes and IsValid(LBDH_Blindes.Fenetre)
        local foc = vgui.GetKeyboardFocus()
        local saisie = IsValid(foc) and foc:GetClassName() == "TextEntry"
        local hautT, basT = input.IsKeyDown(KEY_UP), input.IsKeyDown(KEY_DOWN)
        local entree = input.IsKeyDown(KEY_ENTER) or input.IsKeyDown(KEY_PAD_ENTER)
        if not saisie and not atelier and E then
            if (hautT and not s.hautT) or (basT and not s.basT) then
                local i = 1
                for k, x in ipairs(E.liste) do if x.id == E.sel then i = k end end
                local n = #E.liste
                Choisir(E.liste[(i - 1 + (basT and 1 or -1)) % n + 1].id)
            end
            if entree and not s.entreeT then ActionPrincipale() end
        end
        s.hautT, s.basT, s.entreeT = hautT, basT, entree
        local b = E and E.bandeau
        if IsValid(b) and b.Maj then b:Maj() end
    end

    Scene(f)
    Liste(f)
    Pilules(f)
    P.BoutonFermer(f, f:GetWide() - S(82), S(30), S(42), Fermer)

    hook.Add("LBDH_Blindes_Garage", "LBDH_Parc", function(vid)
        if not E or not IsValid(E.frame) then return end
        local e = Courant()
        -- les tuiles relisent le garage elles-mêmes : on ne reconstruit que l'attente, le nom et le logo
        if e and e.vid == vid and E.mode == "peinture" and (E.boiteAttente or (E.pt ~= 1 and E.pt ~= 2)) then Reconstruire() end
    end)
    DemanderPlafonds()
    timer.Create("LBDH_Parc_Plafonds", 3, 0, function()
        if not E or not IsValid(E.frame) then timer.Remove("LBDH_Parc_Plafonds") return end
        DemanderPlafonds()
    end)
    E.bandeau = Dehors(f)

    -- premier véhicule : le dernier choisi s'il est encore là et permis, sinon le premier permis
    local premier
    local dernier = tonumber(cookie.GetString("lbdh_parc_dernier", ""))
    for _, e in ipairs(E.liste) do if e.id == dernier and e.acces then premier = e end end
    if not premier then for _, e in ipairs(E.liste) do if e.acces then premier = e break end end end
    E.sel = nil
    Choisir((premier or E.liste[1]).id, true)
end

-- L'échelle ou le thème de la lib changent : le parc ouvert se refait (mêmes véhicule et onglet)
local function Refaire()
    if not (E and IsValid(E.frame)) then return end
    local sel, mode, pt = E.sel, E.mode, E.pt
    timer.Simple(0, function()
        if not (E and IsValid(E.frame)) then return end
        cookie.Set("lbdh_parc_dernier", tostring(sel))
        RCD.ParcMenu()
        if E and IsValid(E.frame) then P.Mode(mode, pt) end
    end)
end
hook.Add("Limule.UI.ScaleChanged", "LBDH_Parc", Refaire)
hook.Add("Limule.UI.ThemeChanged", "LBDH_Parc", Refaire)
hook.Add("Limule.LanguageChanged", "LBDH_Parc", Refaire)

