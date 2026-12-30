-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/client/cl_doton_pics_roche.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────
--
-- PICS DE ROCHE, COTE CLIENT : LES PICS ET LA POUSSIERE.
--
-- Le serveur envoie un message par lancer (sv : doton_pics_roche.lua). Ici on
-- rejoue la trajectoire au meme pas que lui (ARK_PICS_ROCHE.Plan) et on pose
-- aux memes points ce qu'il creait en entites reseau :
--   * au depart de chaque projectile : un pic + une poussiere ;
--   * a chaque pas qui posait un pic : un pic au sol + une poussiere ;
--   * a l'impact : un pic + un anneau de poussiere.
-- Chaque pic vit 0,8 s, comme avant.
--
-- LE TEMPS. L'horloge du lancer part a la RECEPTION du message, plus un tick :
-- le visuel a le retard des degats affiches, qui arrivent par le meme chemin,
-- et chaque projectile part et avance aux memes ticks que sur le serveur
-- (PR.DepartProjectile, PR.PeriodePas). L'arret d'un projectile sur une cible
-- arrive donc un tick AVANT que le client n'atteigne ce pas. S'il arrive quand
-- meme en retard (gigue), ce qui avait ete pose au-dela est retire et
-- l'impact pose a sa place. L'ancien pic, entite reseau, s'affichait lui
-- apres l'interpolation du client (~100 ms) : ce tick ne retarde rien.
--
-- LES PICS SUPERPOSES. Les projectiles d'un lancer suivent la meme ligne : le
-- serveur posait, a chaque endroit, un pic par projectile, au meme point, a
-- 0,075 s d'ecart. Des modeles opaques identiques au meme endroit ne se voient
-- qu'une fois : ici un endroit = un modele, garde tant qu'au moins un de ces
-- pics vivrait. Meme image, ~10 fois moins de modeles. La poussiere, elle, se
-- cumule a l'ecran (transparence) : une par pic, comme avant.
--
-- LES BORNES. Rien n'est pose au-dela de `ark_pics_roche_distance` (3000 u),
-- pas de poussiere au-dela de 2000 u (la poussiere de pas, OPTIMISATION.md §5).
-- Au plus `ark_pics_roche_plafond` modeles a la fois : au-dela on reprend celui
-- qui allait disparaitre le plus tot. Les modeles sont dans une reserve
-- reutilisee, quatre crees au plus par image.
--
-- PAR IMAGE : rien n'est alloue (OPTIMISATION.md §2). Les vecteurs et la trace
-- sont des tampons de fichier ; seul EyePos() rend un vecteur neuf, et
-- seulement a une image ou quelque chose est a poser.

local PR = ARK_PICS_ROCHE   -- autorun/sh_doton_pics_roche.lua, charge avant autorun/client/

local cvPlafond = CreateClientConVar("ark_pics_roche_plafond", "96", false, false,
    "Pics de Roche : nombre maximum de pics affiches en meme temps (0 = aucun)", 0, 256)
local cvDistance = CreateClientConVar("ark_pics_roche_distance", tostring(PR.DIST_ENVOI), false, false,
    "Pics de Roche : distance maximale d'affichage des pics, en unites", 0, PR.DIST_ENVOI)

local DIST_POUSSIERE = 2000
local CREES_PAR_IMAGE = 4
local HOOK_PENSER = "ARK_DotonPics_Client"

if util.PrecacheModel then util.PrecacheModel(PR.PIC_MODELE) end

-- ── Tampons ───────────────────────────────────────────────────────────────

local V_POS = Vector()
local V_FX = Vector()
local TR_RES = {}
local HULL_MIN = Vector(-PR.DEMI_HULL, -PR.DEMI_HULL, -PR.DEMI_HULL)
local HULL_MAX = Vector(PR.DEMI_HULL, PR.DEMI_HULL, PR.DEMI_HULL)

-- Le monde seul (les props statiques arrivent comme le monde) : les cibles,
-- c'est le serveur qui les connait.
local function MondeSeul(e) return e:IsWorld() end
local TR_MONDE = { start = Vector(), endpos = Vector(), mins = HULL_MIN, maxs = HULL_MAX,
                   mask = MASK_SHOT, filter = MondeSeul, output = TR_RES }

