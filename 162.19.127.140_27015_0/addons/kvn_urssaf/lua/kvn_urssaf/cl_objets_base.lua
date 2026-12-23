-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_objets_base.lua












KvnUrssaf = KvnUrssaf or {}
local O = KvnUrssaf.Objets or {}
KvnUrssaf.Objets = O
local VERSION = "v2"

O.C = {
    sarcelle = Color(29, 211, 192), menthe = Color(127, 232, 220), marine = Color(15, 42, 51), encre = Color(20, 35, 42),
    corail = Color(240, 106, 90), papier = Color(247, 243, 234), jaune = Color(255, 214, 10), rouge = Color(200, 65, 47),
}



local textures = {}

function O.Texture(nom)
    if textures[nom] ~= nil then return textures[nom] or nil end
    textures[nom] = false
    local t = KvnUrssaf.TexturesObjets and KvnUrssaf.TexturesObjets[nom]
    local brut = t and util.Base64Decode(t.b64)
    if not brut then return nil end
    file.CreateDir("kvn_urssaf_obj")
    local chemin = "kvn_urssaf_obj/" .. VERSION .. "_" .. nom .. "." .. t.ext
    if file.Size(chemin, "DATA") ~= #brut then file.Write(chemin, brut) end
    local m = Material("../data/" .. chemin, "smooth mips")
    if not m or m:IsError() then return nil end
    textures[nom] = m:GetTexture("$basetexture") or false
    return textures[nom] or nil
end





local materiaux = {}
function O.Materiau(nom, cles, tex, shader)
    if materiaux[nom] then return materiaux[nom] end
    local c = {}
    for k, v in pairs(cles or {}) do c[k] = v end
    c["$basetexture"] = c["$basetexture"] or "color/white"


    c["$color"] = c["$color"] or "[1 1 1]"
    c["$color2"] = c["$color2"] or "[1 1 1]"
    local m = CreateMaterial("kvn_urssaf_" .. nom .. "_" .. VERSION, shader or "VertexLitGeneric", c)
    local pose = false
    for cle, t in pairs(tex or {}) do
        local it = O.Texture(t)
        if it then m:SetTexture(cle, it) pose = true end
    end

    if pose and m.Recompute then m:Recompute() end
    materiaux[nom] = m
    return m
end


function O.MateriauBrillance()
    return O.Materiau("brillance", { ["$vertexcolor"] = 1, ["$additive"] = 1 }, nil, "UnlitGeneric")
end


function O.MateriauReflet(nom, tex)
    return O.Materiau("reflet_" .. nom, { ["$additive"] = 1, ["$vertexcolor"] = 1 }, { ["$basetexture"] = tex or "reflet" }, "UnlitGeneric")
end



local Cons = {}
Cons.__index = Cons

function O.Constructeur()
    return setmetatable({ t = {}, pile = {}, m = nil }, Cons)
end


