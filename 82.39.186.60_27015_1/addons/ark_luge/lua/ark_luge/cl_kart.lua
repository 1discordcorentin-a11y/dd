-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/cl_kart.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LE MODE À POUVOIRS À L'ÉCRAN : les cases, les objets lancés ou posés, ce que chacun tient, les coups. Le serveur dit ce
-- qui s'est passé (sv_kart.lua) ; le mouvement est refait ici, à la même heure que la luge du joueur.
-- Rien n'existe tant qu'on ne court ni ne regarde une course de ce mode.

if SERVER then return end

local L = ARK_LUGE
local K, O, EV = L.KART, L.OBJET, L.KART_EV
local S, COL = L.S, L.COL
local max, min, abs, floor, sin = math.max, math.min, math.abs, math.floor, math.sin
local GA, DR, CE, HA, BA = TEXT_ALIGN_LEFT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, TEXT_ALIGN_BOTTOM

local montre                                    -- la course montrée
local Q = {}                                    -- [course] = { cases, objets }
local function De(salle)
    Q[salle] = Q[salle] or { cases = {}, objets = {} }
    return Q[salle]
end

--- L'heure où vit la luge du joueur, en avance sur ce qu'il voit des autres ; pour un spectateur, celle du serveur.
local function Heure()
    local moi = L.Moi()
    if moi and moi.tc then return moi.tc + min(0.3, RealTime() - moi.tcR) end
    return CurTime()
end

-- ── Les sons : ceux du jeu, tous enregistrés ────────────────────────────────

