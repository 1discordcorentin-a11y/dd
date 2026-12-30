-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_futon_yu/cl_rendu.lua
-- ark_futon_yu/cl_rendu.lua (24/11/2026) : COPIE de style_suitonddonrk_futon_vs\luark_futon_vs\cl_rendu.lua (passe 6 validee),
-- espace de noms ARK_FUTON_YU, materiaux arkaia_futon/yu ; contenu inchange. Base commune des 5 sorts Futon.
-- ark_futon_yu/cl_rendu.lua (24/11/2026, 2e TEST du style de vent du Futon, banc local seulement) : METHODE DU SUITON VALIDE
-- (bulle pc8, aiguilles d'eau Megido s7b) appliquee au vent. Tout est maille en Lua (mesh.Begin), rien de face camera pour les masses :
--   - TUBE BALAYE : un ruban de vent = tube a section elliptique (largeur, epaisseur) le long d'une colonne vertebrale ; Fresnel par
--     sommet (normale . vue) comme la bulle pc8 ;
--   - COUCHES EMPILEES (comme pc8) : faces du fond (vert d'eau, voile) -> corps menthe lumineux a Fresnel (centre translucide, bord
--     blanc menthe) -> volutes vert d'eau fonce qui DEFILENT le long du ruban (UV) -> reflets fins additifs -> ecume (liseré blanc du
--     bord d'attaque) -> HALO additif en 2 coques elargies (bloom 3D, seulement pres de la silhouette) ;
--   - traits fins (vitesse, sillages) = tubes a 4 cotes : gaine menthe + coeur blanc additif + halo (aiguilles Megido s7b) ;
--   - feuilles / poussiere soulevees (petits quads 3D qui tournoient), anneaux plats additifs au sol (onde).
-- Palette DA vent (proposition) : blanc lumineux / menthe (~220, 255, 235), volutes vert d'eau fonce, jamais de noir ni de gris.
AddCSLuaFile()
if SERVER then return end
ARK_FUTON_YU = ARK_FUTON_YU or {}
local S = ARK_FUTON_YU

local DOS = "slayn/arkaia/arkaia_futon/yu/"
local MATS = {}
local BLEU = { yu_spirale = true, yu_lame = true, fv_brume = true, fv_ecume = true, fv_pinceau = true, fv_plume = true, fv_point = true, fv_reflets = true }      -- textures menthe qui ont une copie bleue (Hiden, Y.TEINTE)
local function M(n)
    if BLEU[n] and S.Y and S.Y.TEINTE then n = n .. "_b" end
    if not MATS[n] then MATS[n] = Material(DOS .. n) end
    return MATS[n]
end
S.Mat = M

local sqrt, cos, sin, abs, min, max, floor = math.sqrt, math.cos, math.sin, math.abs, math.min, math.max, math.floor
local function Lisse(a, b, x)
    local t = (x - a) / (b - a)
    if t < 0 then t = 0 elseif t > 1 then t = 1 end
    return t * t * (3 - 2 * t)
end
S.Lisse = Lisse
local function Cl(x) if x < 0 then return 0 elseif x > 1 then return 1 end return x end
S.Cl = Cl

-- 05/12 (optimisation, passe 2) : VUE = oeil et axes de la vue principale, poses a l'entree d'un dessin (S.VueMaj) et retires a la
-- sortie (S.VueFin). Hors de ces bornes, et dans toute vue avec cible de rendu autre que l'eau (cameras RT...), rien n'est rejete
-- (vues de l'eau : passe 7, plus bas).
-- Rejet EXACT (aucun pixel retire) : une sphere entierement hors du cone prudent (demi-angle atan(2 tan(fov / 2)) au moins) ou
-- au-dela d'un plan de la pyramide prudente (elle contient le vrai champ, quelle que soit la lecture du fov, + 15 %), ou un quad dont
-- les 4 sommets sont du mauvais cote d'un meme plan de cette pyramide (convexe : rien du quad n'est a l'ecran).
-- Codes par sommet : 1 gauche, 2 droite, 4 haut, 8 bas, 16 derriere l'oeil.
-- NIVEAU DE DETAIL (quasi exact) : S.Pixels donne la taille a l'ecran (prudente : point le plus proche) d'un detail ; S.NsLod
-- reduit le nombre de cotes d'une section de tube sous 12 px. S.LOD = false coupe seulement le niveau de detail.
S.LOD = true
-- 18/12 (relais : « pas de changement de l'image pour tous ; version a moins de sommets SEULEMENT dans les modes FPS bas et ULTRA »,
-- regle de Slayn « viser les PC faibles, modes selon le PC ») : en mode PERFORMANCE (boost) ou ULTRA de l'ecran « Mode FPS », tout
-- le niveau de detail ci-dessous (cotes des sections, anneaux le long du tube, voile, halo et reflet, grille des spheres de x) agit
-- comme sur un ecran de moindre definition : VUE.kp (px par unite) est multiplie par S.LODMODE. Mode QUALITE : 1, rendu identique
-- au bit pres. Le mode est relu seulement quand il change (crochet ARK_FPS_Change) et au chargement.
local LODMODE = { boost = 0.5, ultra = 0.35 }
S.LODMODE = S.LODMODE or 1
local function LireModeLod()
    local F = ARK_FPS
    local m = F and isfunction(F.Choix) and F.Choix() or nil
    S.LODMODE = LODMODE[m] or 1
end
hook.Add("ARK_FPS_Change", "ArkFutonYu_LodMode", LireModeLod)
hook.Add("InitPostEntity", "ArkFutonYu_LodMode", LireModeLod)
LireModeLod()
local VUE = { ok = false }
S.VUE = VUE
local band = bit and bit.band
S.band = band
-- 05/12 (optimisation, passe 7) : vues des cibles de rendu de l'EAU. Sur une map avec de l'eau visible, le moteur dessine chaque sort
-- TROIS fois par image : reflet (_rt_waterreflection), refraction (_rt_waterrefraction), ecran (sonde du banc : 3 appels de
-- D.Dessiner par image, ~6,5 ms chacun pour Point de rupture). Avant, rien n'etait rejete dans les 2 vues de l'eau. Maintenant :
--   - meme rejet hors champ et meme niveau de detail que l'ecran, avec l'oeil et les axes de CETTE vue : EyePos() / EyeAngles(), qui
--     suivent la vue en cours (banc : dans le reflet, oeil miroir sous la surface et tangage inverse ; dans la refraction, oeil de
--     l'ecran). render.GetViewSetup() rend, lui, la vue de l'ECRAN pendant ces passes : il ne sert qu'au fov (le meme). Taille a
--     l'ecran comptee en pixels de l'ecran ; distance a l'oeil miroir = longueur du trajet reflechi ;
--   - plan de l'eau, refraction seulement : le reflet est le miroir de l'ecran par rapport a la surface, donc h = (oeil miroir z +
--     oeil ecran z) / 2 (banc : -160 dans les 234 images). La refraction ne garde que le DESSOUS de la surface (sonde du banc,
--     carres poses a h + d et relus dans la cible : vus jusqu'a h + 2, coupes des h + 4 ; le moteur peut encore baisser le plan de
--     7 unites quand l'oeil frole l'eau, ce qui coupe plus, jamais moins). Une sphere entierement au-dessus de h + MARGE_EAU n'y a
--     donc aucun pixel. Ordre des passes dans chaque image (banc, 233 images sur 233) : reflet, refraction, ecran : la refraction lit
--     h pose par le reflet de la MEME image (numero d'image), sinon elle ne saute rien sur ce critere. VUE.hm = h + MARGE_EAU (nil hors
--     refraction) : S.HorsVue saute une sphere entierement au-dessus ; les codes de sommet (S.Code, S.Construire, Y.Spirale, x.lua)
--     recoivent le bit 32 au-dessus de VUE.hm (marge des couches deduite), donc un quad dont les 4 sommets sont au-dessus est saute.
-- Toute autre cible de rendu (camera, miroir...) : rien n'est rejete, comme avant.
local RT_EAU = { _rt_waterreflection = 1, _rt_waterrefraction = 2 }
local MARGE_EAU = 16
local EAU_H, EAU_IMG = nil, -1
VUE.eau, VUE.hm = 0, nil
function S.VueMaj()
    VUE.ok = false
    VUE.eau, VUE.hm = 0, nil
    if not band then return end
    local rt = render.GetRenderTarget()
    local okv, vs = pcall(render.GetViewSetup)
    local e, an = EyePos(), EyeAngles()
    if rt ~= nil then
        local eau = RT_EAU[string.lower(rt:GetName() or "")]
        if not eau then return end
        VUE.eau = eau
        if eau == 1 then
            if okv and type(vs) == "table" and isvector(vs.origin) and vs.origin.z > e.z then
                EAU_H, EAU_IMG = (e.z + vs.origin.z) * 0.5, FrameNumber()
            end
        elseif EAU_IMG == FrameNumber() and EAU_H and e.z > EAU_H then
            VUE.hm = EAU_H + MARGE_EAU
        end
    end
    local fov = 90
    if okv and type(vs) == "table" and tonumber(vs.fov) and vs.fov > 1 and vs.fov < 179 then fov = vs.fov end
    local th = math.tan(math.rad(fov) * 0.5)
    local W, H = ScrW(), ScrH()
    if not (W and H and W > 0 and H > 0) then W, H = 1280, 720 end
    local asp = W / H
    local f, r, u = an:Forward(), an:Right(), an:Up()
    VUE.ex, VUE.ey, VUE.ez = e.x, e.y, e.z
    VUE.fx, VUE.fy, VUE.fz = f.x, f.y, f.z
    VUE.rx, VUE.ry, VUE.rz = r.x, r.y, r.z
    VUE.ux, VUE.uy, VUE.uz = u.x, u.y, u.z
    -- pyramide : fov lu comme horizontal reel (tan = th, vertical th / asp) OU comme horizontal « 4:3 » (th * 0,75 * asp, vertical
    -- th * 0,75) : elle contient les deux lectures, avec 15 % de marge en plus
    local tx, ty = th * max(1, 0.75 * asp) * 1.15, th * max(1 / asp, 0.75) * 1.15
    -- 08/12 (FPS des techniques, x Hiden Rasenshuriken a -24 % en jeu) : vs.fov est le fov horizontal REEL (mis a l'echelle de
    -- l'ecran) ; le fov « 4:3 » est vs.fov_unscaled (cl_cuisine.lua et cl_shakuton_kajosatsu.lua le passent a cam.Start3D). La
    -- lecture « 4:3 » elargissait la pyramide de 33 % en 16:9, en plus des 15 % : au harnais (preuve par triangles), 8 a 16 % des
    -- primitives de s, a et x vues de pres etaient hors de l'ecran. Si fov et fov_unscaled verifient la mise a l'echelle (a 1 degre
    -- pres), la pyramide est le champ reel + 15 % de marge ; sinon (vue illisible, autre convention), la double lecture d'avant reste.
    -- ARK_FUTON_PYR = false : pyramide d'avant.
    if ARK_FUTON_PYR ~= false and okv and type(vs) == "table" and fov == vs.fov and tonumber(vs.fov_unscaled) and vs.fov_unscaled > 1
        and vs.fov_unscaled < 179 then
        local att = 2 * math.deg(math.atan(math.tan(math.rad(vs.fov_unscaled) * 0.5) * asp * 0.75))
        if abs(att - fov) < 1 then tx, ty = th * 1.15, th / asp * 1.15 end
    end
    VUE.tx, VUE.ty = tx, ty
    VUE.kx, VUE.ky = sqrt(1 + tx * tx), sqrt(1 + ty * ty)            -- marge m (u) le long de la normale d'un plan = m * k
    VUE.al = math.atan(max(2 * th, sqrt(tx * tx + ty * ty)))
    VUE.kp = H * 0.5 / (th * min(1 / asp, 0.75))                    -- px par unite a distance 1 (la plus grande des deux lectures)
    VUE.kp = VUE.kp * S.LODMODE                                      -- 18/12 : modes PERFORMANCE / ULTRA (voir S.LODMODE)
    VUE.ok = true
end
function S.VueFin() VUE.ok = false end
-- sphere (x, y, z, r) entierement hors du cone prudent, ou entierement au-dela d'un plan de la pyramide prudente
function S.HorsVue(x, y, z, r)
    if not VUE.ok then return false end
    local hm = VUE.hm                               -- passe 7 : refraction de l'eau, sphere entierement au-dessus du plan de coupe
    if hm and z - r > hm then return true end
    local dx, dy, dz = x - VUE.ex, y - VUE.ey, z - VUE.ez
    local d = sqrt(dx * dx + dy * dy + dz * dz)
    if d <= r + 1 then return false end
    local c = dx * VUE.fx + dy * VUE.fy + dz * VUE.fz
    if c < -r then return true end
    local h = dx * VUE.rx + dy * VUE.ry + dz * VUE.rz
    local v = dx * VUE.ux + dy * VUE.uy + dz * VUE.uz
    local lx, ly = VUE.tx * c + r * VUE.kx, VUE.ty * c + r * VUE.ky
    if h > lx or -h > lx or v > ly or -v > ly then return true end
    local cc = c / d
    if cc > 1 then cc = 1 elseif cc < -1 then cc = -1 end
    return math.acos(cc) > VUE.al + math.asin(r / d)
end
-- 05/12 (optimisation, passe 2) : sphere entierement DANS la pyramide prudente (aucun sommet ne peut recevoir de code) : les codes par
-- sommet sont alors inutiles (aucun quad ne serait saute) et ne sont pas calcules.
function S.DansVue(x, y, z, r)
    if not VUE.ok or VUE.hm then return false end   -- passe 7 : refraction de l'eau, codes utiles (bit 32 du plan de coupe)
    local dx, dy, dz = x - VUE.ex, y - VUE.ey, z - VUE.ez
    local c = dx * VUE.fx + dy * VUE.fy + dz * VUE.fz
    if c <= r then return false end
    local h = dx * VUE.rx + dy * VUE.ry + dz * VUE.rz
    local v = dx * VUE.ux + dy * VUE.uy + dz * VUE.uz
    local lx, ly = VUE.tx * c - r * VUE.kx, VUE.ty * c - r * VUE.ky
    return h < lx and -h < lx and v < ly and -v < ly
end
-- taille a l'ecran (px) d'un detail de rayon r dans la sphere (x, y, z, R), vu du point le plus proche de la sphere
function S.Pixels(x, y, z, R, r)
    if not VUE.ok then return 1e9 end
    local dx, dy, dz = x - VUE.ex, y - VUE.ey, z - VUE.ez
    local dm = sqrt(dx * dx + dy * dy + dz * dz) - R
    if dm < 1 then return 1e9 end
    return r / dm * VUE.kp
end
-- cotes d'une section de tube : >= 12 px intacte, 5 a 12 px un cran (0,6 x, 8 au moins), < 5 px le plus grossier (0,4 x, 6 au moins)
S.NLOD, S.PXLOD = 0, 0
function S.NsLod(ns, p)
    if not S.LOD or p >= 12 then return ns end
    local m = p >= 5 and max(8, floor(ns * 0.6 + 0.5)) or max(6, floor(ns * 0.4 + 0.5))
    if m >= ns then return ns end
    S.NLOD = S.NLOD + 1
    if p > S.PXLOD then S.PXLOD = p end
    return m
end
-- code d'un point (marge m en unites : le point doit etre au-dela du plan d'au moins m)
function S.Code(x, y, z, m)
    local dx, dy, dz = x - VUE.ex, y - VUE.ey, z - VUE.ez
    local c = dx * VUE.fx + dy * VUE.fy + dz * VUE.fz
    local h = dx * VUE.rx + dy * VUE.ry + dz * VUE.rz
    local v = dx * VUE.ux + dy * VUE.uy + dz * VUE.uz
    local lx, ly = VUE.tx * c + m * VUE.kx, VUE.ty * c + m * VUE.ky
    local k = 0
    if h > lx then k = 1 elseif -h > lx then k = 2 end
    if v > ly then k = k + 4 elseif -v > ly then k = k + 8 end
    if c < -m then k = k + 16 end
    local hm = VUE.hm                               -- passe 7 : refraction de l'eau, point au-dessus du plan de coupe (marge m deduite)
    if hm and z - m > hm then k = k + 32 end
    return k
end

-- palette (0-255)
local CENTRE = { 200, 250, 232 }      -- coeur du ruban (plus translucide)
local BORD = { 242, 255, 249 }        -- bord / silhouette (blanc menthe lumineux)
local FOND = { 98, 192, 162 }         -- faces du fond (vert d'eau)
local SOMBRE = { 46, 150, 122 }       -- volutes detachees (relief)
local SOMBRE_B = { 150, 232, 205 }
local HALO = { 95, 255, 185 }
S.HALO = HALO
-- s3 (Toshi : « j aimais bien le vert [...] peux etre baissee l opacitee ») : corps a 50 % de fv2, volutes a 80 %, couleur inchangee
local OPA_CORPS, OPA_VOLUTES = 0.5, 0.8

local VT = Vector()

-- ================================================================== TUBE BALAYE
-- sp : n points ; px,py,pz (centre) ; wx,wy,wz (axe de largeur, unitaire) ; hx,hy,hz (axe d'epaisseur, unitaire) ; ra, rb (demi-axes) ;
-- s (abscisse le long du ruban, u) ; al (alpha local 0..1). Construit G (sommets, normales, Fresnel) pour la camera cam.
local G = { X = {}, Y = {}, Z = {}, NX = {}, NY = {}, NZ = {}, F = {}, D = {}, S = {}, K = {}, E = {}, A = {}, CX = {}, CY = {}, CZ = {} }
S.G = G
function S.Spine()
    return { n = 0, px = {}, py = {}, pz = {}, wx = {}, wy = {}, wz = {}, hx = {}, hy = {}, hz = {}, ra = {}, rb = {}, s = {}, al = {} }
end

function S.SpineAjouter(sp, x, y, z, wx, wy, wz, hx, hy, hz, ra, rb, s, al)
    local i = sp.n + 1
    sp.n = i
    sp.px[i], sp.py[i], sp.pz[i] = x, y, z
    sp.wx[i], sp.wy[i], sp.wz[i] = wx, wy, wz
    sp.hx[i], sp.hy[i], sp.hz[i] = hx, hy, hz
    sp.ra[i], sp.rb[i], sp.s[i], sp.al[i] = ra, rb, s, al
end

-- repere d'un trait : tangente (tx, ty, tz) -> axe w (horizontal si possible) et h
local function Repere(tx, ty, tz)
    local l = sqrt(tx * tx + ty * ty + tz * tz) + 1e-6
    tx, ty, tz = tx / l, ty / l, tz / l
    local wx, wy, wz = ty, -tx, 0
    local wl = sqrt(wx * wx + wy * wy)
    if wl < 1e-3 then wx, wy, wz, wl = 1, 0, 0, 1 end
    wx, wy = wx / wl, wy / wl
    local hx, hy, hz = wy * tz - wz * ty, wz * tx - wx * tz, wx * ty - wy * tx
    return wx, wy, wz, hx, hy, hz
end
S.Repere = Repere

-- 05/12 (optimisation) : les angles de la section ne dependent que de k et ns. cos, sin, k / ns, c ^ 4 et (c + 1) / 2 sont donc
-- calcules une fois par valeur de ns (memes expressions, memes valeurs), au lieu d'une fois par sommet et par image.
local SEC = {}
local function Section(ns)
    local t = SEC[ns]
    if t then return t end
    t = { c = {}, s = {}, k = {}, e = {}, ck = {} }
    for k = 0, ns do
        local an = k / ns * 6.2831853
        local c = cos(an)
        t.c[k], t.s[k], t.k[k] = c, sin(an), k / ns
        t.e[k] = c > 0 and c ^ 4 or 0
        t.ck[k] = (c + 1) * 0.5                     -- = (cos(K * 6.2831853) + 1) * 0.5 de cl_yuno (K = k / ns : meme produit)
    end
    SEC[ns] = t
    return t
end
G.CK = G.CK or {}
G.gen = G.gen or 0

G.OC = G.OC or {}
-- 05/12 (optimisation, passe 2) : marge (facultative, unites) = plus grand decalage des sommets que les couches ajouteront (halo) ;
-- avec elle et une VUE posee, chaque sommet recoit son code de pyramide (G.OC), lu par cl_yuno pour sauter les quads hors champ.
function S.Construire(sp, ns, cam, marge)
    local n = sp.n
    G.n, G.ns = n, ns
    G.gen = G.gen + 1                               -- 05/12 (optimisation) : nouvelle generation de G (cache de visibilite de cl_yuno)
    local sec = Section(ns)
    local TC, TS, TK, TE, TCK = sec.c, sec.s, sec.k, sec.e, sec.ck
    local GCK = G.CK
    local cx, cy, cz = cam.x, cam.y, cam.z
    local id = 0
    local OC = marge and VUE.ok and G.OC or nil
    G.oc = OC ~= nil
    local ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz, tx, ty, mx, my, hm
    if OC then
        ex, ey, ez, fx, fy, fz = VUE.ex, VUE.ey, VUE.ez, VUE.fx, VUE.fy, VUE.fz
        rx, ry, rz, ux, uy, uz, tx, ty = VUE.rx, VUE.ry, VUE.rz, VUE.ux, VUE.uy, VUE.uz, VUE.tx, VUE.ty
        mx, my = marge * VUE.kx, marge * VUE.ky
        hm = VUE.hm and VUE.hm + marge              -- passe 7 : refraction, sommet au-dessus du plan de coupe meme apres le decalage du halo
    end
    for i = 1, n do
        local px, py, pz = sp.px[i], sp.py[i], sp.pz[i]
        local wx, wy, wz, hx, hy, hz = sp.wx[i], sp.wy[i], sp.wz[i], sp.hx[i], sp.hy[i], sp.hz[i]
        local ra, rb = sp.ra[i], sp.rb[i]
        G.CX[i], G.CY[i], G.CZ[i] = px, py, pz
        for k = 0, ns do
            id = id + 1
            local c, s_ = TC[k], TS[k]                  -- 05/12 (optimisation) : table de la section (avant : cos / sin ici)
            local x = px + (wx * c * ra + hx * s_ * rb)
            local y = py + (wy * c * ra + hy * s_ * rb)
            local z = pz + (wz * c * ra + hz * s_ * rb)
            G.X[id], G.Y[id], G.Z[id] = x, y, z
            local nx, ny, nz = wx * c * rb + hx * s_ * ra, wy * c * rb + hy * s_ * ra, wz * c * rb + hz * s_ * ra
            local nl = sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
            nx, ny, nz = nx / nl, ny / nl, nz / nl
            G.NX[id], G.NY[id], G.NZ[id] = nx, ny, nz
            local vx, vy, vz = cx - x, cy - y, cz - z
            local vl = sqrt(vx * vx + vy * vy + vz * vz) + 1e-3
            local d = (nx * vx + ny * vy + nz * vz) / vl
            G.D[id] = d
            G.F[id] = 1 - abs(d)
            G.S[id] = sp.s[i]
            G.K[id] = TK[k]
            G.E[id] = TE[k]                             -- bord d'attaque (+w) : ecume / liseré
            G.A[id] = sp.al[i]
            GCK[id] = TCK[k]
            if OC then                                  -- 05/12 (optimisation, passe 2) : code de pyramide du sommet (voir S.Code)
                local dx, dy, dz = x - ex, y - ey, z - ez
                local c = dx * fx + dy * fy + dz * fz
                local h = dx * rx + dy * ry + dz * rz
                local v = dx * ux + dy * uy + dz * uz
                local lx, ly = tx * c + mx, ty * c + my
                local kc = 0
                if h > lx then kc = 1 elseif -h > lx then kc = 2 end
                if v > ly then kc = kc + 4 elseif -v > ly then kc = kc + 8 end
                if c < -marge then kc = kc + 16 end
                if hm and z > hm then kc = kc + 32 end
                OC[id] = kc
            end
        end
    end
end

-- 05/12 (optimisation, passe 2) : sphere qui contient tout le tube d'une colonne sp (centre de la boite des points, rayon = plus
-- grand ecart + |ra| + |rb| + pad, sans supposer les axes orthogonaux) et rayon de section le plus grand a l'ecran (demi-axe + decalage
-- du halo, pad * min(1, ra / 10)).
function S.Boule(sp, pad)
    local n = sp.n
    local PX, PY, PZ, RA, RB = sp.px, sp.py, sp.pz, sp.ra, sp.rb
    local x0, y0, z0, x1, y1, z1 = PX[1], PY[1], PZ[1], PX[1], PY[1], PZ[1]
    local rs, rt, pm = 0, 0, 0
    for i = 1, n do
        local x, y, z = PX[i], PY[i], PZ[i]
        if x < x0 then x0 = x elseif x > x1 then x1 = x end
        if y < y0 then y0 = y elseif y > y1 then y1 = y end
        if z < z0 then z0 = z elseif z > z1 then z1 = z end
        local ra, rb = abs(RA[i]), abs(RB[i])
        local pp = abs(pad * min(1, RA[i] / 10))                -- = |decalage du halo| de cl_yuno a cet anneau
        if pp > pm then pm = pp end
        local r = (ra > rb and ra or rb) + pp
        if r > rs then rs = r end
        r = ra + rb + pp
        if r > rt then rt = r end
    end
    local cx, cy, cz = (x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5
    local d2 = 0
    for i = 1, n do
        local dx, dy, dz = PX[i] - cx, PY[i] - cy, PZ[i] - cz
        local d = dx * dx + dy * dy + dz * dz
        if d > d2 then d2 = d end
    end
    -- distance minoree de l'oeil au tube (pour la taille a l'ecran) : tout point dessine est a moins de rt + demi-segment d'un point
    -- de la colonne, donc a plus de (plus petite distance oeil-point) - demi-segment max - rt de l'oeil
    local dmin = 0
    if VUE.ok then
        local ex, ey, ez = VUE.ex, VUE.ey, VUE.ez
        local dm, hl = 1e18, 0
        for i = 1, n do
            local dx, dy, dz = PX[i] - ex, PY[i] - ey, PZ[i] - ez
            local d = dx * dx + dy * dy + dz * dz
            if d < dm then dm = d end
            if i < n then
                local sx, sy, sz = PX[i + 1] - PX[i], PY[i + 1] - PY[i], PZ[i + 1] - PZ[i]
                local s = sx * sx + sy * sy + sz * sz
                if s > hl then hl = s end
            end
        end
        dmin = sqrt(dm) - sqrt(hl) * 0.5 - rt
    end
    return cx, cy, cz, sqrt(d2) + rt + 1, rs, pm, dmin
end
-- taille a l'ecran (px) d'un detail de rayon r vu a la distance (minoree) dmin
function S.PixelsD(dmin, r)
    if not VUE.ok or dmin < 1 then return 1e9 end
    return r / dmin * VUE.kp
end

local VIS = {}
-- face : 1 devant, -1 fond, 0 tout. mode : 1 fond, 2 volutes, 3 corps, 4 reflets, 5 ecume, 6 halo, 7 coeur blanc (additif),
-- 8 corps sombre (volutes detachees). o : { a, eu (u par repetition de texture le long), ou, ov, kv (repetitions autour), cis
-- (cisaillement v par u), ech, pad (halo), hk (intensite halo), pe (ecume : poids du bord d'attaque 0..1) }
function S.Emettre(face, mode, mat, o)
    local n, ns = G.n, G.ns
    if n < 2 then return end
    local a = o.a or 1
    if a <= 0.003 then return end
    local nq = 0
    local W = ns + 1
    for i = 1, n - 1 do
        local b0 = (i - 1) * W
        for k = 1, ns do
            local i1, i2, i3, i4 = b0 + k, b0 + k + 1, b0 + W + k + 1, b0 + W + k
            local ok = true
            if face ~= 0 then
                local d = G.D[i1] + G.D[i2] + G.D[i3] + G.D[i4]
                ok = (face > 0 and d >= 0) or (face < 0 and d < 0)
            end
            if ok and (G.A[i1] + G.A[i3]) > 0.004 then nq = nq + 1 VIS[nq] = i1 end
        end
    end
    if nq == 0 then return end
    render.SetMaterial(mat)
    local eu, ou, ov, kv, cis = o.eu or 200, o.ou or 0, o.ov or 0, o.kv or 1, o.cis or 0
    local ech, pad, hk, pe = o.ech, o.pad or 0, o.hk or 1, o.pe or 0
    local doux = o.doux
    local q0 = 1
    while q0 <= nq do
        local q1 = min(nq, q0 + 4999)              -- 05/12 (optimisation, passe 2) : 5 000 quads au plus par mesh.Begin (avant : 7 001)
        mesh.Begin(MATERIAL_QUADS, q1 - q0 + 1)
        for q = q0, q1 do
            local i1 = VIS[q]
            for c = 1, 4 do
                local id = (c == 1 and i1) or (c == 2 and i1 + 1) or (c == 3 and i1 + W + 1) or (i1 + W)
                local x, y, z = G.X[id], G.Y[id], G.Z[id]
                if ech then
                    local ii = floor((id - 1) / W) + 1
                    local qx, qy, qz = G.CX[ii], G.CY[ii], G.CZ[ii]
                    x = qx + (x - qx) * ech + G.NX[id] * pad
                    y = qy + (y - qy) * ech + G.NY[id] * pad
                    z = qz + (z - qz) * ech + G.NZ[id] * pad
                end
                VT:SetUnpacked(x, y, z)
                mesh.Position(VT)
                local f, al = G.F[id], G.A[id] * a
                if mode == 3 or mode == 1 or mode == 8 then
                    local mm = f ^ 1.6
                    local c0, c1 = CENTRE, BORD
                    if mode == 1 then c0, c1 = FOND, CENTRE elseif mode == 8 then c0, c1 = SOMBRE, SOMBRE_B end
                    mesh.TexCoord(0, 0.5, 0.5)
                    local alp = mode == 1 and al * 0.42 * OPA_CORPS or (mode == 8 and al * min(0.62 + 0.3 * f * f, 0.95) * 0.6 or al * min(0.34 + 0.6 * f * f, 0.93) * OPA_CORPS)
                    if mode == 3 and doux then alp = al * 0.5 * (1 - f) ^ 2 end      -- s5 : brume sans bord net (fondu sur les bords)
                    mesh.Color(c0[1] + (c1[1] - c0[1]) * mm, c0[2] + (c1[2] - c0[2]) * mm, c0[3] + (c1[3] - c0[3]) * mm, 255 * Cl(alp))
                elseif mode == 2 or mode == 4 or mode == 5 then
                    local kk = G.K[id]
                    local u = G.S[id] / eu + ou
                    mesh.TexCoord(0, u, kk * kv + ov + u * cis)
                    local alp = al
                    if mode == 5 then alp = al * Cl(0.15 + 1.2 * f ^ 1.5) * (1 - pe + pe * G.E[id]) end
                    if mode == 4 then
                        local kq = al * 0.9
                        mesh.Color(255 * kq, 255 * kq, 255 * kq, 255)
                    else
                        mesh.Color(255, 255, 255, 255 * Cl(alp))
                    end
                elseif mode == 6 then
                    local h = f ^ 4 * al * hk
                    mesh.TexCoord(0, 0.5, 0.5)
                    mesh.Color(min(HALO[1] * h, 255), min(HALO[2] * h, 255), min(HALO[3] * h, 255), 255)
                else                                                   -- 7 : coeur blanc additif (plus fort au centre)
                    local kq = (1 - f) ^ 0.5 * al * hk
                    mesh.TexCoord(0, 0.5, 0.5)
                    mesh.Color(min(255 * kq, 255), min(255 * kq, 255), min(246 * kq, 255), 255)
                end
                mesh.AdvanceVertex()
            end
        end
        mesh.End()
        q0 = q1 + 1
    end
end

-- pile complete d'un ruban epais (methode pc8). o : a, eu, ou (defilement), kv, cis, halo (0..1), ecume (0..1), sombre (volute)
function S.Ruban(sp, ns, cam, o)
    S.Construire(sp, ns, cam)
    local a = o.a or 1
    local eu, ou, kv, cis = o.eu or 220, o.ou or 0, o.kv or 1, o.cis or 0
    if o.doux then                                          -- s5 : voile de brume doux (centre visible, bords qui s'effacent)
        S.Emettre(1, 3, M("fv_voile"), { a = a, doux = true })
        S.Emettre(1, 2, M("fv_volutes"), { a = a * 0.25, eu = eu, ou = ou, kv = kv, cis = cis })
        return
    end
    if o.sombre then
        S.Emettre(-1, 1, M("fv_voile"), { a = a * 0.8 })
        S.Emettre(1, 8, M("fv_voile"), { a = a })
        S.Emettre(1, 2, M("fv_volutes"), { a = a * 0.9, eu = eu, ou = ou * 0.8, kv = kv, cis = cis, ov = 0.37 + (o.ov or 0) })
        S.Emettre(1, 6, M("fv_halo"), { a = a, ech = 1.05, pad = 0.8, hk = 0.45 * (o.halo or 1) })
        return
    end
    local kp = o.kprof or 1                                -- s4 : fondu de l'alpha selon l'angle de vue (lame de profil)
    S.Emettre(-1, 1, M("fv_voile"), { a = a * kp })
    S.Emettre(-1, 2, M("fv_volutes"), { a = a * 0.45 * OPA_CORPS * kp, eu = eu, ou = ou, kv = kv, cis = cis })
    S.Emettre(1, 3, M("fv_voile"), { a = a * kp })
    S.Emettre(1, 2, M("fv_volutes"), { a = a * 0.95 * OPA_VOLUTES * (0.35 + 0.65 * kp) * (o.kvol or 1), eu = eu, ou = ou, kv = kv, cis = cis })
    S.Emettre(1, 4, M("fv_reflets"), { a = a * 0.8 * kp, eu = eu * 0.8, ou = ou * 1.35, kv = kv, cis = cis, ov = 0.21 })
    if (o.ecume or 0) > 0 then
        S.Emettre(1, 5, M("fv_ecume"), { a = a * o.ecume, eu = eu * 0.7, ou = ou * 1.6, kv = kv * 2, pe = o.pe or 0.85 })
    end
    local h = o.halo or 1
    if h > 0 then
        S.Emettre(1, 6, M("fv_halo"), { a = a * kp, ech = 1.04, pad = 0.8, hk = 0.75 * h })      -- s3 : une coque serree
    end
end

-- trait fin (vitesse, sillage, eclat) le long d'une liste de points {x,y,z,r,al} : gaine menthe + coeur blanc + halo (aiguille s7b)
local SPL = S.Spine()
function S.Trait(pts, cam, a, hk)
    local n = #pts
    if n < 2 or a <= 0.003 then return end
    SPL.n = 0
    for i = 1, n do
        local p = pts[i]
        local q0 = pts[max(i - 1, 1)]
        local q1 = pts[min(i + 1, n)]
        local wx, wy, wz, hx, hy, hz = Repere(q1[1] - q0[1], q1[2] - q0[2], q1[3] - q0[3])
        S.SpineAjouter(SPL, p[1], p[2], p[3], wx, wy, wz, hx, hy, hz, p[4], p[4], 0, p[5] or 1)
    end
    S.Construire(SPL, 5, cam)
    S.Emettre(1, 3, M("fv_voile"), { a = a * 0.85 })
    S.Emettre(1, 7, M("fv_halo"), { a = a, hk = 1.25 * (hk or 1) })
    S.Emettre(1, 6, M("fv_halo"), { a = a, ech = 1.6, pad = 0.2, hk = 0.5 * (hk or 1) })     -- s3 : halo serre
end

-- ================================================================== CROISSANT DE VENT (lame) EN VRAI 3D
-- Arc convexe vers l'avant F (sommet en O, pointes en arriere), dans le plan (F, Rr) ; Rr / Ur = R / U tournes du roulis autour de F.
-- Rc : rayon de l'arc ; th : demi-ouverture (rad) ; wl : largeur max (dans le plan) ; hl : epaisseur max ; ou : defilement des volutes.
local SPC = S.Spine()
local NC = 34
function S.Croissant(Ox, Oy, Oz, F, R, U, roulis, Rc, th, wl, hl, a, ou, cam, o)
    if a <= 0.003 then return end
    o = o or {}
    local cr, sr = cos(roulis), sin(roulis)
    local Rx, Ry, Rz = R.x * cr + U.x * sr, R.y * cr + U.y * sr, R.z * cr + U.z * sr
    local Ux, Uy, Uz = U.x * cr - R.x * sr, U.y * cr - R.y * sr, U.z * cr - R.z * sr
    local Fx, Fy, Fz = F.x, F.y, F.z
    SPC.n = 0
    for j = 0, NC do
        local s = j / NC
        local an = -th + 2 * th * s
        local pf = sin(math.pi * s)
        local A = wl * 0.5 * pf ^ 0.8 + 0.6
        local B = hl * 0.5 * pf ^ 0.55 + 0.5
        local rc = Rc - A * 0.85
        local ca, sa = cos(an), sin(an)
        local x = Ox + Fx * (rc * ca - Rc) + Rx * (rc * sa)
        local y = Oy + Fy * (rc * ca - Rc) + Ry * (rc * sa)
        local z = Oz + Fz * (rc * ca - Rc) + Rz * (rc * sa)
        local wx, wy, wz = Fx * ca + Rx * sa, Fy * ca + Ry * sa, Fz * ca + Rz * sa
        S.SpineAjouter(SPC, x, y, z, wx, wy, wz, Ux, Uy, Uz, A, B, Rc * an, Lisse(0, 0.05, s) * Lisse(1, 0.95, s))
    end
    local vx, vy, vz = cam.x - Ox, cam.y - Oy, cam.z - Oz
    local vl = math.sqrt(vx * vx + vy * vy + vz * vz) + 1e-3
    local kprof = Lisse(0.06, 0.42, abs(Ux * vx + Uy * vy + Uz * vz) / vl)      -- s4 : 0 vu par la tranche, 1 vu de face
    S.Ruban(SPC, o.ns or 10, cam, { a = a, eu = o.eu or 260, ou = ou, kv = 1, ecume = o.ecume or 0.9, pe = 0.9, halo = o.halo or 1, kprof = kprof })
    -- liseré net du bord d'attaque (exterieur de l'arc) : trait blanc fin
    if (o.lisere or 1) > 0 then
        local pts = S.PtsListe("cl_rendu:526")
        for j = 2, NC - 2, 2 do
            local s = j / NC
            local an = -th + 2 * th * s
            local pf = sin(math.pi * s)
            local A = wl * 0.5 * pf ^ 0.8 + 0.6
            local rr = Rc + A * 0.15 + 0.5
            local ca, sa = cos(an), sin(an)
            S.Pt(pts, Ox + Fx * (rr * ca - Rc) + Rx * (rr * sa), Oy + Fy * (rr * ca - Rc) + Ry * (rr * sa),
                Oz + Fz * (rr * ca - Rc) + Rz * (rr * sa), 0.3 + 0.85 * pf ^ 0.7 * (o.lisere or 1) * (hl / 20), 1)
        end
        S.Trait(pts, cam, a, 1.6)                  -- s4 : liseré blanc-menthe plus brillant
    end
end

-- point du bord / pointe d'un croissant (pour les sillages) : s in [0,1]
function S.PointCroissant(Ox, Oy, Oz, F, R, U, roulis, Rc, th, s)
    local cr, sr = cos(roulis), sin(roulis)
    local Rx, Ry, Rz = R.x * cr + U.x * sr, R.y * cr + U.y * sr, R.z * cr + U.z * sr
    local an = -th + 2 * th * s
    local ca, sa = cos(an), sin(an)
    return Ox + F.x * (Rc * ca - Rc) + Rx * (Rc * sa), Oy + F.y * (Rc * ca - Rc) + Ry * (Rc * sa), Oz + F.z * (Rc * ca - Rc) + Rz * (Rc * sa)
end

-- ================================================================== ANNEAU PLAT ADDITIF (onde au sol)
function S.Anneau(cx, cy, z, r_in, r_out, a, nseg, coul)
    if a <= 0.003 or r_out <= r_in then return end
    nseg = nseg or 40
    coul = coul or HALO
    local rm = (r_in + r_out) * 0.5
    local RAY, ALP = { r_in, rm, r_out }, { 0, a, 0 }
    render.SetMaterial(M("fv_halo"))
    mesh.Begin(MATERIAL_QUADS, nseg * 2)
    for i = 0, nseg - 1 do
        local a0, a1 = i / nseg * 6.2831853, (i + 1) / nseg * 6.2831853
        local c0, s0, c1, s1 = cos(a0), sin(a0), cos(a1), sin(a1)
        for b = 1, 2 do
            for _, q in ipairs({ { c0, s0, b }, { c1, s1, b }, { c1, s1, b + 1 }, { c0, s0, b + 1 } }) do
                local r = RAY[q[3]]
                VT:SetUnpacked(cx + q[1] * r, cy + q[2] * r, z)
                mesh.Position(VT)
                mesh.TexCoord(0, 0.5, 0.5)
                local al = ALP[q[3]]
                mesh.Color(min(coul[1] * al, 255), min(coul[2] * al, 255), min(coul[3] * al, 255), 255)
                mesh.AdvanceVertex()
            end
        end
    end
    mesh.End()
end

-- ================================================================== FEUILLES / POUSSIERE (petits quads 3D qui tournoient)
-- liste : { x, y, z, taille, psi, phi, rot, a, feuille(bool), [aspect], [couleur {r,g,b}] }
local BLANC3 = { 255, 255, 255 }
function S.Debris(L)
    for passe = 1, 2 do
        local n = 0
        for _, d in ipairs(L) do if (d[9] and passe == 1) or (not d[9] and passe == 2) then if d[8] > 0.01 then n = n + 1 end end end
        if n > 0 then
            render.SetMaterial(M(passe == 1 and "fv_feuille" or "fv_poussiere"))
            mesh.Begin(MATERIAL_QUADS, n)
            for _, d in ipairs(L) do
                if ((d[9] and passe == 1) or (not d[9] and passe == 2)) and d[8] > 0.01 then
                    local ps, ph, ro = d[5], d[6], d[7]
                    local e1x, e1y, e1z = cos(ps) * cos(ph), sin(ps) * cos(ph), sin(ph)
                    local tx, ty, tz = -sin(ps), cos(ps), 0
                    local e2x, e2y, e2z = e1y * tz - e1z * ty, e1z * tx - e1x * tz, e1x * ty - e1y * tx
                    local cr, sr = cos(ro), sin(ro)
                    local ax, ay, az = tx * cr + e2x * sr, ty * cr + e2y * sr, tz * cr + e2z * sr
                    local bx, by, bz = e2x * cr - tx * sr, e2y * cr - ty * sr, e2z * cr - tz * sr
                    local w = d[4]
                    local h = passe == 1 and w * (d[10] or 0.55) or w
                    local co = d[11] or BLANC3
                    local al = 255 * Cl(d[8])
                    for _, q in ipairs({ { -1, -1, 0, 0 }, { 1, -1, 1, 0 }, { 1, 1, 1, 1 }, { -1, 1, 0, 1 } }) do
                        VT:SetUnpacked(d[1] + ax * w * q[1] + bx * h * q[2], d[2] + ay * w * q[1] + by * h * q[2], d[3] + az * w * q[1] + bz * h * q[2])
                        mesh.Position(VT)
                        mesh.TexCoord(0, q[3], q[4])
                        mesh.Color(co[1], co[2], co[3], al)
                        mesh.AdvanceVertex()
                    end
                end
            end
            mesh.End()
        end
    end
end

-- hasard deterministe
function S.H(i, k)
    local x = sin(i * 127.1 + k * 311.7) * 43758.5453
    return x - floor(x)
end

-- ================================================================== IMPACTS DE LA LAME (eclat + petits arcs + onde + feuilles)
S.Impacts = S.Impacts or {}
net.Receive("ArkFutonYU_Touche", function()
    local p, d, sol = net.ReadVector(), net.ReadVector(), net.ReadFloat()
    local g = math.random(1, 997)
    table.insert(S.Impacts, { p = p, d = d, sol = sol, t0 = CurTime(), g = g })
    S.DernierImpact = CurTime()
    if S.Soulever then S.Soulever(p.x, p.y, sol, 20, 260, g, d.x, d.y) end
    if S.Secouer then S.Secouer(5, 0.3) end                 -- s6 : tremblement a l'impact
end)

local function DessinerImpacts(cam)
    local now = CurTime()
    for i = #S.Impacts, 1, -1 do
        local im = S.Impacts[i]
        local t = now - im.t0
        if t > 0.9 then table.remove(S.Impacts, i) else
            local p, d, g = im.p, im.d, im.g
            -- 1. eclat : 10 traits radiaux nets (etoile 3D) qui jaillissent en 0,08 s et s'eteignent a 0,28 s
            if t < 0.3 then
                local k = Lisse(0, 0.07, t)
                local a = 1 - Lisse(0.12, 0.28, t)
                for j = 1, 10 do
                    local th = S.H(g, j) * 6.283
                    local ph = (S.H(g, j + 20) - 0.5) * 2.2
                    local dx, dy, dz = cos(th) * cos(ph), sin(th) * cos(ph), sin(ph)
                    dx, dy, dz = dx + d.x * 0.9, dy + d.y * 0.9, dz + d.z * 0.9
                    local L = (35 + 55 * S.H(g, j + 40)) * k
                    local l0 = 6 + 30 * Lisse(0.08, 0.28, t)
                    S.Trait({ { p.x + dx * l0, p.y + dy * l0, p.z + dz * l0, 0.5, 1 }, { p.x + dx * (l0 + L * 0.5), p.y + dy * (l0 + L * 0.5),
                        p.z + dz * (l0 + L * 0.5), 1.6, 1 }, { p.x + dx * (l0 + L), p.y + dy * (l0 + L), p.z + dz * (l0 + L), 0.3, 1 } }, cam, a, 1.2)
                end
            end
            -- 2. petits arcs (croissants 3D a l'echelle ~0,25) qui partent en tournant
            local up = Vector(0, 0, 1)
            for j = 1, 5 do
                local th = S.H(g, j + 60) * 6.283
                local dir = Vector(cos(th), sin(th), (S.H(g, j + 70) - 0.3) * 1.2) + d * 0.8
                dir:Normalize()
                local dist = 14 + 95 * Lisse(0, 0.45, t)
                local o = p + dir * dist
                local F = dir
                local R = F:Cross(up)
                if R:LengthSqr() < 1e-4 then R = Vector(1, 0, 0) end
                R:Normalize()
                local U = R:Cross(F)
                local a = Lisse(0, 0.03, t) * (1 - Lisse(0.3, 0.6, t))
                S.Croissant(o.x, o.y, o.z, F, R, U, th + t * 14 * (j % 2 == 0 and 1 or -1), 34, 1.0, 13, 5, a, t * 3, cam,
                    { ns = 6, halo = 0.8, ecume = 0.6, lisere = 0.6 })
            end
            -- 3. onde au sol (2 anneaux) sous la victime
            if im.sol then
                local u = Lisse(0, 0.55, t)
                S.Anneau(p.x, p.y, im.sol + 1.5, 20 + 150 * u, 34 + 170 * u, 0.55 * (1 - Lisse(0.3, 0.7, t)))
                local u2 = Lisse(0.06, 0.7, t)
                S.Anneau(p.x, p.y, im.sol + 1.2, 10 + 95 * u2, 18 + 104 * u2, 0.35 * (1 - Lisse(0.45, 0.85, t)))
            end
        end
    end
end

-- feuilles / poussiere soulevees par les impacts (simulees cote client, balistique simple)
S.Volants = S.Volants or {}
function S.Soulever(x, y, z, n, force, graine, dirx, diry)
    for j = 1, n do
        local th = S.H(graine, j) * 6.283
        local v = force * (0.5 + 0.8 * S.H(graine, j + 9))
        table.insert(S.Volants, { x = x + cos(th) * 25, y = y + sin(th) * 25, z = z + 3, vx = cos(th) * v * 0.6 + (dirx or 0) * v * 0.5,
            vy = sin(th) * v * 0.6 + (diry or 0) * v * 0.5, vz = v * (0.8 + 0.6 * S.H(graine, j + 3)), t0 = CurTime(), sol = z,
            ps = th, ph = S.H(graine, j + 5) * 3, wr = 6 + 10 * S.H(graine, j + 7), f = S.H(graine, j + 11) < 0.7, brin = S.H(graine, j + 19) < 0.5,
            tl = 5 + 5 * S.H(graine, j + 13), vie = 1.4 + 0.6 * S.H(graine, j + 17) })
    end
end
local DEB = {}
local function DessinerVolants()
    local now = CurTime()
    for i = #DEB, 1, -1 do DEB[i] = nil end
    for i = #S.Volants, 1, -1 do
        local v = S.Volants[i]
        local t = now - v.t0
        if t > v.vie then table.remove(S.Volants, i) else
            local dr = 1 - math.exp(-1.6 * t)
            local x = v.x + v.vx / 1.6 * dr
            local y = v.y + v.vy / 1.6 * dr
            local z = max(v.sol + 1, v.z + v.vz / 1.6 * dr - 160 * t * t * 0.5)
            local a = Lisse(0, 0.05, t) * (1 - Lisse(v.vie - 0.35, v.vie, t))
            DEB[#DEB + 1] = { x, y, z, v.f and v.tl or v.tl * 0.55, v.ps + t * v.wr, v.ph + t * v.wr * 0.7, t * v.wr * 1.3, a, v.f, (v.f and v.brin) and 0.13 or nil }
        end
    end
    if #DEB > 0 then S.Debris(DEB) end
end


-- s4 (Toshi : « autour faire des trait de vent », ref. vitrine de Venti) : TRAIT DE VENT = croissant allonge tres effile aux 2 bouts
-- (pointe fine comme un coup de pinceau), coeur clair additif, gaine menthe, halo serre ; arc de rayon r dans le plan (E1, E2)
function S.TraitArc(cx, cy, cz, e1, e2, r, a0, span, ep, al, cam, n, dz)
    if al <= 0.01 then return end
    n = n or 12
    dz = dz or 0
    local pts = {}
    for j = 0, n do
        local u = j / n
        local an = a0 + span * u
        local c, s_ = cos(an) * r, sin(an) * r
        local k = sin(math.pi * u) ^ 1.4
        pts[#pts + 1] = { cx + e1.x * c + e2.x * s_, cy + e1.y * c + e2.y * s_, cz + e1.z * c + e2.z * s_ + dz * (u - 0.5),
            0.08 + ep * k, 0.25 + 0.75 * k }
    end
    S.Trait(pts, cam, al, 1.3)
end
local EX, EY = Vector(1, 0, 0), Vector(0, 1, 0)

-- couronne de traits de vent horizontaux qui naissent et meurent (0,3-0,6 s) en tournant autour d'un centre, plusieurs rayons /
-- hauteurs / vitesses, longs et courts, petits eclats clairs ; centre(z) -> x, y, z, rayon de base (optionnel)
function S.CouronneVent(cx, cy, cz, t, n, r0, r1, h0, h1, graine, al, cam, centre)
    if al <= 0.01 then return end
    for j = 1, n do
        local gj = graine * 31 + j
        local per = 0.3 + 0.3 * S.H(gj, 1)
        local x_ = (t + S.H(gj, 2) * per) / per
        local m, ph = floor(x_), x_ % 1
        local z = h0 + (h1 - h0) * S.H(gj, m + 3) ^ 1.6
        local x, y, zz, rz = cx, cy, cz + z, nil
        if centre then x, y, zz, rz = centre(z) end
        local kr = r0 + (r1 - r0) * S.H(gj, m + 5)
        local r = rz and rz * kr or kr
        local lg = S.H(gj, m + 7)
        local span = lg > 0.7 and (1.4 + 0.8 * lg) or (0.5 + 0.7 * lg)
        local sens = S.H(gj, 11) < 0.75 and 1 or -1
        local w = (2.5 + 3 * S.H(gj, 13)) * sens
        local a0 = S.H(gj, m + 9) * 6.283 + w * ph * per
        local aj = al * sin(math.pi * ph)
        S.TraitArc(x, y, zz, EX, EY, r, a0, span * sens, lg > 0.7 and 1.6 or 1.05, aj, cam, 12, 8 * (S.H(gj, m + 15) - 0.5))
        if S.H(gj, m + 17) > 0.72 then                                   -- petit eclat clair au bout
            S.TraitArc(x, y, zz, EX, EY, r * 1.06, a0 + span * sens * 0.85, 0.1 * sens, 0.9, aj * 1.2, cam, 4)
        end
    end
end

-- s4 : IMPACT plus gros et plus marquant : marque de coupure (3 traits croises lumineux, 0,2 s), gerbe de 9 petits croissants qui fusent,
-- etoile de traits, onde au sol large (2 anneaux), ENTAILLES au sol (lignes fines qui s'effacent en 1 s) ; herbe / poussiere : S.Soulever
local function DessinerImpacts4(cam)
    local now = CurTime()
    for i = #S.Impacts, 1, -1 do
        local im = S.Impacts[i]
        local t = now - im.t0
        if t > 1.2 then table.remove(S.Impacts, i) else
            local p, d, g = im.p, im.d, im.g
            local up = Vector(0, 0, 1)
            local Rt = d:Cross(up)
            if Rt:LengthSqr() < 1e-4 then Rt = Vector(1, 0, 0) end
            Rt:Normalize()
            -- 1. marque de coupure sur la victime : 3 traits nets croises dans le plan (Rt, haut), 0,2 s
            if t < 0.2 then
                local a = S.Lisse(0, 0.02, t) * (1 - S.Lisse(0.1, 0.2, t))
                for j, an in ipairs({ -0.55, 0.35, 1.25 }) do
                    local dx, dy, dz = Rt.x * cos(an), Rt.y * cos(an), sin(an)
                    local L = (j == 3 and 30 or 46) * (0.6 + 0.4 * S.Lisse(0, 0.05, t))
                    local c = p - d * 6
                    S.Trait({ { c.x - dx * L, c.y - dy * L, c.z - dz * L, 0.3, 0.5 }, { c.x, c.y, c.z, 1.6, 1 },
                        { c.x + dx * L, c.y + dy * L, c.z + dz * L, 0.3, 0.5 } }, cam, a, 1.7)
                end
            end
            -- 2. etoile de traits nets (0,28 s)
            if t < 0.3 then
                local k = S.Lisse(0, 0.07, t)
                local a = 1 - S.Lisse(0.12, 0.28, t)
                for j = 1, 12 do
                    local th = S.H(g, j) * 6.283
                    local ph = (S.H(g, j + 20) - 0.5) * 2.2
                    local dx, dy, dz = cos(th) * cos(ph) + d.x * 0.9, sin(th) * cos(ph) + d.y * 0.9, sin(ph) + d.z * 0.9
                    local L = (45 + 70 * S.H(g, j + 40)) * k
                    local l0 = 8 + 40 * S.Lisse(0.08, 0.28, t)
                    S.Trait({ { p.x + dx * l0, p.y + dy * l0, p.z + dz * l0, 0.5, 1 }, { p.x + dx * (l0 + L * 0.5), p.y + dy * (l0 + L * 0.5),
                        p.z + dz * (l0 + L * 0.5), 1.5, 1 }, { p.x + dx * (l0 + L), p.y + dy * (l0 + L), p.z + dz * (l0 + L), 0.3, 1 } }, cam, a, 1.2)
                end
            end
            -- 3. gerbe de petits croissants 3D qui fusent en tournant
            for j = 1, 4 do                                     -- s6 : 9 -> 4
                local th = S.H(g, j + 60) * 6.283
                local dir = Vector(cos(th), sin(th), (S.H(g, j + 70) - 0.2) * 1.3) + d * 1.1
                dir:Normalize()
                local dist = 16 + 170 * S.Lisse(0, 0.5, t)
                local o = p + dir * dist
                local F = dir
                local R = F:Cross(up)
                if R:LengthSqr() < 1e-4 then R = Vector(1, 0, 0) end
                R:Normalize()
                local U = R:Cross(F)
                local a = S.Lisse(0, 0.03, t) * (1 - S.Lisse(0.32, 0.62, t))
                S.Croissant(o.x, o.y, o.z, F, R, U, th + t * 14 * (j % 2 == 0 and 1 or -1), 30 + 14 * S.H(g, j + 80), 1.0, 12, 5, a, t * 3, cam,
                    { ns = 6, halo = 0.8, ecume = 0.6, lisere = 0.6 })
            end
            -- 3b. couronne de traits de vent qui tournent autour du point d'impact
            S.CouronneVent(p.x, p.y, p.z - 35, t + g, 4, 45, 115, 0, 70, g, S.Lisse(0, 0.05, t) * (1 - S.Lisse(0.35, 0.7, t)), cam)
            -- s4b (Venti, element 6) : flash clair bref + anneau de petits arcs (plan face a la lame) ; traits verticaux, points, plumes
            if t < 0.09 then S.Flash(p - d * 10, 60 + 260 * t, 1 - t / 0.09) end
            if t < 0.4 then
                local ua = S.Lisse(0, 0.3, t)
                for k = 1, 10 do
                    S.TraitArc(p.x, p.y, p.z, Rt, up, 24 + 70 * ua, k / 10 * 6.283 + t * 5, 0.38, 1.0, (1 - S.Lisse(0.18, 0.4, t)) * S.Lisse(0, 0.03, t), cam, 6)
                end
            end
            if im.sol then
                S.Flotteurs(p.x, p.y, im.sol, t + g, 16, 70, 150, g, S.Lisse(0, 0.08, t) * (1 - S.Lisse(0.7, 1.1, t)))
            end
            if im.sol then
                -- 4. onde au sol plus large (2 anneaux)
                local u = S.Lisse(0, 0.28, t)                     -- s6 : onde de choc RAPIDE et nette
                S.Anneau(p.x, p.y, im.sol + 1.5, 25 + 340 * u, 33 + 362 * u, 0.95 * (1 - S.Lisse(0.15, 0.42, t)))
                local u2 = S.Lisse(0.06, 0.75, t)
                S.Anneau(p.x, p.y, im.sol + 1.2, 12 + 160 * u2, 22 + 175 * u2, 0.4 * (1 - S.Lisse(0.5, 0.9, t)))
                -- s6 : entailles retirees (« trop de trucs a l'ecran »)
                local a = 0
                for j = 1, 3 do
                    local an = (j - 2) * 0.22 + (S.H(g, j + 90) - 0.5) * 0.15
                    local ca, sa = cos(an), sin(an)
                    local fx, fy = d.x * ca - d.y * sa, d.x * sa + d.y * ca
                    local fl = math.sqrt(fx * fx + fy * fy) + 1e-6
                    fx, fy = fx / fl, fy / fl
                    local L = (90 + 80 * S.H(g, j + 95)) * S.Lisse(0, 0.08, t)
                    local ox, oy = p.x - fx * 40 + Rt.x * (j - 2) * 18, p.y - fy * 40 + Rt.y * (j - 2) * 18
                    S.Trait({ { ox, oy, im.sol + 0.8, 0.2, 0.6 }, { ox + fx * L * 0.5, oy + fy * L * 0.5, im.sol + 0.8, 1.1, 1 },
                        { ox + fx * L, oy + fy * L, im.sol + 0.8, 0.2, 0.6 } }, cam, a, 1.1)
                end
            end
        end
    end
end

hook.Add("PostDrawTranslucentRenderables", "ArkFutonYU_Impacts", function(prof, ciel)
    if ciel then return end
    if #S.Impacts == 0 and #S.Volants == 0 then return end
    local cam = EyePos()
    DessinerImpacts4(cam)
    DessinerVolants()
end)

-- ================================================================== POST-PROCESS PAR PHASE (comme Megido s7b / Miroir m15b)
-- Chaque entite pose S.PP[ent] = { bloom, warp, teinte } a chaque image (dans DrawTranslucent) ; le hook unique fait la somme.
S.PP = S.PP or {}
hook.Add("RenderScreenspaceEffects", "ArkFutonYU_PP", function()
    local bloom, warp, teinte = 0, 0, 0
    local now = CurTime()
    for e, p in pairs(S.PP) do
        if not IsValid(e) or now - p.t > 0.25 then S.PP[e] = nil else
            bloom, warp, teinte = max(bloom, p.bloom or 0), max(warp, p.warp or 0), max(teinte, p.teinte or 0)
        end
    end
    -- s3 : plus de bloom ni de distorsion (flou) ; seulement un leger contraste / saturation
    if teinte > 0.01 then
        DrawColorModify({
            ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
            ["$pp_colour_brightness"] = 0.0, ["$pp_colour_contrast"] = 1 + 0.06 * teinte, ["$pp_colour_colour"] = 1 + 0.08 * teinte,
            ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
        })
    end
end)

-- Geste du lanceur (couche de geste, videe a la fin)
net.Receive("ArkFutonYU_Geste", function()
    local p, act, duree = net.ReadEntity(), net.ReadUInt(16), net.ReadFloat()
    if not IsValid(p) then return end
    p:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, act, true)
    timer.Simple(duree, function() if IsValid(p) then p:AnimResetGestureSlot(GESTURE_SLOT_ATTACK_AND_RELOAD) end end)
end)


-- ================================================================== s4b : ELEMENTS DU VENT DE VENTI (ANALYSE_VENTI.md)
-- (2) traits verticaux fins qui montent du sol (pluie a l'envers), vie ~1 s, decales
function S.TraitsVerticaux(cx, cy, z0, t, n, R, hmax, graine, al, cam)
    if al <= 0.01 then return end
    for j = 1, n do
        local gj = graine * 17 + j
        local per = 0.8 + 0.45 * S.H(gj, 1)
        local x_ = (t + S.H(gj, 2) * per) / per
        local m, ph = floor(x_), x_ % 1
        local an = S.H(gj, m + 3) * 6.283
        local r = R * (0.15 + 0.85 * S.H(gj, m + 4) ^ 0.7)
        local x, y = cx + cos(an) * r, cy + sin(an) * r
        local L = (30 + 150 * S.H(gj, m + 5)) * Lisse(0, 0.25, ph)
        local zb = z0 + hmax * 0.55 * ph * (0.4 + 0.6 * S.H(gj, m + 6))
        local a = al * sin(math.pi * ph) ^ 0.7
        S.Trait({ { x, y, zb, 0.1, 0.3 }, { x, y, zb + L * 0.55, 0.55 + 0.4 * S.H(gj, 9), 1 }, { x, y, zb + L, 0.08, 0.2 } }, cam, a, 1.2)
    end
end

-- (2) pilier de lumiere large, tres transparent (voile vertical)
local SPP = S.Spine()
function S.Pilier(x, y, z0, r, h, a, cam, t)
    if a <= 0.01 then return end
    SPP.n = 0
    for i = 0, 6 do
        local u = i / 6
        S.SpineAjouter(SPP, x, y, z0 + h * u, 1, 0, 0, 0, 1, 0, r * (1 - 0.25 * u), r * (1 - 0.25 * u), h * u, Lisse(0, 0.15, u) * Lisse(1, 0.55, u))
    end
    S.Ruban(SPP, 16, cam, { a = a, eu = 120, ou = -(t or 0) * 1.5, kv = 2, kvol = 0.35, halo = 0.25 })
end

-- (3) grand cercle lumineux au sol : 3 anneaux fins + plumes stylisees sur le bord (tournent lentement)
function S.CercleSol(cx, cy, z, R, a, rot, cam)
    if a <= 0.01 then return end
    S.Anneau(cx, cy, z, R - 3.5, R + 3.5, a * 0.9, 64)
    S.Anneau(cx, cy, z, R * 0.8 - 2, R * 0.8 + 2, a * 0.75, 56)
    S.Anneau(cx, cy, z, R * 0.52 - 1.5, R * 0.52 + 1.5, a * 0.6, 48)
    for k = 1, 14 do
        local ph = rot + k / 14 * 6.283
        for b = 1, 2 do
            local pts = {}
            local r0, r1 = (b == 1 and 0.84 or 0.9) * R, (b == 1 and 1.14 or 1.03) * R
            for j = 0, 6 do
                local u = j / 6
                local rr = r0 + (r1 - r0) * u
                local an = ph + (b == 1 and 0.2 or 0.1) * u + (b == 2 and 0.07 or 0)
                pts[#pts + 1] = { cx + cos(an) * rr, cy + sin(an) * rr, z + 0.6, (b == 1 and 1.4 or 0.8) * sin(math.pi * u) ^ 0.8 + 0.1, 1 }
            end
            S.Trait(pts, cam, a * (b == 1 and 0.7 or 0.5), 1)
        end
    end
end

-- (5) points lumineux doux (face camera, additifs) et petites plumes en croissant (3D, qui tournoient)
local PTSL, PLL = {}, {}
local function Points(L)
    local n = #L
    if n == 0 then return end
    local va = EyeAngles()
    local dr, du = va:Right(), va:Up()
    render.SetMaterial(M("fv_point"))
    mesh.Begin(MATERIAL_QUADS, n)
    for i = 1, n do
        local p = L[i]
        local w, k = p[4], 255 * Cl(p[5])
        for _, q in ipairs({ { -1, -1, 0, 0 }, { 1, -1, 1, 0 }, { 1, 1, 1, 1 }, { -1, 1, 0, 1 } }) do
            VT:SetUnpacked(p[1] + (dr.x * q[1] + du.x * q[2]) * w, p[2] + (dr.y * q[1] + du.y * q[2]) * w, p[3] + (dr.z * q[1] + du.z * q[2]) * w)
            mesh.Position(VT)
            mesh.TexCoord(0, q[3], q[4])
            mesh.Color(min(225 * Cl(p[5]), 255), k, min(238 * Cl(p[5]), 255), 255)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()
end
local function Plumes(L)
    local n = #L
    if n == 0 then return end
    render.SetMaterial(M("fv_plume"))
    mesh.Begin(MATERIAL_QUADS, n)
    for i = 1, n do
        local d = L[i]
        local ps, ph, ro = d[5], d[6], d[7]
        local e1x, e1y, e1z = cos(ps) * cos(ph), sin(ps) * cos(ph), sin(ph)
        local tx, ty = -sin(ps), cos(ps)
        local e2x, e2y, e2z = -e1z * ty, e1z * tx, e1x * ty - e1y * tx
        local cr, sr = cos(ro), sin(ro)
        local ax, ay, az = tx * cr + e2x * sr, ty * cr + e2y * sr, e2z * sr
        local bx, by, bz = e2x * cr - tx * sr, e2y * cr - ty * sr, e2z * cr
        local w = d[4]
        local k = Cl(d[8])
        for _, q in ipairs({ { -1, -1, 0, 0 }, { 1, -1, 1, 0 }, { 1, 1, 1, 1 }, { -1, 1, 0, 1 } }) do
            VT:SetUnpacked(d[1] + ax * w * q[1] + bx * w * q[2], d[2] + ay * w * q[1] + by * w * q[2], d[3] + az * w * q[1] + bz * w * q[2])
            mesh.Position(VT)
            mesh.TexCoord(0, q[3], q[4])
            mesh.Color(220 * k, 255 * k, 236 * k, 255)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()
end
-- nuee de points et de plumes qui montent et flottent (cycle 1-2 s, decales) autour de (cx, cy, z0) ; centre(z) optionnel
function S.Flotteurs(cx, cy, z0, t, n, R, hmax, graine, al, centre)
    if al <= 0.01 then return end
    for i = #PTSL, 1, -1 do PTSL[i] = nil end
    for i = #PLL, 1, -1 do PLL[i] = nil end
    for j = 1, n do
        local gj = graine * 13 + j
        local per = 1.0 + 1.0 * S.H(gj, 1)
        local x_ = (t + S.H(gj, 2) * per) / per
        local m, ph = floor(x_), x_ % 1
        local an = S.H(gj, m + 3) * 6.283 + 0.9 * ph * (S.H(gj, 4) < 0.5 and 1 or -1)
        local z = hmax * (0.05 + 0.35 * S.H(gj, m + 5) + 0.6 * ph)
        local r = R * (0.3 + 0.7 * S.H(gj, m + 6)) * (1 + 0.25 * ph)
        local x, y, zz = cx, cy, z0 + z
        if centre then x, y, zz = centre(z) end
        x, y = x + cos(an) * r + 6 * sin(t * 3 + j), y + sin(an) * r + 6 * cos(t * 2.6 + j)
        local a = al * sin(math.pi * ph)
        if S.H(gj, 7) < 0.62 then
            PTSL[#PTSL + 1] = { x, y, zz, 1.6 + 2.6 * S.H(gj, 8), a }
        else
            PLL[#PLL + 1] = { x, y, zz, 3.5 + 3 * S.H(gj, 8), an + t * 2, t * 3 + j, t * 4 + j * 0.7, a }
        end
    end
    Points(PTSL)
    Plumes(PLL)
end

-- (6) flash clair bref a l'impact (point doux large, 0,08 s)
function S.Flash(p, taille, a)
    if a <= 0.01 then return end
    for i = #PTSL, 1, -1 do PTSL[i] = nil end
    PTSL[1] = { p.x, p.y, p.z, taille, a }
    Points(PTSL)
end


-- ================================================================== s5 : TRAITS DE VENT VIVANTS + DISTORSION LOCALE
-- Toshi (passe 4) : « Tu peux mieux faire sur les trait de vent qui sont trop droit ya pas de distortison c trop nétte etc tu comprend ? »
-- Chaque trait = courbe vivante (12-20 points) qui ONDULE (sinus + bruit, vague qui court le long du trait) et se TORD ; dessinee en
-- ruban face camera avec un COUP DE PINCEAU SEC (fv_pinceau : bords doux ~2-3 px, stries, grain, trous) ; largeur qui gonfle /
-- s'amincit / se casse, opacite qui varie, queue qui s'effiloche en fragments (erosion plus forte vers la queue).
-- Les anciennes fonctions S.TraitArc / S.TraitsVerticaux / S.Pilier sont REDEFINIES ici (memes appels, nouveau rendu).
local function Bruit1(x, ph)
    return 0.55 * sin(x * 1.7 + ph) + 0.3 * sin(x * 3.9 + ph * 1.9) + 0.15 * sin(x * 8.3 + ph * 3.1)
end
S.Bruit1 = Bruit1
-- erosion animee (0..1) : trous / dechirures qui defilent le long d'un trait (u : abscisse, t : temps, ph : phase, k : force)
function S.Erosion(u, t, ph, k)
    local n = 0.5 + 0.32 * sin(u * 23.0 - t * 9.0 + ph) + 0.18 * sin(u * 51.0 - t * 14.0 + ph * 2.3)
    return 1 - k * (1 - Lisse(0.3, 0.52, n))
end

local VIVQ = {}
-- ruban face camera le long de pts (liste de { x, y, z, demi-largeur, alpha }) ; mat additif ; ku : repetitions de texture le long
local function RubanCamera(pts, cam, mat, a, ku, ou, col)
    local n = #pts
    if n < 2 or a <= 0.003 then return end
    local L = 0
    for i = 1, n do
        local p = pts[i]
        if i > 1 then
            local q = pts[i - 1]
            L = L + sqrt((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2 + (p[3] - q[3]) ^ 2)
        end
        p[6] = L
        local q0, q1 = pts[max(i - 1, 1)], pts[min(i + 1, n)]
        local tx, ty, tz = q1[1] - q0[1], q1[2] - q0[2], q1[3] - q0[3]
        local vx, vy, vz = cam.x - p[1], cam.y - p[2], cam.z - p[3]
        local sx, sy, sz = ty * vz - tz * vy, tz * vx - tx * vz, tx * vy - ty * vx
        local sl = sqrt(sx * sx + sy * sy + sz * sz) + 1e-6
        p[7], p[8], p[9] = sx / sl, sy / sl, sz / sl
    end
    local cr, cg, cb = col and col[1] or 255, col and col[2] or 255, col and col[3] or 255
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, n - 1)
    for i = 1, n - 1 do
        local p, q = pts[i], pts[i + 1]
        local u0, u1 = p[6] / ku + ou, q[6] / ku + ou
        for c = 1, 4 do
            local r = (c == 1 or c == 4) and p or q
            local s_ = (c == 1 or c == 2) and -1 or 1
            local u = (c == 1 or c == 4) and u0 or u1
            local w = r[4]
            VT:SetUnpacked(r[1] + r[7] * w * s_, r[2] + r[8] * w * s_, r[3] + r[9] * w * s_)
            mesh.Position(VT)
            mesh.TexCoord(0, u, s_ < 0 and 0 or 1)
            local k = Cl(r[5] * a)
            mesh.Color(cr * k, cg * k, cb * k, 255)
            mesh.AdvanceVertex()
        end
    end
    mesh.End()
end
S.RubanCamera = RubanCamera

-- TRAIT VIVANT : base = liste de { x, y, z, demi-largeur, alpha } (courbe de depart) ; o : amp (u), lam (longueur d'onde, u le long),
-- vit (vitesse de la vague), ph (phase), queue (1 : la queue est au debut de la liste), t
local VIV = {}
function S.TraitVivant(base, cam, a, o)
    local n = #base
    if n < 2 or a <= 0.01 then return end
    o = o or {}
    local t = o.t or CurTime()
    local ph = o.ph or 0
    local amp, vit = o.amp or 4, o.vit or 7
    local L = 0
    for i = 1, n do
        local p = base[i]
        if i > 1 then
            local q = base[i - 1]
            L = L + sqrt((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2 + (p[3] - q[3]) ^ 2)
        end
        VIVQ[i] = L
    end
    local lam = o.lam or max(L / 2.2, 20)
    for i = 1, n do
        local p = base[i]
        local u = (i - 1) / (n - 1)
        local q0, q1 = base[max(i - 1, 1)], base[min(i + 1, n)]
        local tx, ty, tz = q1[1] - q0[1], q1[2] - q0[2], q1[3] - q0[3]
        local tl = sqrt(tx * tx + ty * ty + tz * tz) + 1e-6
        tx, ty, tz = tx / tl, ty / tl, tz / tl
        -- normales d'ondulation : N (horizontale si possible) et B (tordue)
        local nx, ny, nz = ty, -tx, 0
        local nl = sqrt(nx * nx + ny * ny)
        if nl < 0.2 then nx, ny, nz, nl = 1, 0, 0, 1 end
        nx, ny = nx / nl, ny / nl
        local bx, by, bz = ty * nz - tz * ny, tz * nx - tx * nz, tx * ny - ty * nx
        local s = VIVQ[i]
        local env = 0.35 + 0.65 * sin(math.pi * u)
        local w1 = amp * env * Bruit1(s / lam * 6.283 - t * vit, ph)
        local w2 = amp * 0.7 * env * Bruit1(s / lam * 4.1 - t * vit * 0.8, ph + 2.1)
        local x = p[1] + nx * w1 + bx * w2
        local y = p[2] + ny * w1 + by * w2
        local z = p[3] + nz * w1 + bz * w2
        -- largeur : gonfle / s'amincit / se casse ; alpha qui varie ; queue qui s'effiloche (fragments)
        local qu = o.queue == 1 and (1 - u) or u
        local larg = p[4] * (0.55 + 0.45 * sin(s / lam * 9.4 + ph * 1.3 - t * 3)) * (0.75 + 0.25 * Bruit1(s * 0.11, ph + 4))
        local ero = S.Erosion(u, t * 0.9, ph, 0.15 + 0.75 * Lisse(0.45, 1, qu))
        local al = (p[5] or 1) * (0.6 + 0.4 * sin(s / lam * 5.1 + ph * 0.7 + t * 2)) * ero
        local v = VIV[i] or {}
        VIV[i] = v
        v[1], v[2], v[3], v[4], v[5] = x, y, z, max(larg, 0.6), al
    end
    for i = #VIV, n + 1, -1 do VIV[i] = nil end
    -- halo doux tres leger (2,2 x plus large) puis le coup de pinceau (menthe clair a coeur blanc, additif)
    for i = 1, n do VIV[i][4] = VIV[i][4] * 2.2 end
    RubanCamera(VIV, cam, M("fv_brume"), a * 0.22, 60, -t * 0.4, o.col_halo or { 150, 255, 205 })
    for i = 1, n do VIV[i][4] = VIV[i][4] / 2.2 end
    RubanCamera(VIV, cam, M("fv_pinceau"), a, o.ku or 70, (o.ou or 0) - t * (o.def or 1.6) + ph, o.col or { 225, 255, 238 })
end

-- arc vivant (remplace S.TraitArc de s4) : meme signature
function S.TraitArc(cx, cy, cz, e1, e2, r, a0, span, ep, al, cam, n, dz)
    if al <= 0.01 then return end
    n = max(n or 14, 14)
    dz = dz or 0
    local pts = S.PtsListe("cl_rendu:1146")
    local ph = (a0 * 3.7 + r * 0.13) % 6.283
    local courb = 0.18 * Bruit1(ph * 2, ph)                       -- courbure propre a chaque trait
    for j = 0, n do
        local u = j / n
        local an = a0 + span * u
        local rr = r * (1 + courb * (u - 0.5) ^ 2 * 4 - courb * 0.3)
        local c, s_ = cos(an) * rr, sin(an) * rr
        local k = sin(math.pi * u) ^ 1.1
        S.Pt(pts, cx + e1.x * c + e2.x * s_, cy + e1.y * c + e2.y * s_, cz + e1.z * c + e2.z * s_ + dz * (u - 0.5),
            (0.7 + ep * 1.8) * k + 0.25, 0.35 + 0.65 * k)
    end
    S.TraitVivant(pts, cam, al, { amp = 2.5 + r * 0.05, ph = ph, queue = span > 0 and 1 or 0, vit = 8 })
end

-- volutes montantes (remplace S.TraitsVerticaux) : serpentent en S et en spirale, menthe clair, moitie moins nombreuses (appel)
function S.TraitsVerticaux(cx, cy, z0, t, n, R, hmax, graine, al, cam)
    if al <= 0.01 then return end
    n = max(1, math.ceil(n * 0.5))
    for j = 1, n do
        local gj = graine * 17 + j
        local per = 0.8 + 0.45 * S.H(gj, 1)
        local x_ = (t + S.H(gj, 2) * per) / per
        local m, ph = floor(x_), x_ % 1
        local an0 = S.H(gj, m + 3) * 6.283
        local r0 = R * (0.2 + 0.8 * S.H(gj, m + 4) ^ 0.7)
        local L = (50 + 150 * S.H(gj, m + 5)) * Lisse(0, 0.3, ph)
        local zb = z0 + hmax * 0.5 * ph * (0.4 + 0.6 * S.H(gj, m + 6))
        local tw = (S.H(gj, 8) - 0.5) * 2.4                           -- spirale
        local sa = 10 + 14 * S.H(gj, 9)                              -- amplitude du S
        local pts = {}
        for i = 0, 15 do
            local u = i / 15
            local an = an0 + tw * u + 0.6 * ph
            local rr = r0 + sa * sin(u * 6.283 * 0.9 + ph * 4 + j)
            local k = sin(math.pi * u) ^ 0.9
            pts[#pts + 1] = { cx + cos(an) * rr, cy + sin(an) * rr, zb + L * u, 0.4 + 1.6 * k, 0.3 + 0.7 * k }
        end
        S.TraitVivant(pts, cam, al * sin(math.pi * ph) ^ 0.7 * 0.8, { amp = 3, ph = j * 1.7, queue = 1, vit = 6, col = { 200, 255, 228 } })
    end
end

-- rubans de brume ondulants tres transparents (remplacent les piliers rectilignes)
function S.Pilier(x, y, z0, r, h, a, cam, t)
    if a <= 0.01 then return end
    t = t or CurTime()
    local pts = {}
    local ph = (x * 0.01 + y * 0.013) % 6.283
    for i = 0, 16 do
        local u = i / 16
        local ox = 14 * sin(u * 5.5 + t * 1.6 + ph) + 6 * sin(u * 13 - t * 2.3)
        local oy = 14 * cos(u * 4.7 + t * 1.3 + ph)
        pts[#pts + 1] = { x + ox, y + oy, z0 + h * u, r * (0.8 + 0.35 * sin(u * 7 + t + ph)), Lisse(0, 0.2, u) * Lisse(1, 0.6, u) }
    end
    RubanCamera(pts, cam, M("fv_brume"), a * 0.6, 120, -t * 0.25, { 170, 255, 215 })
end

-- ================================================================== DISTORSION DE L'AIR LOCALISEE (Refract, normales qui defilent)
-- Dessinee AVANT les effets translucides (PostDrawOpaqueRenderables) : le decor ondule derriere le vent, les corps des lames / rubans
-- (translucides, dessines apres) ne sont pas deformes. Pas de flou ($bluramount 0) : la distorsion DEFORME. Chaque entite pose sa
-- liste de rubans S.DIST[ent] = { k = intensite 0..1, rubans = { { pts... }, ... } } a chaque image.
S.DIST = S.DIST or {}
local MAT_ONDES
hook.Add("PostDrawOpaqueRenderables", "ArkFutonYU_Distorsion", function(prof, ciel, ciel3d)
    if ciel3d or (ciel and render.GetRenderTarget()) then return end
    local now = CurTime()
    local deja = false
    for e, d in pairs(S.DIST) do
        if not IsValid(e) or now - d.t > 0.25 then S.DIST[e] = nil elseif d.k > 0.01 then
            if not deja then
                render.UpdateRefractTexture()
                MAT_ONDES = MAT_ONDES or Material("slayn/arkaia/arkaia_futon/yu/fv_ondes")
                deja = true
            end
            MAT_ONDES:SetFloat("$refractamount", (d.amt or 0.01) * d.k)      -- s5k2 : moderee (s5k1 0,028 : bots deformes)
            local cam = EyePos()
            for _, pts in ipairs(d.rubans) do RubanCamera(pts, cam, MAT_ONDES, 1, pts.ku or 120, 0) end
        end
    end
    for _, im in ipairs(S.Impacts or {}) do
        local ti = now - im.t0
        if ti < 0.5 then
            if not deja then render.UpdateRefractTexture() MAT_ONDES = MAT_ONDES or Material("slayn/arkaia/arkaia_futon/yu/fv_ondes") deja = true end
            MAT_ONDES:SetFloat("$refractamount", 0.008 * (1 - ti / 0.5))
            local rr = 30 + 140 * Lisse(0, 0.45, ti)
            local pts = { ku = 140 }
            for k = 0, 24 do
                local an = k / 24 * 6.283
                pts[#pts + 1] = { im.p.x + cos(an) * rr, im.p.y + sin(an) * rr, im.p.z - 20, 34, 1 }
            end
            RubanCamera(pts, EyePos(), MAT_ONDES, 1, 140, 0)
        end
    end
end)

-- aide : ruban de distorsion le long d'une courbe (liste de points x, y, z) avec une demi-largeur w
function S.RubanDistorsion(liste, w)
    local pts = { ku = 150 }
    local n = #liste
    for i = 1, n do
        local p = liste[i]
        local u = (i - 1) / max(n - 1, 1)
        pts[i] = { p[1], p[2], p[3], (p[4] or w) * (0.4 + 0.6 * sin(math.pi * u) ^ 0.5), 1 }
    end
    return pts
end


-- ================================================================== s6 : MOINS DE CHOSES, VITESSE, FORCE
-- A. nettoyage : plus de plumes / feuilles / points flottants / mottes / debris aspires ; cercle au sol = un seul anneau simple
function S.Flotteurs() end
function S.Soulever() end
function S.Debris() end
function S.CercleSol(cx, cy, z, R, a, rot, cam)
    if a <= 0.01 then return end
    S.Anneau(cx, cy, z, R - 3, R + 3, a * 0.8, 64)
end

-- C. secousses de camera (lues par le cadrage du banc : ARK_FUTON_YU.Secousse())
S.SEC = S.SEC or {}
S.SEC_CONT = S.SEC_CONT or {}
function S.Secouer(amp, dur) S.SEC[#S.SEC + 1] = { t0 = CurTime(), amp = amp, dur = dur } end
function S.Secousse()
    local now = CurTime()
    local a = 0
    for i = #S.SEC, 1, -1 do
        local s_ = S.SEC[i]
        local u = (now - s_.t0) / s_.dur
        if u > 1 then table.remove(S.SEC, i) elseif u >= 0 then a = a + s_.amp * (1 - u) ^ 2 end
    end
    for e, c in pairs(S.SEC_CONT) do
        if not IsValid(e) or now - c.t > 0.2 then S.SEC_CONT[e] = nil else a = a + c.amp end
    end
    if a <= 0.01 then return Vector(0, 0, 0) end
    return Vector(sin(now * 61) * 0.6 + sin(now * 37 + 1) * 0.4, cos(now * 53) * 0.6 + sin(now * 29 + 2) * 0.4, sin(now * 47 + 3) * 0.7) * a
end

-- B. TRAIT DE VITESSE facon anime : droit, etire dans le sens du mouvement, tete nette, queue qui s'amincit
local PVI = {}
function S.Vitesse(x, y, z, dx, dy, dz, L, w, al, cam)
    if al <= 0.01 or L < 2 then return end
    for i = 0, 5 do
        local u = i / 5
        local p = PVI[i + 1] or {}
        PVI[i + 1] = p
        p[1], p[2], p[3] = x + dx * L * u, y + dy * L * u, z + dz * L * u
        p[4] = w * (u < 0.12 and Lisse(0, 0.12, u) or (1 - 0.85 * u)) + 0.3
        p[5] = 1 - 0.85 * u
    end
    RubanCamera(PVI, cam, M("fv_pinceau"), al, 400, CurTime() * 3, { 215, 255, 235 })
end

-- arc de vitesse horizontal (tornade) : tete en a0, queue en arriere de « span » (flou de mouvement dessine)
function S.ArcVitesse(cx, cy, cz, r, a0, span, w, al, cam)
    if al <= 0.01 or span < 0.05 then return end
    local pts = {}
    for i = 0, 16 do
        local u = i / 16
        local an = a0 - span * u
        pts[#pts + 1] = { cx + cos(an) * r, cy + sin(an) * r, cz, w * (u < 0.1 and Lisse(0, 0.1, u) or (1 - 0.8 * u)) + 0.3, 1 - 0.8 * u }
    end
    RubanCamera(pts, cam, M("fv_pinceau"), al, 300, CurTime() * 4, { 215, 255, 235 })
end

-- marque au sol (ruban a plat, vert d'eau fonce translucide) le long de pts { x, y, z, demi-largeur, alpha }
function S.RubanSol(pts, a, col)
    local n = #pts
    if n < 2 or a <= 0.01 then return end
    render.SetMaterial(M("fv_voile"))
    mesh.Begin(MATERIAL_QUADS, n - 1)
    for i = 1, n - 1 do
        for c = 1, 4 do
            local idx = (c == 1 or c == 4) and i or i + 1
            local p = pts[idx]
            local q0, q1 = pts[max(idx - 1, 1)], pts[min(idx + 1, n)]
            local tx, ty = q1[1] - q0[1], q1[2] - q0[2]
            local tl = sqrt(tx * tx + ty * ty) + 1e-6
            local nx, ny = -ty / tl, tx / tl
            local s_ = (c == 1 or c == 2) and -1 or 1
            VT:SetUnpacked(p[1] + nx * p[4] * s_, p[2] + ny * p[4] * s_, p[3])
            mesh.Position(VT)
            mesh.TexCoord(0, 0.5, 0.5)
            mesh.Color(col[1], col[2], col[3], 255 * Cl(p[5] * a))
            mesh.AdvanceVertex()
        end
    end
    mesh.End()
end

-- onde de choc au sol : anneau rapide + herbe / poussiere couchees vers l'exterieur (traits radiaux au sol)
function S.OndeChoc(cx, cy, z, t, R, a, cam, graine)
    if a <= 0.01 then return end
    local u = Lisse(0, 0.3, t)
    S.Anneau(cx, cy, z + 1.5, 15 + R * u, 24 + R * 1.07 * u, 0.85 * a * (1 - Lisse(0.12, 0.45, t)), 64)
    local ar = a * (1 - Lisse(0.1, 0.4, t))
    for k = 1, 14 do
        local an = (k + S.H(graine or 1, k) * 0.6) / 14 * 6.283
        local r0 = 20 + R * 0.9 * u
        local L = 22 + 40 * S.H(graine or 1, k + 20)
        S.Vitesse(cx + cos(an) * r0, cy + sin(an) * r0, z + 2, cos(an), sin(an), 0, L, 1.6, ar, cam)
    end
end