function Cons:Pousser(m)
    self.pile[#self.pile + 1] = self.m
    self.m = self.m and (self.m * m) or Matrix(m)
end
function Cons:Retirer()
    self.m = self.pile[#self.pile]
    self.pile[#self.pile] = nil
end

local origine = Vector(0, 0, 0)
function Cons:_placer(p, n)
    if not self.m then return p, n end
    local q = self.m * p
    local nn = (self.m * n - self.m * origine):GetNormalized()
    return q, nn
end





function Cons:Tri(a, b, c, na, nb, nc, ua, va, ub, vb, uc, vc)
    a, na = self:_placer(a, na)
    b, nb = self:_placer(b, nb)
    c, nc = self:_placer(c, nc)
    local n = na + nb + nc
    if (b - a):Cross(c - a):Dot(n) > 0 then
        b, c, nb, nc, ub, uc, vb, vc = c, b, nc, nb, uc, ub, vc, vb
    end
    local t = self.t
    t[#t + 1] = { pos = a, normal = na, u = ua or 0, v = va or 0, color = color_white }
    t[#t + 1] = { pos = b, normal = nb, u = ub or 0, v = vb or 0, color = color_white }
    t[#t + 1] = { pos = c, normal = nc, u = uc or 0, v = vc or 0, color = color_white }
end


function Cons:Quad(a, b, c, d, n, uv, n2, n3, n4)
    uv = uv or { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }
    local na, nb, nc, nd = n, n2 or n, n3 or n, n4 or n
    self:Tri(a, b, c, na, nb, nc, uv[1][1], uv[1][2], uv[2][1], uv[2][2], uv[3][1], uv[3][2])
    self:Tri(a, c, d, na, nc, nd, uv[1][1], uv[1][2], uv[3][1], uv[3][2], uv[4][1], uv[4][2])
end




function Cons:Grille(nx, ny, f)
    local P = {}
    for j = 0, ny do
        P[j] = {}
        for i = 0, nx do
            local p, n, u, v = f(i, j)
            P[j][i] = { p, n, u, v }
        end
    end
    for j = 0, ny - 1 do
        for i = 0, nx - 1 do
            local a, b, c, d = P[j][i], P[j][i + 1], P[j + 1][i + 1], P[j + 1][i]
            self:Tri(a[1], b[1], c[1], a[2], b[2], c[2], a[3], a[4], b[3], b[4], c[3], c[4])
            self:Tri(a[1], c[1], d[1], a[2], c[2], d[2], a[3], a[4], c[3], c[4], d[3], d[4])
        end
    end
end







function Cons:Tour(profil, seg, u0, u1)
    seg = seg or 24
    u0, u1 = u0 or 0, u1 or 1
    local n = #profil
    local s, total = { 0 }, 0
    for i = 2, n do
        total = total + math.sqrt((profil[i][1] - profil[i - 1][1]) ^ 2 + (profil[i][2] - profil[i - 1][2]) ^ 2)
        s[i] = total
    end
    local N2 = {}
    for i = 1, n do
        if profil[i].n then
            local nr, nz = profil[i].n[1], profil[i].n[2]
            local l = math.sqrt(nr * nr + nz * nz)
            N2[i] = { nr / l, nz / l }
        else

            local ia = (i > 1 and not profil[i - 1].coupe) and i - 1 or i
            local ib = (i < n and not profil[i].coupe) and i + 1 or i
            local a, b = profil[ia], profil[ib]
            local dr, dz = b[1] - a[1], b[2] - a[2]
            local l = math.sqrt(dr * dr + dz * dz)
            if l < 1e-9 then N2[i] = { 0, 1 } else N2[i] = { dz / l, -dr / l } end
        end
    end
    for k = 0, seg - 1 do
        local a0, a1 = k / seg * math.pi * 2, (k + 1) / seg * math.pi * 2
        local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
        local ua, ub = u0 + (u1 - u0) * k / seg, u0 + (u1 - u0) * (k + 1) / seg
        for i = 1, n - 1 do
            local p, q = profil[i], profil[i + 1]
            if not p.coupe then
                local np, nq = N2[i], N2[i + 1]
                local va, vb = s[i] / math.max(total, 1e-9), s[i + 1] / math.max(total, 1e-9)
                local A = Vector(c0 * p[1], s0 * p[1], p[2])
                local B = Vector(c1 * p[1], s1 * p[1], p[2])
                local C = Vector(c1 * q[1], s1 * q[1], q[2])
                local D = Vector(c0 * q[1], s0 * q[1], q[2])
                local nA = Vector(c0 * np[1], s0 * np[1], np[2])
                local nB = Vector(c1 * np[1], s1 * np[1], np[2])
                local nC = Vector(c1 * nq[1], s1 * nq[1], nq[2])
                local nD = Vector(c0 * nq[1], s0 * nq[1], nq[2])
                if p[1] > 1e-6 then self:Tri(A, B, C, nA, nB, nC, ua, va, ub, va, ub, vb) end
                if q[1] > 1e-6 then self:Tri(A, C, D, nA, nC, nD, ua, va, ub, vb, ua, vb) end
            end
        end
    end
end


function Cons:Disque(r, z, sens, seg, ur)
    seg = seg or 24
    ur = ur or 0.5
    local n = Vector(0, 0, sens)
    for k = 0, seg - 1 do
        local a0, a1 = k / seg * math.pi * 2, (k + 1) / seg * math.pi * 2
        local A = Vector(math.cos(a0) * r, math.sin(a0) * r, z)
        local B = Vector(math.cos(a1) * r, math.sin(a1) * r, z)
        self:Tri(Vector(0, 0, z), A, B, n, n, n, 0.5, 0.5, 0.5 + math.cos(a0) * ur, 0.5 - math.sin(a0) * ur, 0.5 + math.cos(a1) * ur, 0.5 - math.sin(a1) * ur)
    end
end





function Cons:Tube(pts, r, seg, bouts)
    seg = seg or 10
    local n = #pts
    if n < 2 then return end
    local T = {}
    for i = 1, n do
        local a, b = pts[math.max(1, i - 1)], pts[math.min(n, i + 1)]
        T[i] = (b - a):GetNormalized()
    end
    local ref = math.abs(T[1].z) < 0.9 and Vector(0, 0, 1) or Vector(1, 0, 0)
    local U = { T[1]:Cross(ref):GetNormalized() }
    for i = 2, n do
        local u = U[i - 1] - T[i] * U[i - 1]:Dot(T[i])
        if u:LengthSqr() < 1e-10 then u = T[i]:Cross(ref) end
        U[i] = u:GetNormalized()
    end
    local s, total = { 0 }, 0
    for i = 2, n do total = total + (pts[i] - pts[i - 1]):Length() s[i] = total end
    local function rayon(i) return type(r) == "function" and r(i) or r end
    local anneaux = {}
    for i = 1, n do
        local V = T[i]:Cross(U[i])
        local an = {}
        for k = 0, seg do
            local a = k / seg * math.pi * 2
            local d = U[i] * math.cos(a) + V * math.sin(a)
            an[k] = { pts[i] + d * rayon(i), d, k / seg, s[i] / math.max(total, 1e-9) }
        end
        anneaux[i] = an
    end
    for i = 1, n - 1 do
        for k = 0, seg - 1 do
            local a, b, c, d = anneaux[i][k], anneaux[i][k + 1], anneaux[i + 1][k + 1], anneaux[i + 1][k]
            self:Tri(a[1], b[1], c[1], a[2], b[2], c[2], a[3], a[4], b[3], b[4], c[3], c[4])
            self:Tri(a[1], c[1], d[1], a[2], c[2], d[2], a[3], a[4], c[3], c[4], d[3], d[4])
        end
    end
    if bouts then
        for _, e in ipairs({ { 1, -1 }, { n, 1 } }) do
            local i, sens = e[1], e[2]
            local c = pts[i] + T[i] * sens * rayon(i) * 0.6
            for k = 0, seg - 1 do
                local a, b = anneaux[i][k], anneaux[i][k + 1]
                self:Tri(c, a[1], b[1], T[i] * sens, a[2], b[2], 0.5, 0.5, a[3], a[4], b[3], b[4])
            end
        end
    end
end





function Cons:Boite(mn, mx, c, uvEchelle, sauf)
    sauf = sauf or {}
    uvEchelle = uvEchelle or 4
    c = math.min(c or 0, (mx.x - mn.x) / 2 - 0.001, (mx.y - mn.y) / 2 - 0.001, (mx.z - mn.z) / 2 - 0.001)
    local ctr, h = (mn + mx) / 2, (mx - mn) / 2
    local H = { h.x, h.y, h.z }
    local function P(a) return ctr + Vector(a[1], a[2], a[3]) end
    local function axe(i, s) local v = { 0, 0, 0 } v[i] = s return Vector(v[1], v[2], v[3]) end
    local noms = { "x", "y", "z" }
    local function uvp(p, n)
        local ax, ay, az = math.abs(n.x), math.abs(n.y), math.abs(n.z)
        if ax >= ay and ax >= az then return p.y / uvEchelle, -p.z / uvEchelle end
        if ay >= az then return p.x / uvEchelle, -p.z / uvEchelle end
        return p.x / uvEchelle, p.y / uvEchelle
    end
    local function tri(a, b, cc, n)
        local ua, va = uvp(a, n)
        local ub, vb = uvp(b, n)
        local uc, vc = uvp(cc, n)
        self:Tri(a, b, cc, n, n, n, ua, va, ub, vb, uc, vc)
    end
    for i = 1, 3 do
        local j, k = i % 3 + 1, (i + 1) % 3 + 1
        for _, s in ipairs({ -1, 1 }) do
            if not sauf[noms[i] .. (s > 0 and "+" or "-")] then
                local pts = {}
                for _, q in ipairs({ { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }) do
                    local a = { 0, 0, 0 }
                    a[i] = s * H[i] a[j] = q[1] * (H[j] - c) a[k] = q[2] * (H[k] - c)
                    pts[#pts + 1] = P(a)
                end
                local n = axe(i, s)
                tri(pts[1], pts[2], pts[3], n) tri(pts[1], pts[3], pts[4], n)
            end
        end
    end
    if c <= 0 then return end
    for i = 1, 3 do
        local j, k = i % 3 + 1, (i + 1) % 3 + 1
        for _, si in ipairs({ -1, 1 }) do
            for _, sj in ipairs({ -1, 1 }) do
                local n = (axe(i, si) + axe(j, sj)):GetNormalized()
                local q = {}
                for _, sk in ipairs({ -1, 1 }) do
                    local a1 = { 0, 0, 0 } a1[i] = si * H[i] a1[j] = sj * (H[j] - c) a1[k] = sk * (H[k] - c)
                    local a2 = { 0, 0, 0 } a2[i] = si * (H[i] - c) a2[j] = sj * H[j] a2[k] = sk * (H[k] - c)
                    q[#q + 1] = P(a1) q[#q + 1] = P(a2)
                end
                tri(q[1], q[2], q[4], n) tri(q[1], q[4], q[3], n)
            end
        end
    end
    for _, sx in ipairs({ -1, 1 }) do for _, sy in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
        local S = { sx, sy, sz }
        local pts = {}
        for i = 1, 3 do
            local a = {}
            for m = 1, 3 do a[m] = S[m] * (m == i and H[m] or (H[m] - c)) end
            pts[i] = P(a)
        end
        tri(pts[1], pts[2], pts[3], Vector(sx, sy, sz):GetNormalized())
    end end end
end


function O.Contour(l, h, r, pas)
    pas = pas or 8
    local pts = {}
    local coins = { { l / 2 - r, h / 2 - r, 0 }, { -l / 2 + r, h / 2 - r, 90 }, { -l / 2 + r, -h / 2 + r, 180 }, { l / 2 - r, -h / 2 + r, 270 } }
    for _, c in ipairs(coins) do
        for i = 0, pas do
            local a = math.rad(c[3] + 90 * i / pas)
            local nx, ny = math.cos(a), math.sin(a)
            pts[#pts + 1] = { c[1] + nx * r, c[2] + ny * r, nx, ny }
        end
    end
    return pts
end







function O.Plaque(l, h, rc, ep, rb, pas)
    rb = math.min(rb or 0, ep / 2 - 0.001)
    local face, dos, chant = O.Constructeur(), O.Constructeur(), O.Constructeur()
    local cont = O.Contour(l - rb * 2, h - rb * 2, math.max(rc - rb, 0.01), pas or 8)
    local nc = #cont
    local function uvF(x, y) return (x + l / 2) / l, 1 - (y + h / 2) / h end
    local zf, zb = ep / 2, -ep / 2
    local nF, nB = Vector(0, 0, 1), Vector(0, 0, -1)
    local cu, cv = uvF(0, 0)
    for i = 1, nc do
        local a, b = cont[i], cont[i % nc + 1]
        local ua, va = uvF(a[1], a[2])
        local ub, vb = uvF(b[1], b[2])
        face:Tri(Vector(0, 0, zf), Vector(a[1], a[2], zf), Vector(b[1], b[2], zf), nF, nF, nF, cu, cv, ua, va, ub, vb)
        dos:Tri(Vector(0, 0, zb), Vector(a[1], a[2], zb), Vector(b[1], b[2], zb), nB, nB, nB, 1 - cu, cv, 1 - ua, va, 1 - ub, vb)
    end

    local us, total = { 0 }, 0
    for i = 2, nc + 1 do
        local a, b = cont[i - 1], cont[(i - 1) % nc + 1]
        total = total + math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
        us[i] = total
    end
    local anneaux = {}
    local marches = rb > 0 and 4 or 0
    local function anneau(dx, z, nz, v)
        local an = {}
        local k = math.sqrt(math.max(0, 1 - nz * nz))
        for i = 1, nc do
            local p = cont[i]
            an[i] = { Vector(p[1] + p[3] * dx, p[2] + p[4] * dx, z), Vector(p[3] * k, p[4] * k, nz), us[i] / total, v }
        end
        return an
    end
    if marches > 0 then
        for m = 0, marches do
            local a = math.rad(90 - 90 * m / marches)
            anneaux[#anneaux + 1] = anneau(math.cos(a) * rb, zf - rb + math.sin(a) * rb, math.sin(a), 0.25 * m / marches)
        end
        for m = 0, marches do
            local a = math.rad(-90 * m / marches)
            anneaux[#anneaux + 1] = anneau(math.cos(a) * rb, zb + rb + math.sin(a) * rb, math.sin(a), 0.75 + 0.25 * m / marches)
        end
    else
        anneaux[1] = anneau(0, zf, 0, 0)
        anneaux[2] = anneau(0, zb, 0, 1)
    end
    for j = 1, #anneaux - 1 do
        local A, B = anneaux[j], anneaux[j + 1]
        for i = 1, nc do
            local k = i % nc + 1
            local ua2 = k == 1 and 1 or A[k][3]
            chant:Tri(A[i][1], A[k][1], B[k][1], A[i][2], A[k][2], B[k][2], A[i][3], A[i][4], ua2, A[k][4], ua2, B[k][4])
            chant:Tri(A[i][1], B[k][1], B[i][1], A[i][2], B[k][2], B[i][2], A[i][3], A[i][4], ua2, B[k][4], B[i][3], B[i][4])
        end
    end
    return face, dos, chant
end




local K = Vector(-0.45, 0.62, 0.64):GetNormalized()
local R = Vector(0.55, 0.52, -0.65):GetNormalized()
local VUE = Vector(0.1, 0.15, 1):GetNormalized()
local H1 = (K + VUE):GetNormalized()
local H2 = (R + VUE):GetNormalized()
local H3 = (Vector(0.8, 0.35, 0.5):GetNormalized() + VUE):GetNormalized()
function O.Studio(n, expo)
    expo = expo or 40
    return 0.85 * math.max(0, n:Dot(H1)) ^ expo + 0.45 * math.max(0, n:Dot(H2)) ^ (expo * 0.8) + 0.35 * math.max(0, n:Dot(H3)) ^ (expo * 1.4)
end





function Cons:Maillages(spec)
    local t = self.t
    if #t == 0 then return nil end
    local m = Mesh()
    m:BuildFromTriangles(t)
    local mb
    if spec then
        local b = {}
        for i, s in ipairs(t) do
            local k = math.floor(math.Clamp(O.Studio(s.normal, spec[2]) * spec[1], 0, 1) * 255)
            b[i] = { pos = s.pos, normal = s.normal, u = s.u, v = s.v, color = Color(k, k, k) }
        end
        mb = Mesh()
        mb:BuildFromTriangles(b)
    end
    return { m, mb }
end



function O.Dessiner(g, mat, force)
    if not g or not g[1] then return end
    render.SetMaterial(mat)
    g[1]:Draw()
    if g[2] and force and force > 0 then
        local mb = O.MateriauBrillance()
        mb:SetVector("$color", Vector(force, force, force))
        render.SetMaterial(mb)
        g[2]:Draw()
    end
end






local mTex = Matrix()
function O.Reflet(g, nom, m, force, axe, decalage, rotation, dz)
    if not g or not g[1] or force <= 0 then return end
    local mat = O.MateriauReflet(nom)
    local d = (EyePos() - m:GetTranslation()):GetNormalized()
    local a = m * (axe or Vector(1, 0, 0)) - m:GetTranslation()
    local k = d:Dot(a:GetNormalized()) * 0.9 + (decalage or 0)
    mTex:Identity()
    if rotation then mTex:Rotate(Angle(0, rotation, 0)) end
    mTex:SetTranslation(Vector(k, 0, 0))
    mat:SetMatrix("$basetexturetransform", mTex)
    mat:SetVector("$color", Vector(force, force, force))
    local mm = m
    if dz then
        mm = Matrix(m)
        mm:Translate(Vector(0, 0, dz))
    end
    cam.PushModelMatrix(mm, true)
        render.SetMaterial(mat)
        g[1]:Draw()
    cam.PopModelMatrix()
end



local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local cube = { Vector(), Vector(), Vector(), Vector(), Vector(), Vector() }





function O.Mesurer(pos, gain, plancher)
    gain, plancher = gain or 1, plancher or 0.06
    local s = 0
    for i, d in ipairs(DIRS) do
        local c = render.ComputeLighting(pos, d) * gain
        cube[i] = Vector(math.max(c.x, plancher), math.max(c.y, plancher), math.max(c.z, plancher))
        s = s + (cube[i].x + cube[i].y + cube[i].z) / 3
    end
    O.Niveau = s / 6
    return O.Niveau
end


function O.Appliquer(lampes)
    render.SuppressEngineLighting(true)
    for i = 1, 6 do local c = cube[i] render.SetModelLighting(i - 1, c.x, c.y, c.z) end
    render.SetLocalModelLights(lampes or {})
end

function O.FinEclairage()
    render.SetLocalModelLights({})
    render.SuppressEngineLighting(false)
end


function O.LampeModele(ang, force)
    local dir = (ang:Forward() * 0.55 - ang:Up() * 0.75 + ang:Right() * 0.35):GetNormalized()
    local k = (force or 0.35) * math.Clamp(O.Niveau or 0.5, 0.15, 1.2)
    return { { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(k, k * 0.97, k * 0.92), dir = dir } }
end



function O.Lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end
function O.Doux(x) x = math.Clamp(x, 0, 1) return 1 - (1 - x) * (1 - x) end
function O.Euros(n)
    if KvnUrssaf.Euros then return KvnUrssaf.Euros(n) end
    local s = tostring(math.floor(tonumber(n) or 0))
    local k
    repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1\194\160%2") until k == 0
    return s .. "\194\160$"
end


function O.Repere(X, Y, Z, o)
    local m = Matrix()
    m:SetUnpacked(X.x, Y.x, Z.x, o.x, X.y, Y.y, Z.y, o.y, X.z, Y.z, Z.z, o.z, 0, 0, 0, 1)
    return m
end


function O.RotationAxe(a, deg)
    local c, s = math.cos(math.rad(deg)), math.sin(math.rad(deg))
    local t = 1 - c
    local x, y, z = a.x, a.y, a.z
    local m = Matrix()
    m:SetUnpacked(t * x * x + c, t * x * y - s * z, t * x * z + s * y, 0,
        t * x * y + s * z, t * y * y + c, t * y * z - s * x, 0,
        t * x * z - s * y, t * y * z + s * x, t * z * z + c, 0,
        0, 0, 0, 1)
    return m
end


function O.TR(pos, ang)
    local m = Matrix()
    if pos then m:SetTranslation(pos) end
    if ang then m:SetAngles(ang) end
    return m
end

