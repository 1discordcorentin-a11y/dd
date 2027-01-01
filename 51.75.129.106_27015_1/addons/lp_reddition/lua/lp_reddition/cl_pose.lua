-- oink.industries
-- lua source: addons/lp_reddition/lua/lp_reddition/cl_pose.lua
--[[-------------------------------------------------------------------------
    lp_reddition : pose du corps (client)
    Exécuté dans le rappel BuildBonePositions des joueurs à genoux ou attachés.
    Les os sont placés directement dans le monde à partir du squelette réel
    (même méthode que les bras dans le dos des menottes de lp_police) : le résultat
    ne dépend pas des axes propres à chaque modèle.
      - à genoux : mains en l'air, coudes vers l'extérieur ;
      - attaché  : tout le corps est couché face contre terre, puis bras dans le dos ;
      - neutralisé (taser) : couché face contre terre, bras le long du corps, convulsions.
    Modèle sans squelette ValveBiped : rien n'est modifié (animation normale).
---------------------------------------------------------------------------]]
local R = LPReddition
local A = R.Config.Anim
local VERT = Vector(0, 0, 1)

local OS = {
    RU = "ValveBiped.Bip01_R_UpperArm", RF = "ValveBiped.Bip01_R_Forearm", RH = "ValveBiped.Bip01_R_Hand",
    LU = "ValveBiped.Bip01_L_UpperArm", LF = "ValveBiped.Bip01_L_Forearm", LH = "ValveBiped.Bip01_L_Hand",
    BA = "ValveBiped.Bip01_Pelvis", CO = "ValveBiped.Bip01_Neck1",
    RT = "ValveBiped.Bip01_R_Thigh", RC = "ValveBiped.Bip01_R_Calf", RP = "ValveBiped.Bip01_R_Foot",
    LT = "ValveBiped.Bip01_L_Thigh", LC = "ValveBiped.Bip01_L_Calf", LP = "ValveBiped.Bip01_L_Foot",
}
local ORTEILS = { R = "ValveBiped.Bip01_R_Toe0", L = "ValveBiped.Bip01_L_Toe0" }   -- facultatifs

-- identifiants des os, par modèle
local idsCache = {}
local function ids(ent)
    local mdl = ent:GetModel() or ""
    local c = idsCache[mdl]
    if c ~= nil then return c or nil end
    c = {}
    for k, nom in pairs(OS) do
        c[k] = ent:LookupBone(nom)
        if not c[k] then c = false break end
    end
    idsCache[mdl] = c
    return c or nil
end

