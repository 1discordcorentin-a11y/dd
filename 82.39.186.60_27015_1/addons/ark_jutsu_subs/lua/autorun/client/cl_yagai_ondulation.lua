-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_yagai_ondulation.lua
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

-- YAGAI : UN VRAI DRAGON QUI ONDULE (19/12/2026, retour d'Ao : « il est trop droit »).
-- Le dragon de la charge est un prop_dynamic du serveur (sub_yagai_activation.lua : modele arkaia_guydragon, echelle
-- 1,3, proprietaire = le lanceur, recale sur lui a chaque Think). Son corps est une chaine de 16 os (Body01 -> Body16,
-- environ 1 290 u a l'echelle du jeu), la tete pend a la racine. La sequence de boucle le garde droit.
-- Ici, cote client seulement, dans le rappel BuildBonePositions (il ne tourne que quand le dragon est dessine) :
--   1. le corps suit le chemin qu'a pris la tete (historique des positions) : dans un virage, il se courbe derriere elle ;
--   2. une onde en S court le long du corps, de la tete vers la queue, a la vitesse de la charge (le S reste pose sur le
--      sol pendant que le corps glisse dedans, comme un serpent) ; la tete reste dans l'axe, l'ampleur monte vers la queue ;
--   3. pour le lanceur seul, le corps passe sous sa camera (en descente, le chemin derriere lui est plus haut).
-- Chaque os du corps pivote autour de son point d'attache (echelle et pose de la sequence gardees) ; la tete et ses
-- os ne bougent pas. Coupe : ark_yagai_ondule 0 (le dragon redevient droit). Au-dela de 9 000 u, rien n'est calcule.
if SERVER then return end

local MODELE = "models/slayn/arkaia/arkaia_guydragon/arkaia_guydragon.mdl"
local cvOndule = CreateClientConVar("ark_yagai_ondule", "1", true, false, "Yagai : le corps du dragon ondule et suit la tete (0 = droit)")

ARK_YAGAI_ONDULE = ARK_YAGAI_ONDULE or {}
local Y = ARK_YAGAI_ONDULE
-- reglages (le banc de l'atelier les change a chaud)
Y.R = Y.R or {
    onde = 0.85,       -- longueur d'onde, en part de la longueur du corps
    ampleur = 0.085,   -- ecart lateral maximal, en part de la longueur du corps
    montee = 0.38,     -- part du corps sur laquelle l'ampleur monte depuis la tete
    vmin = 380,        -- vitesse minimale de l'onde (u/s) : le corps ondule encore au ralenti
    pente = 0.8,       -- part de la pente du chemin reprise par le corps (escaliers, collines)
    pentemax = 32,     -- pente maximale (deg)
    pli = 24,          -- pli maximal d'une articulation a la suivante (deg)
    haut = 22,         -- le corps plane un peu (u) : la sequence plonge la queue de 20 a 45 u sous le sol
    houle = 46,        -- houle verticale (u, creux au niveau du vol, jamais sous lui), decalee de l'onde laterale
    loin = 9000,       -- au-dela, le dragon reste tel que la sequence le pose
    sousOeil = 70,     -- pour le lanceur : pres de sa camera, le corps passe au moins a cette distance sous son oeil
    rayonOeil = 220,   -- rayon (u, a plat) autour de la camera ou cette garde est pleine ; elle se relache au-dela
}
-- le lanceur voit son dragon depuis une camera 760 u derriere sa tete (cl_ark_camera.lua, mode yagai_dragon) : dans
-- une descente, le chemin derriere lui est plus haut et le milieu du corps monterait dans sa vue
Y.R.sousOeil = Y.R.sousOeil or 70
Y.R.rayonOeil = Y.R.rayonOeil or 220
function Y.EstProprio(ent)
    return ent:GetOwner() == LocalPlayer()
end

local sin, atan2, deg, Clamp, sqrt, pi = math.sin, math.atan2, math.deg, math.Clamp, math.sqrt, math.pi
local NormalizeAngle = math.NormalizeAngle
local PAS = 10              -- un point d'historique tous les 10 u parcourus
local SAUT = 700            -- deplacement d'une image au-dela duquel l'historique repart (teleportation)

local function OsDuCorps(ent)
    local ids = {}
    for i = 1, 16 do
        local b = ent:LookupBone(string.format("Body%02d", i))
        if not b then return nil end
        ids[i] = b
    end
    return ids
end

-- historique du chemin, en tableaux de nombres (aucune table creee par point) : x, y, z et distance cumulee, du plus
-- ancien (index h0) au plus recent (index h1)
local function Vider(st, pos)
    st.hx[1], st.hy[1], st.hz[1], st.hd[1] = pos.x, pos.y, pos.z, 0
    st.h0, st.h1 = 1, 1
    st.dTot = 0
end

local function Noter(st, pos)
    local h0, h1 = st.h0, st.h1
    if h1 < h0 then Vider(st, pos) return end
    local hx, hy, hz, hd = st.hx, st.hy, st.hz, st.hd
    local dx, dy, dz = pos.x - hx[h1], pos.y - hy[h1], pos.z - hz[h1]
    local l = sqrt(dx * dx + dy * dy + dz * dz)
    if l > SAUT then
        Vider(st, pos)
        st.cap0 = nil
        return
    end
    if l < PAS then return end
    local d = hd[h1] + l
    h1 = h1 + 1
    hx[h1], hy[h1], hz[h1], hd[h1] = pos.x, pos.y, pos.z, d
    st.dTot = d
    -- on garde un corps et demi de chemin
    local garde = d - (st.L or 1300) * 1.5 - 200
    while h0 < h1 - 8 and hd[h0 + 1] < garde do h0 = h0 + 1 end
    -- de temps en temps, on ramene les points au debut des tableaux
    if h0 > 512 then
        local n = h1 - h0 + 1
        for k = 1, n do
            local s = h0 + k - 1
            hx[k], hy[k], hz[k], hd[k] = hx[s], hy[s], hz[s], hd[s]
        end
        for k = n + 1, h1 do hx[k], hy[k], hz[k], hd[k] = nil, nil, nil, nil end
        h0, h1 = 1, n
    end
    st.h0, st.h1 = h0, h1
end

-- points du chemin sous les os : Q[j] = point a la distance S[j] derriere la tete (tete = position actuelle de
-- l'entite). Les S[j] croissent : une seule passe dans l'historique, du plus recent au plus ancien.
local function Chemin(st, pos, S, n, recul, Q)
    local hx, hy, hz, hd = st.hx, st.hy, st.hz, st.hd
    local h0, h1 = st.h0, st.h1
    local dx, dy, dz = pos.x - hx[h1], pos.y - hy[h1], pos.z - hz[h1]
    local lTete = sqrt(dx * dx + dy * dy + dz * dz)
    local dDer = hd[h1]
    local dTete = dDer + lTete
    local i = h1 - 1
    for j = 1, n do
        local q = Q[j]
        local dCible = dTete - S[j]
        if dCible >= dDer then
            local t = lTete > 0.001 and (dCible - dDer) / lTete or 0
            q:SetUnpacked(hx[h1] + dx * t, hy[h1] + dy * t, hz[h1] + dz * t)
        else
            while i >= h0 and hd[i] > dCible do i = i - 1 end
            if i >= h0 then
                local b = i + 1
                local t = (dCible - hd[i]) / math.max(hd[b] - hd[i], 0.001)
                q:SetUnpacked(hx[i] + (hx[b] - hx[i]) * t, hy[i] + (hy[b] - hy[i]) * t, hz[i] + (hz[b] - hz[i]) * t)
            else
                -- plus loin que l'historique : tout droit derriere le plus ancien point, dans l'axe du depart
                local reste = hd[h0] - dCible
                q:SetUnpacked(hx[h0] - recul.x * reste, hy[h0] - recul.y * reste, hz[h0])
            end
        end
    end
end

-- ecart lateral (onde en S) et hauteur (vol + houle) a la distance s de la tete ; u monte de 0 a 1 depuis la tete
local function Rampe(s, montee)
    local u = Clamp(s / montee, 0, 1)
    return u * u * (3 - 2 * u)
end

-- objets de travail reutilises a chaque image : rien n'est cree dans la boucle (seules les 16 matrices que rend
-- GetBoneMatrix le sont, par le moteur)
local mRot, mInv, mQ, mOs = Matrix(), Matrix(), Matrix(), Matrix()
local angTmp = Angle()
local vDep = Vector()
-- origine de la vue principale de l'image (apres CalcView), et son numero d'image
local vueMain, vueImg = Vector(), -10
hook.Add("RenderScene", "ArkYagaiOndule", function(origine)
    if origine then vueMain:Set(origine) vueImg = FrameNumber() end
end)

local function Onduler(ent)
    local st = ent.ArkYagaiOnd
    if not st or not cvOndule:GetBool() then return end
    local pos = ent:GetPos()
    local cap = ent:GetAngles().y
    -- historique une fois par image (le rappel peut tourner plusieurs fois : ombre, reflets)
    local img = FrameNumber()
    if st.img ~= img then
        local maintenant = CurTime()
        local dt = Clamp(maintenant - (st.t or maintenant), 0, 0.1)
        st.t = maintenant
        Noter(st, pos)
        if not st.cap0 then st.cap0 = Angle(0, cap, 0):Forward() end
        -- vitesse lissee (deplacement de l'image), puis phase de l'onde
        if dt > 0 and st.der then
            local v = math.min(pos:Distance(st.der) / dt, 3000)
            st.vit = (st.vit or v) + (v - (st.vit or v)) * math.min(dt * 5, 1)
        end
        st.der = pos
        local k = 2 * pi / math.max((st.L or 1300) * Y.R.onde, 100)
        st.phase = ((st.phase or 0) + k * math.max(st.vit or 0, Y.R.vmin) * dt) % (2 * pi)
        st.img = img
    end
    -- les os se calculent une fois par image, au premier dessin du dragon, qui peut etre le reflet de l'eau : EyePos()
    -- y donne l'oeil retourne sous la surface. On prend la vue principale, relevee par RenderScene.
    local oeil = vueImg >= img - 1 and vueMain or EyePos()
    if oeil:DistToSqr(pos) > Y.R.loin * Y.R.loin then return end
    if not Y.EstProprio(ent) or vueImg < img - 1 then oeil = nil end
    local ids = st.ids
    -- pose de la sequence : matrices des os du corps et position de leur point d'attache
    local M, Px, Py, Pz = st.M, st.Px, st.Py, st.Pz
    for i = 1, 16 do
        local m = ent:GetBoneMatrix(ids[i])
        if not m then return end
        M[i] = m
        local _, _, _, x, _, _, _, y, _, _, _, z = m:Unpack()
        Px[i], Py[i], Pz[i] = x, y, z
    end
    -- longueur du corps (echelle comprise) et distance de chaque os a la tete
    local S, L = st.S, 0
    S[1] = 0
    for i = 2, 16 do
        local dx, dy, dz = Px[i] - Px[i - 1], Py[i] - Py[i - 1], Pz[i] - Pz[i - 1]
        L = L + sqrt(dx * dx + dy * dy + dz * dz)
        S[i] = L
    end
    local dernier = L / 15
    L = L + dernier
    S[17] = L
    st.L = L
    local R = Y.R
    local k = 2 * pi / math.max(L * R.onde, 100)
    local A = L * R.ampleur
    local montee = math.max(L * R.montee, 1)
    local phase = st.phase or 0
    -- inverse du cap de l'entite (un lacet seul : son inverse est le lacet oppose)
    angTmp:SetUnpacked(0, -cap, 0)
    mInv:SetAngles(angTmp)
    local Q = st.Q
    Chemin(st, pos, S, 17, st.cap0, Q)
    -- depart de l'os courant (le premier reste a sa place)
    local nx, ny, nz = Px[1], Py[1], Pz[1]
    local latA, hautA = 0, 0
    local lacetPrec, tangPrec = 0, 0
    for i = 1, 16 do
        local s1 = S[i + 1]
        local ls = s1 - S[i]
        -- direction du chemin sous ce segment (vers la tete) : cap et pente
        local a, b = Q[i], Q[i + 1]
        local tx, ty, tz = a.x - b.x, a.y - b.y, a.z - b.z
        local th = sqrt(tx * tx + ty * ty)
        local lacet, tangage = 0, 0
        if th > 0.5 then
            lacet = NormalizeAngle(deg(atan2(ty, tx)) - cap)
            tangage = Clamp(-deg(atan2(tz, th)) * R.pente, -R.pentemax, R.pentemax)
        end
        local u = Rampe(s1, montee)
        local onde = k * s1 - phase
        -- onde en S : pente de l'ecart lateral sur le segment
        local latB = A * u * sin(onde)
        lacet = lacet + deg(atan2(latB - latA, ls))
        latA = latB
        -- houle verticale : le segment monte vers la queue quand le corps s'eleve (tangage positif = queue plus haute)
        local hautB = u * (R.haut + R.houle * 0.5 * (1 + sin(onde + 1.3)))
        tangage = tangage + deg(atan2(hautB - hautA, ls))
        hautA = hautB
        -- une articulation ne plie que de R.pli degres : un virage sec de la tete se repartit sur le cou et le corps
        lacet = Clamp(lacet, lacetPrec - R.pli, lacetPrec + R.pli)
        tangage = Clamp(tangage, tangPrec - R.pli, tangPrec + R.pli)
        -- q = rotation monde du segment : cap vise, moins le cap de l'entite deja contenu dans la pose ; l'os suivant
        -- s'accroche au bout du segment tourne par q
        local sx, sy, sz = 0, 0, 0
        if i < 16 then sx, sy, sz = Px[i + 1] - Px[i], Py[i + 1] - Py[i], Pz[i + 1] - Pz[i] end
        local qx, qy, qz
        for essai = 1, 3 do
            angTmp:SetUnpacked(tangage, cap + lacet, 0)
            mRot:SetAngles(angTmp)
            mQ:Set(mRot)
            mQ:Mul(mInv)
            local e11, e12, e13, _, e21, e22, e23, _, e31, e32, e33 = mQ:Unpack()
            qx = nx + e11 * sx + e12 * sy + e13 * sz
            qy = ny + e21 * sx + e22 * sy + e23 * sz
            qz = nz + e31 * sx + e32 * sy + e33 * sz
            -- garde de la camera du lanceur : le bout du segment passe sous son oeil (pleine pres de la camera,
            -- relachee au-dela de rayonOeil) ; on baisse le segment juste assez
            if not oeil or i == 16 or essai == 3 then break end
            local dx, dy = qx - oeil.x, qy - oeil.y
            local zmax = oeil.z - R.sousOeil + math.max(sqrt(dx * dx + dy * dy) - R.rayonOeil, 0) * 0.6
            if qz <= zmax then break end
            tangage = tangage - deg(math.asin(Clamp((qz - zmax) / math.max(ls, 1), 0, 1))) - 0.5
        end
        lacetPrec, tangPrec = lacet, tangage
        mOs:Set(mQ)
        mOs:Mul(M[i])
        vDep:SetUnpacked(nx, ny, nz)
        mOs:SetTranslation(vDep)
        ent:SetBoneMatrix(ids[i], mOs)
        nx, ny, nz = qx, qy, qz
    end
end

local function Suivre(ent)
    if not IsValid(ent) or ent.ArkYagaiOnd then return end
    if ent:GetClass() ~= "prop_dynamic" or ent:GetModel() ~= MODELE then return end
    local ids = OsDuCorps(ent)
    if not ids then return end
    local Q = {}
    for j = 1, 17 do Q[j] = Vector() end
    ent.ArkYagaiOnd = { ids = ids, hx = {}, hy = {}, hz = {}, hd = {}, h0 = 1, h1 = 0,
        M = {}, Px = {}, Py = {}, Pz = {}, S = {}, Q = Q }
    -- le corps se courbe hors de la boite du modele droit : boite elargie, sinon il disparait au bord de l'ecran
    ent:SetRenderBounds(Vector(-1500, -1500, -300), Vector(1500, 1500, 700))
    ent:AddCallback("BuildBonePositions", Onduler)
end
Y.Suivre = Suivre

hook.Add("NetworkEntityCreated", "ArkYagaiOndule", Suivre)
hook.Add("OnEntityCreated", "ArkYagaiOndule", function(ent)
    -- le modele n'est pas encore connu a la creation : on regarde a l'image suivante
    if ent:GetClass() ~= "prop_dynamic" then return end
    timer.Simple(0, function() Suivre(ent) end)
end)

