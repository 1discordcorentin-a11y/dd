-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_tab_modele.lua











































KvnTueur = KvnTueur or {}
KvnTueur.Tab = KvnTueur.Tab or {}
KvnTueur.Tab.Modele = KvnTueur.Tab.Modele or {}
local MD = KvnTueur.Tab.Modele
local VERSION = "1"

local sqrt, max, min, floor, cos, sin, rad, pi = math.sqrt, math.max, math.min, math.floor, math.cos, math.sin, math.rad, math.pi





local MM = 1 / 25.4
local L = 281.6 * MM
local BORD = 9.0 * MM
local AL = L - 2 * BORD
local AH = AL / 1.5
local H = AH + 2 * BORD
local E = 5.6 * MM
local RC = 18 * MM
local RB, RF = 1.3 * MM, 0.75 * MM


local AR = RC - BORD
local PAS = 20
local CAMX, CAMY, CAMT, CAMR = L / 2 - 22 * MM, H / 2 - 22 * MM, 30 * MM, 8.5 * MM
local CAMH = 1.3 * MM
local OBJECTIFS = { { -6.8 * MM, -6.8 * MM }, { -6.8 * MM, 6.8 * MM } }
local OBJ_R, OBJ_VERRE, OBJ_H = 6.3 * MM, 5.55 * MM, 0.9 * MM
local MARQUE_L, MARQUE_H = 46 * MM, 11.5 * MM
local BOUTONS = {
    { L / 2, H / 2 - 36 * MM, 12 * MM, "d" },
    { L / 2 - 43 * MM, H / 2, 10 * MM, "h" },
    { L / 2 - 56.5 * MM, H / 2, 10 * MM, "h" },
}
MD.L, MD.H, MD.E, MD.AL, MD.AH, MD.BORD = L, H, E, AL, AH, BORD
MD.AR, MD.RC = AR, RC





