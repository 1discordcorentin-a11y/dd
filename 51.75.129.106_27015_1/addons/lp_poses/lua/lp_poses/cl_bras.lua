-- oink.industries
-- lua source: addons/lp_poses/lua/lp_poses/cl_bras.lua
--[[-------------------------------------------------------------------------
    lp_poses : bras des postures fixes (client)
    Solveur à deux segments (épaule → coude → main), le même principe que les bras dans le dos des menottes
    (lp_police) : les os sont placés dans le monde à partir des positions réelles du squelette, donc le résultat
    ne dépend pas des axes propres à chaque modèle de joueur. Exécuté dans le rappel BuildBonePositions,
    seulement pour les joueurs en posture (le rappel s'arrête aussitôt pour les autres).
---------------------------------------------------------------------------]]
local P = LPPoses
local VERT = Vector(0, 0, 1)
local NOMS = {
    RU = "ValveBiped.Bip01_R_UpperArm", RF = "ValveBiped.Bip01_R_Forearm", RH = "ValveBiped.Bip01_R_Hand",
    LU = "ValveBiped.Bip01_L_UpperArm", LF = "ValveBiped.Bip01_L_Forearm", LH = "ValveBiped.Bip01_L_Hand",
}
local JAMBES = {
    RT = "ValveBiped.Bip01_R_Thigh", RC = "ValveBiped.Bip01_R_Calf", RP = "ValveBiped.Bip01_R_Foot",
    LT = "ValveBiped.Bip01_L_Thigh", LC = "ValveBiped.Bip01_L_Calf", LP = "ValveBiped.Bip01_L_Foot",
}

-- os qui dépendent d'un os (avant-bras, main, doigts, os de torsion…), calculés une fois par modèle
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

-- tourne l'os « id » (et ce qui en dépend) autour de son origine pour que « actuelle » devienne « voulue »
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

-- place les deux bras selon la posture (D / G : main et coude dans le repère du torse)
function P.PlacerBras(ent, posture)
    local id = {}
    for k, nom in pairs(NOMS) do
        id[k] = ent:LookupBone(nom)
        if not id[k] then return end
    end
    local pRU, pLU = position(ent, id.RU), position(ent, id.LU)
    if not pRU or not pLU then return end
    local droite = pRU - pLU
    droite.z = 0
    if droite:LengthSqr() < 1 then return end
    droite:Normalize()
    local avant = VERT:Cross(droite)
    local centre = (pRU + pLU) * 0.5
    for _, cote in ipairs({ { "RU", "RF", "RH", 1, "D", "ValveBiped.Bip01_R_Finger2" }, { "LU", "LF", "LH", -1, "G", "ValveBiped.Bip01_L_Finger2" } }) do
        local iU, iF, iH, s = id[cote[1]], id[cote[2]], id[cote[3]], cote[4]
        local bras = posture[cote[5]] or posture.D
        local S, E0, H0 = position(ent, iU), position(ent, iF), position(ent, iH)
        if not S or not E0 or not H0 then return end
        local L1, L2 = S:Distance(E0), E0:Distance(H0)
        if L1 < 1 or L2 < 1 then return end
        local m, c = bras.main, bras.coude
        local T = centre + avant * m.x + droite * (s * m.y) + VERT * m.z
        local v = T - S
        local d = v:Length()
        local maxi = (L1 + L2) * 0.97
        if d > maxi then v = v * (maxi / d) d = maxi T = S + v end
        if d < 1 then return end
        local dir = v / d
        local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
        local h = math.sqrt(math.max(0, L1 * L1 - a * a))
        local pole = avant * c.x + droite * (s * c.y) + VERT * c.z
        pole = pole - dir * pole:Dot(dir)
        if pole:LengthSqr() < 1e-4 then pole = -avant end
        pole:Normalize()
        local E = S + dir * a + pole * h
        aligner(ent, iU, E0 - S, E - S)
        local E1, H1 = position(ent, iF), position(ent, iH)
        if E1 and H1 then aligner(ent, iF, H1 - E1, T - E1) end
        -- poignet (facultatif) : la main prolonge l'avant-bras, inclinée de « poignet » (avant, écart, hauteur)
        local pg = bras.poignet
        local iM = pg and ent:LookupBone(cote[6])
        if iM then
            local F2, H2, M2 = position(ent, iF), position(ent, iH), position(ent, iM)
            if F2 and H2 and M2 then
                local voulu = (T - F2):GetNormalized() + avant * pg.x + droite * (s * pg.y) + VERT * pg.z
                aligner(ent, iH, M2 - H2, voulu)
            end
        end
        local pre = s == 1 and "ValveBiped.Bip01_R_Finger" or "ValveBiped.Bip01_L_Finger"
        if bras.paume or bras.plate then P.MainPlate(ent, iH, pre, s, bras, droite, avant) end
    end
    if posture.Jambes then P.SerrerJambes(ent, posture.Jambes, droite, avant) end
end

-- main à plat (salut) : la paume tournée vers « paume », doigts tendus et serrés, pouce le long de l'index.
-- Côté paume = (doigts × (auriculaire − index)) × côté (vérifié sur le squelette ValveBiped, les deux mains).
local function osDoigt(ent, pre, suf) return ent:LookupBone(pre .. suf) end
local function repereMain(ent, iH, pre, s)
    local i2, i1, i4 = osDoigt(ent, pre, "2"), osDoigt(ent, pre, "1"), osDoigt(ent, pre, "4")
    if not i2 or not i1 or not i4 then return end
    local H, M, F1, F4 = position(ent, iH), position(ent, i2), position(ent, i1), position(ent, i4)
    if not H or not M or not F1 or not F4 then return end
    local ax = (M - H):GetNormalized()
    local lat = (F4 - F1):GetNormalized()
    return ax, lat, ax:Cross(lat):GetNormalized() * s
end
function P.MainPlate(ent, iH, pre, s, bras, droite, avant)
    local ax, lat, n = repereMain(ent, iH, pre, s)
    if not ax then return end
    local q = bras.paume
    if q then
        local cible = avant * q.x + droite * (s * q.y) + VERT * q.z
        cible = cible - ax * cible:Dot(ax)
        n = n - ax * n:Dot(ax)
        if cible:LengthSqr() > 1e-6 and n:LengthSqr() > 1e-6 then aligner(ent, iH, n, cible) end
        ax, lat, n = repereMain(ent, iH, pre, s)
        if not ax then return end
    end
    if not bras.plate then return end
    for _, f in ipairs({ "1", "2", "3", "4" }) do
        for _, suf in ipairs({ "", "1", "2" }) do
            local b = osDoigt(ent, pre, f .. suf)
            local m = b and ent:GetBoneMatrix(b)
            if m then aligner(ent, b, m:GetForward(), ax) end
        end
    end
    local pouce = (ax - lat * 0.12 + n * 0.08):GetNormalized()
    for _, suf in ipairs({ "0", "01", "02" }) do
        local b = osDoigt(ent, pre, suf)
        local m = b and ent:GetBoneMatrix(b)
        if m then aligner(ent, b, m:GetForward(), pouce) end
    end
end

-- pieds rapprochés (garde-à-vous) : chaque pied glisse vers l'axe du corps, genou vers l'avant
function P.SerrerJambes(ent, j, droite, avant)
    local id = {}
    for k, nom in pairs(JAMBES) do
        id[k] = ent:LookupBone(nom)
        if not id[k] then return end
    end
    local pRT, pLT = position(ent, id.RT), position(ent, id.LT)
    if not pRT or not pLT then return end
    local milieu = (pRT + pLT) * 0.5
    for _, cote in ipairs({ { "RT", "RC", "RP", 1 }, { "LT", "LC", "LP", -1 } }) do
        local iT, iC, iP, s = id[cote[1]], id[cote[2]], id[cote[3]], cote[4]
        local S, K0, F0 = position(ent, iT), position(ent, iC), position(ent, iP)
        if not S or not K0 or not F0 then return end
        local L1, L2 = S:Distance(K0), K0:Distance(F0)
        if L1 < 1 or L2 < 1 then return end
        local lateral = (F0 - milieu):Dot(droite)
        local T = F0 + droite * (s * j.ecart - lateral)
        local v = T - S
        local d = v:Length()
        local maxi = (L1 + L2) * 0.999
        if d > maxi then v = v * (maxi / d) d = maxi T = S + v end
        if d < 1 then return end
        local dir = v / d
        local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
        local h = math.sqrt(math.max(0, L1 * L1 - a * a))
        local pole = avant - dir * avant:Dot(dir)
        if pole:LengthSqr() < 1e-4 then return end
        pole:Normalize()
        local K = S + dir * a + pole * h
        aligner(ent, iT, K0 - S, K - S)
        local K1, F1 = position(ent, iC), position(ent, iP)
        if K1 and F1 then aligner(ent, iC, F1 - K1, T - K1) end
    end
end

-- un rappel par joueur, posé la première fois qu'il est dessiné en posture ; ne fait rien hors posture
hook.Add("PrePlayerDraw", "LPPoses.Bras", function(ply)
    if ply.LPPosesRappel then return end
    local p = P.Posture(ply)
    if not p or not p.D then return end
    ply.LPPosesRappel = ply:AddCallback("BuildBonePositions", function(ent)
        if not IsValid(ent) then return end
        local q = P.Posture(ent)
        if q and q.D and not ent:InVehicle() then P.PlacerBras(ent, q) end
    end)
end)

