-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/pc/cl_modele.lua

















KvnHacker = KvnHacker or {}
KvnHacker.PC = KvnHacker.PC or {}
local PC = KvnHacker.PC
local M = PC.Modele or {}
PC.Modele = M
local VERSION = "v1"

local MM = 1 / 25.4
local C = PC.Cotes
M.OUVERTURE = 112

local function u(mm) return mm * MM end






local LUMIERES = {
    { u(-260), u(-330), u(430), 0.62, 1.0 },
    { u(340), u(420), u(300), 0.30, 0.8 },
    { u(280), u(-460), u(40), 0.16, 0.3 },
}
local OX, OY, OZ = u(-190), u(-420), u(330)
local AMBIANT = 0.30


local MAT_MAT = { 9, 0.10 }
local MAT_TOUCHE = { 18, 0.16 }
local MAT_ARETE = { 26, 0.42 }
local MAT_CAOUTCHOUC = { 6, 0.05 }
local MAT_SOMBRE = { 1, 0 }
local MAT_ARETE_DOUCE = { 30, 0.16 }

local sqrt, min = math.sqrt, math.min
local function eclairer(x, y, z, nx, ny, nz, mat)
    local d, s = AMBIANT, 0
    local vx, vy, vz = OX - x, OY - y, OZ - z
    local vl = sqrt(vx * vx + vy * vy + vz * vz)
    vx, vy, vz = vx / vl, vy / vl, vz / vl
    local e, f = mat[1], mat[2]
    for i = 1, #LUMIERES do
        local l = LUMIERES[i]
        local lx, ly, lz = l[1] - x, l[2] - y, l[3] - z
        local ll = sqrt(lx * lx + ly * ly + lz * lz)
        lx, ly, lz = lx / ll, ly / ll, lz / ll
        local nl = nx * lx + ny * ly + nz * lz
        if nl > 0 then
            d = d + l[4] * nl
            local hx, hy, hz = lx + vx, ly + vy, lz + vz
            local hl = sqrt(hx * hx + hy * hy + hz * hz)
            local nh = (nx * hx + ny * hy + nz * hz) / hl
            if nh > 0 then s = s + l[5] * f * nh ^ e end
        end
    end
    return min(d, 1.2), min(s, 1)
end





local lot
local versBase
local STRIDE = 10

local function sommet(p, n, uu, vv, mat)
    local px, py, pz, nx, ny, nz = p.x, p.y, p.z, n.x, n.y, n.z
    local bx, by, bz, cx, cy, cz = px, py, pz, nx, ny, nz
    local m = versBase
    if m then
        bx = m[1] * px + m[2] * py + m[3] * pz + m[4]
        by = m[5] * px + m[6] * py + m[7] * pz + m[8]
        bz = m[9] * px + m[10] * py + m[11] * pz + m[12]
        cx = m[1] * nx + m[2] * ny + m[3] * nz
        cy = m[5] * nx + m[6] * ny + m[7] * nz
        cz = m[9] * nx + m[10] * ny + m[11] * nz
    end
    local d, s = eclairer(bx, by, bz, cx, cy, cz, mat or MAT_MAT)
    local i = #lot
    lot[i + 1], lot[i + 2], lot[i + 3], lot[i + 4], lot[i + 5] = px, py, pz, nx, ny, nz
    lot[i + 7], lot[i + 8], lot[i + 9], lot[i + 10] = uu or 0, vv or 0, d, s
    lot[i + 6] = nz
end





local BLOC = 1200
local VP, VN = Vector(), Vector()
local pause

local function emettre(t, v0, v1, canal, lueur)
    local m = Mesh()
    mesh.Begin(m, MATERIAL_TRIANGLES, (v1 - v0) / 3)
    for tri_ = v0, v1 - 1, 3 do

        local ia, ib, ic = tri_ * STRIDE, (tri_ + 1) * STRIDE, (tri_ + 2) * STRIDE
        local ax, ay, az = t[ia + 1], t[ia + 2], t[ia + 3]
        local ux, uy, uz = t[ib + 1] - ax, t[ib + 2] - ay, t[ib + 3] - az
        local wx, wy, wz = t[ic + 1] - ax, t[ic + 2] - ay, t[ic + 3] - az
        local cx, cy, cz = uy * wz - uz * wy, uz * wx - ux * wz, ux * wy - uy * wx
        local sx = t[ia + 4] + t[ib + 4] + t[ic + 4]
        local sy = t[ia + 5] + t[ib + 5] + t[ic + 5]
        local sz = t[ia + 6] + t[ib + 6] + t[ic + 6]
        if cx * sx + cy * sy + cz * sz >= 0 then ib, ic = ic, ib end
        for k = 1, 3 do
            local j = k == 1 and ia or (k == 2 and ib or ic)
            VP:SetUnpacked(t[j + 1], t[j + 2], t[j + 3])
            VN:SetUnpacked(t[j + 4], t[j + 5], t[j + 6])
            mesh.Position(VP)
            mesh.Normal(VN)
            mesh.TexCoord(0, t[j + 7], t[j + 8])
            local c
            if canal == 1 then c = min(t[j + 9] / 1.2, 1)
            elseif canal == 2 then c = t[j + 10]
            else c = math.Clamp(lueur(t[j + 1], t[j + 2], t[j + 3], t[j + 4], t[j + 5], t[j + 6]), 0, 1) end
            c = math.floor(c * 255)
            mesh.Color(c, c, c, 255)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()
    return m
