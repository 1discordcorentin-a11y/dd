-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_makai_sphere.lua
-- ark_makai_sphere (18/12/2026) : FŪINJUTSU, MAKAI JUJUTSU (sub_makai_jujutsu). Une seule entite du debut a la fin :
--   0 CHARGE    : le sceau violet grandit au sol sous le lanceur (rayon = RayonActuel, lu par tous les clients) ;
--   1 FERMETURE : au relache, les bandelettes montent du bord du sceau et se croisent (fermeture, 0,8 s) ;
--   2 CLOS      : la sphere est fermee. PAROI SOLIDE (maillage de collision en sphere, jupe sous le sol, meme recette
--                 que le dome Doton ark_doton_dome) ; ceux que la technique ne peut pas prendre la traversent (ArkLibres,
--                 NW2 ArkMakaiLibre, toujours suivi de CollisionRulesChanged : lecon du 14/12) ; les enfermes forment un
--                 monde a part (ARK_MONDES.OuvrirGroupe) ; necrose des ennemis toutes les 0,5 s ;
--   3 ECLAT     : la sphere part en morceaux, la paroi tombe, le monde se referme ; retrait 4 s apres.
-- Aucun champ de lanceur reconnu par ARK_MONDES (Caster, Lanceur, Owner...) : la sphere appartient au monde de tous,
-- tout le monde la voit et s'y cogne. Le lanceur est garde dans `mkLanceur` (serveur) et `MkLanceur` (reseau).
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Makai Jujutsu : sphere"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.ArkMakaiSphere = true

local JUPE = 90        -- la paroi descend sous le sol (terrain inegal : pas de passage sous le bord)
local EP = 12          -- la collision est juste a l'interieur des bandelettes
local HAUT = 0.25      -- centre de la sphere : un quart du rayon au-dessus du sol

local function MK() return ARK_MAKAI end
local function Num(v, d) return tonumber(v) or d end

-- Lue des deux cotes, avant toute collision : un joueur que la paroi laisse passer (meme regle que le dome Doton)
local function Accrocher()
    if ARK_MAKAI_ACCROCHE then return end
    ARK_MAKAI_ACCROCHE = true
    hook.Add("ShouldCollide", "ArkMakaiLibre", function(a, b)
        local s, p
        if a.ArkMakaiSphere then s, p = a, b
        elseif b.ArkMakaiSphere then s, p = b, a
        else return end
        local l = s.ArkLibres
        if l and l[p] then return false end
    end)
end

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "MkLanceur")
    self:NetworkVar("Int", 0, "Phase")
    self:NetworkVar("Bool", 0, "Solide")
    self:NetworkVar("Float", 0, "T0")
    self:NetworkVar("Float", 1, "RayonMin")
    self:NetworkVar("Float", 2, "RayonMax")
    self:NetworkVar("Float", 3, "ChargeMax")
    self:NetworkVar("Float", 4, "Rayon")
    self:NetworkVar("Float", 5, "TFige")
    self:NetworkVar("Float", 6, "TFerme")
    self:NetworkVar("Float", 7, "TFin")
    self:NetworkVar("Float", 8, "Duree")
end

--- Rayon (u) : fixe des le relache ; pendant la charge, il grandit du mini au maxi (fige si le chakra manque).
function ENT:RayonActuel(now)
    local r = self:GetRayon()
    if r > 0 then return r end
    now = now or CurTime()
    local fige = self:GetTFige()
    local t = (fige > 0 and math.min(now, fige) or now) - self:GetT0()
    local f = math.Clamp(t / math.max(self:GetChargeMax(), 0.1), 0, 1)
    return Lerp(f, self:GetRayonMin(), self:GetRayonMax())
end

--- Centre de la sphere et rayon.
function ENT:Centre()
    local R = self:RayonActuel()
    return self:GetPos() + Vector(0, 0, R * HAUT), R
end

--- Rayon horizontal de la paroi a la hauteur `h` au-dessus du sol du sceau (nil au-dessus ou au-dessous).
function ENT:RayonA(h, R)
    R = (R or self:RayonActuel()) - EP
    local dz = h - R * HAUT
    if dz * dz >= R * R then return nil end
    return math.sqrt(R * R - dz * dz)
end

--- `p` (joueur) est-il dans la sphere ? Ses pieds sous la paroi, a moins de `marge` u du bord.
function ENT:Contient(p, marge)
    if not IsValid(p) then return false end
    local q, base = p:GetPos(), self:GetPos()
    local h = q.z - base.z
    if h < -60 then return false end
    local rh = self:RayonA(math.max(h, 0) + 36)
    if not rh then return false end
    local dx, dy = q.x - base.x, q.y - base.y                -- sans creer de vecteur (lu a chaque image)
    local r = math.sqrt(dx * dx + dy * dy)
    return r < rh - (marge or 0)
end

