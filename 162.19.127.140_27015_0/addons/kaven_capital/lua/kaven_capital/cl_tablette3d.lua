-- oink.industries
-- lua source: addons/kaven_capital/lua/kaven_capital/cl_tablette3d.lua





























KavenCapital = KavenCapital or {}
local KC = KavenCapital
KC.Tablette3D = KC.Tablette3D or {}
local T3 = KC.Tablette3D
local VERSION = "1"
local ARME = "kaven_tablette"


T3.Armes = T3.Armes or {}
T3.Armes[ARME] = true
local function tenue(w) return IsValid(w) and T3.Armes[w:GetClass()] == true end

local sqrt, abs, max, min, floor, cos, sin, rad = math.sqrt, math.abs, math.max, math.min, math.floor, math.cos, math.sin, math.rad
local Clamp = math.Clamp


local MM = 1 / 25.4
local L, H, E = 281.6 * MM, 189 * MM, 5.1 * MM
local RC = 17 * MM
local RB, RF = 1.1 * MM, 0.7 * MM
local PAS = 16
local EL, EH = 268.6 * MM, 268.6 * 608 / 928 * MM
local ER = RC - (L - EL) / 2
local CAMX, CAMY, CAMT, CAMR = L / 2 - 19 * MM, H / 2 - 19 * MM, 24 * MM, 6.5 * MM
local CAMH = 1.0 * MM
local OBJX, OBJY, OBJR, OBJH = 7 * MM, 7 * MM, 5 * MM, 0.6 * MM
local LOGO = 64 * MM
local BOUTONS = {
    { -L / 2, H / 2 - 20 * MM, 13 * MM, "g" },
    { -L / 2 + 36 * MM, H / 2, 10 * MM, "h" },
    { -L / 2 + 49 * MM, H / 2, 10 * MM, "h" },
}
T3.L, T3.H, T3.E = L, H, E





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



local K = Vector(-0.45, 0.62, 0.64):GetNormalized()
local R = Vector(0.55, 0.52, -0.65):GetNormalized()
local F = Vector(0.65, -0.45, 0.35):GetNormalized()
local H1 = (K + Vector(0, 0, 1)):GetNormalized()
local H2 = (R + Vector(0, 0, -1)):GetNormalized()
local H3 = (Vector(-0.9, 0.3, 0.3):GetNormalized() + Vector(0, 0, 1)):GetNormalized()
local B = Vector(-0.3, 0.4, -0.85):GetNormalized()
local function studio(n)
    local d = 0.36 + 0.56 * max(0, n:Dot(K)) + 0.40 * max(0, n:Dot(R)) + 0.16 * max(0, n:Dot(F)) + 0.30 * max(0, n:Dot(B))
    local s = 0.85 * max(0, n:Dot(H1)) ^ 42 + 0.7 * max(0, n:Dot(H2)) ^ 36 + 0.45 * max(0, n:Dot(H3)) ^ 60
    return min(d, 1.15), min(s, 1)
end



local function maillage(t, mode)
    if #t == 0 then return nil end
    for i = 1, #t, 3 do t[i + 1], t[i + 2] = t[i + 2], t[i + 1] end
    local b = {}
    for i, sm in ipairs(t) do
        if mode == "blanc" then
            t[i] = { pos = sm.pos, normal = sm.normal, u = sm.u, v = sm.v, color = color_white }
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
    return { m, mb }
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


local function flanc(x, y, r, z0, z1, u0, u1, v, n)
    n = n or 40
    local A, B = {}, {}
    for i = 1, n do
        local a = math.pi * 2 * (i - 1) / n
        local cx, cy = cos(a), sin(a)
        local u = u0 + (u1 - u0) * (i - 1) / n
        A[i] = V(x + cx * r, y + cy * r, z0, cx, cy, 0, u, v)
        B[i] = V(x + cx * r, y + cy * r, z1, cx, cy, 0, u, v)
    end
    paroi(A, B, u1)
end


