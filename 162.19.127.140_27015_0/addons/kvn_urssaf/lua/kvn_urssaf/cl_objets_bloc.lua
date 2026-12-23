-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_objets_bloc.lua






















local O = KvnUrssaf.Objets
KvnUrssaf.Bloc = KvnUrssaf.Bloc or {}
local B = KvnUrssaf.Bloc
B.Etat = B.Etat or { leve = 0, outil = "aucun", u1 = 1, v1 = 1, grade = 1 }
local E = B.Etat
B.Impact = B.Impact or 0


local FL, FH = 8.27, 11.69
local PL, PH = 9.92, 14.34
local PY = -0.0275
local RC = 0.33




local ZF = 0.05
local DZ_PINCE = ZF - 0.021
B.FL, B.FH, B.PL, B.PH, B.ZF = FL, FH, PL, PH, ZF
local YT = FH / 2


local VARIANTES = {
    isorel = { ep = 0.12, rb = 0.018, face = "planche_isorel", grain = "fibres", echelle = 9, dosTeinte = Vector(0.78, 0.7, 0.62), echelleDos = 5,
        chant = { "fibres", Vector(1.35, 0.95, 0.62) }, reflet = 0.10, metal = "chrome", decor = { 0, 7.6, 0.42 } },
    cuir = { ep = 0.22, rb = 0.085, face = "planche_cuir", grain = "grain_cuir", echelle = 7, echelleDos = 7,
        chant = { "grain_cuir", Vector(0.34, 0.34, 0.37) }, reflet = 0.09, metal = "chrome", decor = { 1, 5.0, 0.72 }, couture = true },
    ["or"] = { ep = 0.16, rb = 0.03, face = "planche_or", grain = "brosse", echelle = 3, echelleDos = 3,
        chant = { "brosse", Vector(1.9, 1.55, 0.95) }, reflet = 0.42, metal = "or_poli", decor = { 2, 6.2, 0.62 }, filets = true, etoile = true },
}
function B.Variante(grade)
    grade = tonumber(grade) or 1
    if grade >= 6 then return "or" elseif grade >= 3 then return "cuir" end
    return "isorel"
end


local mg = {}
local commun

local function papierGondole(c, largeur, hauteur, z0, zMax, rot, dx, dy, amp, graine)
    local ca, sa = math.cos(math.rad(rot)), math.sin(math.rad(rot))
    c:Grille(12, 16, function(i, j)
        local u, v = i / 12, j / 16
        local x = (u - 0.5) * largeur
        local y = (0.5 - v) * hauteur

        local bord = math.min(u, 1 - u, v * 3, 1 - v) * math.min(largeur, hauteur)
        local libre = math.Clamp(1 - bord / 0.55, 0, 1) ^ 2
        local bas = math.Clamp((v - 0.55) / 0.45, 0, 1)
        local coin = (math.abs(u - 0.5) * 2) ^ 3 * bas ^ 2
        local z = z0 + amp * libre * bas * (0.55 + 0.45 * math.sin(u * 7.3 + graine) * math.sin(v * 5.1 + graine * 1.7)) + amp * 1.3 * coin
        local px = x * ca - y * sa + dx
        local py = x * sa + y * ca + dy


        local dehors = math.max(math.abs(px) - FL / 2, math.abs(py) - FH / 2)
        if dehors < 0.35 then z = math.min(z, zMax) end
        return Vector(px, py, z), Vector(0, 0, 1), u, v
    end)
end

