-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/cl_kt_zk.lua
-- cl_kt_zk.lua (26/11/2026) : BRIQUE COMMUNE du Katon « FORMES de reference, COULEURS Fire Ball UE5 » (Toshi : « melange-la avec les couleurs du
-- Katon de UE5 »). Les planches du port de reference (ark_natures, Katon_10 surtout : flammes peintes, langues, boules, eclats, fumee, traits)
-- sont RECOLOREES avec le degrade du Fire Ball (coeur creme -> orange sature -> rouge) par outils/fbx/gen_tex_zk.py
-- -> materials/slayn/arkaia/arkaia_katon/kt/zk/zk_*.vmt. Ce fichier les pose dans le monde (sprites, planches animees, traits, a plat
-- au sol, dome maille). Rien n'est simule : tout est fonction du temps (emetteur analytique ZK.Gerbe) -> deterministe, banc = apercu.
-- Charge par l'autorun (client) ; c.lua le charge aussi s'il manque.
--
-- API (client) : local ZK = ARK_KATON_KT.ZK
--   Planches (nom -> colonnes x lignes, melange) : ZK.PLANCHES (zk_flamme_a 8x8 langues epaisses, zk_flamme_b 8x8 meches,
--     zk_flamme_c 4x4 crochet epais, zk_langue 4x4 langue pleine qui se dechire, zk_boule 4x4 lueur (additif), zk_eclat 4x4 fragments,
--     zk_nappe 1x1 texture de feu pour maillage, zk_fumee / zk_fumee_b 4x4 fumee peinte sombre, zk_trait 1x1 etincelle (additif))
--   Tout ce qui est pose dans l'image est dessine par ZK.Dessiner(cam) (a appeler UNE fois a la fin du Dessiner du sort) :
--     translucides (fumees + feux) tries du plus loin au plus proche, puis additifs.
--   ZK.Sprite(nom, x, y, z, w, h, rot, image, a, r, g, b)     quad face camera ; image = case 0..n-1 (fractionnaire : fondu entre 2 cases) ;
--                                                              a = 0..1 ; r, g, b = teinte 0..255 (defaut 255 : couleurs de la planche)
--   ZK.Flipbook(nom, x, y, z, taille, rot, u, a, r, g, b)      joue la planche sur la vie : u = age / vie (0..1)
--   ZK.Trait(nom, x, y, z, dx, dy, dz, long, larg, a, r, g, b) quad allonge le long de (dx, dy, dz) (etincelles, trainees), tete en (x, y, z)
--   ZK.Sol(nom, x, y, z, taille, rot, image, a, r, g, b)       quad a plat (ombre / lueur au sol), image comme Sprite
--   ZK.Dome(nom, x, y, z, R, haut, t, a, r, g, b)              demi-sphere maillee (16 x 8) a texture qui defile (nappe de feu, choc)
--   ZK.Gerbe(graine, n, t, o, fn)                              emetteur analytique : n particules nees entre o.t0 et o.t0 + (o.duree or 0),
--       vie o.vie (+- o.vie_var), vitesse o.v (+- o.v_var) dans un cone (o.dir, o.cone en radians ; o.dir nil = toutes directions),
--       freinage o.frein (1/s), gravite o.g (u/s2), origine o.pos (Vector) ; pour chaque particule vivante :
--       fn(k, u, x, y, z, vx, vy, vz, h1, h2) (u = age / vie, h1 h2 = hasards 0..1 propres a la particule)
--   ZK.Degrade(i) -> r, g, b : degrade Fire Ball (0 sombre, 0,4 rouge, 0,62 orange, 1 creme), pour teinter sommets / lumieres.
--   ZK.Lueur(x, y, z, taille, a, r, g, b)                       halo additif doux (lumiere / « bloom » autour du feu), planche zk_boule
--   zk2 : zk_fumee_n / zk_fumee_bn (fumee NEUTRE : teinter brun chaud / rouge sombre), zk_trait_t (trait non additif : pas de rose sur
--   le ciel), zk_anneau (anneau de feu du depart), zk_sol / zk_sol_em (sol de l'explosion de Katon_10 : brule sombre + fissures de feu)
local S = ARK_KATON_KT
local ZK = S.ZK or {}
S.ZK = ZK
local sin, cos, sqrt, floor, min, max, pi, exp, abs = math.sin, math.cos, math.sqrt, math.floor, math.min, math.max, math.pi, math.exp, math.abs
local Z = Vector(0, 0, 1)

ZK.PLANCHES = {
    zk_flamme_a = { 8, 8, false }, zk_flamme_b = { 8, 8, false }, zk_flamme_c = { 4, 4, false }, zk_langue = { 4, 4, false },
    zk_boule = { 4, 4, true }, zk_eclat = { 4, 4, false }, zk_nappe = { 1, 1, false }, zk_fumee = { 4, 4, false }, zk_fumee_b = { 4, 4, false },
    zk_trait = { 1, 1, true },
    -- zk2 : fumees neutres (teinte = couleur de sommet), trait non additif (reste orange sur ciel clair), anneau du depart, sol de l'explosion
    zk_fumee_n = { 4, 4, false }, zk_fumee_bn = { 4, 4, false }, zk_trait_t = { 1, 1, false }, zk_anneau = { 1, 1, false },
    zk_sol = { 1, 1, false }, zk_sol_em = { 1, 1, false },
}
local MATS = {}
local function M(n)
    if not MATS[n] then MATS[n] = Material("slayn/arkaia/arkaia_katon/kt/zk/" .. n) end
    return MATS[n]
end
ZK.Mat = M
local DEG = { { 0.00, 25, 8, 5 }, { 0.20, 140, 20, 6 }, { 0.40, 232, 56, 10 }, { 0.62, 255, 136, 24 }, { 0.84, 255, 214, 118 }, { 1.00, 255, 250, 228 } }
function ZK.Degrade(i)
    i = max(0, min(1, i))
    for k = 1, #DEG - 1 do
        local a, b = DEG[k], DEG[k + 1]
        if i <= b[1] then
            local u = (i - a[1]) / (b[1] - a[1])
            return a[2] + (b[2] - a[2]) * u, a[3] + (b[3] - a[3]) * u, a[4] + (b[4] - a[4]) * u
        end
    end
    return 255, 250, 228
end
local function H(k, s) local x = sin(k * 12.9898 + s * 78.233 + 3.1) * 43758.5453 return x - floor(x) end
ZK.H = H

-- ============================================================= tampons : une entree = un quad (4 sommets + uv + couleur)
local Q = {}                    -- { mat, additif, d2, x1..z4 (12), u0, v0, u1, v1, r, g, b, a }
local NQ = 0
local CX, CY, CZ = 0, 0, 0
local function Cam() local e = EyePos and EyePos() return e end
local function Ajouter(nom, add, cx, cy, cz, ax, ay, az, bx, by, bz, u0, v0, u1, v1, r, g, b, a)
    if a <= 0.003 then return end
    NQ = NQ + 1
    local q = Q[NQ]
    if not q then q = {} Q[NQ] = q end
    local dx, dy, dz = cx - CX, cy - CY, cz - CZ
    q[1], q[2], q[3] = nom, add, dx * dx + dy * dy + dz * dz
    q[4], q[5], q[6] = cx - ax + bx, cy - ay + by, cz - az + bz
    q[7], q[8], q[9] = cx + ax + bx, cy + ay + by, cz + az + bz
    q[10], q[11], q[12] = cx + ax - bx, cy + ay - by, cz + az - bz
    q[13], q[14], q[15] = cx - ax - bx, cy - ay - by, cz - az - bz
    q[16], q[17], q[18], q[19] = u0, v0, u1, v1
    q[20], q[21], q[22], q[23] = r, g, b, min(255, a * 255)
end
local function Case(nom, k)
    local p = ZK.PLANCHES[nom] or { 1, 1 }
    local n = p[1] * p[2]
    k = max(0, min(n - 1, floor(k)))
    local cu, cv = 1 / p[1], 1 / p[2]
    local u0, v0 = (k % p[1]) * cu, floor(k / p[1]) * cv
    return u0 + 0.001, v0 + 0.001, u0 + cu - 0.001, v0 + cv - 0.001, n
end
-- base face camera, tournee de rot
local function Base(x, y, z, rot)
    local fx, fy, fz = x - CX, y - CY, z - CZ
    local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
    fx, fy, fz = fx * l, fy * l, fz * l
    local rx, ry = fy, -fx
    l = 1 / (sqrt(rx * rx + ry * ry) + 1e-6)
    rx, ry = rx * l, ry * l
    local ux, uy, uz = ry * fz, -rx * fz, rx * fy - ry * fx
    local c, s = cos(rot or 0), sin(rot or 0)
    return rx * c + ux * s, ry * c + uy * s, uz * s, ux * c - rx * s, uy * c - ry * s, uz * c
end
local function Prep()
    -- debut d'un lot (apres ZK.Dessiner, ou lot oublie d'une image precedente) : camera de la passe en cours
    if NQ == 0 or ZK.TQ ~= CurTime() then
        NQ = 0
        ZK.TQ = CurTime()
        local e = Cam()
        if e then CX, CY, CZ = e.x, e.y, e.z end
    end
