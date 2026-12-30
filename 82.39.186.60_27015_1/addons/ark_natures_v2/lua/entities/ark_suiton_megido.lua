-- oink.industries
-- lua source: addons/ark_natures_v2/lua/entities/ark_suiton_megido.lua
-- Suiton (Arkaia) : MEGIDO, rang S (s4, 23/11/2026). Une entite par lancer.
-- s4, a partir de s3c (mecanique de l'anime : lentilles -> billes -> boules -> sphere -> tete ; D:\ss_suiton\_travail\megido\ANALYSE_MEGIDO_ANIME.md).
-- Toshi (mots exacts) : « ce qui est à retoucher, c'est au début de la technique, comment ça se forme. … faut directement que les boules se
-- forment automatiquement au-dessus. T'as pas besoin de faire monter de l'eau toi-même. … qu'ils apparaissent directement tous au-dessus avec
-- une formation de la boule d'eau … plein de partout. Que ça soit un peu plus spectaculaire, avec un peu plus de puissance sur les tirs, que ça
-- en envoie plein d'un coup, faut pas que ça en envoie un sur une seule personne. … ça en envoie de partout sans s'arrêter. Faut pas que ce
-- soit des salves, mais … mitraillette. … et que ce soit vraiment grand la zone. … Améliorer aussi les bruits. »
-- Sauvegardes : D:\ss_suiton\_travail\megido\_sauvegardes_s4 (s3c), _sauvegardes_s3, _sauvegardes_s2.
-- Deroule (s apres les signes) :
--   0,05 -> 1,25  FORMATION EN L'AIR, partout : 24 lentilles-disques (grille 6 x 4 en quinconce, ~7 000 x 5 300 u, 2 200-3 000 u) et ~170
--                 boules d'eau (1 300-2 100 u) naissent en cascade rapide (du centre vers le bord) : gouttelettes + brume qui convergent en
--                 spirale, sphere qui gonfle en tremblotant (tension de surface), eclat cyan + petite gerbe quand elle se stabilise ;
--                 billes focales qui pendent sous les lentilles ; plus AUCUN filet d'eau qui monte du lanceur ;
--   1,5           une petite sphere nait a cote de la tete de chaque cible ;
--   1,8 -> 5,4    MITRAILLETTE : tir continu et dense (~105 traits/s) de partout : bille -> boule -> sphere -> tete (4 traits par cible) et
--                 bille -> boule -> sol (260 traits qui criblent toute la zone) ; traits plus epais et plus lumineux (coeur blanc, halo
--                 cyan, trainee), impacts marques (gicle d'eau et d'ecume, petite onde, trou mouille au sol) ; les cibles tressautent puis
--                 s'effondrent (serveur) ;
--   5,5 -> 6,9    les lentilles et les boules se defont en bruine, la lumiere revient.

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Megido (Suiton)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

ARK_SUITON = ARK_SUITON or {}
local E = ARK_SUITON
local Z = Vector(0, 0, 1)

E.MEGIDO = {
    R = 1700,                -- u : rayon de la zone de tir (s3c : 1 000 ; ~2,9 x la surface)
    max_cibles = 30,
    COLS = 6, ROWS = 4, DX = 1250, DY = 1400,
    H_MIN = 2200, H_MAX = 3000,
    LR = 225, LH = 75,
    BILLE_R = 14, BILLE_D = 180,
    N_BOULES = 170, BOULE_H0 = 1300, BOULE_H1 = 2100,
    SPHERE_R = 9, SPH_COTE = 45, SPH_HAUT = 25,
    T_FORME0 = 0.05, T_FORME1 = 1.25, D_CONV = 0.32, D_GONFLE = 0.3,
    T_SPHERE = 1.5,
    T_FEU0 = 1.8, T_FEU1 = 5.4, TIRS_CIBLE = 4, TIRS_SOL = 260,
    -- 06/12 (Slayn : impacts et reactions de la victime jusqu'a la fin de la rafale) : en plus des TIRS_CIBLE traits qui blessent
    -- (instants et degats inchanges), un trait d'impact SANS degats toutes les ~PAS_IMPACT s jusqu'a T_FEU1 (E.MegidoTirsCible)
    PAS_IMPACT = 0.3,
    -- s6 (« toutes les boules d'eau qui tirent … à balle ») : CHAQUE emetteur (24 billes de lentille + 170 boules) tire ses propres aiguilles
    -- vers le bas : 3 tirs/s par lentille, 2,4 par boule = ~480 traits/s pendant 3,6 s (~1 730) ; affichage plafonne
    CAD_LENT = 3.0, CAD_BOULE = 2.4, MAX_TRAITS = 230, MAX_IMPACTS = 120, PENTE = 0.22,      -- s7 : plafonds abaisses (cout pc8)
    T_DISSOUT = 5.5, FIN = 6.9, VIE = 7.4,
    VIE_TRAIT = 0.1,         -- s6 : 0,1 s (s5 : 0,12 ; s4 : 0,28)
}
local MG = E.MEGIDO

local function Hs(i, k)
    local x = math.sin(i * 12.9898 + k * 78.233) * 43758.5453
    return x - math.floor(x)
end
local function Lisse(a, b, x)
    local t = math.Clamp((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)
end
local function Sortie(x)
    local c1 = 1.5
    return 1 + (c1 + 1) * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

-- plan deterministe (serveur et client) : lentilles, boules, tirs au sol
function E.MegidoPlan(sol, dep, graine)
    local P = { sol = sol, dep = dep, graine = graine, lentilles = {}, boules = {}, sol_tirs = {} }
    local fx, fy = sol.x - dep.x, sol.y - dep.y
    local fl = math.sqrt(fx * fx + fy * fy)
    if fl < 1 then fx, fy, fl = 1, 0, 1 end
    fx, fy = fx / fl, fy / fl
    local rx, ry = fy, -fx
    P.fx, P.fy, P.rx, P.ry = fx, fy, rx, ry
    local demi = math.sqrt(((MG.COLS - 1) * MG.DX / 2) ^ 2 + ((MG.ROWS - 1) * MG.DY / 2) ^ 2)
    local n = 0
    for row = 0, MG.ROWS - 1 do
        for col = 0, MG.COLS - 1 do
            n = n + 1
            local s = graine * 0.001 + n
            local lx = (col - (MG.COLS - 1) / 2 + ((row % 2 == 1) and 0.5 or 0) - 0.25) * MG.DX
            local ly = (row - (MG.ROWS - 1) / 2) * MG.DY
            local L = { i = n }
            L.x = sol.x + rx * lx + fx * ly + (Hs(s, 1) - 0.5) * 150
            L.y = sol.y + ry * lx + fy * ly + (Hs(s, 2) - 0.5) * 150
            L.z = sol.z + MG.H_MIN + (MG.H_MAX - MG.H_MIN) * Hs(s, 3)
            local rn = math.sqrt(lx * lx + ly * ly) / demi
            L.tf = MG.T_FORME0 + 0.35 + 0.55 * rn + 0.15 * Hs(s, 4)          -- fin de la convergence (la lentille gonfle ensuite)
            L.rot = (Hs(s, 5) - 0.5) * 0.5
            L.uv = Hs(s, 6)
            L.bz = L.z - MG.LH - MG.BILLE_D
            P.lentilles[n] = L
        end
    end
    local W, H = MG.COLS * MG.DX * 0.55, MG.ROWS * MG.DY * 0.55
    for i = 1, MG.N_BOULES do
        local s = graine * 0.001 + 1000 + i
        -- grille irreguliere (jitter) : tres espacees, partout
        local u, v = Hs(s, 1) * 2 - 1, Hs(s, 2) * 2 - 1
        local lx, ly = u * W, v * H
        local B = { i = i }
        B.x = sol.x + rx * lx + fx * ly
        B.y = sol.y + ry * lx + fy * ly
        B.z = sol.z + MG.BOULE_H0 + (MG.BOULE_H1 - MG.BOULE_H0) * Hs(s, 3)
        B.r = 15 + 10 * Hs(s, 4)
        local rn = math.sqrt(u * u + v * v) / 1.414
        B.tf = MG.T_FORME0 + MG.D_CONV + 0.7 * rn + 0.2 * Hs(s, 5)
        B.ph = 2 * math.pi * Hs(s, 6)
        B.ax, B.ay = math.cos(B.ph), math.sin(B.ph)                     -- axe du tremblement
        P.boules[i] = B
    end
    -- tirs au sol : criblent toute la zone pendant la mitraillette
    for i = 1, MG.TIRS_SOL do
        local s = graine * 0.001 + 5000 + i
        local r, a = MG.R * math.sqrt(Hs(s, 1)), 2 * math.pi * Hs(s, 2)
        local gx, gy = sol.x + math.cos(a) * r, sol.y + math.sin(a) * r
        local tr = util.TraceLine({ start = Vector(gx, gy, sol.z + 600), endpos = Vector(gx, gy, sol.z - 1500), mask = MASK_SOLID_BRUSHONLY })
        P.sol_tirs[i] = { ts = MG.T_FEU0 + (MG.T_FEU1 - MG.T_FEU0) * Hs(s, 3), x = gx, y = gy, z = tr.Hit and tr.HitPos.z or sol.z,
            lent = 1 + math.floor(Hs(s, 4) * #P.lentilles) % #P.lentilles, boule = 1 + math.floor(Hs(s, 5) * MG.N_BOULES) % MG.N_BOULES }
    end
    table.sort(P.sol_tirs, function(a, b) return a.ts < b.ts end)
    -- s6 : EMETTEURS = billes des lentilles + toutes les boules ; chacun tire droit vers le sol sous lui (pente <= PENTE, ~12 deg)
    P.emet = {}
    for _, L in ipairs(P.lentilles) do P.emet[#P.emet + 1] = { x = L.x, y = L.y, z = L.bz, r = MG.BILLE_R, lent = L, cad = MG.CAD_LENT, tirs = {} } end
    for _, B in ipairs(P.boules) do P.emet[#P.emet + 1] = { x = B.x, y = B.y, z = B.z, r = B.r, boule = B, cad = MG.CAD_BOULE, tirs = {} } end
    P.tirs_e = {}
    local D = MG.T_FEU1 - MG.T_FEU0
    for ie, em in ipairs(P.emet) do
        local tr = util.TraceLine({ start = Vector(em.x, em.y, em.z - 50), endpos = Vector(em.x, em.y, sol.z - 3000), mask = MASK_SOLID_BRUSHONLY })
        local gz = tr.Hit and tr.HitPos.z or sol.z
        em.gz = gz
        local n = math.floor(D * em.cad)
        for k = 0, n - 1 do
            local s = graine * 0.001 + 9000 + ie * 37 + k
            local ts = MG.T_FEU0 + (k + 0.15 + 0.7 * Hs(s, 1)) / n * D
            local rr, a = MG.PENTE * (em.z - gz) * math.sqrt(Hs(s, 2)), 2 * math.pi * Hs(s, 3)
            local T = { ts = ts, e = ie, x = em.x + math.cos(a) * rr, y = em.y + math.sin(a) * rr, z = gz, s = ie * 100 + k }
            P.tirs_e[#P.tirs_e + 1] = T
            em.tirs[#em.tirs + 1] = ts
        end
    end
    table.sort(P.tirs_e, function(a, b) return a.ts < b.ts end)
    return P
end

-- tirs sur la cible de rang k : TIRS_CIBLE traits qui blessent (la 1re cible commence la premiere ; instants inchanges), puis (06/12)
-- des traits d'impact SANS degats (degats = false) toutes les ~PAS_IMPACT s jusqu'a T_FEU1 : avant, la 1re cible ne recevait plus
-- rien apres 2,43 s alors que la rafale dure jusqu'a 5,4 s
function E.MegidoTirsCible(P, k, n)
    local L = {}
    local s0 = P.graine * 0.001 + 700 + k * 13
    for j = 1, MG.TIRS_CIBLE do
        local s = s0 + j
        local ts = MG.T_FEU0 + 0.08 + (MG.T_FEU1 - MG.T_FEU0 - 0.5) * ((j - 1 + Hs(s, 1)) / MG.TIRS_CIBLE) ^ 1.25
        if k == 1 then ts = MG.T_FEU0 + 0.12 + 0.17 * (j - 1) end            -- gros plan : rafale rapide sur la 1re cible
        L[j] = { ts = ts, lent = 1 + math.floor(Hs(s, 2) * #P.lentilles) % #P.lentilles, boule = 1 + math.floor(Hs(s, 3) * MG.N_BOULES) % MG.N_BOULES,
            dernier = j == MG.TIRS_CIBLE, degats = true }
    end
    local ts, i = MG.T_FEU0 + 0.12, 0
    while true do
        i = i + 1
        ts = ts + math.max(MG.PAS_IMPACT, 0.1) * (0.75 + 0.5 * Hs(s0 + 0.5 + i, 4))
        if ts > MG.T_FEU1 - 0.1 then break end
        local libre = true
        for j = 1, MG.TIRS_CIBLE do if math.abs(L[j].ts - ts) < 0.12 then libre = false end end
        if libre then L[#L + 1] = { ts = ts, degats = false } end
    end
    table.sort(L, function(a, b) return a.ts < b.ts end)
    return L, Hs(s0, 9) < 0.5 and 1 or -1
end

function E.MegidoTete(e)
    if not IsValid(e) then return nil end
    local b = e.LookupBone and e:LookupBone("ValveBiped.Bip01_Head1")
    if b then
        local p = e:GetBonePosition(b)
        if p and p ~= vector_origin then return p + Z * 3 end
    end
    return e:EyePos()
end

function E.MegidoSphere(e, h, cote)
    local y = IsValid(e) and e:EyeAngles().y or 0
    local a = math.rad(y + 90 * cote)
    return Vector(h.x + math.cos(a) * MG.SPH_COTE, h.y + math.sin(a) * MG.SPH_COTE, h.z + MG.SPH_HAUT)
end

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Int", 0, "Graine")
    self:NetworkVar("Vector", 0, "Sol")
    self:NetworkVar("Vector", 1, "Depart")
end

function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

function ENT:Plan()
    if self.P then return self.P end
    if (self:GetGraine() or 0) <= 0 then return nil end
    self.P = E.MegidoPlan(self:GetSol(), self:GetDepart(), self:GetGraine())
    return self.P
end

function ENT:Cibles()
    local s = self:GetNWString("MegidoCibles", "")
    if s ~= self.CiblesTxt then
        self.CiblesTxt = s
        local L = {}
        for idx in string.gmatch(s, "%d+") do L[#L + 1] = Entity(tonumber(idx)) end
        self.CiblesL = L
    end
    return self.CiblesL or {}
end

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/hunter/plates/plate.mdl")
        self:DrawShadow(false)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:SetNotSolid(true)
        self:NextThink(CurTime())
    end

    function E.Megido(o)
        local e = ents.Create("ark_suiton_megido")
        if not IsValid(e) then return nil end
        e:SetPos(o.sol + Z * MG.H_MIN)
        e.Lanceur = o.lanceur
        e:Spawn()
        e:Activate()
        e:SetT0(CurTime())
        e:SetSol(o.sol)
        e:SetDepart(o.depart)
        e:SetGraine(o.graine)
        e:Plan()
        return e
    end

    function ENT:PoserCibles(L)
        local t = {}
        for _, e in ipairs(L) do t[#t + 1] = tostring(e:EntIndex()) end
        self:SetNWString("MegidoCibles", table.concat(t, ","))
    end

    function ENT:Think()
        if CurTime() - self:GetT0() > MG.VIE then self:Remove() return end
        self:NextThink(CurTime() + 0.1)
        return true
    end
    return
end

-- ============================================================= client
local DOSR = "slayn/arkaia/arkaia_storm/suiton_requin/arkaia_storm_suiton_requin_"
local DOSM = "slayn/arkaia/arkaia_storm/suiton_miroir/arkaia_storm_suiton_miroir_"
local MATS = {}
local function Mat(n)
    if not MATS[n] then
        MATS[n] = Material(({
            voile = DOSR .. "pc8_voile", halo = DOSR .. "pc8_halo", flaque = DOSR .. "pc8_flaque", ronds = DOSR .. "pc8_ronds",
            pinceau_a = DOSM .. "pc8_pinceau_a", pinceau_b = DOSM .. "pc8_pinceau_b", ecume = DOSR .. "ecume_filets",
            reflet3d = "slayn/arkaia/arkaia_storm/suiton_prison/arkaia_storm_suiton_prison_bulle_reflet3d",
        })[n])
    end
    return MATS[n]
end

-- 06/12 (passe 3, Slayn : « encore un petit peu de lag… la rang S Suiton ») : plus de Vector tampon pour les sommets,
-- mesh.Position(x, y, z) recoit les nombres (meme valeur flottante, un appel C de moins par sommet sur cinq ; 50 000 a 140 000
-- sommets par image pendant la rafale).
local COUR = {}                 -- s7 : couronnes d'impact a dessiner (lot)
local HALO = { 40, 210, 255 }
-- 05/12 (optimisation) : gouttelettes { x, y, z, r, dx, dy, dz, k, a, mode } et brume { x, y, z, r, a } prises dans une reserve de
-- tables reutilisees d'une image a l'autre (au lieu de ~1 000 tables neuves par image) ; ENT:DrawTranslucent remet la reserve a zero
-- au debut de chaque image. Memes valeurs, meme ordre.
local GTL, VAP, GRES, BRES = {}, {}, {}, {}
local GN, BN = 0, 0
local function Goutte(L, x, y, z, r, dx, dy, dz, k, a, mode)
    GN = GN + 1
    local g = GRES[GN]
    if not g then g = {} GRES[GN] = g end
    g[1], g[2], g[3], g[4], g[5], g[6], g[7], g[8], g[9], g[10], g[11] = x, y, z, r, dx, dy, dz, k, a, mode, nil
    L[#L + 1] = g
end
local function Brume(L, x, y, z, r, a)
    BN = BN + 1
    local p = BRES[BN]
    if not p then p = {} BRES[BN] = p end
    p[1], p[2], p[3], p[4], p[5] = x, y, z, r, a
    L[#L + 1] = p
end

-- ------------------------------------------------------------------ spheres maillees (grilles unitaires, partagees = instanciees)
local function Grille(nl, nb)
    local S = { X = {}, Y = {}, Z = {}, U = {}, V = {}, Q = {}, QX = {}, QY = {}, QZ = {} }
    for j = 0, nb do
        local lat = -math.pi / 2 + math.pi * j / nb
        for i = 0, nl do
            local lon = 2 * math.pi * i / nl
            local id = j * (nl + 1) + i + 1
            S.X[id], S.Y[id], S.Z[id] = math.cos(lat) * math.cos(lon), math.cos(lat) * math.sin(lon), math.sin(lat)
            S.U[id], S.V[id] = i / nl, 1 - j / nb
        end
    end
    for j = 0, nb - 1 do
        for i = 0, nl - 1 do
            local a = j * (nl + 1) + i + 1
            local q = { a, a + 1, a + nl + 2, a + nl + 1 }
            S.Q[#S.Q + 1] = q
            local x, y, z = 0, 0, 0
            for _, v in ipairs(q) do x, y, z = x + S.X[v], y + S.Y[v], z + S.Z[v] end
            local l = math.sqrt(x * x + y * y + z * z) + 1e-6
            local nq = #S.Q
            S.QX[nq], S.QY[nq], S.QZ[nq] = x / l, y / l, z / l
        end
    end
    S.nv = (nb + 1) * (nl + 1)
    S.nl = nl                         -- 09/12 : quads par bande de latitude (bandes de triangles, voir SuiteBandes)
    return S
end
local G_BULLE = Grille(11, 8)         -- bulles devant les cibles (vues de pres) ; armee : 14 x 10 -> 11 x 8
local G_BOULE = Grille(8, 6)          -- boules de la plaque (petites, nombreuses)
local G_MINI = Grille(6, 4)           -- gouttelettes, pluie, embruns

-- 05/12 (optimisation, Slayn : « plus aucune technique ne doit lag ») : VUE de l'image, calculee une fois par image en scalaires.
-- Cone de rejet PRUDENT (contient tout l'ecran) : axe = EyeAngles():Forward(), demi-angle atan(c * tan(fov/2)), c >= 2 (couvre
-- le 16:9 et le 21:9 dans les deux conventions du fov, elargi au coin de l'ecran s'il est encore plus large). Un objet n'est saute que
-- si sa sphere englobante est ENTIEREMENT hors du cone : rien de ce qui touche l'ecran n'est retire.
-- Focale (pixels) pour le niveau de detail : convention du fov qui donne la plus GRANDE taille a l'ecran (prudence).
-- En plus du cone, une PYRAMIDE prudente (plans de EyeAngles():Right() / Up(), roulis compris) : demi-ouverture horizontale c tan(fov/2)
-- (c >= 2, comme le cone), verticale tan(fov/2) x max(1, H/W) ; elle contient l'ecran dans les deux conventions du fov (fov
-- horizontal reel : tan verticale = tan(fov/2) H/W ; fov 4:3 de Source : 0,75 tan(fov/2)). Une sphere entierement hors du cone OU
-- entierement au-dela d'un plan de la pyramide ne touche aucun pixel.
local VU = { x = 0, y = 0, z = 0, fx = 1, fy = 0, fz = 0, ca = -1, sa = 0, foc = 1e9, P = {} }
for i = 1, 4 do VU.P[i] = { 0, 0, 0 } end
local function PreparerVue(cam)
    local fov = 90
    local ok, vs = pcall(render.GetViewSetup)
    if not (ok and istable(vs)) then vs = {} end
    if tonumber(vs.fov) and vs.fov > 1 and vs.fov < 179 then fov = vs.fov end
    local ang = EyeAngles()
    local f, r, u = ang:Forward(), ang:Right(), ang:Up()
    local tf = math.tan(math.rad(fov / 2))
    local W, H = ScrW(), ScrH()
    if tonumber(vs.width) and tonumber(vs.height) and vs.width > 0 and vs.height > 0 then W, H = vs.width, vs.height end
    W, H = math.max(W, 1), math.max(H, 1)
    local asp = W / H
    local c = math.max(2, math.sqrt(1 + 1 / (asp * asp)), 0.75 * math.sqrt(asp * asp + 1))
    local al = math.atan(c * tf)
    VU.x, VU.y, VU.z = cam.x, cam.y, cam.z
    VU.fx, VU.fy, VU.fz = f.x, f.y, f.z
    VU.ca, VU.sa = math.cos(al), math.sin(al)
    VU.foc = H * 0.5 / (tf * math.min(H / W, 0.75))
    -- plans lateraux : normale unitaire n = (t F -+ cote) / sqrt(1 + t^2), interieur si n . (p - camera) >= 0
    local th, tv = c * tf, tf * math.max(1, H / W)
    local kh, kv = 1 / math.sqrt(1 + th * th), 1 / math.sqrt(1 + tv * tv)
    local P = VU.P
    P[1][1], P[1][2], P[1][3] = (th * f.x - r.x) * kh, (th * f.y - r.y) * kh, (th * f.z - r.z) * kh
    P[2][1], P[2][2], P[2][3] = (th * f.x + r.x) * kh, (th * f.y + r.y) * kh, (th * f.z + r.z) * kh
    P[3][1], P[3][2], P[3][3] = (tv * f.x - u.x) * kv, (tv * f.y - u.y) * kv, (tv * f.z - u.z) * kv
    P[4][1], P[4][2], P[4][3] = (tv * f.x + u.x) * kv, (tv * f.y + u.y) * kv, (tv * f.z + u.z) * kv
end
-- vrai si la sphere (centre, rayon R) ne touche pas l'ecran : entierement hors du cone (angle(axe, centre) > demi-angle + asin(R / d))
-- ou entierement au-dela d'un plan de la pyramide
local function Hors(cx, cy, cz, R)
    local dx, dy, dz = cx - VU.x, cy - VU.y, cz - VU.z
    local d2 = dx * dx + dy * dy + dz * dz
    if d2 <= R * R then return false end
    if dx * VU.fx + dy * VU.fy + dz * VU.fz < VU.ca * math.sqrt(d2 - R * R) - VU.sa * R then return true end
    local P = VU.P
    for i = 1, 4 do
        local p = P[i]
        if dx * p[1] + dy * p[2] + dz * p[3] < -R then return true end
    end
    return false
end
-- taille a l'ecran (px) d'une sphere de rayon R : majorant du demi grand axe de son image, f R d / (z^2 - R^2) (z = profondeur)
local function TaillePx(cx, cy, cz, R)
    local dx, dy, dz = cx - VU.x, cy - VU.y, cz - VU.z
    local z = dx * VU.fx + dy * VU.fy + dz * VU.fz
    if z <= R then return math.huge end
    return VU.foc * R * math.sqrt(dx * dx + dy * dy + dz * dz) / (z * z - R * R)
end
-- grille selon la taille a l'ecran : >= 12 px grille d'origine ; 5-12 px un cran plus grossiere (11x8 -> 8x6, 8x6 -> 6x4) ;
-- < 5 px la plus petite grille (6x4). Memes couleurs et Fresnel calcules par sommet.
local LOD_PX, LOD_PX2 = 12, 5
local BULLE_PX = 20                   -- bulle de moins de BULLE_PX px (rayon) : sprite / BullePetite (voir Bulle) ; 09/12 : variable (SeuilsLod)
local DEMI = false                    -- 09/12 : /fps ultra extreme, une gouttelette sur deux et un halo d'impact sur deux (SeuilsLod)
local function GrilleLod(S, p)
    if not (p < LOD_PX) then return S end                  -- (une taille NaN garde aussi la grille d'origine)
    if S == G_BULLE and not (p < LOD_PX2) then return G_BOULE end
    return G_MINI
end

local TX, TY, TZ, FR = {}, {}, {}, {}
local function Placer(S, cx, cy, cz, r, dx, dy, dz, k, cam)
    local vx, vy, vz = cam.x - cx, cam.y - cy, cam.z - cz
    local vl = math.sqrt(vx * vx + vy * vy + vz * vz) + 1e-3
    vx, vy, vz = vx / vl, vy / vl, vz / vl
    local kq = 1 / math.sqrt(k)
    for v = 1, S.nv do
        local nx, ny, nz = S.X[v], S.Y[v], S.Z[v]
        local par = nx * dx + ny * dy + nz * dz
        TX[v] = cx + r * ((nx - par * dx) * kq + par * dx * k)
        TY[v] = cy + r * ((ny - par * dy) * kq + par * dy * k)
        TZ[v] = cz + r * ((nz - par * dz) * kq + par * dz * k)
        FR[v] = 1 - math.abs(nx * vx + ny * vy + nz * vz)
    end
    return vx, vy, vz, vl
end

local VIS = {}
local function Visibles(S, face, vx, vy, vz)
    local n = 0
    for q = 1, #S.Q do
        local d = S.QX[q] * vx + S.QY[q] * vy + S.QZ[q] * vz
        if face == 0 or (face > 0 and d >= 0) or (face < 0 and d < 0) then n = n + 1 VIS[n] = q end
    end
    return n
end
local function NbVisibles(S, face, vx, vy, vz)
    local n = 0
    for q = 1, #S.Q do
        local d = S.QX[q] * vx + S.QY[q] * vy + S.QZ[q] * vz
        if face == 0 or (face > 0 and d >= 0) or (face < 0 and d < 0) then n = n + 1 end
    end
    return n
end
-- direction sphere -> camera, calcul IDENTIQUE a Placer (memes quads visibles au comptage et au dessin)
local function DirCam(cx, cy, cz, cam)
    local vx, vy, vz = cam.x - cx, cam.y - cy, cam.z - cz
    local vl = math.sqrt(vx * vx + vy * vy + vz * vz) + 1e-3
    return vx / vl, vy / vl, vz / vl
end
-- modes : 1 fond, 2 volutes (UV), 3 devant (corps pc8), 6 halo (bord), 9 vapeur, 10 ecume (liseré), 11 embrun blanc a bord cyan
-- Quads : les n quads visibles (VIS) d'une sphere placee, SANS mesh.Begin/End (un lot MATERIAL_QUADS les entoure : gouttes, brume)
local Quads, Sommets

-- 09/12 (Slayn : « même quand je la lance tout seul … je perds environ 20 FPS ») : BANDES DE TRIANGLES. Les quads visibles d'une
-- grille partent par suites de quads voisins d'une meme bande de latitude en MATERIAL_TRIANGLE_STRIP au lieu de MATERIAL_QUADS :
-- sommets haut_i, bas_i, haut_i+1, bas_i+1, ... -> triangles (haut_i, bas_i, haut_i+1) et (bas_i, haut_i+1, bas_i+1), exactement les
-- 2 triangles (s0, s1, s2) et (s0, s2, s3) que le moteur tire du quad (bas_i, bas_i+1, haut_i+1, haut_i) : meme diagonale, memes
-- sommets (memes calculs), quads dans le meme ordre -> meme image. 2 sommets par quad au lieu de 4, plus 2 par suite : le 1er et le
-- dernier sommet de chaque suite sont repetes (triangles degeneres, sans pixel, qui raccordent les suites d'un meme mesh.Begin ;
-- materiaux $nocull : l'orientation alternee des triangles d'une bande ne change rien). Banc GMod : 127 ns par sommet envoye.
-- Preuve hors jeu triangle par triangle (2 scenarios x 5 cameras, toute la vie de l'effet).
-- Repli : console `ark_megido_bandes2 0` (ou ARK_MEGIDO_BANDES = false) = quads d'origine (MATERIAL_QUADS), relu a chaque image.
local CV_BND = CreateClientConVar("ark_megido_bandes2", "1", true, false, "Megido : bandes de triangles (0 = quads d'origine)")   -- 09/12 : renommee ; 1 par defaut (meme image, preuve triangle par triangle), les carres venaient des sprites
local BANDES = true
local SEQ, SEQ2 = {}, {}
-- ajoute a L (apres ns) la suite des sommets, en bandes, des n quads visibles (VIS, ordre croissant) de S ; rend le nouveau ns
local function SuiteBandes(S, n, L, ns)
    local nl = S.nl
    local m = 1
    while m <= n do
        local q0 = VIS[m]
        local j = math.floor((q0 - 1) / nl)
        local der = (j + 1) * nl                   -- dernier quad de la bande j
        local m1 = m
        while m1 < n and VIS[m1 + 1] == VIS[m1] + 1 and VIS[m1 + 1] <= der do m1 = m1 + 1 end
        local i0 = q0 - 1 - j * nl                 -- 1re colonne
        local i1 = i0 + (m1 - m) + 1               -- derniere colonne de sommets
        local bas = j * (nl + 1) + 1               -- sommet (j, 0)
        local haut = bas + nl + 1                  -- sommet (j + 1, 0)
        ns = ns + 1 L[ns] = haut + i0
        for c = i0, i1 do
            L[ns + 1], L[ns + 2] = haut + c, bas + c
            ns = ns + 2
        end
        ns = ns + 1 L[ns] = bas + i1
        m = m1 + 1
    end
    return ns
end
local function Emettre(S, face, mode, a, cx, cy, cz, ech, vx, vy, vz, ou, ov)
    local n = Visibles(S, face, vx, vy, vz)
    if n == 0 then return end
    if not BANDES then
        mesh.Begin(MATERIAL_QUADS, n)
        Quads(S, n, mode, a, cx, cy, cz, ech, ou, ov)
        mesh.End()
        return
    end
    local ns = SuiteBandes(S, n, SEQ, 0)
    mesh.Begin(MATERIAL_TRIANGLE_STRIP, ns - 2)
    Sommets(S, SEQ, ns, mode, a, cx, cy, cz, ech, ou, ov)
    mesh.End()
end
-- les ns sommets de la liste L (indices de la grille S placee) : memes calculs, par sommet, que Quads
Sommets = function(S, L, ns, mode, a, cx, cy, cz, ech, ou, ov)
    for k = 1, ns do
        local v = L[k]
        if ech ~= 1 then mesh.Position(cx + (TX[v] - cx) * ech, cy + (TY[v] - cy) * ech, cz + (TZ[v] - cz) * ech)
        else mesh.Position(TX[v], TY[v], TZ[v]) end
        local f = FR[v]
        if mode == 1 then
            local mm = f ^ 1.6
            mesh.TexCoord(0, 0.5, 0.5)
            mesh.Color(22 + 40 * mm, 130 + 60 * mm, 210 + 30 * mm, 255 * math.min(0.55 + 0.4 * f * f, 0.95) * a * 0.6)
        elseif mode == 3 then
            local mm = f ^ 1.6
            mesh.TexCoord(0, 0.5, 0.5)
            mesh.Color(28 + 74 * mm, 172 + 74 * mm, 236 + 19 * mm, 255 * math.min(0.55 + 0.4 * f * f, 0.95) * a)
        elseif mode == 2 then
            mesh.TexCoord(0, S.U[v] + ou, S.V[v] * 0.98 + 0.01 + ov)
            mesh.Color(255, 255, 255, 255 * a)
        elseif mode == 6 then
            local h = f ^ 4 * a
            mesh.TexCoord(0, 0.5, 0.5)
            mesh.Color(HALO[1] * h, HALO[2] * h, HALO[3] * h, 255)
        elseif mode == 9 then
            mesh.TexCoord(0, 0.5, 0.5)
            mesh.Color(246, 251, 255, 255 * a * (0.25 + 0.75 * (1 - f) ^ 0.7))
        elseif mode == 10 then
            mesh.TexCoord(0, S.U[v] * 2 + ou, S.V[v] + ov)
            mesh.Color(245, 252, 255, 255 * math.min(a * (0.2 + 1.1 * f ^ 1.5), 1))
        elseif mode == 11 then
            local mm = f ^ 2
            mesh.TexCoord(0, 0.5, 0.5)
            mesh.Color(245 - 115 * mm, 252 - 22 * mm, 255, 255 * math.min(a * (0.95 - 0.25 * mm), 1))
        end
        mesh.AdvanceVertex()
    end
end
Quads = function(S, n, mode, a, cx, cy, cz, ech, ou, ov)
    for m = 1, n do
        local q = S.Q[VIS[m]]
        for c = 1, 4 do
            local v = q[c]
            if ech ~= 1 then mesh.Position(cx + (TX[v] - cx) * ech, cy + (TY[v] - cy) * ech, cz + (TZ[v] - cz) * ech)
            else mesh.Position(TX[v], TY[v], TZ[v]) end
            local f = FR[v]
            if mode == 1 then
                local mm = f ^ 1.6
                mesh.TexCoord(0, 0.5, 0.5)
                mesh.Color(22 + 40 * mm, 130 + 60 * mm, 210 + 30 * mm, 255 * math.min(0.55 + 0.4 * f * f, 0.95) * a * 0.6)
            elseif mode == 3 then
                local mm = f ^ 1.6
                mesh.TexCoord(0, 0.5, 0.5)
                mesh.Color(28 + 74 * mm, 172 + 74 * mm, 236 + 19 * mm, 255 * math.min(0.55 + 0.4 * f * f, 0.95) * a)
            elseif mode == 2 then
                mesh.TexCoord(0, S.U[v] + ou, S.V[v] * 0.98 + 0.01 + ov)
                mesh.Color(255, 255, 255, 255 * a)
            elseif mode == 6 then
                local h = f ^ 4 * a
                mesh.TexCoord(0, 0.5, 0.5)
                mesh.Color(HALO[1] * h, HALO[2] * h, HALO[3] * h, 255)
            elseif mode == 9 then
                mesh.TexCoord(0, 0.5, 0.5)
                mesh.Color(246, 251, 255, 255 * a * (0.25 + 0.75 * (1 - f) ^ 0.7))
            elseif mode == 10 then
                mesh.TexCoord(0, S.U[v] * 2 + ou, S.V[v] + ov)
                mesh.Color(245, 252, 255, 255 * math.min(a * (0.2 + 1.1 * f ^ 1.5), 1))
            elseif mode == 11 then
                local mm = f ^ 2
                mesh.TexCoord(0, 0.5, 0.5)
                mesh.Color(245 - 115 * mm, 252 - 22 * mm, 255, 255 * math.min(a * (0.95 - 0.25 * mm), 1))
            end
            mesh.AdvanceVertex()
        end
    end
end

-- 05/12 (optimisation, Slayn : « plus aucune technique ne doit lag ») : LOT = les spheres CONSECUTIVES d'un meme materiau
-- dans un seul mesh.Begin (<= LOT_MAX quads). Memes quads, meme ordre : image identique ; un appel de dessin au lieu d'un
-- par gouttelette (700 a 1 200 gouttelettes par image avant).
-- Sel(x, p1) -> S, face, cx, cy, cz (rien = sphere sautee) ; Dess(x, cam, p1) = Placer + Visibles + Quads de la sphere.
-- Plafond : 6 indices par quad, tampon d'indices du moteur limite a 32 768 -> 5 461 quads au plus (7 000 gelait le jeu au banc,
-- « too many indices for index buffer (40320>32768) »).
local LOT_MAX = 5000
local function Lot(L, Sel, Dess, cam, p1)
    local nL, i = #L, 1
    while i <= nL do
        local tot, j = 0, i
        while j <= nL do
            local S, face, cx, cy, cz = Sel(L[j], p1)
            if S then
                local n = NbVisibles(S, face, DirCam(cx, cy, cz, cam))
                if tot > 0 and tot + n > LOT_MAX then break end
                tot = tot + n
            end
            j = j + 1
        end
        if tot > 0 then
            mesh.Begin(MATERIAL_QUADS, tot)
            for k = i, j - 1 do Dess(L[k], cam, p1) end
            mesh.End()
        end
        i = j
    end
end

-- reflet pc8 (petit, cyan clair, pose sur la surface face a une lumiere fixe du monde)
local LU = Vector(0.3, 0.2, 1):GetNormalized()
local function Reflet(x, y, z, r, a, cam)
    local c = Vector(x, y, z)
    local h = LU + (cam - c):GetNormalized()
    h:Normalize()
    local tl = r * 0.32
    render.DrawQuadEasy(c + h * (r * 1.01), h, tl, tl * 0.55, Color(190, 245, 255, math.floor(math.Clamp(230 * a, 0, 255))), 0)
end

-- boules de la plaque (par lots : corps, halo, liseré d'ecume a la naissance, reflet) ; liste : { x, y, z, r, a, ecume, uv, d2 }
local function DessinerBoules(L, cam, t)
    local n = #L
    if n == 0 then return end
    local f_px = ScrW() * 0.5 / math.tan(math.rad(45))
    render.SetMaterial(Mat("voile"))
    for i = 1, n do
        local b = L[i]
        local vx, vy, vz = Placer(G_BOULE, b[1], b[2], b[3], b[4], 0, 0, 1, 1, cam)
        Emettre(G_BOULE, 1, 3, b[5], b[1], b[2], b[3], 1, vx, vy, vz)
    end
    render.SetMaterial(Mat("pinceau_a"))
    for i = 1, n do
        local b = L[i]
        if b[4] * f_px / math.sqrt(b[8]) > 9 then
            local vx, vy, vz = Placer(G_BOULE, b[1], b[2], b[3], b[4], 0, 0, 1, 1, cam)
            Emettre(G_BOULE, 1, 2, b[5], b[1], b[2], b[3], 1.005, vx, vy, vz, b[7] + 0.03 * t, 0)
        end
    end
    render.SetMaterial(Mat("halo"))
    for i = 1, n do
        local b = L[i]
        local vx, vy, vz = Placer(G_BOULE, b[1], b[2], b[3], b[4], 0, 0, 1, 1, cam)
        Emettre(G_BOULE, 1, 6, b[5] * 1.3, b[1], b[2], b[3], 1.07, vx, vy, vz)
    end
    render.SetMaterial(Mat("ecume"))
    for i = 1, n do
        local b = L[i]
        if b[6] > 0.02 then
            local vx, vy, vz = Placer(G_BOULE, b[1], b[2], b[3], b[4], 0, 0, 1, 1, cam)
            Emettre(G_BOULE, 1, 10, b[6] * b[5], b[1], b[2], b[3], 1.012, vx, vy, vz, b[7] * 2 + 0.3 * t, 0.2 * t)
        end
    end
    render.SetMaterial(Mat("reflet3d"))
    for i = 1, n do
        local b = L[i]
        if b[4] * f_px / math.sqrt(b[8]) > 5 then Reflet(b[1], b[2], b[3], b[4], b[5], cam) end
    end
end

-- petite bulle (< 20 px a l'ecran) maillee : corps + volutes + halo + reflet (rendu d'origine, aussi le repli des sprites)
local function BullePetite(x, y, z, r, dx, dy, dz, k, a, uv, t, px, m, cam)
    -- 05/12 (optimisation) : niveau de detail, grille de la plaque (8 x 6) -> 6 x 4 sous 12 px a l'ecran (coque de halo 1,06 comprise)
    local G = GrilleLod(G_BOULE, TaillePx(x, y, z, r * m * 1.06))
    local vx, vy, vz = Placer(G, x, y, z, r, dx, dy, dz, k, cam)
    render.SetMaterial(Mat("voile"))     Emettre(G, 1, 3, a, x, y, z, 1, vx, vy, vz)
    render.SetMaterial(Mat("pinceau_a")) Emettre(G, 1, 2, a, x, y, z, 1.005, vx, vy, vz, uv - 0.04 * t, 0)
    render.SetMaterial(Mat("halo"))      Emettre(G, 1, 6, a * 1.6, x, y, z, 1.06, vx, vy, vz)     -- s7 : bord plus lumineux
    if px > 5 then render.SetMaterial(Mat("reflet3d")) Reflet(x, y, z, r, a, cam) end
end

-- ------------------------------------------------------------------ PETITES BULLES EN SPRITES (07/12 soir, FPS des techniques)
-- Slayn : « on peut clairement retravailler … faire en sorte que visuellement, on voit plein de petites bulles, telles comme une
-- particule, mais qu'en réalité … ce soit autrement, pour vraiment optimiser la technique ».
-- Une bulle de REFERENCE est cuite a chaque image (et a chaque orientation de vue) avec le code d'origine (Placer / Emettre / Reflet,
-- grille de la plaque 8 x 6, memes couleurs, meme Fresnel), dans 2 textures par niveau :
--   C = toutes les passes (voile, volutes, halo, reflet) dans leur melange d'origine, sur fond NOIR : la lumiere que la bulle ajoute ;
--   O = les passes translucides seules (voile, volutes, reflet), en (0, 1 - alpha) sur fond BLANC (= transmittance T du fond), puis
--       inversee par un quad blanc en (1 - destination, 0) : O = 1 - T, l'opacite.
-- Chaque petite bulle (< 20 px, chemin LOD de Bulle : boules, billes, spheres des cibles) devient alors, en lots pour TOUTES les bulles
-- de la section : un sprite qui multiplie le fond par (1 - a O) (melange ZERO, 1 - couleur source), (s'il y a du brouillard) un sprite
-- additif couleur du brouillard x f x a O, et un sprite additif a C. Resultat : fond x T + C, ce que donnent les passes maillees d'une
-- bulle seule (a = 1) ; fondu de la bulle lineaire en a. Aucun canal alpha cuit (piege de la base commune « cuire une texture avec
-- alpha » : OverrideBlend pendant la cuisson met l'alpha a 1 ; ici l'alpha n'est jamais lu). Methode : Natures V2.
-- Cuisson sans brouillard, a l'echelle de tonemap 1, profondeur ignoree (cible sans profondeur, IgnoreZ, aucune ecriture). Dans la
-- scene : sprite d'opacite et sprite de brouillard sans brouillard ni tonemap (comme le moteur : le brouillard ne touche pas la
-- transmittance, et sa couleur n'est pas tonemappee), sprite C avec le brouillard (vers le noir, additif) et le tonemap de la scene.
-- Facteur de brouillard par bulle : celui du moteur (profondeur, min(densite max, (z - debut) / (fin - debut)), sature).
-- NIVEAUX (comme des mipmaps, textures sans mips) : cellules de 16 px (1 phase des volutes) sous 5 px de rayon, 32 px (2 phases) sous
-- 10 px, 64 px (4 phases) au-dela : la texture n'est jamais reduite de plus de ~2,6 fois (pas de scintillement des volutes) ni
-- agrandie (sprite de 2,5 x le rayon). Seuls les niveaux utilises a l'image sont cuits.
-- 3 lots par niveau utilise au lieu de 3 a 4 appels de dessin par bulle (~170 boules) ; 8 a 12 sommets par bulle au lieu de ~150 a 300.
-- Repli : console `ark_megido_sprites2 0` (ou ARK_MEGIDO_SPRITES = false) = rendu d'origine ; une erreur de cuisson = rendu d'origine.
-- Les eclats des sections 1 a 3 passent au lot halo (HaloNoter / HaloVider, memes quads) apres les sprites de leur section.
local IMP = { etat = nil }       -- etat : nil = pas encore cree, true = pret, false = indisponible (rendu d'origine)
local IMP_ON = false             -- sprites actifs pour l'image en cours (pose au debut de DrawTranslucent)
local IMP_FOV, IMP_R = 10, 100   -- vue de la reference (deg) ; rayon de la bulle de reference
local IMP_RB = 1.25              -- demi-cote du sprite / rayon : coque de halo 1,06 ; reflet a 1,01 r + demi-diagonale 0,18 r = 1,19 r
local IMP_NIV = {                -- cel = cellule (px) ; ph = phases des volutes (cellules d'une texture 2 x 2) ; px = rayon max (exclu)
    { cel = 16, ph = 1, px = 5 },
    { cel = 32, ph = 2, px = 10 },
    { cel = 64, ph = 4, px = math.huge },
}
for _, nv in ipairs(IMP_NIV) do nv.liste, nv.n = {}, 0 end
local VEC_UN = Vector(1, 1, 1)
local CV_SPR = CreateClientConVar("ark_megido_sprites2", "0", true, false, "Megido : petites bulles en sprites (0 = rendu d'origine)")   -- 09/12 : renommee (carres sur le ciel)
local function ImpCreer()
    -- 0x230C = TEXTUREFLAGS_CLAMPS | CLAMPT | NOMIP | NOLOD | EIGHTBITALPHA ; BGRA8888 ; sans profondeur (fiche de la base commune)
    local function Cible(n, cote)
        return GetRenderTargetEx(n, cote, cote, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0x230C, 0, IMAGE_FORMAT_BGRA8888)
    end
    local function Matiere(n, rt)
        local m = CreateMaterial(n, "UnlitGeneric", { ["$basetexture"] = rt:GetName(), ["$additive"] = "1", ["$vertexcolor"] = "1",
            ["$nocull"] = "1" })
        m:SetTexture("$basetexture", rt)
        return m
    end
    for _, nv in ipairs(IMP_NIV) do
        nv.rtC, nv.rtO = Cible("ark_megido_spr_c" .. nv.cel, 2 * nv.cel), Cible("ark_megido_spr_o" .. nv.cel, 2 * nv.cel)
        nv.matC, nv.matO = Matiere("ark_megido_spr_c" .. nv.cel .. "_m", nv.rtC), Matiere("ark_megido_spr_o" .. nv.cel .. "_m", nv.rtO)
    end
end
local function ImpActif()
    if ARK_MEGIDO_SPRITES == false or IMP.etat == false or not CV_SPR:GetBool() then return false end
    if IMP.etat == nil then
        local ok, err = pcall(ImpCreer)
        IMP.etat = ok
        if not ok then print("[ark_megido] sprites indisponibles, rendu d'origine : " .. tostring(err)) end
    end
    return IMP.etat
end
-- une cellule de la cuisson (dans son cam.Start3D) : o = faux -> C (melanges d'origine) ; o = vrai -> O (transmittance puis inversion)
local function ImpCellule(o, cp, vx, vy, vz, ou, R, U)
    if o then render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD) end
    render.SetMaterial(Mat("voile"))     Emettre(G_BOULE, 1, 3, 1, 0, 0, 0, 1, vx, vy, vz)
    render.SetMaterial(Mat("pinceau_a")) Emettre(G_BOULE, 1, 2, 1, 0, 0, 0, 1.005, vx, vy, vz, ou, 0)
    if not o then render.SetMaterial(Mat("halo")) Emettre(G_BOULE, 1, 6, 1.6, 0, 0, 0, 1.06, vx, vy, vz) end
    render.SetMaterial(Mat("reflet3d"))  Reflet(0, 0, 0, IMP_R, 1, cp)
    if not o then return end
    -- inversion : quad blanc qui couvre la cellule, (1 - destination) x blanc + 0
    render.OverrideBlend(true, BLEND_ONE_MINUS_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
    render.SetColorMaterial()
    local E = IMP_R * IMP_RB * 1.3
    mesh.Begin(MATERIAL_QUADS, 1)
    for i = 1, 4 do
        local su, sv = (i == 1 or i == 4) and -E or E, i <= 2 and E or -E
        mesh.Position(R.x * su + U.x * sv, R.y * su + U.y * sv, R.z * su + U.z * sv)
        mesh.TexCoord(0, 0, 0)
        mesh.Color(255, 255, 255, 255)
        mesh.AdvanceVertex()
    end
    mesh.End()
end
-- cuit la bulle de reference (centre 0, rayon IMP_R, vue dans l'orientation de la camera) dans C et O du niveau nv ; false si erreur
local function ImpCuire(nv, ang)
    local f, R, U = ang:Forward(), ang:Right(), ang:Up()
    local D = IMP_R * IMP_RB / math.tan(math.rad(IMP_FOV / 2))
    local cp = Vector(-f.x * D, -f.y * D, -f.z * D)
    local vx, vy, vz = Placer(G_BOULE, 0, 0, 0, IMP_R, 0, 0, 1, 1, cp)
    local tt = CurTime() % 25                                     -- volutes : 0,04 x 25 = 1 tour de texture, raccord exact
    local tm = render.GetToneMappingScaleLinear()
    local fog = render.GetFogMode()
    render.SetToneMappingScaleLinear(VEC_UN)
    render.FogMode(MATERIAL_FOG_NONE)
    render.OverrideDepthEnable(true, false)
    local ok, err = true, nil
    local cel = nv.cel
    for passe = 1, 2 do
        local o = passe == 2
        render.PushRenderTarget(o and nv.rtO or nv.rtC)
        render.OverrideAlphaWriteEnable(true, true)
        if o then render.Clear(255, 255, 255, 255) else render.Clear(0, 0, 0, 0) end     -- couleur seule (cible sans profondeur)
        render.OverrideAlphaWriteEnable(false)
        for n = 0, nv.ph - 1 do
            cam.Start3D(cp, ang, IMP_FOV, (n % 2) * cel, math.floor(n / 2) * cel, cel, cel, D * 0.5, D * 1.5)
            cam.IgnoreZ(true)
            if ok then ok, err = pcall(ImpCellule, o, cp, vx, vy, vz, -0.04 * tt + n / nv.ph, R, U) end
            render.OverrideBlend(false)
            cam.IgnoreZ(false)
            cam.End3D()
        end
        render.PopRenderTarget()
    end
    render.OverrideDepthEnable(false)
    render.FogMode(fog)
    render.SetToneMappingScaleLinear(tm)
    if not ok then
        IMP.etat = false
        print("[ark_megido] sprites indisponibles, rendu d'origine : " .. tostring(err))
    end
    return ok
end
-- file des petites bulles de la section : x, y, z, r, dx, dy, dz, k, a, uv, t, px, m (13 nombres par bulle, tableau reutilise)
local IB, IBN, IMP_NC = {}, 0, 13
local function ImpNoter(x, y, z, r, dx, dy, dz, k, a, uv, t, px, m)
    local q = IBN * IMP_NC
    IB[q + 1], IB[q + 2], IB[q + 3], IB[q + 4], IB[q + 5], IB[q + 6], IB[q + 7] = x, y, z, r, dx, dy, dz
    IB[q + 8], IB[q + 9], IB[q + 10], IB[q + 11], IB[q + 12], IB[q + 13] = k, a, uv, t, px, m
    IBN = IBN + 1
end
-- sprite de la bulle q (niveau a ph phases) : axes de l'ecran (R droite, U haut, F avant) ; couleur (cr, cg, cb) ;
-- texel (0, 0) de la cellule = haut-gauche de la reference
local function ImpSprite(q, ph, Rx, Ry, Rz, Ux, Uy, Uz, Fx, Fy, Fz, cr, cg, cb)
    local x, y, z, r = IB[q + 1], IB[q + 2], IB[q + 3], IB[q + 4]
    local dx, dy, dz, k = IB[q + 5], IB[q + 6], IB[q + 7], IB[q + 8]
    -- etirement (k le long de d, 1 / sqrt k en travers, comme Placer) projete sur l'ecran : o' = o / sqrt k + (o . dp) (k - 1 / sqrt k) dp
    local kq = 1 / math.sqrt(k)
    local df = dx * Fx + dy * Fy + dz * Fz
    local qx, qy, qz = dx - df * Fx, dy - df * Fy, dz - df * Fz
    local e = k - kq
    local rd, ud = (Rx * qx + Ry * qy + Rz * qz) * e, (Ux * qx + Uy * qy + Uz * qz) * e
    local S = r * IMP_RB
    local Ax, Ay, Az = (Rx * kq + rd * qx) * S, (Ry * kq + rd * qy) * S, (Rz * kq + rd * qz) * S
    local Bx, By, Bz = (Ux * kq + ud * qx) * S, (Uy * kq + ud * qy) * S, (Uz * kq + ud * qz) * S
    -- phase des volutes propre a la bulle (cellule) : phases emboitees d'un niveau a l'autre (64 px : m = 0..3 ; 32 px : m // 2 ;
    -- 16 px : 0), une bulle qui change de niveau garde le decalage le plus proche
    local n = math.floor((math.floor(IB[q + 10] * 13.7) % 4) * ph / 4)
    local u0, v0 = (n % 2) * 0.5, math.floor(n / 2) * 0.5
    for i = 1, 4 do                                                -- haut-gauche, haut-droit, bas-droit, bas-gauche
        local su, sv = (i == 1 or i == 4) and -1 or 1, i <= 2 and 1 or -1
        mesh.Position(x + Ax * su + Bx * sv, y + Ay * su + By * sv, z + Az * su + Bz * sv)
        mesh.TexCoord(0, u0 + (su + 1) * 0.25, v0 + (1 - sv) * 0.25)
        mesh.Color(cr, cg, cb, 255)
        mesh.AdvanceVertex()
    end
end
-- lot (<= LOT_MAX quads par mesh.Begin) des bulles du niveau nv ; genre 1 = opacite / C (couleur a), 2 = brouillard (fc x f x a)
local function ImpLot(nv, genre, R, U, F, fr, fg, fb, fs, fe, fd, ex, ey, ez)
    local L, n, ph = nv.liste, nv.n, nv.ph
    local i = 0
    while i < n do
        local j = math.min(n, i + LOT_MAX)
        mesh.Begin(MATERIAL_QUADS, j - i)
        for kk = i + 1, j do
            local q = L[kk]
            local a = IB[q + 9]
            if genre == 2 then
                local z = (IB[q + 1] - ex) * F.x + (IB[q + 2] - ey) * F.y + (IB[q + 3] - ez) * F.z
                local f = math.min(fd, (z - fs) / (fe - fs))
                f = f < 0 and 0 or (f > 1 and 1 or f)
                ImpSprite(q, ph, R.x, R.y, R.z, U.x, U.y, U.z, F.x, F.y, F.z, fr * f * a, fg * f * a, fb * f * a)
            else
                ImpSprite(q, ph, R.x, R.y, R.z, U.x, U.y, U.z, F.x, F.y, F.z, 255 * a, 255 * a, 255 * a)
            end
        end
        mesh.End()
        i = j
    end
end
-- dessine les petites bulles notees depuis le dernier appel (cuisson des niveaux utilises si besoin, puis 3 lots par niveau), puis
-- vide la file
local function ImpVider(cam)
    local n = IBN
    IBN = 0
    if n == 0 then return end
    for _, nv in ipairs(IMP_NIV) do nv.n = 0 end
    for i = 0, n - 1 do                                    -- repartition par niveau (rayon a l'ecran)
        local q = i * IMP_NC
        local px = IB[q + 12]
        for _, nv in ipairs(IMP_NIV) do
            if px < nv.px then nv.n = nv.n + 1 nv.liste[nv.n] = q break end
        end
    end
    local ang = EyeAngles()
    local fn = FrameNumber()
    local ok = IMP.etat ~= false
    for _, nv in ipairs(IMP_NIV) do                        -- cuisson : une fois par image et par orientation, niveaux utilises seuls
        if ok and nv.n > 0 and (fn ~= nv.frame or ang.p ~= nv.p or ang.y ~= nv.y or ang.r ~= nv.r) then
            ok = ImpCuire(nv, ang)
            nv.frame, nv.p, nv.y, nv.r = fn, ang.p, ang.y, ang.r
        end
    end
    if not ok then                                         -- cuisson indisponible : chaque bulle en rendu d'origine
        for i = 0, n - 1 do
            local q = i * IMP_NC
            BullePetite(IB[q + 1], IB[q + 2], IB[q + 3], IB[q + 4], IB[q + 5], IB[q + 6], IB[q + 7], IB[q + 8], IB[q + 9], IB[q + 10],
                IB[q + 11], IB[q + 12], IB[q + 13], cam)
        end
        return
    end
    local R, U, F = ang:Right(), ang:Up(), ang:Forward()
    local fog = render.GetFogMode()
    local tm = render.GetToneMappingScaleLinear()
    -- 1. opacite : fond x (1 - a O), sans brouillard ni tonemap
    render.FogMode(MATERIAL_FOG_NONE)
    render.SetToneMappingScaleLinear(VEC_UN)
    render.OverrideBlend(true, BLEND_ZERO, BLEND_ONE_MINUS_SRC_COLOR, BLENDFUNC_ADD)
    for _, nv in ipairs(IMP_NIV) do
        if nv.n > 0 then render.SetMaterial(nv.matO) ImpLot(nv, 1, R, U, F) end
    end
    render.OverrideBlend(false)
    -- 2. brouillard lineaire de la scene : couleur du brouillard x f x a O (additif, sans brouillard ni tonemap, comme le moteur)
    if fog == MATERIAL_FOG_LINEAR then
        local fs, fe = render.GetFogDistances()
        local fd = render.GetFogMaxDensity()
        local fr, fg, fb = render.GetFogColor()
        fs, fe, fd, fr, fg, fb = tonumber(fs), tonumber(fe), tonumber(fd), tonumber(fr), tonumber(fg), tonumber(fb)
        if fs and fe and fd and fr and fg and fb and fd > 0 and fe > fs then
            for _, nv in ipairs(IMP_NIV) do
                if nv.n > 0 then render.SetMaterial(nv.matO) ImpLot(nv, 2, R, U, F, fr, fg, fb, fs, fe, fd, cam.x, cam.y, cam.z) end
            end
        end
    end
    -- 3. couleur C : additive, avec le brouillard (vers le noir) et le tonemap de la scene
    render.FogMode(fog)
    render.SetToneMappingScaleLinear(tm)
    for _, nv in ipairs(IMP_NIV) do
        if nv.n > 0 then render.SetMaterial(nv.matC) ImpLot(nv, 1, R, U, F) end
    end
end

-- bulle pc8 complete (vue de pres) : fond, volutes, corps, volutes, halo, liseré d'ecume, reflet
local function Bulle(x, y, z, r, dx, dy, dz, k, a, ecume, uv, t, cam)
    if a <= 0.003 or r <= 0.5 then return end
    -- 05/12 (optimisation) : bulle entierement hors du cone de vue = sautee. Rayon englobant : etirement (k, 1/sqrt k), coque de halo
    -- la plus large (1,13) et reflet (centre a 1,01 r + demi-diagonale 0,18 r) : r x m x 1,2.
    local m = math.max(k, 1 / math.sqrt(k))
    if Hors(x, y, z, r * m * 1.2) then return end
    -- 23/11 (armee de 20-30 cibles) : bulle LOINTAINE (< 14 px de rayon a l'ecran) = grille de la plaque, corps + volutes + halo + reflet
    local dcx, dcy, dcz = x - cam.x, y - cam.y, z - cam.z
    local px = r * ScrW() * 0.5 / math.tan(math.rad(45)) / (math.sqrt(dcx * dcx + dcy * dcy + dcz * dcz) + 1)
    if px < BULLE_PX then                    -- (20 px ; 40 en /fps ultra extreme, voir SeuilsLod)
        -- 07/12 soir : en SPRITE (file de la section, dessinee par ImpVider) ; sprites coupes = rendu d'origine (BullePetite)
        if IMP_ON then ImpNoter(x, y, z, r, dx, dy, dz, k, a, uv, t, px, m) return end
        BullePetite(x, y, z, r, dx, dy, dz, k, a, uv, t, px, m, cam)
        return
    end
    local vx, vy, vz = Placer(G_BULLE, x, y, z, r, dx, dy, dz, k, cam)
    render.SetMaterial(Mat("voile"))     Emettre(G_BULLE, -1, 1, a, x, y, z, 1, vx, vy, vz)
    render.SetMaterial(Mat("pinceau_a")) Emettre(G_BULLE, -1, 2, a * 0.6, x, y, z, 0.97, vx, vy, vz, uv + 0.02 * t, 0)
    render.SetMaterial(Mat("voile"))     Emettre(G_BULLE, 1, 3, a, x, y, z, 1, vx, vy, vz)
    render.SetMaterial(Mat("pinceau_a")) Emettre(G_BULLE, 1, 2, a, x, y, z, 1.004, vx, vy, vz, uv - 0.04 * t, 0.02 * t)
    render.SetMaterial(Mat("pinceau_b")) Emettre(G_BULLE, 1, 2, a, x, y, z, 1.006, vx, vy, vz, uv * 1.7 + 0.06 * t, 0)
    render.SetMaterial(Mat("halo"))                                                                -- s7 : 2e coque de halo
    local nh = Visibles(G_BULLE, 1, vx, vy, vz)
    if nh > 0 and not BANDES then                     -- 05/12 : les deux coques dans un seul mesh.Begin (meme ordre)
        mesh.Begin(MATERIAL_QUADS, nh * 2)
        Quads(G_BULLE, nh, 6, a * 1.5, x, y, z, 1.05)
        Quads(G_BULLE, nh, 6, a * 0.6, x, y, z, 1.13)
        mesh.End()
    elseif nh > 0 then
        local ns = SuiteBandes(G_BULLE, nh, SEQ, 0)   -- 09/12 : en bandes de triangles (voir SuiteBandes)
        mesh.Begin(MATERIAL_TRIANGLE_STRIP, 2 * ns - 2)
        Sommets(G_BULLE, SEQ, ns, 6, a * 1.5, x, y, z, 1.05)
        Sommets(G_BULLE, SEQ, ns, 6, a * 0.6, x, y, z, 1.13)
        mesh.End()
    end
    if ecume > 0.02 then render.SetMaterial(Mat("ecume")) Emettre(G_BULLE, 1, 10, ecume * a, x, y, z, 1.012, vx, vy, vz, uv * 2 + 0.4 * t, 0.3 * t) end
    render.SetMaterial(Mat("reflet3d"))
    Reflet(x, y, z, r, a, cam)
end

-- petites gouttes / embruns : liste { x, y, z, r, dx, dy, dz, k, a, mode (3 eau pc8 | 11 ecume blanche) }
-- lots (05/12) : passe 1 (halo = false) corps de toutes les gouttes ; passe 2 (halo = true) halo des gouttes d'eau (mode 3)
-- 05/12 (optimisation) : g[11] = goutte entierement hors du cone de vue (pose par Gouttelettes avant les lots) : sautee au compte
-- (Sel) comme au dessin (Dess), le compte du mesh.Begin reste exact.
-- 07/12 (optimisation, niveau de detail) : goutte de moins de GQ_PX px a l'ecran (rayon englobant, etirement compris) = UN quad face
-- camera (4 sommets) au lieu des ~12 quads de face de G_MINI (48 sommets), a chaque passe. 42 a 82 % des gouttes dessinees selon la
-- vue (mesure hors jeu, restes\gouttes_px.py). Le quad reprend ce que G_MINI donne EN MOYENNE a l'ecran (restes\mini_moyennes.py,
-- 120 vues, attributs interpoles par sommet comme le GPU) : meme aire (2,628 r^2 ; coque de halo 1,08 : 3,066 r^2), meme alpha
-- moyen et meme couleur ponderee par l'alpha (corps pc8 : 0,651 et 52, 196, 242 ; ecume : 0,887 et 217, 247, 255), meme f^4 moyen
-- du halo (0,141). Goutte etiree (k) : rectangle oriente sur l'etirement projete, demi-axes de l'ellipse projetee.
-- g[12] = 1 si la goutte passe en quad, 3 si elle passe en octogone, false sinon (pose par Gouttelettes, lu au compte et au dessin :
-- le compte du mesh.Begin reste exact).
-- 07/12 soir (FPS des techniques, Slayn : « megido fait encore lag de sur ») : goutte de GQ_PX a GO_PX px = OCTOGONE plat (3 quads,
-- 12 sommets par passe au lieu de ~48) : memes couleur, alpha et f^4 moyens que le quad, meme aire (octogone inscrit dans l'ellipse
-- de demi-axes h1, h2 x 2^(1/4) : 2 sqrt 2 a b = 4 h1 h2). Au-dela de ~6 px de diametre un carre uni se verrait (Natures V2) : un
-- octogone reste rond. Harnais hors jeu (5 cameras x 6 instants de la rafale, 30 cibles) : -18 % de sommets (8 px : -16 %).
local GQ_PX, GO_PX = 3, 10
-- 09/12 (pilote FPS ; Slayn 09/12 ~11:00 sur le mode /fps ultra : « les joueurs lorsqu'ils sont vraiment ultra, ça veut dire qu'ils
-- ont vraiment pas du tout un bon PC … je propose vraiment qu'on mette en place des choses pour eux … C'est vraiment de l'extrême pour
-- eux ») : chez un joueur en /fps ULTRA extreme (convar client ark_ultra_extreme = 1, ark_fpsboost, lue une fois par seconde) le
-- niveau de detail a l'ecran descend plus tot : grilles plus grossieres sous 30 / 12 px (au lieu de 12 / 5), gouttes en quad sous 5 px
-- et en octogone sous 25 px (au lieu de 3 / 10), bulles en sprites (ou petites bulles maillees) sous 40 px (au lieu de 20). Hors ultra :
-- seuils d'origine, image identique. Coupe-circuit : `ark_megido_lod_ultra 0` (ou ARK_MEGIDO_LOD_ULTRA = false).
-- 09/12 (pilote : « densité ÷ 2 sur les gouttelettes et sur les halos », jamais le SOL ni les couronnes) : en ultra (DEMI) chaque gerbe
-- garde ses gouttelettes d'indice impair (choix fixe par goutte : rien ne clignote ; le point blanc unique d'un impact reste) et chaque
-- impact ne garde qu'UN de ses deux halos selon la parite de son tir : eclat (tir pair) ou anneau (tir impair). Tout impact reste marque.
-- Coupe-circuit a part : `ark_megido_demi 0` (ou ARK_MEGIDO_DEMI = false).
local CV_DEMI = CreateClientConVar("ark_megido_demi", "1", true, false, "Megido : en /fps ultra extreme, une gouttelette sur deux et un halo d'impact sur deux (0 = toutes)")
local CV_LU = CreateClientConVar("ark_megido_lod_ultra", "1", true, false, "Megido : niveau de detail plus tot en /fps ultra extreme (0 = comme hors ultra)")
local ULT = { t = -10, v = false }
local function SeuilsLod()
    local u = false
    if ARK_MEGIDO_LOD_ULTRA ~= false and CV_LU:GetBool() then
        local now = RealTime()
        if now - ULT.t >= 1 or now < ULT.t then
            ULT.t = now
            local cv = GetConVar("ark_ultra_extreme")
            ULT.v = cv ~= nil and cv:GetBool()
        end
        u = ULT.v
    end
    if u then LOD_PX, LOD_PX2, BULLE_PX, GQ_PX, GO_PX = 30, 12, 40, 5, 25
    else LOD_PX, LOD_PX2, BULLE_PX, GQ_PX, GO_PX = 12, 5, 20, 3, 10 end
    DEMI = u and ARK_MEGIDO_DEMI ~= false and CV_DEMI:GetBool()
end
local G_QUAD = { Q = { 0 }, QX = { 0 }, QY = { 0 }, QZ = { 0 } }      -- un seul « quad visible » au compte du lot (face 0)
local G_OCT = { Q = { 0, 0, 0 }, QX = { 0, 0, 0 }, QY = { 0, 0, 0 }, QZ = { 0, 0, 0 } }      -- trois « quads visibles » (octogone)
local GQ_M, GQ_MH = math.sqrt(2.6284 / 4), math.sqrt(3.0664 / 4)
local OCT_K = 2 ^ 0.25
local OCT_C, OCT_S, OCT_I = {}, {}, { 1, 2, 3, 4, 4, 5, 8, 1, 5, 6, 7, 8 }      -- sommets 22,5 + 45 k deg ; quads 1234, 4581, 5678
for i = 1, 8 do
    local an = math.rad(22.5 + 45 * (i - 1))
    OCT_C[i], OCT_S[i] = math.cos(an), math.sin(an)
end
local function QuadGoutte(g, cam, halo, oct)
    local x, y, z, r, dx, dy, dz, k = g[1], g[2], g[3], g[4], g[5], g[6], g[7], g[8]
    local vx, vy, vz = DirCam(x, y, z, cam)
    local c = dx * vx + dy * vy + dz * vz
    local ex, ey, ez = dx - c * vx, dy - c * vy, dz - c * vz              -- etirement projete sur le plan de l'ecran
    local s2 = ex * ex + ey * ey + ez * ez
    if s2 < 1e-8 then                                                     -- etirement vers la camera : un axe quelconque du plan
        if math.abs(vz) < 0.9 then ex, ey, ez = vy, -vx, 0 else ex, ey, ez = 0, vz, -vy end
        s2 = 0
    end
    local el = math.sqrt(ex * ex + ey * ey + ez * ez)
    ex, ey, ez = ex / el, ey / el, ez / el
    local fx, fy, fz = vy * ez - vz * ey, vz * ex - vx * ez, vx * ey - vy * ex
    local kq = 1 / math.sqrt(k)
    local m = halo and GQ_MH or GQ_M
    local h1 = r * math.sqrt(k * k * s2 + kq * kq * (1 - s2)) * m
    local h2 = r * kq * m
    local cr, cg, cb, ca
    if halo then
        local h = 0.141 * g[9] * 1.2
        cr, cg, cb, ca = HALO[1] * h, HALO[2] * h, HALO[3] * h, 255
    elseif g[10] == 3 then
        cr, cg, cb, ca = 52, 196, 242, 255 * 0.651 * g[9]
    else
        cr, cg, cb, ca = 217, 247, 255, 255 * math.min(0.887 * g[9], 1)
    end
    if oct then                                                           -- meme sens de parcours que le rectangle (e, f)
        local a1, a2 = h1 * OCT_K, h2 * OCT_K
        for j = 1, 12 do
            local i = OCT_I[j]
            local u, w = OCT_C[i] * a1, OCT_S[i] * a2
            mesh.Position(x + ex * u + fx * w, y + ey * u + fy * w, z + ez * u + fz * w)
            mesh.TexCoord(0, 0.5, 0.5)
            mesh.Color(cr, cg, cb, ca)
            mesh.AdvanceVertex()
        end
        return
    end
    for i = 1, 4 do
        local s1 = (i == 1 or i == 4) and -1 or 1
        local s2b = i <= 2 and -1 or 1
        mesh.Position(x + ex * h1 * s1 + fx * h2 * s2b, y + ey * h1 * s1 + fy * h2 * s2b, z + ez * h1 * s1 + fz * h2 * s2b)
        mesh.TexCoord(0, 0.5, 0.5)
        mesh.Color(cr, cg, cb, ca)
        mesh.AdvanceVertex()
    end
end
local function SelGoutte(g, halo)
    if g[9] > 0.01 and (not halo or g[10] == 3) and not g[11] then
        if g[12] == 1 then return G_QUAD, 0, g[1], g[2], g[3] end
        if g[12] == 3 then return G_OCT, 0, g[1], g[2], g[3] end
        return G_MINI, 1, g[1], g[2], g[3]
    end
end
local function DessGoutte(g, cam, halo)
    if not (g[9] > 0.01 and (not halo or g[10] == 3) and not g[11]) then return end
    if g[12] == 1 then QuadGoutte(g, cam, halo) return end
    if g[12] == 3 then QuadGoutte(g, cam, halo, true) return end
    local vx, vy, vz = Placer(G_MINI, g[1], g[2], g[3], g[4], g[5], g[6], g[7], g[8], cam)
    local n = Visibles(G_MINI, 1, vx, vy, vz)
    if n == 0 then return end
    if halo then Quads(G_MINI, n, 6, g[9] * 1.2, g[1], g[2], g[3], 1.08)
    else Quads(G_MINI, n, g[10], g[9], g[1], g[2], g[3], 1) end
end
-- brume de condensation : liste { x, y, z, r, a } (lot, 05/12)
-- 05/12 (optimisation) : grille de la brume = nil si elle est entierement hors du cone de vue, sinon 11 x 8 reduite selon sa taille a
-- l'ecran (GrilleLod). Meme calcul au compte (Sel) et au dessin (Dess) : le compte du mesh.Begin reste exact.
local function GVapeur(p)
    if Hors(p[1], p[2], p[3], p[4]) then return nil end
    return GrilleLod(G_BULLE, TaillePx(p[1], p[2], p[3], p[4]))
end
local function SelVapeur(p)
    if p[5] > 0.005 then
        local G = GVapeur(p)
        if G then return G, 1, p[1], p[2], p[3] end
    end
end
local function DessVapeur(p, cam)
    if not (p[5] > 0.005) then return end
    local G = GVapeur(p)
    if not G then return end
    local vx, vy, vz = Placer(G, p[1], p[2], p[3], p[4], 0, 0, 1, 1, cam)
    local n = Visibles(G, 1, vx, vy, vz)
    if n > 0 then Quads(G, n, 9, p[5], p[1], p[2], p[3], 1) end
end
local function Gouttelettes(L, cam)
    if #L == 0 then return end
    for _, g in ipairs(L) do                              -- direction d'etirement unitaire ; s6 : taille bornee / fondu pres de la camera
        local dc = math.sqrt((cam.x - g[1]) ^ 2 + (cam.y - g[2]) ^ 2 + (cam.z - g[3]) ^ 2)
        g[4] = math.min(g[4], dc * 0.02 + 0.5)
        g[9] = g[9] * Lisse(40, 180, dc)
        local dl = math.sqrt(g[5] * g[5] + g[6] * g[6] + g[7] * g[7])
        if dl > 1e-4 then g[5], g[6], g[7] = g[5] / dl, g[6] / dl, g[7] / dl else g[5], g[6], g[7] = 0, 0, 1 end
        -- 05/12 (optimisation) : hors du cone ? (rayon englobant : etirement k ou 1/sqrt k, coque de halo 1,08)
        g[11] = Hors(g[1], g[2], g[3], g[4] * math.max(g[8], 1 / math.sqrt(g[8])) * 1.08)
        local px = TaillePx(g[1], g[2], g[3], g[4] * math.max(g[8], 1 / math.sqrt(g[8])))
        g[12] = px < GQ_PX and 1 or px < GO_PX and 3 or false              -- 07/12 : quad sous GQ_PX px, octogone sous GO_PX px
    end
    render.SetMaterial(Mat("voile"))
    Lot(L, SelGoutte, DessGoutte, cam, false)
    render.SetMaterial(Mat("halo"))
    Lot(L, SelGoutte, DessGoutte, cam, true)
end

local TUBE_S, TUBE_C = { 0, 1, 1, 0 }, { 0, 0, 1, 1 }       -- coins (s, 0), (s + 1, 0), (s + 1, 1), (s, 1) d'un segment de tube
-- tube d'EAU (jet haute pression) de A a B : coeur pc8 opaque (Fresnel lateral), gaine d'ecume blanche qui file, rayon r
local function TubeEau(ax, ay, az, bx, by, bz, r, a, t, cam)
    if a <= 0.003 then return end
    local dx, dy, dz = bx - ax, by - ay, bz - az
    local dl = math.sqrt(dx * dx + dy * dy + dz * dz)
    if dl < 1 then return end
    dx, dy, dz = dx / dl, dy / dl, dz / dl
    local ux, uy, uz = dy, -dx, 0
    local ul = math.sqrt(ux * ux + uy * uy)
    if ul < 1e-3 then ux, uy, uz, ul = 1, 0, 0, 1 end
    ux, uy = ux / ul, uy / ul
    local wx, wy, wz = dy * uz - dz * uy, dz * ux - dx * uz, dx * uy - dy * ux
    local mx, my, mz = (ax + bx) * 0.5, (ay + by) * 0.5, (az + bz) * 0.5
    local vx, vy, vz = cam.x - mx, cam.y - my, cam.z - mz
    local vl = math.sqrt(vx * vx + vy * vy + vz * vz) + 1e-3
    vx, vy, vz = vx / vl, vy / vl, vz / vl
    local NS = 8
    for passe = 1, 3 do
        local rr = passe == 1 and r or (passe == 2 and r * 1.9 or r * 2.6)
        render.SetMaterial(Mat(passe == 1 and "voile" or (passe == 2 and "ecume" or "halo")))
        mesh.Begin(MATERIAL_QUADS, NS)
        for s = 0, NS - 1 do
            for k = 1, 4 do                     -- 06/12 (passe 3) : coins sans tables neuves (5 par segment avant), meme ordre
                local c1, c2 = s + TUBE_S[k], TUBE_C[k]
                local an = c1 / NS * 2 * math.pi
                local co, si = math.cos(an), math.sin(an)
                local nx, ny, nz = ux * co + wx * si, uy * co + wy * si, uz * co + wz * si
                local px = (c2 == 0 and ax or bx) + nx * rr
                local py = (c2 == 0 and ay or by) + ny * rr
                local pz = (c2 == 0 and az or bz) + nz * rr
                mesh.Position(px, py, pz)
                local f = 1 - math.abs(nx * vx + ny * vy + nz * vz)
                if passe == 1 then
                    local mm = f ^ 1.6
                    mesh.TexCoord(0, 0.5, 0.5)
                    mesh.Color(28 + 74 * mm, 172 + 74 * mm, 236 + 19 * mm, 255 * a)
                elseif passe == 2 then
                    mesh.TexCoord(0, c1 / NS, c2 * dl / 60 - 14 * t)
                    mesh.Color(245, 252, 255, 255 * a * (0.25 + 0.6 * f))
                else
                    local h = (1 - f) ^ 2 * 0.35 * a
                    mesh.TexCoord(0, 0.5, 0.5)
                    mesh.Color(HALO[1] * h, HALO[2] * h, HALO[3] * h, 255)
                end
                mesh.AdvanceVertex()
            end
        end
        mesh.End()
    end
end

-- anneau a plat (additif) : 2 bandes, alpha 0 -> a -> 0
local function SommetAnneau(cx, cy, z, co, si, r, al, cr, cg, cb)
    mesh.Position(cx + co * r, cy + si * r, z)
    mesh.TexCoord(0, 0.5, 0.5)
    mesh.Color(cr * al, cg * al, cb * al, 255)
    mesh.AdvanceVertex()
end
local AnneauSommets
local function AnneauPlat(cx, cy, z, r_in, r_out, cr, cg, cb, a, nseg)
    if a <= 0.003 or r_out <= r_in then return end
    nseg = nseg or 32
    if BANDES then mesh.Begin(MATERIAL_TRIANGLE_STRIP, 4 * nseg + 6)       -- 09/12 : 4 nseg + 8 sommets (AnneauSommets)
    else mesh.Begin(MATERIAL_QUADS, nseg * 2) end
    AnneauSommets(cx, cy, z, r_in, r_out, cr, cg, cb, a, nseg)
    mesh.End()
end
-- 06/12 (optimisation) : sommets d'un anneau, SANS mesh.Begin/End (AnneauPlat ou le lot des impacts de la rafale les entoure)
-- 09/12 : en bandes de triangles (voir SuiteBandes) : bande 1 = (r_in, 0) -> (rm, a) puis bande 2 = (rm, a) -> (r_out, 0), chacune
-- une suite haut_c, bas_c (c = 0 .. nseg) entre 2 sommets repetes : 4 nseg + 8 sommets (avant 8 nseg). Memes triangles (meme
-- diagonale, memes valeurs : angle c / nseg x 2 pi, la meme expression qu'avant). Les quads de la bande 1 passent avant ceux de la
-- bande 2 (avant : alternes par secteur) : anneau PLAT (meme z), bandes disjointes (r_in < rm < r_out), materiau additif -> aucun pixel
-- couvert par deux triangles de l'anneau, l'ordre ne change aucun pixel.
local ACO, ASI = {}, {}
AnneauSommets = function(cx, cy, z, r_in, r_out, cr, cg, cb, a, nseg)
    local rm = (r_in + r_out) * 0.5
    if not BANDES then
        -- repli (ark_megido_bandes2 0) : quads d'origine (05/12), sommets deroules, bande 1 et bande 2 alternees par secteur
        for i = 0, nseg - 1 do
            local a0, a1 = i / nseg * 2 * math.pi, (i + 1) / nseg * 2 * math.pi
            local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
            SommetAnneau(cx, cy, z, c0, s0, r_in, 0, cr, cg, cb) SommetAnneau(cx, cy, z, c1, s1, r_in, 0, cr, cg, cb)
            SommetAnneau(cx, cy, z, c1, s1, rm, a, cr, cg, cb)   SommetAnneau(cx, cy, z, c0, s0, rm, a, cr, cg, cb)
            SommetAnneau(cx, cy, z, c0, s0, rm, a, cr, cg, cb)   SommetAnneau(cx, cy, z, c1, s1, rm, a, cr, cg, cb)
            SommetAnneau(cx, cy, z, c1, s1, r_out, 0, cr, cg, cb) SommetAnneau(cx, cy, z, c0, s0, r_out, 0, cr, cg, cb)
        end
        return
    end
    for c = 0, nseg do
        local an = c / nseg * 2 * math.pi
        ACO[c], ASI[c] = math.cos(an), math.sin(an)
    end
    SommetAnneau(cx, cy, z, ACO[0], ASI[0], rm, a, cr, cg, cb)                  -- bande 1 : haut rm, bas r_in
    for c = 0, nseg do
        SommetAnneau(cx, cy, z, ACO[c], ASI[c], rm, a, cr, cg, cb)
        SommetAnneau(cx, cy, z, ACO[c], ASI[c], r_in, 0, cr, cg, cb)
    end
    SommetAnneau(cx, cy, z, ACO[nseg], ASI[nseg], r_in, 0, cr, cg, cb)
    SommetAnneau(cx, cy, z, ACO[0], ASI[0], r_out, 0, cr, cg, cb)               -- bande 2 : haut r_out, bas rm
    for c = 0, nseg do
        SommetAnneau(cx, cy, z, ACO[c], ASI[c], r_out, 0, cr, cg, cb)
        SommetAnneau(cx, cy, z, ACO[c], ASI[c], rm, a, cr, cg, cb)
    end
    SommetAnneau(cx, cy, z, ACO[nseg], ASI[nseg], rm, a, cr, cg, cb)
end



local G_LENT = Grille(16, 9)          -- lentilles-disques (24) ; s3c : 20 x 12

-- ------------------------------------------------------------------ traits : segments fusionnes en lots (quelques mesh.Begin par image)
local LOT = {}
local function LotAjouter(pts, I)
    if I <= 0.003 then return end
    for i = 1, #pts - 1 do
        local a, b = pts[i], pts[i + 1]
        LOT[#LOT + 1] = { a.x, a.y, a.z, b.x, b.y, b.z, I }
    end
end
local NSL = 5
local function LotPasse(r, km, cr, cg, cb, mult, pw, cam)
    local n = #LOT
    if n == 0 then return end
    local par = math.floor(5000 / NSL)          -- 05/12 (optimisation) : <= 5 000 quads par mesh.Begin (6 000 depassait le tampon d'indices)
    local i0 = 1
    while i0 <= n do
        local i1 = math.min(n, i0 + par - 1)
        mesh.Begin(MATERIAL_QUADS, (i1 - i0 + 1) * NSL)
        for i = i0, i1 do
            local S = LOT[i]
            local x1, y1, z1, x2, y2, z2, I = S[1], S[2], S[3], S[4], S[5], S[6], S[7] * mult
            local ax, ay, az = x2 - x1, y2 - y1, z2 - z1
            local al = math.sqrt(ax * ax + ay * ay + az * az) + 1e-4
            ax, ay, az = ax / al, ay / al, az / al
            local ux, uy = ay, -ax
            local ul = math.sqrt(ux * ux + uy * uy)
            if ul < 1e-3 then ux, uy, ul = 1, 0, 1 end
            ux, uy = ux / ul, uy / ul
            local wx, wy, wz = -az * uy, az * ux, ax * uy - ay * ux
            local vx, vy, vz = cam.x - (x1 + x2) * 0.5, cam.y - (y1 + y2) * 0.5, cam.z - (z1 + z2) * 0.5
            local vl = math.sqrt(vx * vx + vy * vy + vz * vz) + 1e-3
            vx, vy, vz = vx / vl, vy / vl, vz / vl
            local d1 = math.sqrt((cam.x - x1) ^ 2 + (cam.y - y1) ^ 2 + (cam.z - z1) ^ 2)
            local d2 = math.sqrt((cam.x - x2) ^ 2 + (cam.y - y2) ^ 2 + (cam.z - z2) ^ 2)
            local r1, r2 = math.max(r, d1 / km), math.max(r, d2 / km)
            I = I * Lisse(60, 220, math.min(d1, d2))
            for s = 0, NSL - 1 do
                local a0, a1 = s / NSL * 2 * math.pi, (s + 1) / NSL * 2 * math.pi
                local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
                local n0x, n0y, n0z = ux * c0 + wx * s0, uy * c0 + wy * s0, wz * s0
                local n1x, n1y, n1z = ux * c1 + wx * s1, uy * c1 + wy * s1, wz * s1
                local k0 = math.abs(n0x * vx + n0y * vy + n0z * vz) ^ pw * I
                local k1 = math.abs(n1x * vx + n1y * vy + n1z * vz) ^ pw * I
                mesh.Position(x1 + n0x * r1, y1 + n0y * r1, z1 + n0z * r1) mesh.TexCoord(0, 0.5, 0.5)
                mesh.Color(math.min(cr * k0, 255), math.min(cg * k0, 255), math.min(cb * k0, 255), 255) mesh.AdvanceVertex()
                mesh.Position(x1 + n1x * r1, y1 + n1y * r1, z1 + n1z * r1) mesh.TexCoord(0, 0.5, 0.5)
                mesh.Color(math.min(cr * k1, 255), math.min(cg * k1, 255), math.min(cb * k1, 255), 255) mesh.AdvanceVertex()
                mesh.Position(x2 + n1x * r2, y2 + n1y * r2, z2 + n1z * r2) mesh.TexCoord(0, 0.5, 0.5)
                mesh.Color(math.min(cr * k1, 255), math.min(cg * k1, 255), math.min(cb * k1, 255), 255) mesh.AdvanceVertex()
                mesh.Position(x2 + n0x * r2, y2 + n0y * r2, z2 + n0z * r2) mesh.TexCoord(0, 0.5, 0.5)
                mesh.Color(math.min(cr * k0, 255), math.min(cg * k0, 255), math.min(cb * k0, 255), 255) mesh.AdvanceVertex()
            end
        end
        mesh.End()
        i0 = i1 + 1
    end
end
-- s4 (« un peu plus de puissance sur les tirs ») : halo cyan 12 u, coeur blanc 3,6 u (diametres), plus lumineux ; minimum ~3 px / ~1,4 px
-- s7 (Toshi : « plus la DA Suiton ») : AIGUILLES D'EAU pc8, plus de laser blanc : gaine cyan pc8 (corps a Fresnel), volutes bleu fonce
-- qui defilent vers le bas (pinceau_a en UV le long du trait), lisere d'ecume discret, coeur blanc fin ; 4 cotes par segment
-- 05/12 (optimisation) : coins d'un quad (cote s_ + CS4[q], extremite CE4[q]) et cos / sin des 5 angles de la gaine calcules une fois
-- (meme expression que l'ancienne boucle ipairs({ {..}, .. }) qui allouait 5 tables par quad)
local CS4, CE4, CO4, SI4 = { 0, 1, 1, 0 }, { 0, 0, 1, 1 }, {}, {}
for k = 0, 4 do
    local an = k / 4 * 2 * math.pi + 0.785
    CO4[k + 1], SI4[k + 1] = math.cos(an), math.sin(an)
end
local function LotEau(r, km, mode, cam, t)
    local n = #LOT
    if n == 0 then return end
    local NS = 4
    local par = math.floor(5000 / NS)           -- 05/12 (optimisation) : <= 5 000 quads par mesh.Begin (6 000 depassait le tampon d'indices)
    local i0 = 1
    while i0 <= n do
        local i1 = math.min(n, i0 + par - 1)
        mesh.Begin(MATERIAL_QUADS, (i1 - i0 + 1) * NS)
        for i = i0, i1 do
            local S = LOT[i]
            local x1, y1, z1, x2, y2, z2, I = S[1], S[2], S[3], S[4], S[5], S[6], S[7]
            local ax, ay, az = x2 - x1, y2 - y1, z2 - z1
            local al = math.sqrt(ax * ax + ay * ay + az * az) + 1e-4
            ax, ay, az = ax / al, ay / al, az / al
            local ux, uy = ay, -ax
            local ul = math.sqrt(ux * ux + uy * uy)
            if ul < 1e-3 then ux, uy, ul = 1, 0, 1 end
            ux, uy = ux / ul, uy / ul
            local wx, wy, wz = -az * uy, az * ux, ax * uy - ay * ux
            local vx, vy, vz = cam.x - (x1 + x2) * 0.5, cam.y - (y1 + y2) * 0.5, cam.z - (z1 + z2) * 0.5
            local vl = math.sqrt(vx * vx + vy * vy + vz * vz) + 1e-3
            vx, vy, vz = vx / vl, vy / vl, vz / vl
            local d1 = math.sqrt((cam.x - x1) ^ 2 + (cam.y - y1) ^ 2 + (cam.z - z1) ^ 2)
            local d2 = math.sqrt((cam.x - x2) ^ 2 + (cam.y - y2) ^ 2 + (cam.z - z2) ^ 2)
            local r1, r2 = math.max(r, d1 / km), math.max(r, d2 / km)
            I = I * Lisse(60, 220, math.min(d1, d2))
            for s_ = 0, NS - 1 do
                for q = 1, 4 do
                    local c1, c2 = s_ + CS4[q], CE4[q]
                    local co, si = CO4[c1 + 1], SI4[c1 + 1]
                    local nx, ny, nz = ux * co + wx * si, uy * co + wy * si, wz * si
                    local rr = c2 == 0 and r1 or r2
                    mesh.Position((c2 == 0 and x1 or x2) + nx * rr, (c2 == 0 and y1 or y2) + ny * rr, (c2 == 0 and z1 or z2) + nz * rr)
                    local f = 1 - math.abs(nx * vx + ny * vy + nz * vz)
                    if mode == 1 then                       -- gaine pc8 (corps cyan / turquoise, bord plus clair)
                        local mm = f ^ 1.6
                        mesh.TexCoord(0, 0.5, 0.5)
                        mesh.Color(28 + 74 * mm, 172 + 74 * mm, 236 + 19 * mm, 255 * I * (0.5 + 0.45 * f))
                    elseif mode == 2 then                   -- volutes bleu fonce qui defilent vers le bas
                        mesh.TexCoord(0, c1 / NS, c2 * al / 140 + 9 * t)
                        mesh.Color(255, 255, 255, 255 * I)
                    elseif mode == 3 then                   -- lisere d'ecume discret
                        mesh.TexCoord(0, c1 / NS * 2, c2 * al / 90 + 13 * t)
                        mesh.Color(245, 252, 255, 255 * I * 0.4 * f)
                    else                                    -- coeur blanc fin (additif)
                        local k = (1 - f) ^ 0.4 * I * 1.3
                        mesh.TexCoord(0, 0.5, 0.5)
                        mesh.Color(math.min(255 * k, 255), math.min(250 * k, 255), math.min(238 * k, 255), 255)
                    end
                    mesh.AdvanceVertex()
                end
            end
        end
        mesh.End()
        i0 = i1 + 1
    end
end
local function LotDessiner(cam, t)
    t = t or 0
    -- 05/12 (optimisation) : segments retires de LOT (ordre garde) avant les 4 passes s'ils sont entierement hors du cone de vue
    -- (sphere : milieu, demi-longueur + rayon du tube le plus large max(3,4, d / 480) + 1) ou s'ils sont nuls (I x Lisse(60, 220, .) = 0 :
    -- alpha 0 sur les passes translucides, couleur 0 sur la passe additive).
    local m = 0
    for i = 1, #LOT do
        local S = LOT[i]
        local x1, y1, z1, x2, y2, z2 = S[1], S[2], S[3], S[4], S[5], S[6]
        local d1 = math.sqrt((cam.x - x1) ^ 2 + (cam.y - y1) ^ 2 + (cam.z - z1) ^ 2)
        local d2 = math.sqrt((cam.x - x2) ^ 2 + (cam.y - y2) ^ 2 + (cam.z - z2) ^ 2)
        local dx, dy, dz = x2 - x1, y2 - y1, z2 - z1
        local R = 0.5 * math.sqrt(dx * dx + dy * dy + dz * dz) + math.max(3.4, math.max(d1, d2) / 480) + 1
        if Lisse(60, 220, math.min(d1, d2)) ~= 0 and not Hors((x1 + x2) * 0.5, (y1 + y2) * 0.5, (z1 + z2) * 0.5, R) then
            m = m + 1
            LOT[m] = S
        end
    end
    for i = #LOT, m + 1, -1 do LOT[i] = nil end
    render.SetMaterial(Mat("voile"))     LotEau(3.0, 520, 1, cam, t)
    render.SetMaterial(Mat("pinceau_a")) LotEau(3.1, 520, 2, cam, t)
    render.SetMaterial(Mat("ecume"))     LotEau(3.4, 480, 3, cam, t)
    render.SetMaterial(Mat("halo"))      LotEau(0.9, 950, 4, cam, t)
    for i = #LOT, 1, -1 do LOT[i] = nil end
end

-- 06/12 (optimisation) : LOT HALO des impacts de la rafale (boucle des emetteurs). Dans cette boucle, les seuls dessins sont les
-- eclats et les anneaux des impacts, tous en materiau "halo" et consecutifs : on les note (memes tests, meme ordre) puis on les emet
-- dans un seul mesh.Begin (<= LOT_MAX quads) juste apres la boucle, avant les traits. Memes quads, meme ordre, meme materiau : image
-- identique, ~100-170 appels de dessin de moins par image pendant la rafale.
local HB, HBN = {}, 0                   -- par entree : genre (1 eclat, 2 anneau), x, y, z, r | r_in, a | r_out, (anneau) a
local function HaloNoter(g, x, y, z, p1, p2, p3)
    local k = HBN * 7
    HB[k + 1], HB[k + 2], HB[k + 3], HB[k + 4], HB[k + 5], HB[k + 6], HB[k + 7] = g, x, y, z, p1, p2, p3
    HBN = HBN + 1
end
-- 09/12 : le lot halo part en bandes de triangles (voir SuiteBandes, AnneauSommets) : HaloSommets = sommets de l'entree k
local LOT_SMAX = 20000                   -- sommets par mesh.Begin en bande (tampon d'indices du moteur : 32 768)
local function HaloSommets(k, cam)
    if not BANDES then                   -- repli : quads de l'entree (comme avant le 09/12)
        if HB[k + 1] == 1 then return NbVisibles(G_MINI, 1, DirCam(HB[k + 2], HB[k + 3], HB[k + 4], cam)) end
        return 32
    end
    if HB[k + 1] == 1 then
        local n = Visibles(G_MINI, 1, DirCam(HB[k + 2], HB[k + 3], HB[k + 4], cam))
        return n > 0 and SuiteBandes(G_MINI, n, SEQ, 0) or 0
    end
    return 4 * 16 + 8
end
local function HaloEmettre(k, cam)
    local x, y, z = HB[k + 2], HB[k + 3], HB[k + 4]
    if HB[k + 1] == 1 then
        local vx, vy, vz = Placer(G_MINI, x, y, z, HB[k + 5], 0, 0, 1, 1, cam)
        local n = Visibles(G_MINI, 1, vx, vy, vz)
        if n > 0 and not BANDES then Quads(G_MINI, n, 6, HB[k + 6] * 2.2, x, y, z, 1)
        elseif n > 0 then Sommets(G_MINI, SEQ, SuiteBandes(G_MINI, n, SEQ, 0), 6, HB[k + 6] * 2.2, x, y, z, 1) end
    else
        AnneauSommets(x, y, z, HB[k + 5], HB[k + 6], 70, 215, 255, HB[k + 7], 16)
    end
end
local function HaloVider(cam)
    local n = HBN
    HBN = 0
    if n == 0 then return end
    local mat = false
    local lim = BANDES and LOT_SMAX or LOT_MAX
    local i = 0
    while i < n do
        local tot, j = 0, i
        while j < n do
            local q = HaloSommets(j * 7, cam)
            if tot > 0 and tot + q > lim then break end
            tot = tot + q
            j = j + 1
        end
        if not BANDES and tot > 0 then
            if not mat then render.SetMaterial(Mat("halo")) mat = true end
            mesh.Begin(MATERIAL_QUADS, tot)
            for k = i, j - 1 do HaloEmettre(k * 7, cam) end
            mesh.End()
        elseif BANDES and tot > 2 then
            if not mat then render.SetMaterial(Mat("halo")) mat = true end
            mesh.Begin(MATERIAL_TRIANGLE_STRIP, tot - 2)
            for k = i, j - 1 do HaloEmettre(k * 7, cam) end
            mesh.End()
        end
        i = j
    end
end

-- eclat (coque additive : le bord brille = anneau)
local function Eclat(x, y, z, r, a, cam)
    if a <= 0.003 then return end
    if Hors(x, y, z, math.abs(r)) then return end          -- 05/12 (optimisation) : coque 6 x 4 de rayon r hors du cone = sautee
    if IMP_ON then HaloNoter(1, x, y, z, r, a) return end  -- 07/12 soir : memes quads, au lot halo apres les sprites de la section
    render.SetMaterial(Mat("halo"))
    local vx, vy, vz = Placer(G_MINI, x, y, z, r, 0, 0, 1, 1, cam)
    Emettre(G_MINI, 1, 6, a * 2.2, x, y, z, 1, vx, vy, vz)
end

-- FORMATION d'une boule / lentille (s4) : gouttelettes + brume qui convergent en spirale, sphere qui gonfle en tremblotant, eclat + gerbe
-- rend : r (0 = pas encore), k (etirement), dx, dy, dz (axe du tremblement), ecume ; remplit gtl (gouttelettes) et vap (brume)
local function Formation(x, y, z, R, tf, t, ph, ax, ay, s, gtl, vap)
    local w = t - (tf - MG.D_CONV)
    if w < 0 then return 0 end
    if w < MG.D_CONV then
        local q = w / MG.D_CONV
        for j = 1, 7 do
            local a = ph + j * 0.9 + 5 * w
            local rho = 3.2 * R * (1 - q) ^ 1.3
            local dz = (Hs(s + j, 31) - 0.5) * 2 * R * (1 - q)
            if not DEMI or j % 2 == 1 then                -- 09/12 : /fps ultra extreme, une sur deux (SeuilsLod)
                Goutte(gtl, x + math.cos(a) * rho, y + math.sin(a) * rho, z + dz, 0.2 * R * (0.5 + q), -math.sin(a), math.cos(a), 0, 1.6,
                    math.min(q * 4, 1), j <= 2 and 11 or 3)
            end
        end
        Brume(vap, x, y, z, 1.8 * R * (1 - 0.6 * q), 0.12 * math.sin(math.pi * q))     -- s4b : brume plus petite et legere
        return 0
    end
    local u = (t - tf) / MG.D_GONFLE
    local r = R * Sortie(math.min(math.max(u, 0), 1))
    local k = u < 1 and (1 + 0.35 * math.sin(28 * u) * (1 - u)) or (1 + 0.03 * math.sin(6 * t + ph))
    -- eclat cyan + petite gerbe quand elle se stabilise
    local w2 = t - (tf + MG.D_GONFLE * 0.85)
    if w2 > 0 and w2 < 0.35 then
        for j = 1, 6 do
            local th = ph + j * 1.05
            local vh, vz = 1.6 * R + 2.4 * R * Hs(s + j, 33), 1.5 * R + 2 * R * Hs(s + j, 34)
            if not DEMI or j % 2 == 1 then                -- 09/12 : /fps ultra extreme, une sur deux
                Goutte(gtl, x + math.cos(th) * vh * w2 * 3, y + math.sin(th) * vh * w2 * 3, z + vz * w2 * 3 - 600 * w2 * w2, 0.13 * R + 1.5,
                    math.cos(th), math.sin(th), 0.3, 1.5, 1 - w2 / 0.35, j <= 2 and 11 or 3)
            end
        end
    end
    local ec = u < 1.2 and (0.9 - 0.5 * math.min(u, 1)) or 0.3
    local al = math.sqrt(ax * ax + ay * ay + 0.35 * 0.35)
    return r, k, ax / al, ay / al, 0.35 / al, ec, w2
end

-- s5 (coordinateur : « traits verticaux … relais et sphere quasi a l'aplomb ») : chemin d'un tir vers (x, y, z) = lentille la plus proche
-- a l'aplomb, sa bille, puis une boule-relais SOUS la bille et presque sur la droite bille -> cible (ecart < 140 u), sinon aucun relais
-- s6 : pulsation (recul) et eclat d'un emetteur qui vient de tirer : rend (pulse 0..1)
local function Pulse(em, t)
    local L = em.tirs
    local i = em.ip or 1
    while i < #L and L[i + 1] <= t do i = i + 1 end
    em.ip = i
    local w = t - (L[i] or -9)
    if w < 0 or w > 0.15 then return 0, w end
    return math.exp(-w / 0.04), w
end

local function EmetteurAplomb(P, x, y, z)
    local best, bd, repli, rd
    for _, em in ipairs(P.emet) do
        local d = (em.x - x) ^ 2 + (em.y - y) ^ 2
        if em.z > z + 600 then
            if not bd or d < bd then best, bd = em, d end
        elseif not rd or d < rd then
            repli, rd = em, d
        end
    end
    -- 08/12/2026 : cible a moins de 600 u sous tous les emetteurs (en hauteur, pres du nuage) : nil
    -- faisait planter le trait (ligne « Vector(em.x… », erreur client). Le plus proche sert alors de depart.
    return best or repli
end

local function Chemin(P, x, y, z)
    local best, bd
    for _, L in ipairs(P.lentilles) do
        local d = (L.x - x) ^ 2 + (L.y - y) ^ 2
        if not bd or d < bd then best, bd = L, d end
    end
    local L = best
    local rel, rd
    for _, B in ipairs(P.boules) do
        if B.z < L.bz - 250 and B.z > z + 400 then
            local u = (L.bz - B.z) / (L.bz - z)
            local lx, ly = L.x + (x - L.x) * u, L.y + (y - L.y) * u
            local d = (B.x - lx) ^ 2 + (B.y - ly) ^ 2
            if d < 140 * 140 and (not rd or d < rd) then rel, rd = B, d end
        end
    end
    return L, rel
end

-- ------------------------------------------------------------------ entite
function ENT:Initialize()
    self.Etat = {}
    local nom = "ArkSuitonMegidoPP_" .. self:EntIndex()
    self.NomPP = nom
    local moi = self
    hook.Add("RenderScreenspaceEffects", nom, function()
        if not IsValid(moi) then hook.Remove("RenderScreenspaceEffects", nom) return end
        moi:PostProcess()
    end)
end

function ENT:OnRemove()
    if self.NomPP then hook.Remove("RenderScreenspaceEffects", self.NomPP) end
end

function ENT:Draw() end

function ENT:Think()
    local s, d = self:GetSol(), self:GetDepart()
    local R = 5200
    local mn = Vector(math.min(s.x - R, d.x - 300), math.min(s.y - R, d.y - 300), math.min(s.z, d.z) - 100)
    local mx = Vector(math.max(s.x + R, d.x + 300), math.max(s.y + R, d.y + 300), s.z + MG.H_MAX + 400)
    self:SetRenderBoundsWS(mn, mx)
    self:SetNextClientThink(CurTime())
    return true
end

-- 06/12 (optimisation) : cos / sin des angles des flaques (k / 6 x 2 pi, k = 0..6), memes expressions qu'avant, calcules une fois
local FLQ_CO, FLQ_SI = {}, {}
for k = 0, 6 do
    local an = k / 6 * 2 * math.pi
    FLQ_CO[k], FLQ_SI[k] = math.cos(an), math.sin(an)
end
local FLQ_A = {}
-- 09/12 : suite des sommets d'une flaque en bande de triangles (NSD = 6) : (colonne, anneau) = (0, 1) repete, puis (c, 1), (c, 0) pour
-- c = 0 .. 6, puis (6, 0) repete. Anneau 0 = bord interieur (R0), 1 = bord exterieur (R2).
local FLQ_S1, FLQ_S2 = { 0 }, { 1 }
for c = 0, 6 do
    FLQ_S1[#FLQ_S1 + 1], FLQ_S2[#FLQ_S2 + 1] = c, 1
    FLQ_S1[#FLQ_S1 + 1], FLQ_S2[#FLQ_S2 + 1] = c, 0
end
FLQ_S1[#FLQ_S1 + 1], FLQ_S2[#FLQ_S2 + 1] = 6, 0
-- repli (ark_megido_bandes2 0) : les 4 coins de chacun des 6 quads d'origine (secteur k : (k + CS4[q], CE4[q]))
local FLQ_Q1, FLQ_Q2 = {}, {}
for k = 0, 5 do
    for q = 1, 4 do FLQ_Q1[#FLQ_Q1 + 1], FLQ_Q2[#FLQ_Q2 + 1] = k + CS4[q], CE4[q] end
end
-- 05/12 (optimisation) : tampons de la nappe (points 10 x 45 : position, alpha des passes 1-2, facteur d'ecume de la passe 3 ;
-- quads 9 x 44 : hors du cone, a emettre) et des flaques, reutilises d'une image a l'autre
local NAP_X, NAP_Y, NAP_AL, NAP_M3, NAP_H, NAP_K, FLQ = {}, {}, {}, {}, {}, {}, {}
local function SommetNappe(id, z, passe, t, fin)
    local px, py = NAP_X[id], NAP_Y[id]
    mesh.Position(px, py, z)
    if passe == 1 then
        mesh.TexCoord(0, 0.5, 0.5)
        mesh.Color(40, 175, 235, 255 * NAP_AL[id] * 0.42)
    elseif passe == 2 then
        mesh.TexCoord(0, px / 900 + 0.03 * t, py / 900)
        mesh.Color(255, 255, 255, 255 * NAP_AL[id] * 0.5)
    else
        mesh.TexCoord(0, px / 400, py / 400 + 0.1 * t)
        mesh.Color(245, 252, 255, 255 * NAP_M3[id] * fin * 0.6)
    end
    mesh.AdvanceVertex()
end

function ENT:DessinerSol(P, t, fin, cam)
    local sol = P.sol
    -- a. grande nappe (grille polaire 9 x 44), alpha par sommet : etendue (rayon qui grandit) x fragmentation (bruit fixe qui monte)
    local cov = Lisse(MG.T_FEU0 + 0.5, MG.T_FEU1 - 0.3, t)
    local frag = Lisse(MG.T_FEU1 + 0.2, MG.FIN - 0.2, t)
    if cov > 0.01 and frag < 0.99 then
        local NR, NA = 9, 44
        local reach = MG.R * 1.08 * cov
        local z = sol.z + 1.1
        -- 05/12 (optimisation) : valeurs calculees une fois par POINT de la grille (10 x 45) au lieu de 4 coins par quad et par passe,
        -- memes expressions ; un quad n'est emis que s'il touche le cone de vue et qu'un de ses 4 sommets a un alpha non nul (materiaux
        -- translucides a alpha de sommet : un quad d'alpha 0 ne change aucun pixel).
        -- 06/12 (optimisation) : positions, rayon et bruit de chaque point, et sphere englobante de chaque quad, ne dependent que du
        -- sol : calcules une fois par lancer (P.nap, memes expressions) au lieu de chaque image. Valeurs identiques.
        local C = P.nap
        if not C then
            C = { X = {}, Y = {}, RR = {}, NB = {}, QX = {}, QY = {}, QR = {} }
            for ir = 0, NR do
                for ia = 0, NA do
                    local id = ir * (NA + 1) + ia + 1
                    local rr = MG.R * 1.12 * ir / NR
                    local an = ia / NA * 2 * math.pi
                    C.X[id], C.Y[id] = sol.x + math.cos(an) * rr, sol.y + math.sin(an) * rr
                    C.RR[id] = rr
                    C.NB[id] = Hs(ir * 61 + (ia % NA), 91)
                end
            end
            local X, Y = C.X, C.Y
            for ir = 0, NR - 1 do
                for ia = 0, NA - 1 do
                    local i1 = ir * (NA + 1) + ia + 1
                    local i2, i3, i4 = i1 + 1, i1 + NA + 2, i1 + NA + 1
                    local cx, cy = (X[i1] + X[i2] + X[i3] + X[i4]) * 0.25, (Y[i1] + Y[i2] + Y[i3] + Y[i4]) * 0.25
                    local q = ir * NA + ia + 1
                    C.QX[q], C.QY[q] = cx, cy
                    C.QR[q] = math.sqrt(math.max((X[i1] - cx) ^ 2 + (Y[i1] - cy) ^ 2, (X[i2] - cx) ^ 2 + (Y[i2] - cy) ^ 2,
                        (X[i3] - cx) ^ 2 + (Y[i3] - cy) ^ 2, (X[i4] - cx) ^ 2 + (Y[i4] - cy) ^ 2)) + 1
                end
            end
            P.nap = C
        end
        local X, Y, AL, M3 = NAP_X, NAP_Y, NAP_AL, NAP_M3
        local CX, CY, CRR, CNB = C.X, C.Y, C.RR, C.NB
        for ir = 0, NR do
            for ia = 0, NA do
                local id = ir * (NA + 1) + ia + 1
                local rr = CRR[id]
                local px, py = CX[id], CY[id]
                local nb = CNB[id]
                X[id], Y[id] = px, py
                AL[id] = Lisse(reach + 60, reach - 120, rr) * math.Clamp((nb - frag) * 4, 0, 1) * fin
                local bord = Lisse(reach - 200, reach - 40, rr) * (1 - Lisse(reach - 40, reach + 60, rr))
                -- s7b (banc mg7_k1 : ecume en grands gribouillis blancs a l'infiltration) : ecume seulement au BORD des fragments
                local af = math.Clamp((nb - frag) * 4, 0, 1)
                local ef = (af > 0.02 and af < 0.98) and (4 * af * (1 - af)) or 0
                M3[id] = math.max(bord * 0.6, ef * 0.3 * Lisse(0, 0.15, frag))
            end
        end
        local QX, QY, QR = C.QX, C.QY, C.QR      -- quad hors du cone ? (sphere : centre des 4 coins, plus grande distance + 1)
        for q = 1, NR * NA do NAP_H[q] = Hors(QX[q], QY[q], z, QR[q]) end
        for passe = 1, 3 do
            local A = passe == 3 and M3 or AL
            local nq, nr = 0, 0
            for ir = 0, NR - 1 do
                local prec = false
                for ia = 0, NA - 1 do
                    local i1 = ir * (NA + 1) + ia + 1
                    local i2, i3, i4 = i1 + 1, i1 + NA + 2, i1 + NA + 1
                    local ok = not NAP_H[ir * NA + ia + 1] and (A[i1] ~= 0 or A[i2] ~= 0 or A[i3] ~= 0 or A[i4] ~= 0)
                    NAP_K[ir * NA + ia + 1] = ok
                    if ok then
                        nq = nq + 1
                        if not prec then nr = nr + 1 end       -- 09/12 : une suite de quads voisins de plus sur l'anneau ir
                    end
                    prec = ok
                end
            end
            if nq > 0 then
                render.SetMaterial(Mat(passe == 1 and "voile" or (passe == 2 and "pinceau_a" or "ecume")))
                -- 09/12 : en bandes de triangles (voir SuiteBandes) : par anneau ir, chaque suite de quads voisins (ia .. ib) = sommets
                -- haut_c, bas_c (c = ia .. ib + 1 ; haut = anneau ir + 1) entre 2 sommets repetes. Quads (ir, ia), (ir, ia + 1),
                -- (ir + 1, ia + 1), (ir + 1, ia) : memes triangles, meme ordre. 2 nq + 4 nr sommets (avant 4 nq).
                if not BANDES then                     -- repli (ark_megido_bandes2 0) : quads d'origine
                mesh.Begin(MATERIAL_QUADS, nq)
                for ir = 0, NR - 1 do
                    for ia = 0, NA - 1 do
                        if NAP_K[ir * NA + ia + 1] then
                            local i1 = ir * (NA + 1) + ia + 1        -- coins (ir, ia), (ir, ia + 1), (ir + 1, ia + 1), (ir + 1, ia)
                            SommetNappe(i1, z, passe, t, fin)
                            SommetNappe(i1 + 1, z, passe, t, fin)
                            SommetNappe(i1 + NA + 2, z, passe, t, fin)
                            SommetNappe(i1 + NA + 1, z, passe, t, fin)
                        end
                    end
                end
                mesh.End()
                else
                mesh.Begin(MATERIAL_TRIANGLE_STRIP, 2 * nq + 4 * nr - 2)
                for ir = 0, NR - 1 do
                    local bas = ir * (NA + 1) + 1
                    local haut = bas + NA + 1
                    local ia = 0
                    while ia < NA do
                        if NAP_K[ir * NA + ia + 1] then
                            local ib = ia
                            while ib + 1 < NA and NAP_K[ir * NA + ib + 2] do ib = ib + 1 end
                            SommetNappe(haut + ia, z, passe, t, fin)
                            for c = ia, ib + 1 do
                                SommetNappe(haut + c, z, passe, t, fin)
                                SommetNappe(bas + c, z, passe, t, fin)
                            end
                            SommetNappe(bas + ib + 1, z, passe, t, fin)
                            ia = ib + 1
                        else
                            ia = ia + 1
                        end
                    end
                end
                mesh.End()
                end
            end
        end
    end
    -- b. petites flaques pc8 sous les impacts recents (< 1,4 s) : disque cyan a volutes + anneau d'ecume net, blocs de 800
    local TE = P.tirs_e
    local L = FLQ                               -- 05/12 (optimisation) : liste reutilisee d'une image a l'autre
    for i = #L, 1, -1 do L[i] = nil end
    for i = #TE, 1, -1 do
        local w = t - TE[i].ts
        if w >= 0 then
            if w > 0.9 then break end
            -- 05/12 (optimisation) : flaque sautee si elle est entierement hors du cone de vue (rayon <= 18 x 1,08 < 20) ou si son
            -- alpha a (meme expression que plus bas) est nul : aucun pixel
            local g = TE[i]
            local a = Lisse(0, 0.12, w) * (1 - Lisse(0.6, 0.9, w)) * fin       -- 06/12 : garde pour le dessin (meme valeur)
            if a ~= 0 and not Hors(g.x, g.y, g.z + 1.4, 20) then L[#L + 1] = i FLQ_A[#L] = a end
        end
    end
    local n = #L
    if n == 0 then return end
    local NSD = 6                               -- (FLQ_CO / FLQ_SI sont calcules pour NSD = 6)
    local S1, S2 = FLQ_S1, FLQ_S2
    if not BANDES then S1, S2 = FLQ_Q1, FLQ_Q2 end
    local NV = #S1                              -- sommets par flaque : 16 en bandes, 24 en quads
    for passe = 1, 3 do
        render.SetMaterial(Mat(passe == 1 and "voile" or (passe == 2 and "pinceau_a" or "ecume")))
        local i0 = 1
        while i0 <= n do
            local i1 = math.min(n, i0 + 799)
            -- 09/12 : en bandes de triangles (voir SuiteBandes) : une flaque = une suite de NSD quads (secteur k : coins (k, 0),
            -- (k + 1, 0), (k + 1, 1), (k, 1)) = 2 NSD + 4 sommets (FLQ_S1 / FLQ_S2) au lieu de 4 NSD. Memes triangles, meme ordre.
            if BANDES then mesh.Begin(MATERIAL_TRIANGLE_STRIP, (i1 - i0 + 1) * NV - 2)
            else mesh.Begin(MATERIAL_QUADS, (i1 - i0 + 1) * NSD) end
            for j = i0, i1 do
                local g = TE[L[j]]
                local w = t - g.ts
                local a = FLQ_A[j]
                local R1 = (10 + 8 * Hs(L[j], 77)) * (0.6 + 0.4 * Lisse(0, 0.25, w))
                local R0 = passe == 3 and R1 * 0.78 or 0
                local R2 = passe == 3 and R1 * 1.08 or R1
                do
                    for s = 1, NV do
                        local c1, c2 = S1[s], S2[s]
                        local co, si = FLQ_CO[c1], FLQ_SI[c1]
                        local rr = c2 == 0 and R0 or R2
                        mesh.Position(g.x + co * rr, g.y + si * rr, g.z + 1.4)
                        if passe == 1 then
                            mesh.TexCoord(0, 0.5, 0.5)
                            mesh.Color(40, 175, 235, 255 * a * (c2 == 0 and 0.75 or 0.4))
                        elseif passe == 2 then
                            mesh.TexCoord(0, 0.5 + co * c2 * 0.2 + g.s * 0.01, 0.5 + si * c2 * 0.2)
                            mesh.Color(255, 255, 255, 255 * a * 0.8)
                        else
                            mesh.TexCoord(0, c1 / NSD, c2 * 0.5)
                            mesh.Color(245, 252, 255, 255 * a * 0.85)
                        end
                        mesh.AdvanceVertex()
                    end
                end
            end
            mesh.End()
            i0 = i1 + 1
        end
    end
end

function ENT:TirsCibles(P)
    local C = self:Cibles()
    if #C == 0 then return nil end
    if self.TirsN == #C then return self.TirsL end
    local L = {}
    for k, e in ipairs(C) do
        local tirs, cote = E.MegidoTirsCible(P, k, #C)
        L[k] = { e = e, k = k, tirs = tirs, cote = cote }
    end
    self.TirsL, self.TirsN = L, #C
    return L
end

-- s7 : couronnes pc8 miniatures (corps cyan a Fresnel, volutes, contour d'ecume blanc en haut et en bas comme le rang A), 8 cotes, 1 lot
-- 05/12 (optimisation) : coins d'un quad (cote i + CR_I[q], anneau b + CR_B[q]) sans les 5 tables allouees par quad (ancienne boucle
-- ipairs({ {..}, .. })) ; RAY / HZ en variables locales (memes valeurs)
local CR_I, CR_B = { 0, 1, 1, 0 }, { 0, 0, 1, 1 }
local CRX, CRY, CRZ, CRM = {}, {}, {}, {}      -- 09/12 : sommets precalcules des couronnes de l'image (voir DessinerCouronnes)
local function DessinerCouronnes(cam)
    local n0 = #COUR
    if n0 == 0 then return end
    -- 05/12 (optimisation) : couronnes entierement hors du cone de vue retirees (ordre garde). Le plafond de 90 est compte a l'insertion
    -- (Impact) : les couronnes gardees sont les memes. Sphere : rayon 1,15 x (12 + 44 q) e + hauteur 1,2 x 38 e (+ 1).
    local n = 0
    for i = 1, n0 do
        local C = COUR[i]
        if not Hors(C[1], C[2], C[3], (12 + 44 * C[4]) * C[6] * 1.15 + 46 * C[6] + 1) then
            n = n + 1
            COUR[n] = C
        end
    end
    for i = n0, n + 1, -1 do COUR[i] = nil end
    if n == 0 then return end
    local NS = 6
    -- 09/12 : position et f ^ 1,6 de chaque sommet (couronne, colonne c1 = 0 .. NS, anneau c2 = 1 .. 3) calcules UNE fois, memes
    -- expressions, au lieu d'une fois par coin de quad et par passe (6 fois : cos, sin, 2 Hs, racine, puissance) ; les 3 passes lisent
    -- les tableaux. Memes quads, memes valeurs, meme ordre.
    local nv = (NS + 1) * 3
    for ic, C in ipairs(COUR) do
        local x, y, z, q, e, sd = C[1], C[2], C[3], C[4], C[6], C[7]
        local h = 38 * e * math.sin(math.pi * math.min(q * 1.25, 1))
        local R1, R2, R3 = (5 + 12 * q) * e, (9 + 28 * q) * e, (12 + 44 * q) * e
        local H2, H3 = 0.55 * h, h
        local base = (ic - 1) * nv
        for c1 = 0, NS do
            local an = c1 / NS * 2 * math.pi + sd
            local co, si = math.cos(an), math.sin(an)
            for c2 = 1, 3 do
                local ray = c2 == 1 and R1 or (c2 == 2 and R2 or R3)
                local hz = c2 == 1 and 0 or (c2 == 2 and H2 or H3)
                local rr = ray * (c2 == 3 and (0.85 + 0.3 * Hs(c1 % NS + sd, 51)) or 1)
                local px, py = x + co * rr, y + si * rr
                local id = base + c1 * 3 + c2
                CRX[id], CRY[id] = px, py
                CRZ[id] = z + hz * (c2 == 3 and (0.8 + 0.4 * Hs(c1 % NS + sd, 52)) or 1)
                local vx, vy = cam.x - px, cam.y - py
                local f = 1 - math.abs((co * vx + si * vy) / (math.sqrt(vx * vx + vy * vy) + 1e-3))
                CRM[id] = f ^ 1.6
            end
        end
    end
    for passe = 1, 3 do
        render.SetMaterial(Mat(passe == 1 and "voile" or (passe == 2 and "pinceau_a" or "ecume")))
        mesh.Begin(MATERIAL_QUADS, n * NS * 2)
        for ic, C in ipairs(COUR) do
            local q, a = C[4], C[5]
            local base = (ic - 1) * nv
            for i = 0, NS - 1 do
                for b = 1, 2 do
                    for qq = 1, 4 do
                        local c1, c2 = i + CR_I[qq], b + CR_B[qq]
                        local id = base + c1 * 3 + c2
                        mesh.Position(CRX[id], CRY[id], CRZ[id])
                        if passe == 1 then
                            local mm = CRM[id]
                            mesh.TexCoord(0, 0.5, 0.5)
                            mesh.Color(28 + 74 * mm, 172 + 74 * mm, 236 + 19 * mm, 255 * a * (c2 == 3 and 0.25 or 0.85))
                        elseif passe == 2 then
                            mesh.TexCoord(0, c1 / NS, c2 * 0.3 + q)
                            mesh.Color(255, 255, 255, 255 * a * (c2 == 3 and 0.2 or 0.8))
                        else
                            mesh.TexCoord(0, c1 / NS * 1.5, c2 * 0.4)
                            mesh.Color(245, 252, 255, 255 * a * (c2 == 2 and 0 or 0.9))
                        end
                        mesh.AdvanceVertex()
                    end
                end
            end
        end
        mesh.End()
    end
    for i = n, 1, -1 do COUR[i] = nil end
end

-- s5 : allure EAU SOUS PRESSION : eclat bref au depart (bille), gouttelettes et fine brume qui restent le long du dernier segment et
-- retombent (0,3 s)
local function Sillage(pts, w, s, gtl, fin, cam, leger)
    local A = pts[1]
    if w < 0.06 and not leger then Eclat(A.x, A.y, A.z, 12 + 80 * w, 1 - w / 0.06, cam) end
    if w > 0.3 then return end
    local P1, P2 = pts[#pts - 1], pts[#pts]
    local nv = leger and 2 or 5
    for v = 1, nv do
        local u = (v - 0.5) / nv * 0.85 + 0.1 * Hs(s * 5 + v, 81)
        local x, y, z = P1.x + (P2.x - P1.x) * u, P1.y + (P2.y - P1.y) * u, P1.z + (P2.z - P1.z) * u
        if not DEMI or v % 2 == 1 then                    -- 09/12 : /fps ultra extreme, une sur deux
            Goutte(gtl, x + (Hs(s * 5 + v, 82) - 0.5) * 20, y + (Hs(s * 5 + v, 83) - 0.5) * 20, z - 500 * w * w - 60 * w, 1.6 + 1.2 * Hs(s * 5 + v, 84),
                0, 0, -1, 2.2, (1 - w / 0.3) * fin, v <= 2 and 11 or 3)
        end
    end
end

-- impact (sol ou tete) : point blanc, gicle d'eau et d'ecume, petite onde (sol), trou mouille (sol : dessine a part)
local function Impact(x, y, z, w, s, sol_, gtl, cam, fin, leger)
    -- s6 (grosses masses blanches / cyan pres de la camera en s5b) : taille bornee a l'ecran et fondu pres de la camera
    local dc = math.sqrt((cam.x - x) ^ 2 + (cam.y - y) ^ 2 + (cam.z - z) ^ 2)
    local kd = Lisse(60, 260, dc)
    local rmax = dc * 0.02
    -- 09/12 : /fps ultra extreme (DEMI) : un seul des deux halos d'un impact au sol, l'eclat si le tir est pair, l'anneau sinon
    -- (impact sur une cible : pas d'anneau, l'eclat reste)
    local tir_pair = math.floor(s) % 2 == 0
    if w < 0.1 then
        Goutte(gtl, x, y, z + 2, math.min(8 * (1 - w / 0.1) + 2, rmax), 0, 0, 1, 1, kd, 11)
        if DEMI and sol_ and not tir_pair then
        elseif leger then                                   -- 06/12 : memes tests qu'Eclat, dessin differe au lot halo
            local er, ea = math.min(10 + 60 * w, dc * 0.04), (1 - w / 0.1) * kd
            if ea > 0.003 and not Hors(x, y, z + 2, math.abs(er)) then HaloNoter(1, x, y, z + 2, er, ea) end
        else
            Eclat(x, y, z + 2, math.min(10 + 60 * w, dc * 0.04), (1 - w / 0.1) * kd, cam)
        end
    end
    if w < 0.45 and dc < 2600 and #COUR < 90 then         -- s7 : petite gerbe pc8 en couronne (maillage, lot unique)
        local q = w / 0.45
        local e = math.min(1, dc * 0.035 / 40) * (sol_ and 1 or 0.6)
        COUR[#COUR + 1] = { x, y, z, q, (1 - Lisse(0.6, 1, q)) * fin * kd, e, s }
    end
    if sol_ and w < 0.32 and not (DEMI and tir_pair) then
        local q = w / 0.32
        if not Hors(x, y, z + 1.5, 16 + 95 * q) then          -- 05/12 (optimisation) : anneau (rayon exterieur 16 + 95 q) hors du cone = saute
            local aa = 0.85 * (1 - q) * fin
            if leger then                                   -- 06/12 : memes tests qu'AnneauPlat, dessin differe au lot halo
                if aa > 0.003 and 16 + 95 * q > 6 + 80 * q then HaloNoter(2, x, y, z + 1.5, 6 + 80 * q, 16 + 95 * q, aa) end
            else
                render.SetMaterial(Mat("halo"))
                AnneauPlat(x, y, z + 1.5, 6 + 80 * q, 16 + 95 * q, 70, 215, 255, aa, 16)
            end
        end
    end
    if w < 0.5 then
        for v = 1, (leger and 4 or 9) do                        -- s6 : 4 gouttes par impact de masse (s5 : 9)
            local sv = s * 7 + v
            local th = 2 * math.pi * Hs(sv, 71)
            local vh, vz = 80 + 240 * Hs(sv, 72), (sol_ and 420 or 160) + 380 * Hs(sv, 73)      -- s5b : gicles plus hauts et plus larges
            local zz = z + 4 + vz * w - 900 * w * w
            if zz > z - (sol_ and 1 or 60) and (not DEMI or v % 2 == 1) then     -- 09/12 : ultra, une sur deux
                Goutte(gtl, x + math.cos(th) * vh * w, y + math.sin(th) * vh * w, zz, math.min(3 + 4 * Hs(sv, 74), rmax), math.cos(th) * 0.3,
                    math.sin(th) * 0.3, 1 - 3 * w, 1.6, (1 - Lisse(0.3, 0.5, w)) * fin * kd, v <= 2 and 11 or 3)
            end
        end
    end
end

function ENT:DrawTranslucent()
    local P = self:Plan()
    if not P then return end
    local t = CurTime() - self:GetT0()
    if t < 0 or t > MG.VIE then return end
    local cam = EyePos()
    PreparerVue(cam)                    -- 05/12 (optimisation) : cone de rejet et focale de l'image, une fois
    local sol = P.sol
    local fin = 1 - Lisse(MG.FIN - 0.4, MG.FIN, t)
    render.SetColorModulation(1, 1, 1)
    render.SetBlend(1)
    IMP_ON = ImpActif()                 -- 07/12 soir : petites bulles en sprites (voir ImpVider)
    BANDES = ARK_MEGIDO_BANDES ~= false and CV_BND:GetBool()   -- 09/12 : bandes de triangles (voir SuiteBandes)
    SeuilsLod()                         -- 09/12 : seuils du niveau de detail (/fps ultra extreme plus tot)
    IBN = 0
    -- 05/12 (optimisation) : listes et reserve des gouttelettes / brume remises a zero (tables reutilisees, voir Goutte / Brume)
    local gtl, vap = GTL, VAP
    for i = #gtl, 1, -1 do gtl[i] = nil end
    for i = #vap, 1, -1 do vap[i] = nil end
    GN, BN = 0, 0

    -- 1. lentilles (formation en l'air), billes focales
    for _, L in ipairs(P.lentilles) do
        local r, k, _ax, _ay, _az, ec = Formation(L.x, L.y, L.z, MG.LR, L.tf, t, L.rot * 7, 1, 0, L.i * 3.1, gtl, vap)
        local wd = t - MG.T_DISSOUT - 0.03 * L.i
        local ad = wd > 0 and (1 - Lisse(0, 0.8, wd)) or 1
        if r > 1 and ad > 0.01 then
            local a = ad * fin
            local u = (t - L.tf) / MG.D_GONFLE
            local kz = 0.48 * (u < 1 and (1 + 0.3 * math.sin(25 * u) * (1 - u)) or 1)
            local vol = 0.35 + 0.65 * (1 - Lisse(L.tf + 0.2, L.tf + 1.0, t)) + 0.5 * Lisse(0, 0.4, math.max(wd, 0)) * ad
            local rr = (MG.LH / 0.48) * (r / MG.LR) * (1 - 0.3 * Lisse(0, 0.8, math.max(wd, 0)))
            -- 05/12 (optimisation) : disque entierement hors du cone de vue = saute (la bille et ses eclats ont leur propre test).
            -- Sphere : rr x max(kz, 1/sqrt kz) x 1,04 (coque de halo) ; reflet a 1,01 x 0,7 LR + demi-diagonale 0,18 x 0,7 LR (< 1,2 x 0,7 LR).
            if not Hors(L.x, L.y, L.z, math.max(rr * math.max(kz, 1 / math.sqrt(kz)) * 1.04, MG.LR * 0.7 * 1.2)) then
                local vx, vy, vz = Placer(G_LENT, L.x, L.y, L.z, rr, 0, 0, 1, kz, cam)
                local ou = L.uv + L.rot * t + 0.4 * (1 - Lisse(L.tf, L.tf + 1.0, t))
                -- 06/12 (optimisation) : les deux coques "voile" (fond puis devant) dans un seul mesh.Begin, meme ordre
                render.SetMaterial(Mat("voile"))
                if not BANDES then
                local n1, n2 = NbVisibles(G_LENT, -1, vx, vy, vz), NbVisibles(G_LENT, 1, vx, vy, vz)
                if n1 + n2 > 0 then
                    mesh.Begin(MATERIAL_QUADS, n1 + n2)
                    if n1 > 0 then Visibles(G_LENT, -1, vx, vy, vz) Quads(G_LENT, n1, 1, a * 0.7, L.x, L.y, L.z, 1) end
                    if n2 > 0 then Visibles(G_LENT, 1, vx, vy, vz) Quads(G_LENT, n2, 3, a * 0.72, L.x, L.y, L.z, 1) end
                    mesh.End()
                end
                else
                -- 09/12 : en bandes de triangles (voir SuiteBandes), les deux suites dans le meme mesh.Begin
                local n1 = Visibles(G_LENT, -1, vx, vy, vz)
                local ns1 = n1 > 0 and SuiteBandes(G_LENT, n1, SEQ, 0) or 0
                local n2 = Visibles(G_LENT, 1, vx, vy, vz)
                local ns2 = n2 > 0 and SuiteBandes(G_LENT, n2, SEQ2, 0) or 0
                if ns1 + ns2 > 0 then
                    mesh.Begin(MATERIAL_TRIANGLE_STRIP, ns1 + ns2 - 2)
                    if ns1 > 0 then Sommets(G_LENT, SEQ, ns1, 1, a * 0.7, L.x, L.y, L.z, 1) end
                    if ns2 > 0 then Sommets(G_LENT, SEQ2, ns2, 3, a * 0.72, L.x, L.y, L.z, 1) end
                    mesh.End()
                end
                end
                render.SetMaterial(Mat("pinceau_a")) Emettre(G_LENT, 1, 2, a * vol, L.x, L.y, L.z, 1.004, vx, vy, vz, -ou, 0.1 * t)
                render.SetMaterial(Mat("pinceau_b")) Emettre(G_LENT, 1, 2, a * 0.6, L.x, L.y, L.z, 1.006, vx, vy, vz, ou * 1.6, 0)
                render.SetMaterial(Mat("halo"))      Emettre(G_LENT, 1, 6, a * 1.5, L.x, L.y, L.z, 1.04, vx, vy, vz)
                if ec > 0.02 then render.SetMaterial(Mat("ecume")) Emettre(G_LENT, 1, 10, ec * a, L.x, L.y, L.z, 1.01, vx, vy, vz, ou * 2, 0.3 * t) end
                render.SetMaterial(Mat("reflet3d"))
                Reflet(L.x, L.y, L.z, MG.LR * 0.7, a, cam)
            end
            -- bille focale qui pend
            local ub = (t - L.tf - MG.D_GONFLE) / 0.3
            if ub > 0 then
                local bz = (L.z - MG.LH) + (L.bz - (L.z - MG.LH)) * Sortie(math.min(ub, 1))
                local pu, wp = Pulse(P.emet[L.i], t)
                Bulle(L.x, L.y, bz + 5 * pu, MG.BILLE_R * math.min(ub * 2, 1) * (1 - 0.2 * pu), 0, 0, 1, 1, a, 0.3, L.uv, t, cam)
                if pu > 0.05 then Eclat(L.x, L.y, bz, MG.BILLE_R * (1.2 + 3 * wp), pu, cam) end
                -- s6 (Toshi : « un trait blanc qui reste collé tout le long … sur les bulles tout en haut ») : le fil lentille -> bille
                -- allume de 1,55 a 5,6 s (s3-s5b) est RETIRE
            end
        end
        if wd > 0 and wd < 1.3 then
            for v = 1, 14 do
                local sv = L.i * 50 + v
                local wv = wd - 0.5 * Hs(sv, 61)
                if wv > 0 and (not DEMI or v % 2 == 1) then      -- 09/12 : ultra, une sur deux
                    local rr, an = MG.LR * math.sqrt(Hs(sv, 62)), 2 * math.pi * Hs(sv, 63)
                    Goutte(gtl, L.x + math.cos(an) * rr, L.y + math.sin(an) * rr, L.z - 30 - 250 * wv - 600 * wv * wv, 4 + 3 * Hs(sv, 64),
                        0, 0, -1, 1.8, (1 - Lisse(0.5, 0.8, wv)) * fin, v <= 3 and 11 or 3)
                end
            end
        end
    end
    if IMP_ON then ImpVider(cam) HaloVider(cam) end      -- 07/12 soir : petites bulles (sprites) puis eclats de la section
    -- 2. boules d'eau partout (formation en cascade, tremblement, eclat), qui se defont en bruine a la fin
    for _, B in ipairs(P.boules) do
        local r, k, ax, ay, az, ec, w2 = Formation(B.x, B.y, B.z, B.r, B.tf, t, B.ph, B.ax, B.ay, B.i * 1.7, gtl, vap)
        local wd = t - MG.T_DISSOUT - 0.004 * B.i
        local ad = wd > 0 and (1 - Lisse(0, 0.5, wd)) or 1
        if r > 0.5 and ad > 0.01 then
            local em = P.emet[#P.lentilles + B.i]
            local pu, wp = Pulse(em, t)
            local vol = 1 - 0.25 * Lisse(MG.T_FEU0, MG.T_FEU1, t)          -- s7 : elles perdent du volume pendant la rafale
            Bulle(B.x, B.y, B.z + 6 * math.sin(1.7 * t + B.ph) + 6 * pu, r * vol * (1 - 0.4 * Lisse(0, 0.5, math.max(wd, 0))) * (1 - 0.18 * pu), ax, ay, az, k, ad * fin, ec, B.i * 0.07, t, cam)
            if pu > 0.05 then Eclat(B.x, B.y, B.z - B.r * 0.6, B.r * (0.9 + 2 * wp), pu * 0.9, cam) end
            if w2 and w2 > 0 and w2 < 0.15 then Eclat(B.x, B.y, B.z, B.r * (1.3 + 4 * w2), 1 - w2 / 0.15, cam) end
        end
        if wd > 0 and wd < 1.0 then                         -- s7 : la boule ECLATE en bruine pc8 (eclat + 5 gouttes projetees qui retombent)
            if wd < 0.1 then Eclat(B.x, B.y, B.z, B.r * (1 + 6 * wd), 1 - wd / 0.1, cam) end
            for v = 1, 5 do
                local sv = B.i * 7 + v
                local th = 2 * math.pi * Hs(sv, 66)
                local vh = 60 + 140 * Hs(sv, 67)
                local wv = wd - 0.08 * Hs(sv, 65)
                if wv > 0 and (not DEMI or v % 2 == 1) then      -- 09/12 : ultra, une sur deux
                    Goutte(gtl, B.x + math.cos(th) * vh * wv, B.y + math.sin(th) * vh * wv, B.z + 60 * wv - 900 * wv * wv, 2.5 + 2 * Hs(sv, 68),
                        math.cos(th) * 0.3, math.sin(th) * 0.3, -1, 2.0, (1 - Lisse(0.6, 1.0, wv)) * fin, v == 1 and 11 or 3)
                end
            end
        end
    end

    if IMP_ON then ImpVider(cam) HaloVider(cam) end      -- 07/12 soir : petites bulles (sprites) puis eclats de la section
    -- 3. MITRAILLETTE : tirs sur les cibles (bille -> boule -> sphere -> tete) et sur le sol (bille -> boule -> sol)
    local proches = 0
    local Tc = self:TirsCibles(P)
    if Tc then
        local ET = self.Etat
        for _, c in ipairs(Tc) do
            local e = c.e
            local st = ET[c.k] or {}
            ET[c.k] = st
            local vivant = IsValid(e) and (not e.Alive or e:Alive())
            if vivant then local h = E.MegidoTete(e) if h then st.h = h end end
            local h = st.h
            if h then
                local cible = E.MegidoSphere(e, h, c.cote)
                if not st.s then st.s = cible end
                if vivant then st.s = LerpVector(0.25, st.s, cible) end
                local S = st.s
                local dernier = c.tirs[#c.tirs].ts
                local us = (t - MG.T_SPHERE - 0.02 * c.k) / 0.25
                if us > 0 and t < dernier + 0.03 and (vivant or t < (st.t_mort or 99)) then
                    local rs = MG.SPHERE_R * Sortie(math.min(us, 1))
                    for _, tr in ipairs(c.tirs) do
                        local w = t - tr.ts
                        if w > -0.03 and w < 0.1 then rs = rs * (1 + 0.35 * math.exp(-((w - 0.01) / 0.03) ^ 2)) end
                    end
                    Bulle(S.x, S.y, S.z, rs, 0, 0, 1, 1, 1, 0.4, c.k * 0.13, t, cam)
                    if us < 1.5 then Eclat(S.x, S.y, S.z, rs * (1.2 + 0.6 * us), (1 - us / 1.5) * 0.7, cam) end
                end
                if not vivant and not st.t_mort then st.t_mort = t end
                for j, tr in ipairs(c.tirs) do
                    local w = t - tr.ts
                    if w >= 0 and w < 0.6 then
                        if st["hv" .. j] == nil then st["hv" .. j] = vivant and h or false end
                        local I = math.max(1 - w / MG.VIE_TRAIT, 0) ^ 2
                        local hv = st["hv" .. j]
                        if hv then
                            if not st["em" .. j] then st["em" .. j] = EmetteurAplomb(P, S.x, S.y, S.z) end
                            local em = st["em" .. j] or S
                            local pts = { Vector(em.x, em.y, em.z) }
                            pts[#pts + 1] = S
                            pts[#pts + 1] = hv
                            LotAjouter(pts, I)
                            Sillage(pts, w, c.k * 10 + j, gtl, fin, cam)
                            Impact(hv.x, hv.y, hv.z, w, c.k * 10 + j, false, gtl, cam, fin)
                            if w < 0.1 and cam:DistToSqr(hv) < 1800 * 1800 then proches = proches + (1 - w / 0.1) end
                        else                                        -- cible deja tombee : le trait crible le sol pres du corps
                            local g = Vector(h.x + (Hs(c.k * 9 + j, 75) - 0.5) * 120, h.y + (Hs(c.k * 9 + j, 76) - 0.5) * 120, (IsValid(e) and e:GetPos().z or h.z - 64) + 1)
                            if not st["em" .. j] then st["em" .. j] = EmetteurAplomb(P, g.x, g.y, g.z) end
                            local em = st["em" .. j] or g
                            local pts = { Vector(em.x, em.y, em.z), g }
                            LotAjouter(pts, I)
                            Sillage(pts, w, c.k * 10 + j, gtl, fin, cam)
                            Impact(g.x, g.y, g.z, w, c.k * 10 + j, true, gtl, cam, fin)
                        end
                    end
                end
            end
        end
    end
    if IMP_ON then ImpVider(cam) HaloVider(cam) end      -- 07/12 soir : petites bulles (sprites) puis eclats de la section
    -- s7 : SOL en DA pc8 (plus de trous gris) : petites flaques cyan a volutes et bord d'ecume sous les impacts recents (1,4 s), et une
    -- GRANDE NAPPE d'eau pc8 qui s'etend sous l'armee pendant la rafale puis s'infiltre en se fragmentant (principe du rang A)
    self:DessinerSol(P, t, fin, cam)
    -- s6 : tirs de TOUS les emetteurs (fenetre glissante sur la liste triee, du plus recent au plus ancien ; traits et impacts plafonnes)
    local TE = P.tirs_e
    local i0 = self.I0 or 1
    while i0 <= #TE and TE[i0].ts < t - 0.55 do i0 = i0 + 1 end
    self.I0 = i0
    local i1 = i0
    while i1 <= #TE and TE[i1].ts <= t do i1 = i1 + 1 end
    local ntr, nim = 0, 0
    for i = i1 - 1, i0, -1 do
        local g = TE[i]
        local w = t - g.ts
        local em = P.emet[g.e]
        if w < MG.VIE_TRAIT and ntr < MG.MAX_TRAITS then
            ntr = ntr + 1
            local pts = { Vector(em.x, em.y, em.z - em.r * 0.8), Vector(g.x, g.y, g.z + 1) }
            LotAjouter(pts, (1 - w / MG.VIE_TRAIT) ^ 2)
            Sillage(pts, w, g.s, gtl, fin, cam, true)
        end
        if nim < MG.MAX_IMPACTS then
            nim = nim + 1
            Impact(g.x, g.y, g.z, w, g.s, true, gtl, cam, fin, true)
            if w < 0.1 and (cam.x - g.x) ^ 2 + (cam.y - g.y) ^ 2 < 1200 * 1200 then proches = proches + 0.15 * (1 - w / 0.1) end
        end
    end
    HaloVider(cam)                                        -- 06/12 : eclats + anneaux de la rafale, un seul lot
    LotDessiner(cam, t)
    DessinerCouronnes(cam)
    self.CoupsProches = proches

    -- brume de condensation (blanche, translucide) et gouttelettes
    if #vap > 0 then                                      -- s4b (mg4_k1 : boules grises a facettes) : grille fine pour la brume
        render.SetMaterial(Mat("voile"))
        Lot(vap, SelVapeur, DessVapeur, cam)
    end
    Gouttelettes(gtl, cam)
end

-- POST-PROCESS LEGER (s4) : hook propre a l'entite (pose a l'Initialize client, retire a OnRemove), dose par la distance :
-- formation = ambiance un peu plus sombre et desaturee ; mitraillette = petit flash par impact proche (plafonne) ; retour a zero a la fin.
local VIG = {}
local function Vignette(a)
    if a <= 0.003 then return end
    VIG.l = VIG.l or Material("vgui/gradient-l")
    VIG.r = VIG.r or Material("vgui/gradient-r")
    VIG.u = VIG.u or Material("vgui/gradient-u")
    VIG.d = VIG.d or Material("vgui/gradient-d")
    local W, H = ScrW(), ScrH()
    local bw, bh = W * 0.2, H * 0.24
    cam.Start2D()
    surface.SetDrawColor(2, 10, 26, math.floor(math.Clamp(255 * a, 0, 255)))
    surface.SetMaterial(VIG.l) surface.DrawTexturedRect(0, 0, bw, H)
    surface.SetMaterial(VIG.r) surface.DrawTexturedRect(W - bw, 0, bw, H)
    surface.SetMaterial(VIG.u) surface.DrawTexturedRect(0, 0, W, bh)
    surface.SetMaterial(VIG.d) surface.DrawTexturedRect(0, H - bh, W, bh)
    cam.End2D()
end

function ENT:PostProcess()
    -- 07/12 soir (FPS des techniques) : plus de self:Plan() ici. Ce hook tourne chez TOUS les clients (entite TRANSMIT_ALWAYS) :
    -- il calculait le plan (~455 traces, ~2 000 tables, 2 tris) a la 1re image, meme a l'autre bout de la map et sans rien voir
    -- (a-coup de ~13 ms au banc « loin »). Le point du sol est la variable reseau Sol, celle dont le plan tire P.sol : meme valeur.
    if (self:GetGraine() or 0) <= 0 then return end
    local t = CurTime() - self:GetT0()
    if t < 0 or t > MG.FIN + 0.2 then return end
    -- 06/12 (Slayn : post-process seulement dans la zone ou a portee) : 5000-10000 u -> zone (1700 u) x 1,15 a x 2, ou pres du lanceur
    local eye = EyePos()
    local kd = math.max(1 - Lisse(1950, 3400, eye:Distance(self:GetSol())), 1 - Lisse(400, 800, eye:Distance(self:GetDepart())))
    if kd <= 0.001 then return end
    -- vue dégagée en bataille (le lanceur, près du départ, garde tout)
    if ARK_VUE and eye:DistToSqr(self:GetDepart()) > 800 * 800 then kd = kd * ARK_VUE.Facteur(nil, self:GetSol(), 1950) end
    local sombre = Lisse(0.05, 1.2, t) * (1 - Lisse(MG.T_DISSOUT, MG.FIN, t)) * kd
    local coup = math.min((self.CoupsProches or 0) * 0.35, 1) * kd
    DrawColorModify({
        ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0.008 * coup, ["$pp_colour_addb"] = 0.012 * sombre + 0.012 * coup,
        ["$pp_colour_brightness"] = -0.07 * sombre + 0.07 * coup, ["$pp_colour_contrast"] = 1 + 0.08 * sombre,
        ["$pp_colour_colour"] = 1 - 0.18 * sombre, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
    })
    Vignette(0.2 * sombre)
end

