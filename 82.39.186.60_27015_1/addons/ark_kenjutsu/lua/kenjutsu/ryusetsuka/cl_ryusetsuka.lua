-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/ryusetsuka/cl_ryusetsuka.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- RYUSETSUKA, CLIENT : le dessin de Zero Absolu (un message par lancer, un par rupture : sv_ryusetsuka.lua), du givre
-- sur les corps et des blocs de glace.
--
-- RIEN N'APPARAIT : tout sort du sol. Le lac est une glace noire qui suit le terrain et REFLETE sa couronne (les
-- aiguilles sont dessinees une seconde fois, renversees, dans le masque du lac) ; son front court d'abord le long des
-- fissures ; a la fin il se defait plaque par plaque. Les aiguilles sont de vrais modeles cuits, en morceaux : a la
-- rupture, les futs se cassent et tombent.
--
-- COUT. Modeles, materiaux et sons se preparent un par image des qu'une lame est vue en main ; le terrain, un anneau
-- par image pendant l'annonce. Ensuite, par image : des vecteurs, une matrice et des angles reutilises, aucune table
-- neuve. Les crochets n'existent que tant qu'un lac, un bloc ou du givre vit. Au-dela de LOIN_1, ni reflet, ni debris,
-- ni brume fine ; au-dela de LOIN_2 ou hors du champ, rien. Aucun parametre de materiau n'est change entre deux dessins
-- d'une meme image (le rendu multicoeur n'en garderait que le dernier) : un jeu de materiaux par lac vivant.
--
-- Le contenu (modeles, textures) est dans un article Workshop : absent, on ne dessine pas de faux, le jeu reste juste.
local RY = ARK_RYUSETSUKA

local sin, cos, sqrt, abs, floor, min, max, pi = math.sin, math.cos, math.sqrt, math.abs, math.floor, math.min, math.max, math.pi
local CurTime, IsValid = CurTime, IsValid
local Borne, Doux, Sortie, Proche = RY.Borne, RY.Doux, RY.Sortie, RY.Proche
local TOUR = 2 * pi

local LOIN_1, LOIN_2 = 3000, 9000
local CHAMP = 0.34              -- cosinus du demi-champ diagonal retenu (large : la camera du jeu zoome)
local EXT = 1.375               -- demi-cote des textures du lac, en rayons (construire.py)
local SEUIL = 0.25              -- alpha de coupe des masques (construire.py)
local G = 600                   -- pesanteur des debris (u/s2)

-- ── OBJETS DE TRAVAIL (aucune allocation par image) ────────────────────────────────────────────────────────────
local MAT = Matrix()
local VP, VS, VC, VN = Vector(), Vector(), Vector(), Vector()
local ANG = Angle()
local CS = Color(255, 255, 255, 255)
local OEIL, AXE = Vector(), Vector()
local HAUT, BAS = Vector(0, 0, 1), Vector(0, 0, -1)

-- borne a 255 : une composante au-dela deborde l'octet a l'envoi (357 -> 101)
local function Col(r, g, b, a)
    CS.r, CS.g, CS.b, CS.a = min(255, r), min(255, g), min(255, b), min(255, a)
    return CS
end

local ALEA = {}
do
    local h = RY.Hasard(77)
    for i = 1, 512 do ALEA[i] = h() end
end
local function A(n) return ALEA[n % 512 + 1] end

local function Voir()
    OEIL:Set(EyePos())
    AXE:Set(EyeVector())
end

-- la sphere (x, y, z, r) est-elle dans le champ ? rend aussi la distance
local function DansLeChamp(x, y, z, r)
    local dx, dy, dz = x - OEIL.x, y - OEIL.y, z - OEIL.z
    local d = sqrt(dx * dx + dy * dy + dz * dz)
    if d < r then return true, d end
    return dx * AXE.x + dy * AXE.y + dz * AXE.z >= d * CHAMP - r, d
end

-- ── LA LUMIERE DU MOMENT ───────────────────────────────────────────────────────────────────────────────────────
-- Les modeles sont eclaires a la main : leur origine est sous terre, la lumiere du moteur y serait noire. Relevee
-- quatre fois par seconde : la nuit du cycle, et l'exposition automatique (elle blanchirait ce qui n'est pas eclaire
-- par la map).
local nuit, expo, lumSuivante = 0, 1, 0
local function Lumiere()
    local rt = RealTime()
    if rt < lumSuivante then return end
    lumSuivante = rt + 0.25
    nuit = 0
    if ARK_CYCLE_ETAT then
        local _, zn = ARK_CYCLE_ETAT()
        nuit = Borne(tonumber(zn) or 0)
    end
    if RY.NuitForcee then nuit = RY.NuitForcee end
    local e = 1
    if render.GetHDREnabled() then
        local v = render.GetToneMappingScaleLinear()
        e = v and v.x or 1
    end
    expo = math.Clamp(1 / max(e, 0.01), 0.4, 1)
end
local function Mel(jour, n) return (jour + (n - jour) * nuit) * expo end