local function bouton(cx, cy, cz, ax, ay, an, l, h, saillie, u0, v)
    local r = min(l, h) / 2
    local pts = contour(0, 0, l, h, r, 6)
    local function monde(x, y, z) return cx + ax.x * x + ay.x * y + an.x * z, cy + ax.y * x + ay.y * y + an.y * z, 0 + ax.z * x + ay.z * y + an.z * z end
    local A, B = {}, {}
    for i, p in ipairs(pts) do
        local nx, ny, nz = ax.x * p[3] + ay.x * p[4], ax.y * p[3] + ay.y * p[4], ax.z * p[3] + ay.z * p[4]
        local x0, y0, z0 = monde(p[1], p[2], 0)
        local x1, y1, z1 = monde(p[1] * 0.92, p[2] * 0.8, saillie)
        local u = u0 + 0.004 * i / #pts
        A[i] = V(x0, y0, z0, nx, ny, nz, u, v)
        B[i] = V(x1, y1, z1, nx + an.x * 0.9, ny + an.y * 0.9, nz + an.z * 0.9, u, v)
    end
    paroi(A, B, u0 + 0.004)
    local tx, ty, tz = monde(0, 0, saillie)
    local c = V(tx, ty, tz, an.x, an.y, an.z, u0, v)
    for i = 1, #B do
        local a, b = B[i], B[i % #B + 1]
        tri(c, V(a.pos.x, a.pos.y, a.pos.z, an.x, an.y, an.z, a.u, v), V(b.pos.x, b.pos.y, b.pos.z, an.x, an.y, an.z, b.u, v))
    end
end

local maillages
local function construire()
    local mg = {}
    local ZF, ZB = E / 2, -E / 2


    tris = {}
    local cont = contour(0, 0, L, H, RC)
    local us = abscisses(cont)

    local sTot = math.pi / 2 * RB + (E - RB - RF) + math.pi / 2 * RF
    local profil = {}
    for i = 0, 6 do
        local a = rad(-90 + 90 * i / 6)
        profil[#profil + 1] = { RB - RB * cos(a), ZB + RB + RB * sin(a), cos(a), sin(a), (math.pi / 2 * RB * i / 6) / sTot }
    end
    for i = 0, 6 do
        local a = rad(90 * i / 6)
        profil[#profil + 1] = { RF - RF * cos(a), ZF - RF + RF * sin(a), cos(a), sin(a), (math.pi / 2 * RB + (E - RB - RF) + math.pi / 2 * RF * i / 6) / sTot }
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

    for i, b in ipairs(BOUTONS) do
        if b[4] == "g" then
            bouton(b[1], b[2], 0, Vector(0, 1, 0), Vector(0, 0, 1), Vector(-1, 0, 0), b[3], 2.4 * MM, 0.35 * MM, 0.56 + i * 0.02, 0.55)
        else
            bouton(b[1], b[2], 0, Vector(1, 0, 0), Vector(0, 0, 1), Vector(0, 1, 0), b[3], 2.4 * MM, 0.35 * MM, 0.56 + i * 0.02, 0.55)
        end
    end

    local ZP = ZB - CAMH
    local contCam = contour(CAMX, CAMY, CAMT, CAMT, CAMR, 8)
    local cA, cB, cC = {}, {}, {}
    for i, p in ipairs(contCam) do
        local u = 0.60 + 0.1 * i / #contCam
        cA[i] = V(p[1], p[2], ZB + 0.05 * MM, p[3], p[4], 0.15, u, 0.35)
        cB[i] = V(p[1], p[2], ZP + 0.25 * MM, p[3], p[4], -0.35, u, 0.12)
        cC[i] = V(p[1] - p[3] * 0.25 * MM, p[2] - p[4] * 0.25 * MM, ZP, p[3] * 0.4, p[4] * 0.4, -1, u, 0.08)
    end
    paroi(cA, cB, 0.70)
    paroi(cB, cC, 0.70)
    local ox, oy = CAMX + CAMT / 2 - OBJX, CAMY + CAMT / 2 - OBJY
    flanc(ox, oy, OBJR, ZP, ZP - OBJH, 0.70, 0.74, 0.1)
    mg.metal = maillage(tris)


    tris = {}
    local contDos = contour(0, 0, L - RB * 2, H - RB * 2, RC - RB)
    local function uvDos(x, y) return (L / 2 - x) / L, (H / 2 - y) / H end
    face(contDos, ZB, -1, 0, 0, uvDos)
    mg.dos = maillage(tris, "ombre")
    tris = {}
    face(contDos, ZB - 0.01, -1, 0, 0, uvDos)
    mg.dosReflet = maillage(tris, "blanc")


    tris = {}
    local function uvCam(x, y) return 0.5 - (x - CAMX) / CAMT, 0.5 - (y - CAMY) / CAMT end
    face(contour(CAMX, CAMY, CAMT - 0.5 * MM, CAMT - 0.5 * MM, CAMR - 0.25 * MM, 8), ZP, -1, CAMX, CAMY, uvCam)
    local disque = {}
    for i = 1, 40 do
        local a = math.pi * 2 * (i - 1) / 40
        disque[i] = { ox + cos(a) * OBJR, oy + sin(a) * OBJR }
    end
    face(disque, ZP - OBJH, -1, ox, oy, uvCam)
    mg.camera = maillage(tris, "ombre")


    tris = {}
    local g = LOGO / 2
    face({ { g, -g }, { g, g }, { -g, g }, { -g, -g } }, ZB - 0.004, -1, 0, 0, function(x, y) return 0.5 - x / LOGO, 0.5 - y / LOGO end)
    mg.logo = maillage(tris, "blanc")


    tris = {}
    local contVitre = contour(0, 0, L - RF * 2, H - RF * 2, RC - RF)
    local contEcran = contour(0, 0, EL, EH, ER)
    local A, B = {}, {}
    for i = 1, #contVitre do
        A[i] = V(contVitre[i][1], contVitre[i][2], ZF, 0, 0, 1)
        B[i] = V(contEcran[i][1], contEcran[i][2], ZF, 0, 0, 1)
    end
    paroi(A, B)
    mg.vitre = maillage(tris, "ombre")
    tris = {}
    local cam = {}
    for i = 1, 16 do
        local a = math.pi * 2 * (i - 1) / 16
        cam[i] = { cos(a) * 1.0 * MM, H / 2 - 3.25 * MM + sin(a) * 1.0 * MM }
    end
    face(cam, ZF + 0.004, 1, 0, H / 2 - 3.25 * MM)
    mg.cameraAvant = maillage(tris, "ombre")


    tris = {}
    face(contEcran, ZF + 0.002, 1, 0, 0, function(x, y) return (x + EL / 2) / EL, (EH / 2 - y) / EH end)
    mg.ecran = maillage(tris, "blanc")
    tris = {}
    face(contVitre, ZF + 0.01, 1, 0, 0, function(x, y) return (x + L / 2) / L, (H / 2 - y) / H end)
    mg.reflet = maillage(tris, "blanc")

    tris = nil
    return mg
end





local textures = {}
local function textureMat(nom, drapeaux)
    local cle = nom .. (drapeaux or "")
    if textures[cle] ~= nil then return textures[cle] or nil end
    textures[cle] = false
    local b64 = KC.TexTablette and KC.TexTablette[nom]
    if not b64 then return nil end
    local brut = util.Base64Decode(b64)
    if not brut or #brut < 16 then return nil end
    local ext = string.sub(brut, 2, 4) == "PNG" and "png" or "jpg"
    file.CreateDir("kaven_capital")
    local chemin = "kaven_capital/t3d_" .. nom .. "_" .. util.CRC(b64) .. "." .. ext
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

local mat = {}
local function materiaux()
    if mat.metal then return end
    local function unlit(nom, tex, cles)
        cles = cles or {}
        cles["$basetexture"] = "color/white"
        cles["$vertexcolor"] = 1
        cles["$color"] = "[1 1 1]"
        cles["$color2"] = "[1 1 1]"
        local m = CreateMaterial("kcap_t3d_" .. nom .. "_" .. VERSION, "UnlitGeneric", cles)
        local t = tex and texture(tex)
        if t then m:SetTexture("$basetexture", t) end
        return m
    end
    mat.metal = unlit("metal", "cadre")
    mat.dos = unlit("dos", "dos")
    mat.camera = unlit("camera", "camera")
    mat.logo = unlit("logo", "logo", { ["$translucent"] = 1 })
    mat.uni = unlit("uni")
    mat.brillance = unlit("brillance", nil, { ["$additive"] = 1 })
    mat.reflet = unlit("reflet", "reflet", { ["$additive"] = 1 })
end


T3.Teintes = {
    sarcelle = Vector(0.32, 0.58, 0.60),
    graphite = Vector(0.40, 0.42, 0.45),
}
T3.Teinte = T3.Teinte or "sarcelle"




local K = 1.5
local RTL, RTH = 928 * K, 608 * K
local rt = {}
local ecranMat = {}
local peint = { proprio = -1, neutre = -1 }
local signature = { proprio = "", neutre = "" }
local vuA = { proprio = -1, neutre = -1 }

local function cibleEcran(genre)
    if not rt[genre] then
        rt[genre] = GetRenderTargetEx("kcap_t3d_" .. genre .. "_" .. VERSION, RTL, RTH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE,
            bit.bor(4, 8, 16), 0, IMAGE_FORMAT_RGBA8888)
        ecranMat[genre] = CreateMaterial("kcap_t3d_ecran_" .. genre .. "_" .. VERSION, "UnlitGeneric", {
            ["$basetexture"] = rt[genre]:GetName(), ["$color"] = "[1 1 1]", ["$color2"] = "[1 1 1]",
        })
    end
    return ecranMat[genre]
end


local C = {
    trait = Color(6, 24, 30), lagon = Color(34, 201, 190), lagonClair = Color(127, 232, 220), or_ = Color(255, 209, 102),
    corail = Color(240, 106, 90), corailClair = Color(255, 154, 139), violet = Color(183, 140, 242), violetClair = Color(212, 187, 248),
    craie = Color(244, 247, 243), craieDouce = Color(207, 224, 220), craieFaible = Color(147, 175, 171),
    carteHaut = Color(23, 68, 79), carteBas = Color(18, 54, 63), jauge = Color(8, 29, 36),
    libre = Color(15, 42, 51, 90), tirets = Color(127, 232, 220, 77), points = Color(127, 232, 220, 18),
}

local function statut(a)
    local s = a.statut
    if s == "rupture" then return "Rupture", C.corail end
    if s == "ferme" then return "Fermé", C.corail end
    if s == "dette" then return "Dans le rouge", C.corail end
    if s == "pause" then return "Pause", C.or_ end
    if (tonumber(a.stock) or 1) < 0.2 then return "Stock bas", C.or_ end
    return "Ça tourne", C.lagon
end
local JOURS = { "dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi" }
local MOIS = { "janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre" }
local NB = "\194\160"

local function milliers(n)
    local s = string.format("%d", floor(abs(n) + 0.5))
    local t = {}
    local tete = #s % 3
    if tete > 0 then t[1] = string.sub(s, 1, tete) end
    for i = tete + 1, #s, 3 do t[#t + 1] = string.sub(s, i, i + 2) end
    return (n < 0 and "-" or "") .. table.concat(t, NB)
end

local function argent(n)
    n = tonumber(n) or 0
    if abs(n) >= 1e7 then return (string.gsub(string.format("%.1f", n / 1e6), "%.", ",")) .. NB .. "M$" end
    return milliers(n) .. NB .. "$"
end

local function court(n)
    n = tonumber(n) or 0
    local a = abs(n)
    local function f(v) return (string.gsub(string.gsub(string.format(v >= 100 and "%.0f" or "%.1f", v), "%.0$", ""), "%.", ",")) end
    local s = n < 0 and "-" or ""
    if a >= 1e6 then return s .. f(a / 1e6) .. NB .. "M$" end
    if a >= 1e3 then return s .. f(a / 1e3) .. NB .. "k$" end
    return s .. floor(a + 0.5) .. NB .. "$"
end
T3.Argent, T3.Court = argent, court



local polices = false
local function creerPolices()
    if polices then return end
    polices = true
    local function f(nom, taille, police)
        surface.CreateFont(nom, { font = police or "Kaven Titre", size = floor(taille * K + 0.5), weight = 400, antialias = true, extended = true })
    end
    f("KcT3D_78", 78) f("KcT3D_46", 46) f("KcT3D_40", 40) f("KcT3D_34", 34) f("KcT3D_30", 30) f("KcT3D_26", 26)
    f("KcT3D_24", 24) f("KcT3D_22", 22) f("KcT3D_20", 20) f("KcT3D_18", 18)
    f("KcT3D_Heure", 84) f("KcT3D_Date", 22, "Kaven Texte Fort")
end




local function haut(lh, s) return (lh - 1.145 * s) / 2 end


local function texte(t, police, x, y, col, ax, ombre)
    if ombre then draw.SimpleText(t, police, x * K, (y + ombre) * K, C.trait, ax, TEXT_ALIGN_TOP) end
    local w = draw.SimpleText(t, police, x * K, y * K, col, ax, TEXT_ALIGN_TOP)
    return w / K
end
local function largeur(t, police)
    surface.SetFont(police)
    return (surface.GetTextSize(t)) / K
end
local function lettres(t)
    local l = {}
    for _, c in utf8.codes(t) do l[#l + 1] = utf8.char(c) end
    return l
end

local function largeurEspacee(t, police, em, s)
    local w = 0
    for _, l in ipairs(lettres(t)) do w = w + largeur(l, police) + em * s end
    return w
end

local function espace(t, police, x, y, col, em, s, ax)
    local sp = em * s
    if ax == TEXT_ALIGN_RIGHT then x = x - largeurEspacee(t, police, em, s) end
    for _, l in ipairs(lettres(t)) do
        texte(l, police, x, y, col, TEXT_ALIGN_LEFT)
        x = x + largeur(l, police) + sp
    end
end

local function boite(r, x, y, w, h, col) draw.RoundedBox(r * K, x * K, y * K, w * K, h * K, col) end



local cBande = Color(0, 0, 0)
local function brique(x, y, w, h, r, bord, ombre, fond, fondBas)
    if ombre > 0 then boite(r, x, y + ombre, w, h, C.trait) end
    boite(r, x, y, w, h, C.trait)
    local ri = max(r - bord, 0)
    local ix, iy, iw, ih = x + bord, y + bord, w - bord * 2, h - bord * 2
    boite(ri, ix, iy, iw, ih, fondBas or fond)
    if fondBas then
        local n = 12
        for i = 1, n - 1 do
            local k = i / (n - 1)
            cBande.r, cBande.g, cBande.b = Lerp(k, fondBas.r, fond.r), Lerp(k, fondBas.g, fond.g), Lerp(k, fondBas.b, fond.b)
            draw.RoundedBoxEx(ri * K, ix * K, iy * K, iw * K, ih * (1 - i / n) * K, cBande, true, true, false, false)
        end
    end
end


local mRot, vRot = Matrix(), Vector()
local aRot = Angle(0, -3, 0)
local function penche(cx, cy)
    mRot:Identity()
    vRot:SetUnpacked(cx * K, cy * K, 0)
    mRot:Translate(vRot)
    mRot:Rotate(aRot)
    vRot:SetUnpacked(-cx * K, -cy * K, 0)
    mRot:Translate(vRot)
    cam.PushModelMatrix(mRot, true)
end


local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["ç"] = "Ç",
    ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü" }
local function majuscules(t)
    return (string.gsub(string.upper(t), "\195[\128-\191]", function(c) return ACCENTS[c] or c end))
end
T3.Majuscules = majuscules



local function pastilleStatut(x, y, mot, fond)
    local t = majuscules(mot)
    local w, h = largeurEspacee(t, "KcT3D_18", 0.04, 18) + 32 + 6, 38
    penche(x + w / 2, y + h / 2)
        brique(x, y, w, h, 19, 3, 4, fond)
        espace(t, "KcT3D_18", x + 19, y + 19 - 1.145 * 18 / 2, C.trait, 0.04, 18, TEXT_ALIGN_LEFT)
    cam.PopModelMatrix()
end

local function materiel(nom, drapeaux) return textureMat(nom, drapeaux) end

local function fondEcran()
    local f = materiel("fond", "smooth")
    if f then
        surface.SetMaterial(f)
        surface.SetDrawColor(255, 255, 255)
        surface.DrawTexturedRect(0, 0, RTL, RTH)
    else
        surface.SetDrawColor(11, 26, 32)
        surface.DrawRect(0, 0, RTL, RTH)
    end
    local p = materiel("points", "smooth noclamp")
    if p then
        surface.SetMaterial(p)
        surface.SetDrawColor(C.points)
        surface.DrawTexturedRectUV(0, 0, RTL, RTH, 0, 0, RTL / (24 * K), RTH / (24 * K))
    end
end

local function logo(x, y, taille, alpha)
    local m = materiel("logo")
    if not m then return end
    surface.SetMaterial(m)
    surface.SetDrawColor(255, 255, 255, alpha or 255)
    surface.DrawTexturedRect(x * K, y * K, taille * K, taille * K)
end


local function deuxLignes(t, police, w)
    if largeur(t, police) <= w then return t end
    local mots = string.Explode(" ", t)
    local l1, i = "", 1
    while i <= #mots do
        local essai = l1 == "" and mots[i] or (l1 .. " " .. mots[i])
        if largeur(essai, police) > w and l1 ~= "" then break end
        l1 = essai
        i = i + 1
    end
    local l2 = table.concat(mots, " ", i)
    if l2 ~= "" and largeur(l2, police) > w then
        local l = lettres(l2)
        while #l > 1 and largeur(table.concat(l) .. "…", police) > w do l[#l] = nil end
        l2 = table.concat(l) .. "…"
    end
    return l1, l2 ~= "" and l2 or nil
end


local function carte(x, y, w, h, a)
    brique(x, y, w, h, 26, 4, 7, C.carteHaut, C.carteBas)
    local cx, cy, cw = x + 22, y + 22, w - 44
    local mot, couleur = statut(a)
    pastilleStatut(cx, cy, mot, couleur)

    local ny = cy + 38 + 14
    local l1, l2 = deuxLignes(tostring(a.nom or "Affaire"), "KcT3D_26", cw)
    texte(l1, "KcT3D_26", cx, ny + haut(27.3, 26), C.craie, TEXT_ALIGN_LEFT)
    if l2 then texte(l2, "KcT3D_26", cx, ny + 27.3 + haut(27.3, 26), C.craie, TEXT_ALIGN_LEFT) end

    local s = Clamp(tonumber(a.stock) or 0, 0, 1)
    local pc = floor(s * 100 + 0.5) .. NB .. "%"
    local sy = ny + 56 + 14
    local jw = cw - largeur(pc, "KcT3D_22") - 12
    local jy = sy + (30.8 - 22) / 2
    boite(12, cx, jy, jw, 22, C.trait)
    boite(9, cx + 3, jy + 3, jw - 6, 16, C.jauge)
    local lw = (jw - 6) * s
    if lw >= 1 then boite(min(8, lw / 2), cx + 3, jy + 3, lw, 16, couleur) end
    texte(pc, "KcT3D_22", cx + cw, sy + haut(30.8, 22), C.craie, TEXT_ALIGN_RIGHT)

    local bas = y + h - 4 - 20
    local b = tonumber(a.benefH) or 0
    if a.statut == "tourne" and b > 0 then
        local base = bas - 40 + haut(40, 40) + 0.970 * 40
        local bw = texte(court(b), "KcT3D_40", cx, base - 0.970 * 40, C.lagonClair, TEXT_ALIGN_LEFT, 4)
        texte(" / h", "KcT3D_20", cx + bw, base - 0.970 * 20, C.craieDouce, TEXT_ALIGN_LEFT)
    else
        texte("À l'arrêt", "KcT3D_30", cx, bas - 30 + haut(30, 30), C.corailClair, TEXT_ALIGN_LEFT)
    end
end


local function placeLibre(x, y, w, h)
    boite(26, x, y, w, h, C.libre)
    surface.SetDrawColor(C.tirets)
    for tx = x + 26, x + w - 26 - 12, 22 do
        surface.DrawRect(tx * K, y * K, 12 * K, 3 * K)
        surface.DrawRect(tx * K, (y + h - 3) * K, 12 * K, 3 * K)
    end
    for ty = y + 26, y + h - 26 - 12, 22 do
        surface.DrawRect(x * K, ty * K, 3 * K, 12 * K)
        surface.DrawRect((x + w - 3) * K, ty * K, 3 * K, 12 * K)
    end
    texte("Place libre", "KcT3D_26", x + w / 2, y + h / 2 - 1.145 * 26 / 2, C.craieFaible, TEXT_ALIGN_CENTER)
end


local function tableauDeBord(R)
    fondEcran()
    local aff = type(R.affaires) == "table" and R.affaires or {}

    local x0, y0 = 34, 30
    logo(x0, y0, 60)
    local rang = R.rang and tostring(R.rang) or nil
    local ny = y0 + (60 - (rang and 50.4 or 31.5)) / 2
    texte("Kaven Capital", "KcT3D_30", x0 + 74, ny + haut(31.5, 30), C.craie, TEXT_ALIGN_LEFT)
    if rang then espace(rang, "KcT3D_18", x0 + 74, ny + 31.5 + haut(18.9, 18), C.violetClair, 0.02, 18, TEXT_ALIGN_LEFT) end
    local d = floor(tonumber(R.dossiers) or 0)
    if d > 0 then
        local t = d .. " dossier" .. (d > 1 and "s" or "")
        local w = 8 + 14 + 26 + 10 + largeur(t, "KcT3D_24") + 20
        local x, y = 928 - 34 - w, y0 + 4
        penche(x + w / 2, y + 26)
            brique(x, y, w, 52, 26, 4, 5, C.violet)
            local ic = materiel("icone_dossiers", "smooth")
            if ic then
                surface.SetMaterial(ic)
                surface.SetDrawColor(C.trait)
                surface.DrawTexturedRect((x + 18) * K, (y + 13) * K, 26 * K, 26 * K)
            end
            texte(t, "KcT3D_24", x + 54, y + 26 - 1.145 * 24 / 2, C.trait, TEXT_ALIGN_LEFT)
        cam.PopModelMatrix()
    end

    local cy = y0 + 60 + 22
    espace("BÉNÉFICE", "KcT3D_18", x0, cy + haut(25.2, 18), C.craieFaible, 0.1, 18, TEXT_ALIGN_LEFT)
    local b = tonumber(R.benefH) or 0
    local base = cy + 29.2 + haut(78, 78) + 0.970 * 78
    local bw = texte(argent(b), "KcT3D_78", x0, base - 0.970 * 78, b < 0 and C.corailClair or C.lagonClair, TEXT_ALIGN_LEFT, 6)
    texte(" / h", "KcT3D_34", x0 + bw, base - 0.970 * 34, C.craieDouce, TEXT_ALIGN_LEFT)
    local cd = cy + 107.2 - 75.2
    espace("CAISSES", "KcT3D_18", 928 - 34, cd + haut(25.2, 18), C.craieFaible, 0.1, 18, TEXT_ALIGN_RIGHT)
    texte(argent(tonumber(R.caisses) or 0), "KcT3D_46", 928 - 34, cd + 29.2 + haut(46, 46), C.or_, TEXT_ALIGN_RIGHT, 5)

    local ay = cy + 107.2 + 22
    local ah = 608 - 34 - ay
    if #aff == 0 then
        texte("Achète ta première affaire au marché", "KcT3D_26", 464, ay + ah / 2 - 1.145 * 26 / 2, C.craieDouce, TEXT_ALIGN_CENTER)
        return
    end
    local cw = (860 - 40) / 3
    for i = 1, 3 do
        local x = x0 + (i - 1) * (cw + 20)
        if aff[i] then carte(x, ay, cw, ah, aff[i]) else placeLibre(x, ay, cw, ah) end
    end
end


local function accueil()
    fondEcran()
    logo(464 - 90, 128, 180)
    texte("Kaven Capital", "KcT3D_46", 464, 332, C.craie, TEXT_ALIGN_CENTER, 5)
    texte("Clic gauche pour ouvrir", "KcT3D_22", 464, 404, C.craieDouce, TEXT_ALIGN_CENTER)
end


local function verrouille()
    fondEcran()
    local d = os.date("*t")
    logo(464 - 36, 70, 72)
    texte(os.date("%H:%M"), "KcT3D_Heure", 464, 170, C.craie, TEXT_ALIGN_CENTER, 6)
    texte(JOURS[d.wday] .. " " .. d.day .. " " .. MOIS[d.month], "KcT3D_Date", 464, 292, C.craieDouce, TEXT_ALIGN_CENTER)
    texte("Kaven Capital", "KcT3D_22", 464, 528, C.craieFaible, TEXT_ALIGN_CENTER)
end



local function empreinte(genre)
    if genre == "neutre" then return os.date("%H%M") end
    local R = KC.Resume
    if type(R) ~= "table" then return "accueil" end
    local t = { tostring(R.benefH), tostring(R.caisses), tostring(R.dossiers), tostring(R.rang) }
    for _, a in ipairs(type(R.affaires) == "table" and R.affaires or {}) do
        t[#t + 1] = tostring(a.type) .. tostring(a.nom) .. tostring(a.statut) .. tostring(a.stock) .. tostring(a.benefH)
    end
    return table.concat(t, "|")
end

local function peindre(genre)
    cibleEcran(genre)
    creerPolices()
    render.PushRenderTarget(rt[genre])
        render.Clear(11, 26, 32, 255)
        cam.Start2D()
            if genre == "neutre" then
                verrouille()
            elseif type(KC.Resume) == "table" then
                tableauDeBord(KC.Resume)
            else
                accueil()
            end
        cam.End2D()
    render.PopRenderTarget()
end




local GENRES = { "proprio", "neutre" }
local function peintre()
    local t = RealTime()
    local actif = false
    for _, genre in ipairs(GENRES) do
        if t - vuA[genre] < 1 then
            actif = true
            if t - peint[genre] >= 0.2 and not (genre == "proprio" and KC.TabletteOuverte and KC.TabletteOuverte()) then
                local e = empreinte(genre)
                if e ~= signature[genre] or t - peint[genre] >= 30 then
                    signature[genre] = e
                    peint[genre] = t
                    peindre(genre)
                end
            end
        end
    end
    if not actif then
        hook.Remove("PreRender", "KavenCapital_Tablette3D")
        T3.peintreActif = false
    end
end



local function ecranVu(genre)
    vuA[genre] = RealTime()
    if not T3.peintreActif then
        T3.peintreActif = true
        hook.Add("PreRender", "KavenCapital_Tablette3D", peintre)
    end
    if peint[genre] < 0 then return nil end
    return cibleEcran(genre)
end
T3.Repeindre = function() signature.proprio, signature.neutre = "", "" end





local lumiere = setmetatable({}, { __mode = "k" })
local function niveauLumiere(cle, pos, plancher)
    local l = lumiere[cle]
    local t = RealTime()
    if not l or t - l.t > 0.1 then
        local c = render.GetLightColor(pos)
        local n = (c.x + c.y + c.z) / 3
        l = l or {}
        l.t, l.n = t, n
        lumiere[cle] = l
    end
    return Clamp(0.42 + l.n * 1.1, max(0.42, plancher or 0), 1.05)
end

local vTmp, vPos = Vector(), Vector()
local mReflet = Matrix()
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










T3.EcranMat = true
function T3.Dessiner(m, o)
    materiaux()
    maillages = maillages or construire()
    local mm = maillages
    local e11, e12, e13, e14, e21, e22, e23, e24, e31, e32, e33, e34 = m:Unpack()
    if not o.pos then vPos:SetUnpacked(e14, e24, e34) end
    local nl = niveauLumiere(o.cle or "?", o.pos or vPos, o.plancher)
    local te = T3.Teintes[T3.Teinte] or T3.Teintes.sarcelle
    local tr, tg, tb = te.x * nl, te.y * nl, te.z * nl
    local b = 0.5 + nl * 0.45

    cam.PushModelMatrix(m, true)
        passe(mm.metal, mat.metal, tr, tg, tb)
        brillance(mm.metal, b)
        passe(mm.dos, mat.dos, tr * 1.04, tg * 1.04, tb * 1.04)
        passe(mm.camera, mat.camera, nl, nl, nl)
        passe(mm.logo, mat.logo, nl * 1.05, nl * 1.05, nl * 1.05)
        passe(mm.vitre, mat.uni, 0.012, 0.013, 0.016)
        passe(mm.cameraAvant, mat.uni, 0.03, 0.036, 0.055)
        local em = o.ecranMat or ((o.ecran == "proprio" or o.ecran == "neutre") and ecranVu(o.ecran))
        if em then
            render.SetMaterial(em)
            mm.ecran[1]:Draw()
        else
            passe(mm.ecran, mat.uni, 0.01, 0.011, 0.013)
        end

        local ox, oy, oz = e14, e24, e34
        if o.oeil then ox, oy, oz = o.oeil.x, o.oeil.y, o.oeil.z end
        local dx, dy, dz = ox - e14, oy - e24, oz - e34
        local dl = sqrt(dx * dx + dy * dy + dz * dz)
        if dl > 0.001 then dx, dy, dz = dx / dl, dy / dl, dz / dl end
        local sx = dx * e11 + dy * e21 + dz * e31
        local sy = dx * e12 + dy * e22 + dz * e32
        local sz = dx * e13 + dy * e23 + dz * e33
        local force = (o.reflet or 0.5) * (0.35 + nl * 0.5)
        mReflet:SetField(1, 4, -sx * 0.55)
        mReflet:SetField(2, 4, sy * 0.45)
        mat.reflet:SetMatrix("$basetexturetransform", mReflet)
        if sz > 0 then
            vTmp:SetUnpacked(force, force, force)
            mat.reflet:SetVector("$color", vTmp)
            render.SetMaterial(mat.reflet)
            mm.reflet[1]:Draw()
        else
            local f = force * 0.8
            vTmp:SetUnpacked(f * te.x * 1.4, f * te.y * 1.2, f * te.z * 1.2)
            mat.reflet:SetVector("$color", vTmp)
            render.SetMaterial(mat.reflet)
            mm.dosReflet[1]:Draw()
        end
    cam.PopModelMatrix()
end

function T3.Reconstruire()
    maillages = nil
    for k in pairs(mat) do mat[k] = nil end
end





local function mul(o, a, b)
    local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12 = a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12]
    local b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12 = b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12]
    o[1] = a1 * b1 + a2 * b5 + a3 * b9
    o[2] = a1 * b2 + a2 * b6 + a3 * b10
    o[3] = a1 * b3 + a2 * b7 + a3 * b11
    o[4] = a1 * b4 + a2 * b8 + a3 * b12 + a4
    o[5] = a5 * b1 + a6 * b5 + a7 * b9
    o[6] = a5 * b2 + a6 * b6 + a7 * b10
    o[7] = a5 * b3 + a6 * b7 + a7 * b11
    o[8] = a5 * b4 + a6 * b8 + a7 * b12 + a8
    o[9] = a9 * b1 + a10 * b5 + a11 * b9
    o[10] = a9 * b2 + a10 * b6 + a11 * b10
    o[11] = a9 * b3 + a10 * b7 + a11 * b11
    o[12] = a9 * b4 + a10 * b8 + a11 * b12 + a12
    return o
end


local function mulInv(o, a, b)
    local r1, r2, r3, r4, r5, r6, r7, r8, r9 = a[1], a[5], a[9], a[2], a[6], a[10], a[3], a[7], a[11]
    local tx, ty, tz = -(a[1] * a[4] + a[5] * a[8] + a[9] * a[12]), -(a[2] * a[4] + a[6] * a[8] + a[10] * a[12]), -(a[3] * a[4] + a[7] * a[8] + a[11] * a[12])
    local b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12 = b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12]
    o[1] = r1 * b1 + r2 * b5 + r3 * b9
    o[2] = r1 * b2 + r2 * b6 + r3 * b10
    o[3] = r1 * b3 + r2 * b7 + r3 * b11
    o[4] = r1 * b4 + r2 * b8 + r3 * b12 + tx
    o[5] = r4 * b1 + r5 * b5 + r6 * b9
    o[6] = r4 * b2 + r5 * b6 + r6 * b10
    o[7] = r4 * b3 + r5 * b7 + r6 * b11
    o[8] = r4 * b4 + r5 * b8 + r6 * b12 + ty
    o[9] = r7 * b1 + r8 * b5 + r9 * b9
    o[10] = r7 * b2 + r8 * b6 + r9 * b10
    o[11] = r7 * b3 + r8 * b7 + r9 * b11
    o[12] = r7 * b4 + r8 * b8 + r9 * b12 + tz
    return o
end

local function depuis(o, vm)
    local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12 = vm:Unpack()
    o[1], o[2], o[3], o[4], o[5], o[6], o[7], o[8], o[9], o[10], o[11], o[12] = a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12
    return o
end

local function vers(vm, a)
    vm:SetUnpacked(a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12], 0, 0, 0, 1)
    return vm
end

local function nouvelle() return { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0 } end


local function rotation(a)
    local m = Matrix()
    m:Rotate(a)
    return depuis(nouvelle(), m)
end


local function repere(o, xx, xy, xz, yx, yy, yz, px, py, pz)
    local l = sqrt(xx * xx + xy * xy + xz * xz)
    xx, xy, xz = xx / l, xy / l, xz / l
    local k = yx * xx + yy * xy + yz * xz
    yx, yy, yz = yx - k * xx, yy - k * xy, yz - k * xz
    l = sqrt(yx * yx + yy * yy + yz * yz)
    if l < 1e-6 then yx, yy, yz = -xy, xx, 0 l = sqrt(yx * yx + yy * yy) + 1e-9 end
    yx, yy, yz = yx / l, yy / l, yz / l
    local zx, zy, zz = xy * yz - xz * yy, xz * yx - xx * yz, xx * yy - xy * yx
    o[1], o[2], o[3], o[4] = xx, yx, zx, px
    o[5], o[6], o[7], o[8] = xy, yy, zy, py
    o[9], o[10], o[11], o[12] = xz, yz, zz, pz
    return o
end


local squelettes = {}
local function squelette(modele, sequence)
    local cle = modele .. "|" .. (sequence or "")
    if squelettes[cle] ~= nil then return squelettes[cle] or nil end
    squelettes[cle] = false
    local e = ClientsideModel(modele, RENDERGROUP_OTHER)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    e:SetPos(Vector(0, 0, 0))
    e:SetAngles(Angle(0, 0, 0))
    if sequence then
        local s = e:LookupSequence(sequence)
        if s and s >= 0 then e:ResetSequence(s) e:SetCycle(0) end
    end
    e:InvalidateBoneCache()
    e:SetupBones()
    local t = { n = e:GetBoneCount(), nom = {}, parent = {}, abs = {}, loc = {}, idx = {} }
    for i = 0, t.n - 1 do
        local nom = e:GetBoneName(i)
        t.nom[i], t.idx[nom], t.parent[i] = nom, i, e:GetBoneParent(i)
        local m = e:GetBoneMatrix(i)
        if m then t.abs[i] = depuis(nouvelle(), m) end
    end
    for i = 0, t.n - 1 do
        local p = t.parent[i]
        if t.abs[i] then
            t.loc[i] = (p >= 0 and t.abs[p]) and mulInv(nouvelle(), t.abs[p], t.abs[i]) or depuis(nouvelle(), vers(Matrix(), t.abs[i]))
        end
    end
    e:Remove()
    squelettes[cle] = t
    return t
end




T3.Reglages = T3.Reglages or {


    prise = { pos = Vector(L / 2 + 1.9, -1.3, -1.6), doigts = Vector(-0.9, 0.44, 0), dos = Vector(0.1, 0, -1) },


    doigts = { { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 } },
    pouce = { Angle(0, 0, 0), Angle(0, 0, 0), Angle(0, 0, 0) },

    epaule = Vector(2.2, -7.2, -10.6), pole = Vector(-0.25, -0.55, -1),

    bas = { o = Vector(0, -2.8, 15.6), a = Angle(0, 0, -38) },
    haut = { o = Vector(0, 0.3, 10.0), a = Angle(0, 0, 0) },
    sortie = { o = Vector(0, -9, -3), a = Angle(0, 0, -20) },

    monde = { avant = 13.5, haut = -9.5, inclinaison = 52, pole = Vector(-0.35, 0.55, -1) },
    fov = 62,
}
local RG = T3.Reglages

local prises = {}
local plis = {}
local function calculerPrise()
    local p, x, y = RG.prise.pos, RG.prise.doigts, RG.prise.dos
    prises[1] = repere(nouvelle(), x.x, x.y, x.z, y.x, y.y, y.z, p.x, p.y, p.z)
    prises[2] = repere(nouvelle(), -x.x, x.y, x.z, -y.x, y.y, y.z, -p.x, p.y, p.z)
    for cote = 1, 2 do
        local s = cote == 1 and 1 or -1
        local t = {}
        for d = 1, 4 do
            for j = 1, 3 do
                t["Finger" .. d .. (j == 1 and "" or tostring(j - 1))] = rotation(Angle(0, RG.doigts[d][j], 0))
            end
        end
        for j, suffixe in ipairs({ "0", "01", "02" }) do
            local a = RG.pouce[j]
            t["Finger" .. suffixe] = rotation(Angle(a.p * s, a.y, a.r * s))
        end
        plis[cote] = t
    end
end
calculerPrise()
function T3.Regler(r)
    for k, v in pairs(r or {}) do RG[k] = v end
    calculerPrise()
end




local function bras(haut, avant, sx, sy, sz, wx, wy, wz, px, py, pz, l1, l2)
    local dx, dy, dz = wx - sx, wy - sy, wz - sz
    local d = sqrt(dx * dx + dy * dy + dz * dz)
    if d < 1e-4 then d, dx, dy, dz = 1e-4, 1, 0, 0 end
    dx, dy, dz = dx / d, dy / d, dz / d
    local dd = Clamp(d, abs(l1 - l2) + 0.05, (l1 + l2) * 0.999)
    local k = px * dx + py * dy + pz * dz
    local qx, qy, qz = px - k * dx, py - k * dy, pz - k * dz
    local ql = sqrt(qx * qx + qy * qy + qz * qz)
    if ql < 1e-5 then qx, qy, qz, ql = -dy, dx, 0, sqrt(dx * dx + dy * dy) + 1e-9 end
    qx, qy, qz = qx / ql, qy / ql, qz / ql
    local a = (l1 * l1 - l2 * l2 + dd * dd) / (2 * dd)
    local h = sqrt(max(l1 * l1 - a * a, 0))
    local ex, ey, ez = sx + dx * a + qx * h, sy + dy * a + qy * h, sz + dz * a + qz * h

    local ux, uy, uz = ex - sx, ey - sy, ez - sz
    local ul = sqrt(ux * ux + uy * uy + uz * uz)
    ux, uy, uz = ux / ul, uy / ul, uz / ul
    local fx, fy, fz = wx - ex, wy - ey, wz - ez
    local fl = sqrt(fx * fx + fy * fy + fz * fz)
    if fl < 1e-6 then fx, fy, fz, fl = dx, dy, dz, 1 end
    fx, fy, fz = fx / fl, fy / fl, fz / fl
    local zx, zy, zz = fy * uz - fz * uy, fz * ux - fx * uz, fx * uy - fy * ux
    local zl = sqrt(zx * zx + zy * zy + zz * zz)
    if zl < 1e-4 then

        zx, zy, zz = qy * dz - qz * dy, qz * dx - qx * dz, qx * dy - qy * dx
        zl = sqrt(zx * zx + zy * zy + zz * zz) + 1e-9
    end
    zx, zy, zz = zx / zl, zy / zl, zz / zl

    local yx, yy, yz = zy * uz - zz * uy, zz * ux - zx * uz, zx * uy - zy * ux
    haut[1], haut[2], haut[3], haut[4] = ux, yx, zx, sx
    haut[5], haut[6], haut[7], haut[8] = uy, yy, zy, sy
    haut[9], haut[10], haut[11], haut[12] = uz, yz, zz, sz
    yx, yy, yz = zy * fz - zz * fy, zz * fx - zx * fz, zx * fy - zy * fx
    avant[1], avant[2], avant[3], avant[4] = fx, yx, zx, ex
    avant[5], avant[6], avant[7], avant[8] = fy, yy, zy, ey
    avant[9], avant[10], avant[11], avant[12] = fz, yz, zz, ez
end



local COTES = { "R", "L" }
local function planBras(sq, cible)
    local plan = { cotes = {} }
    for c, lettre in ipairs(COTES) do
        local p = "ValveBiped.Bip01_" .. lettre .. "_"
        local haut, avant, main, clav = cible:LookupBone(p .. "UpperArm"), cible:LookupBone(p .. "Forearm"), cible:LookupBone(p .. "Hand"), cible:LookupBone(p .. "Clavicle")
        local rh, ra, rm = sq.idx[p .. "UpperArm"], sq.idx[p .. "Forearm"], sq.idx[p .. "Hand"]
        if not (haut and avant and main and rh and ra and rm and sq.abs[rh] and sq.abs[ra] and sq.abs[rm]) then return nil end
        local function dist(i, j) local a, b = sq.abs[i], sq.abs[j] return sqrt((a[4] - b[4]) ^ 2 + (a[8] - b[8]) ^ 2 + (a[12] - b[12]) ^ 2) end
        local cote = { haut = haut, avant = avant, main = main, clav = clav, l1 = dist(rh, ra), l2 = dist(ra, rm),
            mHaut = nouvelle(), mAvant = nouvelle(), mMain = nouvelle(), enfants = {}, rep = {} }


        local matrice = { [rh] = cote.mHaut, [ra] = cote.mAvant, [rm] = cote.mMain }
        for i = 0, sq.n - 1 do
            local pr = sq.parent[i]
            if not matrice[i] and pr >= 0 and matrice[pr] and sq.loc[i] then
                local ci = cible:LookupBone(sq.nom[i])
                local suffixe = string.match(sq.nom[i], "_(Finger%d+)$")


                local absolu = suffixe ~= nil and string.match(suffixe, "^Finger[1-4]") ~= nil


                local groupe = suffixe and "doigt" or (string.find(sq.nom[i], "Anim_Attachment", 1, true) and "attache" or "aide")
                local e = { os = ci, pm = matrice[pr], loc = sq.loc[i], m = nouvelle(), doigt = suffixe, absolu = absolu, groupe = groupe, tmp = suffixe and nouvelle() or nil }
                matrice[i] = e.m
                cote.enfants[#cote.enfants + 1] = e
                if ci and not cote.rep[groupe] then cote.rep[groupe] = ci end
            end
        end
        plan.cotes[c] = cote
    end
    return plan
end

local scratch = Matrix()
local IDENTITE = nouvelle()




















local ATTENTE = 15
local UTILISE = BONE_USED_BY_ANYTHING or 524032

local function ecrire(ent, os, m, verifier)
    if verifier and not ent:BoneHasFlag(os, UTILISE) then return false end
    vers(scratch, m)
    ent:SetBoneMatrix(os, scratch)
    return true
end



local function poserCote(ent, cote, c, verifier, ok)
    if not ecrire(ent, cote.haut, cote.mHaut, verifier) then return end
    ecrire(ent, cote.avant, cote.mAvant, verifier)
    ecrire(ent, cote.main, cote.mMain, verifier)
    local pl = plis[c]
    for _, e in ipairs(cote.enfants) do
        local pli = e.doigt and pl[e.doigt]
        if e.absolu then
            local r, t, l = pli or IDENTITE, e.tmp, e.loc
            t[1], t[2], t[3], t[4] = r[1], r[2], r[3], l[4]
            t[5], t[6], t[7], t[8] = r[5], r[6], r[7], l[8]
            t[9], t[10], t[11], t[12] = r[9], r[10], r[11], l[12]
            mul(e.m, e.pm, t)
        elseif pli then
            mul(e.tmp, e.loc, pli)
            mul(e.m, e.pm, e.tmp)
        else
            mul(e.m, e.pm, e.loc)
        end
        if e.os and (not ok or ok[e.groupe]) then ecrire(ent, e.os, e.m, verifier) end
    end
end





local VM_MODELE = "models/weapons/c_arms.mdl"
local DUREE_LEVER, DUREE_BAISSER, DUREE_SORTIE = 0.25, 0.3, 0.35
local P = T3.P or {}
T3.P = P
P.tabLoc, P.vmW = P.tabLoc or nouvelle(), P.vmW or nouvelle()
P.t, P.vit = P.t or 0, P.vit or 0
local mVM, mTabLocal, mTab = Matrix(), Matrix(), Matrix()
local aTmp = Angle()
local tmpA, tmpH, tmpF, tmpC = nouvelle(), nouvelle(), nouvelle(), nouvelle()

local function lisse(x) return x * x * (3 - 2 * x) end

local function ouverte() return KC.TabletteOuverte ~= nil and KC.TabletteOuverte() == true end

local function preparerVue(vm)
    local ref = squelette(VM_MODELE, "reference")
    local idle = squelette(VM_MODELE, "fists_idle_01")
    if not ref or not idle then return end
    P.plan = planBras(ref, vm)
    P.tronc = {}
    for _, nom in ipairs({ "ValveBiped.Bip01_Spine4" }) do
        local i, o = idle.idx[nom], vm:LookupBone(nom)
        if i and o and idle.abs[i] then P.tronc[#P.tronc + 1] = { os = o, abs = idle.abs[i], m = nouvelle() } end
    end
    P.clav = {}
    for c, lettre in ipairs(COTES) do
        local nom = "ValveBiped.Bip01_" .. lettre .. "_Clavicle"
        local i, o = idle.idx[nom], vm:LookupBone(nom)
        if i and o and idle.abs[i] then P.clav[c] = { os = o, abs = idle.abs[i], m = nouvelle() } end
    end
end

local function retirerRappelVue()
    if not P.cb or P.retrait then return end
    P.retrait = true
    local vm, cb = P.vm, P.cb
    timer.Simple(0, function()
        if IsValid(vm) then vm:RemoveCallback("BuildBonePositions", cb) end
        if P.cb == cb then P.cb, P.vm = nil, nil end
        P.retrait = false
    end)
end


local function poserVue(ent, W, tabLoc)
    for _, o in ipairs(P.tronc) do
        mul(o.m, W, o.abs)
        ecrire(ent, o.os, o.m, true)
    end
    local ep, po = RG.epaule, RG.pole
    for c, cote in ipairs(P.plan.cotes) do
        local s = c == 1 and 1 or -1
        local sx, sy, sz = ep.x, ep.y * s, ep.z

        local cl = P.clav[c]
        if cl then
            local a = cl.abs
            repere(tmpC, sx - a[4], sy - a[8], sz - a[12], a[2], a[6], a[10], a[4], a[8], a[12])
            mul(cl.m, W, tmpC)
            ecrire(ent, cl.os, cl.m, true)
        end

        mul(tmpA, tabLoc, prises[c])
        bras(tmpH, tmpF, sx, sy, sz, tmpA[4], tmpA[8], tmpA[12], po.x, po.y * s, po.z, cote.l1, cote.l2)
        mul(cote.mHaut, W, tmpH)
        mul(cote.mAvant, W, tmpF)
        mul(cote.mMain, W, tmpA)
        poserCote(ent, cote, c, true)
    end
end

local function rappelVue(ent)
    local ply = LocalPlayer()
    local w = IsValid(ply) and ply:GetActiveWeapon()
    if not tenue(w) or ent:GetModel() ~= VM_MODELE then retirerRappelVue() return end
    if not P.ecrire or P.frame ~= FrameNumber() or not P.plan then return end
    poserVue(ent, P.vmW, P.tabLoc)
end


function T3.PoserVueBanc(ent, mVue, mTabLocale)
    if not P.plan then preparerVue(ent) end
    if not P.plan then return end
    local W, TL = T3.bancW or nouvelle(), T3.bancTL or nouvelle()
    T3.bancW, T3.bancTL = W, TL
    poserVue(ent, depuis(W, mVue), depuis(TL, mTabLocale))
end
function T3.PoseLocale(t)
    local b, h = RG.bas, RG.haut
    local o = LerpVector(t, b.o, h.o)
    local a = LerpAngle(t, b.a, h.a)
    local m = Matrix()
    m:SetUnpacked(0, 0, -1, o.z, -1, 0, 0, -o.x, 0, 1, 0, o.y, 0, 0, 0, 1)
    m:Rotate(a)
    return m
end

T3.RappelVue = rappelVue

function T3.Deploiement(w, force)
    if P.arme == w and not force then return end
    P.arme = w
    P.sortieA = RealTime()
    P.aideA = RealTime()
    P.etat, P.t, P.anim = "bas", 0, nil
    if ouverte() then P.etat, P.t, P.ouverteA = "ouverte", 1, RealTime() end
end

function T3.Rangement(w)
    if w and P.arme ~= w then return end
    timer.Remove("KavenCapital_T3D_Ouvrir")
    if ouverte() and KC.FermerTablette then KC.FermerTablette() end
    retirerRappelVue()
    P.arme = nil
    P.etat, P.t, P.anim = "bas", 0, nil
end



function T3.Lever(w, ecran, sansOuvrir)
    if not IsValid(w) then return end
    if P.arme ~= w then T3.Deploiement(w) end
    if ouverte() then
        if ecran and KC.OuvrirTablette then KC.OuvrirTablette(ecran) end
        return
    end
    if P.etat == "monte" then return end
    local rt = RealTime()
    local reste = DUREE_LEVER * (1 - (P.t or 0))
    P.etat = "monte"
    P.anim = { de = P.t or 0, vers = 1, debut = rt, duree = max(reste, 0.05) }
    if sansOuvrir then return end
    timer.Create("KavenCapital_T3D_Ouvrir", max(reste, 0.05), 1, function()
        local ply = LocalPlayer()
        local a = IsValid(ply) and ply:GetActiveWeapon()
        if not (IsValid(a) and a:GetClass() == ARME) or P.etat ~= "monte" then return end
        P.etat, P.ouverteA = "ouverte", RealTime()
        if KC.OuvrirTablette then KC.OuvrirTablette(ecran) end
    end)
end

function T3.PositionVue(w, pos, ang)


    if P.arme ~= w or (FrameNumber() - (P.frame or -100) > 30 and P.etat ~= "ouverte" and not ouverte()) then T3.Deploiement(w, true) end
    local rt = RealTime()

    local ouv = ouverte()
    if ouv and P.etat ~= "ouverte" and P.etat ~= "monte" then P.etat, P.t, P.anim, P.ouverteA = "ouverte", 1, nil, rt end
    if P.etat == "monte" and not P.anim and ouv then P.etat, P.ouverteA = "ouverte", P.ouverteA or rt end
    if not ouv and P.etat == "ouverte" and rt - (P.ouverteA or 0) > 0.3 then
        P.etat = "descend"
        P.anim = { de = P.t, vers = 0, debut = rt, duree = DUREE_BAISSER }
    end
    local a = P.anim
    if a then
        local k = Clamp((rt - a.debut) / a.duree, 0, 1)
        P.t = a.de + (a.vers - a.de) * lisse(k)
        if k >= 1 then
            P.anim, P.t = nil, a.vers
            if P.etat == "descend" then P.etat = "bas" end
        end
    end
    local t = P.t or 0
    local b, h, so = RG.bas, RG.haut, RG.sortie
    local bo, ho, ba, hb = b.o, h.o, b.a, h.a
    local ox, oy, oz = bo.x + (ho.x - bo.x) * t, bo.y + (ho.y - bo.y) * t, bo.z + (ho.z - bo.z) * t
    local ap, ay, ar = ba.p + (hb.p - ba.p) * t, ba.y + (hb.y - ba.y) * t, ba.r + (hb.r - ba.r) * t

    local s = 1 - lisse(Clamp((rt - (P.sortieA or 0)) / DUREE_SORTIE, 0, 1))
    if s > 0 then
        ox, oy, oz = ox + so.o.x * s, oy + so.o.y * s, oz + so.o.z * s
        ap, ay, ar = ap + so.a.p * s, ay + so.a.y * s, ar + so.a.r * s
    end

    local ply = LocalPlayer()
    if rt - (P.vitA or 0) > 0.1 and IsValid(ply) then
        P.vitA = rt
        P.vitCible = min(ply:GetVelocity():Length2D() / 220, 1) * (ply:IsOnGround() and 1 or 0.4)
    end
    P.vit = P.vit + ((P.vitCible or 0) - P.vit) * min(FrameTime() * 7, 1)
    local v = P.vit * (1 - t)
    local ct = CurTime()
    ox = ox + cos(ct * 5.6) * 0.30 * v
    oy = oy - abs(sin(ct * 5.6)) * 0.36 * v + sin(rt * 1.7) * 0.045 * (1 - t)
    ar = ar + sin(ct * 5.6) * 0.9 * v
    ay = ay + cos(ct * 5.6) * 0.6 * v
    mVM:SetTranslation(pos)
    mVM:SetAngles(ang)

    mTabLocal:SetUnpacked(0, 0, -1, oz, -1, 0, 0, -ox, 0, 1, 0, oy, 0, 0, 0, 1)
    aTmp.p, aTmp.y, aTmp.r = ap, ay, ar
    mTabLocal:Rotate(aTmp)
    mTab:Set(mVM)
    mTab:Mul(mTabLocal)
    depuis(P.tabLoc, mTabLocal)
    depuis(P.vmW, mVM)
    P.frame = FrameNumber()
    return pos, ang
end

function T3.PreVue(w, vm)
    if P.arme ~= w then T3.Deploiement(w) end
    if vm:GetModel() ~= VM_MODELE then return end
    if P.vm ~= vm or not P.cb then
        if IsValid(P.vm) and P.cb then P.vm:RemoveCallback("BuildBonePositions", P.cb) end
        P.vm = vm
        P.cb = vm:AddCallback("BuildBonePositions", function(e) T3.RappelVue(e) end)
        P.cbImage = FrameNumber()
        P.retrait = false
    end
    if not P.plan then preparerVue(vm) end
end



local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local lumMains = { t = -1, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 } }


local LUEUR = { 0.035, 0.16, 0.15 }
local function dessinerMains(ply)
    local h = ply:GetHands()
    if not IsValid(h) or not IsValid(h:GetParent()) then return end
    local rt = RealTime()
    if rt - lumMains.t > 0.1 then
        lumMains.t = rt
        local o = EyePos()

        local _, _, nx, _, _, _, ny, _, _, _, nz = mTab:Unpack()
        for i = 1, 6 do
            local l = render.ComputeLighting(o, DIRS[i])
            local d = DIRS[i]
            local k = max(0, -(d.x * nx + d.y * ny + d.z * nz))
            local c = lumMains[i]
            c[1], c[2], c[3] = max(l.x, 0.035) + LUEUR[1] * k, max(l.y, 0.035) + LUEUR[2] * k, max(l.z, 0.035) + LUEUR[3] * k
        end
    end
    render.SuppressEngineLighting(true)
    for i = 1, 6 do
        local c = lumMains[i]
        render.SetModelLighting(i - 1, c[1], c[2], c[3])
    end
    h:DrawModel()
    render.SuppressEngineLighting(false)
end

local vOeil = Vector()
local optsVue = { ecran = "proprio", cle = "vue", plancher = 0.15, reflet = 0.55, pos = vOeil, oeil = vOeil }
function T3.PostVue(w, vm)
    if P.frame ~= FrameNumber() then return end

    if P.etat == "ouverte" and ouverte() and RealTime() - (P.ouverteA or 0) > 0.35 then return end
    vOeil:SetUnpacked(P.vmW[4], P.vmW[8], P.vmW[12])
    T3.Dessiner(mTab, optsVue)



    local ply = LocalPlayer()
    local h = ply:GetHands()
    local mdl = IsValid(h) and h:GetModel() or ""
    local f = FrameNumber()
    if h ~= P.mains or mdl ~= P.mainsModele then P.mains, P.mainsModele, P.mainsImage = h, mdl, f end
    if P.cb and P.plan and f - (P.mainsImage or 0) >= ATTENTE and f - (P.cbImage or 0) >= ATTENTE then

        P.ecrire = true
        vm:InvalidateBoneCache()
        vm:SetupBones()
        P.ecrire = false
        dessinerMains(ply)
    end
end

local aidePolice
local AIDE_TEXTE, AIDE_OMBRE = Color(244, 247, 243), Color(7, 17, 21)
function T3.AideHUD(w)
    if P.etat ~= "bas" or not P.aideA then return end
    local a = Clamp(1 - (RealTime() - P.aideA - 6) / 1.5, 0, 1)
    if a <= 0 then return end
    if not aidePolice then
        aidePolice = true
        surface.CreateFont("KcT3D_Aide", { font = "Kaven Texte Moyen", size = max(14, floor(ScrH() / 1080 * 18)), weight = 400, antialias = true, extended = true })
    end
    AIDE_TEXTE.a, AIDE_OMBRE.a = 215 * a, 170 * a
    draw.SimpleTextOutlined("Clic gauche : ouvrir Kaven Capital      Clic droit : les dossiers", "KcT3D_Aide", ScrW() / 2, ScrH() - 74,
        AIDE_TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, AIDE_OMBRE)
end




local J = T3.J or setmetatable({}, { __mode = "k" })
T3.J = J





local function passeJoueur(ply)
    local d = J[ply]
    if not d or d.retrait or d.ecrire or not d.cb then return end
    d.ecrire = true
    ply:InvalidateBoneCache()
    ply:SetupBones()
    d.ecrire = false
end

local function surveillerDessins()
    if next(J) ~= nil then
        hook.Add("PrePlayerDraw", "KavenCapital_T3D_Pose", function(ply) passeJoueur(ply) end)
    else
        hook.Remove("PrePlayerDraw", "KavenCapital_T3D_Pose")
    end
end

local function retirerRappelJoueur(ply)
    local d = J[ply]
    if not d or d.retrait then return end
    d.retrait = true
    timer.Simple(0, function()
        if IsValid(ply) and d.cb then ply:RemoveCallback("BuildBonePositions", d.cb) end
        if J[ply] == d then J[ply] = nil end
        surveillerDessins()
    end)
end


local function repereMonde(d, ply)
    if not d.spine then d.spine = ply:LookupBone("ValveBiped.Bip01_Spine4") or ply:LookupBone("ValveBiped.Bip01_Spine2") or -1 end
    local px, py, pz
    local ms = d.spine >= 0 and ply:GetBoneMatrix(d.spine)
    if ms then
        local _, _, _, x, _, _, _, y, _, _, _, z = ms:Unpack()
        px, py, pz = x, y, z
    else
        local p = ply:GetPos()
        px, py, pz = p.x, p.y, p.z + (ply:Crouching() and 30 or 52)
    end
    local lacet = rad(ply:EyeAngles().y)
    local fx, fy = cos(lacet), sin(lacet)
    local M = RG.monde
    local phi = rad(M.inclinaison)
    local cp, sp = cos(phi), sin(phi)
    local cx, cy, cz = px + fx * M.avant, py + fy * M.avant, pz + M.haut
    local t = d.mTab

    t[1], t[2], t[3], t[4] = fy, fx * cp, -fx * sp, cx
    t[5], t[6], t[7], t[8] = -fx, fy * cp, -fy * sp, cy
    t[9], t[10], t[11], t[12] = 0, sp, cp, cz
    d.fx, d.fy = fx, fy
    d.frame = FrameNumber()
    return true
end

local function rappelJoueur(ply)
    local d = J[ply]
    if not d or d.retrait then return end
    local w = ply:GetActiveWeapon()
    if not tenue(w) or not ply:Alive() or ply:InVehicle() then retirerRappelJoueur(ply) return end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
    local mdl = ply:GetModel()
    if d.modele ~= mdl then
        d.modele, d.spine = mdl, nil
        local sq = squelette(mdl, "reference")
        d.plan = sq and planBras(sq, ply) or false
    end
    if not d.plan then return end
    if FrameNumber() - (d.cbImage or 0) < ATTENTE then return end

    if not d.ecrire then return end
    repereMonde(d, ply)
    local po = RG.monde.pole
    for c, cote in ipairs(d.plan.cotes) do
        local s = c == 1 and 1 or -1
        mul(cote.mMain, d.mTab, prises[c])
        local mh = ply:GetBoneMatrix(cote.haut)
        if not mh or not ply:GetBoneMatrix(cote.main) then return end
        local _, _, _, sx, _, _, _, sy, _, _, _, sz = mh:Unpack()

        local px, py = d.fx * po.x + d.fy * po.y * s, d.fy * po.x - d.fx * po.y * s
        bras(cote.mHaut, cote.mAvant, sx, sy, sz, cote.mMain[4], cote.mMain[8], cote.mMain[12], px, py, po.z, cote.l1, cote.l2)
        poserCote(ply, cote, c, true)
    end
end

local mMonde = Matrix()
local optsMonde = { ecran = "neutre", plancher = 0.1, reflet = 0.4 }
local oeilMonde, oeilImage = Vector(), -1
local function oeil()
    local f = FrameNumber()
    if f ~= oeilImage then oeilImage = f oeilMonde:Set(EyePos()) end
    return oeilMonde
end
function T3.DessinerMonde(w)
    local ply = w:GetOwner()
    if not IsValid(ply) or not ply:IsPlayer() then

        mMonde:SetTranslation(w:GetPos() + w:GetUp() * (E / 2))
        mMonde:SetAngles(w:GetAngles())
        optsMonde.ecran, optsMonde.cle, optsMonde.pos, optsMonde.oeil = "neutre", w, nil, oeil()
        T3.Dessiner(mMonde, optsMonde)
        return
    end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
    local d = J[ply]
    if not d or d.retrait then
        d = { mTab = nouvelle(), cbImage = FrameNumber() }
        J[ply] = d
        d.cb = ply:AddCallback("BuildBonePositions", rappelJoueur)
        surveillerDessins()
    end
    if d.frame ~= FrameNumber() then repereMonde(d, ply) end
    vers(mMonde, d.mTab)
    optsMonde.ecran = ply == LocalPlayer() and "proprio" or "neutre"
    optsMonde.cle, optsMonde.pos, optsMonde.oeil = ply, nil, oeil()
    T3.Dessiner(mMonde, optsMonde)
end








local TRANCHES = {
    function() textureMat("cadre") end,
    function() textureMat("dos") end,
    function() textureMat("camera") end,
    function() textureMat("logo") end,
    function() textureMat("reflet") end,
    function() materiaux() end,
    function() maillages = maillages or construire() end,
    function() squelette(VM_MODELE, "reference") end,
    function() squelette(VM_MODELE, "fists_idle_01") end,
}
local tranche = 0
function T3.Preparer()
    if tranche >= #TRANCHES then return true end
    tranche = tranche + 1
    local ok, err = pcall(TRANCHES[tranche])
    if not ok then ErrorNoHalt("[Kaven Capital] tablette 3D, préparation " .. tranche .. " : " .. tostring(err) .. "\n") end
    return tranche >= #TRANCHES
end


if T3.Nettoyer then T3.Nettoyer() end
function T3.Nettoyer()
    if IsValid(P.vm) and P.cb then P.vm:RemoveCallback("BuildBonePositions", P.cb) end
    P.cb, P.vm, P.plan = nil, nil, nil
    for ply, d in pairs(J) do
        if IsValid(ply) and d.cb then ply:RemoveCallback("BuildBonePositions", d.cb) end
        J[ply] = nil
    end
    hook.Remove("PrePlayerDraw", "KavenCapital_T3D_Pose")
    hook.Remove("PreRender", "KavenCapital_Tablette3D")
    T3.peintreActif = false
end