-- Maillage de collision : sphere de rayon R - EP, du bas de la jupe au sommet (24 x 9 : ~430 triangles).
local function Maille(R)
    local Rc = R - EP
    local C = R * HAUT
    local nl, nb = 24, 9
    local latMin = math.asin(math.Clamp((-JUPE - C) / Rc, -1, 1))
    local cos, sin, pi = math.cos, math.sin, math.pi
    local v = {}
    local function P(i, j)
        local lon = i / nl * 2 * pi
        local lat = latMin + j / nb * (pi / 2 - latMin)
        return Vector(Rc * cos(lat) * cos(lon), Rc * cos(lat) * sin(lon), C + Rc * sin(lat))
    end
    for i = 0, nl - 1 do
        for j = 0, nb - 1 do
            local a, b, c, d = P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)
            v[#v + 1] = { pos = a } v[#v + 1] = { pos = b } v[#v + 1] = { pos = c }
            if j < nb - 1 then v[#v + 1] = { pos = a } v[#v + 1] = { pos = c } v[#v + 1] = { pos = d } end
        end
    end
    return v
end

function ENT:ConstruireCollision(R)
    self:PhysicsFromMesh(Maille(R))
    self:EnableCustomCollisions(true)
    self:SetMoveType(MOVETYPE_NONE)
    local ph = self:GetPhysicsObject()
    if IsValid(ph) then ph:EnableMotion(false) end
    local b = R + 24
    self:SetCollisionBounds(Vector(-b, -b, -JUPE - 10), Vector(b, b, R * (1 + HAUT) + 24))
    self.mkColR = R
end

function ENT:Initialize()
    self:DrawShadow(false)
    self.ArkLibres = {}
    Accrocher()
    self:SetCustomCollisionCheck(true)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_NONE)
    -- les spheres vivantes, des deux cotes : les crochets du client et la sortie des morts les parcourent sans
    -- chercher dans toutes les entites de la carte a chaque image
    ARK_MAKAI_LISTE = ARK_MAKAI_LISTE or {}
    ARK_MAKAI_LISTE[self] = true
    if CLIENT then self:SetRenderBounds(Vector(-900, -900, -200), Vector(900, 900, 1200)) end
end

-- ═══════════════════════════════════════════════ CLIENT ═══════════════════════════════════════════════════════════
if CLIENT then
    local CurTime, IsValid, Lerp = CurTime, IsValid, Lerp
    local sin, cos, min, max, Clamp, floor = math.sin, math.cos, math.min, math.max, math.Clamp, math.floor
    -- REFONTE DU RENDU (19/12/2026). Slayn : « pas naturel, pas beau », « au sol, la technique, elle rentre dans le sol »,
    -- « l'apparition des bandelettes, elle est pas belle du tout ». Supervision : une MOMIFICATION, pas un panier.
    --   * v6 (supervision 19/12 soir : « dome raye, ruche » -> « une CAGE tissee dans 2 ou 3 sens ») : 22 bandes en
    --     GRANDS CERCLES, le meme calcul que le concept Blender : chacune part du sceau, passe par-dessus et replonge dans
    --     le sol de l'autre cote ; caps au pied de 32 a 86 deg, a gauche et a droite en alternance -> elles se croisent,
    --     ~12 % de jours noirs (couverture_tissage.py) ; le rayon ondule le long de la bande : dessus, dessous, un tissage ;
    --     les couches du dessous plus sombres ; un tiers s'arretent en route, leur bout se decolle et se drape ;
    --     l'ecriture part d'un point different et a une echelle un peu differente sur chaque bande (pas de papier peint) ;
    --   * volume : eclairage du lieu + lumiere de bord la ou la bande se presente de profil ;
    --   * l'ASPECT DU CONCEPT BLENDER du 18/12 (Slayn l'a aime) : encre noire, filets, gros kanji et sceaux en oeil qui luisent
    --     en violet (meme texture) ; une vague plus vive court sur 2 ou 3 bandes a la fois ;
    --   * NAITRE : pendant la charge, les rubans montent du sceau en tourbillon (fins au pied, plus larges en montant,
    --     pointe recourbee vers le centre) ; au relache le tourbillon devient l'enroulement, avec un fouet qui depasse ;
    --   * MOURIR : le coeur s'allume blanc-lilas (eclair de 0,35 s vu entre les bandes, halo devant la sphere), une
    --     dechirure de lumiere court dessus, puis chaque bande lache a son tour en lambeaux inegaux qui partent, se
    --     balancent en feuille morte, tombent, se COUCHENT a plat au sol, y restent ~3 s et s'effilochent (retrait a 7 s) ;
    --   * POSEE : le sol est releve tout autour (32 traces, une fois par sphere) ; les bandes se plantent dans le sol,
    --     un anneau de bandes court au pied, une jupe sombre descend jusqu'au sol en pente, le sceau se couche sur le sol ;
    --   * DEDANS : le noir (le jeu le veut), le revers des bandes qui luit comme dans le concept.
    -- ZERO ALLOCATION PAR IMAGE (OPTIMISATION.md) : tout en nombres, sommets dans une reserve de vecteurs reutilises.
    local DOSSIER = "slayn/arkaia/arkaia_dagues_maudites/"      -- cercle du sceau (Dagues Maudites, meme joueur, art. 5)
    local MAT_CERCLE = CreateMaterial("ArkMakai_Cercle", "UnlitGeneric", {
        ["$basetexture"] = DOSSIER .. "fx_cercle", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
        ["$nocull"] = "1" })
    local MAT_BANDE = Material("slayn/arkaia/arkaia_makai/bande")
    local MAT_ENCRE = Material("slayn/arkaia/arkaia_makai/bande_encre")
    local MAT_OMBRE = Material("slayn/arkaia/arkaia_makai/ombre")
    local MAT_FUMEE = Material("particle/smokesprites_0001")
    local MAT_FENTE = Material("sprites/light_glow02_add")
    local VIOLET = Color(170, 70, 255)

    local RESERVE, LUM, ALP, TU, RIM = {}, {}, {}, {}, {}
    local function Sommet(i)
        local v = RESERVE[i]
        if not v then v = Vector() RESERVE[i] = v end
        return v
    end
    local PX, PY, PZ, NX, NY, NZ, WS = {}, {}, {}, {}, {}, {}, {}   -- l'axe d'une bande, sa normale, sa largeur
    local FENTE = {}
    for i = 0, 16 do FENTE[i] = Vector() end
    local HAUT_Z = Vector(0, 0, 1)
    local TMP, CENTRE = Vector(), Vector()
    local C_COQUE, C_JOUR, C_FUMEE = Color(12, 6, 16, 250), Color(16, 7, 24, 255), Color(30, 12, 40, 120)
    local C_DISQUE, C_CERCLE, C_FENTE = Color(10, 4, 14, 150), Color(VIOLET.r, VIOLET.g, VIOLET.b, 255), Color(205, 130, 255, 255)
    local C_ECLAIR = Color(235, 205, 255, 255)
    local LX, LY, LZ = 0.32, 0.18, 0.93                         -- d'ou vient la lumiere (haut, un peu de cote)
    local CR, CG, CB = 70, 52, 96                                -- teinte du tissu (multiplie la texture) : encre noire violacee
    local CHUTE = 6.2                                           -- lambeaux au sol ~3 s, effiloches a 6,2 s (retrait a 7 s)
    local NB_MAX = 22
    local CAPS = { 32, 44, 56, 70, 86 }                         -- cap au pied (deg au-dessus de l'horizontale)
    local NSOL = 32
    local TAU = 6.2832
    local LAT_SOL = math.asin(-HAUT)                            -- latitude du plan du sceau (centre a R/4 du sol)
    local ANNEAU = { th = 0, larg = 1, ph = 0.7, u0 = 0, ech = 1, sens = 1, couche = 1, long = true, lien = 0.5 }

    local function Lisse(x) x = Clamp(x, 0, 1) return x * x * (3 - 2 * x) end
    -- sortie avec depassement (le fouet qui va trop loin puis revient)
    local function Fouet(x)
        x = Clamp(x, 0, 1)
        local y = x - 1
        return 1 + 2.9 * y * y * y + 1.9 * y * y
    end
    -- largeur le long de la bande : un peu plus fine aux pieds, pleine sur le dome
    local function Profil(s)
        local v = sin(3.1416 * s)
        return 0.5 + 0.5 * (v > 0 and math.sqrt(v) or 0)
    end

    -- les bandes : tirees une fois par sphere (graine = index), en nombres. Chacune est un grand cercle de la sphere :
    -- P au pied (sur le plan du sceau, longitude th), D la direction de depart (cap be, a gauche ou a droite).
    local function Bandes(self)
        if self.mkBandes then return self.mkBandes end
        local b = {}
        local g = self:EntIndex() * 7919 + 17
        local function rnd() g = (g * 1103515245 + 12345) % 2147483648 return g / 2147483648 end
        local cl, sl = cos(LAT_SOL), sin(LAT_SOL)
        for i = 1, NB_MAX do
            local th = (i - 1) / NB_MAX * TAU + (rnd() - 0.5) * 0.25          -- ou elle sort du sceau
            local sg = (i % 2 == 0) and 1 or -1                               -- part vers la gauche ou vers la droite
            local be = math.rad(CAPS[(i % #CAPS) + 1] + (rnd() - 0.5) * 8)
            local cb, sb, ct, st = cos(be), sin(be), cos(th), sin(th)
            local px, py, pz = cl * ct, cl * st, sl
            local dx, dy, dz = -sg * cb * st - sb * sl * ct, sg * cb * ct - sb * sl * st, sb * cl
            local bout = rnd() < 0.34
            b[i] = {
                th = th, px = px, py = py, pz = pz, dx = dx, dy = dy, dz = dz,
                ax = py * dz - pz * dy, ay = pz * dx - px * dz, az = px * dy - py * dx,   -- le travers (normale du plan)
                tf = 2 * math.atan2(sb * cl, sl),                       -- angle ou le cercle revient au plan du sceau
                fin = bout and (0.62 + rnd() * 0.23) or 1,             -- les bandes a bout libre s'arretent en route
                larg = 0.85 + rnd() * 0.35,
                ph = rnd() * 6.28, vit = 0.6 + rnd() * 0.6,
                del = rnd() * 0.25,                                    -- retard au jaillissement
                u0 = rnd(), ech = 0.85 + rnd() * 0.3,                  -- l'ecriture : debut et echelle propres a la bande
                sens = rnd() < 0.5 and -1 or 1,                        -- elle glisse dans un sens ou dans l'autre
                lien = rnd(),                                          -- quand elle lache a l'eclat
                bout = bout,                                           -- son bout se decolle et se drape
                long = rnd() < 0.25,                                   -- a l'eclat : un long ruban qui se deroule
                couche = rnd(),                                        -- 0 = dessous, 1 = dessus (melangees : tissage)
            }
        end
        self.mkBandes = b
        return b
    end

    --- Le sol au pied de la sphere, releve une fois (32 traces) : la sphere se pose, meme en pente.
    local function Sol(self)
        local s = self.mkSol
        if s then return s end
        local R = self:GetRayonMax()
        if not R or R <= 0 then return nil end
        local base = self:GetPos()
        local bx, by, bz = base.x, base.y, base.z
        s = { n = Vector(0, 0, 1), z = {} }
        local rp = R * 0.968
        for i = 0, NSOL - 1 do
            local a = i / NSOL * TAU
            local x, y = bx + cos(a) * rp, by + sin(a) * rp
            -- jusqu'a 1,6 R sous le sceau : au bord d'un talus, le sol peut etre bien plus bas (sinon la sphere flotte)
            local tr = util.TraceLine({ start = Vector(x, y, bz + 200), endpos = Vector(x, y, bz - R * 1.6),
                mask = MASK_SOLID_BRUSHONLY })
            s.z[i] = tr.StartSolid and bz or (tr.Hit and tr.HitPos.z or bz - R * 1.6)
        end
        local tr = util.TraceLine({ start = Vector(bx, by, bz + 40), endpos = Vector(bx, by, bz - 120),
            mask = MASK_SOLID_BRUSHONLY })
        if tr.Hit and not tr.StartSolid and tr.HitNormal.z > 0.5 then s.n = Vector(tr.HitNormal.x, tr.HitNormal.y, tr.HitNormal.z) end
        self.mkSol = s
        return s
    end

    local function SolA(s, lon, bz)
        if not s then return bz end
        local f = (lon % TAU) / TAU * NSOL
        local i = floor(f)
        local t = f - i
        local a, b = s.z[i % NSOL], s.z[(i + 1) % NSOL]
        return a + (b - a) * t
    end

    --- Point s (0..1) de la bande : son grand cercle, du pied jusqu'a l'autre pied (ou jusqu'a son bout libre).
    local function Arc(b, s, r, cx, cy, cz, now, sol, bz)
        local t = s * b.tf * b.fin
        local c, sn = cos(t), sin(t)
        local nx, ny, nz = b.px * c + b.dx * sn, b.py * c + b.dy * sn, b.pz * c + b.dz * sn
        -- dessus, dessous : le rayon ondule le long de la bande, les croisements alternent comme un tissage ; plis lents
        local rr = r * (1.008 + 0.008 * b.couche + 0.01 * sin(t * 2.6 + b.ph)
            + 0.004 * sin(t * 11 + b.ph * 2 + now * 0.6) + 0.003 * sin(now * b.vit + b.ph))
        local x, y, z = cx + nx * rr, cy + ny * rr, cz + nz * rr
        -- les pieds se plantent dans le sol, meme en pente
        local f = 0
        if s < 0.08 then f = 1 - s / 0.08 elseif b.fin >= 1 and s > 0.92 then f = (s - 0.92) / 0.08 end
        if f > 0 then
            z = z + (max(SolA(sol, math.atan2(ny, nx), bz) - 10, bz - r * 0.5) - z) * f * f
        end
        return x, y, z, nx, ny, nz
    end

    --- Point u (0..1) d'un ruban qui monte du sceau en tourbillon pendant la charge.
    local function Tourbillon(b, u, r, cx, cy, bz, now, sol, rfrac)
        local lon = b.th + u * 1.7 + 0.12 * sin(now * 2 + b.ph)
        local rho = r * (1 - 0.15 * u - 0.4 * u * u * u)       -- la pointe se recourbe vers le centre
        local zb = bz + (SolA(sol, lon, bz) - bz) * rfrac - 6
        local x, y = cx + cos(lon) * rho, cy + sin(lon) * rho
        local z = zb + u * r * 0.6 + r * 0.025 * sin(now * 3 + u * 6 + b.ph) * u
        local k = u * 0.7
        local nx, ny, nz = cos(lon) * (1 - k), sin(lon) * (1 - k), k
        local l = math.sqrt(nx * nx + ny * ny + nz * nz)
        return x, y, z, nx / l, ny / l, nz / l
    end

    --- Le bout libre : il se decolle de la peau et se drape vers le bas, en se balancant (points n+1..n+6).
    local function Queue(b, n, r, cx, cy, cz, now)
        local t0 = b.tf * b.fin
        local m = 6
        for j = 1, m do
            local f = j / m
            local t = t0 + 0.1 * j
            local c, sn = cos(t), sin(t)
            local nx, ny, nz = b.px * c + b.dx * sn, b.py * c + b.dy * sn, b.pz * c + b.dz * sn
            local rr = r * (1.02 + 0.1 * f)
            local bal = sin(now * 1.7 + b.ph + j * 0.6) * 0.05 * r * f
            PX[n + j] = cx + nx * rr + b.ax * bal
            PY[n + j] = cy + ny * rr + b.ay * bal
            PZ[n + j] = cz + nz * rr + b.az * bal - r * 0.16 * f * f
            NX[n + j], NY[n + j], NZ[n + j] = nx, ny, nz
            WS[n + j] = 0.5 * (1 - 0.4 * f)
        end
        return n + m
    end

    --- Pose les quads de la bande (axe dans PX..NZ, largeurs dans WS, n+1 points) a partir du quad q ; rend q.
    --- W : demi-largeur ; gb : lueur de la bande ; lam : temps depuis sa dechirure (nil = intacte) ; reste : effilochage.
    local function Poser(b, n, q, W, now, defile, lumiere, sol, bz, cx, cy, ox, oy, oz, gb, lam, reste)
        local la = 0
        local morceau, h = 0, 0
        local seuil = b.long and 0.06 or 0.22
        local thi = floor(b.th * 1000)
        for k = 0, n - 1 do
            local ax, ay, az = PX[k], PY[k], PZ[k]
            local bx2, by2, bz2 = PX[k + 1], PY[k + 1], PZ[k + 1]
            local tx, ty, tz = bx2 - ax, by2 - ay, bz2 - az
            local tl = math.sqrt(tx * tx + ty * ty + tz * tz)
            if tl > 0.01 then
                tx, ty, tz = tx / tl, ty / tl, tz / tl
                local nx, ny, nz = NX[k], NY[k], NZ[k]
                local wx, wy, wz = ty * nz - tz * ny, tz * nx - tx * nz, tx * ny - ty * nx
                local wl = math.sqrt(wx * wx + wy * wy + wz * wz)
                if wl < 0.001 then wx, wy, wz, wl = 0, 0, 1, 1 end
                wx, wy, wz = wx / wl, wy / wl, wz / wl
                local tw = 0.12 * sin(k * 0.7 + b.ph + now * 0.5)        -- un peu de vrille, sans montrer la tranche
                local ct, st = cos(tw), sin(tw)
                wx, wy, wz = wx * ct + nx * st, wy * ct + ny * st, wz * ct + nz * st
                local w = W * b.larg * WS[k]
                local ex, ey, ez = wx * w, wy * w, wz * w
                local p0x, p0y, p0z, p1x, p1y, p1z = ax, ay, az, bx2, by2, bz2
                local a = 1
                local lie = 0
                if lam then
                    -- coupes inegales : 1 a 6 segments, quelques longs rubans
                    local hv = ((k * 37 + thi) % 101) / 101
                    if hv < seuil then morceau = morceau + 1 a = 0 end
                    h = ((morceau * 53 + thi) % 29) / 29
                    if lam > 0 then
                        -- le lambeau part, freine dans l'air, se balance en feuille morte, tombe
                        local zs = SolA(sol, math.atan2(p0y - cy, p0x - cx), bz) + 2 + 3 * h
                        local c = 2
                        local e1 = 1 - math.exp(-c * lam)
                        local v0 = 140 + 180 * h
                        local vz0, vt = 40 + 160 * h, 300 + 80 * h
                        -- l'instant ou il touche le sol (estime) : il s'y couche a plat et y reste
                        local tsol = (p0z - zs + (vz0 + vt) / c) / vt
                        lie = Lisse((lam - tsol + 0.1) / 0.35)
                        local il = 1 - lie
                        local bal = sin(lam * (2.4 + 2 * h) + morceau) * 40 * e1 * il
                        p0x = p0x + nx * v0 / c * e1 + wx * bal
                        p0y = p0y + ny * v0 / c * e1 + wy * bal
                        p0z = max(zs, p0z + (vz0 + vt) / c * e1 - vt * lam + wz * bal)
                        -- couche : le segment et sa largeur passent a l'horizontale
                        local hl = math.sqrt(tx * tx + ty * ty)
                        local hx, hy = 1, 0
                        if hl > 0.05 then hx, hy = tx / hl, ty / hl end
                        p1x = p0x + (tx * il + hx * lie) * tl
                        p1y = p0y + (ty * il + hy * lie) * tl
                        p1z = max(zs, p0z + tz * tl * il)
                        local ang = 0.9 * sin(lam * (2.8 + 2 * h) + morceau) * e1 * il
                        local ca, sa = cos(ang), sin(ang)
                        ex, ey, ez = ex * ca + nx * w * sa, ey * ca + ny * w * sa, ez * ca + nz * w * sa
                        ex, ey, ez = ex * il - hy * w * lie, ey * il + hx * w * lie, ez * il
                        nx, ny, nz = nx * il, ny * il, nz * il + lie
                    end
                    ex, ey, ez = ex * reste, ey * reste, ez * reste
                    if reste <= 0.04 then a = 0 end
                end
                if a > 0 then
                    local d = nx * LX + ny * LY + nz * LZ
                    local l = (0.42 + 0.58 * Clamp(d * 0.5 + 0.5, 0, 1)) * lumiere * (0.6 + 0.4 * b.couche)
                    -- lumiere de bord : la ou la bande se presente de profil (le volume, la separation du ciel)
                    local vx, vy, vz = ox - p0x, oy - p0y, oz - p0z
                    local vl = math.sqrt(vx * vx + vy * vy + vz * vz)
                    local ndv = vl > 1 and (nx * vx + ny * vy + nz * vz) / vl or 1
                    if ndv < 0 then ndv = -ndv end
                    local rim = 1 - ndv
                    q = q + 1
                    local j = q * 4
                    Sommet(j - 3):SetUnpacked(p0x - ex, p0y - ey, p0z - ez)
                    Sommet(j - 2):SetUnpacked(p0x + ex, p0y + ey, p0z + ez)
                    Sommet(j - 1):SetUnpacked(p1x + ex, p1y + ey, p1z + ez)
                    Sommet(j):SetUnpacked(p1x - ex, p1y - ey, p1z - ez)
                    LUM[q], RIM[q] = l, rim * rim * rim
                    local w2 = W * b.larg * 2
                    TU[q * 2 - 1] = b.u0 + la / (w2 * 16) * b.ech + defile * b.sens
                    TU[q * 2] = b.u0 + (la + tl) / (w2 * 16) * b.ech + defile * b.sens
                    -- la lueur court le long de la bande, dans les seuls kanji (plus faible sur un lambeau couche)
                    local vg = sin(k / n * 9 - now * 2.2 + b.ph)
                    vg = vg > 0 and vg * vg * vg * vg or 0
                    ALP[q] = gb * (0.7 + 0.3 * vg) * (1 - 0.5 * lie)
                end
            end
            la = la + tl
        end
        return q
    end

    --- Les deux passes : le tissu (alpha test, eclaire + bord), puis la lueur des seuls quads qui luisent.
    local function Dessiner(q, lueur, flash)
        if q == 0 then return end
        render.SetMaterial(MAT_BANDE)
        -- dans la passe translucide, le tissu n'ecrit pas la profondeur d'office : on la force (les bandes se cachent
        -- entre elles et la lueur de celles de derriere ne traverse plus)
        render.OverrideDepthEnable(true, true)
        mesh.Begin(MATERIAL_QUADS, q)
        for n = 1, q do
            local j, l, rim = n * 4, LUM[n], RIM[n]
            local r, g, bb = min(255, CR * l + 150 * rim + 170 * flash), min(255, CG * l + 105 * rim + 125 * flash), min(255, CB * l + 170 * rim + 190 * flash)
            local u0, u1 = TU[n * 2 - 1], TU[n * 2]
            mesh.Position(RESERVE[j - 3]) mesh.TexCoord(0, u0, 0) mesh.Color(r, g, bb, 255) mesh.AdvanceVertex()
            mesh.Position(RESERVE[j - 2]) mesh.TexCoord(0, u0, 1) mesh.Color(r, g, bb, 255) mesh.AdvanceVertex()
            mesh.Position(RESERVE[j - 1]) mesh.TexCoord(0, u1, 1) mesh.Color(r, g, bb, 255) mesh.AdvanceVertex()
            mesh.Position(RESERVE[j]) mesh.TexCoord(0, u1, 0) mesh.Color(r, g, bb, 255) mesh.AdvanceVertex()
        end
        mesh.End()
        render.OverrideDepthEnable(false)
        if lueur <= 0.01 then return end
        local lg = min(lueur, 1) * 255                          -- la lueur ne depasse jamais le plein
        local ng = 0
        for n = 1, q do if ALP[n] * lg > 8 then ng = ng + 1 end end
        if ng == 0 then return end
        render.SetMaterial(MAT_ENCRE)
        mesh.Begin(MATERIAL_QUADS, ng)
        for n = 1, q do
            local a = ALP[n] * lg
            if a > 8 then
                local j, u0, u1 = n * 4, TU[n * 2 - 1], TU[n * 2]
                mesh.Position(RESERVE[j - 3]) mesh.TexCoord(0, u0, 0) mesh.Color(178, 92, 255, a) mesh.AdvanceVertex()
                mesh.Position(RESERVE[j - 2]) mesh.TexCoord(0, u0, 1) mesh.Color(178, 92, 255, a) mesh.AdvanceVertex()
                mesh.Position(RESERVE[j - 1]) mesh.TexCoord(0, u1, 1) mesh.Color(178, 92, 255, a) mesh.AdvanceVertex()
                mesh.Position(RESERVE[j]) mesh.TexCoord(0, u1, 0) mesh.Color(178, 92, 255, a) mesh.AdvanceVertex()
            end
        end
        mesh.End()
    end

    --- Toutes les bandes d'une phase (+ l'anneau du pied). etat : "charge", "ferme", "clos", "eclat" ; p : 0..1 ;
    --- te : secondes depuis l'eclat ; ancre : 0..1 (l'anneau du pied).
    local function Rubans(self, cx, cy, cz, bz, R, segsTour, etat, p, dedans, te, ancre, eclair)
        local bandes = Bandes(self)
        local sol = Sol(self)
        local now = CurTime()
        local W = max(40, R * 0.1)
        local ox, oy, oz = EyePos():Unpack()
        CENTRE:SetUnpacked(cx, cy, cz)
        local lc = render.GetLightColor(CENTRE)
        local amb = Clamp((lc.x + lc.y + lc.z) / 3 * 2.4, 0.22, 1.15)
        local lumiere = (dedans and 0.55 or 1) * amb
        local jour = dedans and 0 or Clamp((amb - 0.45) / 0.5, 0, 1)   -- de jour, la lueur monte (sinon violet sur noir)
        local defile = now * 0.03                                -- l'ecriture glisse lentement le long des bandes
        local rmax = self:GetRayonMax()
        local rfrac = (rmax and rmax > 0) and Clamp(R / rmax, 0, 1) or 1
        local q = 0
        for idx = 1, NB_MAX do
            local b = bandes[idx]
            -- toutes les bandes luisent (le concept) ; une vague plus vive passe sur 2 ou 3 bandes a la fois
            local gb = sin(now * 0.9 - b.couche * TAU * 2)
            gb = min(1, 0.55 + 0.2 * jour + 0.45 * (gb > 0 and gb ^ 10 or 0))
            local n = max(6, floor(b.tf * b.fin / TAU * segsTour))
            if etat == "charge" then
                local sortie = Clamp(p * 1.5 - b.del * 2, 0, 1)
                if sortie > 0 then
                    local m = max(4, floor(segsTour * 0.5))
                    local long = Lisse(sortie)
                    for k = 0, m do
                        local u = k / m * long
                        PX[k], PY[k], PZ[k], NX[k], NY[k], NZ[k] = Tourbillon(b, u, R, cx, cy, bz, now, sol, rfrac)
                        WS[k] = (0.2 + 0.8 * k / m) * (k == m and 0.55 or 1)   -- nait fin, s'elargit en montant
                    end
                    q = Poser(b, m, q, W * (0.45 + 0.55 * sortie), now, defile, lumiere, sol, bz, cx, cy, ox, oy, oz,
                        max(gb, 0.3 * sortie), nil, 1)
                end
            elseif etat == "ferme" then
                local x = Clamp((p - b.del) / (1 - b.del * 0.9), 0, 1)
                local fin = min(1, 0.08 + 0.92 * Fouet(x))
                local m = max(4, floor(n * fin))
                local kb = Lisse(x / 0.4)                            -- le tourbillon devient l'enroulement
                local fq = (1 - x) * 1.2
                for k = 0, m do
                    local s = fin * k / m
                    local x1, y1, z1, nx1, ny1, nz1 = Arc(b, s, R, cx, cy, cz, now, sol, bz)
                    local qd = k / m
                    local f = 1 + fq * qd * qd * qd * 0.18                -- le bout qui jaillit depasse puis se rattrape
                    x1, y1, z1 = cx + (x1 - cx) * f, cy + (y1 - cy) * f, cz + (z1 - cz) * f
                    if kb < 1 then
                        local x0, y0, z0, nx0, ny0, nz0 = Tourbillon(b, k / m, R, cx, cy, bz, now, sol, 1)
                        x1, y1, z1 = x0 + (x1 - x0) * kb, y0 + (y1 - y0) * kb, z0 + (z1 - z0) * kb
                        nx1, ny1, nz1 = nx0 + (nx1 - nx0) * kb, ny0 + (ny1 - ny0) * kb, nz0 + (nz1 - nz0) * kb
                        local l = math.sqrt(nx1 * nx1 + ny1 * ny1 + nz1 * nz1)
                        if l > 0.001 then nx1, ny1, nz1 = nx1 / l, ny1 / l, nz1 / l end
                    end
                    PX[k], PY[k], PZ[k], NX[k], NY[k], NZ[k] = x1, y1, z1, nx1, ny1, nz1
                    WS[k] = Profil(s) * (k == m and 0.6 or 1)
                end
                q = Poser(b, m, q, W, now, defile, lumiere, sol, bz, cx, cy, ox, oy, oz, max(gb, (1 - x) * 0.7), nil, 1)
            else
                local fige = etat == "eclat" and self:GetTFin() or now
                for k = 0, n do
                    local s = k / n
                    PX[k], PY[k], PZ[k], NX[k], NY[k], NZ[k] = Arc(b, s, R, cx, cy, cz, fige, sol, bz)
                    WS[k] = Profil(s)
                end
                local m = n
                if b.bout then m = Queue(b, n, R, cx, cy, cz, fige) end
                if etat == "clos" then
                    q = Poser(b, m, q, W, now, defile, lumiere, sol, bz, cx, cy, ox, oy, oz, gb, nil, 1)
                else
                    -- chaque bande lache a son tour, apres la dechirure
                    local lam = te - (0.12 + b.lien * 0.35)
                    local reste = Clamp(CHUTE - te, 0, 1)
                    local g2 = te < 0.4 and max(gb, 1 - te / 0.4) or gb * reste
                    q = Poser(b, m, q, W, now, defile, lumiere, sol, bz, cx, cy, ox, oy, oz, g2, lam > 0 and lam or nil, reste)
                end
            end
        end
        -- l'anneau de bandes plante au pied, qui suit le sol
        if ancre > 0 and sol then
            local rp = R * 0.985
            for i = 0, NSOL do
                local a = i / NSOL * TAU
                local ca, sa = cos(a), sin(a)
                PX[i], PY[i] = cx + ca * rp, cy + sa * rp
                PZ[i] = SolA(sol, a, bz) + R * 0.035 + 4 * sin(a * 5 + now * 0.7)
                NX[i], NY[i], NZ[i] = ca, sa, 0
                WS[i] = ancre
            end
            q = Poser(ANNEAU, NSOL, q, R * 0.045, now, defile, lumiere, sol, bz, cx, cy, ox, oy, oz, 0, nil, 1)
        end
        Dessiner(q, dedans and 1 or 0.85 + 0.15 * jour, eclair or 0)   -- a l eclat, la lumiere du coeur eclaire aussi le tissu
    end

    --- Le sceau couche sur le sol (meme en pente) : tache d'encre ronde, cercle.
    local function Sceau(sol, bx, by, bz, r, now, a, f)
        if a <= 0 then return end
        local n = sol and sol.n or HAUT_Z
        render.SetMaterial(MAT_OMBRE)
        TMP:SetUnpacked(bx + n.x * 2, by + n.y * 2, bz + n.z * 2)
        C_DISQUE.a = (120 + 110 * f) * a
        render.DrawQuadEasy(TMP, n, r * 2.3, r * 2.3, C_DISQUE, 0)
        render.SetMaterial(MAT_CERCLE)
        TMP:SetUnpacked(bx + n.x * 3, by + n.y * 3, bz + n.z * 3)
        C_CERCLE.a = (90 + 110 * f) * a
        render.DrawQuadEasy(TMP, n, r * 2, r * 2, C_CERCLE, (now * 9) % 360)
        TMP:SetUnpacked(bx + n.x * 3.5, by + n.y * 3.5, bz + n.z * 3.5)
        C_CERCLE.a = 90 * a
        render.DrawQuadEasy(TMP, n, r * 1.25, r * 1.25, C_CERCLE, (-now * 14) % 360)
    end

    --- La ou le sol descend sous le sceau (pente, talus), des bandelettes pendent du pied de la sphere jusqu'au sol,
    --- cote a cote (une par case de sol) : elle reste posee, jamais de jour dessous. a : 0..1, elles descendent du pied.
    local function Jupe(sol, cx, cy, bz, R, a, now)
        if not sol or a <= 0 then return end
        local rp = R * 0.968
        local nq = 0
        for i = 0, NSOL - 1 do
            if sol.z[i] < bz - 4 or sol.z[(i + 1) % NSOL] < bz - 4 then nq = nq + 1 end
        end
        if nq == 0 then return end
        local larg = TAU * rp / NSOL
        local top = bz + R * 0.06
        render.OverrideDepthEnable(true, true)
        for passe = 1, 2 do
            render.SetMaterial(passe == 1 and MAT_BANDE or MAT_ENCRE)
            mesh.Begin(MATERIAL_QUADS, nq)
            for i = 0, NSOL - 1 do
                local z0, z1 = sol.z[i], sol.z[(i + 1) % NSOL]
                if z0 < bz - 4 or z1 < bz - 4 then
                    local a0, a1 = i / NSOL * TAU, (i + 1) / NSOL * TAU
                    local x0, y0 = cx + cos(a0) * rp, cy + sin(a0) * rp
                    local x1, y1 = cx + cos(a1) * rp, cy + sin(a1) * rp
                    local b0 = top + (min(z0, bz) - 12 - top) * a
                    local b1 = top + (min(z1, bz) - 12 - top) * a
                    local u0 = i * 0.37 + now * 0.03
                    local ub0, ub1 = u0 + (top - b0) / (larg * 16), u0 + (top - b1) / (larg * 16)
                    local r, g, bb, al = CR * 0.45, CG * 0.45, CB * 0.45, 255
                    if passe == 2 then r, g, bb, al = 178, 92, 255, 90 end
                    TMP:SetUnpacked(x0, y0, top) mesh.Position(TMP) mesh.TexCoord(0, u0, 0) mesh.Color(r, g, bb, al) mesh.AdvanceVertex()
                    TMP:SetUnpacked(x1, y1, top) mesh.Position(TMP) mesh.TexCoord(0, u0, 1) mesh.Color(r, g, bb, al) mesh.AdvanceVertex()
                    TMP:SetUnpacked(x1, y1, b1) mesh.Position(TMP) mesh.TexCoord(0, ub1, 1) mesh.Color(r, g, bb, al) mesh.AdvanceVertex()
                    TMP:SetUnpacked(x0, y0, b0) mesh.Position(TMP) mesh.TexCoord(0, ub0, 0) mesh.Color(r, g, bb, al) mesh.AdvanceVertex()
                end
            end
            mesh.End()
            if passe == 1 then render.OverrideDepthEnable(false) end
        end
    end

    --- La dechirure : une ligne de lumiere court sur la sphere d'un bord a l'autre en 0,15 s, puis s'eteint.
    local function Fente(self, cx, cy, cz, R, te)
        if te > 0.5 then return end
        local prog = Clamp(te / 0.15, 0, 1)
        local a = te < 0.15 and 1 or Clamp(1 - (te - 0.15) / 0.35, 0, 1)
        local th0 = (self:EntIndex() * 1.7) % TAU
        local hx, hy = cos(th0), sin(th0)
        local a0 = LAT_SOL
        local a1 = a0 + (3.1416 - 2 * LAT_SOL) * prog
        local m = 16
        render.SetMaterial(MAT_FENTE)
        C_FENTE.a = 255 * a
        render.StartBeam(m + 1)
        for i = 0, m do
            local al = a0 + (a1 - a0) * i / m
            local ca, sa = cos(al), sin(al)
            local rr = R * 1.035
            local v = FENTE[i]
            v:SetUnpacked(cx + hx * ca * rr, cy + hy * ca * rr, cz + sa * rr)
            render.AddBeam(v, R * 0.09 * (0.6 + 0.4 * sin(i * 1.3)), i / m, C_FENTE)
        end
        render.EndBeam()
    end

    --- La peau sous les bandes, dessinee AVANT elles et qui ECRIT la profondeur (sinon, translucide, elle recouvrait
    --- tout le tissu : 19/12, sphere fermee = boule noire, kanji au bord seulement). Dehors : sombre, coupee sous le
    --- plan du sceau (en pente, son ventre pendait sous le sol ; la jupe ferme jusqu'au sol). Dedans : noir violace.
    --- eclair : 0..1, le coeur s'allume blanc-lilas a l'eclat (vu entre les bandes).
    local function Coque(c, R, a, dedans, bz, eclair)
        if a <= 0 then return end
        render.SetColorMaterial()
        local ecrit = a >= 0.5
        if ecrit then render.OverrideDepthEnable(true, true) end
        if dedans then
            C_JOUR.r, C_JOUR.g, C_JOUR.b = floor(16 + 60 * eclair), floor(7 + 25 * eclair), floor(24 + 90 * eclair)
            C_JOUR.a = 255 * a
            render.DrawSphere(c, -R * 1.05, 30, 22, C_JOUR)
        else
            local avant = render.EnableClipping(true)
            render.PushCustomClipPlane(HAUT_Z, bz - 14)
            C_COQUE.r, C_COQUE.g, C_COQUE.b = floor(12 + 60 * eclair), floor(6 + 25 * eclair), floor(16 + 90 * eclair)
            C_COQUE.a = ecrit and 255 or 250 * a
            render.DrawSphere(c, R * 0.955, 30, 22, C_COQUE)
            render.PopCustomClipPlane()
            render.EnableClipping(avant)
        end
        if ecrit then render.OverrideDepthEnable(false) end
    end

    --- L'eclair du coeur : un grand halo blanc-lilas pose devant la sphere, cote regard (lisible de jour comme de nuit).
    local function Eclair(cx, cy, cz, R, e)
        if e <= 0.01 then return end
        local ox, oy, oz = EyePos():Unpack()
        -- le coeur est bas et au centre (le concept) ; la lumiere baisse vers les bords et deborde en voile
        local hz = cz - R * 0.12
        local vx, vy, vz = ox - cx, oy - cy, oz - hz
        local l = math.sqrt(vx * vx + vy * vy + vz * vz)
        if l < 1 then return end
        local d = min(R * 1.22, l * 0.5)                                  -- devant les bouts drapes (1,12 R)
        TMP:SetUnpacked(cx + vx / l * d, cy + vy / l * d, hz + vz / l * d)
        render.SetMaterial(MAT_FENTE)
        C_ECLAIR.r, C_ECLAIR.g, C_ECLAIR.b, C_ECLAIR.a = floor(150 * e), floor(90 * e), floor(210 * e), floor(255 * e)
        render.DrawSprite(TMP, R * 5.2, R * 4.2, C_ECLAIR)                 -- le voile
        C_ECLAIR.r, C_ECLAIR.g, C_ECLAIR.b = floor(215 * e), floor(160 * e), floor(255 * e)
        render.DrawSprite(TMP, R * 2.7, R * 2.3, C_ECLAIR)                 -- le halo lilas
        C_ECLAIR.r, C_ECLAIR.g, C_ECLAIR.b = floor(255 * e), floor(245 * e), floor(255 * e)
        render.DrawSprite(TMP, R * 1.6, R * 1.3, C_ECLAIR)                 -- le coeur blanc, tres vif (deux couches)
        render.DrawSprite(TMP, R * 0.8, R * 0.65, C_ECLAIR)
    end

    --- Brume au sol : elle suinte du sceau puis entre les bandes, et se disperse a l'eclat.
    local function Fumee(bx, by, bz, R, a, haut, ecart)
        render.SetMaterial(MAT_FUMEE)
        local now = CurTime()
        local n = 16
        C_FUMEE.a = 120 * a
        for i = 1, n do
            local an = i / n * 6.2832 + now * 0.05 * ((i % 2 == 0) and 1 or -1)
            local r = R * (0.3 + 0.62 * ((i * 37) % 11) / 11) * (ecart or 1)
            TMP:SetUnpacked(bx + cos(an) * r, by + sin(an) * r, bz + (haut or 18) + sin(now * 0.8 + i) * 6)
            render.DrawSprite(TMP, R * 0.55, R * 0.24, C_FUMEE)
        end
    end

    function ENT:Draw() end

    function ENT:DrawTranslucent()
        local ph = self:GetPhase()
        local now = CurTime()
        local R = self:RayonActuel(now)
        local base = self:GetPos()
        local bx, by, bz = base.x, base.y, base.z
        local cx, cy, cz = bx, by, bz + R * HAUT
        CENTRE:SetUnpacked(cx, cy, cz)
        local dedans = self:Contient(LocalPlayer())
        local dist = EyePos():Distance(CENTRE)
        -- LOD : segments par tour selon la distance (la taille de l'effet ne change jamais)
        local segsTour = 24
        if dist > 6000 then segsTour = 10 elseif dist > 2500 then segsTour = 15 end
        local sol = Sol(self)
        if ph == 0 then
            local f = Clamp((now - self:GetT0()) / max(self:GetChargeMax(), 0.1), 0, 1)
            Sceau(sol, bx, by, bz, R, now, 1, f)
            Fumee(bx, by, bz, R, 0.6 + 0.4 * f, 12, 0.9)
            Rubans(self, cx, cy, cz, bz, R, segsTour, "charge", f, dedans, 0, 0)
            return
        end
        local ferme = MK() and MK().Interne("fermeture", 0.8) or 0.8
        if ph == 1 then
            local p = Clamp((now - self:GetTFerme()) / max(ferme, 0.05), 0, 1)
            Sceau(sol, bx, by, bz, R, now, 1 - 0.4 * p, 1)
            -- la peau d'abord (elle ecrit la profondeur : les bandes de derriere restent cachees), les bandes ensuite
            Coque(CENTRE, R, Lisse((p - 0.45) / 0.55), dedans, bz, 0)
            Rubans(self, cx, cy, cz, bz, R, segsTour, "ferme", p, dedans, 0, Lisse((p - 0.3) / 0.5))
            Jupe(sol, cx, cy, bz, R, Lisse((p - 0.4) / 0.6), now)
            Fumee(bx, by, bz, R, 1, 20, 1)
            return
        end
        if ph == 2 then
            Sceau(sol, bx, by, bz, R, now, 0.6, 1)
            Coque(CENTRE, R, 1, dedans, bz, 0)
            Rubans(self, cx, cy, cz, bz, R, segsTour, "clos", 1, dedans, 0, 1)
            Jupe(sol, cx, cy, bz, R, 1, now)
            if dedans or dist < R then Fumee(bx, by, bz, R, 1, 20, 1) end
            return
        end
        -- eclat : le coeur s'allume, la dechirure court, les bandes lachent en lambeaux qui tombent et se couchent au sol
        local te = now - self:GetTFin()
        if te >= CHUTE then return end
        local eclair = te < 0.05 and te / 0.05 or Clamp(1 - (te - 0.05) / 0.4, 0, 1)
        Sceau(sol, bx, by, bz, R, now, 0.6 * Clamp(1 - te / 1.5, 0, 1), 1)
        Coque(CENTRE, R, max(0, 1 - max(0, te - 0.15) * 4) ^ 2, dedans, bz, eclair)
        Rubans(self, cx, cy, cz, bz, R, segsTour, "eclat", 1, dedans, te, Clamp(1 - (te - 0.3) / 0.6, 0, 1), eclair)
        Jupe(sol, cx, cy, bz, R, Clamp(1 - (te - 0.12) * 4, 0, 1), now)
        Fente(self, cx, cy, cz, R, te)
        Eclair(cx, cy, cz, R, eclair)
        Fumee(bx, by, bz, R, (1 - te / CHUTE) * 1.2, 30 + 120 * te / CHUTE, 1 + 0.6 * te / CHUTE)
    end

    -- sons joues par CE client (la sphere n'a pas de proprietaire : ceux du serveur ne passeraient pas la garde des
    -- mondes pour les enfermes), selon la phase
    local function Jouer(self, cle, niveau, volume)
        local s = MK() and MK().Interne(cle)
        if isstring(s) then self:EmitSound(s, niveau or 80, 100, volume or 1) end
    end

    function ENT:Think()
        local now = CurTime()
        local ph = self:GetPhase()
        local R = self:GetRayon()
        if R > 0 then
            local b = R + 64
            self:SetRenderBounds(Vector(-b, -b, -JUPE - 10), Vector(b, b, R * (1 + HAUT) + 64))
            -- paroi construite au client une fois le rayon connu (prediction du mouvement)
            if not self.mkColTentee then
                self.mkColTentee = true
                self:ConstruireCollision(R)
                self:SetSolid(SOLID_NONE)
            end
        elseif ph == 0 then
            local r = self:RayonActuel(now) + 64
            self:SetRenderBounds(Vector(-r, -r, -64), Vector(r, r, 256))
        end
        local s = self:GetSolide()
        if s ~= self._solide then
            self._solide = s
            self:SetSolid(s and SOLID_VPHYSICS or SOLID_NONE)
        end
        -- la marque NW2 du serveur n'est relue qu'ici ; la liste de ShouldCollide change ici, puis CollisionRulesChanged
        local l, change = self.ArkLibres, false
        if not l then l = {} self.ArkLibres = l end
        for _, p in player.Iterator() do
            local libre = p:GetNW2Entity("ArkMakaiLibre") == self or nil
            if l[p] ~= libre then l[p] = libre change = true end
        end
        for p in pairs(l) do if not IsValid(p) then l[p] = nil end end
        if change then self:CollisionRulesChanged() end
        -- les sons, a chaque changement de phase
        if ph ~= self.mkPh then
            local avant = self.mkPh
            self.mkPh = ph
            if ph == 0 then
                local son = MK() and MK().Interne("son_charge")
                if isstring(son) then
                    self.mkBoucle = CreateSound(self, son)
                    if self.mkBoucle then self.mkBoucle:PlayEx(0.7, 90) end
                end
            else
                if self.mkBoucle then self.mkBoucle:FadeOut(0.3) self.mkBoucle = nil end
            end
            if ph == 1 then Jouer(self, "son_fermeture", 85, 1) end
            if ph == 2 then
                Jouer(self, "son_choc", 90, 1)
                if self:Contient(LocalPlayer()) then util.ScreenShake(LocalPlayer():GetPos(), 4, 6, 0.6, 400) end
            end
            if ph == 3 and avant ~= nil then
                Jouer(self, "son_eclat", 90, 1)
                Jouer(self, "son_eclat_2", 85, 0.9)
                local c = self:Centre()
                local dl = DynamicLight(self:EntIndex())
                if dl then
                    dl.pos = c dl.r, dl.g, dl.b = VIOLET.r, VIOLET.g, VIOLET.b
                    dl.brightness = 5 dl.decay = 2500 dl.size = self:GetRayon() * 3 dl.dietime = CurTime() + 1.2
                end
                if c:Distance(LocalPlayer():GetPos()) < self:GetRayon() * 2.5 then util.ScreenShake(c, 6, 8, 0.8, self:GetRayon() * 3) end
            end
        end
        if self.mkBoucle and ph == 0 then
            local f = Clamp((now - self:GetT0()) / max(self:GetChargeMax(), 0.1), 0, 1)
            self.mkBoucle:ChangePitch(90 + 25 * f, 0.1)
        end
        self:SetNextClientThink(now + 0.05)
        return true
    end

    function ENT:OnRemove()
        if ARK_MAKAI_LISTE then ARK_MAKAI_LISTE[self] = nil end
        if self.mkBoucle then self.mkBoucle:Stop() self.mkBoucle = nil end
    end
    return
end

-- ═══════════════════════════════════════════════ SERVEUR ══════════════════════════════════════════════════════════

function ENT:Charger(ply, cfg)
    local now = CurTime()
    self.mkLanceur = ply
    self.mkCfg = cfg
    self:SetMkLanceur(ply)
    self:SetPhase(MK().PHASE_CHARGE)
    self:SetT0(now)
    self:SetRayonMin(math.Clamp(Num(cfg.makai_rayon_min, 240), 80, 2000))
    self:SetRayonMax(math.Clamp(math.max(Num(cfg.makai_rayon_max, 560), self:GetRayonMin()), 80, 2000))
    self:SetChargeMax(math.Clamp(Num(cfg.makai_charge_max, 3), 0.2, 10))
    self:SetDuree(math.Clamp(Num(cfg.makai_duree, 10), 1, 60))
    self.mkPayes = 0
    -- immobile pendant la charge par un enracinement a notre nom (ARK_CC) : jamais Freeze, qui defaisait le gel pose
    -- par un autre (Nuibari, Chaine du Jugement, freeze du staff)
    if ARK_CC and ARK_CC.Add then
        ARK_CC.Add(ply, "root", "sub_makai_charge", self:GetChargeMax() + 0.5, ply)
        self.mkGele = true
    end
    if ARK_ANIM and ARK_ANIM.Play and isstring(cfg.geste_charge) then
        local d = ARK_ANIM:Play(ply, cfg.geste_charge)
        self.mkAnimFin = now + math.max(tonumber(d) or 1, self:GetChargeMax())
        ply.Ark_AnimLocked = self.mkAnimFin
    end
    self:NextThink(now)
end

function ENT:Degeler()
    local p = self.mkLanceur
    if IsValid(p) then
        if self.mkGele and ARK_CC and ARK_CC.Remove then ARK_CC.Remove(p, "root", "sub_makai_charge") end
        -- le verrou d'animation n'est rendu que s'il est encore le notre (une autre technique a pu le reposer)
        if self.mkAnimFin and p.Ark_AnimLocked == self.mkAnimFin then p.Ark_AnimLocked = CurTime() end
    end
    self.mkGele, self.mkAnimFin = nil, nil
end

--- Le joueur `p` traverse-t-il la paroi ? (la sphere ne peut pas le prendre). `jeton` : le monde de la sphere une fois
--- fermee ; un joueur d'UN AUTRE monde (Reclusion du Vide...) passe, ceux du dedans et du dehors se cognent.
function ENT:Libre(p)
    local lanceur = self.mkLanceur
    if p == lanceur then return false end
    if not IsValid(lanceur) then return true end
    if not MK().Enfermable(lanceur, p) then return true end
    local j = ARK_MONDES and ARK_MONDES.De and ARK_MONDES.De[p]
    if j ~= nil and j ~= self.mkJeton then return true end
    -- avant l'ouverture du monde : les portes communes (convoi, bataille, perso d'equilibrage, Rempart, genjutsu...)
    if self.mkJeton == nil then
        if ARK_InteractionInterdite and ARK_InteractionInterdite(lanceur, p) then return true end
        if hook.Run("ARK_CC_Refuser", p, "root", "sub_makai_jujutsu", self:GetDuree(), lanceur) == true then return true end
    end
    return false
end

function ENT:MarquerLibres()
    local l, change = self.ArkLibres, false
    if not l then l = {} self.ArkLibres = l end
    -- seulement pres de la paroi (rayon + 512, une demi-seconde de course) : loin d'elle, la marque ne sert a rien (un joueur deja marque garde la
    -- sienne jusqu'a la fin) et l'unique place NW2 du joueur reste libre pour une autre sphere
    local base = self:GetPos()
    local lim = math.max(self:GetRayon(), self:GetRayonMax()) + 512
    lim = lim * lim
    for _, p in ipairs(player.GetAll()) do
        local marque = p:GetNW2Entity("ArkMakaiLibre") == self
        local q = p:GetPos()
        local dx, dy = q.x - base.x, q.y - base.y
        if marque or dx * dx + dy * dy < lim then
            local libre = self:Libre(p)
            if libre ~= marque then p:SetNW2Entity("ArkMakaiLibre", libre and self or NULL) end
            libre = libre or nil
            if l[p] ~= libre then l[p] = libre change = true end
        end
    end
    for p in pairs(l) do if not IsValid(p) then l[p] = nil end end
    if change then self:CollisionRulesChanged() end
end

--- retire : appele par OnRemove (entite en cours de retrait : liste et regles de collision laissees telles quelles)
function ENT:Liberer(retire)
    for _, p in ipairs(player.GetAll()) do
        if p:GetNW2Entity("ArkMakaiLibre") == self then p:SetNW2Entity("ArkMakaiLibre", NULL) end
    end
    if retire or not (self.ArkLibres and next(self.ArkLibres)) then return end
    for p in pairs(self.ArkLibres) do self.ArkLibres[p] = nil end
    self:CollisionRulesChanged()
end

function ENT:PenserCharge(now)
    local p = self.mkLanceur
    if not IsValid(p) or not p:Alive() then self:Remove() return end
    -- pris dans un autre monde (Reclusion du Vide...) pendant la charge : le sceau lache, sans casser ce monde-la
    if ARK_MONDES and ARK_MONDES.De and ARK_MONDES.De[p] then self:Eclater("monde") return end
    -- un etourdissement (ou des signes coupes) pendant la charge brise le sceau : le chakra mis est perdu
    if (ARK_SignesInterrompus and ARK_SignesInterrompus(p)) or MK().Etourdi(p) then
        MK().Dire(p, "Le sceau se brise")
        self:Remove()
        return
    end
    local cfg = self.mkCfg
    if self:GetTFige() == 0 then
        local s = now - self:GetT0()
        local cm = self:GetChargeMax()
        local prix = Num(cfg.makai_chakra_seconde, 25)
        local hausse = Num(cfg.makai_chakra_hausse, 0.45)
        -- chaque seconde tenue se paie a son debut (0,3 s de grace : un relache immediat ne coute que la base) ; le prix
        -- monte a chaque seconde ; chakra insuffisant = le sceau s'arrete de grandir, la technique part quand meme
        while self:GetTFige() == 0 and self.mkPayes < math.ceil(cm) and s >= self.mkPayes + 0.3 do
            local k = self.mkPayes + 1
            local cout = math.floor(prix * (1 + hausse * (k - 1)) + 0.5)
            if cout > 0 and not ARK_TryConsumeChakra(p, cout) then
                self:SetTFige(now)
                MK().Dire(p, "Plus assez de chakra : le sceau ne grandit plus")
            end
            self.mkPayes = k
        end
    end
    if now - self:GetT0() >= self:GetChargeMax() + 0.15 then self:Relacher() end
end

function ENT:Relacher()
    if self:GetPhase() ~= MK().PHASE_CHARGE then return end
    local now = CurTime()
    local R = self:RayonActuel(now)
    self:SetRayon(R)
    self:SetTFerme(now)
    self:SetTFin(now + Num(self.mkCfg.fermeture, 0.8) + self:GetDuree())
    self:SetPhase(MK().PHASE_FERME)
    self:Degeler()
    self:ConstruireCollision(R)
    self:SetSolid(SOLID_NONE)
end

local BAS = Vector(0, 0, 64)
local HAUT2 = Vector(0, 0, 2)

--- Pose `v` en `np` (hauteur de ses pieds `z`) seulement si : son etat le permet (ni K.O., porte, menotte, garde a vue,
--- vehicule, gele, ni refus de recul), le chemin depuis sa place est libre (jamais a travers un mur), et il y a du sol.
local function Placer(v, np, z, lanceur)
    if v:InVehicle() or v:IsFrozen() or v:GetNWBool("Ark_KO", false) or v:GetNWBool("Ark_Carried", false)
        or v:GetNWBool("Ark_Cuffed", false) or v:GetNWBool("Ark_InCustody", false) then return false end
    local pos = Vector(np.x, np.y, z + 2)
    local depart = v:GetPos() + HAUT2
    if hook.Run("ARK_Knockback_Refuser", v, pos - depart, lanceur) == true then return false end
    local mn, mx = v:GetHull()
    if v:Crouching() then mn, mx = v:GetHullDuck() end
    local tr = util.TraceHull({ start = depart, endpos = pos, mins = mn, maxs = mx, mask = MASK_PLAYERSOLID, filter = v })
    if tr.StartSolid or tr.Hit then return false end
    local sol = util.TraceHull({ start = pos, endpos = pos - BAS, mins = mn, maxs = mx, mask = MASK_PLAYERSOLID, filter = v })
    if not sol.Hit then return false end
    v:SetPos(pos)
    v:SetVelocity(-v:GetVelocity())
    return true
end

function ENT:Fermer()
    local MKT = MK()
    local lanceur = self.mkLanceur
    local base = self:GetPos()
    local R = self:GetRayon()
    -- le lanceur est sorti du volume pendant la fermeture : pas de monde a part pour quelqu'un hors de la paroi
    if not self:Contient(lanceur) then self:Eclater("sorti") return end
    self:SetPhase(MKT.PHASE_CLOS)
    local membres, dans = { lanceur }, { [lanceur] = true }
    for _, v in ipairs(player.GetAll()) do
        if v ~= lanceur and v:Alive() then
            local q = v:GetPos()
            local h = q.z - base.z
            local rh = h > -60 and self:RayonA(math.max(h, 0) + 36, R)
            if rh then
                local d = Vector(q.x - base.x, q.y - base.y, 0)
                local r = d:Length()
                if r < rh + 48 then
                    if self:Libre(v) then
                        -- celui que la technique ne peut pas prendre n'est jamais deplace : la paroi le laisse passer
                        -- (un K.O. ou un immunise ne doit pas sortir d'une cellule par la sphere)
                    else
                        -- a cheval sur la paroi : ramene du cote le plus proche, sinon de l'autre (jamais dans un mur ni
                        -- dans la paroi)
                        if math.abs(r - rh) < 48 and r > 1 then
                            local pres, loin = (r < rh) and (rh - 64) or (rh + 64), (r < rh) and (rh + 64) or (rh - 64)
                            if Placer(v, base + d * (pres / r), q.z, lanceur) then r = pres
                            elseif Placer(v, base + d * (loin / r), q.z, lanceur) then r = loin end
                        end
                        -- 63 membres au plus (le message ARK_Mondes les compte sur 6 bits)
                        if r < rh and #membres < 63 then
                            membres[#membres + 1] = v
                            dans[v] = true
                        end
                    end
                end
            end
        end
    end
    self.mkMembres, self.mkDans = membres, dans
    if ARK_MONDES and ARK_MONDES.OuvrirGroupe then
        self.mkJeton = ARK_MONDES.OuvrirGroupe(membres, self:GetDuree() + 3, nil)
    end
    self:MarquerLibres()
    self.t_libres = CurTime() + 0.5
    self:SetSolid(SOLID_VPHYSICS)
    self:SetSolide(true)
    for _, v in ipairs(membres) do
        if v ~= lanceur and not MKT.Allie(lanceur, v) then MKT.Victimes[v] = self MKT.PoserAntiSoin(v, self) end
    end
    MKT.AnnoncerCibles(self)
    self.mkTic = CurTime() + 0.5
end

--- `ply` sort de la sphere (mort, depart) : il retrouve le monde du dehors ; le groupe continue.
function ENT:Retirer(ply)
    local MKT = MK()
    if self.mkDans then self.mkDans[ply] = nil end
    if MKT.Victimes[ply] == self then
        MKT.Victimes[ply] = nil
        MKT.RetirerAntiSoin(ply, self)
        MKT.AnnoncerCibles(self)
    end
    if self.mkJeton and ply ~= self.mkLanceur and ARK_MONDES and ARK_MONDES.De and ARK_MONDES.De[ply] == self.mkJeton then
        ARK_MONDES.Quitter(ply)
    end
end

function ENT:PenserClos(now)
    local MKT = MK()
    local p = self.mkLanceur
    local cfg = self.mkCfg
    if not IsValid(p) or not p:Alive() or p:GetNWBool("Ark_KO", false) then self:Eclater("lanceur") return end
    -- le sceau tient par le lanceur : etourdi trop longtemps, il lache
    if MKT.Etourdi(p) then
        self.mkEtourdiDepuis = self.mkEtourdiDepuis or now
        if now - self.mkEtourdiDepuis >= Num(cfg.makai_etourdi_eclat, 2) then self:Eclater("etourdi") return end
    else
        self.mkEtourdiDepuis = nil
    end
    if now >= self:GetTFin() then self:Eclater("fin") return end
    if now >= (self.t_libres or 0) then
        self.t_libres = now + 0.5      -- mode staff, immunite, mort... changent pendant la sphere
        self:MarquerLibres()
        -- un membre sorti du volume (teleportation...) quitte le monde a part ; le lanceur dehors = le sceau lache
        if self.mkDans then
            for v in pairs(self.mkDans) do
                if not IsValid(v) then self.mkDans[v] = nil      -- parti entre deux passages (deja retire du monde)
                elseif not self:Contient(v, -48) then
                    if v == p then self:Eclater("sorti") return end
                    self:Retirer(v)
                end
            end
        end
    end
    if now >= (self.mkTic or 0) then
        self.mkTic = now + 0.5
        local debut = self:GetTFerme() + Num(cfg.fermeture, 0.8)
        local t = math.Clamp((now - debut) / math.max(self:GetDuree(), 0.1), 0, 1)
        local dps = Lerp(t, Num(cfg.makai_necrose_min, 2), Num(cfg.makai_necrose_max, 8))
        if dps > 0 and CombatDamage and CombatDamage.ApplyJutsu then
            for v, s in pairs(MKT.Victimes) do
                if s == self and IsValid(v) and v:Alive() then
                    local ok, err = pcall(CombatDamage.ApplyJutsu, CombatDamage, p, v, dps * 0.5, nil, { jutsu_id = MKT.JID })
                    if not ok then ErrorNoHalt("[Makai] " .. tostring(err) .. "\n") end
                end
            end
        end
    end
end

function ENT:Eclater(raison)
    local MKT = MK()
    if self:GetPhase() == MKT.PHASE_ECLAT then return end
    SafeRemoveEntityDelayed(self, 7)      -- d'abord : une erreur plus bas ne laisse pas une sphere sans fin (lambeaux au sol ~3 s)
    self:Degeler()
    self:SetPhase(MKT.PHASE_ECLAT)
    self:SetTFin(CurTime())
    self:SetSolide(false)
    self:SetSolid(SOLID_NONE)
    self:Liberer()
    if self.mkJeton and ARK_MONDES then ARK_MONDES.Fermer(self.mkJeton) end
    self.mkJeton = nil
    for v, s in pairs(MKT.Victimes) do if s == self then MKT.Victimes[v] = nil MKT.RetirerAntiSoin(v, self) end end
    for k, s in pairs(MKT.Actives) do if s == self then MKT.Actives[k] = nil end end
    self.mkRaison = raison
end

function ENT:Think()
    local MKT = MK()
    local now = CurTime()
    if not MKT then self:NextThink(now + 0.5) return true end
    local ph = self:GetPhase()
    if ph == MKT.PHASE_CHARGE then
        self:PenserCharge(now)
    elseif ph == MKT.PHASE_FERME then
        local p = self.mkLanceur
        if not IsValid(p) or not p:Alive() or p:GetNWBool("Ark_KO", false) or MKT.Etourdi(p) then self:Eclater("lanceur")
        elseif ARK_MONDES and ARK_MONDES.De and ARK_MONDES.De[p] then self:Eclater("monde")
        elseif now >= self:GetTFerme() + Num(self.mkCfg.fermeture, 0.8) then self:Fermer() end
    elseif ph == MKT.PHASE_CLOS then
        self:PenserClos(now)
    end
    self:NextThink(now + (ph == MKT.PHASE_CLOS and 0.1 or 0.05))
    return true
end

function ENT:OnRemove()
    if ARK_MAKAI_LISTE then ARK_MAKAI_LISTE[self] = nil end
    self:Degeler()
    self:Liberer(true)
    local MKT = MK()
    if self.mkJeton and ARK_MONDES then ARK_MONDES.Fermer(self.mkJeton) end
    self.mkJeton = nil
    if MKT then
        for v, s in pairs(MKT.Victimes) do if s == self then MKT.Victimes[v] = nil MKT.RetirerAntiSoin(v, self) end end
        for k, s in pairs(MKT.Actives) do if s == self then MKT.Actives[k] = nil end end
    end
end

function ENT:UpdateTransmitState() return TRANSMIT_PVS end