local SONS = {
    case = { "physics/cardboard/cardboard_box_break1.wav", "physics/cardboard/cardboard_box_break2.wav", "physics/cardboard/cardboard_box_break3.wav" },
    pret = { "ambient/misc/brass_bell_e.wav" },
    tire = { "ambient/misc/brass_bell_c.wav" },
    lance = { "weapons/slam/throw.wav" },
    file = { "physics/nearmiss/whoosh_large1.wav", "physics/nearmiss/whoosh_large4.wav" },
    neige = { "player/footsteps/snow1.wav", "player/footsteps/snow3.wav", "player/footsteps/snow5.wav" },
    glace = { "physics/glass/glass_sheet_step1.wav", "physics/glass/glass_sheet_step3.wav" },
    casse = { "physics/glass/glass_sheet_break1.wav", "physics/glass/glass_sheet_break2.wav", "physics/glass/glass_sheet_break3.wav" },
    vent = { "ambient/wind/wind_hit1.wav", "ambient/wind/wind_hit2.wav" },
    grelots = { "ambient/misc/brass_bell_f.wav", "ambient/misc/brass_bell_d.wav" },
}
local function Son(quoi, ou, niveau, ton, vol)
    local l = SONS[quoi]
    sound.Play(l[math.random(#l)], ou, niveau or 72, ton or 100, vol or 0.8)
end
-- La première fois qu'un son part, l'image se bloque 30 ms, le temps de le charger. util.PrecacheSound n'y change rien
-- (mesuré) : seul un vrai départ le charge. Chacun part donc une fois à volume 0, sur la grille.
local A_CHARGER = { "buttons/blip1.wav", "buttons/bell1.wav", "ambient/wind/wind_hit1.wav", "ambient/wind/wind_hit2.wav" }
for i = 1, 3 do A_CHARGER[#A_CHARGER + 1] = "physics/wood/wood_crate_impact_soft" .. i .. ".wav" end
for i = 1, 7 do A_CHARGER[#A_CHARGER + 1] = "physics/cardboard/cardboard_box_impact_soft" .. i .. ".wav" end
for _, l in pairs(SONS) do for _, f in ipairs(l) do A_CHARGER[#A_CHARGER + 1] = f end end
for i = 2, 6, 2 do A_CHARGER[#A_CHARGER + 1] = "player/footsteps/snow" .. i .. ".wav" end

-- ── Les modèles : un de chaque, dessiné autant de fois qu'il faut ───────────

local M = "models/slayn/arkaia/arkaia_"
local BOULE = "models/hunter/misc/sphere025x025.mdl"
local MODELES = {
    case1 = { M .. "noel_paquet_cube_grand_2/arkaia_noel_paquet_cube_grand_2.mdl", 1.5 },
    case2 = { M .. "noel_paquet_cube_grand_3/arkaia_noel_paquet_cube_grand_3.mdl", 1.5 },
    tasse = { M .. "noel_tasse/arkaia_noel_tasse.mdl", 2.6 },
    boule = { BOULE, 2 },
    shuriken = { M .. "arme_shuriken/arkaia_arme_shuriken.mdl", 1.1, 25 },     -- la boîte de ce modèle est fausse : rayon mesuré
    cadeau = { M .. "noel_cadeau/arkaia_noel_cadeau.mdl", 1.2 },
    cristal = { M .. "zero/arkaia_zero_cristal_a.mdl", 0.3 },
    renne = { M .. "avent_renne/arkaia_avent_renne.mdl", 1.45 },
}
local MODELE_DE = { [O.CHOCOLAT] = "tasse", [O.BOULE] = "boule", [O.SHURIKEN] = "shuriken", [O.CADEAU] = "cadeau", [O.BOUCLIER] = "cristal", [O.ATTELAGE] = "renne" }
local poses, cadres = {}, {}                    -- [nom] = le modèle ; son centre et son rayon, à l'échelle 1 de MODELES

local matNeige, matGlace, matPlaque
local function Matieres()
    matNeige = matNeige or CreateMaterial("ark_luge_boule_1", "VertexLitGeneric", { ["$basetexture"] = "slayn/arkaia/arkaia_noel/sol_neige" })
    matGlace = matGlace or CreateMaterial("ark_luge_verglas_1", "UnlitGeneric", { ["$basetexture"] = "slayn/arkaia/arkaia_noel/glace_lac",
        ["$translucent"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
end

local function Modele(nom)
    local m = poses[nom]
    if IsValid(m) then return m end
    if m == false then return nil end
    local d = MODELES[nom]
    -- file.Exists, pas util.IsValidModel : chez le joueur, un modèle que le serveur n'a pas annoncé y est toujours refusé
    m = file.Exists(d[1], "GAME") and ClientsideModel(d[1], RENDERGROUP_OPAQUE) or nil
    if not IsValid(m) then poses[nom] = false return nil end
    m:SetNoDraw(true)
    m:SetModelScale(d[2], 0)
    if nom == "boule" then m:SetMaterial("!ark_luge_boule_1") end
    if nom == "shuriken" then m:SetMaterial("slayn/arkaia/arkaia_festival_noel/fn_glace") end
    if nom == "renne" then m:ResetSequence(m:LookupSequence("run")) end
    poses[nom] = m
    local a, b = m:GetModelRenderBounds()
    local c = (a + b) * 0.5 * d[2]
    cadres[nom] = { x = c.x, y = c.y, z = c.z, r = (d[3] or max(1, (b - a):Length() * 0.5)) * d[2] }
    return m
end

local pos, ang = Vector(), Angle()
local function Dessiner(nom, x, y, z, p, l, r, echelle)
    local m = Modele(nom)
    if not m then return end
    pos:SetUnpacked(x, y, z)
    ang:SetUnpacked(p, l, r)
    m:SetPos(pos)
    m:SetAngles(ang)
    if echelle then m:SetModelScale(MODELES[nom][2] * echelle, 0) end
    m:SetupBones()
    m:DrawModel()
    if echelle then m:SetModelScale(MODELES[nom][2], 0) end
end

-- ── Les plaques d'élan : des flèches peintes sur la neige, comme sur une vraie piste ──

local rt
local function Peindre()
    rt = rt or GetRenderTargetEx("ark_luge_plaque_2", 512, 1024, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
    render.PushRenderTarget(rt)
    render.OverrideAlphaWriteEnable(true, true)
    render.Clear(0, 0, 0, 0)
    cam.Start2D()
    draw.NoTexture()
    local c = COL.OR
    for i = 0, 2 do
        local y, k = 72 + i * 320, 4
        surface.SetDrawColor(c.r, c.g, c.b, 235 - i * 45)
        surface.DrawPoly({ { x = 64 * k, y = y }, { x = 118 * k, y = y + 44 * k }, { x = 118 * k, y = y + 74 * k }, { x = 64 * k, y = y + 30 * k } })
        surface.DrawPoly({ { x = 64 * k, y = y }, { x = 64 * k, y = y + 30 * k }, { x = 10 * k, y = y + 74 * k }, { x = 10 * k, y = y + 44 * k } })
    end
    cam.End2D()
    render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
    matPlaque = matPlaque or CreateMaterial("ark_luge_plaque_mat_2", "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$translucent"] = 1,
        ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
    matPlaque:SetTexture("$basetexture", rt)
end

local plaques, plaquesDe = {}, nil
local function Mailler(T)
    for _, p in ipairs(plaques) do p.maille:Destroy() end
    plaques, plaquesDe = {}, T
    if not T then return end
    for _, p in ipairs(L.KartPiste(T).plaques) do
        local NX, NY, t = 8, 4, {}
        local function Coin(i, j)
            local a, b = (i / NX * 2 - 1) * K.PLAQUE_LONG, (j / NY * 2 - 1) * K.PLAQUE_LARGE
            local x, y = p.x + p.dx * a + p.dy * b, p.y + p.dy * a - p.dx * b
            t[#t + 1] = { pos = Vector(x, y, L.SolSous(T, x, y, p.z) + 1.6), u = j / NY, v = 1 - i / NX, color = color_white }
        end
        for i = 0, NX - 1 do
            for j = 0, NY - 1 do
                Coin(i, j) Coin(i + 1, j) Coin(i + 1, j + 1)
                Coin(i, j) Coin(i + 1, j + 1) Coin(i, j + 1)
            end
        end
        local m = Mesh(matPlaque)
        m:BuildFromTriangles(t)
        plaques[#plaques + 1] = { maille = m, s = p.s }
    end
end

--- La lumière qu'il fait ici, pour ce qui n'est pas éclairé par le jeu : rien ne brille la nuit.
local jour, jourPlaque, jourA = Vector(1, 1, 1), Vector(1, 1, 1), 0
local function Jour(o)
    local t = RealTime()
    if t < jourA then return end
    jourA = t + 0.5
    local l, k = render.ComputeLighting(o + Vector(0, 0, 40), Vector(0, 0, 1)), 1 / 2.2
    jour:SetUnpacked(min(1, l.x ^ k), min(1, l.y ^ k), min(1, l.z ^ k))
    -- la peinture reste lisible la nuit : on vise ces flèches de loin
    jourPlaque:SetUnpacked(max(0.62, jour.x), max(0.62, jour.y), max(0.62, jour.z))
    matPlaque:SetVector("$color2", jourPlaque)
    matGlace:SetVector("$color2", jour)
end

-- ── Le verglas : une flaque qui suit la neige ───────────────────────────────

local BORDS = 14
local function Flaque(o, T)
    local x, y, z, dx, dy, _, i = L.PointA(T, o.s)
    x, y = x + T.rx[i] * o.e, y + T.ry[i] * o.e
    o.bords = {}
    for k = 0, BORDS do
        local a = k / BORDS * math.pi * 2
        local r = 1 + 0.16 * sin(a * 3 + o.s) + 0.1 * sin(a * 5 + o.e)
        local px, py = math.cos(a) * 74 * r, sin(a) * 62 * r
        local bx, by = x + dx * px + T.rx[i] * py, y + dy * px + T.ry[i] * py
        o.bords[k] = Vector(bx, by, L.SolSous(T, bx, by, z) + 1.8)
    end
    o.centre = Vector(x, y, L.SolSous(T, x, y, z) + 2.4)
end
local function DessinerFlaque(o)
    render.SetMaterial(matGlace)
    mesh.Begin(MATERIAL_TRIANGLES, BORDS)
    local c = o.centre
    for k = 0, BORDS - 1 do
        local a, b = o.bords[k], o.bords[k + 1]
        mesh.Position(c) mesh.TexCoord(0, c.x / 420, c.y / 420) mesh.Color(255, 255, 255, 245) mesh.AdvanceVertex()
        mesh.Position(a) mesh.TexCoord(0, a.x / 420, a.y / 420) mesh.Color(255, 255, 255, 150) mesh.AdvanceVertex()
        mesh.Position(b) mesh.TexCoord(0, b.x / 420, b.y / 420) mesh.Color(255, 255, 255, 150) mesh.AdvanceVertex()
    end
    mesh.End()
end

-- ── Où est un objet ─────────────────────────────────────────────────────────

local td = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY, output = {} }
--- La hauteur de la neige, ou celle du tracé au-dessus d'une crevasse.
local function Neige(T, x, y, z)
    td.start:SetUnpacked(x, y, z + 120)
    td.endpos:SetUnpacked(x, y, z - 160)
    td.filter = L.TraceDeLaPiste(T)
    td.mask = T.props and MASK_SOLID or MASK_SOLID_BRUSHONLY
    util.TraceLine(td)
    local zs = td.output.Hit and td.output.HitPos.z or z
    local zr = L.Rampe(T, x, y)
    return zr and max(zr - L.RAMPE_CREUX, zs) or zs
end

local function Placer(o, T, t, dt)
    if o.v > 0 then
        o.s = o.s0 + o.v * max(0, t - o.t0)
        local c = o.cible and L.Piste[o.cible]
        if c and c.ply and IsValid(c.ply) and not c.ply:IsDormant() then
            local g = c.ply:GetPos()
            local _, _, ec = L.Projeter(T, g.x, g.y, g.z)
            o.e = o.e + max(-K.SUIVRE * dt, min(K.SUIVRE * dt, ec - o.e))
        end
    end
    local x, y, z, _, _, _, i = L.PointA(T, min(o.s, T.fin))
    x, y = x + T.rx[i] * o.e, y + T.ry[i] * o.e
    o.x, o.y, o.z = x, y, Neige(T, x, y, z)
end

local function Objets(q, T, t, dt)
    for cle, o in pairs(q.objets) do
        if o.meurt and RealTime() > o.meurt then
            q.objets[cle] = nil
        elseif o.id == O.VERGLAS then
            if not o.centre then Flaque(o, T) end
            DessinerFlaque(o)
        elseif o.id == O.CADEAU then
            if not o.x then Placer(o, T, t, dt) end
            local h = abs(sin(RealTime() * 5 + o.s)) * 5
            Dessiner("cadeau", o.x, o.y, o.z + 11 + h, 4 * sin(RealTime() * 10), o.s % 360, 6 * sin(RealTime() * 7))
        else
            Placer(o, T, t, dt)
            local r = o.s % 100000
            if o.id == O.BOULE then
                Dessiner("boule", o.x, o.y, o.z + 14, r * 2.6 % 360, 0, 0)
                if L.Gerbe and (o.gerbe or 0) < RealTime() then
                    o.gerbe = RealTime() + 0.03
                    L.Gerbe(Vector(o.x, o.y, o.z + 6), VectorRand() * 40 + Vector(0, 0, 40), 0.7, 6, 0.5)
                end
            else
                Dessiner("shuriken", o.x, o.y, o.z + 24, 0, RealTime() * 1100 % 360, 14)
            end
        end
    end
end

-- ── Autour des luges : bouclier, renne, objet en main ───────────────────────

local CORDE, CORDE_COL = Material("cable/rope"), Color(150, 60, 48)
local a1, a2 = Vector(), Vector()
local function Autour(c, t)
    local v = c.v
    if not v or not c.pres then return end
    local o, w = v.pos, v.ang
    local av, dr, h = w:Forward(), w:Right(), w:Up()
    if (c.attele or 0) > t then
        local m = Modele("renne")
        if m then
            local d = 118
            local x, y = o.x + av.x * d, o.y + av.y * d
            local z = v.sol and Neige(c.T, x, y, o.z + av.z * d) or o.z + av.z * d
            m:SetCycle(RealTime() * max(0.8, v.vit / 700) % 1)
            Dessiner("renne", x, y, z + 1, w.p, w.y, 0)
            render.SetMaterial(CORDE)
            for i = -1, 1, 2 do
                a1:SetUnpacked(o.x + av.x * 30 + dr.x * 12 * i, o.y + av.y * 30 + dr.y * 12 * i, o.z + av.z * 30 + 10)
                a2:SetUnpacked(x - av.x * 8 + dr.x * 9 * i, y - av.y * 8 + dr.y * 9 * i, z + 34)
                render.DrawBeam(a1, a2, 1.6, 0, 5, CORDE_COL)
            end
            if (c.grelot or 0) < RealTime() then
                c.grelot = RealTime() + 0.24
                Son("neige", o, 74, 120, 0.7)
                c.tinte = not c.tinte
                if c.tinte then Son("grelots", o, 74, 175, 0.35) end
            end
        end
    elseif (c.abri or 0) > t then
        local fin = min(1, (c.abri - t) / 0.4)
        for i = 0, 4 do
            local a = RealTime() * 2.1 + i * math.pi * 0.4
            local x, y = math.cos(a) * 46, sin(a) * 40
            Dessiner("cristal", o.x + av.x * x + dr.x * y, o.y + av.y * x + dr.y * y, o.z + av.z * x + dr.z * y + 14 + 3 * sin(RealTime() * 4 + i),
                0, math.deg(a), 10, fin)
        end
    end
    local d, reste = L.KartTenu(c, c.st)
    if d and not c.fini and t >= d.dispo and c.dist < 1600 * 1600 then
        local nom = MODELE_DE[L.OBJETS[d.id].comme or d.id]
        if nom and nom ~= "renne" and nom ~= "cristal" and Modele(nom) then
            local k = 9 / cadres[nom].r                       -- tous de la même taille, posés derrière lui
            for i = 1, reste do
                local q = (i - (reste + 1) / 2) * 15
                Dessiner(nom, o.x - av.x * 30 + dr.x * q + h.x * 17, o.y - av.y * 30 + dr.y * q + h.y * 17, o.z - av.z * 30 + dr.z * q + h.z * 17,
                    nom == "shuriken" and -70 or 0, w.y + (nom == "shuriken" and 0 or 90), 0, k)
            end
        end
    end
end

-- ── Les cases ───────────────────────────────────────────────────────────────

local function Cases(q, T, s)
    local P, t, rt = L.KartPiste(T), CurTime(), RealTime()
    local bob = rt * 2.2
    for r = 1, #P.rangs do
        local g = P.rangs[r]
        if g.s > s - 500 and g.s < s + 11000 then
            for i = g.de, g.a do
                local d = t - (q.cases[i] or 0)
                if d > 0 and not ((q.crues or {})[i] or 0 > rt) then
                    local b = P.cases[i]
                    Dessiner(i % 2 == 0 and "case1" or "case2", b.x, b.y, b.z + K.HAUTEUR + 4 * sin(bob + i), 14, (rt * 55 + i * 40) % 360, 0,
                        d < 0.25 and d * 4 or nil)
                end
            end
        end
    end
end

--- Le papier vole, la caisse claque.
local PAPIERS = { Color(206, 38, 42), Color(28, 122, 52), Color(240, 240, 236), Color(232, 168, 72) }
local emetteur
local function Crever(b, vel)
    local o = Vector(b.x, b.y, b.z + K.HAUTEUR)
    if EyePos():DistToSqr(o) > 3200 * 3200 then return end
    Son("case", o, 76, math.random(104, 118), 0.5)
    if not IsValid(emetteur) then emetteur = ParticleEmitter(o) end
    if not emetteur then return end
    emetteur:SetPos(o)
    for _ = 1, 22 do
        local g = emetteur:Add("vgui/white", o + VectorRand() * 14)
        if g then
            local c = PAPIERS[math.random(#PAPIERS)]
            g:SetVelocity(VectorRand() * 190 + (vel or vector_origin) * 0.45 + Vector(0, 0, 130))
            g:SetDieTime(math.Rand(0.5, 1.1))
            g:SetStartAlpha(255)
            g:SetEndAlpha(255)
            local z = math.Rand(1.6, 3.6)
            g:SetStartSize(z)
            g:SetEndSize(z)
            g:SetStartLength(z * math.Rand(1, 3))
            g:SetEndLength(z * math.Rand(1, 3))
            g:SetRoll(math.Rand(0, 360))
            g:SetRollDelta(math.Rand(-9, 9))
            g:SetAirResistance(140)
            g:SetGravity(Vector(0, 0, -420))
            g:SetColor(c.r * jour.x, c.g * jour.y, c.b * jour.z)
        end
    end
end

local function Neiger(o, n, force)
    if not L.Gerbe then return end
    for _ = 1, n do L.Gerbe(o + VectorRand() * 12, VectorRand() * force + Vector(0, 0, force * 0.7), 1, 8, 0.8) end
end

-- ── Ce que le serveur raconte ───────────────────────────────────────────────

local annonces = {}                             -- ce que lit le joueur : { texte, couleur, heure }
local function Annoncer(texte, col) table.insert(annonces, 1, { texte, col or COL.BLANC, RealTime() }) annonces[4] = nil end

local LIRE = {
    [EV.CASE] = function(q, T, cle)
        local i, n = net.ReadUInt(8), net.ReadUInt(6)
        q.cases[i] = CurTime() + K.RETOUR
        local b = T and L.KartPiste(T).cases[i]
        if not b or n == 0 or (q.crues or {})[i] then return end
        local c = L.Piste[cle + n]
        Crever(b, c and IsValid(c.ply) and c.ply:GetVelocity())
    end,
    [EV.DON] = function(_, _, cle)
        local n, id, charges, seq, dispo = net.ReadUInt(6), net.ReadUInt(4), net.ReadUInt(2), net.ReadUInt(8), net.ReadFloat()
        local c = L.Piste[cle + n]
        if c then c.don, c.recu = { id = id, charges = charges, seq = seq, dispo = dispo }, RealTime() c.servis = 0 end
    end,
    [EV.SERVI] = function(_, _, cle)
        local n, id = net.ReadUInt(6), net.ReadUInt(4)
        local c = L.Piste[cle + n]
        if not c then return end
        if id == O.ATTELAGE then c.attele = CurTime() + L.OBJETS[id].elan end
        if c == L.Moi() then
            c.servis, c.confirme = (c.servis or 0) + 1, RealTime()
            return                                -- déjà vu et entendu, à la touche
        end
        if c.don then
            c.don.charges = c.don.charges - 1
            if c.don.charges <= 0 then c.don = nil end
        end
        if L.KartServi then L.KartServi(c, id) end
    end,
    [EV.OBJET] = function(q, _, cle)
        local n, id, de = net.ReadUInt(6), net.ReadUInt(4), net.ReadUInt(6)
        local s, e, t0, v, cible = net.ReadFloat(), net.ReadInt(12), net.ReadFloat(), net.ReadUInt(12), net.ReadUInt(6)
        q.objets[n] = { id = id, s = s, s0 = s, e = e, t0 = t0, v = v, cible = cible > 0 and cle + cible or nil }
        local moi = L.Moi()
        if moi and moi.cle == cle + de then q.objets[0] = nil end
        local vu = L.Vu()
        if id == O.SHURIKEN and vu and vu.cle == cle + cible then vu.vise = CurTime() + 5 vu.viseO = n end
    end,
    [EV.FIN] = function(q)
        local n, choc = net.ReadUInt(6), net.ReadBool()
        local o = q.objets[n]
        q.objets[n] = nil
        local vu = L.Vu()
        if vu and vu.viseO == n then vu.vise, vu.viseO = nil, nil end
        if not o or not choc then return end
        local p = o.centre or o.x and Vector(o.x, o.y, o.z + 14)
        if not p or EyePos():DistToSqr(p) > 3200 * 3200 then return end
        if o.id == O.CADEAU then Crever({ x = p.x, y = p.y, z = p.z - K.HAUTEUR }) Neiger(p, 18, 260)
        elseif o.id == O.VERGLAS then Son("glace", p, 74, 90)
        elseif o.id == O.SHURIKEN then Son("casse", p, 74, 130, 0.6) Neiger(p, 8, 150)
        else Son("neige", p, 80, 70, 1) Neiger(p, 16, 200) end
    end,
    [EV.COUP] = function(_, _, cle)
        local n, k, t0, t1, de, id = net.ReadUInt(6), net.ReadUInt(2), net.ReadFloat(), net.ReadFloat(), net.ReadUInt(6), net.ReadUInt(4)
        local c = L.Piste[cle + n]
        if not c then return end
        c.fx = { k = k, t0 = t0, t1 = t1 }
        c.coup = { k, RealTime(), t1 - t0 }
        local moi, vu = L.Moi(), L.Vu()
        if c == moi and L.Trembler and k ~= L.EFFET.BOURRASQUE then L.Trembler(0.75) end
        if vu and c == vu then
            local par = de > 0 and de ~= n and L.NomDe(L.EntDe[cle + de] or 0)
            Annoncer(L.OBJETS[id] and (L.OBJETS[id].nom .. (par and " de " .. par or "")) or "Touché", COL.BLANC)
        elseif vu and vu.cle == cle + de then
            Annoncer("Touché : " .. L.NomDe(L.EntDe[cle + n] or 0), COL.GLACE_T)
        end
        if IsValid(c.ply) and not c.ply:IsDormant() then
            if k == L.EFFET.BOURRASQUE then if c == vu then Son("vent", c.ply:GetPos(), 70, 110, 0.5) end else c.ply:EmitSound("physics/wood/wood_crate_impact_soft" .. math.random(3) .. ".wav", 78, 88, 0.6, CHAN_AUTO) end
        end
    end,
    [EV.ABRI] = function(_, _, cle)
        local c, t = L.Piste[cle + net.ReadUInt(6)], net.ReadFloat()
        if c then
            c.abri = t
            if IsValid(c.ply) and (c.attele or 0) < CurTime() then Son("glace", c.ply:GetPos(), 72, 130) end
        end
    end,
    [EV.BRISE] = function(_, _, cle)
        local c = L.Piste[cle + net.ReadUInt(6)]
        if not c then return end
        c.abri = 0
        if IsValid(c.ply) then
            Son("casse", c.ply:GetPos(), 76, 100, 0.5)
            Neiger(c.ply:GetPos() + Vector(0, 0, 24), 12, 210)
        end
        if c == L.Vu() then Annoncer("Bouclier brisé", COL.GLACE_T) end
    end,
    [EV.FIGURE] = function(_, _, cle)
        local c = L.Piste[cle + net.ReadUInt(6)]
        if c and c ~= L.Moi() then c.figure = RealTime() end
    end,
}

net.Receive(L.NET.kart, function()
    local salle = net.ReadUInt(3)
    local q, course = De(salle), L.Courses[salle]
    for _ = 1, net.ReadUInt(5) do LIRE[net.ReadUInt(4)](q, course and course.T, salle * 64) end
end)

-- ── Se servir ───────────────────────────────────────────────────────────────

--- Quelqu'un se sert de son objet : ce qu'on entend, ce qu'on voit partir.
function L.KartServi(c, id)
    if not IsValid(c.ply) then return end
    local o = c.ply:GetPos()
    if id == O.BOULE then Son("lance", o, 74, 92)
    elseif id == O.SHURIKEN then Son("file", o, 78, 110)
    elseif id == O.VERGLAS then Son("glace", o, 74, 80)
    elseif id == O.CADEAU then Son("lance", o, 72, 76)
    elseif id == O.BOURRASQUE then Son("vent", o, 80, 96, 0.6) Neiger(o + Vector(0, 0, 30), 20, 380) end
end

--- Le joueur vient de cliquer : tout part à l'instant, sans attendre le serveur. (Appelé par la conduite, cl_luge.lua.)
function L.KartServiLocal(c, id)
    id = L.OBJETS[id].comme or id
    c.servi = nil
    c.demande = RealTime()
    if id == O.ATTELAGE then c.attele = CurTime() + L.OBJETS[id].elan end
    L.KartServi(c, id)
    if id == O.BOULE or id == O.SHURIKEN then
        De(c.salle).objets[0] = { id = id, s = c.st.ps + 50, s0 = c.st.ps + 50, e = c.st.ec, t0 = c.tc, v = max(K.BOULE_V, (c.v and c.v.vit or 0) + 1000),
            meurt = RealTime() + 0.7 }
    end
end

--- Le serveur a le dernier mot : une charge crue partie et jamais confirmée revient en main, l'inverse s'en va.
local function Accorder(c)
    local d, st = c.don, c.st
    if not d or RealTime() - max(c.demande or 0, c.confirme or 0) < 1 then return end
    local n = c.servis or 0
    if (st.sq == d.seq and st.nu or 0) == n then return end
    st.sq, st.nu = d.seq, n
    for _, r in pairs(c.anneau) do r.sq, r.nu = d.seq, n end
end

--- De combien la luge tourne sur elle-même, en degrés : touchée, sur le verglas, ou en pleine figure.
function L.KartTour(c)
    local t, x = RealTime(), c.coup
    local a = 0
    if x then
        local d = (t - x[2]) / max(0.1, x[3])
        if d >= 1 then c.coup = nil
        elseif x[1] == L.EFFET.TOUCHE then a = 720 * (1 - (1 - d) ^ 2)
        elseif x[1] == L.EFFET.VERGLAS then a = 38 * sin(d * math.pi * 4) * (1 - d) end
    end
    if c.figure then
        local d = (t - c.figure) / 0.55
        if d >= 1 then c.figure = nil else a = a + 360 * d * d * (3 - 2 * d) end
    end
    return a
end

-- ── Chaque image ────────────────────────────────────────────────────────────

local function Tout(prof, ciel, ciel3d)
    if prof or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local course, vu = L.Courses[montre], L.Vu()
    if not course or not vu then return end
    local q, T = De(montre), course.T
    local e = EyePos()
    local _, s = L.Projeter(T, e.x, e.y, e.z)
    Jour(e)
    for _, p in ipairs(plaques) do
        if p.s > s - 600 and p.s < s + 9000 then
            render.SetMaterial(matPlaque)
            p.maille:Draw()
        end
    end
    Cases(q, T, s)
    Objets(q, T, Heure(), min(0.1, RealFrameTime()))
    local t = CurTime()
    for _, c in pairs(L.Piste) do if c.salle == montre then Autour(c, t) end end
end

local function Penser()
    local vu, moi = L.Vu(), L.Moi()
    if not vu then return end
    local q = De(montre)
    local rt = RealTime()
    -- sa propre case se crève à l'instant où il la touche ; le serveur confirme, sinon elle revient
    if moi and moi.kart and moi.tc then
        local st = moi.st
        local i = L.CaseTouchee(moi.T, moi.kps or st.ps, st.ps, st.ec, moi.ply:GetPos().z)
        moi.kps = st.ps
        q.crues = q.crues or {}
        if i and (q.cases[i] or 0) < CurTime() and not q.crues[i] then
            q.crues[i] = rt + 0.7
            Crever(L.KartPiste(moi.T).cases[i], moi.ply:GetVelocity())
        end
        for k, h in pairs(q.crues) do if h < rt then q.crues[k] = nil end end
        if st.tr == 1 and not moi.enFigure then moi.figure = rt end
        moi.enFigure = st.tr == 1
        Accorder(moi)
    end
    local d = vu.don
    if d and vu.pretPour ~= d.seq and Heure() >= d.dispo then
        vu.pretPour = d.seq
        Son("pret", EyePos(), 60, 120, 0.4)
    end
    -- la bourrasque souffle la neige au visage
    for _, c in pairs(L.Piste) do
        local x = c.coup
        if x and x[1] == L.EFFET.BOURRASQUE and c.pres and c.v and L.Gerbe and (c.souffle or 0) < rt then
            c.souffle = rt + 0.03
            local av = c.v.ang:Forward()
            for _ = 1, 2 do L.Gerbe(c.v.pos + av * 90 + VectorRand() * 46 + Vector(0, 0, 34), av * -700 + VectorRand() * 60, 0.8, 9, 0.5) end
        end
    end
end

-- ── Le HUD : ce que je tiens, ce qui m'arrive ───────────────────────────────

local icoPos, icoAng = Vector(), Angle()
local NEIGE = Material("particle/smokesprites_0001")
local contour = {}
for k = 0, 23 do
    local w = k / 24 * math.pi * 2
    contour[k + 1] = { x = 0, y = 0, u = 0.5 + math.cos(w) * 0.42, v = 0.5 + sin(w) * 0.42 }
end
--- L'objet lui-même, en petit, éclairé comme dans une vitrine.
local function Icone(id, x, y, c, a)
    id = L.OBJETS[id].comme or id
    local nom = MODELE_DE[id]
    if not nom then
        -- le verglas et la bourrasque n'ont pas de modèle : la glace, la neige elles-mêmes
        surface.SetDrawColor(255, 255, 255, a)
        if id == O.BOURRASQUE then
            surface.SetMaterial(NEIGE)
            for k = 0, 3 do surface.DrawTexturedRectRotated(x + c * (0.3 + k * 0.14), y + c * (0.62 - k * 0.09), c * (0.5 + k * 0.1), c * (0.36 + k * 0.08), RealTime() * 40 + k * 70) end
            return
        end
        surface.SetMaterial(matGlace)
        for k = 0, 23 do
            local w = k / 24 * math.pi * 2
            local r, p = c * (0.42 + 0.05 * sin(w * 3) + 0.03 * sin(w * 5)), contour[k + 1]
            p.x, p.y = x + c / 2 + math.cos(w) * r, y + c / 2 + sin(w) * r * 0.62
        end
        surface.DrawPoly(contour)
        return
    end
    local m = Modele(nom)
    if not m then return end
    -- l'objet tient tout entier dans son carré, quel que soit le modèle
    local d, l = cadres[nom], (RealTime() * 40) % 360
    icoAng:SetUnpacked(id == O.SHURIKEN and 58 or 14, 180, 0)
    local f, loin = icoAng:Forward(), d.r / 0.31
    icoPos:SetUnpacked(-f.x * loin, 0, -f.z * loin)
    local co, si = math.cos(math.rad(l)), sin(math.rad(l))
    cam.Start3D(icoPos, icoAng, 34, x, y, c, c, 2, 4096)
        render.SuppressEngineLighting(true)
        render.SetLightingOrigin(vector_origin)
        render.ResetModelLighting(0.34, 0.36, 0.42)
        render.SetModelLighting(BOX_FRONT, 0.95, 0.92, 0.86)
        render.SetModelLighting(BOX_TOP, 1, 1, 1)
        render.SetBlend(a / 255)
        if nom == "renne" then m:SetCycle(RealTime() * 0.9 % 1) end
        Dessiner(nom, d.y * si - d.x * co, -d.x * si - d.y * co, -d.z, 0, l, 0)
        render.SetBlend(1)
        render.SuppressEngineLighting(false)
    cam.End3D()
end

--- Le tirage : les objets défilent, de moins en moins vite, et s'arrêtent sur le bon.
local function Defile(d, reste)
    local k = 1 - max(0, min(1, reste / K.TIRAGE))
    return floor(14 * (1 - (1 - k) ^ 2)) + d.seq, k
end

local dernierTic
function L.DessinerKart(vu, moi, w, h, m, a)
    local t = Heure()
    local d, reste = L.KartTenu(vu, vu.st)
    local c = S(112)
    local x, y = w - m - c, h - m - c - S(34)
    if d and not vu.fini then
        local attend = d.dispo - t
        local id, prete = d.id, attend <= 0
        if not prete then
            local n = Defile(d, attend)
            if n ~= dernierTic then
                dernierTic = n
                if moi then EmitSound("physics/cardboard/cardboard_box_impact_soft" .. (n % 7 + 1) .. ".wav", EyePos(), -2, CHAN_STATIC, 0.35) end
            end
            if attend > 0.12 then id = n % 8 + 1 end
        end
        local retenu = prete and moi and L.KartRetenu(vu.T, vu.st, d.id)
        Icone(id, x, y, c, prete and (retenu and a * 0.4 or a) or a * 0.75)
        if prete then
            local nom = L.OBJETS[d.id].nom
            L.Texte(nom, "ARK_Luge_Fort", w - m, y + c + S(4), COL.BLANC, DR, HA, a)
            if reste > 1 then L.Texte("x" .. reste, "ARK_Luge_Gros", x - S(8), y + c * 0.5 - S(20), COL.BLANC, DR, HA, a) end
            if moi then
                local hk, wt = S(24), 0
                wt = max(hk * 1.1, L.Large("CLIC", "ARK_Luge_Touche") + S(14))
                L.Touche("CLIC", w - m - L.Large(nom, "ARK_Luge_Fort") - S(10) - wt, y + c + S(3), hk, retenu and a * 0.4 or a)
            end
        end
    end
    if vu.vise and vu.vise > CurTime() then
        local o = De(montre).objets[vu.viseO or -1]
        if o and o.s < vu.st.ps + 100 then
            L.Texte("Shuriken derrière toi", "ARK_Luge_Fort", w / 2, h * 0.24, COL.ROUGE, CE, HA, a * (0.6 + 0.4 * abs(sin(RealTime() * 9))))
        end
    end
    local ya = h * 0.3
    for _, l in ipairs(annonces) do
        local v = RealTime() - l[3]
        if v < 2 then
            L.Texte(l[1], "ARK_Luge_Fort", w / 2, ya, l[2], CE, HA, a * min(1, (2 - v) * 2.5) * min(1, v * 8))
            ya = ya + S(26)
        end
    end
end

-- ── Allumer, éteindre ───────────────────────────────────────────────────────

--- `salle` : la course à pouvoirs que montre l'écran, ou nil.
function L.AllumerKart(salle)
    local course = salle and L.Courses[salle]
    if not course then
        if montre then
            montre = nil
            hook.Remove("PostDrawOpaqueRenderables", "ARK_Luge_Kart")
            hook.Remove("Think", "ARK_Luge_Kart")
            Mailler(nil)
            for k, x in pairs(poses) do if IsValid(x) then x:Remove() end poses[k] = nil end
            cadres = {}
            if IsValid(emetteur) then emetteur:Finish() end
            emetteur, annonces = nil, {}
        end
        for k in pairs(Q) do if not L.Courses[k] then Q[k] = nil end end
        return
    end
    if montre == salle and plaquesDe == course.T then return end
    montre = salle
    Matieres()
    Peindre()
    Mailler(course.T)
    local i = 0                                 -- un modèle, puis un son à la fois, sur la grille : rien à charger pendant la course
    for nom in pairs(MODELES) do
        i = i + 1
        timer.Simple(i * 0.1, function() if montre then Modele(nom) end end)
    end
    for k, f in ipairs(A_CHARGER) do
        timer.Simple(i * 0.1 + k * 0.11, function() if montre then sound.Play(f, EyePos(), 60, 100, 0) end end)
    end
    hook.Add("PostDrawOpaqueRenderables", "ARK_Luge_Kart", Tout)
    hook.Add("Think", "ARK_Luge_Kart", Penser)
end
hook.Add("OnScreenSizeChanged", "ARK_Luge_Kart", function() if rt then timer.Simple(0.1, Peindre) end end)