-- descendants d'un os, calculés une fois par modèle
local arbres = {}
local function descendants(ent, id)
    local mdl = ent:GetModel() or ""
    arbres[mdl] = arbres[mdl] or {}
    local c = arbres[mdl][id]
    if c then return c end
    c = {}
    for i = 0, ent:GetBoneCount() - 1 do
        local p = ent:GetBoneParent(i)
        while p and p >= 0 do
            if p == id then c[#c + 1] = i break end
            p = ent:GetBoneParent(p)
        end
    end
    arbres[mdl][id] = c
    return c
end

local function position(ent, id)
    local m = ent:GetBoneMatrix(id)
    return m and m:GetTranslation()
end

-- tourne l'os « id » (et ce qui en dépend) pour que sa direction « actuelle » devienne « voulue »
local function aligner(ent, id, actuelle, voulue)
    local m = ent:GetBoneMatrix(id)
    if not m or actuelle:LengthSqr() < 0.01 or voulue:LengthSqr() < 0.01 then return end
    local a, b = actuelle:GetNormalized(), voulue:GetNormalized()
    local dot = math.Clamp(a:Dot(b), -1, 1)
    if dot > 0.99995 then return end
    local axe = a:Cross(b)
    if axe:LengthSqr() < 1e-8 then return end
    axe:Normalize()
    local deg = math.deg(math.acos(dot))
    local test = a:Angle()
    test:RotateAroundAxis(axe, deg)
    if test:Forward():Dot(b) < 0.99 then deg = -deg end
    local ang = m:GetAngles()
    ang:RotateAroundAxis(axe, deg)
    local nouveau = Matrix()
    nouveau:Set(m)
    nouveau:SetAngles(ang)
    local delta = nouveau * m:GetInverseTR()
    ent:SetBoneMatrix(id, nouveau)
    for _, i in ipairs(descendants(ent, id)) do
        local mi = ent:GetBoneMatrix(i)
        if mi then ent:SetBoneMatrix(i, delta * mi) end
    end
end

-- repère du corps tiré du squelette : droite (épaule G → D), haut (bassin → cou), avant (poitrine)
local function repere(ent, id)
    local pRU, pLU, pBA, pCO = position(ent, id.RU), position(ent, id.LU), position(ent, id.BA), position(ent, id.CO)
    if not pRU or not pLU or not pBA or not pCO then return end
    local haut = pCO - pBA
    if haut:LengthSqr() < 1 then return end
    haut:Normalize()
    local droite = pRU - pLU
    droite = droite - haut * droite:Dot(haut)
    if droite:LengthSqr() < 0.01 then return end
    droite:Normalize()
    return droite, haut, haut:Cross(droite), pBA
end

-- bras à deux segments : la main va en T, le coude du côté « pole »
local function bras(ent, iU, iF, iH, T, pole)
    local S, E0, H0 = position(ent, iU), position(ent, iF), position(ent, iH)
    if not S or not E0 or not H0 then return end
    local L1, L2 = S:Distance(E0), E0:Distance(H0)
    if L1 < 1 or L2 < 1 then return end
    local v = T - S
    local d = v:Length()
    local maxi = (L1 + L2) * 0.97
    if d > maxi then v = v * (maxi / d) d = maxi T = S + v end
    if d < 1 then return end
    local dir = v / d
    local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
    local h = math.sqrt(math.max(0, L1 * L1 - a * a))
    pole = pole - dir * pole:Dot(dir)
    if pole:LengthSqr() < 1e-4 then return end
    pole:Normalize()
    local E = S + dir * a + pole * h
    aligner(ent, iU, E0 - S, E - S)
    local E1, H1 = position(ent, iF), position(ent, iH)
    if E1 and H1 then aligner(ent, iF, H1 - E1, T - E1) end
end

local function longueurs(ent, iU, iF, iH)
    local S, E, H = position(ent, iU), position(ent, iF), position(ent, iH)
    if not S or not E or not H then return end
    return S:Distance(E), E:Distance(H), S
end

---------------------------------------------------------------- à genoux (jambes)
-- Le corps part de la pose debout (Anim.Genoux) : on le descend pour que les hanches soient à une
-- longueur de cuisse du sol, puis cuisses vers le bas, genoux au sol, tibias à plat vers l'arrière.
local function translater(ent, v)
    local T = Matrix()
    T:SetTranslation(v)
    for i = 0, ent:GetBoneCount() - 1 do
        local m = ent:GetBoneMatrix(i)
        if m then ent:SetBoneMatrix(i, T * m) end
    end
end

local function aGenoux(ent, id)
    local pRU, pLU = position(ent, id.RU), position(ent, id.LU)
    local pRT, pLT, pRC = position(ent, id.RT), position(ent, id.LT), position(ent, id.RC)
    if not pRU or not pLU or not pRT or not pLT or not pRC then return end
    local droite = pRU - pLU
    droite.z = 0
    if droite:LengthSqr() < 1 then return end
    droite:Normalize()
    local avant = VERT:Cross(droite)
    local sol = ent:GetPos().z
    local Lt = pRT:Distance(pRC)
    if Lt < 4 then return end
    -- hanches à (cuisse × inclinaison + rayon du genou) du sol
    local hanche = (pRT.z + pLT.z) / 2
    translater(ent, VERT * (sol + Lt * A.GenouxCuisse + A.GenouxSol - hanche))
    for _, c in ipairs({ { id.RT, id.RC, id.RP, "R" }, { id.LT, id.LC, id.LP, "L" } }) do
        local H0, K0 = position(ent, c[1]), position(ent, c[2])
        if not H0 or not K0 then return end
        -- cuisse : presque verticale, genou un peu en avant
        local K = H0 - VERT * (Lt * A.GenouxCuisse) + avant * (Lt * A.GenouxAvance)
        aligner(ent, c[1], K0 - H0, K - H0)
        -- tibia : à plat vers l'arrière, cheville un peu levée
        local K1, P0 = position(ent, c[2]), position(ent, c[3])
        if not K1 or not P0 then return end
        local Ls = K1:Distance(P0)
        aligner(ent, c[2], P0 - K1, (K1 - avant * Ls + VERT * A.GenouxCheville) - K1)
        -- pied : dessus du pied au sol, orteils vers l'arrière
        local iO = ent:LookupBone(ORTEILS[c[4]])
        local P1, O = position(ent, c[3]), iO and position(ent, iO)
        if P1 and O then aligner(ent, c[3], O - P1, -avant - VERT * 0.35) end
    end
end

---------------------------------------------------------------- mains en l'air
local function mainsEnLAir(ent, id)
    local droite, haut, avant = repere(ent, id)
    if not droite then return end
    for _, c in ipairs({ { id.RU, id.RF, id.RH, 1 }, { id.LU, id.LF, id.LH, -1 } }) do
        local L1, L2, S = longueurs(ent, c[1], c[2], c[3])
        if not L1 then return end
        local s = c[4]
        local T = S + droite * (s * L1 * A.MainsCote) + haut * (L2 * 0.95 + L1 * A.MainsHaut) + avant * A.MainsDevant
        bras(ent, c[1], c[2], c[3], T, droite * s - haut * 0.4)
    end
end

---------------------------------------------------------------- couché face contre terre, bras dans le dos
local function reglageDos()
    local r = LPPolice and LPPolice.ReglageMenottes and LPPolice.ReglageMenottes.ik
    return r or A.Dos
end

local function aplatir(ent, id)
    -- repère horizontal du corps debout (avant de le coucher)
    local pRU, pLU = position(ent, id.RU), position(ent, id.LU)
    if not pRU or not pLU then return false end
    local droite = pRU - pLU
    droite.z = 0
    if droite:LengthSqr() < 1 then return false end
    droite:Normalize()
    local avant = VERT:Cross(droite)
    -- rotation : haut → avant (la tête part devant), avant → bas (le visage contre le sol)
    local Ma, Mb = Matrix(), Matrix()
    Ma:SetForward(avant) Ma:SetRight(droite) Ma:SetUp(VERT)
    Mb:SetForward(-VERT) Mb:SetRight(droite) Mb:SetUp(avant)
    local rot = Mb * Ma:GetInverseTR()
    local pivot = ent:GetPos()
    local versPivot, depuisPivot = Matrix(), Matrix()
    versPivot:SetTranslation(-pivot)
    depuisPivot:SetTranslation(pivot - avant * A.SolRecul + VERT * A.SolHauteur)
    local T = depuisPivot * rot * versPivot
    for i = 0, ent:GetBoneCount() - 1 do
        local m = ent:GetBoneMatrix(i)
        if m then ent:SetBoneMatrix(i, T * m) end
    end
    return true
end

local function brasDansLeDos(ent, id)
    local droite, haut, avant, pBA = repere(ent, id)
    if not droite then return end
    local ik = reglageDos()
    for _, c in ipairs({ { id.RU, id.RF, id.RH, 1 }, { id.LU, id.LF, id.LH, -1 } }) do
        local s = c[4]
        local T = pBA - avant * ik.recul + haut * ik.hauteur + droite * (s * ik.ecart * 0.5)
        bras(ent, c[1], c[2], c[3], T, droite * (s * ik.coude) - avant * 0.5 - haut * 0.2)
    end
end

---------------------------------------------------------------- neutralisé : secousses
-- petites saccades de tout le corps au rythme des impulsions du taser, qui s'atténuent sur la fin
local function convulsions(ent)
    local amp = A.TaseSecousse or 0
    if amp <= 0 then return end
    local t = CurTime()
    local debut, fin = ent:GetNW2Float("LP_RedditionDebut", t), ent:GetNW2Float("LP_RedditionFin", t)
    local k = math.Clamp((fin - t) / math.max(0.1, fin - debut), 0, 1)
    if k <= 0 then return end
    local phase = (t * 19 + ent:EntIndex() * 0.37) % 1          -- ≈ 19 impulsions par seconde (comme le son)
    local a = amp * k * (phase < 0.35 and 1 or 0.25)
    local graine = math.floor(t * 19)
    local v = Vector(math.sin(graine * 12.9898) * a, math.sin(graine * 78.233) * a, math.abs(math.sin(graine * 39.425)) * a)
    translater(ent, v)
end

---------------------------------------------------------------- branchement
local function poser(ent)
    if not IsValid(ent) or not ent:Alive() then return end
    local e = R.Etat(ent)
    if e == 0 then return end
    local id = ids(ent)
    if not id then return end
    if e == R.GENOUX then
        if A.GenouxJambes ~= false then aGenoux(ent, id) end
        mainsEnLAir(ent, id)
    elseif e == R.TASE then
        if aplatir(ent, id) then convulsions(ent) end
    elseif aplatir(ent, id) then
        brasDansLeDos(ent, id)
    end
end
R.Poser = poser

-- Ne conserver le rappel que pendant la reddition. Invalider les matrices
-- à chaque transition, y compris au retour d'un joueur hors visibilité.
hook.Add("PrePlayerDraw", "LPReddition.Pose", function(ply)
    local etat = ply:Alive() and R.Etat(ply) or R.LIBRE
    if etat == R.LIBRE then
        if not ply.LPRedRappel then return end
        ply:RemoveCallback("BuildBonePositions", ply.LPRedRappel)
        ply.LPRedRappel, ply.LPRedPose = nil, nil
    else
        if ply.LPRedRappel and ply.LPRedPose == etat then return end
        if not ply.LPRedRappel then ply.LPRedRappel = ply:AddCallback("BuildBonePositions", poser) end
        ply.LPRedPose = etat
    end
    ply:InvalidateBoneCache()
end)