end

local function cuire(t, lueur, nom)
    local n = #t / STRIDE
    if n == 0 then return nil end
    local avecBrillance = false
    for i = 0, n - 1 do
        if t[i * STRIDE + 10] > 0.004 then avecBrillance = true break end
    end
    local blocs = {}
    for v0 = 0, n - 1, BLOC do
        local v1 = math.min(n, v0 + BLOC)
        local b = { emettre(t, v0, v1, 1) }
        pause(nom)
        if avecBrillance then b[2] = emettre(t, v0, v1, 2) pause(nom) end
        if lueur then b[3] = emettre(t, v0, v1, 3, lueur) pause(nom) end
        blocs[#blocs + 1] = b
    end
    return blocs
end



local function rectArrondi(cx, cy, l, h, r, pas)
    pas = pas or 10
    local pts = {}
    local coins = { { cx + l / 2 - r, cy + h / 2 - r, 0 }, { cx - l / 2 + r, cy + h / 2 - r, 90 },
        { cx - l / 2 + r, cy - h / 2 + r, 180 }, { cx + l / 2 - r, cy - h / 2 + r, 270 } }
    for _, c in ipairs(coins) do
        for i = 0, pas do
            local a = math.rad(c[3] + 90 * i / pas)
            local nx, ny = math.cos(a), math.sin(a)
            pts[#pts + 1] = { c[1] + nx * r, c[2] + ny * r, nx, ny }
        end
    end
    return pts
end


local function sdRect(x, y, cx, cy, l, h, r)
    local qx, qy = math.abs(x - cx) - (l / 2 - r), math.abs(y - cy) - (h / 2 - r)
    local ex, ey = math.max(qx, 0), math.max(qy, 0)
    return math.sqrt(ex * ex + ey * ey) + math.min(math.max(qx, qy), 0) - r
end


local function bord(rc, ox, oy, dx, dy)
    local a, b = 0, 1000
    for _ = 1, 44 do
        local m = (a + b) / 2
        if sdRect(ox + dx * m, oy + dy * m, rc[1], rc[2], rc[3], rc[4], rc[5]) < 0 then a = m else b = m end
    end
    local x, y = ox + dx * a, oy + dy * a
    local e = 1e-4
    local gx = sdRect(x + e, y, rc[1], rc[2], rc[3], rc[4], rc[5]) - sdRect(x - e, y, rc[1], rc[2], rc[3], rc[4], rc[5])
    local gy = sdRect(x, y + e, rc[1], rc[2], rc[3], rc[4], rc[5]) - sdRect(x, y - e, rc[1], rc[2], rc[3], rc[4], rc[5])
    local l = math.sqrt(gx * gx + gy * gy)
    return { x, y, gx / l, gy / l }
end






local function anneauPlan(int, ext, ox, oy, k, f, mat, N)
    local angles = {}
    N = N or 220
    for i = 0, N - 1 do angles[#angles + 1] = math.pi * 2 * i / N end
    for _, rc in ipairs({ int, ext }) do
        for _, p in ipairs(rectArrondi(rc[1], rc[2], rc[3], rc[4], rc[5], 8)) do
            angles[#angles + 1] = math.atan2(p[2] - oy, p[1] - ox) % (math.pi * 2)
        end
    end
    table.sort(angles)
    local rayons, interieur = {}, {}
    local avant
    for _, a in ipairs(angles) do
        if not avant or a - avant > 1e-4 then
            local dx, dy = math.cos(a), math.sin(a)
            local pi, pe = bord(int, ox, oy, dx, dy), bord(ext, ox, oy, dx, dy)
            rayons[#rayons + 1] = { pi[1], pi[2], pe[1], pe[2] }
            interieur[#interieur + 1] = pi
            avant = a
        end
    end
    local function pt(i, j)
        local r = rayons[i]
        local t = j / k
        return r[1] + (r[3] - r[1]) * t, r[2] + (r[4] - r[2]) * t
    end
    local function s(x, y) local p, nn, uu, vv = f(x, y) sommet(p, nn, uu, vv, mat) end
    local n = #rayons
    for i = 1, n do
        if i % 16 == 0 then pause("anneaux") end
        local i2 = i % n + 1
        for j = 0, k - 1 do
            local x1, y1 = pt(i, j)
            local x2, y2 = pt(i2, j)
            local x3, y3 = pt(i2, j + 1)
            local x4, y4 = pt(i, j + 1)
            s(x1, y1) s(x2, y2) s(x3, y3)
            s(x1, y1) s(x3, y3) s(x4, y4)
        end
    end
    return interieur
end


local function facePleine(cont, cx, cy, k, f, mat)
    local n = #cont
    for j = 0, k - 1 do
        pause("faces")
        local t0, t1 = j / k, (j + 1) / k
        for i = 1, n do
            local a, b = cont[i], cont[i % n + 1]
            local function p(q, t) return cx + (q[1] - cx) * t, cy + (q[2] - cy) * t end
            local ax0, ay0 = p(a, t0)
            local bx0, by0 = p(b, t0)
            local ax1, ay1 = p(a, t1)
            local bx1, by1 = p(b, t1)
            local function s(x, y) local pp, nn, uu, vv = f(x, y) sommet(pp, nn, uu, vv, mat) end
            if j == 0 then
                s(cx, cy) s(ax1, ay1) s(bx1, by1)
            else
                s(ax0, ay0) s(bx0, by0) s(bx1, by1)
                s(ax0, ay0) s(bx1, by1) s(ax1, ay1)
            end
        end
    end
end


local function paroi(A, B, mat)
    for i = 1, #A do
        local j = i % #A + 1
        local a1, a2, b1, b2 = A[i], A[j], B[i], B[j]
        sommet(a1.p, a1.n, a1.u, a1.v, mat) sommet(b1.p, b1.n, b1.u, b1.v, mat) sommet(b2.p, b2.n, b2.u, b2.v, mat)
        sommet(a1.p, a1.n, a1.u, a1.v, mat) sommet(b2.p, b2.n, b2.u, b2.v, mat) sommet(a2.p, a2.n, a2.u, a2.v, mat)
    end
end



local function quart(cont, zFlanc, zFace, r, pas, construireP)
    local anneaux = {}
    for i = 0, pas do
        local a = math.rad(90 * i / pas)
        local retrait = r - math.cos(a) * r
        local dz = math.sin(a) * r
        local nz = math.sin(a)
        local nh = math.cos(a)
        local sens = zFace > zFlanc and 1 or -1
        local an = {}
        for k, p in ipairs(cont) do
            an[k] = construireP(p[1] - p[3] * retrait, p[2] - p[4] * retrait, zFlanc + sens * dz, p[3] * nh, p[4] * nh, sens * nz)
        end
        anneaux[#anneaux + 1] = an
    end
    return anneaux
end


local dalle


local function uvPlateau(x, y) return (x / MM + C.W / 2) / C.W, (C.D / 2 - y / MM) / C.D end
local function uvClavier(x, y)
    return (C.CL_OX + (x / MM - C.CL_X0) * C.CL_ECH) / C.CL_W, (C.CL_OY + (C.CL_Y0 - y / MM) * C.CL_ECH) / C.CL_H
end
local function uvDessous(x, y) return (x / MM + C.W / 2) / C.W, (y / MM + C.D / 2) / C.D end
local function uvCapot(x, v) return (C.W / 2 - x / MM) / C.W, (C.V1 - v / MM) / (C.V1 - C.V0) end
local function uvCadre(x, v) return (x / MM + C.W / 2) / C.W, (C.V1 - v / MM) / (C.V1 - C.V0) end


local function matriceCapot(ouverture)
    local t = math.rad(ouverture)
    local V = Vector(0, -math.cos(t), math.sin(t))
    local N = Vector(0, -math.sin(t), -math.cos(t))
    local P = Vector(0, u(C.PIVOT_Y), u(C.PIVOT_Z))
    local m = Matrix()

    m:SetUnpacked(1, 0, 0, P.x,
        0, V.y, N.y, P.y,
        0, V.z, N.z, P.z,
        0, 0, 0, 1)
    return m
end
M.MatriceCapot = matriceCapot


local function lueurPlateau(x, y, z, nx, ny, nz)
    local dy = (u(C.PIVOT_Y) - y) / u(C.D)
    local face = math.max(0, nz) * 0.8 + math.max(0, ny) * 0.6
    local cote = 1 - math.min(1, math.abs(x) / u(C.W * 0.62)) ^ 2
    return (1 - math.Clamp(dy, 0, 1)) ^ 2.2 * face * (0.35 + 0.65 * cote)
end




M.Chronos = {}
local tMorceau
pause = function(nom)
    if nom and tMorceau then M.Chronos[nom] = (M.Chronos[nom] or 0) + (SysTime() - tMorceau) * 1000 end
    if coroutine.running() then coroutine.yield() end
    tMorceau = SysTime()
end

local function construire()
    tMorceau = SysTime()
    local mg = {}
    local W, D, T = u(C.W), u(C.D), u(C.T)
    local RC, RT, RB = u(C.RC), u(C.RT), u(C.RB)
    local LT = u(C.LT)


    versBase = nil
    lot = {}
    local cont = rectArrondi(0, 0, W, D, RC, 10)
    local function P(x, y, z, nx, ny, nz) return { p = Vector(x, y, z), n = Vector(nx, ny, nz), u = 0, v = 0 } end
    local bas = quart(cont, -T + RB, -T, RB, 7, P)
    local haut = quart(cont, -RT, 0, RT, 5, P)

    local flanc = {}
    for k, p in ipairs(cont) do flanc[k] = P(p[1], p[2], -T / 2 - u(0.6), p[3], p[4], 0) end
    for i = #bas, 2, -1 do paroi(bas[i], bas[i - 1], MAT_ARETE) end
    paroi(bas[1], flanc, MAT_MAT)
    paroi(flanc, haut[1], MAT_MAT)
    for i = 1, #haut - 1 do paroi(haut[i], haut[i + 1], MAT_ARETE) end
    mg.flancs = cuire(lot)
    pause("flancs")


    lot = {}
    local cv = C.cuve
    local cuveL, cuveH = u(cv[3] - cv[1]), u(cv[4] - cv[2])
    local cuveX, cuveY = u(cv[1] + cv[3]) / 2, u(cv[2] + cv[4]) / 2
    local rCuve = u(2.6)
    local up = Vector(0, 0, 1)
    local contCuve = anneauPlan({ cuveX, cuveY, cuveL, cuveH, rCuve }, { 0, 0, W - RT * 2, D - RT * 2, RC - RT }, cuveX, cuveY, 9,
        function(x, y)
            local uu, vv = uvPlateau(x, y)
            return Vector(x, y, 0), up, uu, vv
        end, MAT_MAT)
    mg.dessus = cuire(lot, lueurPlateau)
    pause("dessus")


    lot = {}
    local prof = u(C.CUVE_PROF)
    local A, B, Cc = {}, {}, {}
    for i, p in ipairs(contCuve) do
        local uu, vv = uvPlateau(p[1], p[2])

        A[i] = { p = Vector(p[1], p[2], 0), n = Vector(-p[3] * 0.5, -p[4] * 0.5, 0.85):GetNormalized(), u = uu, v = vv }
        B[i] = { p = Vector(p[1] - p[3] * u(0.3), p[2] - p[4] * u(0.3), -u(0.3)), n = Vector(-p[3], -p[4], 0.2):GetNormalized(), u = uu, v = vv }
        Cc[i] = { p = Vector(p[1] - p[3] * u(0.3), p[2] - p[4] * u(0.3), -prof), n = Vector(-p[3], -p[4], 0), u = uu, v = vv }
    end
    paroi(A, B, MAT_ARETE)
    paroi(B, Cc, MAT_MAT)
    local fond = {}
    for i, p in ipairs(contCuve) do fond[i] = { p[1] - p[3] * u(0.3), p[2] - p[4] * u(0.3) } end
    facePleine(fond, cuveX, cuveY, 4, function(x, y)
        local uu, vv = uvPlateau(x, y)
        return Vector(x, y, -prof), up, uu, vv
    end, MAT_MAT)

    local by0, by1 = u(C.boutons[1]), u(C.boutons[2])
    local contB = rectArrondi(0, (by0 + by1) / 2, u(117.2), by1 - by0, u(2.2), 5)
    local A2, B2 = {}, {}
    for i, p in ipairs(contB) do
        local uu, vv = uvPlateau(p[1], p[2])
        A2[i] = { p = Vector(p[1], p[2], 0.002), n = Vector(-p[3] * 0.4, -p[4] * 0.4, 0.9):GetNormalized(), u = uu, v = vv }
        B2[i] = { p = Vector(p[1], p[2], -u(0.9)), n = Vector(-p[3], -p[4], 0), u = uu, v = vv }
    end
    paroi(A2, B2, MAT_MAT)
    mg.cuve = cuire(lot, lueurPlateau)
    pause("cuve")


    local dessus, flancs = {}, {}
    local zHaut = u(C.TOUCHE_HAUT)
    for k, t in ipairs(PC.Touches) do
        local bouton = t[2] == 1
        local zt = bouton and u(0.25) or zHaut
        local zb = bouton and -u(0.9) or (-prof + u(0.1))
        local pts, tris = t[7], t[8]
        local n = #pts / 2
        local cnt = {}
        for i = 1, n do cnt[i] = { u(pts[i * 2 - 1]), u(pts[i * 2]) } end

        local nor = {}
        for i = 1, n do
            local a, b = cnt[(i - 2) % n + 1], cnt[i % n + 1]
            local dx, dy = b[1] - a[1], b[2] - a[2]
            local l = math.sqrt(dx * dx + dy * dy)
            nor[i] = { dy / l, -dx / l }
        end
        local biseau = u(0.38)
        lot = dessus

        local plat = {}
        for i = 1, n do plat[i] = Vector(cnt[i][1] - nor[i][1] * biseau, cnt[i][2] - nor[i][2] * biseau, zt) end
        for k = 1, #tris, 3 do
            for q = 0, 2 do
                local p = plat[tris[k + q]]
                local uu, vv = uvClavier(p.x, p.y)
                sommet(p, up, uu, vv, MAT_TOUCHE)
            end
        end

        local R1, R2, R3 = {}, {}, {}
        for i = 1, n do
            local nx, ny = nor[i][1], nor[i][2]
            local p1 = plat[i]
            local p2 = Vector(cnt[i][1] - nx * biseau * 0.3, cnt[i][2] - ny * biseau * 0.3, zt - u(0.12))
            local p3 = Vector(cnt[i][1], cnt[i][2], zt - u(0.38))
            local u1, v1 = uvClavier(p1.x, p1.y)
            local u2, v2 = uvClavier(p2.x, p2.y)
            local u3, v3 = uvClavier(p3.x, p3.y)
            R1[i] = { p = p1, n = Vector(nx * 0.25, ny * 0.25, 0.97):GetNormalized(), u = u1, v = v1 }
            R2[i] = { p = p2, n = Vector(nx * 0.7, ny * 0.7, 0.7):GetNormalized(), u = u2, v = v2 }
            R3[i] = { p = p3, n = Vector(nx, ny, 0.25):GetNormalized(), u = u3, v = v3 }
        end
        paroi(R1, R2, MAT_ARETE)
        paroi(R2, R3, MAT_ARETE)

        lot = flancs
        local F1, F2 = {}, {}
        for i = 1, n do
            local nx, ny = nor[i][1], nor[i][2]
            F1[i] = { p = R3[i].p, n = Vector(nx, ny, 0.1):GetNormalized() }
            F2[i] = { p = Vector(cnt[i][1] + nx * u(0.3), cnt[i][2] + ny * u(0.3), zb), n = Vector(nx, ny, 0.1):GetNormalized() }
        end
        paroi(F1, F2, MAT_MAT)
        if k % 3 == 0 then pause("touches") end
    end

    mg.touches = cuire(dessus, lueurPlateau)
    pause("touches (cuisson)")
    mg.flancsTouches = cuire(flancs)
    pause("flancs des touches")


    lot = {}
    local nx0, ny0 = u(C.NUB_X), u(C.NUB_Y)
    local rN = u(3.0)
    local zN = zHaut + u(0.55)
    local profil = { { 1.0, -prof, 0 }, { 1.0, zN - u(0.7), 0 }, { 0.93, zN - u(0.25), 0.55 }, { 0.62, zN - u(0.04), 0.9 }, { 0, zN, 1 } }
    local seg = 20
    local anneaux = {}
    for k, pr in ipairs(profil) do
        local an = {}
        for i = 1, seg do
            local a = math.pi * 2 * (i - 1) / seg
            local c, s = math.cos(a), math.sin(a)
            local nh = math.sqrt(math.max(0, 1 - pr[3] * pr[3]))
            an[i] = { p = Vector(nx0 + c * rN * pr[1], ny0 + s * rN * pr[1], pr[2]), n = Vector(c * nh, s * nh, pr[3]), u = 0, v = 0 }
        end
        anneaux[k] = an
    end
    for k = 1, #anneaux - 1 do paroi(anneaux[k], anneaux[k + 1], MAT_CAOUTCHOUC) end
    mg.nub = cuire(lot)
    pause("nub")


    lot = {}
    local contDessous = rectArrondi(0, 0, W - RB * 2, D - RB * 2, RC - RB, 10)
    local fondB = {}
    for i, p in ipairs(contDessous) do fondB[i] = { p[1], p[2] } end
    local downV = Vector(0, 0, -1)
    facePleine(fondB, 0, 0, 5, function(x, y)
        local uu, vv = uvDessous(x, y)
        return Vector(x, y, -T), downV, uu, vv
    end, MAT_CAOUTCHOUC)
    mg.dessous = cuire(lot)
    pause("dessous")


    lot = {}
    local zc = (-T + RB + -RT) / 2
    local function port(nom, cote, y)
        local q = C.ports[nom]

        local mu, mv = (q[3] - q[1]) / q[5], (q[4] - q[2]) / q[6]
        local u0, v0, u1, v1 = q[1] + mu, q[2] + mv, q[3] - mu, q[4] - mv
        local lw, lh = u(q[5] - 2), u(q[6] - 2)
        local x = cote * (W / 2 + u(0.03))
        local nrm = Vector(cote, 0, 0)
        local y0, y1 = u(y) - lw / 2, u(y) + lw / 2

        local ua, ub = u0, u1
        if cote > 0 then ua, ub = u1, u0 end
        local p00, p10 = Vector(x, y0, zc - lh / 2), Vector(x, y1, zc - lh / 2)
        local p01, p11 = Vector(x, y0, zc + lh / 2), Vector(x, y1, zc + lh / 2)
        sommet(p00, nrm, ub, v1) sommet(p10, nrm, ua, v1) sommet(p11, nrm, ua, v0)
        sommet(p00, nrm, ub, v1) sommet(p11, nrm, ua, v0) sommet(p01, nrm, ub, v0)
    end
    port("usbc", -1, 88) port("usbc", -1, 75) port("usba", -1, 52) port("hdmi", -1, 28)
    port("usba", 1, 58) port("jack", 1, 36)
    mg.ports = cuire(lot)
    pause("ports")


    local mc = matriceCapot(M.OUVERTURE)
    versBase = { mc:Unpack() }
    local Vm0, Vm1 = u(C.V0), u(C.V1)
    local vc, hc = (Vm0 + Vm1) / 2, Vm1 - Vm0
    local contC = rectArrondi(0, vc, W, hc, RC, 10)
    local RD, RF = u(2.0), u(0.7)
    local function Pc(x, v, n, nx, nv, nn) return { p = Vector(x, v, n), n = Vector(nx, nv, nn), u = 0, v = 0 } end

    lot = {}
    local dos = quart(contC, -LT / 2 + RD, -LT / 2, RD, 7, Pc)
    local face = quart(contC, LT / 2 - RF, LT / 2, RF, 4, Pc)
    local milieu = {}
    for k, p in ipairs(contC) do milieu[k] = Pc(p[1], p[2], 0, p[3], p[4], 0) end
    for i = #dos, 2, -1 do paroi(dos[i], dos[i - 1], MAT_ARETE) end
    paroi(dos[1], milieu, MAT_MAT)
    paroi(milieu, face[1], MAT_MAT)
    for i = 1, #face - 1 do paroi(face[i], face[i + 1], MAT_ARETE_DOUCE) end
    mg.capotFlancs = cuire(lot)
    pause("capotFlancs")


    lot = {}
    local contDos = rectArrondi(0, vc, W - RD * 2, hc - RD * 2, RC - RD, 10)
    local fd = {}
    for i, p in ipairs(contDos) do fd[i] = { p[1], p[2] } end
    local nDos = Vector(0, 0, -1)
    facePleine(fd, 0, vc, 6, function(x, v)
        local uu, vv = uvCapot(x, v)
        return Vector(x, v, -LT / 2), nDos, uu, vv
    end, MAT_MAT)
    mg.capotDos = cuire(lot)
    pause("capotDos")


    lot = {}
    local dl, dh = u(C.DALLE_L), u(C.DALLE_H)
    local dv0 = u(C.DALLE_V0)
    local dvc = dv0 + dh / 2
    local nFace = Vector(0, 0, 1)
    local contDalle = anneauPlan({ 0, dvc, dl + u(1.2), dh + u(1.2), u(0.6) }, { 0, vc, W - RF * 2, hc - RF * 2, RC - RF }, 0, dvc, 6,
        function(x, v)
            local uu, vv = uvCadre(x, v)
            return Vector(x, v, LT / 2), nFace, uu, vv
        end, MAT_MAT)

    local Ad, Bd = {}, {}
    for i, p in ipairs(contDalle) do
        local uu, vv = uvCadre(p[1], p[2])
        Ad[i] = { p = Vector(p[1], p[2], LT / 2), n = Vector(-p[3], -p[4], 0.4):GetNormalized(), u = uu, v = vv }
        Bd[i] = { p = Vector(p[1], p[2], LT / 2 - u(0.35)), n = Vector(-p[3], -p[4], 0), u = uu, v = vv }
    end
    paroi(Ad, Bd, MAT_SOMBRE)




    local zFond = LT / 2 - u(0.45)
    anneauPlan({ 0, dvc, dl - u(0.4), dh - u(0.4), u(0.05) }, { 0, dvc, dl + u(1.6), dh + u(1.6), u(0.8) }, 0, dvc, 1,
        function(x, v)
            local uu, vv = uvCadre(x, v)
            return Vector(x, v, zFond), nFace, uu, vv
        end, MAT_SOMBRE, 96)
    mg.cadre = cuire(lot)
    pause("cadre")
    versBase = nil
    lot = nil

    mg.dalle = dalle()
    return mg
end



function dalle()
    local dl, dh, dv0 = u(C.DALLE_L), u(C.DALLE_H), u(C.DALLE_V0)
    local zD = u(C.LT) / 2 - u(0.35)
    local x0, x1, v0, v1 = -dl / 2, dl / 2, dv0, dv0 + dh
    local nFace = Vector(0, 0, 1)
    local m = Mesh()
    m:BuildFromTriangles({
        { pos = Vector(x0, v0, zD), normal = nFace, u = 0, v = 1, color = color_white },
        { pos = Vector(x1, v1, zD), normal = nFace, u = 1, v = 0, color = color_white },
        { pos = Vector(x1, v0, zD), normal = nFace, u = 1, v = 1, color = color_white },
        { pos = Vector(x0, v0, zD), normal = nFace, u = 0, v = 1, color = color_white },
        { pos = Vector(x0, v1, zD), normal = nFace, u = 0, v = 0, color = color_white },
        { pos = Vector(x1, v1, zD), normal = nFace, u = 1, v = 0, color = color_white },
    })
    return m
end







local RIG_LEGER = {
    lumieres = { { 0, 0, u(650), 0.40, 0.6 }, { u(-200), u(-450), u(250), 0.22, 0.5 }, { u(150), u(520), u(320), 0.40, 1.0 } },
    oeil = { 0, u(420), u(380) }, ambiant = 0.38,
}

local function construireLeger()
    tMorceau = SysTime()
    local mg = {}
    local garde = { LUMIERES, OX, OY, OZ, AMBIANT }
    LUMIERES, OX, OY, OZ, AMBIANT = RIG_LEGER.lumieres, RIG_LEGER.oeil[1], RIG_LEGER.oeil[2], RIG_LEGER.oeil[3], RIG_LEGER.ambiant
    local W, D, T = u(C.W), u(C.D), u(C.T)
    local RC, RT, RB = u(C.RC), u(C.RT), u(C.RB)
    local LT = u(C.LT)
    local up, bas_ = Vector(0, 0, 1), Vector(0, 0, -1)
    local function P(x, y, z, nx, ny, nz) return { p = Vector(x, y, z), n = Vector(nx, ny, nz), u = 0, v = 0 } end

    versBase = nil
    lot = {}
    local cont = rectArrondi(0, 0, W, D, RC, 3)
    local bas = quart(cont, -T + RB, -T, RB, 2, P)
    local haut = quart(cont, -RT, 0, RT, 2, P)
    for i = #bas, 2, -1 do paroi(bas[i], bas[i - 1], MAT_ARETE) end
    paroi(bas[1], haut[1], MAT_MAT)
    for i = 1, #haut - 1 do paroi(haut[i], haut[i + 1], MAT_ARETE) end
    mg.flancs = cuire(lot, nil, "léger")

    lot = {}
    local fd = {}
    for i, p in ipairs(rectArrondi(0, 0, W - RT * 2, D - RT * 2, RC - RT, 3)) do fd[i] = { p[1], p[2] } end
    facePleine(fd, 0, 0, 2, function(x, y)
        local uu, vv = uvPlateau(x, y)
        return Vector(x, y, 0), up, uu, vv
    end, MAT_MAT)
    mg.dessus = cuire(lot, nil, "léger")

    lot = {}
    local fb = {}
    for i, p in ipairs(rectArrondi(0, 0, W - RB * 2, D - RB * 2, RC - RB, 3)) do fb[i] = { p[1], p[2] } end
    facePleine(fb, 0, 0, 1, function(x, y)
        local uu, vv = uvDessous(x, y)
        return Vector(x, y, -T), bas_, uu, vv
    end, MAT_CAOUTCHOUC)
    mg.dessous = cuire(lot, nil, "léger")


    local mc = matriceCapot(M.OUVERTURE)
    versBase = { mc:Unpack() }
    local Vm0, Vm1 = u(C.V0), u(C.V1)
    local vc, hc = (Vm0 + Vm1) / 2, Vm1 - Vm0
    local contC = rectArrondi(0, vc, W, hc, RC, 3)
    local RD, RF = u(2.0), u(0.7)
    lot = {}
    local dos = quart(contC, -LT / 2 + RD, -LT / 2, RD, 2, P)
    local face = quart(contC, LT / 2 - RF, LT / 2, RF, 1, P)
    for i = #dos, 2, -1 do paroi(dos[i], dos[i - 1], MAT_ARETE) end
    paroi(dos[1], face[1], MAT_MAT)
    for i = 1, #face - 1 do paroi(face[i], face[i + 1], MAT_ARETE) end
    mg.capotFlancs = cuire(lot, nil, "léger")

    lot = {}
    local fdo = {}
    for i, p in ipairs(rectArrondi(0, vc, W - RD * 2, hc - RD * 2, RC - RD, 3)) do fdo[i] = { p[1], p[2] } end
    local nDos = Vector(0, 0, -1)
    facePleine(fdo, 0, vc, 2, function(x, v)
        local uu, vv = uvCapot(x, v)
        return Vector(x, v, -LT / 2), nDos, uu, vv
    end, MAT_MAT)
    mg.capotDos = cuire(lot, nil, "léger")

    lot = {}
    local dl, dh, dv0 = u(C.DALLE_L), u(C.DALLE_H), u(C.DALLE_V0)
    local dvc = dv0 + dh / 2
    anneauPlan({ 0, dvc, dl, dh, u(0.6) }, { 0, vc, W - RF * 2, hc - RF * 2, RC - RF }, 0, dvc, 1, function(x, v)
        local uu, vv = uvCadre(x, v)
        return Vector(x, v, LT / 2), up, uu, vv
    end, MAT_MAT, 40)
    mg.cadre = cuire(lot, nil, "léger")
    versBase = nil
    lot = nil
    LUMIERES, OX, OY, OZ, AMBIANT = garde[1], garde[2], garde[3], garde[4], garde[5]
    mg.dalle = dalle()
    return mg
end


local function textureData(nom)
    local t = PC.Textures and PC.Textures[nom]
    if not t or not t.n then return nil end
    local morceaux = {}
    for i = 1, t.n do
        if not t[i] then return nil end
        morceaux[i] = t[i]
    end
    local brut = util.Base64Decode(table.concat(morceaux))
    if not brut then return nil end
    file.CreateDir("kvn_hacker")
    local chemin = "kvn_hacker/pc_" .. nom .. ".png"
    if file.Size(chemin, "DATA") ~= #brut then file.Write(chemin, brut) end
    local m = Material("../data/" .. chemin, "smooth mips")
    if not m or m:IsError() then return nil end
    return m:GetTexture("$basetexture")
end


local mat = {}
local function unlit(nom, tex, cles)
    if mat[nom] then return mat[nom] end
    cles = cles or {}
    cles["$basetexture"] = "color/white"
    cles["$vertexcolor"] = 1
    local m = CreateMaterial("kvn_hacker_pc_" .. nom .. "_" .. VERSION, "UnlitGeneric", cles)
    local t = tex and textureData(tex)
    if t then m:SetTexture("$basetexture", t) end
    if tex then pause("texture " .. tex) end
    mat[nom] = m
    return m
end
local TEXTURES = {
    complet = { "plateau", "clavier", "capot", "cadre", "dessous" },
    leger = { "plateau_leger", "capot_leger", "cadre_leger", "dessous_leger" },
}
local function materiaux(niveau)
    for _, nom in ipairs(TEXTURES[niveau]) do unlit(nom, nom) end
    unlit("uni")
    unlit("ajout", nil, { ["$additive"] = 1 })
    if not mat.voyant then
        mat.voyant = CreateMaterial("kvn_hacker_pc_voyant_" .. VERSION, "UnlitGeneric", {
            ["$basetexture"] = "sprites/light_glow02", ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1 })
    end
end





local maillages, chantiers, file_ = {}, {}, {}
function M.Pret(niveau) return maillages[niveau or "complet"] ~= nil end


local echecs = {}
function M.Preparer(niveau)
    niveau = niveau or "complet"
    if maillages[niveau] or chantiers[niveau] or echecs[niveau] then return end
    chantiers[niveau] = coroutine.create(function()
        local debut = SysTime()
        tMorceau = SysTime()
        materiaux(niveau)
        maillages[niveau] = niveau == "leger" and construireLeger() or construire()
        M.Chronos["total " .. niveau] = (SysTime() - debut) * 1000
    end)
    file_[#file_ + 1] = niveau
    hook.Add("Think", "KvnHackerPC_Construire", function()
        local t0 = SysTime()
        while file_[1] and SysTime() - t0 < 0.002 do
            local n = file_[1]
            local co = chantiers[n]
            local ok, err = coroutine.resume(co)
            if not ok then
                echecs[n] = true
                ErrorNoHalt("[Kaven Hacker PC] construction du modèle (" .. n .. ") : " .. tostring(err) .. "\n")
            end
            if not ok or coroutine.status(co) == "dead" then
                chantiers[n] = nil
                table.remove(file_, 1)
            end
        end
        if not file_[1] then hook.Remove("Think", "KvnHackerPC_Construire") end
    end)
end




local function niveauLumiere(pos, plancher)
    local l = render.GetLightColor(pos)
    local t = (l.x + l.y + l.z) / 3
    return math.Clamp(0.42 + t * 1.15, math.max(0.42, plancher or 0), 1.05)
end
M.NiveauLumiere = niveauLumiere

local vtmp = Vector()
local function passe(g, m, r, gg, b)
    if not g then return end
    vtmp:SetUnpacked(r, gg, b)
    m:SetVector("$color", vtmp)
    render.SetMaterial(m)
    for i = 1, #g do g[i][1]:Draw() end
end
local function ajoute(g, k, r, gg, b)
    if not g then return end
    vtmp:SetUnpacked(r, gg, b)
    mat.ajout:SetVector("$color", vtmp)
    render.SetMaterial(mat.ajout)
    for i = 1, #g do
        local m = g[i][k]
        if m then m:Draw() end
    end
end
local function brille(g, f) ajoute(g, 2, f, f, f) end
local function lueur(g, r, gg, b) ajoute(g, 3, r, gg, b) end


local NOIR_FLANC, NOIR_TOUCHE = 0.15, 0.115
local POS_VOYANT = Vector(u(C.VOYANT_X), u(C.VOYANT_V), -u(C.LT) / 2 - 0.004)
local DOS = Vector(0, 0, -1)
local couleurVoyant, couleurHalo = Color(255, 60, 50), Color(255, 30, 30)












local matCapot = Matrix()
local derniereOuverture
function M.Dessiner(matrice, o)
    local niveau = o.leger and "leger" or "complet"
    local mg = maillages[niveau]
    if not mg then
        M.Preparer(niveau)

        if o.leger and maillages.complet then mg, niveau = maillages.complet, "complet" else return false end
    end
    local leger = niveau == "leger"
    local nl = o.lumiere or niveauLumiere(o.posLumiere or matrice:GetTranslation(), o.plancher)
    local ouverture = o.ouverture or M.OUVERTURE
    if derniereOuverture ~= ouverture then
        derniereOuverture = ouverture
        matCapot = matriceCapot(ouverture)
    end
    local b = 0.6 + nl * 0.4
    local fl = NOIR_FLANC * nl
    cam.PushModelMatrix(matrice, true)
        passe(mg.flancs, mat.uni, fl, fl, fl * 1.04)
        if leger then
            passe(mg.dessus, mat.plateau_leger, nl, nl, nl)
            passe(mg.dessous, mat.dessous_leger, nl, nl, nl)
            brille(mg.flancs, b)
        else
            passe(mg.dessus, mat.plateau, nl, nl, nl)
            passe(mg.cuve, mat.plateau, nl, nl, nl)
            passe(mg.dessous, mat.dessous, nl, nl, nl)
            passe(mg.touches, mat.clavier, nl, nl, nl)
            local nt = NOIR_TOUCHE * nl
            passe(mg.flancsTouches, mat.uni, nt, nt, nt)
            passe(mg.nub, mat.uni, 0.62 * nl, 0.07 * nl, 0.09 * nl)
            passe(mg.ports, mat.clavier, nl, nl, nl)
            brille(mg.flancs, b)
            brille(mg.dessus, b)
            brille(mg.touches, b)
            brille(mg.flancsTouches, b * 0.6)
            brille(mg.nub, b * 0.5)
            local lu = o.lueur or 0
            if lu > 0 then
                lueur(mg.dessus, 0.05 * lu, 0.16 * lu, 0.09 * lu)
                lueur(mg.cuve, 0.03 * lu, 0.10 * lu, 0.06 * lu)
                lueur(mg.touches, 0.07 * lu, 0.22 * lu, 0.12 * lu)
            end
        end
        cam.PushModelMatrix(matCapot, true)
            passe(mg.capotFlancs, mat.uni, fl, fl, fl * 1.04)
            passe(mg.capotDos, leger and mat.capot_leger or mat.capot, nl, nl, nl)
            passe(mg.cadre, leger and mat.cadre_leger or mat.cadre, nl, nl, nl)
            brille(mg.capotFlancs, b)
            if not leger then
                brille(mg.capotDos, b)
                brille(mg.cadre, b * 0.7)
            end
            if o.ecran then
                render.SetMaterial(o.ecran)
                mg.dalle:Draw()
            end
            local v = o.voyant or 0
            if v > 0 then
                render.SetMaterial(mat.voyant)
                couleurVoyant.a, couleurHalo.a = 255 * v, 60 * v
                render.DrawQuadEasy(POS_VOYANT, DOS, 0.07, 0.07, couleurVoyant, 0)
                render.DrawQuadEasy(POS_VOYANT, DOS, 0.3, 0.3, couleurHalo, 0)
            end
        cam.PopModelMatrix()
    cam.PopModelMatrix()
    return true
end


function M.CoinsDalle()
    local dl, dh, dv0 = u(C.DALLE_L), u(C.DALLE_H), u(C.DALLE_V0)
    local zD = u(C.LT) / 2 - u(0.35)
    local m = matriceCapot(M.OUVERTURE)
    return m * Vector(-dl / 2, dv0 + dh, zD), m * Vector(dl / 2, dv0 + dh, zD), m * Vector(dl / 2, dv0, zD), m * Vector(-dl / 2, dv0, zD)
end

function M.Reconstruire()
    maillages, chantiers, file_, mat = {}, {}, {}, {}
    M.Chronos = {}
end