end
function ZK.Sprite(nom, x, y, z, w, h, rot, image, a, r, g, b)
    Prep()
    local p = ZK.PLANCHES[nom]
    local add = p and p[3] or false
    local rx, ry, rz, ux, uy, uz = Base(x, y, z, rot)
    local hw, hh = w * 0.5, h * 0.5
    local k0 = floor(image or 0)
    local fr = (image or 0) - k0
    local u0, v0, u1, v1, n = Case(nom, k0)
    r, g, b = r or 255, g or 255, b or 255
    if fr > 0.02 and k0 + 1 < n then                                -- fondu entre 2 cases
        Ajouter(nom, add, x, y, z, rx * hw, ry * hw, rz * hw, ux * hh, uy * hh, uz * hh, u0, v0, u1, v1, r, g, b, a * (1 - fr))
        u0, v0, u1, v1 = Case(nom, k0 + 1)
        Ajouter(nom, add, x, y, z, rx * hw, ry * hw, rz * hw, ux * hh, uy * hh, uz * hh, u0, v0, u1, v1, r, g, b, a * fr)
    else
        Ajouter(nom, add, x, y, z, rx * hw, ry * hw, rz * hw, ux * hh, uy * hh, uz * hh, u0, v0, u1, v1, r, g, b, a)
    end
