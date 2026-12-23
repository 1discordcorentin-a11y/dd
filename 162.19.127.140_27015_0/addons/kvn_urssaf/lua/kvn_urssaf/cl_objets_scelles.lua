-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_objets_scelles.lua






















local O = KvnUrssaf.Objets
local S = KvnUrssaf.Scelles or {}
KvnUrssaf.Scelles = S
S.Faces = S.Faces or {}

local DIST = 1500 * 1500
local DIST_TEXTE = 350 * 350
local suivies = {}
local nb = 0


local mat
local function materiaux()
    if mat then return end
    mat = {}
    mat.ruban = O.Materiau("ruban", {}, { ["$basetexture"] = "ruban" })
    mat.affichette = O.Materiau("affichette", { ["$detailscale"] = 6, ["$detailblendmode"] = 0, ["$detailblendfactor"] = 0.2, ["$color2"] = "[1.08 1.08 1.08]" },
        { ["$basetexture"] = "affichette", ["$detail"] = "fibres" })
    mat.cire = O.Materiau("cire", {}, { ["$basetexture"] = "cire" })
    mat.dos = O.Materiau("affichette_dos", { ["$color2"] = "[.86 .84 .8]" }, { ["$basetexture"] = "fibres" })
end

surface.CreateFont("KvnUrssaf.Aff.Valeur", { font = "Kaven Texte Fort", size = 34, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnUrssaf.Aff.Chiffre", { font = "Kaven Texte Fort", size = 36, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnUrssaf.Aff.Signature", { font = "Segoe Print", size = 46, weight = 700, antialias = true, extended = true })
surface.CreateFont("KvnUrssaf.Aff.Cachet", { font = "Kaven Texte Gras", size = 20, weight = 400, antialias = true, extended = true })


local AXES = { ["x+"] = Vector(1, 0, 0), ["x-"] = Vector(-1, 0, 0), ["y+"] = Vector(0, 1, 0), ["y-"] = Vector(0, -1, 0) }

local function choisirFace(ent, mn, mx)
    local f = S.Faces[ent:GetClass()]
    if f and AXES[f] then return f end
    local dx, dy = mx.x - mn.x, mx.y - mn.y
    if dy > dx * 1.15 then return "x+" end
    if dx > dy * 1.15 then return "y+" end
    return "x+"
end


local ARETES = {
    { 1, 2 }, { 2, 4 }, { 4, 3 }, { 3, 1 }, { 5, 6 }, { 6, 8 }, { 8, 7 }, { 7, 5 }, { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
}
local function sommetsBoite(mn, mx)
    return {
        Vector(mn.x, mn.y, mn.z), Vector(mx.x, mn.y, mn.z), Vector(mn.x, mx.y, mn.z), Vector(mx.x, mx.y, mn.z),
        Vector(mn.x, mn.y, mx.z), Vector(mx.x, mn.y, mx.z), Vector(mn.x, mx.y, mx.z), Vector(mx.x, mx.y, mx.z),
    }
end
local function polygonePlan(mn, mx, c, n)
    local S8 = sommetsBoite(mn, mx)
    local pts = {}
    for _, a in ipairs(ARETES) do
        local p, q = S8[a[1]], S8[a[2]]
        local dp, dq = (p - c):Dot(n), (q - c):Dot(n)
        if (dp <= 0 and dq > 0) or (dp > 0 and dq <= 0) then
            local t = dp / (dp - dq)
            pts[#pts + 1] = p + (q - p) * t
        end
    end

    local ref = (pts[1] - c):GetNormalized()
    local ref2 = n:Cross(ref)
    table.sort(pts, function(a, b)
        local da, db = a - c, b - c
        return math.atan2(da:Dot(ref2), da:Dot(ref)) < math.atan2(db:Dot(ref2), db:Dot(ref))
    end)
    return pts
end


local function faceCommune(a, b, mn, mx)
    local e = 0.01
    if math.abs(a.x - mx.x) < e and math.abs(b.x - mx.x) < e then return Vector(1, 0, 0) end
    if math.abs(a.x - mn.x) < e and math.abs(b.x - mn.x) < e then return Vector(-1, 0, 0) end
    if math.abs(a.y - mx.y) < e and math.abs(b.y - mx.y) < e then return Vector(0, 1, 0) end
    if math.abs(a.y - mn.y) < e and math.abs(b.y - mn.y) < e then return Vector(0, -1, 0) end
    if math.abs(a.z - mx.z) < e and math.abs(b.z - mx.z) < e then return Vector(0, 0, 1) end
    return Vector(0, 0, -1)
end





local function bande(cons, mn, mx, c, n, largeur, ecart, graine)
    local pts = polygonePlan(mn, mx, c, n)
    local k = #pts
    if k < 3 then return end
    local faces = {}
    for i = 1, k do faces[i] = faceCommune(pts[i], pts[i % k + 1], mn, mx) end

    local chemin = {}
    local d = math.min(largeur * 0.45, 1.4)
    local function ajouter(p, f, pli)
        local w = (n - f * n:Dot(f))
        if w:LengthSqr() < 1e-6 then w = n end
        chemin[#chemin + 1] = { p = p, f = f, w = w:GetNormalized(), pli = pli }
    end
    for i = 1, k do
        local a, b = pts[i], pts[i % k + 1]
        local f = faces[i]
        local l = (b - a):Length()
        local dir = (b - a) / math.max(l, 1e-6)
        local da = math.min(d, l * 0.3)
        ajouter(a + dir * da + f * ecart, f)

        if l > 12 then
            local ond = math.sin(graine + i * 1.7) * 0.05
            ajouter(a + dir * (l * 0.5) + f * (ecart + ond), f)
        end
        ajouter(b - dir * da + f * ecart, f)

        local fs = faces[i % k + 1]
        local bis = (f + fs):GetNormalized()
        local lev = 0.18 + 0.1 * math.abs(math.sin(graine * 3.1 + i))
        ajouter(b + bis * (ecart + lev), bis, true)
    end

    local total = 0
    local u = { 0 }
    for i = 2, #chemin + 1 do
        local a, b = chemin[i - 1].p, chemin[(i - 1) % #chemin + 1].p
        total = total + (b - a):Length()
        u[i] = total
    end
    local rep = largeur * 8
    for i = 1, #chemin do
        local j = i % #chemin + 1
        local A, Bp = chemin[i], chemin[j]
        local ua, ub = u[i] / rep, u[i + 1] / rep
        local wa, wb = A.w * (largeur / 2), Bp.w * (largeur / 2)

        if A.pli then wa = wa * 0.92 end
        if Bp.pli then wb = wb * 0.92 end
        cons:Quad(A.p - wa, Bp.p - wb, Bp.p + wb, A.p + wa, A.f, { { ua, 1 }, { ub, 1 }, { ub, 0 }, { ua, 0 } }, Bp.f, Bp.f, A.f)
    end
end


local function cachet(cons, centre, f, r, graine)
    local up = math.abs(f.z) > 0.9 and Vector(1, 0, 0) or Vector(0, 0, 1)
    local droite = up:Cross(f):GetNormalized()
    local haut = f:Cross(droite):GetNormalized()
    local seg = 20
    local c = centre + f * (r * 0.22)
    for i = 0, seg - 1 do
        local a0, a1 = i / seg * math.pi * 2, (i + 1) / seg * math.pi * 2
        local function bord(a)
            local k = 1 + 0.07 * math.sin(a * 3 + graine) + 0.05 * math.sin(a * 7 + graine * 2)
            return centre + (droite * math.cos(a) + haut * math.sin(a)) * r * k + f * 0.02, a
        end
        local p0 = bord(a0)
        local p1 = bord(a1)
        local n0 = (f * 0.8 + (droite * math.cos(a0) + haut * math.sin(a0)) * 0.6):GetNormalized()
        local n1 = (f * 0.8 + (droite * math.cos(a1) + haut * math.sin(a1)) * 0.6):GetNormalized()
        cons:Tri(c, p0, p1, f, n0, n1, 0.5, 0.5, 0.5 + math.cos(a0) * 0.5, 0.5 - math.sin(a0) * 0.5, 0.5 + math.cos(a1) * 0.5, 0.5 - math.sin(a1) * 0.5)
    end
end


local function construire(ent)
    local mn, mx = ent:OBBMins(), ent:OBBMaxs()
    local c = (mn + mx) / 2
    local cle = string.format("%.1f %.1f %.1f %.1f %.1f %.1f", mn.x, mn.y, mn.z, mx.x, mx.y, mx.z)
    local face = choisirFace(ent, mn, mx)
    local f = AXES[face]
    local droite = Vector(0, 0, 1):Cross(f)
    local lFace = math.abs((mx - mn):Dot(droite))
    local hFace = mx.z - mn.z
    local centreFace = c + f * math.abs((mx - mn):Dot(f)) / 2
    local largeur = math.Clamp(math.min(lFace, hFace) * 0.1, 2.0, 3.4)
    local d = { cle = cle, face = face, f = f, droite = droite, centreFace = centreFace, lFace = lFace, hFace = hFace }

    local a = math.atan2(hFace, lFace) * 0.62
    local g = (#ent:GetClass() + ent:EntIndex()) % 7
    local r1, r2 = O.Constructeur(), O.Constructeur()
    local dir1 = droite * math.cos(a) + Vector(0, 0, 1) * math.sin(a)
    local dir2 = droite * math.cos(a) - Vector(0, 0, 1) * math.sin(a)
    bande(r1, mn, mx, c, f:Cross(dir1):GetNormalized(), largeur, 0.16, g)
    bande(r2, mn, mx, c, f:Cross(dir2):GetNormalized(), largeur, 0.24, g + 2.3)
    d.ruban = { r1:Maillages({ 0.35, 18 }), r2:Maillages({ 0.35, 18 }) }


    local hA = math.Clamp(hFace * 0.42, 6, 13)
    local lA = math.min(hA * 384 / 533, lFace * 0.6)
    hA = lA * 533 / 384
    local cx = 0

    local zHaut = math.min(mx.z - 0.6 - hA / 2, mn.z + 58)
    local cy = zHaut - c.z
    local rot = math.rad(-1.2)
    local ux = droite * math.cos(rot) + Vector(0, 0, 1) * math.sin(rot)
    local uy = Vector(0, 0, 1) * math.cos(rot) - droite * math.sin(rot)
    local o = centreFace + droite * cx + Vector(0, 0, cy) + f * 0.09
    local p1 = o - ux * (lA / 2) + uy * (hA / 2)
    local p2 = o + ux * (lA / 2) + uy * (hA / 2)
    local p3 = o + ux * (lA / 2) - uy * (hA / 2)
    local p4 = o - ux * (lA / 2) - uy * (hA / 2)
    local af = O.Constructeur()
    af:Quad(p1, p2, p3, p4, f, { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } })
    d.affichette = af:Maillages()
    d.coinAff, d.axeX, d.axeY, d.lA, d.hA = p1, ux, -uy, lA, hA

    local cc = O.Constructeur()
    cachet(cc, centreFace + f * 0.3, f, math.Clamp(largeur * 0.62, 1.2, 1.9), g)
    d.cire = cc:Maillages({ 0.8, 30 })
    return d
end

local function liberer(d)
    if not d then return end
    local liste = { d.ruban and d.ruban[1], d.ruban and d.ruban[2], d.affichette, d.cire }
    for i = 1, 4 do
        local g = liste[i]
        if g then
            if g[1] and g[1].Destroy then g[1]:Destroy() end
            if g[2] and g[2].Destroy then g[2]:Destroy() end
        end
    end
end


local blanc = Color(20, 35, 42)
local rougeEncre = Color(200, 65, 47, 225)
local bleuSignature = Color(31, 42, 68)

local function duree(s)
    s = math.max(0, math.floor(s))
    return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

local function texteAffichette(ent, d, m)
    local fin = ent:GetNW2Float("kvn_scelle_fin", 0)
    local reste = fin - CurTime()

    local coin = m * d.coinAff
    local ax = (m * (d.coinAff + d.axeX) - coin):GetNormalized()
    local ay = (m * (d.coinAff + d.axeY) - coin):GetNormalized()
    local nrm = ax:Cross(ay)

    if (EyePos() - coin):Dot(-nrm) <= 0 then return end
    coin = coin - nrm * 0.03
    local ang = O.Repere(ax, -ay, -nrm, coin):GetAngles()
    local ech = d.lA / 768
    cam.Start3D2D(coin, ang, ech)

        local xd = 718
        local nom = ent:GetNW2String("kvn_scelle_nom", "")
        if nom == "" then nom = "Propriétaire inconnu" end
        draw.SimpleText(nom, "KvnUrssaf.Aff.Valeur", xd, 421, blanc, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local du = ent:GetNW2Int("kvn_scelle_reste", 0)
        draw.SimpleText(du > 0 and O.Euros(du) or "voir l'appli URSSAF", du > 0 and "KvnUrssaf.Aff.Chiffre" or "KvnUrssaf.Aff.Valeur", xd, 496, blanc, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        draw.SimpleText(reste > 0 and ("dans " .. duree(reste)) or "maintenant", "KvnUrssaf.Aff.Chiffre", xd, 571, blanc, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        local agent = ent:GetNW2String("kvn_scelle_agent", "")
        if agent ~= "" then draw.SimpleText(agent, "KvnUrssaf.Aff.Signature", 60, 948, bleuSignature, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM) end
    cam.End3D2D()

    local debut = fin - ((KvnUrssaf.Config and KvnUrssaf.Config.DureeScelles) or 600)
    local quand = os.time() - math.max(0, CurTime() - debut)
    local cx, cy = 616, 930
    local centre = coin + ax * (cx * ech) + ay * (cy * ech)
    local a2 = Angle(ang.p, ang.y, ang.r)
    a2:RotateAroundAxis(-nrm, 14)
    cam.Start3D2D(centre, a2, ech)
        draw.SimpleText(os.date("%d.%m · %H:%M", quand), "KvnUrssaf.Aff.Cachet", 0, 56, rougeEncre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end


local function dessinerEntite(ent, d)
    local m = ent:GetWorldTransformMatrix()
    local centre = m * ((ent:OBBMins() + ent:OBBMaxs()) / 2)
    local niveau = O.Mesurer(centre, 1, 0.04)
    local b = 0.45 + 0.55 * math.Clamp(niveau, 0, 1.2)
    O.Appliquer()
    cam.PushModelMatrix(m, true)
        O.Dessiner(d.affichette, mat.affichette)
        O.Dessiner(d.ruban[1], mat.ruban, 0.3 * b)
        O.Dessiner(d.ruban[2], mat.ruban, 0.3 * b)
        O.Dessiner(d.cire, mat.cire, 0.7 * b)
    cam.PopModelMatrix()
    O.FinEclairage()
    if EyePos():DistToSqr(centre) < DIST_TEXTE then texteAffichette(ent, d, m) end
end

function S.Dessiner(profondeur, ciel)
    if ciel or profondeur then return end
    if nb == 0 then return end
    materiaux()
    local maintenant = CurTime()
    local oeil = EyePos()
    for ent, d in pairs(suivies) do
        if IsValid(ent) and not ent:IsDormant() and ent:GetNW2Float("kvn_scelle_fin", 0) > maintenant then
            if oeil:DistToSqr(ent:GetPos()) < DIST then
                local mn, mx = ent:OBBMins(), ent:OBBMaxs()
                local cle = string.format("%.1f %.1f %.1f %.1f %.1f %.1f", mn.x, mn.y, mn.z, mx.x, mx.y, mx.z)
                if d == true or d.cle ~= cle then
                    if d ~= true then liberer(d) end
                    d = construire(ent)
                    suivies[ent] = d
                end
                dessinerEntite(ent, d)
            end
        end
    end
end


local function majCrochet()
    if nb > 0 then
        hook.Add("PostDrawTranslucentRenderables", "KvnUrssaf_Scelles", S.Dessiner)
    else
        hook.Remove("PostDrawTranslucentRenderables", "KvnUrssaf_Scelles")
    end
end

local function suivre(ent)
    if not IsValid(ent) or suivies[ent] then return end
    suivies[ent] = true
    nb = nb + 1
    majCrochet()
end

local function oublier(ent)
    if suivies[ent] == nil then return end
    local d = suivies[ent]
    if d ~= true then liberer(d) end
    suivies[ent] = nil
    nb = nb - 1
    majCrochet()
end

hook.Add("EntityNetworkedVarChanged", "KvnUrssaf_Scelles", function(ent, nom, ancien, nouveau)
    if nom ~= "kvn_scelle_fin" then return end
    if isnumber(nouveau) and nouveau > CurTime() then suivre(ent) else oublier(ent) end
end)

local tic = 0
timer.Create("KvnUrssaf_Scelles", 1, 0, function()
    tic = tic + 1
    local maintenant = CurTime()
    for ent in pairs(suivies) do
        if not IsValid(ent) or ent:GetNW2Float("kvn_scelle_fin", 0) <= maintenant then oublier(ent) end
    end

    if tic % 3 == 0 then
        for _, ent in ipairs(ents.GetAll()) do
            if not suivies[ent] and ent:GetNW2Float("kvn_scelle_fin", 0) > maintenant then suivre(ent) end
        end
    end
end)


S.Suivies = function() return suivies, nb end
S.Construire = construire

