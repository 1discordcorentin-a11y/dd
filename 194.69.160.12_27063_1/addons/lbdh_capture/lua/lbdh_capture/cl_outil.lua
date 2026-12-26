-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/cl_outil.lua
--[[ LBDH Capture - client : l'outil des points (admins).

     En main, l'outil montre toutes les zones de la map en 3D, avec leur nom.
       - clic gauche au sol : nouveau point (le drapeau va là), puis on dessine
         sa zone ; R change de forme pendant le tracé ; molette : plafond,
         MAJ + molette : plancher ; clic gauche pour valider ;
       - clic gauche sur un point : il est choisi, ses poignées apparaissent
         (coins, angles, centre, rayon) ; clic sur une poignée pour la déplacer,
         clic à nouveau pour la poser ;
       - clic droit : fiche du point (nom, secteur, camp, temps, effectifs,
         zone, drapeau) ; tout s'enregistre au fil des réglages ;
       - CTRL+Z annuler, CTRL+C / CTRL+V copier la zone d'un point sur un autre.
     Le serveur revérifie tout (sv_outil.lua).

     10/11 : l'affichage à l'écran (titre, barre d'aide, étiquettes des points, poignées) est refait avec les
     primitives de LimuleLib v3, les messages sont des notifications de la lib ; voir « Écran » plus bas. Les
     zones en 3D restent des lignes du moteur (render.DrawLine). ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture
local F = C.Formes

local O = C.Outil or {}
C.Outil = O

local A = { DEMANDER = 1, CREER = 2, REGLER = 3, FORMES = 4, DEPLACER = 5, SUPPRIMER = 6, ANNULER = 7, DONNER = 8, CARTE = 9, BASE = 10 }

local TYPES = {
    { id = "boite",  nom = "Rectangle",        clics = 2 },
    { id = "tourne", nom = "Rectangle tourné", clics = 3 },
    { id = "cercle", nom = "Cercle",           clics = 2 },
    { id = "poly",   nom = "Polygone",         clics = nil },
}
O.TYPES = TYPES

local HAUT_MAT = 330          -- hauteur du mât, pour viser le drapeau
local PAS_HAUTEUR = 25

O.mode = O.mode or "libre"    -- libre | trace | hauteur | deplacer | poignee
O.typeForme = O.typeForme or 1

-- Couleurs des tracés en 3D (lignes dans le monde) ; l'écran, lui, lit celles du thème de la lib.
local OR = Color(210, 160, 50)
local OR_CLAIR = Color(240, 200, 104)
local GRIS = Color(170, 170, 170)
local ROUGE = Color(233, 120, 110)

-- Pixels d'écran pour viser une poignée (rayon de prise autour du viseur).
local function S(v) return math.max(1, math.Round(v * ScrH() / 1080)) end

--[[----------------------------------------------------------------------------
    Réseau
------------------------------------------------------------------------------]]

local function Envoyer(action, fn)
    net.Start("lbdh_capture_outil")
        net.WriteUInt(action, 4)
        if fn then fn() end
    net.SendToServer()
end
O.Envoyer = Envoyer

local function Vec(t) return Vector(t[1], t[2], t[3]) end

-- Points reçus : position en Vector et zone prête pour les tests.
local function PreparerPoints(carte)
    for _, p in ipairs(carte.points or {}) do
        p._pos = Vec(p.pos)
        p._zone = { formes = p.formes or {}, trous = p.trous or {} }
        F.Preparer(p._zone)
    end
end

net.Receive("lbdh_capture_defs", function()
    local n = net.ReadUInt(16)
    local brut = util.Decompress(net.ReadData(n))
    local t = brut and util.JSONToTable(brut)
    if not istable(t) or not istable(t.carte) then return end
    PreparerPoints(t.carte)
    O.carte = t.carte
    O.annulations = t.annulations or 0
    if O.fiche and IsValid(O.fiche.pnl) then O.fiche.Rafraichir() end
end)

-- Message de l'outil (réponse du serveur, forme choisie, copie) : une notification de la lib, qui remplace la
-- précédente ; sans la lib, le chat. `ok` : false = refus, true = fait, absent = simple information.
function O.Message(texte, ok)
    if not texte or texte == "" then return end
    C.Notifier(texte, ok == false and "ERROR" or (ok and "SUCCESS" or "INFO"), 4, "lbdh_capture_outil")
end

net.Receive("lbdh_capture_outil_rep", function()
    local ok, texte, cle = net.ReadBool(), net.ReadString(), net.ReadString()
    -- fiche ouverte : la réponse s'écrit dans son pied, pas besoin de la doubler d'une notification
    if O.fiche and IsValid(O.fiche.pnl) then O.fiche.Statut(texte, ok) else O.Message(texte, ok) end
    if ok and cle ~= "" and O.ouvrirFicheApres then
        O.ouvrirFicheApres = nil
        O.selection = cle
        timer.Simple(0.2, function() if O.actif then O.OuvrirFiche(cle) end end)
    end
end)

function O.Point(cle)
    for _, p in ipairs(O.carte and O.carte.points or {}) do
        if p.cle == cle then return p end
    end
end

local function CampDe(cle)
    local z = C.ZoneParCle and C.ZoneParCle(cle)
    if not z then
        for _, zz in pairs(C.Zones or {}) do if zz.cle == cle then z = zz break end end
    end
    return z and z.owner or nil
end

--[[----------------------------------------------------------------------------
    Visée
------------------------------------------------------------------------------]]

local function Sol()
    local ply = LocalPlayer()
    local eye, dir = ply:EyePos(), ply:GetAimVector()
    local tr = util.TraceLine({
        start = eye, endpos = eye + dir * 32768, mask = MASK_SOLID,
        filter = function(e) return not (e:IsPlayer() or e:GetClass() == "lbdh_capture_drapeau") end,
    })
    return tr.Hit and tr.HitPos or nil, eye, dir
end

-- Distance entre la ligne de visée (o + d t, t >= 0) et le segment [a, b] ;
-- renvoie aussi t (distance le long de la visée).
local function DistRayonSegment(o, d, a, b)
    local u, w = b - a, o - a
    local aa, bb, cc, dd, ee = d:Dot(d), d:Dot(u), u:Dot(u), d:Dot(w), u:Dot(w)
    local den = aa * cc - bb * bb
    local s = den > 1e-6 and math.Clamp((aa * ee - bb * dd) / den, 0, 1) or 0
    local t = math.max(0, (bb * s - dd) / aa)
    s = cc > 1e-6 and math.Clamp((ee + bb * t) / cc, 0, 1) or 0
    return (o + d * t):Distance(a + u * s), t
end

local function PointVise(hit, eye, dir)
    local meilleur, dist = nil, 48
    for _, p in ipairs(O.carte and O.carte.points or {}) do
        local d, t = DistRayonSegment(eye, dir, p._pos, p._pos + Vector(0, 0, HAUT_MAT))
        if t > 0 and d < dist then meilleur, dist = p, d end
    end
    if meilleur or not hit then return meilleur end
    for _, p in ipairs(O.carte and O.carte.points or {}) do
        if F.ZoneTouche(p._zone, hit.x, hit.y, hit.z, 0, 72) then return p end
    end
end

--[[----------------------------------------------------------------------------
    Construction des formes à partir des clics
------------------------------------------------------------------------------]]

local function Hauteurs(clics)
    local lo, hi = math.huge, -math.huge
    for _, c in ipairs(clics) do lo, hi = math.min(lo, c.z), math.max(hi, c.z) end
    return lo - 64, hi + 300
end

-- Forme en cours d'après les clics (et le point visé pour le clic suivant).
function O.FormeDepuisClics(typ, clics, prochain)
    local pts = {}
    for i, c in ipairs(clics) do pts[i] = c end
    if prochain then pts[#pts + 1] = prochain end
    if #pts == 0 then return nil end
    local z0, z1 = Hauteurs(pts)
    if typ == "boite" then
        if #pts < 2 then return nil end
        local f = F.DepuisBoite(pts[1], pts[2])
        f.z0, f.z1 = z0, z1
        return f
    elseif typ == "tourne" then
        if #pts < 2 then return nil end
        local a, b = pts[1], pts[2]
        local dx, dy = b.x - a.x, b.y - a.y
        local l = math.sqrt(dx * dx + dy * dy)
        if l < 1 then return nil end
        local ux, uy = dx / l, dy / l
        local nx, ny = -uy, ux
        local w = 16
        if pts[3] then w = (pts[3].x - a.x) * nx + (pts[3].y - a.y) * ny end
        if math.abs(w) < 16 then w = w < 0 and -16 or 16 end
        return { t = "boite", x = a.x + ux * l / 2 + nx * w / 2, y = a.y + uy * l / 2 + ny * w / 2,
                 a = math.max(8, l / 2), b = math.max(8, math.abs(w) / 2), r = math.deg(math.atan2(uy, ux)) % 360, z0 = z0, z1 = z1 }
    elseif typ == "cercle" then
        if #pts < 2 then return nil end
        local r = math.sqrt((pts[2].x - pts[1].x) ^ 2 + (pts[2].y - pts[1].y) ^ 2)
        return { t = "cercle", x = pts[1].x, y = pts[1].y, r = math.max(8, r), z0 = z0, z1 = z1 }
    else
        if #pts < 3 then return nil end
        local p = {}
        for _, c in ipairs(pts) do p[#p + 1] = c.x p[#p + 1] = c.y end
        return { t = "poly", p = p, z0 = z0, z1 = z1 }
    end
end

--[[----------------------------------------------------------------------------
    Modes
------------------------------------------------------------------------------]]

-- but : "nouveau" | "remplacer" | "morceau" | "trou" ; cle : point visé (sauf nouveau).
function O.Tracer(but, cle, drapeau)
    O.trace = { but = but, cle = cle, drapeau = drapeau, lacet = LocalPlayer():EyeAngles().y, clics = {} }
    O.mode = "trace"
    O.forme = nil
end

local function FinTrace()
    O.trace, O.forme = nil, nil
    O.mode = "libre"
end
O.Annuler = FinTrace

local function Valider()
    local t, f = O.trace, F.Valider(O.forme)
    if not t then FinTrace() return end
    if not f then
        O.Message("Zone trop petite ou trop plate : recommencez.", false)
        O.mode, O.forme = "trace", nil
        t.clics = {}
        return
    end
    if t.but == "nouveau" then
        O.ouvrirFicheApres = true
        Envoyer(A.CREER, function()
            net.WriteVector(t.drapeau)
            net.WriteFloat(t.lacet)
            net.WriteString("")
            F.Ecrire({ f })
            F.Ecrire({})
        end)
    else
        local p = O.Point(t.cle)
        if not p then FinTrace() return end
        local formes, trous = table.Copy(p.formes or {}), table.Copy(p.trous or {})
        if t.but == "remplacer" then formes = { f }
        elseif t.but == "morceau" then formes[#formes + 1] = f
        else trous[#trous + 1] = f end
        Envoyer(A.FORMES, function()
            net.WriteString(t.cle)
            F.Ecrire(formes)
            F.Ecrire(trous)
        end)
    end
    FinTrace()
end

local function ClicTrace(hit)
    local t = O.trace
    local typ = TYPES[O.typeForme]
    if typ.id == "poly" and #t.clics >= 3 then
        local p1 = t.clics[1]
        if math.sqrt((hit.x - p1.x) ^ 2 + (hit.y - p1.y) ^ 2) < 40 then
            O.forme = O.FormeDepuisClics("poly", t.clics)
            O.mode = "hauteur"
            return
        end
    end
    t.clics[#t.clics + 1] = hit
    local fini = typ.clics and #t.clics >= typ.clics or (typ.id == "poly" and #t.clics >= F.MAX_ANGLES)
    if fini then
        O.forme = O.FormeDepuisClics(typ.id, t.clics)
        if O.forme then O.mode = "hauteur" else t.clics = {} end
    end
end

--[[----------------------------------------------------------------------------
    Poignées : coins, angles, centre, rayon du point choisi
------------------------------------------------------------------------------]]

local function PoigneesDe(p)
    local out = {}
    local z = p._pos.z
    local function Ajouter(liste, k, f)
        if f.t == "boite" then
            local c = F.Coins(f)
            for i = 1, 4 do out[#out + 1] = { liste = liste, k = k, genre = "coin", i = i, pos = Vector(c[i * 2 - 1], c[i * 2], z) } end
            out[#out + 1] = { liste = liste, k = k, genre = "centre", pos = Vector(f.x, f.y, z) }
        elseif f.t == "cercle" then
            out[#out + 1] = { liste = liste, k = k, genre = "centre", pos = Vector(f.x, f.y, z) }
            out[#out + 1] = { liste = liste, k = k, genre = "rayon", pos = Vector(f.x + f.r, f.y, z) }
        else
            local cx, cy, n = 0, 0, #f.p / 2
            for i = 1, n do
                out[#out + 1] = { liste = liste, k = k, genre = "angle", i = i, pos = Vector(f.p[i * 2 - 1], f.p[i * 2], z) }
                cx, cy = cx + f.p[i * 2 - 1] / n, cy + f.p[i * 2] / n
            end
            out[#out + 1] = { liste = liste, k = k, genre = "centre", pos = Vector(cx, cy, z) }
        end
    end
    for k, f in ipairs(p.formes or {}) do Ajouter("formes", k, f) end
    for k, f in ipairs(p.trous or {}) do Ajouter("trous", k, f) end
    return out
end

-- Forme modifiée par une poignée posée en (x, y).
function O.AppliquerPoignee(f, h, x, y)
    f = F.Copier(f)
    if h.genre == "centre" then
        local dx, dy = x - h.pos.x, y - h.pos.y
        return F.Deplacer(f, dx, dy, 0)
    elseif h.genre == "rayon" then
        f.r = math.max(8, math.sqrt((x - f.x) ^ 2 + (y - f.y) ^ 2))
    elseif h.genre == "angle" then
        f.p[h.i * 2 - 1], f.p[h.i * 2] = x, y
    elseif h.genre == "coin" then
        -- Le coin opposé reste en place, l'angle de la boîte aussi.
        local c = F.Coins(f)
        local o = (h.i + 1) % 4 + 1
        local ox, oy = c[o * 2 - 1], c[o * 2]
        local ca, sa = math.cos(math.rad(f.r or 0)), math.sin(math.rad(f.r or 0))
        local dx, dy = x - ox, y - oy
        local lx, ly = dx * ca + dy * sa, -dx * sa + dy * ca
        f.a, f.b = math.max(8, math.abs(lx) / 2), math.max(8, math.abs(ly) / 2)
        local mx, my = lx / 2, ly / 2
        f.x, f.y = ox + mx * ca - my * sa, oy + mx * sa + my * ca
    end
    return f
end

local function PoigneeVisee(p)
    local cx, cy = ScrW() / 2, ScrH() / 2
    local meilleure, dist = nil, S(16)
    for _, h in ipairs(PoigneesDe(p)) do
        local s = h.pos:ToScreen()
        if s.visible then
            local d = math.sqrt((s.x - cx) ^ 2 + (s.y - cy) ^ 2)
            if d < dist then meilleure, dist = h, d end
        end
    end
    return meilleure
end

-- Point du plan horizontal z visé (la poignée glisse dans ce plan).
local function DansPlan(eye, dir, z)
    if math.abs(dir.z) < 1e-4 then return nil end
    local t = (z - eye.z) / dir.z
    if t <= 0 or t > 32768 then return nil end
    return eye + dir * t
end

--[[----------------------------------------------------------------------------
    Clics (relayés par l'arme)
------------------------------------------------------------------------------]]

function O.ClicGauche()
    if not O.actif or not O.carte then return end
    local hit, eye, dir = Sol()
    if O.mode == "hauteur" then Valider() return end
    if O.mode == "trace" then
        if hit then ClicTrace(hit) end
        return
    end
    if O.mode == "deplacer" then
        if not hit then return end
        local cle = O.cibleDeplacement
        Envoyer(A.DEPLACER, function()
            net.WriteString(cle)
            net.WriteVector(hit)
            net.WriteFloat(LocalPlayer():EyeAngles().y)
        end)
        O.mode = "libre"
        return
    end
    if O.mode == "poignee" then
        local g = O.poignee
        local p = g and O.Point(g.cle)
        local pos = p and DansPlan(eye, dir, g.h.pos.z)
        if p and pos then
            local formes, trous = table.Copy(p.formes), table.Copy(p.trous or {})
            local liste = g.h.liste == "trous" and trous or formes
            liste[g.h.k] = O.AppliquerPoignee(liste[g.h.k], g.h, pos.x, pos.y)
            Envoyer(A.FORMES, function()
                net.WriteString(g.cle)
                F.Ecrire(formes)
                F.Ecrire(trous)
            end)
        end
        O.poignee = nil
        O.mode = "libre"
        return
    end
    -- Libre : poignée du point choisi, sinon choisir un point, sinon nouveau point.
    local choisi = O.selection and O.Point(O.selection)
    local h = choisi and PoigneeVisee(choisi)
    if h then
        O.poignee = { cle = choisi.cle, h = h }
        O.mode = "poignee"
        return
    end
    local p = PointVise(hit, eye, dir)
    if p then
        O.selection = p.cle
        return
    end
    if hit then
        O.selection = nil
        O.Tracer("nouveau", nil, hit)
        O.Message("Point neuf : dessinez sa zone (R pour changer de forme).")
    end
end

function O.ClicDroit()
    if not O.actif or not O.carte then return end
    if O.mode == "trace" then
        local t = O.trace
        if #t.clics > 0 then table.remove(t.clics) else FinTrace() end
        return
    end
    if O.mode == "hauteur" then
        O.mode = "trace"
        O.trace.clics = {}
        O.forme = nil
        return
    end
    if O.mode ~= "libre" then
        O.mode, O.poignee = "libre", nil
        return
    end
    local hit, eye, dir = Sol()
    local p = PointVise(hit, eye, dir) or (O.selection and O.Point(O.selection))
    if not p then
        O.Message("Visez un drapeau ou une zone pour ouvrir sa fiche.", false)
        return
    end
    O.selection = p.cle
    O.OuvrirFiche(p.cle)
end

--[[----------------------------------------------------------------------------
    Clavier : R, CTRL+Z, CTRL+C, CTRL+V ; molette en mode hauteur
------------------------------------------------------------------------------]]

local enfonce = {}
local function Appui(touche)
    local bas = input.IsKeyDown(touche)
    local avant = enfonce[touche]
    enfonce[touche] = bas
    return bas and not avant
end

hook.Add("Think", "lbdh_capture_outil", function()
    if not O.actif then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or ply:IsTyping() or vgui.CursorVisible() or gui.IsGameUIVisible() then
        for k in pairs(enfonce) do enfonce[k] = true end
        return
    end
    local ctrl = input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)
    if Appui(KEY_R) and not ctrl and (O.mode == "trace" or O.mode == "libre") then
        O.typeForme = O.typeForme % #TYPES + 1
        if O.trace then O.trace.clics = {} end
        O.Message("Forme : " .. TYPES[O.typeForme].nom)
    end
    if Appui(KEY_Z) and ctrl then
        Envoyer(A.ANNULER)
    end
    if Appui(KEY_C) and ctrl then
        local hit, eye, dir = Sol()
        local p = PointVise(hit, eye, dir) or (O.selection and O.Point(O.selection))
        if p then
            O.copie = { formes = table.Copy(p.formes or {}), trous = table.Copy(p.trous or {}), origine = p._pos, nom = p.nom }
            O.Message("Zone de « " .. p.nom .. " » copiée.")
        end
    end
    if Appui(KEY_V) and ctrl and O.copie then
        local hit, eye, dir = Sol()
        local p = PointVise(hit, eye, dir) or (O.selection and O.Point(O.selection))
        if p then
            local d = p._pos - O.copie.origine
            local formes, trous = {}, {}
            for _, f in ipairs(O.copie.formes) do formes[#formes + 1] = F.Deplacer(f, d.x, d.y, d.z) end
            for _, f in ipairs(O.copie.trous) do trous[#trous + 1] = F.Deplacer(f, d.x, d.y, d.z) end
            Envoyer(A.FORMES, function()
                net.WriteString(p.cle)
                F.Ecrire(formes)
                F.Ecrire(trous)
            end)
        end
    end
end)

hook.Add("PlayerBindPress", "lbdh_capture_outil", function(ply, bind, presse)
    if not O.actif or not presse or O.mode ~= "hauteur" or not O.forme then return end
    local sens = string.find(bind, "invprev", 1, true) and 1 or (string.find(bind, "invnext", 1, true) and -1 or nil)
    if not sens then return end
    local f = O.forme
    if input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT) then
        f.z0 = math.min(f.z0 + sens * PAS_HAUTEUR, f.z1 - 32)
    else
        f.z1 = math.max(f.z1 + sens * PAS_HAUTEUR, f.z0 + 32)
    end
    return true
end)

--[[----------------------------------------------------------------------------
    Sortir / ranger l'outil
------------------------------------------------------------------------------]]

function O.Sortir()
    O.actif = true
    O.mode = "libre"
    Envoyer(A.DEMANDER)
end

function O.Ranger()
    O.actif = false
    O.trace, O.forme, O.poignee = nil, nil, nil
    O.mode = "libre"
    if O.FermerFiche then O.FermerFiche() end
end

--[[----------------------------------------------------------------------------
    Dessin 3D des zones
------------------------------------------------------------------------------]]

local function Couleur(camp, a)
    local c = C.CouleurFaction and C.CouleurFaction(camp) or GRIS
    return Color(c.r, c.g, c.b, a)
end

local function DessinerForme(f, sol, col, colFaible, posts)
    local pts = F.Contour(f, 32)
    local n = #pts / 2
    for i = 1, n do
        local j = i % n + 1
        local x0, y0, x1, y1 = pts[i * 2 - 1], pts[i * 2], pts[j * 2 - 1], pts[j * 2]
        render.DrawLine(Vector(x0, y0, sol), Vector(x1, y1, sol), col, false)
        if colFaible then
            render.DrawLine(Vector(x0, y0, f.z0), Vector(x1, y1, f.z0), colFaible, false)
            render.DrawLine(Vector(x0, y0, f.z1), Vector(x1, y1, f.z1), colFaible, false)
        end
    end
    if posts then
        local pas = f.t == "cercle" and 4 or 1
        for i = 1, n, pas do
            render.DrawLine(Vector(pts[i * 2 - 1], pts[i * 2], f.z0), Vector(pts[i * 2 - 1], pts[i * 2], f.z1), colFaible or col, false)
        end
    end
end

local function DessinerPoint(p, col, complet)
    local sol = p._pos.z + 4
    local faible = complet and Color(col.r, col.g, col.b, 70) or nil
    for _, f in ipairs(p.formes or {}) do DessinerForme(f, math.Clamp(sol, f.z0, f.z1), col, faible, complet) end
    for _, f in ipairs(p.trous or {}) do DessinerForme(f, math.Clamp(sol, f.z0, f.z1), ROUGE, complet and Color(233, 120, 110, 70) or nil, complet) end
end

hook.Add("PostDrawTranslucentRenderables", "lbdh_capture_outil", function(_, ciel)
    if ciel or not O.actif or not O.carte then return end
    local hit, eye, dir = Sol()
    O.vise = (O.mode == "libre") and PointVise(hit, eye, dir) or nil
    cam.IgnoreZ(true)
    for _, p in ipairs(O.carte.points) do
        local choisi = p.cle == O.selection or (O.trace and O.trace.cle == p.cle)
        local vise = O.vise and O.vise.cle == p.cle
        local col = (choisi or vise) and OR or Couleur(CampDe(p.cle), 200)
        DessinerPoint(p, col, choisi or vise)
    end
    -- Forme en cours : suit la visée jusqu'au clic suivant.
    if O.mode == "trace" and O.trace then
        local t = O.trace
        local typ = TYPES[O.typeForme]
        local f = hit and O.FormeDepuisClics(typ.id, t.clics, hit)
        if f then DessinerForme(f, hit.z + 4, OR_CLAIR, Color(240, 200, 104, 80), true) end
        for i = 1, #t.clics - 1 do render.DrawLine(t.clics[i], t.clics[i + 1], OR_CLAIR, false) end
        if t.drapeau then render.DrawLine(t.drapeau, t.drapeau + Vector(0, 0, HAUT_MAT), OR_CLAIR, false) end
    elseif O.mode == "hauteur" and O.forme then
        DessinerForme(O.forme, O.forme.z0, OR_CLAIR, Color(240, 200, 104, 120), true)
    elseif O.mode == "poignee" and O.poignee then
        local g = O.poignee
        local p = O.Point(g.cle)
        local pos = p and DansPlan(eye, dir, g.h.pos.z)
        if p and pos then
            local liste = g.h.liste == "trous" and p.trous or p.formes
            local f = liste and liste[g.h.k]
            if f then DessinerForme(O.AppliquerPoignee(f, g.h, pos.x, pos.y), g.h.pos.z, OR_CLAIR, Color(240, 200, 104, 80), true) end
        end
    elseif O.mode == "deplacer" and hit then
        render.DrawLine(hit, hit + Vector(0, 0, HAUT_MAT), OR_CLAIR, false)
    end
    cam.IgnoreZ(false)
end)

--[[----------------------------------------------------------------------------
    Écran : titre, étiquettes, poignées, aide

    Refait le 10/11 avec les primitives de LimuleLib v3 : textes en UI.TextMid (UI.Font 13, 14 et 20, casse
    normale, ombre portée : ils sont posés sur le jeu), touches et pastilles en UI.RoundRect, couleurs lues dans
    UI.Colors au dessin. Les messages (réponse du serveur, forme choisie, copie) sont des notifications de la
    lib. Rien avec cl_drawhud 0 ; sans la lib, le titre seul, en police du jeu.
------------------------------------------------------------------------------]]

-- Touche du clavier ou de la souris : cadre fin, libellé. Renvoie sa largeur.
local function Touche(UI, x, cy, txt, actif)
    local Su, Cl = UI.S, UI.Colors
    local police = UI.Font(13, 600)
    local bw, bh = UI.TextW(txt, police) + Su(14), Su(22)
    local col = actif and Cl.Accent or color_white
    UI.RoundRect(x, cy - bh / 2, bw, bh, Su(5), UI.Alpha(col, 200))
    UI.RoundRect(x + 1, cy - bh / 2 + 1, bw - 2, bh - 2, Su(5) - 1, UI.Alpha(Cl.Bg, 235))
    UI.TextMid(txt, police, x + math.Round(bw / 2), cy, col, TEXT_ALIGN_CENTER)
    return bw
end

-- Barre d'aide en bas de l'écran : liste de { touche, texte, actif }.
local function Aide(UI, items)
    local Su, Cl = UI.S, UI.Colors
    local fTouche, fTexte = UI.Font(13, 600), UI.Font(14, 500)
    local total = 0
    local mesures = {}
    for i, it in ipairs(items) do
        local lw = UI.TextW(it[2], fTexte)
        mesures[i] = lw
        total = total + UI.TextW(it[1], fTouche) + Su(14) + Su(8) + lw + (i < #items and Su(24) or 0)
    end
    local x, cy = math.Round(ScrW() / 2 - total / 2), ScrH() - Su(56)
    for i, it in ipairs(items) do
        x = x + Touche(UI, x, cy, it[1], it[3]) + Su(8)
        C.Texte(UI, it[2], fTexte, x, cy, it[3] and Cl.Accent or color_white)
        x = x + mesures[i] + Su(24)
    end
end

-- En haut à gauche : « Outil des points », ce qu'on est en train de faire, et les étapes d'un tracé.
local function Titre(UI, grand, etapes, faites)
    local Su, Cl = UI.S, UI.Colors
    local x, y = Su(56), Su(56)
    C.Texte(UI, "Outil des points", UI.Font(13, 600), x, y, Cl.Accent)
    C.Texte(UI, grand, UI.Font(20, 700), x, y + Su(24), color_white)
    if etapes then
        for i = 1, etapes do
            UI.RoundRect(x + (i - 1) * Su(54), y + Su(44), Su(46), Su(4), Su(2), i <= faites and Cl.Accent or UI.Alpha(color_white, 70))
        end
    end
end

-- Au-dessus de chaque mât : pastille à la lettre du secteur, nom du point, résumé de la zone du point choisi.
local function Etiquettes(UI)
    local Su, Cl = UI.S, UI.Colors
    local fLettre, fNom, fResume = UI.Font(14, 700), UI.Font(14, 600), UI.Font(13, 500)
    local moi = LocalPlayer():GetPos()
    for _, p in ipairs(O.carte.points) do
        local s = (p._pos + Vector(0, 0, HAUT_MAT + 30)):ToScreen()
        if s.visible then
            local d = moi:Distance(p._pos)
            local a = math.Clamp(255 - (d - 4000) / 30, 70, 255)
            local choisi = p.cle == O.selection or (O.vise and O.vise.cle == p.cle)
            local col = C.CouleurFaction and C.CouleurFaction(CampDe(p.cle)) or GRIS
            local r = Su(14)
            local x, y = math.Round(s.x), math.Round(s.y)
            local cy = y - Su(24)
            if choisi then
                local e = Su(3)
                UI.RoundRect(x - r - e, cy - r - e, (r + e) * 2, (r + e) * 2, r + e, UI.Alpha(Cl.Accent, a))
            end
            UI.RoundRect(x - r, cy - r, r * 2, r * 2, r, UI.Alpha(col, a))
            UI.TextMid(p.secteur and C.Lettre(p.secteur) or "·", fLettre, x, cy, UI.Alpha(color_white, a), TEXT_ALIGN_CENTER)
            C.Texte(UI, tostring(p.nom or ""), fNom, x, y + Su(4), color_white, TEXT_ALIGN_CENTER, a)
            if choisi then
                C.Texte(UI, F.Resume(p._zone), fResume, x, y + Su(24), color_white, TEXT_ALIGN_CENTER, a * 0.8)
            end
        end
    end
end

-- Poignées du point choisi : un rond pour le centre, un carré pour un coin, un angle ou le rayon.
local function Poignees(UI)
    local p = O.selection and O.Point(O.selection)
    if not p or O.mode ~= "libre" then return end
    local Su, Cl = UI.S, UI.Colors
    local visee = PoigneeVisee(p)
    for _, h in ipairs(PoigneesDe(p)) do
        local s = h.pos:ToScreen()
        if s.visible then
            local on = visee and visee.pos == h.pos
            local t = on and Su(9) or Su(6)
            local col = on and color_white or (h.liste == "trous" and Cl.Bad or Cl.Accent)
            local x, y = math.Round(s.x), math.Round(s.y)
            if h.genre == "centre" then
                UI.RoundRect(x - t, y - t, t * 2, t * 2, t, col)
            else
                local e = math.max(2, Su(2))
                UI.RoundRect(x - t, y - t, t * 2, t * 2, Su(3), col)
                UI.RoundRect(x - t + e, y - t + e, (t - e) * 2, (t - e) * 2, Su(2), UI.Alpha(Cl.Bg, 235))
            end
        end
    end
end

-- Sous le viseur : ce que fera le prochain clic.
local function Indication(UI)
    local hit, eye, dir = Sol()
    local txt
    if O.mode == "libre" then
        local p = O.selection and O.Point(O.selection)
        if p and PoigneeVisee(p) then txt = "Clic gauche : attraper la poignée"
        elseif PointVise(hit, eye, dir) then txt = "Clic gauche : choisir · Clic droit : fiche"
        elseif hit then txt = "Clic gauche : nouveau point ici" end
    elseif O.mode == "trace" then
        local typ = TYPES[O.typeForme]
        local n = #O.trace.clics
        if typ.id == "boite" then txt = n == 0 and "Premier coin" or "Coin opposé"
        elseif typ.id == "tourne" then txt = ({ "Début du premier côté", "Fin du premier côté", "Largeur" })[n + 1]
        elseif typ.id == "cercle" then txt = n == 0 and "Centre du cercle" or "Rayon"
        else txt = n < 3 and ("Angle " .. (n + 1)) or ("Angle " .. (n + 1) .. " · ou le premier angle pour fermer") end
    end
    if txt then
        C.Texte(UI, txt, UI.Font(13, 500), math.Round(ScrW() / 2), math.Round(ScrH() / 2) + UI.S(34), color_white,
            TEXT_ALIGN_CENTER, 230)
    end
end

local function TitreDuMode()
    local typ = TYPES[O.typeForme]
    if not O.carte then return "Chargement des points…" end
    if O.mode == "libre" then
        return #O.carte.points .. " point" .. (#O.carte.points > 1 and "s" or "") .. " sur cette map"
    elseif O.mode == "trace" then
        local but = O.trace.but
        return (but == "trou" and "Trou dans la zone" or (but == "morceau" and "Morceau en plus" or "Zone · " .. typ.nom)), 2, 1
    elseif O.mode == "hauteur" then
        return "Hauteur de la zone", 2, 2
    elseif O.mode == "deplacer" then
        return "Déplacer le drapeau"
    end
    return "Corriger la zone"
end

hook.Add("HUDPaint", "lbdh_capture_outil", function()
    if not O.actif or C.HUDCoupe() then return end
    local grand, etapes, faites = TitreDuMode()
    local UI = C.UIv3()
    if not UI then
        -- Sans LimuleLib v3 : le titre seul ; le tracé en 3D et les clics marchent toujours.
        draw.SimpleTextOutlined("Outil des points · " .. grand, "Trebuchet24", 56, 56, color_white,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, color_black)
        return
    end
    Titre(UI, grand, etapes, faites)
    if not O.carte then return end
    Etiquettes(UI)
    Poignees(UI)
    Indication(UI)
    local typ = TYPES[O.typeForme]
    if O.mode == "libre" then
        Aide(UI, { { "Clic G", "Nouveau point / choisir" }, { "Clic D", "Fiche du point" }, { "R", "Forme : " .. typ.nom },
                   { "Ctrl+C", "Copier la zone" }, { "Ctrl+V", "Coller" }, { "Ctrl+Z", "Annuler" } })
    elseif O.mode == "trace" then
        Aide(UI, { { "Clic G", "Poser" }, { "Clic D", #O.trace.clics > 0 and "Retirer le dernier" or "Abandonner" },
                   { "R", "Forme : " .. typ.nom, true }, { "Ctrl+Z", "Annuler" } })
    elseif O.mode == "hauteur" then
        local u = (C.Config.HUD and C.Config.HUD.UnitesParMetre) or 52.49
        local h = O.forme and math.Round((O.forme.z1 - O.forme.z0) / u) or 0
        Aide(UI, { { "Molette", "Plafond · " .. h .. " m", true }, { "Maj", "+ molette : plancher" }, { "Clic G", "Valider" },
                   { "Clic D", "Recommencer" } })
    elseif O.mode == "deplacer" then
        Aide(UI, { { "Clic G", "Poser le drapeau ici", true }, { "Clic D", "Abandonner" } })
    elseif O.mode == "poignee" then
        Aide(UI, { { "Clic G", "Poser la poignée", true }, { "Clic D", "Abandonner" } })
    end
end)

-- L'arme en main fait foi : sortie ou rangée sans passer par Deploy / Holster
-- (solo, mort, changement de job, arme donnée par une commande).
timer.Create("lbdh_capture_outil_garde", 0.3, 0, function()
    local ply = LocalPlayer()
    local arme = IsValid(ply) and ply:GetActiveWeapon()
    local enMain = IsValid(arme) and arme:GetClass() == "lbdh_outil_points"
    if enMain and not O.actif then O.Sortir() elseif not enMain and O.actif then O.Ranger() end
end)