-- Pose au sol : une boite de 16 u sous le pic (OPTIMISATION / memoire « traces
-- de sol ») et MASK_SOLID_BRUSHONLY, qui ignore les joueurs : un joueur debout
-- sous la trajectoire ne devient pas le sol. On monte d'abord jusqu'au plafond
-- (220 u au plus, comme avant) : sous un toit, le pic tombait sur le toit.
local SOL_MIN, SOL_MAX = Vector(-8, -8, 0), Vector(8, 8, 1)
local TR_SOL = { start = Vector(), endpos = Vector(), mins = SOL_MIN, maxs = SOL_MAX,
                 mask = MASK_SOLID_BRUSHONLY, output = TR_RES }

local function Sol(x, y, z)
    local haut = z + 220
    TR_SOL.start:SetUnpacked(x, y, z)
    TR_SOL.endpos:SetUnpacked(x, y, haut)
    util.TraceHull(TR_SOL)
    if TR_RES.Hit and not TR_RES.StartSolid then haut = TR_RES.HitPos.z - 1 end

    TR_SOL.start:SetUnpacked(x, y, haut)
    TR_SOL.endpos:SetUnpacked(x, y, z - 1200)
    util.TraceHull(TR_SOL)
    if TR_RES.Hit and not TR_RES.StartSolid then
        return x, y, TR_RES.HitPos.z + 2
    end
    return x, y, z + 2
end

-- ── Reserve de modeles et modeles en service ──────────────────────────────
-- Gardee dans la globale : un rechargement du fichier ne perd pas ses modeles.

PR._cl = PR._cl or { libres = {}, n = 0, mdl = {}, fin = {}, lancer = {}, spot = {}, poses = 0, lancers = 0 }
local U = PR._cl
local LIBRES, U_MDL, U_FIN, U_LANCER, U_SPOT = U.libres, U.mdl, U.fin, U.lancer, U.spot
local creesCetteImage, imageCreation = 0, -1

