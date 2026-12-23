-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_objets_outils.lua









local O = KvnUrssaf.Objets
local Ou = KvnUrssaf.Outils or {}
KvnUrssaf.Outils = Ou


local S = {
    long = 5.2,
    rCorps = 0.36,
    rCapuchon = 0.385,
}
Ou.S = S
local T = {
    l = 5.3, p = 1.3,
    hSemelle = 0.12, hMousse = 0.05, hSocle = 0.5,
    lSocle = 5.42, pSocle = 1.44,
}
T.zSocle = T.hSemelle + T.hMousse
T.zDessus = T.zSocle + T.hSocle
T.haut = T.zDessus + 2.22
Ou.T = T


local mg
local function rotZversX()

    local m = Matrix()
    m:SetUnpacked(0, 0, 1, 0, 0, 1, 0, 0, -1, 0, 0, 0, 0, 0, 0, 1)
    return m
end

local function construire()
    local g = {}

    local L = S.long
    local c = O.Constructeur()
    c:Pousser(rotZversX())

    local function z(px) return px / 256 * L end
    local rc, rk = S.rCorps, S.rCapuchon
    local profil = {
        { 0.2, z(20) },
        { 0.25, z(30) }, { 0.29, z(47) },
        { 0.30, z(50) }, { rc * 0.96, z(53) }, { rc, z(56) },
        { rc, z(150) }, { rc, z(216) },
        { rc, z(219), coupe = true }, { rk * 0.97, z(219) },
        { rk, z(223) }, { rk, z(250) }, { rk * 0.9, z(254) }, { rk * 0.55, z(256) }, { 0, z(256) + 0.01 },
    }

    local cc = O.Constructeur()
    cc:Tour(profil, 28)
    for _, s in ipairs(cc.t) do
        local u, v = s.u, s.v
        s.u = s.pos.z / L
        s.v = u
    end
    for _, s in ipairs(cc.t) do
        local p, n = c:_placer(s.pos, s.normal)
        c.t[#c.t + 1] = { pos = p, normal = n, u = s.u, v = s.v, color = color_white }
    end
    c:Retirer()
    g.stylo = c:Maillages({ 0.9, 30 })

    local p = O.Constructeur()
    local w, e = 0.15, 0.085
    local x0, x1 = z(4), z(21)
    local A = { Vector(x1, -0.19, -0.13), Vector(x1, 0.19, -0.13), Vector(x1, 0.19, 0.13), Vector(x1, -0.19, 0.13) }
    local B = { Vector(x0 + 0.14, -w, -e), Vector(x0 + 0.14, w, -e), Vector(x0, w, e), Vector(x0, -w, e) }
    local function q(a, b, cc2, d, n) p:Quad(a, b, cc2, d, n, { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }) end
    q(A[1], A[2], B[2], B[1], Vector(0, 0, -1))
    q(A[4], A[3], B[3], B[4], Vector(0, 0, 1))
    q(A[1], A[4], B[4], B[1], Vector(0, -1, 0))
    q(A[2], A[3], B[3], B[2], Vector(0, 1, 0))
    q(B[1], B[2], B[3], B[4], Vector(-1, 0, 0.9):GetNormalized())
    g.pointe = p:Maillages({ 0.5, 18 })

    local a = O.Constructeur()
    a:Boite(Vector(z(222), -0.07, rk - 0.02), Vector(z(254), 0.07, rk + 0.07), 0.025, 1)
    a:Boite(Vector(z(222), -0.075, rk - 0.02), Vector(z(226), 0.075, rk + 0.03), 0.02, 1)
    g.agrafe = a:Maillages({ 0.7, 26 })


    local s = O.Constructeur()
    s:Boite(Vector(-T.l / 2, -T.p / 2, 0), Vector(T.l / 2, T.p / 2, T.hSemelle), 0.02, 1, { ["z-"] = true })
    g.semelleFlancs = s:Maillages()
    local f = O.Constructeur()
    f:Quad(Vector(-T.l / 2 + 0.02, -T.p / 2 + 0.02, 0), Vector(T.l / 2 - 0.02, -T.p / 2 + 0.02, 0), Vector(T.l / 2 - 0.02, T.p / 2 - 0.02, 0),
        Vector(-T.l / 2 + 0.02, T.p / 2 - 0.02, 0), Vector(0, 0, -1), { { 0, 1 }, { 1, 1 }, { 1, 0 }, { 0, 0 } })
    g.semelle = f:Maillages()
    local mo = O.Constructeur()
    mo:Boite(Vector(-T.l / 2 + 0.03, -T.p / 2 + 0.03, T.hSemelle), Vector(T.l / 2 - 0.03, T.p / 2 - 0.03, T.zSocle), 0.01, 1)
    g.mousse = mo:Maillages()
    local so = O.Constructeur()
    so:Boite(Vector(-T.lSocle / 2, -T.pSocle / 2, T.zSocle), Vector(T.lSocle / 2, T.pSocle / 2, T.zDessus), 0.07, 2.2)
    g.socle = so:Maillages({ 0.55, 24 })
    local et = O.Constructeur()
    local el, ep = 3.5, 0.92
    et:Quad(Vector(-el / 2, -ep / 2, T.zDessus + 0.004), Vector(el / 2, -ep / 2, T.zDessus + 0.004), Vector(el / 2, ep / 2, T.zDessus + 0.004),
        Vector(-el / 2, ep / 2, T.zDessus + 0.004), Vector(0, 0, 1), { { 0, 1 }, { 1, 1 }, { 1, 0 }, { 0, 0 } })
    g.etiquette = et:Maillages()

    local mh = O.Constructeur()
    local zd = T.zDessus
    mh:Tour({
        { 0.52, zd }, { 0.52, zd + 0.08 }, { 0.46, zd + 0.14 }, { 0.37, zd + 0.22 },
        { 0.31, zd + 0.5 }, { 0.29, zd + 0.8 }, { 0.33, zd + 1.05 }, { 0.48, zd + 1.25 }, { 0.64, zd + 1.45 },
        { 0.74, zd + 1.68 }, { 0.72, zd + 1.9 }, { 0.6, zd + 2.07 }, { 0.38, zd + 2.18 }, { 0, zd + 2.22 },
    }, 32)
    for _, v in ipairs(mh.t) do
        local u2 = v.u
        v.u = u2 * 2
        v.v = (v.pos.z - zd) / 2.22 * 1.6
    end
    g.manche = mh:Maillages({ 1.0, 34 })
    return g
end


local mat
local function materiaux()
    if mat then return end
    mat = {}
    mat.stylo = O.Materiau("surligneur", {}, { ["$basetexture"] = "surligneur" })
    mat.fluo = O.Materiau("surligneur_fluo", { ["$additive"] = 1, ["$color"] = "[.16 .15 .05]" }, { ["$basetexture"] = "surligneur" }, "UnlitGeneric")

    mat.pointe = O.Materiau("surligneur_pointe", { ["$color2"] = "[1.82 1.54 0]" }, { ["$basetexture"] = "fibres" })
    mat.pointeFluo = O.Materiau("surligneur_pointe_fluo", { ["$additive"] = 1, ["$color"] = "[.36 .3 0]" }, { ["$basetexture"] = "fibres" }, "UnlitGeneric")
    mat.noir = O.Materiau("plastique_noir", { ["$color2"] = "[.1 .1 .1]" })
    mat.caoutchouc = O.Materiau("caoutchouc", { ["$color2"] = "[.22 .2 .19]" })
    mat.semelle = O.Materiau("semelle", {}, { ["$basetexture"] = "caoutchouc" })
    mat.mousse = O.Materiau("mousse", { ["$color2"] = "[.55 .55 .52]" })
    mat.bois = O.Materiau("bois", { ["$color2"] = "[1 1 1]" }, { ["$basetexture"] = "bois" })
    mat.etiquette = O.Materiau("tampon_etiquette", {}, { ["$basetexture"] = "tampon_etiquette" })
end






function Ou.Surligneur(m, niveau)
    materiaux()
    mg = mg or construire()
    local b = 0.5 + 0.5 * math.Clamp(niveau or 0.6, 0, 1.2)
    cam.PushModelMatrix(m, true)
        O.Dessiner(mg.stylo, mat.stylo, 0.55 * b)
        render.SetMaterial(mat.fluo)
        mg.stylo[1]:Draw()
        O.Dessiner(mg.pointe, mat.pointe, 0.25 * b)
        render.SetMaterial(mat.pointeFluo)
        mg.pointe[1]:Draw()
        O.Dessiner(mg.agrafe, mat.noir, 0.6 * b)
    cam.PopModelMatrix()
    O.Reflet(mg.stylo, "stylo", m, 0.35 * b, Vector(0, 1, 0), 0.1)
end




local encreDefaut = Vector(0.36, 0.2, 0.52)
function Ou.Tampon(m, niveau, encre)
    materiaux()
    mg = mg or construire()
    local b = 0.5 + 0.5 * math.Clamp(niveau or 0.6, 0, 1.2)
    mat.semelle:SetVector("$color2", encre or encreDefaut)
    cam.PushModelMatrix(m, true)
        O.Dessiner(mg.semelle, mat.semelle)
        O.Dessiner(mg.semelleFlancs, mat.caoutchouc)
        O.Dessiner(mg.mousse, mat.mousse)
        O.Dessiner(mg.socle, mat.bois, 0.45 * b)
        O.Dessiner(mg.etiquette, mat.etiquette)
        O.Dessiner(mg.manche, mat.bois, 0.8 * b)
    cam.PopModelMatrix()
end

function Ou.Reconstruire() mg = nil end

