-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/cl_luge.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LA LUGE À L'ÉCRAN : un modèle posé sous chaque coureur au moment même où son corps se dessine, la trace dans la neige,
-- les gerbes, le bruit de glisse. Rien de tout cela n'existe au serveur, et rien ne tourne sans coureur.
--
-- Le cap et le braquage des autres voyagent dans leur regard (voir CreateMove, cl_camera.lua) : le moteur l'envoie déjà
-- à tout le monde, aucun message de plus.

if SERVER then return end

local L = ARK_LUGE
local G = L.GLISSE
local max, min, abs, floor, sqrt = math.max, math.min, math.abs, math.floor, math.sqrt
local Approche, Melange = math.Approach, Lerp

local LOIN2 = 4500 * 4500           -- au-delà, ni gerbe, ni trace, ni son
local PAS_TRACE, NB_TRACE = 64, 40  -- un point de trace tous les 64 u, 40 points par coureur
local TRACES = 8                    -- les huit luges les plus proches laissent une trace

local function LireGeste(p)
    if p > 180 then p = p - 360 end
    local d = p > 30 and 1 or p < -30 and -1 or 0
    return (p - d * 55) / 20, d
end

local function Modele(c)
    local m = c.luge
    if IsValid(m) then return m end
    m = ClientsideModel(L.MODELE, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return nil end
    m:SetNoDraw(true)
    m:SetSkin((c.n or 0) % 3)
    c.luge = m
    return m
end

function L.OublierLuge(c)
    if IsValid(c.luge) then c.luge:Remove() end
    c.luge = nil
    if c.son then c.son:Stop() c.son = nil end
    if c.vent then c.vent:Stop() c.vent = nil end
    local p = c.ply
    if IsValid(p) then
        p:SetRenderAngles(Angle(0, p:EyeAngles().y, 0))        -- nil y est refusé : le moteur reprend la main à l'image suivante
        if c.arme and IsValid(c.arme) then c.arme:SetNoDraw(false) end
        if c.bassin then p:ManipulateBonePosition(c.bassin, vector_origin) end
        p:InvalidateBoneCache()
    end
end

-- ── Où est la luge, comment penche-t-elle ───────────────────────────────────

local td = { start = Vector(), endpos = Vector(), mask = MASK_SOLID_BRUSHONLY, output = {} }
local haut, bas = Vector(0, 0, 40), Vector(0, 0, 70)

--- Une fois par image et par coureur visible : cap, pente, penché. `c.v` garde tout ce que lisent les autres affichages.
local function Mesurer(c, p, o)
    local v = c.v
    if not v then
        v = { yaw = c.yaw or 0, s = 0, d = 0, nx = 0, ny = 0, nz = 1, derive = 0, vit = 0, ang = Angle(), pos = Vector(), sol = true, bas = 0 }
        c.v = v
    end
    local img = FrameNumber()
    if v.img == img then return v end
    v.img = img
    local dt = min(0.1, RealFrameTime())
    local vel = p:GetVelocity()
    local vh = sqrt(vel.x * vel.x + vel.y * vel.y)
    v.vit = Melange(min(1, dt * 12), v.vit, vel:Length())
    local yaw, s, d
    if p == LocalPlayer() then
        yaw, s, d = c.st.y, c.st.s, c.st.d
    else
        local e = p:EyeAngles()
        s, d = LireGeste(e.p)
        yaw = vh > 60 and vel:Angle().y or e.y
        -- à l'arrêt un robot garde son dernier cap : celui de la grille le retournait à l'arrivée
        if p:IsBot() then yaw = vh > 60 and vel:Angle().y or c.kart and v.yaw or c.yaw end
    end
    v.yaw = v.yaw + math.AngleDifference(yaw, v.yaw) * min(1, dt * 16)
    v.s = Melange(min(1, dt * 10), v.s, s)
    v.d = d
    v.derive = Melange(min(1, dt * 7), v.derive, d * 24 + v.s * 5)
    v.tour = c.kart and L.KartTour(c) or 0

    -- la neige sous la luge
    td.start:Set(o) td.start:Add(haut)
    td.endpos:Set(o) td.endpos:Sub(bas)
    td.filter = L.TraceDeLaPiste(c.T)
    td.mask = c.T.props and MASK_SOLID or MASK_SOLID_BRUSHONLY
    util.TraceLine(td)
    local r = td.output
    local n = r.HitNormal
    local nx, ny, nz, zs = 0, 0, 1, nil
    if r.Hit and not r.StartSolid and n.z > 0.4 then nx, ny, nz, zs = n.x, n.y, n.z, r.HitPos.z end
    local zr, px, py, pz = L.Rampe(c.T, o.x, o.y)
    if zr and zr - L.RAMPE_CREUX > (zs or -1e9) then nx, ny, nz, zs = px, py, pz, zr - L.RAMPE_CREUX end
    local k = min(1, dt * (zs and 13 or 3))
    v.nx, v.ny, v.nz = v.nx + (nx - v.nx) * k, v.ny + (ny - v.ny) * k, v.nz + (nz - v.nz) * k
    -- le corps du joueur s'arrête plus haut que la neige qu'on voit : sur une pente, et de 4 à 11 u sur la glace du
    -- fleuve et du lac, couverte d'une dalle invisible. La luge descend d'autant.
    local vide = zs and o.z - zs or 99
    v.sol = vide < 16
    v.bas = v.bas + ((v.sol and max(0, vide) or 0) - v.bas) * min(1, dt * (v.sol and 16 or 5))
    return v
end

local vAvant, vHaut = Vector(), Vector()
local angCorps = Angle()

--- Le repère de la luge : avant le long de la pente, dérapage en lacet, penché dans le virage.
local function Repere(v, o)
    local y = math.rad(v.yaw - v.derive)
    local cx, cy = math.cos(y), math.sin(y)
    vHaut:SetUnpacked(v.nx, v.ny, v.nz)
    vHaut:Normalize()
    vAvant:SetUnpacked(cx, cy, -(cx * vHaut.x + cy * vHaut.y) / max(0.2, vHaut.z))
    vAvant:Normalize()
    local a = vAvant:AngleEx(vHaut)
    a:RotateAroundAxis(a:Forward(), v.s * 7 + v.d * 9)
    v.droit = nil
    if v.tour ~= 0 then                       -- elle tourne sur elle-même : la caméra, elle, garde le cap
        v.droit = Angle(a.p, a.y, a.r)
        a:RotateAroundAxis(vHaut, v.tour)
    end
    v.ang = a
    local h = a:Up()
    v.pos:SetUnpacked(o.x - h.x * v.bas, o.y - h.y * v.bas, o.z - h.z * v.bas)
    return a
end

--- Assoit le corps sur le coussin. GMod ignore SetRenderOrigin sur un joueur : c'est le bassin qu'on déplace, et lui
--- aussi qui descend avec la luge.
local vAssise = Vector()
local function Asseoir(c, p)
    local pose, modele, e = p:GetNWString("Ark_ShtingSeq", ""), p:GetModel(), p:GetModelScale()
    if c.pose == pose and c.modele == modele and c.echelle == e then
        if c.bassin and abs(c.v.bas - c.basPose) > 0.15 then
            c.basPose = c.v.bas
            vAssise:SetUnpacked(c.assise.x, c.assise.y, c.assise.z - c.basPose / e)
            p:ManipulateBonePosition(c.bassin, vAssise)
        end
        return
    end
    c.pose, c.modele, c.echelle = pose, modele, e
    local ou = L.AssiseDe(pose)
    if ou and e > 0.3 then ou = ou + L.SIEGE * (1 / e - 1) end      -- le déplacement suit la taille du personnage, pas le coussin
    if c.bassin then p:ManipulateBonePosition(c.bassin, vector_origin) end
    c.bassin = ou and p:LookupBone("ValveBiped.Bip01_Pelvis") or nil
    c.mains = { p:LookupBone("ValveBiped.Bip01_L_Hand"), p:LookupBone("ValveBiped.Bip01_R_Hand") }
    c.assise, c.basPose = ou, 0
    if c.bassin then p:ManipulateBonePosition(c.bassin, ou) end
end

local CORDE, CORDE_COL = Material("cable/rope"), Color(196, 160, 112)
local noeud = Vector()
--- Les guides, de chaque main à l'avant de la luge.
local function Guides(c, p, a, o)
    render.SetMaterial(CORDE)
    local q = L.CORDE
    for i = 1, 2 do
        local os = c.mains and c.mains[i]
        local m = os and p:GetBoneMatrix(os)
        if m then
            noeud:Set(o)
            noeud:Add(a:Forward() * q.x) noeud:Add(a:Right() * (i == 1 and -q.y or q.y)) noeud:Add(a:Up() * q.z)
            render.DrawBeam(m:GetTranslation(), noeud, 0.9, 0, 4, CORDE_COL)
        end
    end
end

--- Le corps assis se dessine : on l'oriente avec la luge.
local function AvantCorps(p)
    local c = L.Coureurs[p]
    if not c then return end
    local o = p:GetPos()
    if not c.vu and not c.fini and EyePos():DistToSqr(o) < 125 * 125 then return true end      -- collé à la caméra : il boucherait la vue
    local v = Mesurer(c, p, o)
    local a = Repere(v, o)
    angCorps:Set(a)
    local couche = p == LocalPlayer() and (p:KeyDown(IN_FORWARD) and 1 or 0) or 0
    v.couche = Melange(min(1, RealFrameTime() * 6), v.couche or 0, couche * min(1, max(0, (v.vit - 500) / 500)))
    angCorps:RotateAroundAxis(a:Right(), v.couche * 9)             -- à pleine vitesse on s'allonge
    Asseoir(c, p)
    p:SetRenderAngles(angCorps)
    p:InvalidateBoneCache()
    p:SetupBones()
    local w = p:GetActiveWeapon()
    if IsValid(w) and not w:GetNoDraw() then w:SetNoDraw(true) c.arme = w end
end

local function ApresCorps(p)
    local c = L.Coureurs[p]
    if not c or not c.v then return end
    local m = Modele(c)
    if not m then return end
    local v = c.v
    local a = v.ang
    m:SetPos(v.pos - a:Up())
    m:SetAngles(a)
    m:SetupBones()
    m:DrawModel()
    if EyePos():DistToSqr(v.pos) < 900 * 900 then Guides(c, p, a, v.pos) end
end

-- ── La trace dans la neige ──────────────────────────────────────────────────

local rt, matTrace
--- Deux sillons doux, peints une fois : sombre au creux, clair sur les bords.
local function PeindreTrace()
    rt = rt or GetRenderTargetEx("ark_luge_trace_1", 64, 8, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
    render.PushRenderTarget(rt)
    render.OverrideAlphaWriteEnable(true, true)
    render.Clear(0, 0, 0, 0)
    cam.Start2D()
    for x = 0, 63 do
        local a, g = 0, 0
        for _, m in ipairs({ 13, 50 }) do
            local d = abs(x - m)
            if d < 5 then a, g = 150 * (1 - d / 5) ^ 0.6, 92
            elseif d < 9 then a, g = 95 * (1 - (d - 5) / 4), 255 end
            if a > 0 then
                surface.SetDrawColor(g, g + (g < 200 and 14 or 0), g + (g < 200 and 34 or 0), a)
                surface.DrawRect(x, 0, 1, 8)
                a = 0
            end
        end
    end
    cam.End2D()
    render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
    matTrace = matTrace or CreateMaterial("ark_luge_trace_mat_1", "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$translucent"] = 1,
        ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
    matTrace:SetTexture("$basetexture", rt)
end

local bordG, bordD = Vector(), Vector()
local function Point(tr, t, g, d, vide)
    tr.tete = tr.tete % NB_TRACE + 1
    tr.n = min(NB_TRACE, tr.n + 1)
    local e = tr.p[tr.tete]
    if not e then e = { g = Vector(), d = Vector() } tr.p[tr.tete] = e end
    e.g:Set(g)
    e.d:Set(d)
    e.t, e.vide = t, vide
end

--- Un point de trace tous les `PAS_TRACE`. Un saut la coupe net : elle s'éteint sur place au décollage et se rallume à
--- l'atterrissage, sans rien laisser dans l'air entre les deux.
local function Tracer(c, v, t)
    local tr = c.trace
    if not tr then tr = { n = 0, tete = 0, p = {} } c.trace = tr end
    local o, loin = v.pos, math.huge
    if tr.n > 0 and tr.dx then loin = (o.x - tr.dx) ^ 2 + (o.y - tr.dy) ^ 2 end
    if tr.n > 0 and loin < PAS_TRACE * PAS_TRACE and (v.sol or not tr.plein) then return end
    local fin = tr.plein and tr.n > 0 and tr.p[tr.tete]
    if fin and (not v.sol or loin > 400 * 400) then
        bordG:Set(fin.g)
        bordD:Set(fin.d)
        Point(tr, fin.t, bordG, bordD, true)
        tr.plein = false
    end
    if not v.sol then return end
    tr.dx, tr.dy = o.x, o.y
    local r = v.ang:Right()
    local l = 17 + abs(v.derive) * 0.25
    bordG:SetUnpacked(o.x - r.x * l + v.nx, o.y - r.y * l + v.ny, o.z - r.z * l + 1.4)
    bordD:SetUnpacked(o.x + r.x * l + v.nx, o.y + r.y * l + v.ny, o.z + r.z * l + 1.4)
    if not tr.plein or tr.n == 0 then Point(tr, t, bordG, bordD, true) end
    Point(tr, t, bordG, bordD, false)
    tr.plein = true
end

local DUREE = 7
local lumiere = { 1, 1, 1, 0 }
--- La couleur de la neige ici, pour que ni la trace ni les gerbes ne brillent la nuit.
local function Lumiere(o)
    local t = RealTime()
    if t - lumiere[4] < 0.3 then return end
    local l = render.GetLightColor(o + Vector(0, 0, 30))
    local k = 1 / 2.2
    lumiere[1], lumiere[2], lumiere[3] = min(1, l.x ^ k * 1.15 + 0.05), min(1, l.y ^ k * 1.15 + 0.05), min(1, l.z ^ k * 1.15 + 0.07)
    lumiere[4] = t
end

local LUEUR = Material("sprites/light_glow02_add")
local LAMPE = Color(255, 190, 110)
--- La lanterne accrochée à l'avant de chaque luge.
local function DessinerLanternes()
    render.SetMaterial(LUEUR)
    local p = L.LANTERNE
    for _, c in pairs(L.Piste) do
        if c.pres and c.v then
            local a = c.v.ang
            render.DrawSprite(c.v.pos + a:Forward() * p.x + a:Up() * p.z, 26, 26, LAMPE)
        end
    end
end

local bout = Vector()
local function DessinerTraces(prof, ciel, ciel3d)
    if prof or ciel3d or (ciel and render.GetRenderTarget()) then return end
    L.DessinerRampes()
    local t = CurTime()
    render.SetMaterial(matTrace)
    local lr, lg, lb = lumiere[1] * 255, lumiere[2] * 255, lumiere[3] * 255
    for _, c in pairs(L.Piste) do
        local tr = c.trace
        if tr and tr.n > 2 and c.pres and c.marque then
            local n = tr.n
            local v = c.v
            local suite = v.sol and not tr.p[tr.tete].vide      -- la trace touche la luge, même entre deux points
            mesh.Begin(MATERIAL_TRIANGLE_STRIP, n * 2 + (suite and 2 or 0))
            for j = n - 1, 0, -1 do
                local i = (tr.tete - j - 1) % NB_TRACE + 1
                local e = tr.p[i]
                local a = e.vide and 0 or max(0, 1 - (t - e.t) / DUREE) * min(1, (n - 1 - j) / 6) * 235
                mesh.Position(e.g) mesh.TexCoord(0, 0, 0.5) mesh.Color(lr, lg, lb, a) mesh.AdvanceVertex()
                mesh.Position(e.d) mesh.TexCoord(0, 1, 0.5) mesh.Color(lr, lg, lb, a) mesh.AdvanceVertex()
            end
            if suite then
                local o, r = v.pos, v.ang:Right()
                bout:SetUnpacked(o.x - r.x * 17, o.y - r.y * 17, o.z - r.z * 17 + 1.4)
                mesh.Position(bout) mesh.TexCoord(0, 0, 0.5) mesh.Color(lr, lg, lb, 235) mesh.AdvanceVertex()
                bout:SetUnpacked(o.x + r.x * 17, o.y + r.y * 17, o.z + r.z * 17 + 1.4)
                mesh.Position(bout) mesh.TexCoord(0, 1, 0.5) mesh.Color(lr, lg, lb, 235) mesh.AdvanceVertex()
            end
            mesh.End()
        end
    end
    DessinerLanternes()
end

-- ── Les gerbes de neige ─────────────────────────────────────────────────────

local emetteur
local FLOCONS = { "particle/particle_smokegrenade", "particle/smokesprites_0001", "particle/smokesprites_0005", "particle/smokesprites_0009" }

local function Gerbe(o, vel, force, taille, vie)
    local g = emetteur:Add(FLOCONS[math.random(#FLOCONS)], o)
    if not g then return end
    g:SetVelocity(vel)
    g:SetDieTime(vie * math.Rand(0.7, 1.2))
    g:SetStartAlpha(math.random(90, 150) * force)
    g:SetEndAlpha(0)
    g:SetStartSize(taille * math.Rand(0.6, 1.1))
    g:SetEndSize(taille * math.Rand(2.2, 3.4))
    g:SetRoll(math.Rand(0, 360))
    g:SetRollDelta(math.Rand(-1.5, 1.5))
    g:SetAirResistance(120)
    g:SetGravity(Vector(0, 0, -260))
    local k = math.Rand(0.86, 1)                           -- un peu d'ombre dans la gerbe : sur la neige, le blanc pur ne se voit pas
    g:SetColor(235 * k * lumiere[1], 242 * k * lumiere[2], 252 * min(1, k * 1.05) * lumiere[3])
end

function L.Gerbe(o, vel, force, taille, vie) if IsValid(emetteur) then Gerbe(o, vel, force, taille, vie) end end

--- Un bruit sec selon le choc, une gerbe, et la caméra tremble pour celui qui conduit.
function L.Heurter(c, force, atterrit)
    local p, v = c.ply, c.v
    if not IsValid(p) or not v or (c.heurt or 0) > CurTime() then return end
    c.heurt = CurTime() + 0.25
    local k = min(1, force / 700)
    if k < 0.12 then return end
    p:EmitSound(atterrit and "player/footsteps/snow" .. math.random(6) .. ".wav" or "physics/wood/wood_crate_impact_soft" .. math.random(3) .. ".wav",
        74, atterrit and 78 or 96, 0.35 + 0.6 * k, CHAN_AUTO)
    if emetteur and c.pres then
        for _ = 1, floor(5 + 14 * k) do
            Gerbe(v.pos + VectorRand() * 14, VectorRand() * (90 + 190 * k) + v.ang:Forward() * v.vit * 0.25 + Vector(0, 0, 70 + 120 * k), 1, 8, 0.8)
        end
    end
    if p == LocalPlayer() and L.Trembler then L.Trembler(k) end
end

-- appelé par la conduite du coureur local, une fois par commande
function L.PasLocal(c, st)
    if st.ch > 90 then c.aHeurter, c.auSol = max(c.aHeurter or 0, st.ch), false end
    if st.at > 160 then c.aHeurter, c.auSol = max(c.aHeurter or 0, st.at), true end
    if st.el == 1 then c.aElan = true end
    if c.kart then
        c.tc, c.tcR = CurTime(), RealTime()
        if c.servi then L.KartServiLocal(c, c.servi) end
    end
end

local function Souffler(c, v, dt)
    if not v.sol or v.vit < 140 then return end
    local force = min(1, v.vit / 1300)
    local tourne = min(1, abs(v.s) * 0.55 + abs(v.d) * 0.9)
    local freine = c.ply == LocalPlayer() and c.ply:KeyDown(IN_BACK) and 1 or 0
    c.gerbe = (c.gerbe or 0) + dt * (10 * force + 46 * tourne * force + 40 * freine * force) * (c.moi and 1 or 0.7)
    local n = min(5, floor(c.gerbe))
    if n < 1 then return end
    c.gerbe = c.gerbe - n
    local a, sg = v.ang, (v.d ~= 0 and v.d or (v.s > 0 and 1 or -1))
    local av, dr = a:Forward(), a:Right()
    for _ = 1, n do
        -- la neige part du patin extérieur au virage
        local cote = (tourne > 0.25 or freine == 0) and -sg or (math.random() < 0.5 and 1 or -1)
        local o = v.pos + dr * (cote * 15) - av * math.Rand(-6, 34) + a:Up() * 2
        Gerbe(o, av * v.vit * math.Rand(0.3, 0.55) + dr * (cote * (30 + 230 * tourne) * math.Rand(0.5, 1.2)) + Vector(0, 0, math.Rand(20, 60 + 110 * max(tourne, freine))),
            0.55 + 0.45 * max(tourne, freine), 4 + 7 * max(tourne, freine), 0.55 + 0.35 * tourne)
    end
end

-- ── Le son ──────────────────────────────────────────────────────────────────

local SON_GLISSE = "physics/cardboard/cardboard_box_scrape_smooth_loop1.wav"
local SON_VENT = "ambient/wind/wind1.wav"
util.PrecacheSound(SON_GLISSE)
util.PrecacheSound(SON_VENT)

local function Sonner(c, v, proche)
    local p = c.ply
    if not proche then
        if c.son then c.son:Stop() c.son = nil end
        if c.vent then c.vent:Stop() c.vent = nil end
        return
    end
    if not c.son then
        c.son = CreateSound(p, SON_GLISSE)
        c.son:SetSoundLevel(72)
        c.son:PlayEx(0, 100)
    end
    local k = min(1, v.vit / 1400)
    local vol = v.sol and min(1, 0.1 + k * 0.5 + abs(v.d) * 0.3 + abs(v.s) * 0.12) or 0
    if v.vit < 40 then vol = 0 end
    c.son:ChangeVolume(vol, 0.12)
    c.son:ChangePitch(70 + 62 * k + 10 * abs(v.d), 0.12)
    if c.vu then
        if not c.vent then
            c.vent = CreateSound(p, SON_VENT)
            c.vent:SetSoundLevel(60)
            c.vent:PlayEx(0, 100)
        end
        c.vent:ChangeVolume(max(0, k - 0.25) * 0.13, 0.2)         -- wind1 est enregistré très fort : 0,1 suffit
        c.vent:ChangePitch(86 + 48 * k, 0.2)
    elseif c.vent then
        c.vent:Stop()
        c.vent = nil
    end
end

-- ── Chaque image ────────────────────────────────────────────────────────────

local ordre = {}
local function Penser()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local vue = EyePos()
    local dt, t = min(0.1, RealFrameTime()), CurTime()
    local vu = L.Vu()
    table.Empty(ordre)
    for _, c in pairs(L.Piste) do
        local p = c.ply
        c.moi, c.vu = p == lp, c == vu
        if IsValid(p) and not p:IsDormant() then
            local o = p:GetPos()
            c.dist = vue:DistToSqr(o)
            c.pres = c.dist < LOIN2
            if c.pres then ordre[#ordre + 1] = c end
        else
            c.pres, c.dist = false, math.huge
            if c.son then Sonner(c, nil, false) end
        end
    end
    table.sort(ordre, function(a, b) return a.dist < b.dist end)
    if not IsValid(emetteur) then emetteur = ParticleEmitter(vue) end
    if emetteur then emetteur:SetPos(vue) end
    for i, c in ipairs(ordre) do
        local o = c.ply:GetPos()
        local v = Mesurer(c, c.ply, o)
        Repere(v, o)
        if i == 1 then Lumiere(o) end
        c.marque = i <= TRACES
        if c.marque then Tracer(c, v, t) elseif c.trace then c.trace.n = 0 end
        if i <= 6 and emetteur then Souffler(c, v, dt) end
        Sonner(c, v, i <= 4 or c.vu)
        -- les chocs des autres se devinent à leur vitesse qui casse
        if not c.moi then
            local av = c.vitAvant or v.vit
            if c.etaitEnLair and v.sol then L.Heurter(c, 320, true) end
            c.etaitEnLair = not v.sol and (c.etaitEnLair or c.enLair)
            c.enLair = not v.sol
            c.vitAvant = av
        elseif c.aHeurter then
            L.Heurter(c, c.aHeurter, c.auSol)
            c.aHeurter = nil
        end
        if c.aElan then
            c.aElan = nil
            c.ply:EmitSound("ambient/wind/wind_hit" .. math.random(2) .. ".wav", 66, 150, 0.5, CHAN_AUTO)
        end
    end
end

-- ── Allumer, éteindre ───────────────────────────────────────────────────────

function L.AllumerLuges(il)
    if il then
        PeindreTrace()
        hook.Add("Think", "ARK_Luge_Luges", Penser)
        hook.Add("PrePlayerDraw", "ARK_Luge_Luges", AvantCorps)
        hook.Add("PostPlayerDraw", "ARK_Luge_Luges", ApresCorps)
        hook.Add("PostDrawOpaqueRenderables", "ARK_Luge_Traces", DessinerTraces)
    else
        hook.Remove("Think", "ARK_Luge_Luges")
        hook.Remove("PrePlayerDraw", "ARK_Luge_Luges")
        hook.Remove("PostPlayerDraw", "ARK_Luge_Luges")
        hook.Remove("PostDrawOpaqueRenderables", "ARK_Luge_Traces")
        if IsValid(emetteur) then emetteur:Finish() end
        emetteur = nil
    end
end
hook.Add("OnScreenSizeChanged", "ARK_Luge_Trace", function() if rt then timer.Simple(0.1, PeindreTrace) end end)