-- ── LES MODELES ET LES MATERIAUX ───────────────────────────────────────────────────────────────────────────────
local DOS, MD = "slayn/arkaia/arkaia_zero/ark_zero_", "models/slayn/arkaia/arkaia_zero/arkaia_zero_"
local NOMS = { "maitresse_1", "maitresse_2", "bouquet_1", "bouquet_2", "bouquet_3" }
local LISTE = {}
for i, n in ipairs(NOMS) do
    for l in string.gmatch(i <= 2 and "eabc" or "eab", ".") do LISTE[#LISTE + 1] = n .. "_" .. l end
end
for _, n in ipairs({ "herse_a", "cristal_a", "cristal_b", "plaque_a", "plaque_b" }) do LISTE[#LISTE + 1] = n end

local MOD = {}                  -- [nom] = ClientsideModel jamais affiche par le moteur
local MATX                      -- les materiaux, une fois charges
local PRET = false
local SLOTS = 4

local function Creer(nom)
    if IsValid(MOD[nom]) then return MOD[nom] end
    local chemin = MD .. nom .. ".mdl"
    if not file.Exists(chemin, "GAME") then return nil end
    local e = ClientsideModel(chemin, RENDERGROUP_OTHER)
    if not IsValid(e) then return nil end
    e:SetNoDraw(true)
    e:DrawShadow(false)
    MOD[nom] = e
    return e
end

-- le premier dessin charge le maillage : il se fait ici, derriere un plan de coupe qui ne laisse rien passer
local function Chauffer(e)
    local av = render.EnableClipping(true)
    render.PushCustomClipPlane(HAUT, 1e7)
    e:SetPos(EyePos())
    e:SetupBones()
    e:DrawModel()
    render.PopCustomClipPlane()
    render.EnableClipping(av)
end

local function ChargerMateriaux()
    if MATX then return end
    local m = { lac = Material(DOS .. "lac"), givre = Material(DOS .. "givre"), ecran = Material(DOS .. "ecran"),
        flocon = Material(DOS .. "flocon"), front = {}, rupture = {}, bord_front = {}, bord_rupture = {}, fissures = {}, debord = {},
        brume = {} }
    for s = 1, SLOTS do
        for _, q in ipairs({ "front", "rupture", "bord_front", "bord_rupture", "fissures", "debord" }) do
            m[q][s] = Material(DOS .. q .. "_" .. s)
        end
    end
    for i = 1, 4 do m.brume[i] = Material("particle/smokesprites_000" .. (i * 2)) end
    m.ok = not m.lac:IsError()
    MATX = m
end

local ETAPES = { ChargerMateriaux }
for _, nom in ipairs(LISTE) do
    ETAPES[#ETAPES + 1] = function()
        local e = Creer(nom)
        if e then Chauffer(e) end
    end
end
for _, nom in ipairs(RY.SONS_ORDRE) do ETAPES[#ETAPES + 1] = function() util.PrecacheSound(RY.SONS[nom]) end end
RY.EtapesPreparation = #ETAPES

local etape = 0
local function EtapeSuivante()
    etape = etape + 1
    if ETAPES[etape] then ETAPES[etape]() end
    if etape >= #ETAPES then
        PRET = true
        hook.Remove("PostDrawOpaqueRenderables", "ArkRyusetsuka_Preparer")
    end
end
-- dans un crochet de dessin : le premier DrawModel veut un contexte 3D
local function Preparer()
    if PRET then return end
    timer.Remove("ArkRyusetsuka_Veille")
    hook.Add("PostDrawOpaqueRenderables", "ArkRyusetsuka_Preparer", function(bDepth, _, bSky3D)
        if not bDepth and not bSky3D then EtapeSuivante() end
    end)
end
RY.Preparer = Preparer
function RY.EstPret() return PRET end

-- une lame en main, chez soi ou chez un voisin : on prepare
timer.Create("ArkRyusetsuka_Veille", 2, 0, function()
    if PRET then timer.Remove("ArkRyusetsuka_Veille") return end
    for _, p in ipairs(player.GetAll()) do
        local w = p:GetActiveWeapon()
        if IsValid(w) and w:GetClass() == RY.CLASSE then Preparer() return end
    end
end)

-- pose et dessine un modele ; miroir : renverse par le plan du lac (l'angle est deja le bon, voir Orienter)
local function Poser(e, x, y, z, ang, s, miroir)
    VP:SetUnpacked(x, y, z)
    e:SetPos(VP)
    e:SetAngles(ang)
    MAT:Identity()
    VS:SetUnpacked(s, s, miroir and -s or s)
    MAT:SetScale(VS)
    e:EnableMatrix("RenderMultiply", MAT)
    e:SetupBones()
    e:DrawModel()
end

-- ── LES EFFETS VIVANTS ─────────────────────────────────────────────────────────────────────────────────────────
local zones, debris, blocs, gelC = {}, {}, {}, {}
RY.ZonesClient, RY.Debris, RY.BlocsClient, RY.GelClient = zones, debris, blocs, gelC
local Activer

local function Secousse(x, y, z, amplitude, duree)
    local e = EyePos()
    local dx, dy, dz = x - e.x, y - e.y, z - e.z
    local a = amplitude * Proche(sqrt(dx * dx + dy * dy + dz * dz), 1300, 3500)
    if a >= 0.2 then util.ScreenShake(e, a, 24, min(duree, 0.95), 64) end
end

-- NE JAMAIS TRAHIR UN JOUEUR CACHE. Ces etats masquent le corps par PrePlayerDraw : GetNoDraw n'en dit rien.
-- ARK_IsPlayerInvisible couvre les invisibilites et le mode staff, pas le sous-sol, le Kamui ni la liquefaction.
local function Cache(e)
    if e:GetNoDraw() then return true end
    if not e:IsPlayer() then return false end
    if ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(e) then return true end
    return e:GetNWBool("TaupeDoton_Underground", false) or e:GetNWBool("Ark_KamuiActive", false)
        or e:GetNWBool("Ark_KamuiIntangActive", false) or e:GetNWBool("Hozuki_Liquefaction_Active", false)
end

local function Emetteur(Z)
    if not IsValid(Z.em) then Z.em = ParticleEmitter(Z.pos, false) end
    return Z.em
end

-- une bouffee de neige et de terre soulevees : n grains, taille finale, vitesse, force ; ecart : elle nait sur ce rayon
-- (au pied d'une aiguille, nee dans l'axe, l'aiguille la cacherait)
local function Bouffee(em, x, y, z, n, taille, vit, force, haut, ecart)
    if not em then return end
    local c, e, a0 = floor(255 * Mel(0.92, 0.34)), ecart or 0, math.Rand(0, TOUR)
    for i = 1, n do
        local a = a0 + (i + math.Rand(-0.4, 0.4)) * TOUR / n
        -- nee un peu haut : le sol ne la coupe pas net
        local p = em:Add("particle/smokesprites_000" .. math.random(1, 9), Vector(x + cos(a) * e, y + sin(a) * e, z + taille * 0.22))
        if p then
            local v = vit * math.Rand(0.35, 1)
            p:SetVelocity(Vector(cos(a) * v, sin(a) * v, (haut or 0.5) * vit * math.Rand(0.4, 1.2)))
            p:SetDieTime(math.Rand(0.9, 1.9))
            p:SetStartAlpha(force * math.Rand(0.6, 1))
            p:SetEndAlpha(0)
            p:SetStartSize(taille * 0.25)
            p:SetEndSize(taille * math.Rand(0.8, 1.3))
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-0.6, 0.6))
            p:SetAirResistance(90)
            p:SetGravity(Vector(0, 0, -14))
            p:SetColor(c * 0.90, c * 0.96, c)
        end
    end
end

local function Paillettes(em, x, y, z, n, vit, taille)
    if not em then return end
    for _ = 1, n do
        local p = em:Add("effects/fleck_glass" .. math.random(1, 3), Vector(x, y, z))
        if p then
            p:SetVelocity(VectorRand() * vit * math.Rand(0.3, 1) + Vector(0, 0, vit * 0.55))
            p:SetDieTime(math.Rand(0.8, 2.2))
            p:SetStartAlpha(255)
            p:SetEndAlpha(0)
            p:SetStartSize(taille * math.Rand(0.5, 1.4))
            p:SetEndSize(0)
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-12, 12))
            p:SetGravity(Vector(0, 0, -520))
            p:SetColor(200, 232, 255)
        end
    end
end

-- un morceau de glace qui vole, retombe sur `sol`, y reste, puis fond
local function Debris(t0, x, y, z, vx, vy, vz, s, nom, sol, vie)
    if #debris >= 220 then return end
    local dz = max(0, z - sol)
    debris[#debris + 1] = { t0 = t0, x = x, y = y, z = z, vx = vx, vy = vy, vz = vz, s = s, nom = nom, vie = vie,
        tl = (vz + sqrt(vz * vz + 2 * G * dz)) / G, p = math.Rand(0, 360), l = math.Rand(0, 360), wp = math.Rand(-420, 420),
        wl = math.Rand(-260, 260) }
end

-- ── PREPARER UN LAC : terrain, maillages, couronne, herses, brume (une etape par image, pendant l'annonce) ─────
local function Sommet(Z, k, i, dz)
    local r = k == 0 and 0 or RY.RAYONS[k] * Z.rayon
    local dx, dy = RY.COS[i] * r, RY.SIN[i] * r
    VP:SetUnpacked(Z.pos.x + dx, Z.pos.y + dy, Z.grille.z[k][i] + dz)
    mesh.Position(VP)
    mesh.Normal(HAUT)
    mesh.TexCoord(0, 0.5 + dx / (2 * EXT * Z.rayon), 0.5 + dy / (2 * EXT * Z.rayon))
    mesh.Color(255, 255, 255, 255)
    mesh.AdvanceVertex()
end

-- les anneaux k0+1..k1 ; un triangle n'existe que si ses trois points sont couverts
local function Maillage(Z, k0, k1, dz, mat)
    local z, N, n = Z.grille.z, RY.POINTES, 0
    for passe = 1, 2 do
        local m
        if passe == 2 then
            if n == 0 then return nil end
            m = Mesh(mat)
            mesh.Begin(m, MATERIAL_TRIANGLES, n)
        end
        for k = k0 + 1, k1 do
            for i = 1, N do
                local j = i % N + 1
                local a, b, c, d = z[k - 1][i], z[k - 1][j], z[k][i], z[k][j]
                if a and c and d then
                    if m then Sommet(Z, k - 1, i, dz) Sommet(Z, k, j, dz) Sommet(Z, k, i, dz) else n = n + 1 end
                end
                if k > 1 and a and b and d then
                    if m then Sommet(Z, k - 1, i, dz) Sommet(Z, k - 1, j, dz) Sommet(Z, k, j, dz) else n = n + 1 end
                end
            end
        end
        if m then
            mesh.End()
            return m
        end
    end
end

local trA = { mask = MASK_SOLID_BRUSHONLY, output = {} }
local function Orienter(P)
    P.ang = Angle(0, P.lacet, 0)
    P.ang:RotateAroundAxis(Vector(-sin(P.a), cos(P.a), 0), P.tang)
    P.angM = Angle(-P.ang.p, P.ang.y, -P.ang.r)
    local u = P.ang:Up()
    P.ux, P.uy, P.uz = u.x, u.y, u.z
end

-- une aiguille : son sol, la place au-dessus d'elle (plus petite sous un toit, absente si rien n'y tient)
local function PlacerAiguille(Z, P)
    local x, y = Z.pos.x + P.x, Z.pos.y + P.y
    local sol = RY.Sol(Z.grille, x, y)
    if not sol then return end
    trA.start, trA.endpos = Vector(x, y, sol + 20), Vector(x, y, sol + 20 + P.haut)
    util.TraceLine(trA)
    local r = trA.output
    if r.Hit and not r.HitSky then
        local place = r.Fraction * P.haut * 0.9
        if place < 110 then return end
        P.haut = place
    end
    P.x, P.y, P.z = x, y, sol - 4
    P.s = P.haut / RY.HAUTEURS[P.modele]
    P.nom = NOMS[P.modele]
    P.td, P.dur = RY.Percee(P, Z.annonce, Z.montee)
    Orienter(P)
    Z.aiguilles[#Z.aiguilles + 1] = P
end

local HERSES = { { 0.055, 7, 0.75 }, { 0.17, 8, 1.0 }, { 0.32, 11, 1.2 }, { 0.48, 14, 1.35 }, { 0.65, 16, 1.5 }, { 0.82, 18, 1.6 } }
local function PlacerHerses(Z)
    local h = RY.Hasard(Z.id + 900)
    Z.herses = {}
    local function Une(r, a, s, td, reste)
        local x, y = Z.pos.x + cos(a) * r, Z.pos.y + sin(a) * r
        local sol = RY.Sol(Z.grille, x, y)
        if not sol then return end
        -- la rangee est en travers de la course du front, ses pointes vers l'avant
        local P = { x = x, y = y, z = sol - 2, s = s, td = td, reste = reste, ang = Angle(0, math.deg(a) - 90 + h(-25, 25), 0) }
        Z.herses[#Z.herses + 1] = P
    end
    for k, H in ipairs(HERSES) do
        local a0 = h(0, TOUR)
        for i = 1, H[2] do
            local f = H[1] * h(0.88, 1.12)
            -- l'instant ou le front passe la : la courbe du front, relue a l'envers
            local td = k == 1 and h(0.10, 0.45) * Z.annonce or Z.annonce
            if k > 1 then
                while RY.Front(td, Z.annonce, Z.montee) < f and td < Z.annonce + Z.montee do td = td + 0.02 end
            end
            Une(f * Z.rayon, a0 + TOUR * (i + h(-0.3, 0.3)) / H[2], H[3] * h(0.75, 1.25), td, false)
        end
    end
    for i = 1, 30 do       -- au pied de la couronne, elles restent
        Une(Z.rayon * h(0.95, 1.05), TOUR * (i + h(-0.4, 0.4)) / 30, h(1.6, 2.9), Z.annonce + Z.montee * h(0.40, 0.85), true)
    end
end

local function PlacerBrume(Z)
    local h = RY.Hasard(Z.id + 1700)
    Z.brume = {}
    for i = 1, 30 do
        local r, a = Z.rayon * sqrt(h(0.12, 1.02)), h(0, TOUR)
        local sol = RY.Sol(Z.grille, Z.pos.x + cos(a) * r, Z.pos.y + sin(a) * r)
        if sol then
            Z.brume[#Z.brume + 1] = { r = r, a = a, z = sol, t = h(300, 560), v = h(0.035, 0.085), m = i % 4 + 1, f = h(0.5, 1) }
        end
    end
end

local CHAPITRES = { { 0, 4 }, { 4, 8 }, { 8, 12 } }       -- anneaux du lac, par maillage
local function PreparerZone(Z)
    if Z.pret then return end
    if not RY.Sonder(Z.grille) then return end
    Z.etape = (Z.etape or 0) + 1
    local e = Z.etape
    if e <= 3 then
        Z.lac[#Z.lac + 1] = Maillage(Z, CHAPITRES[e][1], CHAPITRES[e][2], 2.5, MATX.lac)
    elseif e == 4 then
        Z.debord = Maillage(Z, 9, 15, 1.5, MATX.debord[1])
        local n, p = 0, 0
        for k = 1, 11 do
            for i = 1, RY.POINTES do
                local z = Z.grille.z[k][i]
                if z then n = n + 1 if abs(z - Z.pos.z) < 22 then p = p + 1 end end
            end
        end
        Z.plat = n > 0 and p / n or 0        -- un reflet plan ne vaut que sur un sol a peu pres plat
    elseif e == 5 then
        Z.attente = RY.Couronne(Z.id, Z.rayon)
    elseif e <= 11 then
        for i = (e - 6) * 8 + 1, (e - 5) * 8 do
            if Z.attente[i] then PlacerAiguille(Z, Z.attente[i]) end
        end
    elseif e == 12 then
        PlacerHerses(Z)
    else
        PlacerBrume(Z)
        Z.attente = nil
        Z.pret = true
    end
end

-- ── LA RUPTURE : les futs se cassent et tombent ────────────────────────────────────────────────────────────────
-- part de la hauteur ou se trouve le milieu de chaque morceau, et son demi-diametre
local MORCEAUX = { m = { { "b", 0.51, 0.070 }, { "c", 0.78, 0.042 } }, b = { { "b", 0.62, 0.060 } } }
local function PreparerRupture(Z)
    local h = RY.Hasard(Z.id + 3100)
    for _, P in ipairs(Z.aiguilles) do
        P.chutes = {}
        for _, q in ipairs(MORCEAUX[P.maitre and "m" or "b"]) do
            local c = { nom = P.nom .. "_" .. q[1], l = q[2] * P.haut }
            c.x, c.y, c.z = P.x + P.ux * c.l, P.y + P.uy * c.l, P.z + P.uz * c.l
            -- vers le lac le plus souvent : les futs se couchent sur la glace
            local a = P.a + pi + h(-1.15, 1.15)
            if h() < 0.25 then a = P.a + h(-0.8, 0.8) end
            local v = h(60, 190)
            c.vx, c.vy, c.vz = cos(a) * v, sin(a) * v, h(40, 240)
            local dz = max(20, c.z - P.z - q[3] * P.haut)
            c.tl = (c.vz + sqrt(c.vz * c.vz + 2 * G * dz)) / G
            local sol = RY.Sol(Z.grille, c.x + c.vx * c.tl, c.y + c.vy * c.tl)
            if sol and abs(sol - P.z) < 200 then
                dz = max(20, c.z - sol - q[3] * P.haut)
                c.tl = (c.vz + sqrt(c.vz * c.vz + 2 * G * dz)) / G
            end
            c.kx, c.ky = -sin(a), cos(a)         -- il bascule dans le sens de sa chute
            c.th = pi * 0.5 + h(-0.16, 0.22)
            P.chutes[#P.chutes + 1] = c
        end
    end
end

local function Exploser(Z)
    local em = Emetteur(Z)
    local now = CurTime()
    local d = EyePos():Distance(Z.pos)
    local part = d < LOIN_1 and 1 or 0
    -- L'ONDE part de l'epee et gagne la couronne en un quart de seconde : les bouffees naissent a son passage, jamais
    -- toutes dans la meme image (voir Onde)
    local W, n = {}, 0
    local function Plus(x, y, z, nb, taille, vit, force, haut)
        n = n + 1
        W[n] = { t = now + sqrt((x - Z.pos.x) ^ 2 + (y - Z.pos.y) ^ 2) / 5200, x = x, y = y, z = z, n = nb, taille = taille, vit = vit,
            force = force, haut = haut }
    end
    Z.onde = W
    Secousse(Z.pos.x, Z.pos.y, Z.pos.z, 13, 0.95)
    for i, P in ipairs(Z.aiguilles) do
        Plus(P.x, P.y, P.z + P.haut * 0.35 + i % 5, P.maitre and 6 or 2, P.maitre and 300 or 190, 420, 150, 0.4)
        if part > 0 then
            Paillettes(em, P.x, P.y, P.z + P.haut * 0.5, P.maitre and 10 or 4, 620, 9)
            for _ = 1, P.maitre and 5 or 2 do
                local a = math.Rand(0, TOUR)
                local v = math.Rand(120, 520)
                Debris(now, P.x, P.y, P.z + P.haut * math.Rand(0.2, 0.75), cos(a) * v, sin(a) * v, math.Rand(60, 520),
                    math.Rand(0.7, 2.1), math.random() < 0.3 and "plaque_a" or "plaque_b", P.z + 4, math.Rand(3.6, 5.4))
            end
        end
    end
    -- le lac lui-meme se souleve, en onde depuis l'epee
    for i = 1, 46 do
        local a, r = math.Rand(0, TOUR), Z.rayon * sqrt(math.Rand(0.01, 0.8))
        local x, y = Z.pos.x + cos(a) * r, Z.pos.y + sin(a) * r
        local sol = RY.Sol(Z.grille, x, y)
        if sol then
            local retard = r / 5200
            if part > 0 then
                Debris(now + retard, x, y, sol + 6, cos(a) * math.Rand(40, 260), sin(a) * math.Rand(40, 260), math.Rand(220, 620),
                    math.Rand(0.4, 1.3), i % 3 == 0 and "plaque_a" or "plaque_b", sol + 3, math.Rand(3.2, 5.2))
            end
            if i % 2 == 0 then Plus(x, y, sol + 20, 2, 240, 380, 95, 0.5) end
        end
    end
end

-- au plus quatre bouffees de l'onde par image ; jamais contre l'oeil, elles le boucheraient
local function Onde(Z, now)
    local W = Z.onde
    if not W then return end
    local em, o, reste = Emetteur(Z), EyePos(), 4
    for i = #W, 1, -1 do
        local w = W[i]
        if now >= w.t then
            if reste == 0 then return end
            reste = reste - 1
            if (w.x - o.x) ^ 2 + (w.y - o.y) ^ 2 > 260 * 260 then Bouffee(em, w.x, w.y, w.z, w.n, w.taille, w.vit, w.force, w.haut) end
            W[i] = W[#W]
            W[#W] = nil
        end
    end
    if #W == 0 then Z.onde = nil end
end

-- ── CE QUI ARRIVE UNE FOIS (percees, chocs, souffle des joueurs) ───────────────────────────────────────────────
local function Evenements(Z, now, t)
    local em = Emetteur(Z)
    if not Z.rupture then
        if not Z.plantee then
            Z.plantee = true
            if t < 0.5 then
                Bouffee(em, Z.pos.x, Z.pos.y, Z.pos.z + 6, 10, 130, 300, 170, 0.25)
                Paillettes(em, Z.pos.x, Z.pos.y, Z.pos.z + 10, 14, 260, 4)
                Secousse(Z.pos.x, Z.pos.y, Z.pos.z, 3, 0.35)
            end
        end
        if not Z.montee0 and t >= Z.annonce then
            Z.montee0 = true
            if t < Z.annonce + 0.4 then Secousse(Z.pos.x, Z.pos.y, Z.pos.z, 6, 0.95) end
        end
        if Z.herses then
            for _, P in ipairs(Z.herses) do
                if not P.vu and t >= P.td then
                    P.vu = true
                    if t < P.td + 0.3 then Bouffee(em, P.x, P.y, P.z + 8, 1, 110 * P.s, 130, 110, 0.5) end
                end
            end
        end
        for _, P in ipairs(Z.aiguilles) do
            if not P.vu and t >= P.td then
                P.vu = true
                if t < P.td + 0.4 then
                    Bouffee(em, P.x, P.y, P.z + 10, P.maitre and 11 or 4, P.maitre and 330 or 190, P.maitre and 420 or 260, 215, 0.45, P.haut * 0.16)
                    Paillettes(em, P.x, P.y, P.z + 20, P.maitre and 12 or 4, P.maitre and 480 or 300, P.maitre and 9 or 6)
                    if P.maitre then Secousse(P.x, P.y, P.z, 3.2, 0.4) end
                    if Z.pos:DistToSqr(EyePos()) < LOIN_1 * LOIN_1 then
                        for _ = 1, P.maitre and 4 or 1 do
                            local a = math.Rand(0, TOUR)
                            Debris(now, P.x, P.y, P.z + 10, cos(a) * math.Rand(80, 260), sin(a) * math.Rand(80, 260), math.Rand(180, 430),
                                math.Rand(0.3, 0.9), "plaque_b", P.z + 4, math.Rand(1.6, 3))
                        end
                    end
                end
            end
        end
        -- l'haleine
        if now >= Z.haleine and Z.pos:DistToSqr(EyePos()) < (Z.rayon * 1.4) ^ 2 then
            Z.haleine = now + 0.35
            for _, p in ipairs(player.GetAll()) do
                if p:Alive() and not p:IsDormant() and (p.ArkRyu_Souffle or 0) < now
                    and p:GetPos():DistToSqr(EyePos()) < 900 * 900 and p:GetPos():DistToSqr(Z.pos) < Z.rayon * Z.rayon
                    and (p ~= LocalPlayer() or p:ShouldDrawLocalPlayer()) and not Cache(p) then
                    p.ArkRyu_Souffle = now + math.Rand(1.7, 2.4)
                    local d = p:GetAimVector()
                    local o = p:EyePos() + d * 9 - HAUT * 3
                    for k = 1, 3 do
                        local q = em:Add("particle/smokesprites_000" .. math.random(1, 9), o)
                        if q then
                            q:SetVelocity(d * (16 + 8 * k) + HAUT * 5 + p:GetVelocity() * 0.6)
                            q:SetDieTime(math.Rand(0.7, 1.2))
                            q:SetStartAlpha(52)
                            q:SetEndAlpha(0)
                            q:SetStartSize(1.5)
                            q:SetEndSize(math.Rand(8, 13))
                            q:SetAirResistance(60)
                            q:SetRoll(math.Rand(0, 360))
                            local c = 255 * Mel(0.95, 0.5)
                            q:SetColor(c, c, c)
                        end
                    end
                end
            end
        end
    else
        local tr = now - Z.rupture - RY.SILENCE
        if Z.mode == 1 and tr >= 0 and Z.pret then       -- arrive en cours de route : d'abord la couronne entiere
            if not Z.explose then
                Z.explose = true
                PreparerRupture(Z)
                if tr < 0.5 then Exploser(Z) end
            end
            Onde(Z, now)
            -- les futs touchent le sol
            for _, P in ipairs(Z.aiguilles) do
                for _, c in ipairs(P.chutes) do
                    if not c.vu and tr >= c.tl then
                        c.vu = true
                        if tr < c.tl + 0.4 then
                            local x, y = c.x + c.vx * c.tl, c.y + c.vy * c.tl
                            Bouffee(em, x, y, P.z + 12, P.maitre and 6 or 2, P.maitre and 260 or 150, 300, 150, 0.2)
                            Paillettes(em, x, y, P.z + 14, P.maitre and 8 or 3, 320, 6)
                            if P.maitre then
                                Secousse(x, y, P.z, 3, 0.35)
                                sound.Play(RY.SONS.choc, Vector(x, y, P.z + 20), 95, math.random(62, 78), 0.9)
                            end
                        end
                    end
                end
            end
        elseif Z.mode == 2 and not Z.explose then
            Z.explose = true
            Secousse(Z.pos.x, Z.pos.y, Z.pos.z, 4, 0.9)
            for _, P in ipairs(Z.aiguilles) do Bouffee(em, P.x, P.y, P.z + 10, 2, 220, 160, 130, 0.4) end
        end
    end
end

-- ── LE VENT (client : il doit pouvoir se couper net) ───────────────────────────────────────────────────────────
local function Vent(Z, t)
    if Z.ventDemande == nil then
        Z.ventDemande = true
        sound.PlayFile("sound/" .. RY.SONS.vent, "3d mono noplay", function(c)
            if not IsValid(c) then return end
            if Z.fini or Z.rupture then c:Stop() return end
            Z.vent = c
            c:SetPos(Z.pos + HAUT * 80)
            c:Set3DFadeDistance(Z.rayon * 0.8, 1e9)
            c:SetVolume(0)
            c:Play()
        end)
    end
    local c = Z.vent
    if not IsValid(c) then return end
    local v = Doux((t - Z.annonce) / Z.montee) * 2.2
    if Z.rupture then v = v * Borne(1 - (CurTime() - Z.rupture) / 0.14) end
    if system.HasFocus and not system.HasFocus() then v = 0 end
    if Z.ventV ~= v then
        Z.ventV = v
        c:SetVolume(v)
    end
end

-- ── DESSIN : AIGUILLES ET HERSES ───────────────────────────────────────────────────────────────────────────────
local SOLEIL = { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(), dir = Vector(0.45, 0.35, -0.82) }
local LUEUR = { type = MATERIAL_LIGHT_POINT, color = Vector(), pos = Vector(), fiftyPercentDistance = 700, zeroPercentDistance = 2600 }
local LAMPES = { SOLEIL, LUEUR }

local function Eclat(Z, now)        -- la force des fissures, et la lumiere qu'elles jettent
    local t = now - Z.t0
    if Z.rupture then
        local s = now - Z.rupture
        if s < RY.SILENCE then return 0.75 - 0.60 * Doux(s / 0.2) end
        if Z.mode == 2 then return 0.15 * (1 - Borne((s - RY.SILENCE) / 1.5)) end
        return 2.0 * (1 - Borne((s - RY.SILENCE) / 1.3)) ^ 2
    end
    if t < Z.annonce then return 1.1 + 0.6 * (1 - Borne(t / 0.3)) end
    return 0.72 + 0.10 * sin(now * 2.1) + 0.45 * (1 - Doux((t - Z.annonce) / Z.montee))
end

local function Eclairer(Z, now)
    render.SuppressEngineLighting(true)
    local e = Eclat(Z, now)
    local r, g, b = Mel(0.40, 0.060), Mel(0.50, 0.115), Mel(0.64, 0.215)
    render.ResetModelLighting(r, g, b)
    render.SetModelLighting(BOX_TOP, r * 1.45, g * 1.45, b * 1.45)
    render.SetModelLighting(BOX_BOTTOM, r * 0.45 + 0.03 * e, g * 0.55 + 0.10 * e, b * 0.65 + 0.20 * e)
    SOLEIL.color:SetUnpacked(Mel(1.35, 0.12), Mel(1.28, 0.20), Mel(1.18, 0.34))
    LUEUR.color:SetUnpacked(0.10 * e * expo, 0.42 * e * expo, 0.95 * e * expo)
    LUEUR.pos:SetUnpacked(Z.pos.x, Z.pos.y, Z.pos.z + 90)
    render.SetLocalModelLights(LAMPES)
end
local function FinEclairer()
    render.SetLocalModelLights()
    render.SuppressEngineLighting(false)
end

-- un fut qui bascule autour d'un axe horizontal, puis repose et s'enfonce quand le lac fond
local function DessinerChute(P, c, tr, z0)
    local e = MOD[c.nom]
    if not IsValid(e) then return end
    local tv = min(tr, c.tl)
    local x, y, z = c.x + c.vx * tv, c.y + c.vy * tv, c.z + c.vz * tv - 0.5 * G * tv * tv
    if tr > 3.2 then z = z - P.haut * 0.20 * Doux((tr - 3.2) / 2.4) end
    if not DansLeChamp(x, y, z0 and 2 * z0 - z or z, P.haut * 0.4) then return end
    local f = tv / c.tl
    local th = c.th * f ^ 1.3
    if tr > c.tl then th = th - 0.035 * sin(min(1, (tr - c.tl) / 0.35) * pi) end
    -- l'axe du fut, tourne de th autour de (kx, ky, 0)
    local s, co = sin(th), cos(th)
    local ps = (c.kx * P.ux + c.ky * P.uy) * (1 - co)
    local ux = P.ux * co + c.ky * P.uz * s + c.kx * ps
    local uy = P.uy * co - c.kx * P.uz * s + c.ky * ps
    local uz = P.uz * co + (c.kx * P.uy - c.ky * P.ux) * s
    ANG:Set(P.ang)
    VN:SetUnpacked(c.kx, c.ky, 0)
    ANG:RotateAroundAxis(VN, math.deg(th))
    if z0 then
        ANG:SetUnpacked(-ANG.p, ANG.y, -ANG.r)
        Poser(e, x - ux * c.l, y - uy * c.l, 2 * z0 - (z - uz * c.l), ANG, P.s, true)
    else
        Poser(e, x - ux * c.l, y - uy * c.l, z - uz * c.l, ANG, P.s)
    end
end

-- z0 : plan du reflet (nil = vue directe)
local function DessinerCouronne(Z, now, z0)
    local t = now - Z.t0
    local tr = Z.rupture and now - Z.rupture - RY.SILENCE
    local tv = Z.rupture and min(t, Z.rupture - Z.t0) or t
    for _, P in ipairs(Z.aiguilles) do
        local so = Sortie(tv - P.td, P.dur)
        if so > 0 and DansLeChamp(P.x + P.ux * P.haut * 0.5, P.y + P.uy * P.haut * 0.5, P.z + (z0 and -0.5 or 0.5) * P.haut, P.haut * 0.75) then
            local casse = Z.mode == 1 and tr and tr >= 0 and P.chutes
            local enf = (so - 1) * P.haut
            if casse then
                enf = enf - P.haut * 0.80 * Doux((tr - 2.6) / 2.8)
            elseif tr and tr >= 0 and Z.mode == 2 then
                local k = Borne((tr - P.ordre * 0.7) / 1.8)
                enf = enf - P.haut * 1.05 * k * k
            end
            local e = MOD[P.nom .. (casse and "_a" or "_e")]
            if IsValid(e) and enf > -P.haut then
                local x, y, z = P.x + P.ux * enf, P.y + P.uy * enf, P.z + P.uz * enf
                if z0 then Poser(e, x, y, 2 * z0 - z, P.angM, P.s, true) else Poser(e, x, y, z, P.ang, P.s) end
            end
        end
        if P.chutes and tr and tr >= 0 and tr < (z0 and 2.4 or 5.8) and (P.maitre or not z0) then
            for _, c in ipairs(P.chutes) do DessinerChute(P, c, tr, z0) end
        end
    end
end

local function DessinerHerses(Z, now)
    local e = MOD.herse_a
    if not Z.herses or not IsValid(e) then return end
    local t = now - Z.t0
    local tr = Z.rupture and now - Z.rupture - RY.SILENCE
    if tr then t = min(t, Z.rupture - Z.t0 + 0.9) end
    for _, P in ipairs(Z.herses) do
        local u = t - P.td
        if u > 0 and (P.reste or u < 1.3) and not (tr and tr >= 0 and Z.mode == 1) then
            local so = Sortie(u, 0.24)
            if not P.reste and u > 0.6 then so = so * (1 - Doux((u - 0.6) / 0.7)) end
            if tr and tr > 0 then so = so * (1 - Doux(tr / 1.2)) end
            if so > 0.02 and DansLeChamp(P.x, P.y, P.z, 90 * P.s) then Poser(e, P.x, P.y, P.z + (so - 1) * 60 * P.s, P.ang, P.s) end
        end
    end
end

local function DessinerDebris(now)
    for i = #debris, 1, -1 do
        local D = debris[i]
        local t = now - D.t0
        if t > D.vie then
            debris[i] = debris[#debris]
            debris[#debris] = nil
        elseif t > 0 then
            local tv = min(t, D.tl)
            local x, y, z = D.x + D.vx * tv, D.y + D.vy * tv, D.z + D.vz * tv - 0.5 * G * tv * tv
            local vu, d = DansLeChamp(x, y, z, 70 * D.s)
            local e = MOD[D.nom]
            if vu and d < LOIN_1 and IsValid(e) then
                -- posee : a plat, un peu de biais ; a la fin elle s'enfonce dans la glace qui fond
                ANG:SetUnpacked(t < D.tl and D.p + D.wp * tv or D.wp % 24 - 12, D.l + D.wl * tv, 0)
                Poser(e, x, y, z - 22 * D.s * Doux((t - D.vie + 0.9) / 0.9), ANG, D.s)
            end
        end
    end
end

-- ── DESSIN : LE LAC ────────────────────────────────────────────────────────────────────────────────────────────
local VCOL = Vector()
local function Couleur(mat, r, g, b)
    VCOL:SetUnpacked(r, g, b)
    mat:SetVector("$color", VCOL)
end

-- reflet : un seul lac par image reflete sa couronne, le plus proche (elle est dessinee deux fois)
local function DessinerLac(Z, now, d, reflet)
    if not Z.pret or not MATX.ok or #Z.lac == 0 then return end
    local s, t = Z.slot, now - Z.t0
    local tr = Z.rupture and now - Z.rupture - RY.SILENCE or -1
    local fonte = Borne((tr - (Z.mode == 2 and 0.2 or 1.3)) / (RY.RETOMBEE - 1.9))
    if fonte >= 1 then return end

    -- le debord : givre et fissures mortes hors du cercle
    if Z.debord then
        local a = Doux((t - Z.annonce - Z.montee * 0.45) / (Z.montee * 0.6)) * (1 - Doux(fonte * 1.25))
        if Z.rupture then a = min(a, Doux((Z.rupture - Z.t0 - Z.annonce - Z.montee * 0.45) / (Z.montee * 0.6)) * (1 - Doux(fonte * 1.25))) end
        if a > 0.01 then
            local m = MATX.debord[s]
            m:SetFloat("$alpha", a)
            Couleur(m, Mel(0.90, 0.16), Mel(0.95, 0.24), Mel(1.0, 0.38))
            render.SetMaterial(m)
            Z.debord:Draw()
        end
    end

    -- le masque : ce que le gel a deja pris, ou ce qu'il en reste
    local masque
    local tf = Z.rupture and Z.rupture - Z.t0 or t
    local f = max(0.11 * Doux(tf / Z.annonce), RY.Front(tf, Z.annonce, Z.montee))
    local al, bord, large
    if fonte > 0 and f > 0.999 then
        masque, bord, large = MATX.rupture[s], MATX.bord_rupture[s], 0.030
        al = 1 - (1 - SEUIL) * fonte + 0.004
    else
        -- le porteur tombe pendant la montee : le front, arrete en chemin, recule
        masque, bord, large = MATX.front[s], MATX.bord_front[s], 0.012
        al = min(1, SEUIL + (1 - SEUIL) * f * (1 - fonte) + 0.004)
    end
    -- un lisere de givre borde la glace qui avance ou qui fond : le meme masque, un peu plus large
    if al < 1 then
        bord:SetFloat("$alpha", min(1, al + large))
        Couleur(bord, Mel(0.66, 0.15), Mel(0.82, 0.24), Mel(0.92, 0.36))
        render.SetMaterial(bord)
        for i = 1, #Z.lac do Z.lac[i]:Draw() end
    end
    masque:SetFloat("$alpha", al)
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.ClearStencil()
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.OverrideColorWriteEnable(true, false)
    render.OverrideDepthEnable(true, false)
    render.SetMaterial(masque)
    for i = 1, #Z.lac do Z.lac[i]:Draw() end
    render.OverrideDepthEnable(false, false)
    render.OverrideColorWriteEnable(false, false)

    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    -- le fond du reflet : le ciel bas, puis la couronne renversee
    render.ClearBuffersObeyStencil(255 * Mel(0.20, 0.020), 255 * Mel(0.33, 0.045), 255 * Mel(0.47, 0.095), 255, true)
    if reflet and d < LOIN_1 and Z.plat > 0.6 then
        Eclairer(Z, now)
        local av = render.EnableClipping(true)
        render.PushCustomClipPlane(BAS, -(Z.pos.z + 2))
        render.CullMode(MATERIAL_CULLMODE_CW)
        DessinerCouronne(Z, now, Z.pos.z + 2)
        render.CullMode(MATERIAL_CULLMODE_CCW)
        render.PopCustomClipPlane()
        render.EnableClipping(av)
        FinEclairer()
    end
    -- la glace noire par-dessus : elle rend aussi sa profondeur a l'image
    render.OverrideDepthEnable(true, true)
    render.SetMaterial(MATX.lac)
    for i = 1, #Z.lac do Z.lac[i]:Draw() end
    render.OverrideDepthEnable(false, false)
    local e = Eclat(Z, now) * (1 - fonte)
    if e > 0.02 then
        local m = MATX.fissures[s]
        Couleur(m, e * expo, e * expo, e * expo)
        render.SetMaterial(m)
        for i = 1, #Z.lac do Z.lac[i]:Draw() end
    end
    render.SetStencilEnable(false)
end

-- ── DESSIN : LES BLOCS ET LE GIVRE DES CORPS ───────────────────────────────────────────────────────────────────
local function DessinerBlocs(now, quoi)
    local e = MOD[quoi]
    if not IsValid(e) then return end
    for ent, B in pairs(blocs) do
        if IsValid(ent) and not ent:IsDormant() then
            local p = ent:GetPos()
            local vu, d = DansLeChamp(p.x, p.y, p.z + 60, 90)
            if vu and d < LOIN_1 then
                ANG:SetUnpacked(0, B.lacet, 0)
                Poser(e, p.x, p.y, p.z + (Sortie(now - B.t0, 0.28) - 1) * 125, ANG, 1)
            end
        end
    end
end

local function DessinerGivre(now)
    if not MATX.ok then return end
    local dt = FrameTime()
    for i, g in pairs(gelC) do
        if now > g.t + 0.9 then g.but = 0 end
        g.v = math.Approach(g.v, g.but, dt * 1.6)
        local e = Entity(i)
        if g.v <= 0 and g.but <= 0 then
            gelC[i] = nil
        elseif IsValid(e) and not e:IsDormant() and e:GetColor().a > 60 and (e ~= LocalPlayer() or e:ShouldDrawLocalPlayer())
            and not Cache(e) then
            local p = e:GetPos()
            local vu, d = DansLeChamp(p.x, p.y, p.z + 36, 50)
            if vu and d < 1800 then
                -- il monte des pieds a la tete
                local av = render.EnableClipping(true)
                render.PushCustomClipPlane(BAS, -(p.z + 4 + 74 * (blocs[e] and 1 or g.v)))
                render.MaterialOverride(MATX.givre)
                e:DrawModel()
                render.MaterialOverride(nil)
                render.PopCustomClipPlane()
                render.EnableClipping(av)
            end
        end
    end
end

-- ── DESSIN : BRUME BASSE ET FLOCONS ────────────────────────────────────────────────────────────────────────────
-- au silence, le blizzard se fige : les flocons restent en l'air ou ils sont
local function TempsBlizzard(Z, now)
    if not Z.rupture then return now end
    local s = now - Z.rupture
    if s < RY.SILENCE then return Z.rupture + 0.04 * Borne(s / 0.1) end
    return Z.rupture + s - RY.SILENCE
end

local function DessinerBrume(Z, now, d)
    if not Z.brume then return end
    local t = now - Z.t0
    local f = Doux((t - Z.annonce * 0.8) / Z.montee)
    if Z.rupture then f = f * (1 - Doux((now - Z.rupture - RY.SILENCE - 0.4) / 3)) end
    if f <= 0.01 then return end
    local tb = TempsBlizzard(Z, now)
    local c = 255 * Mel(0.80, 0.22)
    for m = 1, 4 do
        render.SetMaterial(MATX.brume[m])
        for _, B in ipairs(Z.brume) do
            if B.m == m then
                local a = B.a + (tb - Z.t0) * B.v
                local x, y = Z.pos.x + cos(a) * B.r, Z.pos.y + sin(a) * B.r
                local vu, db = DansLeChamp(x, y, B.z + 60, B.t)
                if vu then
                    local al = 78 * f * B.f * Borne((db - B.t * 0.45) / (B.t * 0.9))
                    if al > 1 then
                        VP:SetUnpacked(x, y, B.z + B.t * 0.25)
                        render.DrawSprite(VP, B.t * 1.5, B.t * 0.62, Col(c * 0.82, c * 0.92, c, al))
                    end
                end
            end
        end
    end
    if d > Z.rayon * 1.5 then return end
    -- les flocons : une boite de 800 u qui suit l'oeil, balayee par un vent tournant
    local pres = f * Proche(d, Z.rayon * 1.1, Z.rayon * 1.5)
    local rx, ry = OEIL.x - Z.pos.x, OEIL.y - Z.pos.y
    local n = max(1, sqrt(rx * rx + ry * ry))
    local w = Borne(n / 300)
    local vx, vy = -ry / n * 330 * w + 60, rx / n * 330 * w
    local L = 800
    local cf = 255 * Mel(1, 0.62)
    render.SetMaterial(MATX.flocon)
    for i = 1, 240 do
        local k = 0.6 + 0.8 * A(i * 3)
        local x = (A(i * 7) * L + tb * vx * k - OEIL.x) % L - L * 0.5
        local y = (A(i * 11) * L + tb * vy * k - OEIL.y) % L - L * 0.5
        local z = (A(i * 13) * 420 - tb * 70 * k + 14 * sin(tb * 2 + i) - OEIL.z) % 420 - 210
        local dx = sqrt(x * x + y * y + z * z)
        if dx > 60 and x * AXE.x + y * AXE.y + z * AXE.z > dx * CHAMP then
            VP:SetUnpacked(OEIL.x + x, OEIL.y + y, OEIL.z + z)
            local s = (1.5 + 1.9 * A(i * 5)) * (0.7 + dx / 600)
            local q = 235 * pres * min(1, (dx - 60) / 80) * Borne((L * 0.5 - dx) / 90)
            if q > 3 then render.DrawSprite(VP, s, s, Col(cf * 0.94, cf * 0.98, cf, q)) end
        end
    end
end

-- ── L'ECRAN : le froid vide les couleurs, le silence les eteint, l'eclat blanchit ──────────────────────────────
local CM = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
-- rend le froid (0..1, ce que les couleurs perdent) et l'eclair (0..1)
function RY.Ecran(Z, now)
    local t = now - Z.t0
    if Z.rupture then
        local s = now - Z.rupture
        local base = min(0.75, RY.Ecran0(Z, Z.rupture - Z.t0))
        if Z.mode ~= 1 then return base * (1 - Doux(s / 1.2)), 0 end
        if s < RY.SILENCE then return base + (1 - base) * Doux(s / 0.18), 0 end
        s = s - RY.SILENCE
        return 1 - Doux(s / 1.4), (1 - Borne(s / 0.55)) ^ 2
    end
    return RY.Ecran0(Z, t), 0
end
function RY.Ecran0(Z, t)
    if t < Z.annonce then return 0.75 * Doux(t / (Z.annonce * 0.8)) end
    return 0.75 - 0.40 * Doux((t - Z.annonce - Z.montee * 0.5) / Z.montee)
end

local function DessinerEcran()
    local now = CurTime()
    local froid, eclair = 0, 0
    local o = EyePos()
    for _, Z in ipairs(zones) do
        local k = Proche(o:Distance(Z.pos), Z.rayon * 1.02, Z.rayon * 1.5)
        if k > 0 then
            local f, e = RY.Ecran(Z, now)
            froid, eclair = max(froid, f * k), max(eclair, e * k)
        end
    end
    if froid > 0.01 or eclair > 0.01 then
        -- l'eclair teinte, il n'aveugle pas : on doit voir les futs se casser
        CM["$pp_colour_addg"] = 0.006 * froid + 0.018 * eclair
        CM["$pp_colour_addb"] = 0.030 * froid + 0.050 * eclair
        CM["$pp_colour_brightness"] = -0.045 * froid + 0.030 * eclair
        CM["$pp_colour_contrast"] = 1 + 0.10 * froid + 0.12 * eclair
        CM["$pp_colour_colour"] = 1 - 0.82 * froid
        DrawColorModify(CM)
    end
    local g = gelC[LocalPlayer():EntIndex()]
    if g and g.v > 0.02 and MATX and MATX.ok then
        local c = 255 * Mel(1, 0.55)
        surface.SetMaterial(MATX.ecran)
        surface.SetDrawColor(c, c, c, min(255, 235 * g.v ^ 1.1))
        surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
    end
end

-- ── LES CROCHETS (n'existent que tant qu'il y a quelque chose a dessiner) ──────────────────────────────────────
local NOM = "ArkRyusetsuka"
local actif = false

local function Retirer(i)
    local Z = zones[i]
    Z.fini = true
    if IsValid(Z.vent) then Z.vent:Stop() end
    if IsValid(Z.em) then Z.em:Finish() end
    for _, m in ipairs(Z.lac) do m:Destroy() end
    if Z.debord then Z.debord:Destroy() end
    table.remove(zones, i)
end

local function Arreter()
    actif = false
    hook.Remove("Think", NOM)
    hook.Remove("PostDrawOpaqueRenderables", NOM)
    hook.Remove("PostDrawTranslucentRenderables", NOM)
    hook.Remove("RenderScreenspaceEffects", NOM)
end

local function Penser()
    local now = CurTime()
    if not PRET and not IsValid(MOD[LISTE[1]]) then Preparer() end
    for i = #zones, 1, -1 do
        local Z = zones[i]
        local t = now - Z.t0
        local fin = Z.rupture and (Z.mode == 3 and 0 or Z.rupture + RY.SILENCE + RY.RETOMBEE)
            or Z.t0 + Z.annonce + Z.montee + Z.duree + 4        -- la rupture s'est perdue : on s'efface quand meme
        if now >= fin then
            Retirer(i)
        else
            -- 28 etapes, a finir en une demi-seconde quelle que soit la cadence
            for _ = 1, math.Clamp(math.ceil(FrameTime() * 60), 1, 8) do PreparerZone(Z) end
            Evenements(Z, now, t)
            Vent(Z, t)
            local e = Eclat(Z, now)
            if e > 0.1 and Z.pos:DistToSqr(EyePos()) < 4000 * 4000 then
                -- `brightness` est un exposant entier pour le moteur (0,15 = 0 = pleine couleur) : on dose par la couleur
                local L, k = DynamicLight(40000 + Z.id), 0.35 + 0.65 * nuit
                if L then
                    L.pos = Z.lum
                    L.r, L.g, L.b = 70 * k, 160 * k, 255 * k
                    L.brightness = min(3.5, 1 + 1.2 * e)
                    L.size = Z.explose and Z.mode == 1 and 1500 or 700
                    L.decay = 1500
                    L.dietime = now + 0.15
                    L.nomodel = true
                end
                -- les corps : un reflet bleu la nuit seulement ; en plein jour il brulait la peau et les habits en blanc
                k = 0.2 * nuit * min(1.5, e)
                L = k > 0.02 and DynamicLight(40000 + Z.id, true)
                if L then
                    L.pos = Z.lum
                    L.r, L.g, L.b = 40 * k, 120 * k, 255 * k
                    L.brightness = 1
                    L.size = 420
                    L.decay = 1500
                    L.dietime = now + 0.15
                end
            end
        end
    end
    for ent, B in pairs(blocs) do
        if not IsValid(ent) or now > B.fin + 0.5 then blocs[ent] = nil end
    end
    if #zones == 0 and #debris == 0 and next(blocs) == nil and next(gelC) == nil then Arreter() end
end

-- Le 2e argument vaut vrai dans la vue principale des que le ciel 2D est dessine (OPTIMISATION.md) : seul le 3e (ciel
-- 3D) est a sauter. ARK_KIRI_RENDU = passe de la salle du ciel de Kiri : rien a y dessiner.
local function DessinerOpaque(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU or not MATX then return end
    local now = CurTime()
    Lumiere()
    Voir()
    local proche, dp
    for _, Z in ipairs(zones) do
        local d = Z.pos:DistToSqr(OEIL)
        if not dp or d < dp then proche, dp = Z, d end
    end
    for _, Z in ipairs(zones) do
        local vu, d = DansLeChamp(Z.pos.x, Z.pos.y, Z.pos.z + 200, Z.rayon * 1.7)
        if vu and d < LOIN_2 then
            DessinerLac(Z, now, d, Z == proche)
            Eclairer(Z, now)
            DessinerCouronne(Z, now)
            if d < LOIN_1 * 1.5 then DessinerHerses(Z, now) end
            FinEclairer()
        end
    end
    if #debris > 0 or next(blocs) ~= nil then
        local Z = zones[1]
        if Z then Eclairer(Z, now) end
        DessinerDebris(now)
        DessinerBlocs(now, "cristal_b")
        if Z then FinEclairer() end
    end
end

local function DessinerTranslucide(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU or not MATX then return end
    local now = CurTime()
    Voir()
    DessinerGivre(now)
    if next(blocs) ~= nil then
        local Z = zones[1]
        if Z then Eclairer(Z, now) end
        DessinerBlocs(now, "cristal_a")
        if Z then FinEclairer() end
    end
    for _, Z in ipairs(zones) do
        local vu, d = DansLeChamp(Z.pos.x, Z.pos.y, Z.pos.z, Z.rayon * 1.5)
        if vu and d < LOIN_1 * 1.6 then DessinerBrume(Z, now, d) end
    end
end

function Activer()
    ChargerMateriaux()
    if actif then return end
    actif = true
    hook.Add("Think", NOM, Penser)
    hook.Add("PostDrawOpaqueRenderables", NOM, DessinerOpaque)
    hook.Add("PostDrawTranslucentRenderables", NOM, DessinerTranslucide)
    hook.Add("RenderScreenspaceEffects", NOM, DessinerEcran)
end

-- ── CE QUE DIT LE SERVEUR ──────────────────────────────────────────────────────────────────────────────────────
local function SlotLibre()
    for s = 1, SLOTS do
        local pris = false
        for _, Z in ipairs(zones) do pris = pris or Z.slot == s end
        if not pris then return s end
    end
end

net.Receive(RY.NET_ZERO, function()
    local id, ply, t0, pos = net.ReadUInt(16), net.ReadEntity(), net.ReadDouble(), net.ReadVector()
    local rayon, annonce, montee, duree = net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
    local rupture, mode = net.ReadDouble(), net.ReadUInt(2)
    for _, Z in ipairs(zones) do if Z.id == id then return end end
    local slot = SlotLibre()
    if not slot then return end
    Activer()
    zones[#zones + 1] = { id = id, ply = ply, t0 = t0, pos = pos, rayon = rayon, annonce = annonce, montee = montee,
        duree = duree, rupture = rupture > 0 and rupture or nil, mode = mode, slot = slot, lum = pos + HAUT * 70,
        grille = RY.Grille(pos, rayon), lac = {}, aiguilles = {}, plat = 0, haleine = 0 }
end)

net.Receive(RY.NET_RUPTURE, function()
    local id, t, mode = net.ReadUInt(16), net.ReadDouble(), net.ReadUInt(2)
    for _, Z in ipairs(zones) do
        if Z.id == id then Z.rupture, Z.mode = t, mode end
    end
end)

net.Receive(RY.NET_GEL, function()
    local now = CurTime()
    for _ = 1, net.ReadUInt(6) do
        local i, v = net.ReadUInt(13), net.ReadUInt(5) / 31
        local g = gelC[i]
        if not g then
            g = { v = 0 }
            gelC[i] = g
        end
        g.but, g.t = v, now
    end
    Activer()
end)

net.Receive(RY.NET_BLOC, function()
    local ent, pos, etat, duree = net.ReadEntity(), net.ReadVector(), net.ReadUInt(2), net.ReadFloat()
    local now = CurTime()
    Activer()
    if etat == 1 then
        if IsValid(ent) then blocs[ent] = { t0 = now, fin = now + duree, lacet = ent:EntIndex() * 47 % 360 } end
        local em = ParticleEmitter(pos, false)
        Bouffee(em, pos.x, pos.y, pos.z + 8, 5, 80, 150, 150, 0.4)
        if em then em:Finish() end
        return
    end
    if IsValid(ent) then blocs[ent] = nil end
    -- le bloc vole en eclats : fort sous la lame du porteur, plus doux quand un allie le casse
    local fort = etat == 2
    local em = ParticleEmitter(pos, false)
    Bouffee(em, pos.x, pos.y, pos.z + 40, fort and 8 or 4, 120, fort and 320 or 160, 150, 0.4)
    for k = 1, 3 do Paillettes(em, pos.x, pos.y, pos.z + 25 * k, fort and 10 or 5, fort and 420 or 220, 5) end
    if em then em:Finish() end
    for _ = 1, fort and 16 or 9 do
        local a, v = math.Rand(0, TOUR), math.Rand(60, fort and 380 or 170)
        Debris(now, pos.x, pos.y, pos.z + math.Rand(10, 100), cos(a) * v, sin(a) * v, math.Rand(40, fort and 340 or 180),
            math.Rand(0.25, 0.7), "plaque_b", pos.z + 2, math.Rand(1.4, 2.6))
    end
    if fort then Secousse(pos.x, pos.y, pos.z, 4 * Proche(EyePos():Distance(pos), 300, 900), 0.3) end
end)

-- nettoyage de la map ou rechargement du fichier : plus rien ne reste
hook.Add("PostCleanupMap", "ArkRyusetsuka_Client", function()
    for i = #zones, 1, -1 do Retirer(i) end
    for i = #debris, 1, -1 do debris[i] = nil end
end)