end
function ZK.Flipbook(nom, x, y, z, taille, rot, u, a, r, g, b)
    local p = ZK.PLANCHES[nom] or { 1, 1 }
    local n = p[1] * p[2]
    ZK.Sprite(nom, x, y, z, taille, taille, rot, max(0, min(n - 1.001, u * n)), a, r, g, b)
end
function ZK.Lueur(x, y, z, taille, a, r, g, b)
    ZK.Sprite("zk_boule", x, y, z, taille, taille, 0, 0, a, r, g, b)
end
function ZK.Trait(nom, x, y, z, dx, dy, dz, long, larg, a, r, g, b)
    Prep()
    local p = ZK.PLANCHES[nom]
    local l = sqrt(dx * dx + dy * dy + dz * dz)
    if l < 1e-6 then return end
    dx, dy, dz = dx / l, dy / l, dz / l
    local cx, cy, cz = x - dx * long * 0.5, y - dy * long * 0.5, z - dz * long * 0.5
    local vx, vy, vz = cx - CX, cy - CY, cz - CZ
    local wx, wy, wz = dy * vz - dz * vy, dz * vx - dx * vz, dx * vy - dy * vx
    local wl = sqrt(wx * wx + wy * wy + wz * wz) + 1e-6
    local k = larg * 0.5 / wl
    local u0, v0, u1, v1 = Case(nom, 0)
    Ajouter(nom, p and p[3] or false, cx, cy, cz, wx * k, wy * k, wz * k, dx * long * 0.5, dy * long * 0.5, dz * long * 0.5, u0, v0, u1, v1, r or 255, g or 255, b or 255, a)
