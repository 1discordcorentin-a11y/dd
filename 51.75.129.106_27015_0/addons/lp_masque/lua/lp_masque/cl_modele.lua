-- oink.industries
-- lua source: addons/lp_masque/lua/lp_masque/cl_modele.lua
--[[-------------------------------------------------------------------------
    lp_masque : masque visible sur la tête des joueurs + geste des bras (client)

    Un seul modèle client, dessiné pour chaque porteur après son corps (PostPlayerDraw), placé au
    centre de la tête (point d'attache « eyes », sinon os de la tête), puis décalé selon
    Config.Reglages par modèle de joueur. Aucun calcul pour les joueurs sans masque.

    Geste (mettre / enlever, Config.DureeGeste) : la main droite monte devant le visage, la gauche
    tire la sangle derrière la tête ; le masque apparaît / disparaît à mi-geste, mains devant.
    Modèle sans squelette ValveBiped : masque et geste ignorés.
---------------------------------------------------------------------------]]
local M = LPMasque
local cfg = M.Config
local TETE = "ValveBiped.Bip01_Head1"

---------------------------------------------------------------- modèle partagé
local ent, prochainEssai = nil, 0
local function modele()
    if IsValid(ent) then return ent end
    if CurTime() < prochainEssai then return nil end
    prochainEssai = CurTime() + 15
    if not file.Exists(cfg.Modele, "GAME") then                    -- pack de contenu absent
        print("[lp_masque] modèle introuvable : " .. cfg.Modele .. " (pack « Liberty Paris - Masque à gaz » non installé ?)")
        return nil
    end
    ent = ClientsideModel(cfg.Modele, RENDERGROUP_OPAQUE)
    if not IsValid(ent) then return nil end
    ent:SetNoDraw(true)
    return ent
end

---------------------------------------------------------------- repère de la tête
-- 1. Point d'attache « eyes » du modèle (présent sur les modèles de type citoyen) : position des yeux,
--    avant = regard, haut = haut de la tête. Le centre de la tête est 3,4 unités derrière les yeux.
-- 2. Sinon, os de la tête : on prend ses axes les plus proches de ceux du buste.
-- Le buste (bassin → cou, épaule droite → épaule gauche) sert aussi de garde-fou : un point d'attache
-- orienté de travers est ignoré. Tout est recalculé à chaque image (aucun cache d'orientation).
local OS_BASSIN, OS_COU = "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Neck1"
local OS_EPD, OS_EPG = "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_L_UpperArm"
local BASE_YEUX = { avant = -3.4, haut = -0.6 }      -- centre de la tête vu depuis les yeux
local BASE_OS = { avant = 0.8, haut = 3.4 }          -- centre de la tête vu depuis l'os Head1

local function pos(ply, nom)
    local id = ply:LookupBone(nom)
    local m = id and ply:GetBoneMatrix(id)
    return m and m:GetTranslation()
end

local function buste(ply)
    local b, c, d, g = pos(ply, OS_BASSIN), pos(ply, OS_COU), pos(ply, OS_EPD), pos(ply, OS_EPG)
    if not b or not c or not d or not g then return nil end
    local haut = c - b
    if haut:LengthSqr() < 1 then return nil end
    haut:Normalize()
    local ga = g - d
    ga = ga - haut * ga:Dot(haut)
    if ga:LengthSqr() < 0.01 then return nil end
    ga:Normalize()
    return ga:Cross(haut), ga, haut                   -- avant, gauche, haut
end

local attaches = {}
local function attacheYeux(ply)
    local mdl = ply:GetModel() or ""
    local a = attaches[mdl]
    if a == nil then
        a = ply:LookupAttachment("eyes") or 0
        attaches[mdl] = a
    end
    return a > 0 and a or nil
end

local function vecteurs(m) return { m:GetForward(), m:GetRight(), m:GetUp() } end

-- centre de la tête + vecteurs avant, gauche, haut de la tête (ou nil) ; 2e retour : méthode
function M.RepereTete(ply)
    local bav, bga, bha = buste(ply)
    local ia = attacheYeux(ply)
    if ia then
        local a = ply:GetAttachment(ia)
        if a then
            local av, ha = a.Ang:Forward(), a.Ang:Up()
            if not bav or (av:Dot(bav) > 0.2 and ha:Dot(bha) > 0.2) then
                local ga = ha:Cross(av)
                return a.Pos + av * BASE_YEUX.avant + ha * BASE_YEUX.haut, av, ga, ha, "yeux"
            end
        end
    end
    if not bav then return nil end
    local id = ply:LookupBone(TETE)
    local m = id and ply:GetBoneMatrix(id)
    if not m then return nil end
    local V = vecteurs(m)
    local iu, du = 1, 0
    for i = 1, 3 do
        local d = V[i]:Dot(bha)
        if math.abs(d) > math.abs(du) then iu, du = i, d end
    end
    local iav, dav = nil, 0
    for i = 1, 3 do
        if i ~= iu then
            local d = V[i]:Dot(bav)
            if math.abs(d) > math.abs(dav) then iav, dav = i, d end
        end
    end
    if not iav then return nil end
    local ha = V[iu] * (du > 0 and 1 or -1)
    local av = V[iav] * (dav > 0 and 1 or -1)
    av = av - ha * av:Dot(ha)
    if av:LengthSqr() < 1e-4 then return nil end
    av:Normalize()
    return m:GetTranslation() + av * BASE_OS.avant + ha * BASE_OS.haut, av, ha:Cross(av), ha, "os"
end

-- où se trouve le masque : position, angles, réglage
function M.Placement(ply)
    local p, av, ga, ha = M.RepereTete(ply)
    if not p then return nil end
    local r = M.Reglage(ply:GetModel())
    local o = p + av * r.avant + ga * r.gauche + ha * r.haut
    if r.tangage and r.tangage ~= 0 then
        local a = av:AngleEx(ha)
        a:RotateAroundAxis(ga, -r.tangage)
        av, ha = a:Forward(), a:Up()
    end
    -- studiomdl tourne les modèles (non $staticprop) de 90° : l'avant du masque compilé est son axe +Y.
    -- On oriente donc l'axe +Y du modèle vers l'avant de la tête (avant du repère = droite de la tête).
    return o, (-ga):AngleEx(ha), r, av, ga, ha
end

---------------------------------------------------------------- dessin
local echelleM = Matrix()
hook.Add("PostPlayerDraw", "LPMasque.Modele", function(ply)
    if ply:GetNW2Int("LPMasque", 0) == 0 and not (M.Apercu and M.Apercu(ply)) then return end
    if not M.SurLeVisage(ply) and not (M.Apercu and M.Apercu(ply)) then return end
    local e = modele()
    if not e then return end
    local o, ang, r = M.Placement(ply)
    if not o then return end
    e:SetPos(o)
    e:SetAngles(ang)
    local s = r.echelle or 1
    if s ~= 1 then
        echelleM:Identity()
        echelleM:Scale(Vector(s, s, s))
        e:EnableMatrix("RenderMultiply", echelleM)
    else
        e:DisableMatrix("RenderMultiply")
    end
    e:SetBodygroup(1, r.sangles == false and 1 or 0)
    e:SetupBones()
    e:DrawModel()
end)

---------------------------------------------------------------- geste des bras (2 segments, comme lp_reddition)
local OS = {
    RU = "ValveBiped.Bip01_R_UpperArm", RF = "ValveBiped.Bip01_R_Forearm", RH = "ValveBiped.Bip01_R_Hand",
    LU = "ValveBiped.Bip01_L_UpperArm", LF = "ValveBiped.Bip01_L_Forearm", LH = "ValveBiped.Bip01_L_Hand",
}
local idsCache = {}
local function ids(e)
    local mdl = e:GetModel() or ""
    local c = idsCache[mdl]
    if c ~= nil then return c or nil end
    c = {}
    for k, nom in pairs(OS) do
        c[k] = e:LookupBone(nom)
        if not c[k] then c = false break end
    end
    idsCache[mdl] = c
    return c or nil
end

local arbres = {}
local function descendants(e, id)
    local mdl = e:GetModel() or ""
    arbres[mdl] = arbres[mdl] or {}
    local c = arbres[mdl][id]
    if c then return c end
    c = {}
    for i = 0, e:GetBoneCount() - 1 do
        local p = e:GetBoneParent(i)
        while p and p >= 0 do
            if p == id then c[#c + 1] = i break end
            p = e:GetBoneParent(p)
        end
    end
    arbres[mdl][id] = c
    return c
end

local function position(e, id)
    local m = e:GetBoneMatrix(id)
    return m and m:GetTranslation()
end

local function aligner(e, id, actuelle, voulue)
    local m = e:GetBoneMatrix(id)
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
    e:SetBoneMatrix(id, nouveau)
    for _, i in ipairs(descendants(e, id)) do
        local mi = e:GetBoneMatrix(i)
        if mi then e:SetBoneMatrix(i, delta * mi) end
    end
end

local function bras(e, iU, iF, iH, T, pole)
    local S, E0, H0 = position(e, iU), position(e, iF), position(e, iH)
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
    aligner(e, iU, E0 - S, E - S)
    local E1, H1 = position(e, iF), position(e, iH)
    if E1 and H1 then aligner(e, iF, H1 - E1, T - E1) end
end

-- poids du geste : les mains montent (0 → 0,35), restent au visage, redescendent (0,65 → 1)
local function poids(p)
    local function lisse(a, b, x) x = math.Clamp((x - a) / (b - a), 0, 1) return x * x * (3 - 2 * x) end
    return lisse(0, 0.35, p) * (1 - lisse(0.65, 1, p))
end
M.PoidsGeste = poids

local function poser(e)
    if not IsValid(e) or not e:Alive() then return end
    local etat = e:GetNW2Int("LPMasque", 0)
    if etat ~= M.MISE and etat ~= M.RETRAIT then return end
    local w = poids(M.Avancement(e))
    if w <= 0.01 then return end
    local id = ids(e)
    if not id then return end
    local p, av, ga, ha = M.RepereTete(e)
    if not p then return end
    local r = M.Reglage(e:GetModel())
    local centre = p + av * r.avant + ga * r.gauche + ha * r.haut
    -- main droite : devant le visage (tient le masque), coude vers la droite et le bas
    local H0 = position(e, id.RH)
    if H0 then
        local T = centre + av * 5.5 - ga * 1.2 - ha * 0.5
        bras(e, id.RU, id.RF, id.RH, LerpVector(w, H0, T), -ga - ha * 0.4)
    end
    -- main gauche : sur le côté / l'arrière de la tête (tire la sangle), coude levé vers la gauche
    local G0 = position(e, id.LH)
    if G0 then
        local T = centre + ga * 3.2 + ha * 3.0 - av * 1.5
        bras(e, id.LU, id.LF, id.LH, LerpVector(w, G0, T), ga + ha * 0.3)
    end
end

-- rappel posé une fois par joueur (ne fait rien hors du geste) ; pas pour les joueurs lointains
hook.Add("PrePlayerDraw", "LPMasque.Geste", function(ply)
    if ply.LPMasqueRappel then return end
    local e = ply:GetNW2Int("LPMasque", 0)
    if e ~= M.MISE and e ~= M.RETRAIT then return end
    ply.LPMasqueRappel = ply:AddCallback("BuildBonePositions", function(p) poser(p) end)
end)

---------------------------------------------------------------- diagnostic
-- lp_masque_info : modèle trouvé ? méthode de placement sur toi et sur le joueur visé
concommand.Add("lp_masque_info", function()
    local moi = LocalPlayer()
    print("[lp_masque] version " .. tostring(M.Version))
    print("  modèle " .. cfg.Modele .. " : " .. (file.Exists(cfg.Modele, "GAME") and "présent" or "ABSENT (pack non installé)"))
    local cibles = { moi }
    local tr = moi:GetEyeTrace()
    if IsValid(tr.Entity) and tr.Entity:IsPlayer() then cibles[2] = tr.Entity end
    for _, p in ipairs(cibles) do
        local o, av, ga, ha, methode = M.RepereTete(p)
        print(string.format("  %s (%s) : état %d, placement %s", p:Nick(), p:GetModel(), M.Etat(p),
            o and methode or "IMPOSSIBLE (pas de point « eyes » ni d'os de tête utilisable)"))
    end
end)

