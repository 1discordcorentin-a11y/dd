-- oink.industries
-- lua source: addons/kvn_telephone/lua/kvn_tel/cl_modele.lua















KvnTel = KvnTel or {}
local M = {}
KvnTel.Modele = M
local VERSION = "v6"

local MM = 1 / 25.4
local L, H, E = 78 * MM, 163.4 * MM, 8.75 * MM
local RC = 13.6 * MM
local RB = 2.9 * MM
local BORD = 1.5 * MM
M.L, M.H, M.E = L, H, E
M.EcranH = H - BORD * 2
M.EcranL = M.EcranH * 390 / 844
M.EcranRayon = RC - (L - M.EcranL) / 2





local function contour(cx, cy, l, h, rayons, pas)
    pas = pas or 12
    local pts = {}
    local coins = {
        { cx + l / 2, cy + h / 2, rayons[1], 0 }, { cx - l / 2, cy + h / 2, rayons[2], 90 },
        { cx - l / 2, cy - h / 2, rayons[3], 180 }, { cx + l / 2, cy - h / 2, rayons[4], 270 },
    }
    for _, c in ipairs(coins) do
        local r = c[3]
        local sx = (c[4] == 0 or c[4] == 270) and -1 or 1
        local sy = (c[4] == 0 or c[4] == 90) and -1 or 1
        local ox, oy = c[1] + sx * r, c[2] + sy * r
        for i = 0, pas do
            local a = math.rad(c[4] + 90 * i / pas)
            local nx, ny = math.cos(a), math.sin(a)
            pts[#pts + 1] = { ox + nx * r, oy + ny * r, nx, ny }
        end
    end
    return pts
end


local function abscisses(pts)
    local u, total = { 0 }, 0
    for i = 2, #pts + 1 do
        local a, b = pts[i - 1], pts[(i - 1) % #pts + 1]
        total = total + math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
        u[i] = total
    end
    for i = 1, #u do u[i] = u[i] / total end
    return u
end

local tris
local function sommet(p, n, u, v)
    tris[#tris + 1] = { pos = p, normal = n, u = u or 0, v = v or 0, color = color_white }
end




local K = Vector(-0.45, 0.62, 0.64):GetNormalized()
local R = Vector(0.55, 0.52, -0.65):GetNormalized()
local F = Vector(0.65, -0.45, 0.35):GetNormalized()
local H1 = (K + Vector(0, 0, 1)):GetNormalized()
local H2 = (R + Vector(0, 0, -1)):GetNormalized()
local H3 = (Vector(-0.9, 0.3, 0.3):GetNormalized() + Vector(0, 0, 1)):GetNormalized()
local function studio(n)
    local d = 0.34 + 0.58 * math.max(0, n:Dot(K)) + 0.42 * math.max(0, n:Dot(R)) + 0.16 * math.max(0, n:Dot(F))
    local s = 0.85 * math.max(0, n:Dot(H1)) ^ 42 + 0.7 * math.max(0, n:Dot(H2)) ^ 36 + 0.45 * math.max(0, n:Dot(H3)) ^ 60
    return math.min(d, 1.15), math.min(s, 1)
end







local function maillage(t, sansBrillance)
    if #t == 0 then return nil end
    for i = 1, #t, 3 do
        local a, b, c = t[i], t[i + 1], t[i + 2]
        local construite = (b.pos - a.pos):Cross(c.pos - a.pos)

        if construite:Dot(a.normal + b.normal + c.normal) >= 0 then t[i + 1], t[i + 2] = c, b end
    end
    local b = {}
    for i, sm in ipairs(t) do
        local d, sp = studio(sm.normal)
        local g = math.floor(math.min(d / 1.15, 1) * 255)
        sm.color = Color(g, g, g)
        if not sansBrillance then
            local k = math.floor(sp * 255)
            b[i] = { pos = sm.pos, normal = sm.normal, u = sm.u, v = sm.v, color = Color(k, k, k) }
        end
    end
    local m = Mesh()
    m:BuildFromTriangles(t)
    local mb
    if not sansBrillance then mb = Mesh() mb:BuildFromTriangles(b) end
    return { m, mb }
end


local function faceContour(pts, z, sens, cx, cy, uv)
    local n = Vector(0, 0, sens)
    local c = Vector(cx, cy, z)
    local uc, vc = 0, 0
    if uv then uc, vc = uv(c) end
    for i = 1, #pts do
        local a, b = pts[i], pts[i % #pts + 1]
        local pa, pb = Vector(a[1], a[2], z), Vector(b[1], b[2], z)
        local ua, va, ub, vb = 0, 0, 0, 0
        if uv then ua, va = uv(pa) ub, vb = uv(pb) end
        if sens > 0 then
            sommet(c, n, uc, vc) sommet(pa, n, ua, va) sommet(pb, n, ub, vb)
        else
            sommet(c, n, uc, vc) sommet(pb, n, ub, vb) sommet(pa, n, ua, va)
        end
    end
end


local function paroi(A, B)
    for i = 1, #A do
        local j = i % #A + 1
        local a1, a2, b1, b2 = A[i], A[j], B[i], B[j]
        local u2a, u2b = a2.u, b2.u
        if j == 1 then u2a, u2b = 1, 1 end
        sommet(a1.p, a1.n, a1.u, a1.v) sommet(b1.p, b1.n, b1.u, b1.v) sommet(b2.p, b2.n, u2b, b2.v)
        sommet(a1.p, a1.n, a1.u, a1.v) sommet(b2.p, b2.n, u2b, b2.v) sommet(a2.p, a2.n, u2a, a2.v)
    end
end

local function anneau(pts, us, retrait, z, nz, v)
    local a = {}
    local k = math.sqrt(math.max(0, 1 - nz * nz))
    for i, p in ipairs(pts) do
        a[i] = { p = Vector(p[1] - p[3] * retrait, p[2] - p[4] * retrait, z), n = Vector(p[3] * k, p[4] * k, nz), u = us and us[i] or 0, v = v or 0 }
    end
    return a
end


local function flanc(x, y, r, z0, z1, v, segments)
    segments = segments or 32
    for i = 0, segments - 1 do
        local a0, a1 = math.pi * 2 * i / segments, math.pi * 2 * (i + 1) / segments
        local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
        local n0, n1 = Vector(c0, s0, 0), Vector(c1, s1, 0)
        local p00, p10 = Vector(x + c0 * r, y + s0 * r, z0), Vector(x + c1 * r, y + s1 * r, z0)
        local p01, p11 = Vector(x + c0 * r, y + s0 * r, z1), Vector(x + c1 * r, y + s1 * r, z1)
        sommet(p00, n0, i / segments, v) sommet(p10, n1, (i + 1) / segments, v) sommet(p11, n1, (i + 1) / segments, v)
        sommet(p00, n0, i / segments, v) sommet(p11, n1, (i + 1) / segments, v) sommet(p01, n0, i / segments, v)
    end
end


local function disque(x, y, r, z, sens, segments)
    segments = segments or 40
    local n = Vector(0, 0, sens)
    for i = 0, segments - 1 do
        local a0, a1 = math.pi * 2 * i / segments, math.pi * 2 * (i + 1) / segments
        local p0 = Vector(x + math.cos(a0) * r, y + math.sin(a0) * r, z)
        local p1 = Vector(x + math.cos(a1) * r, y + math.sin(a1) * r, z)

        local u0, v0 = 0.5 - math.cos(a0) * 0.5 * sens * -1, 0.5 - math.sin(a0) * 0.5
        local u1, v1 = 0.5 - math.cos(a1) * 0.5 * sens * -1, 0.5 - math.sin(a1) * 0.5
        if sens > 0 then
            sommet(Vector(x, y, z), n, 0.5, 0.5) sommet(p0, n, u0, v0) sommet(p1, n, u1, v1)
        else
            sommet(Vector(x, y, z), n, 0.5, 0.5) sommet(p1, n, u1, v1) sommet(p0, n, u0, v0)
        end
    end
end


local function bouton(centre, axeX, axeY, axeN, l, h, saillie)
    local r = math.min(l, h) / 2
    local pts = contour(0, 0, l, h, { r, r, r, r }, 6)
    local function monde(x, y, z) return centre + axeX * x + axeY * y + axeN * z end
    local A, B = {}, {}
    for i, p in ipairs(pts) do
        local nrm = axeX * p[3] + axeY * p[4]
        A[i] = { p = monde(p[1], p[2], 0), n = nrm, u = i / #pts, v = 0.5 }
        B[i] = { p = monde(p[1] * 0.9, p[2] * 0.96, saillie), n = (nrm + axeN * 0.8):GetNormalized(), u = i / #pts, v = 0.08 }
    end
    paroi(A, B)
    local c = monde(0, 0, saillie)
    for i = 1, #B do
        local a, b = B[i], B[i % #B + 1]
        sommet(c, axeN, 0.5, 0.5) sommet(b.p, axeN, 0.5, 0.5) sommet(a.p, axeN, 0.5, 0.5)
    end
end



local maillages
local function construire()
    local mg = {}
    local zf, zb = E / 2, -E / 2
    local cr = E / 2 - RB


    tris = {}
    local cont = contour(0, 0, L, H, { RC, RC, RC, RC }, 22)
    local us = abscisses(cont)
    local anneaux, marches = {}, 10
    for i = 0, marches do
        local a = math.rad(-90 + 90 * i / marches)
        anneaux[#anneaux + 1] = anneau(cont, us, RB - math.cos(a) * RB, -cr + math.sin(a) * RB, math.sin(a))
    end
    for i = 0, marches do
        local a = math.rad(90 * i / marches)
        anneaux[#anneaux + 1] = anneau(cont, us, RB - math.cos(a) * RB, cr + math.sin(a) * RB, math.sin(a))
    end
    for i, an in ipairs(anneaux) do
        local v = (i - 1) / (#anneaux - 1)
        for _, s in ipairs(an) do s.v = v end
    end
    for i = 1, #anneaux - 1 do paroi(anneaux[i], anneaux[i + 1]) end
    local xD, xG = L / 2, -L / 2
    bouton(Vector(xD, 18 * MM, 0), Vector(0, 0, 1), Vector(0, 1, 0), Vector(1, 0, 0), 3.4 * MM, 18 * MM, 0.55 * MM)
    bouton(Vector(xG, 40 * MM, 0), Vector(0, 0, -1), Vector(0, 1, 0), Vector(-1, 0, 0), 3.4 * MM, 7.5 * MM, 0.55 * MM)
    bouton(Vector(xG, 24 * MM, 0), Vector(0, 0, -1), Vector(0, 1, 0), Vector(-1, 0, 0), 3.4 * MM, 11 * MM, 0.55 * MM)
    bouton(Vector(xG, 10 * MM, 0), Vector(0, 0, -1), Vector(0, 1, 0), Vector(-1, 0, 0), 3.4 * MM, 11 * MM, 0.55 * MM)


    local ph, pr = 42 * MM, 1.3 * MM
    local py = H / 2 - RB - ph / 2 - 0.9 * MM
    local zp = zb - pr
    local ox, oy = L / 2 - RB - 2 * MM, H / 2 - RB - 2.4 * MM
    local ro = 8.2 * MM
    M.Objectifs = { { ox - 9.3 * MM, oy - 9.3 * MM }, { ox - 9.3 * MM, oy - 29.6 * MM }, { ox - 27.4 * MM, oy - 19.4 * MM } }
    for _, o in ipairs(M.Objectifs) do flanc(o[1], o[2], ro, zp, zp - 1.7 * MM, 0.06) end
    mg.cadre = maillage(tris)


    tris = {}
    local function uvDos(p) return (p.x + L / 2) / L, 1 - (p.y + H / 2) / H end
    local contDos = contour(0, 0, L - RB * 2, H - RB * 2, { RC - RB, RC - RB, RC - RB, RC - RB }, 22)
    faceContour(contDos, zb, -1, 0, 0, uvDos)
    local lp = L - RB * 2 - 1.4 * MM
    local rH, rB = RC - RB - 0.7 * MM, 5.5 * MM
    local contPl = contour(0, py, lp, ph, { rH, rH, rB, rB }, 12)
    local rIn = 0.45 * MM
    local contPlH = contour(0, py, lp - rIn * 2, ph - rIn * 2, { rH - rIn, rH - rIn, rB - rIn, rB - rIn }, 12)
    local A, B = {}, {}
    for i, p in ipairs(contPl) do
        local q = contPlH[i]
        A[i] = { p = Vector(p[1], p[2], zb), n = Vector(p[3], p[4], -0.25):GetNormalized() }
        B[i] = { p = Vector(q[1], q[2], zp), n = Vector(p[3] * 0.6, p[4] * 0.6, -0.8):GetNormalized() }
        A[i].u, A[i].v = uvDos(A[i].p)
        B[i].u, B[i].v = uvDos(B[i].p)
    end
    mg.dos = maillage(tris)
    tris = {}
    paroi(B, A)
    mg.joint = maillage(tris)
    tris = {}
    faceContour(contPlH, zp, -1, 0, py, uvDos)
    mg.plateau = maillage(tris)


    tris = {}
    for _, o in ipairs(M.Objectifs) do disque(o[1], o[2], ro, zp - 1.7 * MM, -1) end
    mg.objectifs = maillage(tris, true)


    tris = {}
    local contAvant = contour(0, 0, L - RB * 2 + 0.3 * MM, H - RB * 2 + 0.3 * MM, { RC - RB, RC - RB, RC - RB, RC - RB }, 22)
    faceContour(contAvant, zf + 0.02 * MM, 1, 0, 0)
    mg.vitre = maillage(tris)


    local function piece(f)
        tris = {}
        f()
        return maillage(tris)
    end
    local fx = -L / 2 + RB + 9.5 * MM
    mg.pieces = {
        { piece(function() disque(fx, oy - 9.3 * MM, 3.3 * MM, zp - 0.05 * MM, -1, 24) end), Vector(1, 0.95, 0.84) },
        { piece(function() disque(fx, oy - 29.6 * MM, 3.6 * MM, zp - 0.05 * MM, -1, 24) end), Vector(0.05, 0.05, 0.07) },
        { piece(function() disque(fx + 7.5 * MM, oy - 19.4 * MM, 0.75 * MM, zp - 0.05 * MM, -1, 12) end), Vector(0.08, 0.08, 0.09) },
        { piece(function() bouton(Vector(xD, -24 * MM, 0), Vector(0, 0, 1), Vector(0, 1, 0), Vector(1, 0, 0), 3.6 * MM, 12 * MM, 0.2 * MM) end), Vector(0.14, 0.15, 0.17) },
    }
    local iy = H / 2 - BORD - 3.2 * MM - 6.4 * MM / 2
    mg.ile = piece(function()
        faceContour(contour(0, iy, 21 * MM, 6.4 * MM, { 3.2 * MM, 3.2 * MM, 3.2 * MM, 3.2 * MM }, 8), zf + 0.09 * MM, 1, 0, iy)
    end)
    tris = nil
    return mg
end



local dalles = {}
local function dalle(u1, v1, dz)
    local cle = string.format("%.4f_%.4f_%.3f", u1, v1, dz or 0)
    if dalles[cle] then return dalles[cle] end
    tris = {}
    local lE, hE = M.EcranL, M.EcranH
    local cont = contour(0, 0, lE, hE, { M.EcranRayon, M.EcranRayon, M.EcranRayon, M.EcranRayon }, 22)
    faceContour(cont, E / 2 + (dz or 0.06) * MM, 1, 0, 0, function(p)
        return (p.x + lE / 2) / lE * u1, (1 - (p.y + hE / 2) / hE) * v1
    end)
    local m = maillage(tris, true)[1]
    tris = nil
    dalles[cle] = m
    return m
end



local function textureData(nom)
    local b64 = KvnTel.Textures and KvnTel.Textures[nom]
    local brut = b64 and util.Base64Decode(b64)
    if not brut then return nil end
    file.CreateDir("kvn_telephone")
    local chemin = "kvn_telephone/tex_" .. nom .. ".png"
    if file.Size(chemin, "DATA") ~= #brut then file.Write(chemin, brut) end
    local m = Material("../data/" .. chemin, "smooth mips")
    if not m or m:IsError() then return nil end
    return m:GetTexture("$basetexture")
end

local mat = {}
local function materiaux()
    if mat.cadre then return end
    local function unlit(nom, tex, cles)
        cles = cles or {}
        cles["$basetexture"] = "color/white"
        cles["$vertexcolor"] = 1
        local m = CreateMaterial("kvn_tel_" .. nom .. "_" .. VERSION, "UnlitGeneric", cles)
        local t = tex and textureData(tex)
        if t then m:SetTexture("$basetexture", t) end
        return m
    end
    mat.cadre = unlit("cadre", "cadre")
    mat.dos = unlit("dos", "dos")
    mat.objectif = unlit("objectif", "objectif")
    mat.uni = unlit("uni")
    mat.brillance = unlit("brillance", nil, { ["$additive"] = 1 })
    mat.reflet = unlit("reflet", "reflet", { ["$additive"] = 1, ["$vertexalpha"] = 1 })
end


local matFond
local function materielFond()
    if matFond ~= nil then return matFond or nil end
    matFond = false
    local brut = KvnTel.FondJPG and util.Base64Decode(KvnTel.FondJPG)
    if not brut then return nil end
    file.CreateDir("kvn_telephone")
    local chemin = "kvn_telephone/fond.jpg"
    if file.Size(chemin, "DATA") ~= #brut then file.Write(chemin, brut) end
    local m = Material("../data/" .. chemin, "smooth mips")
    if m and not m:IsError() then matFond = m end
    return matFond or nil
end
M.MaterielFond = materielFond



M.Couleurs = {
    orange = { nom = "Orange cosmique", c = Color(226, 112, 50) },
    bleu = { nom = "Bleu nuit", c = Color(58, 78, 118) },
    argent = { nom = "Argent", c = Color(222, 224, 228) },
    noir = { nom = "Titane noir", c = Color(70, 70, 74) },
}
M.CouleurDefaut = "orange"



local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }



local function niveauLumiere(pos, plancher)
    local l = render.GetLightColor(pos)
    local t = (l.x + l.y + l.z) / 3
    return math.Clamp(0.45 + t * 1.1, math.max(0.45, plancher or 0), 1.05)
end

local function passe(g, m, couleur)
    if not g then return end
    m:SetVector("$color", couleur)
    render.SetMaterial(m)
    g[1]:Draw()
end
local function brillance(g, force)
    if not g or not g[2] then return end
    mat.brillance:SetVector("$color", Vector(force, force, force))
    render.SetMaterial(mat.brillance)
    g[2]:Draw()
end










function M.Dessiner(matrice, o)
    o = o or {}
    materiaux()
    maillages = maillages or construire()
    local teinte = (M.Couleurs[o.couleur] or M.Couleurs[M.CouleurDefaut]).c
    local nl = niveauLumiere(o.posLumiere or matrice:GetTranslation(), o.plancher)
    M.NiveauLumiere = nl
    local tv = Vector(teinte.r / 255, teinte.g / 255, teinte.b / 255)
    local c = tv * nl
    local b = 0.55 + nl * 0.45

    cam.PushModelMatrix(matrice, true)
        passe(maillages.cadre, mat.cadre, c)
        brillance(maillages.cadre, b)
        passe(maillages.dos, mat.dos, c * 1.06 + Vector(0.03, 0.03, 0.03) * nl)
        brillance(maillages.dos, b * 0.6)
        passe(maillages.plateau, mat.dos, c * 0.94)
        brillance(maillages.plateau, b * 0.8)
        passe(maillages.joint, mat.uni, c * 0.4)
        passe(maillages.objectifs, mat.objectif, Vector(nl, nl, nl))
        passe(maillages.vitre, mat.uni, Vector(0.02, 0.02, 0.025))
        brillance(maillages.vitre, b)
        for _, p in ipairs(maillages.pieces) do
            passe(p[1], mat.uni, p[2] * nl)
            brillance(p[1], b * 0.7)
        end
        if not o.eteint then
            if o.ecran then
                render.SetMaterial(o.ecran)
                dalle(o.u1 or 1, o.v1 or 1):Draw()
            else
                local f = materielFond()
                if f then render.SetMaterial(f) dalle(1, 1):Draw() end
            end
        end

        if not o.ecran then passe(maillages.ile, mat.uni, Vector(0, 0, 0)) end
        local force = o.reflet or 0
        if force > 0 then
            local d = (EyePos() - matrice:GetTranslation()):GetNormalized()
            local decal = d:Dot(matrice:GetForward()) * 0.6 + d:Dot(matrice:GetRight()) * 0.3
            mat.reflet:SetFloat("$alpha", force)
            mat.reflet:SetVector("$color", Vector(nl, nl, nl))
            local m2 = Matrix()
            m2:SetTranslation(Vector(decal, 0, 0))
            mat.reflet:SetMatrix("$basetexturetransform", m2)
            render.SetMaterial(mat.reflet)
            dalle(1, 1, 0.12):Draw()
        end
    cam.PopModelMatrix()
end


function M.CoinsEcran()
    local x, y, z = M.EcranL / 2, M.EcranH / 2, E / 2 + 0.06 * MM
    return Vector(-x, y, z), Vector(x, y, z), Vector(x, -y, z), Vector(-x, -y, z)
end

function M.Reconstruire()
    maillages = nil
    dalles = {}
end