end
function ZK.Sol(nom, x, y, z, taille, rot, image, a, r, g, b)
    Prep()
    local p = ZK.PLANCHES[nom]
    local c, s, h = cos(rot or 0), sin(rot or 0), taille * 0.5
    local u0, v0, u1, v1 = Case(nom, image or 0)
    Ajouter(nom, p and p[3] or false, x, y, z + 1.5, c * h, s * h, 0, -s * h, c * h, 0, u0, v0, u1, v1, r or 255, g or 255, b or 255, a)
end
-- demi-sphere maillee (choc / nappe de feu) : dessinee tout de suite (pas triee), a appeler avant ZK.Dessiner
local VP = Vector()
function ZK.Dome(nom, x, y, z, R, haut, t, a, r, g, b)
    if a <= 0.003 or R <= 1 then return end
    local NLo, NLa = 16, 8
    render.SetMaterial(M(nom))
    mesh.Begin(MATERIAL_QUADS, NLo * NLa)
    for j = 0, NLa - 1 do
        for i = 0, NLo - 1 do
            for _, cc in ipairs({ { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }) do
                local ii, jj = i + cc[1], j + cc[2]
                local lo, la = 2 * pi * ii / NLo, (pi / 2) * jj / NLa
                VP:SetUnpacked(x + cos(la) * cos(lo) * R, y + cos(la) * sin(lo) * R, z + sin(la) * R * haut)
                mesh.Position(VP)
                mesh.TexCoord(0, ii / NLo * 2 + t * 0.3, 1 - jj / NLa)
                mesh.Color(r or 255, g or 255, b or 255, min(255, 255 * a * (1 - (jj / NLa) ^ 3 * 0.6)))
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end

-- ============================================================= emetteur analytique
function ZK.Gerbe(graine, n, t, o, fn)
    local t0, du, vie, vv = o.t0 or 0, o.duree or 0, o.vie or 1, o.vie_var or 0
    local fr, g = o.frein or 0, o.g or 0
    local pos = o.pos
    local dir, cone = o.dir, o.cone or pi
    for k = 1, n do
        local h1, h2, h3, h4, h5 = H(k, graine), H(k, graine + 1.7), H(k, graine + 2.9), H(k, graine + 4.3), H(k, graine + 5.1)
        local tn = t0 + du * h1
        local v_ = vie * (1 + vv * (2 * h2 - 1))
        local age = t - tn
        if age >= 0 and age < v_ then
            -- direction : dans un cone autour de dir (ou sphere)
            local ct = 1 - (1 - cos(cone)) * h3
            local st = sqrt(max(0, 1 - ct * ct))
            local ph = 2 * pi * h4
            local dx, dy, dz
            if dir then
                local ax, ay, az = dir.x, dir.y, dir.z
                local bx, by, bz = ay, -ax, 0
                local bl = sqrt(bx * bx + by * by)
                if bl < 1e-4 then bx, by, bz = 1, 0, 0 else bx, by = bx / bl, by / bl end
                local cx, cy, cz = ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx
                dx, dy, dz = ax * ct + (bx * cos(ph) + cx * sin(ph)) * st, ay * ct + (by * cos(ph) + cy * sin(ph)) * st, az * ct + (bz * cos(ph) + cz * sin(ph)) * st
            else
                dx, dy, dz = st * cos(ph), st * sin(ph), ct * 2 - 1
                local l = sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
                dx, dy, dz = dx / l, dy / l, dz / l
            end
            local v = (o.v or 0) * (1 + (o.v_var or 0) * (2 * h5 - 1))
            local d = fr > 0 and (1 - exp(-fr * age)) / fr or age              -- distance parcourue (freinage exponentiel)
            local kv = fr > 0 and exp(-fr * age) or 1
            local x, y, z = pos.x + dx * v * d, pos.y + dy * v * d, pos.z + dz * v * d - 0.5 * g * age * age
            fn(k, age / v_, x, y, z, dx * v * kv, dy * v * kv, dz * v * kv - g * age, h2, h5)
        end
    end
end

-- ============================================================= rendu
local function Trier(a, b) return a[3] > b[3] end
function ZK.Dessiner(cam)
    Prep()
    if NQ == 0 then return end
    local T, A = {}, {}
    for i = 1, NQ do local q = Q[i] if q[2] then A[#A + 1] = q else T[#T + 1] = q end end
    table.sort(T, Trier)
    local function Lot(L)
        local i = 1
        while i <= #L do
            local nom = L[i][1]
            local j = i
            while j + 1 <= #L and L[j + 1][1] == nom and j - i < 4000 do j = j + 1 end
            render.SetMaterial(M(nom))
            mesh.Begin(MATERIAL_QUADS, j - i + 1)
            for k = i, j do
                local q = L[k]
                local r, g, b, a = q[20], q[21], q[22], q[23]
                VP:SetUnpacked(q[4], q[5], q[6]) mesh.Position(VP) mesh.TexCoord(0, q[16], q[17]) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
                VP:SetUnpacked(q[7], q[8], q[9]) mesh.Position(VP) mesh.TexCoord(0, q[18], q[17]) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
                VP:SetUnpacked(q[10], q[11], q[12]) mesh.Position(VP) mesh.TexCoord(0, q[18], q[19]) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
                VP:SetUnpacked(q[13], q[14], q[15]) mesh.Position(VP) mesh.TexCoord(0, q[16], q[19]) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
            end
            mesh.End()
            i = j + 1
        end
    end
    Lot(T)
    table.sort(A, function(a, b) return a[1] < b[1] end)            -- additifs : ordre indifferent, regroupes par planche
    Lot(A)
    NQ = 0
end

-- ============================================================= CHAMP HDR (zk3, Toshi : « plat / cheap », « les couleurs »)
-- Les planches sont posees DANS le champ de la boule Fire Ball (cl_fireball.lua : emissif / K, halo 3 niveaux, tonemapper d'Unreal) :
-- coeur creme tres lumineux, orange sature, bords rouge profond, vrai bloom. Versions fbx_zk_* (gen_tex_zk.py : R = G = intensite,
-- B = 1, A = couverture) + variante _add pour l'energie au-dela de K. FB.Rendu est ENVELOPPE (comme cl_fbx_d.lua, en chaine) sans
-- modifier cl_fireball.lua : nos quads passent juste avant la capture du champ (par-dessus les systemes FB).
--   ZK.HSprite(nom, x, y, z, w, h, rot, image, a, er, eg)   nom = planche zk_* ; er, eg = emissif HDR rouge / vert du pack (15 / 0,6 :
--        flamme ; 25 / 1,5 : coeur creme ; 2 / 0,1 : rouge profond ; 0,3 / 0,02 : fumee sombre rouge) ; a = couverture 0..1
--   ZK.HFlipbook(nom, x, y, z, taille, rot, u, a, er, eg)   ZK.HTrait(nom, x, y, z, dx, dy, dz, long, larg, a, er, eg)
--   ZK.HSol(nom, x, y, z, taille, rot, a, er, eg)            ZK.HDome(nom, x, y, z, R, haut, t, a, er, eg)
--   Le champ n'est rendu que si un systeme FB vit : garder un sac (ARK_KATON_KT.FBXC.Sac) pendant l'effet.
local HQ, NH, HD = {}, 0, {}
local ceil = math.ceil
local function Brancher()
    local FB = S.FBX
    if not FB then return end
    if FB.Rendu and FB.Rendu ~= ZK.RenduW then
        local vieux = FB.Rendu
        ZK.RenduW = function(...)
            if NH == 0 and #HD == 0 then return vieux(...) end
            local RU = render.UpdateScreenEffectTexture
            local fait = false
            render.UpdateScreenEffectTexture = function(i, ...)
                if i == 1 and not fait then
                    fait = true
                    local ok, err = pcall(ZK.PasseChamp)
                    if not ok and not ZK.ERR then ZK.ERR = true print("[ark_katon] kt_zk champ " .. tostring(err)) end
                end
                return RU(i, ...)
            end
            local ok, err = pcall(vieux, ...)
            render.UpdateScreenEffectTexture = RU
            NH, HD = 0, {}
            if not ok then error(err, 0) end
        end
        FB.Rendu = ZK.RenduW
    end
    if ARK_MOCK_FBX and ARK_MOCK_FBX ~= ZK.MockW then                 -- apercu hors jeu (outils/fbx/mock_fbx.lua)
        local vm = ARK_MOCK_FBX
        ZK.MockW = function(fn, fb) return vm(function() fn() ZK.PasseChamp() NH, HD = 0, {} end, fb) end
        ARK_MOCK_FBX = ZK.MockW
    end
end
ZK.Brancher = Brancher
local HX, HY, HZ = 0, 0, 0
local function HPrep()
    if NH == 0 or ZK.TH ~= CurTime() then
        if ZK.TH ~= CurTime() then NH, HD = 0, {} end
        ZK.TH = CurTime()
        local e = Cam()
        if e then HX, HY, HZ = e.x, e.y, e.z end
        Brancher()
    end
end
local function HAjouter(nom, cx, cy, cz, ax, ay, az, bx, by, bz, u0, v0, u1, v1, er, eg, a)
    if a <= 0.003 then return end
    NH = NH + 1
    local q = HQ[NH]
    if not q then q = {} HQ[NH] = q end
    local dx, dy, dz = cx - HX, cy - HY, cz - HZ
    q[1], q[2] = "fbx_" .. nom, dx * dx + dy * dy + dz * dz
    q[4], q[5], q[6] = cx - ax + bx, cy - ay + by, cz - az + bz
    q[7], q[8], q[9] = cx + ax + bx, cy + ay + by, cz + az + bz
    q[10], q[11], q[12] = cx + ax - bx, cy + ay - by, cz + az - bz
    q[13], q[14], q[15] = cx - ax - bx, cy - ay - by, cz - az - bz
    q[16], q[17], q[18], q[19] = u0, v0, u1, v1
    q[20], q[21], q[22] = er, eg, min(1, a)
end
local function HBase(x, y, z, rot)
    local fx, fy, fz = x - HX, y - HY, z - HZ
    local l = 1 / (sqrt(fx * fx + fy * fy + fz * fz) + 1e-6)
    fx, fy, fz = fx * l, fy * l, fz * l
    local rx, ry = fy, -fx
    l = 1 / (sqrt(rx * rx + ry * ry) + 1e-6)
    rx, ry = rx * l, ry * l
    local ux, uy, uz = ry * fz, -rx * fz, rx * fy - ry * fx
    local c, s = cos(rot or 0), sin(rot or 0)
    return rx * c + ux * s, ry * c + uy * s, uz * s, ux * c - rx * s, uy * c - ry * s, uz * c
end
function ZK.HSprite(nom, x, y, z, w, h, rot, image, a, er, eg)
    HPrep()
    local rx, ry, rz, ux, uy, uz = HBase(x, y, z, rot)
    local hw, hh = w * 0.5, h * 0.5
    local k0 = floor(image or 0)
    local fr = (image or 0) - k0
    local u0, v0, u1, v1, n = Case(nom, k0)
    if fr > 0.02 and k0 + 1 < n then
        HAjouter(nom, x, y, z, rx * hw, ry * hw, rz * hw, ux * hh, uy * hh, uz * hh, u0, v0, u1, v1, er, eg, a * (1 - fr))
        u0, v0, u1, v1 = Case(nom, k0 + 1)
        HAjouter(nom, x, y, z, rx * hw, ry * hw, rz * hw, ux * hh, uy * hh, uz * hh, u0, v0, u1, v1, er, eg, a * fr)
    else
        HAjouter(nom, x, y, z, rx * hw, ry * hw, rz * hw, ux * hh, uy * hh, uz * hh, u0, v0, u1, v1, er, eg, a)
    end
end
function ZK.HFlipbook(nom, x, y, z, taille, rot, u, a, er, eg)
    local p = ZK.PLANCHES[nom] or { 1, 1 }
    local n = p[1] * p[2]
    ZK.HSprite(nom, x, y, z, taille, taille, rot, max(0, min(n - 1.001, u * n)), a, er, eg)
end
function ZK.HTrait(nom, x, y, z, dx, dy, dz, long, larg, a, er, eg)
    HPrep()
    local l = sqrt(dx * dx + dy * dy + dz * dz)
    if l < 1e-6 then return end
    dx, dy, dz = dx / l, dy / l, dz / l
    local cx, cy, cz = x - dx * long * 0.5, y - dy * long * 0.5, z - dz * long * 0.5
    local vx, vy, vz = cx - HX, cy - HY, cz - HZ
    local wx, wy, wz = dy * vz - dz * vy, dz * vx - dx * vz, dx * vy - dy * vx
    local k = larg * 0.5 / (sqrt(wx * wx + wy * wy + wz * wz) + 1e-6)
    local u0, v0, u1, v1 = Case(nom, 0)
    HAjouter(nom, cx, cy, cz, wx * k, wy * k, wz * k, dx * long * 0.5, dy * long * 0.5, dz * long * 0.5, u0, v0, u1, v1, er, eg, a)
end
function ZK.HSol(nom, x, y, z, taille, rot, a, er, eg)
    HPrep()
    local c, s, h = cos(rot or 0), sin(rot or 0), taille * 0.5
    local u0, v0, u1, v1 = Case(nom, 0)
    HAjouter(nom, x, y, z + 1.5, c * h, s * h, 0, -s * h, c * h, 0, u0, v0, u1, v1, er, eg, a)
end
function ZK.HDome(nom, x, y, z, R, haut, t, a, er, eg)
    HPrep()
    if a > 0.003 and R > 1 then HD[#HD + 1] = { "fbx_" .. nom, x, y, z, R, haut, t, a, er, eg } end
end
-- couleur HDR -> sommet (meme encodage que cl_fireball.lua : emissif / K, gamma 2,2, echelle tonemap du jeu retiree ; au-dela de K :
-- passes additives « _add »)
local G22 = 1 / 2.2
local function Teinte(er, eg, ITMS)
    local FB = S.FBX
    local function Enc(v) v = v * ITMS if v <= 0 then return 0 end if v >= 1 then return 255 end return 255 * v ^ G22 end
    local r, g = er / FB.K, eg / FB.KG
    local m = max(r, g)
    if m <= 1 then return Enc(r), Enc(g), 0, 0, 0 end
    r, g = r / m, g / m
    local reste = m - 1
    local nx = min(12, ceil(reste - 1e-6))
    local f = min(reste, nx) / nx
    return Enc(r), Enc(g), nx, Enc(r * f), Enc(g * f)
end
local C4 = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }
local function Dome(d, mat, cr, cg, cb, rep)
    render.SetMaterial(M(mat))
    local NLo, NLa = 18, 8
    for _ = 1, rep do
        mesh.Begin(MATERIAL_QUADS, NLo * NLa)
        for j = 0, NLa - 1 do
            for i = 0, NLo - 1 do
                for _, cc in ipairs(C4) do
                    local ii, jj = i + cc[1], j + cc[2]
                    local lo, la = 2 * pi * ii / NLo, (pi / 2) * jj / NLa
                    VP:SetUnpacked(d[2] + cos(la) * cos(lo) * d[5], d[3] + cos(la) * sin(lo) * d[5], d[4] + sin(la) * d[5] * d[6])
                    mesh.Position(VP)
                    mesh.TexCoord(0, ii / NLo * 2 + d[7] * 0.3, 1 - jj / NLa)
                    mesh.Color(cr, cg, cb, min(255, 255 * d[8] * (1 - (jj / NLa) ^ 3 * 0.6)))
                    mesh.AdvanceVertex()
                end
            end
        end
        mesh.End()
    end
end
local function TrierH(a, b) return a[2] > b[2] end
local function Coins(q, r, g, b, a)
    VP:SetUnpacked(q[4], q[5], q[6]) mesh.Position(VP) mesh.TexCoord(0, q[16], q[17]) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    VP:SetUnpacked(q[7], q[8], q[9]) mesh.Position(VP) mesh.TexCoord(0, q[18], q[17]) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    VP:SetUnpacked(q[10], q[11], q[12]) mesh.Position(VP) mesh.TexCoord(0, q[18], q[19]) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
    VP:SetUnpacked(q[13], q[14], q[15]) mesh.Position(VP) mesh.TexCoord(0, q[16], q[19]) mesh.Color(r, g, b, a) mesh.AdvanceVertex()
end
function ZK.PasseChamp()
    if NH == 0 and #HD == 0 then return end
    local FB = S.FBX
    local ITMS = 1 / (FB.TMS or 1)
    local BCOV = 255 * min(1, ITMS) ^ G22
    for _, d in ipairs(HD) do                                           -- domes (maillages) d'abord
        local r, g, nx, ra, ga = Teinte(d[9], d[10], ITMS)
        Dome(d, d[1], r, g, BCOV, 1)
        if nx > 0 then Dome(d, d[1] .. "_add", ra, ga, 0, nx) end
    end
    if NH == 0 then return end
    local T = {}
    for i = 1, NH do T[i] = HQ[i] end
    table.sort(T, TrierH)
    local A = {}
    local i = 1
    while i <= #T do                                                    -- couche « over » du plus loin au plus proche, par planche
        local nom = T[i][1]
        local j = i
        while j + 1 <= #T and T[j + 1][1] == nom and j - i < 4000 do j = j + 1 end
        render.SetMaterial(M(nom))
        mesh.Begin(MATERIAL_QUADS, j - i + 1)
        for k = i, j do
            local q = T[k]
            local r, g, nx, ra, ga = Teinte(q[20], q[21], ITMS)
            local a = q[22] * 255
            if nx > 0 then A[#A + 1] = { q, ra, ga, nx, a } end
            Coins(q, r, g, BCOV, a)
        end
        mesh.End()
        i = j + 1
    end
    if #A == 0 then return end
    table.sort(A, function(a, b) return a[1][1] < b[1][1] end)          -- energie au-dela de K : passes additives, par planche
    i = 1
    while i <= #A do
        local nom = A[i][1][1]
        local j = i
        while j + 1 <= #A and A[j + 1][1][1] == nom do j = j + 1 end
        local L2 = {}
        for k = i, j do for _ = 1, A[k][4] do L2[#L2 + 1] = A[k] end end
        render.SetMaterial(M(nom .. "_add"))
        for s0 = 1, #L2, 4000 do
            local s1 = min(#L2, s0 + 3999)
            mesh.Begin(MATERIAL_QUADS, s1 - s0 + 1)
            for k = s0, s1 do local e = L2[k] Coins(e[1], e[2], e[3], 0, e[5]) end
            mesh.End()
        end
        i = j + 1
    end
end