local function contour(cx, cy, l, h, r, pas)
    pas = pas or PAS
    local pts = {}
    for _, c in ipairs({ { l / 2, h / 2, 0 }, { -l / 2, h / 2, 90 }, { -l / 2, -h / 2, 180 }, { l / 2, -h / 2, 270 } }) do
        local sx = (c[3] == 0 or c[3] == 270) and -1 or 1
        local sy = (c[3] == 0 or c[3] == 90) and -1 or 1
        local ox, oy = cx + c[1] + sx * r, cy + c[2] + sy * r
        for i = 0, pas do
            local a = rad(c[3] + 90 * i / pas)
            pts[#pts + 1] = { ox + cos(a) * r, oy + sin(a) * r, cos(a), sin(a) }
        end
    end
    return pts
end


local function abscisses(pts)
    local u, total = { 0 }, 0
    for i = 2, #pts + 1 do
        local a, b = pts[i - 1], pts[(i - 1) % #pts + 1]
        total = total + sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
        u[i] = total
    end
    for i = 1, #u do u[i] = u[i] / total end
    return u
end

local function V(x, y, z, nx, ny, nz, u, v)
    return { pos = Vector(x, y, z), normal = Vector(nx, ny, nz):GetNormalized(), u = u or 0, v = v or 0, color = color_white }
end


local tris
local function tri(a, b, c)
    local ab, ac = b.pos - a.pos, c.pos - a.pos
    if ab:Cross(ac):Dot(a.normal + b.normal + c.normal) < 0 then b, c = c, b end
    tris[#tris + 1] = a
    tris[#tris + 1] = b
    tris[#tris + 1] = c
end



local SK = Vector(-0.45, 0.62, 0.64):GetNormalized()
local SR = Vector(0.55, 0.52, -0.65):GetNormalized()
local SF = Vector(0.65, -0.45, 0.35):GetNormalized()
local H1 = (SK + Vector(0, 0, 1)):GetNormalized()
local H2 = (SR + Vector(0, 0, -1)):GetNormalized()
local H3 = (Vector(-0.9, 0.3, 0.3):GetNormalized() + Vector(0, 0, 1)):GetNormalized()
local SB = Vector(-0.3, 0.4, -0.85):GetNormalized()
local function studio(n)
    local d = 0.36 + 0.56 * max(0, n:Dot(SK)) + 0.40 * max(0, n:Dot(SR)) + 0.16 * max(0, n:Dot(SF)) + 0.30 * max(0, n:Dot(SB))
    local s = 0.85 * max(0, n:Dot(H1)) ^ 42 + 0.7 * max(0, n:Dot(H2)) ^ 36 + 0.45 * max(0, n:Dot(H3)) ^ 60
    return min(d, 1.15), min(s, 1)
end






local function poli(n)
    local k = 0.06 + 1.05 * max(0, n:Dot(SK)) ^ 3 + 0.85 * max(0, n:Dot(SR)) ^ 3 + 0.95 * max(0, n:Dot(SB)) ^ 3
    return min(k, 1)
end

local function maillage(t, mode)
    if #t == 0 then return nil end
    for i = 1, #t, 3 do t[i + 1], t[i + 2] = t[i + 2], t[i + 1] end
    local b = {}
    for i, sm in ipairs(t) do
        if mode == "blanc" then
            t[i] = { pos = sm.pos, normal = sm.normal, u = sm.u, v = sm.v, color = color_white }
        elseif mode == "poli" then
            local k = floor(poli(sm.normal) * 255)
            t[i] = { pos = sm.pos, normal = sm.normal, u = sm.u, v = sm.v, color = Color(k, k, k) }
        else
            local d, sp = studio(sm.normal)
            local g = floor(min(d / 1.15, 1) * 255)
            t[i] = { pos = sm.pos, normal = sm.normal, u = sm.u, v = sm.v, color = Color(g, g, g) }
            if not mode then
                local k = floor(sp * 255)
                b[i] = { pos = sm.pos, normal = sm.normal, u = sm.u, v = sm.v, color = Color(k, k, k) }
            end
        end
    end
    local m = Mesh()
    m:BuildFromTriangles(t)
    local mb
    if #b > 0 then mb = Mesh() mb:BuildFromTriangles(b) end
    return { m, mb, n = #t / 3 }
end


local function face(pts, z, sens, cx, cy, uv)
    local function s(x, y)
        local u, v = 0, 0
        if uv then u, v = uv(x, y) end
        return V(x, y, z, 0, 0, sens, u, v)
    end
    local c = s(cx, cy)
    for i = 1, #pts do
        local a, b = pts[i], pts[i % #pts + 1]
        tri(c, s(a[1], a[2]), s(b[1], b[2]))
    end
end



local function paroi(A, B, uFin)
    local n = #A
    for i = 1, n do
        local j = i % n + 1
        local a1, b1, a2, b2 = A[i], B[i], A[j], B[j]
        if j == 1 and uFin then
            a2 = { pos = a2.pos, normal = a2.normal, u = uFin, v = a2.v, color = color_white }
            b2 = { pos = b2.pos, normal = b2.normal, u = uFin, v = b2.v, color = color_white }
        end
        tri(a1, b1, b2)
        tri(a1, b2, a2)
    end
end


local function cercle(x, y, r, z, nr, nz, n, uv)
    local A = {}
    for i = 1, n do
        local a = pi * 2 * (i - 1) / n
        local cx, cy = cos(a), sin(a)
        local u, v = 0, 0
        if uv then u, v = uv(x + cx * r, y + cy * r) end
        A[i] = V(x + cx * r, y + cy * r, z, cx * nr, cy * nr, nz, u, v)
    end
    return A
end


local function disque(x, y, r, z, sens, n, uv)
    local pts = {}
    for i = 1, n do
        local a = pi * 2 * (i - 1) / n
        pts[i] = { x + cos(a) * r, y + sin(a) * r }
    end
    face(pts, z, sens, x, y, uv)
end


local function bouton(cx, cy, ax, an, l, h, saillie)
    local r = min(l, h) / 2
    local pts = contour(0, 0, l, h, r, 8)
    local function monde(x, y, z)
        return cx + ax.x * x + an.x * z, cy + ax.y * x + an.y * z, y
    end
    local A, B, C = {}, {}, {}
    local k = 0.22 * MM
    for i, p in ipairs(pts) do
        local nx, ny, nz = ax.x * p[3], ax.y * p[3], p[4]
        local x0, y0, z0 = monde(p[1], p[2], -0.1 * MM)
        local x1, y1, z1 = monde(p[1], p[2], saillie - k)
        local x2, y2, z2 = monde(p[1] - p[3] * k, p[2] - p[4] * k, saillie)
        A[i] = V(x0, y0, z0, nx, ny, nz)
        B[i] = V(x1, y1, z1, nx + an.x * 0.25, ny + an.y * 0.25, nz)
        C[i] = V(x2, y2, z2, nx * 0.45 + an.x, ny * 0.45 + an.y, nz * 0.45)
    end
    paroi(A, B)
    paroi(B, C)
    local tx, ty, tz = monde(0, 0, saillie)
    local c = V(tx, ty, tz, an.x, an.y, an.z)
    for i = 1, #C do
        local a, b = C[i], C[i % #C + 1]
        tri(c, V(a.pos.x, a.pos.y, a.pos.z, an.x, an.y, an.z), V(b.pos.x, b.pos.y, b.pos.z, an.x, an.y, an.z))
    end
end

local maillages
local function construire()
    local mg = {}
    local ZF, ZB = E / 2, -E / 2


    tris = {}
    local cont = contour(0, 0, L, H, RC)
    local us = abscisses(cont)

    local sTot = pi / 2 * RB + (E - RB - RF) + pi / 2 * RF
    local profil = {}
    local SEG = 8
    for i = 0, SEG do
        local a = rad(-90 + 90 * i / SEG)
        profil[#profil + 1] = { RB - RB * cos(a), ZB + RB + RB * sin(a), cos(a), sin(a), (pi / 2 * RB * i / SEG) / sTot }
    end
    for i = 0, SEG do
        local a = rad(90 * i / SEG)
        profil[#profil + 1] = { RF - RF * cos(a), ZF - RF + RF * sin(a), cos(a), sin(a), (pi / 2 * RB + (E - RB - RF) + pi / 2 * RF * i / SEG) / sTot }
    end
    local anneaux = {}
    for k, pr in ipairs(profil) do
        local an = {}
        for i, p in ipairs(cont) do
            an[i] = V(p[1] - p[3] * pr[1], p[2] - p[4] * pr[1], pr[2], p[3] * pr[3], p[4] * pr[3], pr[4], us[i], pr[5])
        end
        anneaux[k] = an
    end
    for k = 1, #anneaux - 1 do paroi(anneaux[k], anneaux[k + 1], 1) end
    local copie = {}
    for i = 1, #tris do copie[i] = tris[i] end
    mg.metal = maillage(tris)

    mg.poli = maillage(copie, "poli")


    tris = {}
    for _, b in ipairs(BOUTONS) do
        if b[4] == "d" then
            bouton(b[1], b[2], Vector(0, 1, 0), Vector(1, 0, 0), b[3], 2.5 * MM, 0.45 * MM)
        else
            bouton(b[1], b[2], Vector(1, 0, 0), Vector(0, 1, 0), b[3], 2.5 * MM, 0.45 * MM)
        end
    end
    local ZP = ZB - CAMH
    local contCam = contour(CAMX, CAMY, CAMT, CAMT, CAMR, 12)
    local cA, cB, cC, cD = {}, {}, {}, {}
    local cg = 0.32 * MM
    for i, p in ipairs(contCam) do
        cA[i] = V(p[1] + p[3] * 0.12 * MM, p[2] + p[4] * 0.12 * MM, ZB + 0.02 * MM, p[3], p[4], -0.55)
        cB[i] = V(p[1], p[2], ZB - 0.14 * MM, p[3], p[4], -0.1)
        cC[i] = V(p[1], p[2], ZP + cg, p[3], p[4], -0.2)
        cD[i] = V(p[1] - p[3] * cg, p[2] - p[4] * cg, ZP, p[3] * 0.5, p[4] * 0.5, -1)
    end
    paroi(cA, cB)
    paroi(cB, cC)
    paroi(cC, cD)
    mg.metalUni = maillage(tris)


    tris = {}
    local function uvCam(x, y) return 0.5 - (x - CAMX) / CAMT, 0.5 - (y - CAMY) / CAMT end
    local ZO = ZP - OBJ_H
    local ZV = ZO + 0.3 * MM
    local centres = {}
    for i, o in ipairs(OBJECTIFS) do
        local ox, oy = CAMX - o[1], CAMY - o[2]
        centres[i] = { ox, oy }
        local N = 48
        local ch = 0.18 * MM
        paroi(cercle(ox, oy, OBJ_R, ZP + 0.02 * MM, 1, -0.15, N), cercle(ox, oy, OBJ_R, ZO + ch, 1, -0.25, N))
        paroi(cercle(ox, oy, OBJ_R, ZO + ch, 1, -0.25, N), cercle(ox, oy, OBJ_R - ch, ZO, 0.55, -1, N))

        paroi(cercle(ox, oy, OBJ_R - ch, ZO, 0.42, -1, N), cercle(ox, oy, OBJ_VERRE + ch, ZO, -0.42, -1, N))
        paroi(cercle(ox, oy, OBJ_VERRE + ch, ZO, -0.55, -1, N), cercle(ox, oy, OBJ_VERRE, ZV, -1, -0.3, N))
    end
    mg.acier = maillage(tris)


    tris = {}
    local contDos = contour(0, 0, L - RB * 2, H - RB * 2, RC - RB)
    local function uvDos(x, y) return (L / 2 - x) / L, (H / 2 - y) / H end
    face(contDos, ZB, -1, 0, 0, uvDos)
    mg.dos = maillage(tris, "ombre")
    tris = {}
    face(contDos, ZB - 0.01, -1, 0, 0, uvDos)
    mg.dosReflet = maillage(tris, "blanc")


    tris = {}
    face(contour(CAMX, CAMY, CAMT - cg * 2, CAMT - cg * 2, CAMR - cg, 12), ZP, -1, CAMX, CAMY, uvCam)
    for _, c in ipairs(centres) do disque(c[1], c[2], OBJ_VERRE, ZV, -1, 48, uvCam) end
    mg.camera = maillage(tris, "ombre")


    tris = {}
    local gx, gy = MARQUE_L / 2, MARQUE_H / 2
    face({ { gx, -gy }, { gx, gy }, { -gx, gy }, { -gx, -gy } }, ZB - 0.004, -1, 0, 0,
        function(x, y) return 0.5 - x / MARQUE_L, 0.5 - y / MARQUE_H end)
    mg.marque = maillage(tris, "blanc")


    tris = {}
    local contVitre = contour(0, 0, L - RF * 2, H - RF * 2, RC - RF)
    local contEcran = contour(0, 0, AL, AH, AR)
    local A, B = {}, {}
    for i = 1, #contVitre do
        A[i] = V(contVitre[i][1], contVitre[i][2], ZF, 0, 0, 1)
        B[i] = V(contEcran[i][1], contEcran[i][2], ZF, 0, 0, 1)
    end
    paroi(A, B)
    mg.vitre = maillage(tris, "ombre")
    tris = {}
    disque(0, H / 2 - BORD / 2, 1.5 * MM, ZF + 0.003, 1, 20)
    mg.cameraAvant = maillage(tris, "ombre")
    tris = {}
    disque(0, H / 2 - BORD / 2, 0.75 * MM, ZF + 0.005, 1, 16)
    mg.cameraOeil = maillage(tris, "ombre")


    tris = {}
    face(contEcran, ZF + 0.002, 1, 0, 0, function(x, y) return (x + AL / 2) / AL, (AH / 2 - y) / AH end)
    mg.ecran = maillage(tris, "blanc")
    tris = {}
    face(contVitre, ZF + 0.01, 1, 0, 0, function(x, y) return (x + L / 2) / L, (H / 2 - y) / H end)
    mg.reflet = maillage(tris, "blanc")

    tris = nil
    local n = 0
    for _, m in pairs(mg) do n = n + m.n end
    MD.Triangles = n
    return mg
end
MD.Construire = construire





local textures = {}
local function textureMat(nom, drapeaux)
    local cle = nom .. (drapeaux or "")
    if textures[cle] ~= nil then return textures[cle] or nil end
    textures[cle] = false
    local parts = KvnTueur.Tab.TexModele and KvnTueur.Tab.TexModele[nom]
    if not parts then textures[cle] = nil return nil end
    for i = 1, parts.n or #parts do
        if not parts[i] then textures[cle] = nil return nil end
    end
    local b64 = table.concat(parts, "", 1, parts.n or #parts)
    local brut = util.Base64Decode(b64)
    if not brut or #brut < 16 then return nil end
    local ext = string.sub(brut, 2, 4) == "PNG" and "png" or "jpg"
    file.CreateDir("kvn_tueur")
    local chemin = "kvn_tueur/tablette_" .. nom .. "_" .. util.CRC(b64) .. "." .. ext
    if file.Size(chemin, "DATA") ~= #brut then file.Write(chemin, brut) end
    local m = Material("../data/" .. chemin, drapeaux or "smooth mips")
    if not m or m:IsError() then return nil end
    textures[cle] = m
    return m
end
local function texture(nom)
    local m = textureMat(nom)
    return m and m:GetTexture("$basetexture")
end
function MD.Materiel(nom, drapeaux) return textureMat(nom, drapeaux or "smooth") end

local mat = {}
local function materiaux()
    if mat.metal then return end
    local function unlit(nom, tex, cles)
        cles = cles or {}
        cles["$basetexture"] = "color/white"
        cles["$vertexcolor"] = 1
        cles["$color"] = "[1 1 1]"
        cles["$color2"] = "[1 1 1]"
        local m = CreateMaterial("kvn_ttab_" .. nom .. "_" .. VERSION, "UnlitGeneric", cles)
        local t = tex and texture(tex)
        if t then m:SetTexture("$basetexture", t) end
        return m
    end
    mat.metal = unlit("metal", "cadre")
    mat.dos = unlit("dos", "dos")
    mat.camera = unlit("camera", "camera")
    mat.marque = unlit("marque", "marque", { ["$translucent"] = 1 })
    mat.uni = unlit("uni")
    mat.brillance = unlit("brillance", nil, { ["$additive"] = 1 })
    mat.reflet = unlit("reflet", "reflet", { ["$additive"] = 1 })
    mat.satin = unlit("satin", "satin", { ["$additive"] = 1 })
    mat.poli = unlit("poli", "poli", { ["$additive"] = 1 })

    mat.fond = unlit("fond", "fond")
end











MD.Couleurs = {
    vu = { teinte = Vector(0.125, 0.127, 0.135), reflet = Vector(0.50, 0.52, 0.56), acier = Vector(0.30, 0.31, 0.33),
        poli = Vector(0.86, 0.88, 0.92), marque = 1.45, fond = Vector(1, 1, 1) },
    monde = { teinte = Vector(0.074, 0.076, 0.083), reflet = Vector(0.379, 0.398, 0.432), acier = Vector(0.211, 0.221, 0.238),
        poli = Vector(0.736, 0.756, 0.793), marque = 1.45, fond = Vector(0.624, 0.637, 0.656) },
}
MD.Teinte = MD.Couleurs.vu.teinte


local etal = { t = -1, v = false }
local function etalonne()
    local t = RealTime()
    if t - etal.t > 0.5 then
        etal.t = t
        local G = KvnGraphismes
        local v = false
        if G and isfunction(G.Actif) then
            local ok, r = pcall(G.Actif)
            v = ok and r == true
        end
        etal.v = v
    end
    return etal.v
end
MD.Etalonne = etalonne














local RTL, RTH = 1152, 768
local ECRAN_CADENAS_Y, ECRAN_DATE_Y, ECRAN_HEURE_Y, ECRAN_INVITE_Y = 50, 152, 300, 740




local HEURE_BLANC, HEURE_BLANC_POINTS = 17, 20
local CADENAS, INVITE, AUCUN = { "icadenas" }, { "tinvite" }, {}
local rt, ecranMat
local peint, signature, vuA = -1, "", -1

local function cibleEcran()
    if not rt then
        rt = GetRenderTargetEx("kvn_ttab_ecran_" .. VERSION, RTL, RTH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
            bit.bor(4, 8, 16), 0, IMAGE_FORMAT_RGBA8888)
        ecranMat = CreateMaterial("kvn_ttab_ecran_" .. VERSION, "UnlitGeneric", {
            ["$basetexture"] = rt:GetName(), ["$color"] = "[1 1 1]", ["$color2"] = "[1 1 1]", ["$additive"] = 1,
        })
    end
    return ecranMat
end

local JOURS = { "dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi" }
local MOIS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }



local C = { heure = Color(242, 238, 232), date = Color(208, 205, 200), signe = Color(189, 186, 181), invite = Color(121, 119, 116) }
local INVITE_TEXTE = "Clic gauche pour ouvrir"


local polices = false
local function creerPolices()
    if polices then return end
    polices = true
    surface.CreateFont("KvnTueurTab_Heure", { font = "Segoe UI Light", size = 229, weight = 300, antialias = true, extended = true })
    surface.CreateFont("KvnTueurTab_Date", { font = "Segoe UI", size = 40, weight = 400, antialias = true, extended = true })
    surface.CreateFont("KvnTueurTab_Invite", { font = "Segoe UI", size = 29, weight = 400, antialias = true, extended = true })
end


local function blanc(a, b)
    return (a == "h:" or b == "h:") and HEURE_BLANC_POINTS or HEURE_BLANC
end





local function largeur(cles, espaces, G, encre)
    local l = 0
    for i, c in ipairs(cles) do
        local g = G[c]
        if not g then return nil end
        if encre then
            l = l + (g[9] - g[8]) + (i > 1 and blanc(cles[i - 1], c) or 0)
        else
            l = l + g[7] + (espaces[i] and G._[3] or 0)
        end
    end
    return l
end
local function suite(cles, espaces, cx, base, col, G, W, Hh, encre)
    local l = largeur(cles, espaces, G, encre)
    if not l then return false end
    surface.SetDrawColor(col)

    local x = encre and floor(cx - l / 2 + 0.5) or cx - l / 2
    for i, c in ipairs(cles) do
        local g = G[c]
        if encre and i > 1 then x = x + blanc(cles[i - 1], c) end
        local o = encre and x - g[8] or x
        local px, py = floor(o + g[5] + 0.5), floor(base + g[6] + 0.5)
        surface.DrawTexturedRectUV(px, py, g[3], g[4], g[1] / W, g[2] / Hh, (g[1] + g[3]) / W, (g[2] + g[4]) / Hh)
        x = x + (encre and g[9] - g[8] or g[7] + (espaces[i] and G._[3] or 0))
    end
    return true
end

local function verrouille()
    local cx = RTL / 2
    local d = os.date("*t")
    local heure = os.date("%H:%M")
    local G = KvnTueur.Tab.Glyphes
    local atlas = G and G._ and textureMat("glyphes", "smooth")
    local fait, cadenas, invite = false, false, false
    if atlas then
        surface.SetMaterial(atlas)
        local W, Hh = G._[1], G._[2]
        local date = { "m" .. JOURS[d.wday] }
        for _, c in utf8.codes(tostring(d.day)) do date[#date + 1] = "d" .. utf8.char(c) end
        local finJour = #date
        date[#date + 1] = "m" .. MOIS[d.month]
        local h, encre = {}, true
        for _, c in utf8.codes(heure) do
            local k = "h" .. utf8.char(c)
            h[#h + 1] = k

            if not (G[k] and G[k][9]) then encre = false end
        end
        fait = suite(date, { [1] = true, [finJour] = true }, cx, ECRAN_DATE_Y, C.date, G, W, Hh)
            and suite(h, AUCUN, cx, ECRAN_HEURE_Y, C.heure, G, W, Hh, encre)

        cadenas = suite(CADENAS, AUCUN, cx, ECRAN_CADENAS_Y + 2, C.signe, G, W, Hh)
        invite = suite(INVITE, AUCUN, cx, ECRAN_INVITE_Y, C.invite, G, W, Hh)
    end
    if not fait or not invite then creerPolices() end
    if not fait then
        draw.SimpleText(JOURS[d.wday] .. " " .. d.day .. " " .. MOIS[d.month], "KvnTueurTab_Date", cx, ECRAN_DATE_Y, C.date, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        draw.SimpleText(heure, "KvnTueurTab_Heure", cx, ECRAN_HEURE_Y + 40, C.heure, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end
    if not invite then
        draw.SimpleText(INVITE_TEXTE, "KvnTueurTab_Invite", cx, ECRAN_INVITE_Y + 6, C.invite, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end
    if not cadenas then

        local y = ECRAN_CADENAS_Y
        draw.RoundedBox(6, cx - 6, y - 22, 12, 16, C.signe)
        draw.RoundedBox(4, cx - 4, y - 20, 8, 14, color_black)
        draw.RoundedBox(3, cx - 9, y - 12, 18, 14, C.signe)
    end
end

local function peindre()
    cibleEcran()
    creerPolices()
    render.PushRenderTarget(rt, 0, 0, RTL, RTH)
        render.Clear(0, 0, 0, 255)
        cam.Start2D()
            local ok, err = pcall(verrouille)
        cam.End2D()
    render.PopRenderTarget()
    if not ok and not MD.erreurEcran then
        MD.erreurEcran = true
        ErrorNoHalt("[Kaven Tueur] tablette, écran verrouillé : " .. tostring(err) .. "\n")
    end
end




local function peintre()
    local t = RealTime()
    if t - vuA < 1 then
        if t - peint >= 0.5 then
            local e = os.date("%H%M")
            if e ~= signature or t - peint >= 30 then
                signature, peint = e, t
                peindre()
            end
        end
    else
        hook.Remove("PreRender", "KvnTueurTab_Modele_Ecran")
        MD.peintreActif = false
    end
end



local function ecranVu()
    vuA = RealTime()
    if not MD.peintreActif then
        MD.peintreActif = true
        hook.Add("PreRender", "KvnTueurTab_Modele_Ecran", peintre)
    end
    if peint < 0 then return nil end
    return cibleEcran()
end
function MD.Repeindre() signature = "" end








local lumiere = setmetatable({}, { __mode = "k" })
local vNormale = Vector()
local function lum(c) return c and (c.x * 0.30 + c.y * 0.59 + c.z * 0.11) or 0 end
local function niveauLumiere(cle, pos, plancher, nx, ny, nz)
    local l = lumiere[cle]
    local t = RealTime()
    if not l or t - l.t > 0.1 then
        l = l or {}
        local c = render.GetLightColor(pos)
        local n = (c.x + c.y + c.z) / 3
        vNormale:SetUnpacked(nx, ny, nz)
        local avant = lum(render.ComputeLighting(pos, vNormale))
        vNormale:SetUnpacked(-nx, -ny, -nz)
        local dos = lum(render.ComputeLighting(pos, vNormale))
        local bas = max(0.42, plancher or 0)
        l.t = t
        l.n = math.Clamp(0.42 + n * 1.1, bas, 1.05)
        l.dos = math.Clamp(0.42 + (n * 0.45 + dos * 0.55) * 1.1, bas, 1.05)
        l.avant = math.Clamp(0.42 + (n * 0.45 + avant * 0.55) * 1.1, bas, 1.05)
        lumiere[cle] = l
    end
    return l.n, l.dos, l.avant
end

local vTmp, vPos = Vector(), Vector()
local mReflet, mSatin = Matrix(), Matrix()
local function passe(g, m, r, gg, b)
    if not g then return end
    vTmp:SetUnpacked(r, gg, b)
    m:SetVector("$color", vTmp)
    render.SetMaterial(m)
    g[1]:Draw()
end
local function brillance(g, force)
    if not g or not g[2] then return end
    vTmp:SetUnpacked(force, force, force)
    mat.brillance:SetVector("$color", vTmp)
    render.SetMaterial(mat.brillance)
    g[2]:Draw()
end













function MD.Dessiner(m, o)
    materiaux()
    maillages = maillages or construire()
    local mm = maillages
    local e11, e12, e13, e14, e21, e22, e23, e24, e31, e32, e33, e34 = m:Unpack()
    if not o.pos then vPos:SetUnpacked(e14, e24, e34) end
    local nl, nlDos, nlAvant
    if o.lumiere then
        nl, nlDos, nlAvant = o.lumiere, o.lumiere, o.lumiere
    else
        nl, nlDos, nlAvant = niveauLumiere(o.cle or "?", o.pos or vPos, o.plancher, e13, e23, e33)
    end

    local co = (not o.plat and etalonne()) and MD.Couleurs.monde or MD.Couleurs.vu
    local te = co.teinte
    local tr, tg, tb = te.x * nl, te.y * nl, te.z * nl
    local b = 0.5 + nl * 0.45


    local ox, oy, oz = e14, e24, e34
    if o.oeil then ox, oy, oz = o.oeil.x, o.oeil.y, o.oeil.z end
    local dx, dy, dz = ox - e14, oy - e24, oz - e34
    local dl = sqrt(dx * dx + dy * dy + dz * dz)
    if dl > 0.001 then dx, dy, dz = dx / dl, dy / dl, dz / dl end
    local sx = dx * e11 + dy * e21 + dz * e31
    local sy = dx * e12 + dy * e22 + dz * e32
    local sz = dx * e13 + dy * e23 + dz * e33

    cam.PushModelMatrix(m, true)
        passe(mm.metal, mat.metal, tr, tg, tb)
        brillance(mm.metal, b)

        local po, kp = co.poli, nl * nl * 0.95
        passe(mm.poli, mat.poli, po.x * kp, po.y * kp, po.z * kp)
        passe(mm.metalUni, mat.uni, tr * 0.86, tg * 0.86, tb * 0.86)
        brillance(mm.metalUni, b)
        local ac = co.acier
        passe(mm.acier, mat.uni, ac.x * nlDos, ac.y * nlDos, ac.z * nlDos)
        brillance(mm.acier, b * 0.9)
        passe(mm.dos, mat.dos, te.x * nlDos * 1.04, te.y * nlDos * 1.04, te.z * nlDos * 1.04)
        passe(mm.camera, mat.camera, nlDos, nlDos, nlDos)


        local eclat = 0
        if sz < 0 then
            local ex, ey = sx + 0.18, sy - 0.30
            eclat = max(0, 1 - (ex * ex + ey * ey) * 2.2)
        end
        local km = nlDos * 1.04 * co.marque * (1 + 1.1 * eclat)
        passe(mm.marque, mat.marque, te.x * km, te.y * km, te.z * km)
        passe(mm.vitre, mat.uni, 0.012, 0.013, 0.017)
        passe(mm.cameraAvant, mat.uni, 0.028, 0.032, 0.045)
        passe(mm.cameraOeil, mat.uni, 0.05, 0.06, 0.11)


        local fe = o.ecranForce or 1
        if o.ecranMat then
            render.SetMaterial(o.ecranMat)
            mm.ecran[1]:Draw()
        elseif o.ecran == "verrou" and fe > 0.004 and mat.fond then
            local fg = co.fond
            passe(mm.ecran, mat.fond, fg.x * fe, fg.y * fe, fg.z * fe)
            local tx = (o.texte or 1) * fe
            local em = tx > 0.004 and ecranVu()
            if em then
                vTmp:SetUnpacked(tx, tx, tx)
                em:SetVector("$color", vTmp)
                render.SetMaterial(em)
                mm.ecran[1]:Draw()
            end
        else
            passe(mm.ecran, mat.uni, 0.006, 0.007, 0.010)
        end


        local force = (o.reflet or 0.4)
        if force > 0.001 then
            mReflet:SetField(1, 4, -sx * 0.55)
            mReflet:SetField(2, 4, sy * 0.45)
            mat.reflet:SetMatrix("$basetexturetransform", mReflet)
            if sz > 0 then



                local f = force * nlAvant * nlAvant
                vTmp:SetUnpacked(f, f, f * 1.04)
                mat.reflet:SetVector("$color", vTmp)
                render.SetMaterial(mat.reflet)
                mm.reflet[1]:Draw()
            else


                mSatin:SetField(1, 4, -sx * 0.70)
                mSatin:SetField(2, 4, sy * 0.60)
                mat.satin:SetMatrix("$basetexturetransform", mSatin)


                local f = (0.30 + (o.satin or force) * 0.9) * nlDos
                local re = co.reflet
                vTmp:SetUnpacked(f * re.x, f * re.y, f * re.z)
                mat.satin:SetVector("$color", vTmp)
                render.SetMaterial(mat.satin)
                mm.dosReflet[1]:Draw()
            end
        end
    cam.PopModelMatrix()
    return nl
end

function MD.Reconstruire()
    maillages = nil
    for k in pairs(mat) do mat[k] = nil end
    for k in pairs(textures) do textures[k] = nil end
end





local TRANCHES = {
    function() textureMat("cadre") end,
    function() textureMat("dos") end,
    function() textureMat("camera") end,
    function() textureMat("marque") end,
    function() textureMat("reflet") textureMat("satin") textureMat("poli") end,
    function() textureMat("fond") textureMat("glyphes", "smooth") textureMat("coin", "smooth") end,
    function() materiaux() end,
    function() maillages = maillages or construire() end,
    function() creerPolices() cibleEcran() end,
}
local tranche = 0
function MD.Preparer()
    if tranche >= #TRANCHES then return true end
    tranche = tranche + 1
    local ok, err = pcall(TRANCHES[tranche])
    if not ok then ErrorNoHalt("[Kaven Tueur] tablette, préparation " .. tranche .. " : " .. tostring(err) .. "\n") end
    return tranche >= #TRANCHES
end


hook.Remove("PreRender", "KvnTueurTab_Modele_Ecran")
MD.peintreActif = false