local function Liberer(u)
    local m = U_MDL[u]
    if IsValid(m) then
        m:SetNoDraw(true)
        LIBRES[#LIBRES + 1] = m
    end
    local L, s = U_LANCER[u], U_SPOT[u]
    if L and s >= 0 then L.spotUse[s] = 0 end

    local n = U.n
    if u ~= n then
        U_MDL[u], U_FIN[u], U_LANCER[u], U_SPOT[u] = U_MDL[n], U_FIN[n], U_LANCER[n], U_SPOT[n]
        local L2, s2 = U_LANCER[u], U_SPOT[u]
        if L2 and s2 >= 0 then L2.spotUse[s2] = u end
    end
    U_MDL[n], U_FIN[n], U_LANCER[n], U_SPOT[n] = nil, nil, nil, nil
    U.n = n - 1
end

local function Modele(plafond)
    if plafond <= 0 then return nil end
    -- Au plafond : on reprend celui qui allait disparaitre le plus tot.
    if U.n >= plafond then
        local k, f = 1, U_FIN[1]
        for u = 2, U.n do
            if U_FIN[u] < f then k, f = u, U_FIN[u] end
        end
        Liberer(k)
        if U.n >= plafond then return nil end
    end
    while #LIBRES > 0 do
        local m = LIBRES[#LIBRES]
        LIBRES[#LIBRES] = nil
        if IsValid(m) then return m end
    end
    local image = FrameNumber()
    if image ~= imageCreation then imageCreation, creesCetteImage = image, 0 end
    if creesCetteImage >= CREES_PAR_IMAGE then return nil end
    creesCetteImage = creesCetteImage + 1
    local m = ClientsideModel(PR.PIC_MODELE, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return nil end
    m:SetModelScale(PR.PIC_ECHELLE, 0)
    return m
end

local function Servir(m, L, s, fin, x, y, z)
    V_POS:SetUnpacked(x, y, z)
    m:SetPos(V_POS)
    m:SetAngles(L.ang)
    m:SetNoDraw(false)
    local u = U.n + 1
    U.n = u
    U_MDL[u], U_FIN[u], U_LANCER[u], U_SPOT[u] = m, fin, L, s
    if s >= 0 then L.spotUse[s] = u end
end

-- ── Les lancers ───────────────────────────────────────────────────────────

local LANCERS = {}        -- liste compacte
local PAR_GRAINE = {}

local ETAT = { maintenant = 0, oeil = nil, image = -1, plafond = 0, dist2 = 0, pouss2 = 0 }

local function Oeil()
    if ETAT.image ~= FrameNumber() then
        ETAT.image = FrameNumber()
        ETAT.oeil = EyePos()
    end
    return ETAT.oeil
end

local function Pres(x, y, z, lim2)
    local o = Oeil()
    local dx, dy, dz = o.x - x, o.y - y, o.z - z
    return dx * dx + dy * dy + dz * dz <= lim2
end

-- Position du projectile apres le pas k (k peut etre fractionnaire : impact).
local function Pas(L, k)
    local d = k * L.plan.pas
    return L.ox + L.dx * d, L.oy + L.dy * d, L.oz + L.dz * d
end

local RATTRAPAGE = 0.25    -- une poussiere en retard de plus que ca n'est plus jouee

local function Poussiere(nom, x, y, z, t)
    if ETAT.maintenant - t > RATTRAPAGE then return end
    if not Pres(x, y, z, ETAT.pouss2) then return end
    V_FX:SetUnpacked(x, y, z)
    ParticleEffect(nom, V_FX, angle_zero)
end

-- Endroits : 0 = depart, 1..nT = pics de trainee, nT + 1 = impact sur le monde.
local function PosSpot(L, s)
    if not L.solFait[s] then
        local x, y, z
        if s == 0 then
            x, y, z = L.ox, L.oy, L.oz
        elseif s <= L.nT then
            x, y, z = Pas(L, L.plan.traine[s])
        else
            x, y, z = L.mx, L.my, L.mz
        end
        L.sx[s], L.sy[s], L.sz[s] = Sol(x, y, z)
        L.solFait[s] = true
    end
    return L.sx[s], L.sy[s], L.sz[s]
end

local function FinSpot(L, s)
    local f, nS = 0, L.nS
    for i = 1, L.count do
        local t = L.pose[(i - 1) * nS + s + 1]
        if t > 0 and t + PR.PIC_VIE > f then f = t + PR.PIC_VIE end
    end
    return f
end

-- Le projectile i pose son pic a l'endroit s, a l'instant t.
local function PoserSpot(L, i, s, t)
    L.pose[(i - 1) * L.nS + s + 1] = t
    local fin = t + PR.PIC_VIE
    if fin > L.spotFin[s] then L.spotFin[s] = fin end
    U.poses = U.poses + 1

    local u = L.spotUse[s]
    if u ~= 0 then
        U_FIN[u] = L.spotFin[s]
        return
    end
    if L.spotFin[s] <= ETAT.maintenant then return end   -- deja fini (rattrapage)
    local x, y, z = PosSpot(L, s)
    if not Pres(x, y, z, ETAT.dist2) then return end
    local m = Modele(ETAT.plafond)
    if m then Servir(m, L, s, L.spotFin[s], x, y, z) end
end

-- Pic d'impact sur une cible : a sa place, le point vient du serveur.
local function PoserImpactCible(L, i, t)
    U.poses = U.poses + 1
    if t + PR.PIC_VIE <= ETAT.maintenant then return end
    local x, y, z = Sol(L.ix[i], L.iy[i], L.iz[i])
    if not Pres(x, y, z, ETAT.dist2) then return end
    local m = Modele(ETAT.plafond)
    if m then Servir(m, L, -i, t + PR.PIC_VIE, x, y, z) end
end

local function Impact(L, i, t)
    if L.cible[i] then
        PoserImpactCible(L, i, t)
        Poussiere(PR.FX_IMPACT, L.ix[i], L.iy[i], L.iz[i] + PR.FX_DZ_IMPACT, t)
    else
        PoserSpot(L, i, L.nT + 1, t)
        Poussiere(PR.FX_IMPACT, L.mx, L.my, L.mz + PR.FX_DZ_IMPACT, t)
    end
end

-- Fait avancer le projectile i jusqu'a `maintenant`. Rend true s'il a fini.
local function AvancerProjectile(L, i, maintenant)
    local depart = L.lance[i]
    if depart > maintenant then return false end
    if depart >= L.coupe then return true end

    local c = L.curseur[i]
    if c < 0 then
        PoserSpot(L, i, 0, depart)
        Poussiere(PR.FX_DEPART, L.ox, L.oy, L.oz + PR.FX_DZ_PAS, depart)
        c = 0
    end

    local kFin = L.stop[i]                         -- pas d'impact, ou n + 1 : fin
    local kNow = math.floor((maintenant - depart) / L.periode) + 1
    local plan = L.plan
    while c < kNow and c < kFin do
        local k = c + 1
        local t = depart + (k - 1) * L.periode
        if t >= L.coupe then c = kFin break end
        c = k
        if k == kFin then
            if k <= plan.n then Impact(L, i, t) end
        elseif plan.pic[k] then
            PoserSpot(L, i, L.spotDuPas[k], t)
            local x, y, z = Pas(L, k)
            Poussiere(PR.FX_TRAINEE, x, y, z + PR.FX_DZ_PAS, t)
        end
    end
    L.curseur[i] = c
    return c >= kFin
end

local function Oublier(L, j)
    for u = U.n, 1, -1 do
        if U_LANCER[u] == L then Liberer(u) end
    end
    if PAR_GRAINE[L.graine] == L then PAR_GRAINE[L.graine] = nil end
    LANCERS[j] = LANCERS[#LANCERS]
    LANCERS[#LANCERS] = nil
end

local function Reglages(maintenant)
    ETAT.maintenant = maintenant
    ETAT.plafond = cvPlafond:GetInt()
    local d = cvDistance:GetFloat()
    ETAT.dist2 = d * d
    local p = math.min(d, DIST_POUSSIERE)
    ETAT.pouss2 = p * p
end

local function Penser()
    local maintenant = CurTime()
    Reglages(maintenant)

    local j = 1
    while j <= #LANCERS do
        local L = LANCERS[j]
        local fini = true
        for i = 1, L.count do
            if not AvancerProjectile(L, i, maintenant) then fini = false end
        end
        if fini and maintenant >= L.oubli then
            Oublier(L, j)
        else
            j = j + 1
        end
    end

    -- Les pics dont la vie est finie rentrent dans la reserve.
    local u = 1
    while u <= U.n do
        if U_FIN[u] <= maintenant or not IsValid(U_MDL[u]) then Liberer(u) else u = u + 1 end
    end

    if #LANCERS == 0 and U.n == 0 then hook.Remove("Think", HOOK_PENSER) end
end

-- ── Reception ─────────────────────────────────────────────────────────────

net.Receive(PR.NET_LANCER, function()
    local graine = net.ReadUInt(PR.BITS_GRAINE)
    local ox, oy, oz = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
    local dx, dy, dz = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
    local vitesse = net.ReadUInt(PR.BITS_VITESSE)
    local portee = net.ReadUInt(PR.BITS_PORTEE)
    local count = net.ReadUInt(PR.BITS_NOMBRE)
    local delai = net.ReadUInt(PR.BITS_DELAI) / 1000
    if count < 1 or vitesse <= 0 then return end

    local plan = PR.Plan(vitesse, portee)
    local maintenant = CurTime()
    local nT = #plan.traine
    -- Un tick de marge : voir LE TEMPS en tete de fichier.
    local base = maintenant + (engine.TickInterval() or PR.DT)
    local L = {
        graine = graine, base = base, coupe = math.huge, lance = {},
        ox = ox, oy = oy, oz = oz, dx = dx, dy = dy, dz = dz,
        ang = Vector(dx, dy, dz):Angle(),
        plan = plan, count = count, delai = delai, periode = PR.PeriodePas(),
        nT = nT, nS = nT + 2,
        stop = {}, curseur = {}, cible = {}, ix = {}, iy = {}, iz = {},
        pose = {}, spotFin = {}, spotUse = {}, solFait = {}, sx = {}, sy = {}, sz = {},
        spotDuPas = {},
    }
    for s = 1, nT do L.spotDuPas[plan.traine[s]] = s end
    for s = 0, nT + 1 do L.spotFin[s], L.spotUse[s] = 0, 0 end
    for q = 1, count * L.nS do L.pose[q] = 0 end

    -- Ou le monde arrete les projectiles : une trace pour tout le lancer, sur
    -- la meme ligne et la meme boite que les pas du serveur.
    local kMonde = plan.n + 1
    local long = plan.n * plan.pas
    if long > 0 then
        TR_MONDE.start:SetUnpacked(ox, oy, oz)
        TR_MONDE.endpos:SetUnpacked(ox + dx * long, oy + dy * long, oz + dz * long)
        util.TraceHull(TR_MONDE)
        if TR_RES.Hit then
            local dist = (TR_RES.Fraction or 0) * long
            kMonde = math.min(plan.n, math.floor(dist / plan.pas) + 1)
            local h = TR_RES.HitPos
            L.mx, L.my, L.mz = h.x, h.y, h.z
        end
    end
    L.kMonde = kMonde
    for i = 1, count do
        L.stop[i], L.curseur[i] = kMonde, -1
        L.lance[i] = base + PR.DepartProjectile(i, delai)
    end

    L.oubli = L.lance[count] + (plan.n + 1) * L.periode + PR.PIC_VIE + 1

    local ancien = PAR_GRAINE[graine]
    if ancien then
        for j = 1, #LANCERS do
            if LANCERS[j] == ancien then Oublier(ancien, j) break end
        end
    end
    PAR_GRAINE[graine] = L
    LANCERS[#LANCERS + 1] = L
    U.lancers = U.lancers + 1
    hook.Add("Think", HOOK_PENSER, Penser)
end)

-- Un projectile arrete sur une cible (i > 0), ou tout le lancer coupe (i = 0).
net.Receive(PR.NET_ARRET, function()
    local graine = net.ReadUInt(PR.BITS_GRAINE)
    local n = net.ReadUInt(PR.BITS_NOMBRE)
    local L = PAR_GRAINE[graine]
    local maintenant = CurTime()
    for _ = 1, n do
        local i = net.ReadUInt(PR.BITS_NOMBRE)
        if i == 0 then
            local ecoule = net.ReadFloat()
            if L then L.coupe = math.min(L.coupe, L.base + ecoule) end
        else
            local k = net.ReadUInt(PR.BITS_PAS)
            local frac = net.ReadUInt(PR.BITS_FRAC) / (2 ^ PR.BITS_FRAC - 1)
            if L and i <= L.count and k >= 1 and k <= L.plan.n and k <= L.stop[i] then
                L.stop[i] = k
                L.cible[i] = true
                L.ix[i], L.iy[i], L.iz[i] = Pas(L, k - 1 + frac)

                -- Arrive en retard : on retire ce que ce projectile a pose au-dela.
                if L.curseur[i] >= k then
                    Reglages(maintenant)
                    local nS = L.nS
                    for s = 1, L.nT + 1 do
                        local ks = (s <= L.nT) and L.plan.traine[s] or L.kMonde
                        local q = (i - 1) * nS + s + 1
                        if ks >= k and L.pose[q] > 0 then
                            L.pose[q] = 0
                            U.poses = U.poses - 1
                            L.spotFin[s] = FinSpot(L, s)
                            local u = L.spotUse[s]
                            if u ~= 0 then U_FIN[u] = L.spotFin[s] end
                        end
                    end
                    Impact(L, i, maintenant)
                end
            end
        end
    end
end)

-- Pour les essais en jeu : ce qui a ete recu et pose depuis la connexion.
concommand.Add("ark_pics_roche_stats", function()
    print(string.format("[Pics de Roche] %d lancer(s) recu(s), %d pic(s) pose(s) ; %d modele(s) affiche(s), %d en reserve ; %d lancer(s) en cours",
        U.lancers, U.poses, U.n, #LIBRES, #LANCERS))
end)

hook.Add("PostCleanupMap", HOOK_PENSER, function()
    for u = U.n, 1, -1 do Liberer(u) end
end)

