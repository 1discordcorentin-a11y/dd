-- oink.industries
-- lua source: addons/ark_minato/lua/ark_minato/techniques/_kunai_main.lua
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

local E = ARK_MINATO
if SERVER then return end

local function KS() return E.KUNAI_HIRAI or {} end

local POS, ANG = Vector(0, 0, 0), Angle(0, 0, 0)
E.KUNAI_MAIN_POS, E.KUNAI_MAIN_ANG = POS, ANG

local reglage = CreateClientConVar("ark_minato_kunai_main_reglage", "", false, false)
local dernier
local function Repere()
    local v = reglage:GetString()
    if v == "" then return POS, ANG end
    if not dernier or dernier.s ~= v then
        local n = {}
        for x in string.gmatch(v, "[-%d%.]+") do n[#n + 1] = tonumber(x) or 0 end
        dernier = { s = v, p = Vector(n[1] or 0, n[2] or 0, n[3] or 0), a = Angle(n[4] or 0, n[5] or 0, n[6] or 0) }
    end
    return dernier.p, dernier.a
end
local STYLES = { Minato = true, MinatoAvant = true }
local tenus = {}
E._KunaiMain = tenus

-- 09/12/2026 (FPS) : PostPlayerDraw ArkMin_KunaiMain tourne pour chaque joueur a chaque image et y ecrivait
-- ply.ArkMinImageNatif (ecriture par le __newindex C de l'entite). L'image est gardee ici, dans une table a cle faible ;
-- son seul lecteur, Corps, lit cette table OU l'ancien champ : meme resultat. Coupe-circuit ark_aa_lecture_joueur 0
-- (cree aussi par ark_aa/sh_ark_aa_anim.lua) : champ d'avant.
local KMR = {on = true, img = setmetatable({}, {__mode = "k"})}
do
    local cv = GetConVar("ark_aa_lecture_joueur") or CreateConVar("ark_aa_lecture_joueur", "1", FCVAR_REPLICATED,
        "1 = crochets ArkAA par joueur sans le __index de player.lua, meme resultat (0 = lectures d'avant)")
    KMR.on = cv:GetBool()
    timer.Create("ArkMin_KunaiLectureJoueur", 1, 0, function() KMR.on = cv:GetBool() end)
end

function E.KunaiMainActif(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    local w = ply:GetActiveWeapon()
    if not IsValid(w) then return false end
    local c = w:GetClass()
    if c == "weapon_ark_aa" then return STYLES[ply:GetNW2String("ArkAA_Style", "")] == true end
    return string.sub(c, 1, 18) == "weapon_ark_minato_"
end

-- Une AUTRE technique joue son animation (Rasengan, mudras...) : pas une
-- sequence du kit Minato. La posture s'efface et le kunai est range le temps
-- du geste, puis revient tout seul -- l'arme, elle, n'a jamais quitte la main.
function E.GesteAutreTechnique(ply)
    local seq = ARK_ANIM and ARK_ANIM.GesteEnCours and ARK_ANIM.GesteEnCours(ply)
    if not seq then return false end
    return not (string.find(seq, "minato", 1, true) or string.find(seq, "hirai", 1, true))
end

function E.KunaiTenu(ply)
    if E.KunaiMainActif(ply) then return true end
    if not IsValid(ply) or not ply:Alive() then return false end
    if E.TientKunaiTechnique and E.TientKunaiTechnique(ply) then return true end
    if E.ProxyEtat and E.ProxyEtat(ply) then return true end
    local st = ply.ArkAA_Anim
    return st ~= nil and not st.posture and type(st.seq) == "string" and string.find(st.seq, "minato", 1, true) ~= nil
end

local function Corps(ply)

    local p = ply.ArkAA_Proxy
    if p and p.map and IsValid(p.corps) and not p.corps:GetNoDraw() and p.imageRendu and FrameNumber() - p.imageRendu <= 1 then return p.corps end
    local c = E.CorpsVisible and E.CorpsVisible(ply)
    if IsValid(c) and not c:GetNoDraw() then

        if not c.ArkMinKunaiRO and c.RenderOverride then
            local ro = c.RenderOverride
            c.ArkMinKunaiRO = true
            c.RenderOverride = function(corps, drapeaux)
                corps.ArkMinImageRendu = FrameNumber()
                ro(corps, drapeaux)
            end
        end
        local im = c.ArkMinImageRendu
        if im and FrameNumber() - im <= 1 then return c end
        return
    end

    local fn = FrameNumber()
    if KMR.img[ply] == fn or ply.ArkMinImageNatif == fn then return ply end
    return nil
end

local function Modele(ply)
    local m = tenus[ply]
    if IsValid(m) then return m end
    local K = KS()
    if not K.modele then return end
    m = ClientsideModel(K.modele, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return end
    m:SetNoDraw(true)
    m:SetModelScale(K.echelle_main or 1, 0)
    tenus[ply] = m
    return m
end

local creuxCvar = CreateClientConVar("ark_minato_kunai_main_creux", "", false, false)
local OS = { "R_Hand", "R_Finger1", "R_Finger2", "R_Finger3", "R_Finger4", "R_Finger21", "R_Finger31", "R_Finger22", "R_Finger32" }
local idsOs = {}
local function Os(corps)
    local mdl = corps:GetModel()
    local t = idsOs[mdl]
    if t == nil then
        t = {}
        for _, n in ipairs(OS) do
            local i = corps:LookupBone("ValveBiped.Bip01_" .. n)
            if not i then t = false break end
            t[n] = i
        end
        idsOs[mdl] = t
    end
    return t
end
local function P(corps, i) local m = corps:GetBoneMatrix(i) return m and m:GetTranslation() end
local reglageCreux = { s = nil, v = { 0, 0, 0, 0 } }

local PRISE_MAIN_POS, PRISE_MAIN_ANG = Vector(3.0234, -0.5264, -0.1136), Angle(-0.011, -1.034, 179.629)
local function PrisePoing(corps)
    local ids = Os(corps)
    if not ids then return end
    local m = corps:GetBoneMatrix(ids.R_Hand)
    if not m then return end
    local creux, ang = LocalToWorld(PRISE_MAIN_POS, PRISE_MAIN_ANG, m:GetTranslation(), m:GetAngles())
    local v = creuxCvar:GetString()
    if v ~= reglageCreux.s then
        local r = {}
        for x in string.gmatch(v, "[-%d%.]+") do r[#r + 1] = tonumber(x) or 0 end
        reglageCreux = { s = v, v = { r[1] or 0, r[2] or 0, r[3] or 0, r[4] or 0 } }
    end
    local g = reglageCreux.v
    if g[1] ~= 0 or g[2] ~= 0 or g[3] ~= 0 then
        creux = creux + ang:Forward() * g[1] - ang:Right() * g[2] + ang:Up() * g[3]
    end
    if g[4] ~= 0 then ang:RotateAroundAxis(ang:Up(), g[4]) end
    return creux, ang
end
E.KunaiPrisePoing = PrisePoing

local LAME_GARDE = Angle(-21.765, 0.286, -1.490)
local ANGLE_NUL = Angle(0, 0, 0)

local LAME_COUPS = Angle(2.838, 0.004, 0.157)
local VOL = { debut = 141, fin = 153, n_images = 200, pas = 8, ech = {
    {28.753, 1.521, 42.457, 21.61, 25.86, 95.82}, {28.605, 0.718, 42.792, 20.98, 30.49, 101.30}, {28.457, -0.085, 43.126, 19.94, 35.01, 106.67}, {28.309, -0.888, 43.460, 18.51, 39.37, 111.90},
    {28.161, -1.691, 43.794, 16.72, 43.54, 116.96}, {28.013, -2.495, 44.129, 14.59, 47.50, 121.82}, {27.865, -3.298, 44.463, 12.16, 51.21, 126.47}, {27.717, -4.101, 44.797, 9.44, 54.69, 130.91},
    {27.569, -4.904, 45.131, 6.48, 57.91, 135.15}, {27.570, -4.975, 45.345, 0.92, 63.18, 142.08}, {27.572, -5.047, 45.559, -5.22, 67.76, 148.50}, {27.574, -5.119, 45.773, -11.81, 71.68, 154.51},
    {27.576, -5.191, 45.988, -18.77, 74.99, 160.22}, {27.578, -5.263, 46.202, -26.00, 77.69, 165.78}, {27.580, -5.334, 46.416, -33.45, 79.74, 171.35}, {27.582, -5.406, 46.630, -41.03, 81.04, 177.15},
    {27.583, -5.478, 46.844, -48.67, 81.35, -176.49}, {27.585, -5.550, 47.046, -56.45, 80.54, -169.05}, {27.587, -5.622, 47.248, -64.07, 77.23, -159.37}, {27.589, -5.694, 47.450, -71.19, 68.79, -144.75},
    {27.591, -5.765, 47.652, -76.81, 48.83, -118.74}, {27.593, -5.837, 47.854, -78.41, 12.64, -76.54}, {27.594, -5.909, 48.056, -74.65, -17.26, -40.62}, {27.596, -5.981, 48.258, -68.16, -31.05, -20.74},
    {27.598, -6.053, 48.460, -60.76, -36.74, -8.80}, {27.600, -6.124, 48.647, -53.85, -38.96, -0.71}, {27.602, -6.196, 48.833, -46.84, -39.45, 5.88}, {27.604, -6.268, 49.020, -39.85, -38.83, 11.67},
    {27.606, -6.340, 49.206, -32.92, -37.43, 17.05}, {27.607, -6.412, 49.393, -26.13, -35.41, 22.27}, {27.609, -6.484, 49.579, -19.53, -32.84, 27.48}, {27.611, -6.555, 49.765, -13.18, -29.74, 32.82},
    {27.613, -6.627, 49.952, -7.13, -26.13, 38.40}, {27.615, -6.699, 50.118, -1.80, -22.46, 43.93}, {27.617, -6.771, 50.284, 3.14, -18.28, 49.80}, {27.619, -6.843, 50.450, 7.61, -13.59, 56.06},
    {27.620, -6.914, 50.616, 11.53, -8.37, 62.75}, {27.622, -6.986, 50.782, 14.80, -2.65, 69.88}, {27.624, -7.058, 50.948, 17.33, 3.55, 77.41}, {27.626, -7.130, 51.114, 19.04, 10.11, 85.28},
    {27.628, -7.202, 51.280, 19.86, 16.91, 93.37}, {27.630, -7.273, 51.416, 19.98, 22.91, 100.58}, {27.631, -7.345, 51.553, 19.39, 28.87, 107.76}, {27.633, -7.417, 51.689, 18.11, 34.67, 114.79},
    {27.635, -7.489, 51.825, 16.18, 40.21, 121.60}, {27.637, -7.561, 51.961, 13.65, 45.43, 128.11}, {27.639, -7.633, 52.098, 10.58, 50.27, 134.29}, {27.641, -7.704, 52.234, 7.02, 54.70, 140.14},
    {27.643, -7.776, 52.370, 3.05, 58.72, 145.66}, {27.644, -7.848, 52.453, -1.01, 62.32, 150.77}, {27.646, -7.920, 52.537, -5.38, 65.56, 155.64}, {27.648, -7.992, 52.620, -9.99, 68.45, 160.30},
    {27.650, -8.063, 52.704, -14.82, 70.99, 164.80}, {27.652, -8.135, 52.787, -19.83, 73.19, 169.19}, {27.654, -8.207, 52.870, -24.98, 75.05, 173.52}, {27.655, -8.279, 52.954, -30.25, 76.53, 177.88},
    {27.657, -8.351, 53.037, -35.60, 77.62, -177.66}, {27.659, -8.422, 53.045, -41.57, 78.49, -172.58}, {27.661, -8.494, 53.054, -47.57, 78.68, -167.08}, {27.663, -8.566, 53.062, -53.56, 77.92, -160.86},
    {27.665, -8.638, 53.071, -59.44, 75.76, -153.43}, {27.667, -8.710, 53.079, -65.09, 71.36, -143.91}, {27.668, -8.782, 53.088, -70.24, 63.15, -130.68}, {27.670, -8.853, 53.096, -74.31, 48.54, -111.11},
    {27.672, -8.925, 53.105, -76.28, 26.01, -83.67}, {27.674, -8.997, 53.079, -75.52, 2.42, -55.30}, {27.676, -9.069, 53.053, -72.36, -15.11, -32.96}, {27.678, -9.141, 53.027, -67.82, -25.60, -17.61},
    {27.680, -9.212, 53.001, -62.61, -31.45, -6.82}, {27.681, -9.284, 52.975, -57.06, -34.56, 1.35}, {27.683, -9.356, 52.949, -51.37, -35.99, 7.98}, {27.685, -9.428, 52.923, -45.61, -36.32, 13.70},
    {27.687, -9.500, 52.897, -39.87, -35.87, 18.88}, {27.689, -9.571, 52.853, -35.16, -35.20, 23.07}, {27.691, -9.643, 52.809, -30.50, -34.17, 27.11}, {27.692, -9.715, 52.766, -25.91, -32.82, 31.07},
    {27.694, -9.787, 52.722, -21.42, -31.18, 35.01}, {27.696, -9.859, 52.678, -17.04, -29.26, 38.98}, {27.698, -9.931, 52.634, -12.80, -27.07, 43.02}, {27.700, -10.002, 52.591, -8.71, -24.62, 47.16},
    {27.702, -10.074, 52.547, -4.82, -21.90, 51.44}, {27.704, -10.146, 52.494, -1.32, -19.23, 55.63}, {27.705, -10.218, 52.441, 1.96, -16.30, 59.99}, {27.707, -10.290, 52.387, 5.01, -13.13, 64.52},
    {27.709, -10.361, 52.334, 7.80, -9.70, 69.24}, {27.711, -10.433, 52.281, 10.29, -6.03, 74.16}, {27.713, -10.505, 52.228, 12.45, -2.12, 79.27}, {27.715, -10.577, 52.175, 14.26, 2.01, 84.57},
    {27.717, -10.649, 52.122, 15.68, 6.32, 90.02}, {28.264, -9.689, 51.383, 13.75, 4.32, 94.52}, {28.812, -8.730, 50.645, 11.98, 2.18, 99.06}, {29.360, -7.771, 49.907, 10.38, -0.07, 103.63},
    {29.908, -6.812, 49.169, 8.96, -2.44, 108.24}, {30.456, -5.853, 48.431, 7.73, -4.91, 112.89}, {31.004, -4.894, 47.692, 6.71, -7.46, 117.58}, {31.552, -3.935, 46.954, 5.90, -10.08, 122.30},
    {32.100, -2.975, 46.216, 5.31, -12.76, 127.05},
} }

local VOL_ATT = { debut = 141, fin = 153, n_images = 189, pas = 8, ech = {
    {18.612, 0.410, 45.989, 29.58, 90.58, 145.35}, {18.644, 0.429, 46.053, 23.71, 94.36, 147.36}, {18.676, 0.449, 46.144, 17.75, 97.79, 148.93}, {18.708, 0.469, 46.250, 11.72, 100.97, 150.15},
    {18.740, 0.489, 46.367, 5.64, 103.97, 151.06}, {18.772, 0.509, 46.492, -0.46, 106.87, 151.70}, {18.804, 0.528, 46.625, -6.59, 109.73, 152.09}, {18.836, 0.548, 46.763, -12.71, 112.60, 152.22},
    {18.868, 0.568, 46.907, -18.83, 115.56, 152.08}, {18.900, 0.588, 47.056, -27.61, 120.37, 151.17}, {18.932, 0.608, 47.210, -36.26, 125.83, 149.33}, {18.964, 0.627, 47.367, -44.69, 132.44, 146.16},
    {18.996, 0.647, 47.527, -52.72, 140.99, 140.93}, {19.028, 0.667, 47.691, -60.01, 152.88, 132.29}, {19.060, 0.687, 47.857, -65.85, 170.26, 118.13}, {19.092, 0.707, 48.026, -69.02, -165.45, 97.07},
    {19.124, 0.726, 48.196, -68.33, -138.47, 73.37}, {19.156, 0.746, 48.369, -63.95, -116.07, 54.45}, {19.188, 0.766, 48.542, -57.37, -100.68, 42.68}, {19.220, 0.786, 48.717, -49.67, -90.00, 35.82},
    {19.252, 0.806, 48.892, -41.42, -82.04, 31.96}, {19.284, 0.825, 49.068, -32.91, -75.61, 29.97}, {19.316, 0.845, 49.243, -24.28, -70.04, 29.28}, {19.348, 0.865, 49.419, -15.64, -64.89, 29.57},
    {19.380, 0.885, 49.594, -7.06, -59.87, 30.71}, {19.412, 0.905, 49.769, 0.55, -55.22, 32.45}, {19.444, 0.925, 49.942, 7.98, -50.31, 34.89}, {19.476, 0.944, 50.114, 15.17, -44.98, 38.10},
    {19.508, 0.964, 50.284, 22.01, -39.01, 42.20}, {19.540, 0.984, 50.452, 28.37, -32.21, 47.37}, {19.572, 1.004, 50.617, 34.09, -24.32, 53.81}, {19.604, 1.024, 50.781, 38.93, -15.14, 61.68},
    {19.636, 1.043, 50.941, 42.62, -4.59, 71.05}, {19.668, 1.063, 51.098, 44.74, 6.29, 80.93}, {19.700, 1.083, 51.251, 45.44, 17.77, 91.49}, {19.732, 1.103, 51.400, 44.67, 29.20, 102.07},
    {19.764, 1.123, 51.546, 42.48, 39.96, 112.03}, {19.796, 1.142, 51.687, 39.08, 49.63, 120.95}, {19.828, 1.162, 51.823, 34.68, 58.06, 128.68}, {19.860, 1.182, 51.954, 29.50, 65.31, 135.25},
    {19.892, 1.202, 52.079, 23.73, 71.53, 140.82}, {19.924, 1.222, 52.199, 18.28, 76.23, 145.00}, {19.956, 1.241, 52.314, 12.57, 80.39, 148.66}, {19.988, 1.261, 52.422, 6.66, 84.11, 151.88},
    {20.020, 1.281, 52.523, 0.58, 87.47, 154.74}, {20.052, 1.301, 52.618, -5.62, 90.54, 157.31}, {20.084, 1.321, 52.705, -11.92, 93.39, 159.63}, {20.116, 1.340, 52.786, -18.29, 96.06, 161.73},
    {20.148, 1.360, 52.859, -24.73, 98.60, 163.65}, {20.180, 1.380, 52.924, -31.01, 100.96, 165.36}, {20.212, 1.400, 52.981, -37.32, 103.28, 166.92}, {20.244, 1.420, 53.030, -43.65, 105.61, 168.32},
    {20.276, 1.439, 53.071, -50.00, 108.00, 169.53}, {20.308, 1.459, 53.103, -56.35, 110.56, 170.49}, {20.340, 1.479, 53.126, -62.69, 113.44, 171.06}, {20.372, 1.499, 53.140, -69.02, 116.99, 170.91},
    {20.404, 1.519, 53.146, -75.29, 122.11, 169.18}, {20.436, 1.538, 53.142, -82.08, 134.51, 160.54}, {20.468, 1.558, 53.128, -86.97, -161.07, 99.91}, {20.500, 1.578, 53.105, -82.60, -88.18, 30.85},
    {20.532, 1.598, 53.072, -75.92, -74.62, 21.20}, {20.564, 1.618, 53.030, -69.07, -68.61, 19.20}, {20.596, 1.637, 52.978, -62.23, -64.57, 19.32}, {20.628, 1.657, 52.916, -55.42, -61.28, 20.35},
    {20.660, 1.677, 52.844, -48.68, -58.31, 21.90}, {20.692, 1.697, 52.762, -42.25, -55.55, 23.74}, {20.724, 1.717, 52.670, -35.92, -52.81, 25.87}, {20.756, 1.736, 52.568, -29.70, -50.02, 28.27},
    {20.788, 1.756, 52.457, -23.60, -47.13, 30.93}, {20.820, 1.776, 52.335, -17.65, -44.09, 33.86}, {20.852, 1.796, 52.204, -11.87, -40.86, 37.09}, {20.884, 1.816, 52.063, -6.31, -37.39, 40.64},
    {20.916, 1.836, 51.913, -0.98, -33.64, 44.54}, {20.948, 1.855, 51.753, 3.15, -30.25, 48.10}, {20.980, 1.875, 51.583, 7.04, -26.62, 51.95}, {21.012, 1.895, 51.405, 10.67, -22.73, 56.11},
    {21.044, 1.915, 51.218, 14.00, -18.55, 60.61}, {21.076, 1.935, 51.022, 16.99, -14.09, 65.44}, {21.108, 1.954, 50.817, 19.60, -9.34, 70.61}, {21.140, 1.974, 50.604, 21.79, -4.31, 76.11},
    {21.172, 1.994, 50.383, 23.51, 0.96, 81.89}, {21.204, 2.014, 50.154, 24.64, 6.06, 87.51}, {21.236, 2.034, 49.918, 25.33, 11.25, 93.29}, {21.268, 2.053, 49.675, 25.55, 16.49, 99.15},
    {21.300, 2.073, 49.425, 25.30, 21.70, 105.03}, {21.332, 2.093, 49.168, 24.61, 26.80, 110.87}, {21.364, 2.113, 48.906, 23.47, 31.75, 116.60}, {21.396, 2.133, 48.637, 21.92, 36.48, 122.17},
    {21.428, 2.152, 48.364, 20.00, 40.96, 127.55}, {21.460, 2.172, 48.086, 19.15, 42.03, 129.16}, {21.492, 2.192, 47.803, 18.29, 43.07, 130.75}, {21.524, 2.212, 47.517, 17.41, 44.07, 132.33},
    {21.556, 2.232, 47.227, 16.51, 45.04, 133.90}, {21.588, 2.251, 46.934, 15.60, 45.97, 135.45}, {21.620, 2.271, 46.638, 14.67, 46.87, 136.98}, {21.652, 2.291, 46.341, 13.73, 47.74, 138.50},
    {21.684, 2.311, 46.042, 12.78, 48.57, 140.02},
} }

local function ImageIdle(ply, corps)
    local st = ply.ArkAA_Anim
    local att = st and st.posture == "attente" and E.POSTURE_ATTENTE_SEQ and st.seq == E.POSTURE_ATTENTE_SEQ
    if not att and (not st or st.posture ~= "neutre" or not E.POSTURE_NEUTRE_SEQ or st.seq ~= E.POSTURE_NEUTRE_SEQ) then return end
    if not (ARK_AA and ARK_AA.CycleAnim) then return end
    if corps then
        local p = ply.ArkAA_Proxy
        if not (p and p.corps == corps) then return end
    end
    return (ARK_AA.CycleAnim(st, CurTime())) * (att and VOL_ATT.n_images or VOL.n_images), att
end
E.KunaiImageIdle = ImageIdle

local function CoupMiroir(ply, corps)
    local st = ply.ArkAA_Anim
    if not st or st.posture or type(st.seq) ~= "string" then return false end
    if not (string.find(st.seq, "_m1_", 1, true) and string.sub(st.seq, -1) == "d") then return false end
    if corps then
        local p = ply.ArkAA_Proxy
        if not (p and p.corps == corps) then return false end
    end
    return true
end

local DUREE_INV_LAME = 0.15
local function LameCourante(ply, cible)
    local t = CurTime()
    local s = ply.ArkMinLame
    if not s then
        s = { a0 = cible or ANGLE_NUL, cible = cible or ANGLE_NUL, t0 = t }
        ply.ArkMinLame = s
    end
    local x = math.Clamp((t - s.t0) / DUREE_INV_LAME, 0, 1)
    local cour = LerpAngle(x * x * (3 - 2 * x), s.a0, s.cible)
    if cible and cible ~= s.cible then
        s.a0, s.cible, s.t0 = cour, cible, t
    end
    return cour
end

local DUREE_INV = 0.15
local function PoidsInverse(ply, cible)
    local t = CurTime()
    local s = ply.ArkMinPriseInv
    local function W(x)
        if x.w0 == x.cible then return x.w0 end
        return math.Clamp(x.w0 + (x.cible > x.w0 and 1 or -1) * (t - x.t0) / DUREE_INV, 0, 1)
    end
    if not s then
        s = { w0 = cible, cible = cible, t0 = t }
        ply.ArkMinPriseInv = s
    elseif s.cible ~= cible then
        s.w0, s.t0, s.cible = W(s), t, cible
    end
    if s.w0 == s.cible then return s.cible end
    local w = W(s)
    if (s.cible == 1 and w >= 1) or (s.cible == 0 and w <= 0) then s.w0 = s.cible end
    return w
end

local function PoseVol(tau, corps, V)
    V = V or VOL
    if not tau or tau <= V.debut or tau >= V.fin then return end
    local e = V.ech[math.floor((tau - V.debut) * V.pas + 0.5) + 1]
    if not e then return end
    return LocalToWorld(Vector(e[1], e[2], e[3]), Angle(e[4], e[5], e[6]), corps:GetPos(), Angle(0, corps:GetAngles().y, 0))
end

local poingCvar = CreateClientConVar("ark_minato_poing_ferme", "1", false, false)
local DOIGTS = { "R_Finger0", "R_Finger01", "R_Finger02", "R_Finger1", "R_Finger11", "R_Finger12", "R_Finger2", "R_Finger21",
                 "R_Finger22", "R_Finger3", "R_Finger31", "R_Finger32", "R_Finger4", "R_Finger41", "R_Finger42" }

E.POING_FERME = {
    R_Finger0 = Angle(13.69, -33.24, 76.43),
    R_Finger01 = Angle(8.32, 25.37, 2.47),
    R_Finger02 = Angle(-0.55, 20.79, 0.00),
    R_Finger1 = Angle(-3.88, -19.58, -2.91),
    R_Finger11 = Angle(2.29, -104.66, -1.97),
    R_Finger12 = Angle(1.63, -58.96, -0.57),
    R_Finger2 = Angle(-0.27, -42.72, -3.74),
    R_Finger21 = Angle(3.36, -101.58, -3.19),
    R_Finger22 = Angle(2.42, -57.33, -0.89),
    R_Finger3 = Angle(8.87, -60.86, 6.76),
    R_Finger31 = Angle(-4.69, -93.88, 3.04),
    R_Finger32 = Angle(-2.90, -57.11, 1.01),
    R_Finger4 = Angle(11.01, -65.10, 30.32),
    R_Finger41 = Angle(-17.52, -106.69, 15.28),
    R_Finger42 = Angle(-5.42, -30.77, 0.85)
}
E.POING_COUPS = {
    R_Finger0 = Angle(5.05, -38.71, 73.84),
    R_Finger01 = Angle(8.32, 25.37, 2.47),
    R_Finger02 = Angle(-0.55, 20.79, 0.00),
    R_Finger1 = Angle(-7.92, -61.15, -2.51),
    R_Finger11 = Angle(2.29, -104.66, -1.97),
    R_Finger12 = Angle(0.96, -41.47, -0.18),
    R_Finger2 = Angle(-0.60, -57.72, -3.78),
    R_Finger21 = Angle(3.36, -101.58, -3.19),
    R_Finger22 = Angle(1.90, -47.34, -0.52),
    R_Finger3 = Angle(8.87, -60.86, 6.76),
    R_Finger31 = Angle(-4.69, -93.88, 3.04),
    R_Finger32 = Angle(-2.75, -54.61, 0.88),
    R_Finger4 = Angle(4.49, -52.70, 30.30),
    R_Finger41 = Angle(-17.52, -106.69, 15.28),
    R_Finger42 = Angle(-8.78, -42.91, 2.36)
}

local ORIG_DOIGTS = {
    [138] = { R_Finger0 = Angle(2.77, -47.88, 36.54), R_Finger01 = Angle(-15.13, 28.27, 0.32), R_Finger02 = Angle(-16.51, 75.51, -17.80), R_Finger1 = Angle(-2.26, -84.89, -24.06), R_Finger11 = Angle(16.97, -93.74, -17.71), R_Finger12 = Angle(11.53, -70.97, -10.78), R_Finger2 = Angle(-0.06, -89.83, -8.46), R_Finger21 = Angle(4.62, -97.01, -4.44), R_Finger22 = Angle(2.33, -61.81, -1.95), R_Finger3 = Angle(4.22, -86.21, 5.98), R_Finger31 = Angle(-6.06, -95.11, 7.41), R_Finger32 = Angle(-4.29, -74.35, 4.40), R_Finger4 = Angle(6.25, -75.89, 26.86), R_Finger41 = Angle(-21.57, -94.85, 24.52), R_Finger42 = Angle(-13.06, -51.93, 8.28) },
    [139] = { R_Finger0 = Angle(2.06, -48.09, 36.24), R_Finger01 = Angle(-15.24, 28.50, 0.25), R_Finger02 = Angle(-16.63, 76.65, -18.29), R_Finger1 = Angle(-2.47, -86.23, -23.76), R_Finger11 = Angle(16.94, -95.12, -18.11), R_Finger12 = Angle(11.61, -71.75, -10.99), R_Finger2 = Angle(-0.15, -91.14, -8.46), R_Finger21 = Angle(4.60, -98.36, -4.55), R_Finger22 = Angle(2.35, -62.44, -1.98), R_Finger3 = Angle(4.26, -87.41, 5.66), R_Finger31 = Angle(-6.05, -96.34, 7.54), R_Finger32 = Angle(-4.30, -74.89, 4.47), R_Finger4 = Angle(6.45, -76.90, 26.38), R_Finger41 = Angle(-21.52, -96.14, 25.00), R_Finger42 = Angle(-13.16, -52.35, 8.42) },
    [140] = { R_Finger0 = Angle(3.29, -47.71, 36.77), R_Finger01 = Angle(-15.05, 28.10, 0.36), R_Finger02 = Angle(-16.42, 74.67, -17.45), R_Finger1 = Angle(-2.10, -83.90, -24.28), R_Finger11 = Angle(16.99, -92.75, -17.42), R_Finger12 = Angle(11.48, -70.41, -10.63), R_Finger2 = Angle(-0.00, -88.87, -8.47), R_Finger21 = Angle(4.62, -96.02, -4.36), R_Finger22 = Angle(2.31, -61.36, -1.92), R_Finger3 = Angle(4.18, -85.32, 6.21), R_Finger31 = Angle(-6.07, -94.21, 7.32), R_Finger32 = Angle(-4.27, -73.96, 4.36), R_Finger4 = Angle(6.10, -75.15, 27.23), R_Finger41 = Angle(-21.59, -93.91, 24.18), R_Finger42 = Angle(-12.99, -51.63, 8.19) },
    [141] = { R_Finger0 = Angle(8.39, -45.96, 39.08), R_Finger01 = Angle(-14.24, 26.39, 0.79), R_Finger02 = Angle(-15.26, 66.47, -14.04), R_Finger1 = Angle(-0.39, -74.21, -26.25), R_Finger11 = Angle(16.88, -82.83, -14.52), R_Finger12 = Angle(10.88, -64.81, -9.14), R_Finger2 = Angle(0.64, -79.37, -8.41), R_Finger21 = Angle(4.64, -86.22, -3.56), R_Finger22 = Angle(2.16, -56.83, -1.66), R_Finger3 = Angle(3.64, -76.56, 8.45), R_Finger31 = Angle(-6.06, -85.28, 6.37), R_Finger32 = Angle(-4.13, -70.07, 3.92), R_Finger4 = Angle(4.30, -67.91, 30.68), R_Finger41 = Angle(-21.55, -84.57, 20.74), R_Finger42 = Angle(-12.24, -48.65, 7.27) },
    [142] = { R_Finger0 = Angle(28.80, -35.43, 51.63), R_Finger01 = Angle(-10.71, 19.35, 2.31), R_Finger02 = Angle(-5.92, 33.56, -2.75), R_Finger1 = Angle(9.47, -33.78, -30.64), R_Finger11 = Angle(11.55, -41.90, -4.04), R_Finger12 = Angle(6.91, -41.60, -3.76), R_Finger2 = Angle(2.91, -39.32, -7.12), R_Finger21 = Angle(3.29, -44.96, -0.58), R_Finger22 = Angle(1.29, -37.76, -0.71), R_Finger3 = Angle(-2.02, -40.10, 16.17), R_Finger31 = Angle(-4.51, -47.72, 2.78), R_Finger32 = Angle(-3.21, -53.72, 2.19), R_Finger4 = Angle(-7.29, -38.83, 41.95), R_Finger41 = Angle(-15.99, -46.25, 7.96), R_Finger42 = Angle(-8.62, -36.29, 3.90) },
    [143] = { R_Finger0 = Angle(44.42, -18.13, 70.44), R_Finger01 = Angle(-7.34, 13.04, 3.31), R_Finger02 = Angle(6.65, 5.36, 1.68), R_Finger1 = Angle(19.05, 4.26, -27.95), R_Finger11 = Angle(1.91, -6.25, 0.29), R_Finger12 = Angle(1.70, -20.84, -0.60), R_Finger2 = Angle(3.81, -2.51, -4.89), R_Finger21 = Angle(0.59, -7.29, 0.74), R_Finger22 = Angle(0.26, -20.28, -0.14), R_Finger3 = Angle(-10.33, -7.10, 19.06), R_Finger31 = Angle(-1.42, -13.49, 0.95), R_Finger32 = Angle(-1.98, -38.77, 0.90), R_Finger4 = Angle(-21.51, -13.02, 46.39), R_Finger41 = Angle(-5.39, -13.76, 1.75), R_Finger42 = Angle(-4.75, -25.26, 1.58) },
    [144] = { R_Finger0 = Angle(46.67, -13.75, 75.08), R_Finger01 = Angle(-6.72, 11.90, 3.45), R_Finger02 = Angle(9.10, 0.23, 1.80), R_Finger1 = Angle(20.51, 11.49, -26.74), R_Finger11 = Angle(-0.05, 0.16, 0.39), R_Finger12 = Angle(0.64, -17.08, -0.24), R_Finger2 = Angle(3.82, 4.22, -4.45), R_Finger21 = Angle(0.03, -0.41, 0.78), R_Finger22 = Angle(0.05, -17.09, -0.07), R_Finger3 = Angle(-11.96, -1.02, 19.05), R_Finger31 = Angle(-0.77, -7.24, 0.83), R_Finger32 = Angle(-1.72, -36.04, 0.70), R_Finger4 = Angle(-24.25, -8.17, 46.47), R_Finger41 = Angle(-3.17, -8.03, 1.32), R_Finger42 = Angle(-4.00, -23.26, 1.24) },
    [145] = { R_Finger0 = Angle(48.13, -10.35, 78.66), R_Finger01 = Angle(-6.27, 11.09, 3.54), R_Finger02 = Angle(10.86, -3.45, 1.75), R_Finger1 = Angle(21.45, 16.71, -25.76), R_Finger11 = Angle(-1.45, 4.74, 0.33), R_Finger12 = Angle(-0.13, -14.40, -0.02), R_Finger2 = Angle(3.78, 9.04, -4.13), R_Finger21 = Angle(-0.36, 4.50, 0.76), R_Finger22 = Angle(-0.10, -14.81, -0.03), R_Finger3 = Angle(-13.12, 3.35, 18.93), R_Finger31 = Angle(-0.29, -2.79, 0.79), R_Finger32 = Angle(-1.52, -34.09, 0.56), R_Finger4 = Angle(-26.20, -4.62, 46.37), R_Finger41 = Angle(-1.56, -3.94, 1.15), R_Finger42 = Angle(-3.45, -21.85, 1.02) },
    [146] = { R_Finger0 = Angle(48.93, -8.20, 80.91), R_Finger01 = Angle(-5.99, 10.60, 3.59), R_Finger02 = Angle(11.91, -5.67, 1.67), R_Finger1 = Angle(21.98, 19.87, -25.12), R_Finger11 = Angle(-2.28, 7.49, 0.24), R_Finger12 = Angle(-0.59, -12.80, 0.09), R_Finger2 = Angle(3.76, 11.93, -3.93), R_Finger21 = Angle(-0.60, 7.46, 0.74), R_Finger22 = Angle(-0.19, -13.45, -0.01), R_Finger3 = Angle(-13.81, 5.98, 18.81), R_Finger31 = Angle(-0.01, -0.11, 0.79), R_Finger32 = Angle(-1.41, -32.92, 0.48), R_Finger4 = Angle(-27.37, -2.47, 46.25), R_Finger41 = Angle(-0.59, -1.50, 1.11), R_Finger42 = Angle(-3.12, -20.99, 0.89) },
    [147] = { R_Finger0 = Angle(49.18, -7.47, 81.68), R_Finger01 = Angle(-5.91, 10.44, 3.61), R_Finger02 = Angle(12.26, -6.41, 1.63), R_Finger1 = Angle(22.15, 20.93, -24.90), R_Finger11 = Angle(-2.56, 8.41, 0.21), R_Finger12 = Angle(-0.75, -12.27, 0.13), R_Finger2 = Angle(3.74, 12.89, -3.87), R_Finger21 = Angle(-0.68, 8.44, 0.73), R_Finger22 = Angle(-0.22, -12.99, -0.00), R_Finger3 = Angle(-14.04, 6.86, 18.77), R_Finger31 = Angle(0.09, 0.77, 0.79), R_Finger32 = Angle(-1.37, -32.53, 0.46), R_Finger4 = Angle(-27.76, -1.74, 46.19), R_Finger41 = Angle(-0.27, -0.68, 1.10), R_Finger42 = Angle(-3.01, -20.71, 0.84) },
    [148] = { R_Finger0 = Angle(48.93, -8.20, 80.91), R_Finger01 = Angle(-5.99, 10.60, 3.59), R_Finger02 = Angle(11.91, -5.67, 1.67), R_Finger1 = Angle(21.98, 19.87, -25.12), R_Finger11 = Angle(-2.28, 7.49, 0.24), R_Finger12 = Angle(-0.59, -12.80, 0.09), R_Finger2 = Angle(3.76, 11.93, -3.93), R_Finger21 = Angle(-0.60, 7.46, 0.74), R_Finger22 = Angle(-0.19, -13.45, -0.01), R_Finger3 = Angle(-13.81, 5.98, 18.81), R_Finger31 = Angle(-0.01, -0.11, 0.79), R_Finger32 = Angle(-1.41, -32.92, 0.48), R_Finger4 = Angle(-27.37, -2.47, 46.25), R_Finger41 = Angle(-0.59, -1.50, 1.11), R_Finger42 = Angle(-3.12, -20.99, 0.89) },
    [149] = { R_Finger0 = Angle(48.13, -10.35, 78.66), R_Finger01 = Angle(-6.27, 11.09, 3.54), R_Finger02 = Angle(10.86, -3.45, 1.75), R_Finger1 = Angle(21.45, 16.71, -25.76), R_Finger11 = Angle(-1.45, 4.74, 0.33), R_Finger12 = Angle(-0.13, -14.40, -0.02), R_Finger2 = Angle(3.78, 9.04, -4.13), R_Finger21 = Angle(-0.36, 4.50, 0.76), R_Finger22 = Angle(-0.10, -14.81, -0.03), R_Finger3 = Angle(-13.12, 3.35, 18.93), R_Finger31 = Angle(-0.29, -2.79, 0.79), R_Finger32 = Angle(-1.52, -34.09, 0.56), R_Finger4 = Angle(-26.20, -4.62, 46.37), R_Finger41 = Angle(-1.56, -3.94, 1.15), R_Finger42 = Angle(-3.45, -21.85, 1.02) },
    [150] = { R_Finger0 = Angle(46.67, -13.75, 75.08), R_Finger01 = Angle(-6.72, 11.90, 3.45), R_Finger02 = Angle(9.10, 0.23, 1.80), R_Finger1 = Angle(20.51, 11.49, -26.74), R_Finger11 = Angle(-0.05, 0.16, 0.39), R_Finger12 = Angle(0.64, -17.08, -0.24), R_Finger2 = Angle(3.82, 4.22, -4.45), R_Finger21 = Angle(0.03, -0.41, 0.78), R_Finger22 = Angle(0.05, -17.09, -0.07), R_Finger3 = Angle(-11.96, -1.02, 19.05), R_Finger31 = Angle(-0.77, -7.24, 0.83), R_Finger32 = Angle(-1.72, -36.04, 0.70), R_Finger4 = Angle(-24.25, -8.17, 46.47), R_Finger41 = Angle(-3.17, -8.03, 1.32), R_Finger42 = Angle(-4.00, -23.26, 1.24) },
    [151] = { R_Finger0 = Angle(44.42, -18.13, 70.44), R_Finger01 = Angle(-7.34, 13.04, 3.31), R_Finger02 = Angle(6.65, 5.36, 1.68), R_Finger1 = Angle(19.05, 4.26, -27.95), R_Finger11 = Angle(1.91, -6.25, 0.29), R_Finger12 = Angle(1.70, -20.84, -0.60), R_Finger2 = Angle(3.81, -2.51, -4.89), R_Finger21 = Angle(0.59, -7.29, 0.74), R_Finger22 = Angle(0.26, -20.28, -0.14), R_Finger3 = Angle(-10.33, -7.10, 19.06), R_Finger31 = Angle(-1.42, -13.49, 0.95), R_Finger32 = Angle(-1.98, -38.77, 0.90), R_Finger4 = Angle(-21.51, -13.02, 46.39), R_Finger41 = Angle(-5.39, -13.76, 1.75), R_Finger42 = Angle(-4.75, -25.26, 1.58) },
    [152] = { R_Finger0 = Angle(29.64, -34.81, 52.33), R_Finger01 = Angle(-10.55, 19.05, 2.37), R_Finger02 = Angle(-5.37, 32.18, -2.40), R_Finger1 = Angle(9.95, -32.00, -30.67), R_Finger11 = Angle(11.16, -40.15, -3.70), R_Finger12 = Angle(6.69, -40.59, -3.57), R_Finger2 = Angle(2.99, -37.56, -7.03), R_Finger21 = Angle(3.19, -43.16, -0.48), R_Finger22 = Angle(1.24, -36.92, -0.68), R_Finger3 = Angle(-2.37, -38.52, 16.41), R_Finger31 = Angle(-4.39, -46.08, 2.65), R_Finger32 = Angle(-3.16, -53.00, 2.12), R_Finger4 = Angle(-7.93, -37.59, 42.30), R_Finger41 = Angle(-15.57, -44.63, 7.52), R_Finger42 = Angle(-8.44, -35.76, 3.77) },
    [153] = { R_Finger0 = Angle(8.39, -45.96, 39.08), R_Finger01 = Angle(-14.24, 26.39, 0.79), R_Finger02 = Angle(-15.26, 66.47, -14.04), R_Finger1 = Angle(-0.39, -74.21, -26.25), R_Finger11 = Angle(16.88, -82.83, -14.52), R_Finger12 = Angle(10.88, -64.81, -9.14), R_Finger2 = Angle(0.64, -79.37, -8.41), R_Finger21 = Angle(4.64, -86.22, -3.56), R_Finger22 = Angle(2.16, -56.83, -1.66), R_Finger3 = Angle(3.64, -76.56, 8.45), R_Finger31 = Angle(-6.06, -85.28, 6.37), R_Finger32 = Angle(-4.13, -70.07, 3.92), R_Finger4 = Angle(4.30, -67.91, 30.68), R_Finger41 = Angle(-21.55, -84.57, 20.74), R_Finger42 = Angle(-12.24, -48.65, 7.27) },
    [154] = { R_Finger0 = Angle(3.28, -47.71, 36.77), R_Finger01 = Angle(-15.05, 28.10, 0.36), R_Finger02 = Angle(-16.42, 74.68, -17.45), R_Finger1 = Angle(-2.11, -83.91, -24.27), R_Finger11 = Angle(16.99, -92.76, -17.42), R_Finger12 = Angle(11.48, -70.41, -10.63), R_Finger2 = Angle(-0.00, -88.88, -8.47), R_Finger21 = Angle(4.62, -96.03, -4.36), R_Finger22 = Angle(2.31, -61.36, -1.92), R_Finger3 = Angle(4.18, -85.33, 6.20), R_Finger31 = Angle(-6.07, -94.22, 7.32), R_Finger32 = Angle(-4.27, -73.96, 4.36), R_Finger4 = Angle(6.10, -75.16, 27.23), R_Finger41 = Angle(-21.59, -93.92, 24.18), R_Finger42 = Angle(-12.99, -51.63, 8.19) },
    [155] = { R_Finger0 = Angle(3.72, -47.57, 36.95), R_Finger01 = Angle(-14.98, 27.95, 0.40), R_Finger02 = Angle(-16.34, 73.98, -17.15), R_Finger1 = Angle(-1.98, -83.08, -24.46), R_Finger11 = Angle(17.00, -91.91, -17.18), R_Finger12 = Angle(11.44, -69.94, -10.50), R_Finger2 = Angle(0.06, -88.07, -8.47), R_Finger21 = Angle(4.63, -95.19, -4.29), R_Finger22 = Angle(2.30, -60.97, -1.90), R_Finger3 = Angle(4.15, -84.59, 6.40), R_Finger31 = Angle(-6.07, -93.46, 7.24), R_Finger32 = Angle(-4.26, -73.63, 4.32), R_Finger4 = Angle(5.96, -74.54, 27.52), R_Finger41 = Angle(-21.61, -93.13, 23.89), R_Finger42 = Angle(-12.93, -51.38, 8.11) },
    [156] = { R_Finger0 = Angle(4.05, -47.47, 37.10), R_Finger01 = Angle(-14.93, 27.84, 0.43), R_Finger02 = Angle(-16.28, 73.46, -16.93), R_Finger1 = Angle(-1.88, -82.47, -24.59), R_Finger11 = Angle(17.00, -91.28, -16.99), R_Finger12 = Angle(11.40, -69.58, -10.40), R_Finger2 = Angle(0.09, -87.47, -8.46), R_Finger21 = Angle(4.63, -94.57, -4.24), R_Finger22 = Angle(2.29, -60.69, -1.88), R_Finger3 = Angle(4.12, -84.02, 6.54), R_Finger31 = Angle(-6.08, -92.89, 7.18), R_Finger32 = Angle(-4.26, -73.38, 4.29), R_Finger4 = Angle(5.86, -74.07, 27.75), R_Finger41 = Angle(-21.62, -92.53, 23.67), R_Finger42 = Angle(-12.88, -51.19, 8.05) },
}
local function PoidsBord(tau)
    local a = math.Clamp((tau - 139) / 2, 0, 1)
    local b = math.Clamp((155 - tau) / 2, 0, 1)
    return a * b
end
local function AngleOrigine(nom, tau)
    local f = math.Clamp(math.floor(tau), 138, 155)
    local u = math.Clamp(tau - f, 0, 1)
    return LerpAngle(u, ORIG_DOIGTS[f][nom], ORIG_DOIGTS[f + 1][nom])
end
local idsDoigts = {}
local function OsDoigts(corps)
    local mdl = corps:GetModel()
    local t = idsDoigts[mdl]
    if t == nil then
        t = {}
        for _, n in ipairs(DOIGTS) do
            local i = corps:LookupBone("ValveBiped.Bip01_" .. n)
            local par = i and corps:GetBoneParent(i)
            if not i or not par or par < 0 then t = false break end
            t[#t + 1] = { i = i, par = par, nom = n, dig = tonumber(string.sub(n, 9, 9)) or 0 }
        end
        idsDoigts[mdl] = t
    end
    return t
end
local locaux, angLoc, mLoc = {}, {}, Matrix()
local function FermerPoing(corps)
    local ply = corps.ArkMinPoingJoueur
    local pose = E.POING_FERME
    local dg = E._PoingDiag
    if not pose or corps:GetNoDraw() or not IsValid(ply) or ply:GetNoDraw() then if dg then dg[1] = (dg[1] or 0) + 1 end return end
    if not poingCvar:GetBool() or not E.KunaiTenu(ply) then if dg then dg[2] = (dg[2] or 0) + 1 end return end
    local ids = OsDoigts(corps)
    if not ids then if dg then dg[3] = (dg[3] or 0) + 1 end return end

    local tau, att = ImageIdle(ply, corps)

    local wpoing = 1

    local poseC = E.POING_COUPS or pose
    local cibleC = (att or CoupMiroir(ply, corps)) and 1 or 0
    local sm = ply.ArkMinPoingMix or cibleC
    local dtm = math.min(FrameTime(), 0.05) / 0.15
    sm = sm + math.Clamp(cibleC - sm, -dtm, dtm)
    ply.ArkMinPoingMix = sm
    local mixCoups = sm
    local mes = E._PoingMesure
    local t0 = mes and SysTime()

    for k, d in ipairs(ids) do
        local mp, mc = corps:GetBoneMatrix(d.par), corps:GetBoneMatrix(d.i)
        if not (mp and mc) then return end
        mp:InvertTR()
        mp:Mul(mc)
        locaux[k] = mp:GetTranslation()
        if wpoing < 1 then angLoc[k] = mp:GetAngles() end
    end

    for k, d in ipairs(ids) do
        local a = pose[d.nom]
        if a and mixCoups > 0 and poseC[d.nom] then a = LerpAngle(mixCoups, a, poseC[d.nom]) end
        if a and tau then
            local wo = PoidsBord(tau)
            if wo > 0 then a = LerpAngle(wo, a, AngleOrigine(d.nom, tau)) end
        end
        if a and wpoing < 1 and angLoc[k] then a = LerpAngle(wpoing, angLoc[k], a) end
        local mp = a and corps:GetBoneMatrix(d.par)
        if mp then
            mLoc:Identity()
            mLoc:SetTranslation(locaux[k])
            mLoc:SetAngles(a)
            mp:Mul(mLoc)
            pcall(corps.SetBoneMatrix, corps, d.i, mp)
        end
    end
    if mes then mes.n = mes.n + 1 mes.s = mes.s + SysTime() - t0 end
end
E.KunaiFermerPoing = FermerPoing

local function PreparerPoing(corps, ply)

    if not IsValid(corps) then return end
    corps.ArkMinPoingJoueur = ply
    if not corps.ArkMinPoingCB then corps.ArkMinPoingCB = corps:AddCallback("BuildBonePositions", FermerPoing) end
end

concommand.Add("ark_minato_poing_capturer", function(ply)
    if not IsValid(ply) then return end
    local corps = (function()
        local p = ply.ArkAA_Proxy
        if p and p.map and IsValid(p.corps) and not p.corps:GetNoDraw() then return p.corps end
        local c = E.CorpsVisible and E.CorpsVisible(ply)
        if IsValid(c) then return c end
        return ply
    end)()
    corps:SetupBones()
    local ids = OsDoigts(corps)
    if not ids then print("[ark_minato] poing : pas de doigts ValveBiped") return end
    local pose, l = {}, {}
    for _, d in ipairs(ids) do
        local mp, mc = corps:GetBoneMatrix(d.par), corps:GetBoneMatrix(d.i)
        if mp and mc then
            mp:InvertTR()
            mp:Mul(mc)
            local a = mp:GetAngles()
            pose[d.nom] = a
            l[#l + 1] = string.format("    %s = Angle(%.2f, %.2f, %.2f),", d.nom, a.p, a.y, a.r)
        end
    end
    E.POING_FERME = pose
    file.Write("ark_minato_poing.txt", "-- " .. corps:GetModel() .. "\n" .. table.concat(l, "\n"))
    print("[ark_minato] poing capture : " .. #l .. " os")
end)

function E.KunaiMainPose(ply)
    if not E.KunaiTenu(ply) or ply:GetNoDraw() or ply:IsDormant() then return end
    if E.GesteAutreTechnique(ply) then return end
    if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
    local corps = Corps(ply)
    if not corps then return end
    PreparerPoing(corps, ply)
    local pos, ang = PrisePoing(corps)
    if pos then

        local tau, att = ImageIdle(ply, corps)
        local coup = not tau and CoupMiroir(ply, corps)
        local w = PoidsInverse(ply, (tau or coup) and 1 or 0)
        local lame = LameCourante(ply, tau and (att and ANGLE_NUL or LAME_GARDE) or (coup and LAME_COUPS) or nil)
        if w > 0 then
            local ws = w * w * (3 - 2 * w)
            ang:RotateAroundAxis(ang:Forward(), 180 * ws)
            local _, a = LocalToWorld(Vector(0, 0, 0), LerpAngle(ws, ANGLE_NUL, lame), pos, ang)
            ang = a
        end
        local VV = att and VOL_ATT or VOL
        local vp, va = PoseVol(tau, corps, VV)
        if vp then
            ply.ArkMinVol = { p = vp, a = va, u = (tau - VV.debut) / (VV.fin - VV.debut) }
            return vp, va, corps
        end
        local v = ply.ArkMinVol
        if v then

            v.tFin = v.tFin or CurTime()
            local s = (CurTime() - v.tFin) / 0.12
            if v.u >= 0.9 or s >= 1 then
                ply.ArkMinVol = nil
            else
                return LerpVector(s, v.p, pos), LerpAngle(s, v.a, ang), corps
            end
        end
        return pos, ang, corps
    end

    local id = corps:LookupAttachment("anim_attachment_RH")
    local a = id and id > 0 and corps:GetAttachment(id)
    if not a then return end
    local p, an = Repere()
    local wp, wa = LocalToWorld(p, an, a.Pos, a.Ang)
    return wp, wa, corps
end

local actifsKM, prochainScan = {}, 0
E._KunaiActifs = actifsKM
function E.MinatoActifs()
    local t = RealTime()
    if t >= prochainScan then
        prochainScan = t + 0.2
        for k in pairs(actifsKM) do actifsKM[k] = nil end
        for _, ply in player.Iterator() do               -- 19/12/2026 : meme ordre que GetAll, sans copie
            if E.KunaiTenu(ply) then actifsKM[ply] = true end
        end
    end
    for ply in pairs(E._ProxyEtats or {}) do if IsValid(ply) and ply:IsPlayer() then actifsKM[ply] = true end end
    for ply in pairs(E._Tenus or {}) do if IsValid(ply) and ply:IsPlayer() then actifsKM[ply] = true end end
    return actifsKM
end

hook.Add("PostDrawOpaqueRenderables", "ArkMin_KunaiMain", function(_, ciel, ciel3d)
    if ciel3d or (ciel and render.GetRenderTarget()) then return end
    for ply in pairs(E.MinatoActifs()) do
        local pos, ang = E.KunaiMainPose(ply)
        if pos and ang then
            local m = Modele(ply)
            if m then
                m:SetPos(pos)
                m:SetAngles(ang)
                m:SetupBones()
                m:DrawModel()
            end
        end
    end
end)

hook.Add("PostPlayerDraw", "ArkMin_KunaiMain", function(ply)
    if KMR.on then KMR.img[ply] = FrameNumber() else ply.ArkMinImageNatif = FrameNumber() end
end)

hook.Add("EntityRemoved", "ArkMin_KunaiMain", function(ent)
    local m = tenus[ent]
    if IsValid(m) then m:Remove() end
    tenus[ent] = nil
    actifsKM[ent] = nil
end)