local function construirePince(c, metal)

    local b = O.Constructeur()
    b:Boite(Vector(-1.72, YT + 0.30, 0), Vector(1.72, YT + 1.12, 0.035), 0.012, 1)

    b:Pousser(O.Repere(Vector(0, 0, -1), Vector(0, 1, 0), Vector(1, 0, 0), Vector(-1.74, YT + 0.42, 0.14)))
    b:Tour({ { 0, 0 }, { 0.105, 0.005 }, { 0.11, 0.03 }, { 0.11, 3.45 }, { 0.105, 3.475 }, { 0, 3.48 } }, 18)
    b:Retirer()

    for _, x in ipairs({ -1.42, 1.42 }) do
        b:Pousser(O.TR(Vector(x, YT + 0.78, 0.035)))
        b:Tour({ { 0.12, 0 }, { 0.12, 0.012 }, { 0.1, 0.04 }, { 0.06, 0.062 }, { 0, 0.07 } }, 16)
        b:Retirer()
    end

    for _, x0 in ipairs({ -1.25, 0.95 }) do
        for k = 0, 3 do
            local pts = {}
            for s = 0, 16 do
                local a = s / 16 * math.pi * 2
                pts[#pts + 1] = Vector(x0 + k * 0.075 + s / 16 * 0.075, YT + 0.42 + math.cos(a) * 0.14, 0.14 + math.sin(a) * 0.14)
            end
            b:Tube(pts, 0.022, 6)
        end
    end

    local fil = {}
    local function arc(cx, cy, r, a0, a1, n)
        for s = 0, n do
            local a = math.rad(a0 + (a1 - a0) * s / n)
            fil[#fil + 1] = { cx + math.cos(a) * r, cy + math.sin(a) * r }
        end
    end
    fil[#fil + 1] = { -1.2, 0 }
    arc(-0.95, 0.46, 0.25, 180, 90, 5)
    arc(0.95, 0.46, 0.25, 90, 0, 5)
    fil[#fil + 1] = { 1.2, 0 }
    local pts = {}
    for _, p in ipairs(fil) do
        local t = p[2] / 0.71
        pts[#pts + 1] = Vector(p[1], YT + 0.42 + p[2], 0.16 + t * 0.26)
    end
    b:Tube(pts, 0.052, 8, true)
    c.metal = b

    local j = O.Constructeur()
    local N = 14
    local function profil(s)
        local y = YT + 0.42 - 1.08 * s
        local z = 0.03 + 0.23 * (1 - s) ^ 1.35 + 0.075 * math.sin(math.pi * s)
        return y, z
    end
    local function demiLargeur(s)
        local base = 1.72 - 0.08 * s

        local r = 0.26
        local l = 1.08
        local d = (1 - s) * l
        if d < r then
            local k = r - d
            base = base - (r - math.sqrt(math.max(0, r * r - k * k)))
        end
        return base
    end
    for i = 0, N - 1 do
        local s0, s1 = i / N, (i + 1) / N
        local y0, z0 = profil(s0)
        local y1, z1 = profil(s1)
        local w0, w1 = demiLargeur(s0), demiLargeur(s1)
        local t = Vector(0, y1 - y0, z1 - z0):GetNormalized()
        local n = Vector(0, -t.z, t.y)
        if n.z < 0 then n = -n end
        local nA = n

        j:Quad(Vector(-w0, y0, z0), Vector(w0, y0, z0), Vector(w1, y1, z1), Vector(-w1, y1, z1), nA, { { s0, 0 }, { s0, 1 }, { s1, 1 }, { s1, 0 } })

        j:Quad(Vector(-w0, y0, z0 - 0.03), Vector(w0, y0, z0 - 0.03), Vector(w1, y1, z1 - 0.03), Vector(-w1, y1, z1 - 0.03), -nA, { { s0, 0 }, { s0, 1 }, { s1, 1 }, { s1, 0 } })

        j:Quad(Vector(-w0, y0, z0), Vector(-w1, y1, z1), Vector(-w1, y1, z1 - 0.03), Vector(-w0, y0, z0 - 0.03), Vector(-1, 0, 0), { { s0, 0.5 }, { s1, 0.5 }, { s1, 0.5 }, { s0, 0.5 } })
        j:Quad(Vector(w0, y0, z0), Vector(w1, y1, z1), Vector(w1, y1, z1 - 0.03), Vector(w0, y0, z0 - 0.03), Vector(1, 0, 0), { { s0, 0.5 }, { s1, 0.5 }, { s1, 0.5 }, { s0, 0.5 } })
    end

    local yL, zL = profil(1)
    local wL = demiLargeur(1)
    local lev = {}
    for s = 0, 12 do lev[#lev + 1] = Vector(-wL + 0.02 + (wL - 0.02) * 2 * s / 12, yL, zL - 0.005) end
    j:Tube(lev, 0.028, 8, true)
    c.machoire = j
end

local function construireCommun()
    local g = {}


    local couleurs = { Vector(0.913, 0.886, 0.824), Vector(0.937, 0.914, 0.863), Vector(0.95, 0.93, 0.886) }
    local rots = { 1.4, -0.8, 0.45 }
    local dec = { { 0.03, -0.055 }, { -0.03, -0.03 }, { 0.012, -0.012 } }
    g.dessous = {}
    for k = 1, 3 do
        local c = O.Constructeur()
        papierGondole(c, FL, FH, 0.004 + k * 0.008, ZF - 0.02, rots[k], dec[k][1], dec[k][2], 0.045 - k * 0.01, k * 1.3)
        g.dessous[k] = { c:Maillages(), couleurs[k] }
    end

    local f = O.Constructeur()
    f:Quad(Vector(-FL / 2, YT, ZF), Vector(FL / 2, YT, ZF), Vector(FL / 2, -YT, ZF), Vector(-FL / 2, -YT, ZF), Vector(0, 0, 1), { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } })
    g.dessus = f:Maillages()
    local c = {}
    construirePince(c, "chrome")
    g.metal = c.metal:Maillages({ 0.9, 36 })
    g.machoire = c.machoire:Maillages({ 1.0, 44 })
    return g
end


local function bande(l, h, r, largeur, z, repet)
    local c = O.Constructeur()
    local cont = O.Contour(l, h, r, 8)
    local n = #cont
    local s, total = { 0 }, 0
    for i = 2, n + 1 do
        local p, q = cont[i - 1], cont[(i - 1) % n + 1]
        total = total + math.sqrt((q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2)
        s[i] = total
    end
    local N = Vector(0, 0, 1)
    for i = 1, n do
        local j = i % n + 1
        local p, q = cont[i], cont[j]
        local ua, ub = s[i] / repet, s[i + 1] / repet
        local A = Vector(p[1] + p[3] * largeur / 2, PY + p[2] + p[4] * largeur / 2, z)
        local Bv = Vector(q[1] + q[3] * largeur / 2, PY + q[2] + q[4] * largeur / 2, z)
        local C = Vector(q[1] - q[3] * largeur / 2, PY + q[2] - q[4] * largeur / 2, z)
        local D = Vector(p[1] - p[3] * largeur / 2, PY + p[2] - p[4] * largeur / 2, z)
        c:Quad(A, Bv, C, D, N, { { ua, 0 }, { ub, 0 }, { ub, 1 }, { ua, 1 } })
    end
    return c:Maillages()
end

local function quadDecor(cx, cy, l, h, z, u0, v0, u1, v1, dos)
    local c = O.Constructeur()
    local n = Vector(0, 0, dos and -1 or 1)
    if dos then
        c:Quad(Vector(cx + l / 2, cy + h / 2, z), Vector(cx - l / 2, cy + h / 2, z), Vector(cx - l / 2, cy - h / 2, z), Vector(cx + l / 2, cy - h / 2, z), n,
            { { u0, v0 }, { u1, v0 }, { u1, v1 }, { u0, v1 } })
    else
        c:Quad(Vector(cx - l / 2, cy + h / 2, z), Vector(cx + l / 2, cy + h / 2, z), Vector(cx + l / 2, cy - h / 2, z), Vector(cx - l / 2, cy - h / 2, z), n,
            { { u0, v0 }, { u1, v0 }, { u1, v1 }, { u0, v1 } })
    end
    return c:Maillages()
end

local function construireVariante(nom)
    local V = VARIANTES[nom]
    local g = {}
    local face, dos, chant = O.Plaque(PL, PH, RC, V.ep, V.rb, 10)

    local m = O.TR(Vector(0, PY, -V.ep / 2))
    for _, cc in ipairs({ face, dos, chant }) do
        for _, s in ipairs(cc.t) do s.pos = m * s.pos end
    end
    g.face = face:Maillages()
    g.dos = dos:Maillages()
    g.chant = chant:Maillages({ 0.35, 20 })

    local d = V.decor
    local hd = d[2] * 32 / 512 * 1.02
    g.decor = quadDecor(0, PY - PH / 2 + d[3], d[2], hd, 0.01, 0, d[1] * 0.2, 1, d[1] * 0.2 + 0.2)
    if V.couture then g.couture = bande(PL - 0.86, PH - 0.86, 0.3, 0.13, 0.008, 0.26) end
    if V.filets then
        g.filets = { bande(PL - 0.7, PH - 0.7, 0.36, 0.06, 0.008, 0.2), bande(PL - 1.04, PH - 1.04, 0.28, 0.06, 0.008, 0.2) }
    end
    local z = -V.ep - 0.01
    if V.etoile then

        g.etoile = quadDecor(0, PY + 1.6, 3.0, 3.0, z, 0, 0.6, 0.125, 1, true)
    else
        g.autocollant = quadDecor(0, PY + 3.64, 3.0, 1.125, z, 0, 0, 1, 1, true)
    end
    return g
end


local mat = {}
local function vecTexte(v) return "[" .. v.x .. " " .. v.y .. " " .. v.z .. "]" end
local function matieres(nom)
    if mat[nom] then return mat[nom] end
    local V = VARIANTES[nom]
    local t = {}
    t.face = O.Materiau("planche_" .. nom, { ["$detailscale"] = V.echelle, ["$detailblendmode"] = 0, ["$detailblendfactor"] = 1 },
        { ["$basetexture"] = V.face, ["$detail"] = V.grain })
    local detDos = { ["$detailscale"] = V.echelleDos, ["$detailblendmode"] = 0, ["$detailblendfactor"] = 1 }
    if V.dosTeinte then detDos["$color2"] = vecTexte(V.dosTeinte) end
    t.dos = O.Materiau("dos_" .. nom, detDos, { ["$basetexture"] = V.face, ["$detail"] = V.grain })
    t.chant = O.Materiau("chant_" .. nom, { ["$color2"] = vecTexte(V.chant[2]) }, { ["$basetexture"] = V.chant[1] })
    mat[nom] = t
    return t
end
local matC
local function matieresCommunes()
    if matC then return matC end
    matC = {}
    matC.chrome = O.Materiau("chrome", {}, { ["$basetexture"] = "chrome" })
    matC.or_poli = O.Materiau("or_poli", {}, { ["$basetexture"] = "or_poli" })

    matC.papier = O.Materiau("papier", { ["$detailscale"] = 9, ["$detailblendmode"] = 0, ["$detailblendfactor"] = 0.22 }, { ["$detail"] = "fibres" })

    matC.imprime = O.Materiau("feuille_imprimee", { ["$detailscale"] = 9, ["$detailblendmode"] = 0, ["$detailblendfactor"] = 0.08, ["$color2"] = "[1.1 1.1 1.1]" },
        { ["$basetexture"] = "feuille", ["$detail"] = "fibres" })
    matC.imprimeVue = O.Materiau("feuille_imprimee_vue", {}, { ["$basetexture"] = "feuille" }, "UnlitGeneric")
    matC.page = O.Materiau("feuille_page", { ["$translucent"] = 1 }, nil, "UnlitGeneric")
    matC.decors = O.Materiau("decors", { ["$translucent"] = 1 }, { ["$basetexture"] = "decors" })
    matC.couture = O.Materiau("couture", { ["$translucent"] = 1 }, { ["$basetexture"] = "couture" })
    matC.filet = O.Materiau("filet", { ["$translucent"] = 1 }, { ["$basetexture"] = "filet" })
    matC.autocollant = O.Materiau("autocollant", { ["$translucent"] = 1 }, { ["$basetexture"] = "autocollant" })
    return matC
end



local pageTex

local function dessinerPage(m, lum)
    local M = matieresCommunes()
    local it = E.feuille and E.feuille.GetTexture and E.feuille:GetTexture("$basetexture")
    if not it then return false end
    if pageTex ~= it then M.page:SetTexture("$basetexture", it) pageTex = it end
    M.page:SetVector("$color", Vector(lum, lum, lum))
    render.SetMaterial(M.page)
    local u1, v1 = E.u1 or 1, E.v1 or 1
    local a, b, c, d = m * Vector(-FL / 2, YT, ZF + 0.004), m * Vector(FL / 2, YT, ZF + 0.004), m * Vector(FL / 2, -YT, ZF + 0.004), m * Vector(-FL / 2, -YT, ZF + 0.004)
    local n = (m * Vector(0, 0, 1) - m:GetTranslation()):GetNormalized()
    mesh.Begin(MATERIAL_QUADS, 1)
        mesh.Position(a) mesh.Normal(n) mesh.TexCoord(0, 0, 0) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
        mesh.Position(b) mesh.Normal(n) mesh.TexCoord(0, u1, 0) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
        mesh.Position(c) mesh.Normal(n) mesh.TexCoord(0, u1, v1) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
        mesh.Position(d) mesh.Normal(n) mesh.TexCoord(0, 0, v1) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
    mesh.End()
    return true
end






function B.DessinerPlanche(m, o)
    o = o or {}
    local nom = o.variante or "isorel"
    commun = commun or construireCommun()
    mg[nom] = mg[nom] or construireVariante(nom)
    local g = mg[nom]
    local V = VARIANTES[nom]
    local T = matieres(nom)
    local M = matieresCommunes()
    local b = 0.45 + 0.55 * math.Clamp(o.niveau or 0.6, 0, 1.2)
    local metal = V.metal == "or_poli" and M.or_poli or M.chrome
    local mPince = Matrix(m)
    mPince:Translate(Vector(0, 0, DZ_PINCE))
    if o.seulementPince then
        cam.PushModelMatrix(mPince, true)
            O.Dessiner(commun.metal, metal, 0.9 * b)
            O.Dessiner(commun.machoire, metal, 1.0 * b)
        cam.PopModelMatrix()
        return
    end
    cam.PushModelMatrix(m, true)
        O.Dessiner(g.face, T.face)
        O.Dessiner(g.dos, T.dos)
        O.Dessiner(g.chant, T.chant, 0.35 * b)
        O.Dessiner(g.decor, M.decors)
        if g.couture then O.Dessiner(g.couture, M.couture) end
        if g.filets then O.Dessiner(g.filets[1], M.filet) O.Dessiner(g.filets[2], M.filet) end
        if g.autocollant then O.Dessiner(g.autocollant, M.autocollant) end
        if g.etoile then O.Dessiner(g.etoile, M.decors) end
        for _, f in ipairs(commun.dessous) do
            M.papier:SetVector("$color2", f[2])
            O.Dessiner(f[1], M.papier)
        end
    cam.PopModelMatrix()
    local fait = o.page and dessinerPage(m, o.lumPage or 1)
    cam.PushModelMatrix(m, true)
        if not fait then
            if o.page then
                local l = o.lumPage or 1
                M.imprimeVue:SetVector("$color", Vector(l, l, l))
                O.Dessiner(commun.dessus, M.imprimeVue)
            else
                O.Dessiner(commun.dessus, M.imprime)
            end
        end
    cam.PopModelMatrix()
    if not o.sansPince then
        cam.PushModelMatrix(mPince, true)
            O.Dessiner(commun.metal, metal, 0.9 * b)
            O.Dessiner(commun.machoire, metal, 1.0 * b)
        cam.PopModelMatrix()
    end

    O.Reflet(g.face, "planche_" .. nom, m, V.reflet * b, Vector(1, 0.35, 0), -0.1)

end







B.Reglages = B.Reglages or {}
local RG = B.Reglages
RG.bas = RG.bas or { o = Vector(8.6, -6.1, 24.5), a = Angle(-21, -8, -34) }
RG.haut = RG.haut or { o = Vector(0, -0.14, 20.65), a = Angle(0, 0, 0) }


RG.priseG = RG.priseG or { o = Vector(-PL / 2 - 1.14, -1.2, -1.95), x = Vector(1, 0.42, -0.16), y = Vector(0, 0, -1), pouce = Vector(-4.5, 3.7, 0.24), roulis = 0 }
RG.priseD = RG.priseD or { o = Vector(PL / 2 + 1.14, -0.6, -1.95), x = Vector(-1, 0.42, -0.16), y = Vector(0, 0, -1), pouce = Vector(4.5, 4.0, 0.24), roulis = 0 }

RG.priseStylo = RG.priseStylo or { o = Vector(7.3, 0.752, 2.844), x = Vector(-0.785, 0.003, -0.619), y = Vector(0.386, 0.784, -0.486),
    pouce = Vector(2.2, 0.05, 0.45), index = Vector(1.9, 0.45, 0), majeur = Vector(1.6, -0.25, -0.38) }

RG.priseTampon = RG.priseTampon or { o = Vector(2.9, 0.3, 2.3), x = Vector(-1, 0.3, 0), y = Vector(0.3, 1, 0) }

RG.stylo = RG.stylo or { axe = Vector(0.54, 0.34, 0.77), repos = { 1.02, 1.05 } }

RG.tampon = RG.tampon or { u = 0.5, v = 0.74, angle = 9, attente = Vector(1.1, 0.6, 3.1), inclinaison = Angle(28, 0, 18) }

local function lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function plusLisse(x) x = math.Clamp(x, 0, 1) return x * x * x * (x * (x * 6 - 15) + 10) end

local function repere(p)
    local X = p.x:GetNormalized()
    local Y = (p.y - X * p.y:Dot(X)):GetNormalized()
    return O.Repere(X, Y, X:Cross(Y), p.o)
end


local function mVue(pos, ang, o, a)
    local F, R, U = ang:Forward(), ang:Right(), ang:Up()
    local c = pos + R * o.x + U * o.y + F * o.z
    local m = Matrix()
    m:SetUnpacked(R.x, U.x, -F.x, c.x, R.y, U.y, -F.y, c.y, R.z, U.z, -F.z, c.z, 0, 0, 0, 1)
    if a then m:Rotate(a) end
    return m
end


local I = { pos = Vector(), ang = Angle(), stylo = nil, clicA = 0, clicAvant = false, dernier = 0, vue = nil, fovCorr = 1 }
B.Interne = I



local IMPACT = 0.18
local function courbeTampon(t)
    if t < 0 or t >= 0.64 then return nil end
    local T = RG.tampon
    local c = { k = 0, h = T.attente.z, incl = 1, recul = 0 }
    if t < 0.10 then

        local k = O.Doux(t / 0.10)
        c.h = T.attente.z + 0.9 * k
        c.incl = 1 + 0.18 * k
    elseif t < IMPACT then

        local k = (t - 0.10) / (IMPACT - 0.10)
        local kk = k * k * k
        c.k = k * k
        c.h = Lerp(kk, T.attente.z + 0.9, 0)
        c.incl = Lerp(k * k, 1.18, 0)
    elseif t < 0.30 then
        c.k, c.h, c.incl = 1, -0.012, 0
    else
        local k = lisse((t - 0.30) / 0.34)
        c.k = 1 - k
        c.h = Lerp(k, 0.02, T.attente.z)
        c.incl = k
    end
    if t >= IMPACT then
        local u = t - IMPACT
        c.recul = 0.42 * math.exp(-u * 9) * math.cos(u * 2 * math.pi * 9.5)
    end
    return c
end



function B.PositionVue(arme, pos, ang)
    I.pos, I.ang = pos, ang
    return pos, ang
end


local vmManip, osAppat
function B.PreVue(arme, vm)
    if vmManip ~= vm or not osAppat then
        vmManip = vm
        osAppat = {}
        for i = 0, vm:GetBoneCount() - 1 do
            if not string.find(vm:GetBoneName(i), "^ValveBiped%.Bip01") then osAppat[#osAppat + 1] = i end
        end
    end

    local premier = osAppat[1]
    if premier and vm:GetManipulateBoneScale(premier):LengthSqr() > 0 then
        for _, i in ipairs(osAppat) do vm:ManipulateBoneScale(i, Vector(0, 0, 0)) end
    end
end


function B.Rangement()
    local vm = vmManip
    if IsValid(vm) and osAppat then
        for _, i in ipairs(osAppat) do vm:ManipulateBoneScale(i, Vector(1, 1, 1)) end
    end
    vmManip, osAppat = nil, nil
    I.stylo = nil
end

local function boardMatrice(leve)
    local s = plusLisse(leve)
    local bas, haut = RG.bas, RG.haut
    local o = LerpVector(s, bas.o, haut.o)

    o = o + Vector(0, 0, -1.6) * math.sin(math.pi * s)
    local a = LerpAngle(s, bas.a, haut.a)


    local ply = LocalPlayer()
    local cible = math.min(ply:GetVelocity():Length2D() / 220, 1)
    local dt = math.min(RealFrameTime and RealFrameTime() or FrameTime(), 0.1)
    I.marche = Lerp(1 - math.exp(-dt * 8), I.marche or 0, cible)
    local v = I.marche * (1 - s)
    local ct = CurTime() * 5.5
    local sn = math.sin(ct)
    o = o + Vector(math.cos(ct) * 0.3, sn * sn * -0.38, 0) * v
    a = a + Angle(0, math.cos(ct) * 0.8 * v, 0)
    local m = mVue(I.pos, I.ang, o, a)

    local recul = I.recul or 0
    if recul ~= 0 then
        m:Translate(Vector(0, 0, -recul))
        m:Rotate(Angle(0, 0, recul * 1.6))
    end
    return m
end


local function pointFeuille(u, v)
    return Vector((u - 0.5) * FL, (0.5 - v) * FH, ZF)
end


local function repereStylo(u, v, appui)
    local X = RG.stylo.axe:GetNormalized()
    local Yv = Vector(0, 0, 1)
    local Y = (Yv - X * Yv:Dot(X)):GetNormalized()
    local p = pointFeuille(u, v) + Vector(0, 0, 0.012 + (appui or 0))
    return O.Repere(X, Y, X:Cross(Y), p)
end


local function repereTampon(h, k, u, v)
    local p = pointFeuille(u, v) + Vector(0, 0, h)
    local m = O.TR(p, Angle(0, RG.tampon.angle, 0))
    local a = RG.tampon.inclinaison or Angle(0, 0, 0)
    m:Rotate(Angle(a.p * k, a.y * k, a.r * k))
    return m
end

local function surligneurSuivi()

    local r = B.Rect


    local u, v = RG.stylo.repos and RG.stylo.repos[1] or 1.02, RG.stylo.repos and RG.stylo.repos[2] or 1.05
    if r and vgui.CursorVisible() then
        local mx, my = gui.MousePos()
        local uu, vv = (mx - r.x) / math.max(r.w, 1), (my - r.y) / math.max(r.h, 1)
        if uu >= -0.02 and uu <= 1.02 and vv >= 0.08 and vv <= 1.02 then
            u = math.Clamp(uu, 0.02, 0.98)
            v = math.Clamp(vv, 0.12, 0.98)
        end
    end
    local dt = math.min(RealFrameTime and RealFrameTime() or FrameTime(), 0.1)
    if not I.stylo then I.stylo = { u, v } end
    local k = 1 - math.exp(-dt * 22)
    I.stylo[1] = Lerp(k, I.stylo[1], u)
    I.stylo[2] = Lerp(k, I.stylo[2], v)

    local bas = input.IsMouseDown(MOUSE_LEFT)
    if bas and not I.clicAvant then I.clicA = RealTime() end
    I.clicAvant = bas
    local tc = RealTime() - (I.clicA or 0)
    local appui, glisse = 0, 0
    if tc < 0.22 then
        appui = -0.03 * math.sin(math.pi * tc / 0.22)
        glisse = 0.035 * math.sin(math.pi * tc / 0.22)
    end
    return I.stylo[1] + glisse, I.stylo[2], appui
end


local scene = {}
local function preparerScene()
    local leve = math.Clamp(E.leve or 0, 0, 1)
    local outil = E.outil or "aucun"
    local maintenant = RealTime()

    local tt = E.tampon and (maintenant - E.tampon) or -1
    local coup = courbeTampon(tt)
    if coup and tt >= IMPACT and (I.impactDe ~= E.tampon) then
        I.impactDe = E.tampon
        B.Impact = maintenant
    end
    I.recul = coup and coup.recul or 0
    local enFrappe = coup ~= nil
    if enFrappe then outil = "tampon" end
    local mB = boardMatrice(leve)
    scene.planche = mB
    scene.leve = leve

    local wG = lisse((leve - 0.3) / 0.45)
    local priseG = mB * repere(RG.priseG)
    scene.mainG = wG > 0 and { cible = priseG, poids = wG, doigts = "planche", pouce = RG.priseG.pouce and mB * RG.priseG.pouce, roulis = RG.priseG.roulis } or nil

    local priseD = mB * repere(RG.priseD)
    local sOutil = outil ~= "aucun" and lisse((leve - 0.55) / 0.4) or 0
    scene.outil = nil
    local pouceD = RG.priseD.pouce and mB * RG.priseD.pouce
    if sOutil <= 0 then
        scene.mainD = { cible = priseD, poids = 1, doigts = "planche", pouce = pouceD, roulis = RG.priseD.roulis }
    else
        local mOutil, prise, doigts
        if outil == "surligneur" then
            local u, v, appui = surligneurSuivi()
            mOutil = mB * repereStylo(u, v, appui)
            prise = RG.priseStylo
            doigts = "stylo"
        else
            local T = RG.tampon
            local att = T.attente
            local ua, va = T.u + att.x / FL, T.v - att.y / FH
            if not enFrappe then

                local r = math.sin(maintenant * 1.7) * 0.05
                mOutil = mB * repereTampon(att.z + r, 1, ua, va)
            else
                mOutil = mB * repereTampon(coup.h, coup.incl, Lerp(coup.k, ua, T.u), Lerp(coup.k, va, T.v))
            end
            prise = RG.priseTampon
            doigts = "poing"
        end
        local cibleOutil = mOutil * repere(prise)
        if sOutil < 0.5 then

            local k = sOutil * 2
            local plonge = mVue(I.pos, I.ang, Vector(8, -14, 15))
            local c = Matrix(priseD)
            c:SetTranslation(LerpVector(lisse(k), priseD:GetTranslation(), plonge:GetTranslation()))
            scene.mainD = { cible = c, poids = 1, doigts = k < 0.3 and "planche" or "repos", pouce = k < 0.3 and pouceD and (pouceD + (c:GetTranslation() - priseD:GetTranslation())) or nil, roulis = RG.priseD.roulis }
        else
            local k = (sOutil - 0.5) * 2
            local plonge = mVue(I.pos, I.ang, Vector(8, -14, 15))
            local c = Matrix(cibleOutil)
            c:SetTranslation(LerpVector(lisse(k), plonge:GetTranslation(), cibleOutil:GetTranslation()))
            local delta = c:GetTranslation() - cibleOutil:GetTranslation()
            scene.mainD = { cible = c, poids = 1, doigts = doigts, pouce = prise.pouce and (mOutil * prise.pouce + delta), roulis = prise.roulis,
                index = prise.index and (mOutil * prise.index + delta), majeur = prise.majeur and (mOutil * prise.majeur + delta) }
            local mo = Matrix(mOutil)
            mo:SetTranslation(mOutil:GetTranslation() + delta)
            scene.outil = { genre = outil, m = mo }
        end
    end
    return scene
end

local function poserMains()
    local Ma = KvnUrssaf.Mains
    if not Ma or not Ma.Preparer() then return false end
    Ma.Vue(I.pos, I.ang)
    local P = Ma.Poses
    local g, d = scene.mainG, scene.mainD
    local cG, cD
    if g then
        if g.poids < 1 then

            local mB = scene.planche
            local X, Y, Z = mB:GetForward(), -mB:GetRight(), mB:GetUp()
            local k = O.Doux(g.poids)
            local p = g.cible:GetTranslation() - X * (6 * (1 - k)) - Y * (14 * (1 - k)) - Z * (2.5 * math.sin(math.pi * k) + 2 * (1 - k))
            cG = Matrix(g.cible)
            cG:SetTranslation(p)
        else
            cG = g.cible
        end
    end
    if d then cD = d.cible end
    local xG = g and g.pouce and { pouceVers = g.pouce + (cG:GetTranslation() - g.cible:GetTranslation()), pouceRoulis = g.roulis } or nil
    local xD = d and (d.pouce or d.index) and { pouceVers = d.pouce, pouceRoulis = d.roulis, indexVers = d.index, majeurVers = d.majeur } or nil
    Ma.PoserTout(cG, g and P[g.doigts], cD, d and P[d.doigts], xG, xD)
    return true
end

local function dessinerOutil(niveau)
    local o = scene.outil
    if not o then return end
    local Ou = KvnUrssaf.Outils
    if not Ou then return end
    if o.genre == "surligneur" then
        Ou.Surligneur(o.m, niveau)
    else
        local encre
        if E.encre then encre = Vector(E.encre.r / 255, E.encre.g / 255, E.encre.b / 255)
        elseif (E.grade or 1) >= 4 then encre = Vector(0.78, 0.25, 0.18) end
        Ou.Tampon(o.m, niveau, encre)
    end
end


local function mesurerRect(m)
    local coins = { m * Vector(-FL / 2, YT, ZF), m * Vector(FL / 2, YT, ZF), m * Vector(FL / 2, -YT, ZF), m * Vector(-FL / 2, -YT, ZF) }
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    local ec = {}
    for i, p in ipairs(coins) do
        local s = p:ToScreen()
        ec[i] = { x = s.x, y = s.y }
        x0, y0 = math.min(x0, s.x), math.min(y0, s.y)
        x1, y1 = math.max(x1, s.x), math.max(y1, s.y)
    end

    B.Rect = { x0, y0, x1 - x0, y1 - y0, x = x0, y = y0, w = x1 - x0, h = y1 - y0 }
    B.Coins = ec

    local pi = (m * pointFeuille(RG.tampon.u, RG.tampon.v)):ToScreen()
    B.ImpactEcran = { x = pi.x, y = pi.y }
    B.ImpactUV = { u = RG.tampon.u, v = RG.tampon.v, angle = -RG.tampon.angle }
    I.coinsMonde = coins
end

function B.PostVue(arme, vm)
    preparerScene()
    local m = scene.planche
    local niveau = O.Mesurer(I.pos, 1, 0.07)
    local lampes = O.LampeModele(I.ang, 0.32)
    local grade = E.grade or 1
    local variante = B.Variante(grade)

    local lumPage = math.Clamp(0.55 + niveau * 0.9, 0.75, 1)
    B.Lumiere = lumPage
    O.Appliquer(lampes)
    B.DessinerPlanche(m, { variante = variante, page = true, niveau = niveau, lumPage = lumPage })
    dessinerOutil(niveau)
    O.Appliquer(lampes)
    if poserMains() then KvnUrssaf.Mains.Dessiner() end
    O.FinEclairage()
    mesurerRect(m)

    local vs = render.GetViewSetup and render.GetViewSetup()
    I.vue = vs and { origine = vs.origin, angles = vs.angles, fov = vs.fovviewmodel or vs.fov, zn = vs.znearviewmodel or 1, zf = vs.zfarviewmodel or 1000 } or nil
    I.variante, I.niveau, I.lampes = variante, niveau, lampes
    I.dernier = FrameNumber()
    I.normale = (m * Vector(0, 0, 1) - m:GetTranslation()):GetNormalized()
    I.plan = I.normale:Dot(m * Vector(0, 0, ZF)) + 0.004
    if not I.crochet then
        I.crochet = true
        hook.Add("PostRenderVGUI", "KvnUrssaf_BlocDessus", B.Dessus)
    end
end




local function voile()
    if E.voile ~= nil then return math.Clamp(tonumber(E.voile) or 0, 0, 1) end
    local F = KvnUrssaf.Feuille
    local fe = F and F.Etat and F.Etat()
    if not fe or not fe.enMain then return 0 end
    return math.Clamp((fe.releveEnCours and 110 or 70) * (fe.t or 0) / 255, 0, 1)
end





function B.Dessus()
    if (FrameNumber() - (I.dernier or 0)) > 2 then

        I.crochet = nil
        hook.Remove("PostRenderVGUI", "KvnUrssaf_BlocDessus")
        return
    end
    local visible = E.panneau
    if visible == nil then visible = (E.leve or 0) >= 0.999 end
    if not visible or not I.vue or not B.Rect then return end
    local r = B.Rect
    local v = I.vue
    cam.Start3D(v.origine, v.angles, v.fov * (I.fovCorr or 1), 0, 0, ScrW(), ScrH(), v.zn, v.zf)

        if I.coinsMonde then
            local a, c = I.coinsMonde[1]:ToScreen(), I.coinsMonde[3]:ToScreen()
            local w = math.abs(c.x - a.x)
            if w > 10 and r.w > 10 then
                local t = math.tan(math.rad(v.fov * (I.fovCorr or 1)) / 2) * (w / r.w)
                local corr = math.deg(math.atan(t)) * 2 / v.fov

                I.fovCorr = math.Clamp(corr, 0.5, 2)
            end
        end
        render.ClearDepth()
        render.SetScissorRect(math.floor(r.x), math.floor(r.y), math.ceil(r.x + r.w), math.ceil(r.y + r.h), true)
        local avant = render.EnableClipping(true)
        render.PushCustomClipPlane(I.normale, I.plan)
            local k = 1 - voile()
            local niv = O.Mesurer(I.pos, k, 0.07 * k)
            local lampes = O.LampeModele(I.ang, 0.32 * k)
            O.Appliquer(lampes)
            B.DessinerPlanche(scene.planche, { variante = I.variante, seulementPince = true, niveau = niv })
            dessinerOutil(niv)
            O.Appliquer(lampes)

            if KvnUrssaf.Mains then KvnUrssaf.Mains.Dessiner(E.mainDroiteDessus == false and scene.outil and "g" or nil) end
            O.FinEclairage()
        render.PopCustomClipPlane()
        render.EnableClipping(avant)
        render.SetScissorRect(0, 0, 0, 0, false)
    cam.End3D()
end








function B.Regler(r)
    r = r or {}
    for _, k in ipairs({ "bas", "haut", "priseG", "priseD", "priseStylo", "priseTampon", "stylo", "tampon", "monde", "mondeLeve", "outilMonde" }) do
        if r[k] then
            RG[k] = RG[k] or {}
            for kk, vv in pairs(r[k]) do RG[k][kk] = vv end
        end
    end
    local Ma = KvnUrssaf.Mains
    if Ma then
        for _, k in ipairs({ "torse", "poleG", "poleD" }) do if r[k] then Ma.Reglages[k] = r[k] end end
        if r.doigts then for nom, p in pairs(r.doigts) do Ma.Poses[nom] = Ma.Poses[nom] or {} for kk, vv in pairs(p) do Ma.Poses[nom][kk] = vv end end end
    end
end


function B.Reconstruire()
    mg, commun = {}, nil
    if KvnUrssaf.Outils then KvnUrssaf.Outils.Reconstruire() end
end

