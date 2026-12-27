-- oink.industries
-- lua source: addons/rp_highland_marnalrp/lua/autorun/client/cl_highland_mini.lua
-- Vue de loin de la carte Highland (18/12/2026) : miniature au 1/16 de la carte (sol, murs, toits, props, arbres) dessinée dans la
-- skybox 3D, seulement au-delà de la distance de chargement. Les modèles sont rangés par tuile de 4 096 unités.
if game.GetMap() == "rp_highland_marnalrp" or not string.StartWith(game.GetMap(), "rp_highland_marnalrp") then return end      -- jamais sur la V1
-- fichier changé en cours de partie : la version précédente est remplacée chez les joueurs déjà connectés
if (MARNAL_HIGHLAND_MINI_V or 1) < 5 then MARNAL_HIGHLAND_MINI = nil end
MARNAL_HIGHLAND_MINI_V = 5
if MARNAL_HIGHLAND_MINI then return end
local FICHIER = "models/marnal_highland/mini/sol_00.mdl"
local function presente() return game.GetMap() == "rp_highland_marnalrp_mini" or file.Exists(FICHIER, "BSP") or (file.Exists(FICHIER, "GAME") and not file.Exists(FICHIER, "THIRDPARTY") and not file.Exists(FICHIER, "MOD")) end
-- bords du ciel : la V3 et les suivantes ont relai3/, la V2 a relais/. Le nom de la carte décide : une autre carte montée en même temps ne trompe plus le choix. Cartes d'essai : selon les fichiers.
local VERSION = tonumber(string.match(game.GetMap(), "^rp_highland_marnalrp_v(%d+)$"))
local RELAI3 = VERSION and VERSION >= 3 or not VERSION and file.Exists("models/marnal_highland/relai3/bord_0.mdl", "GAME")
local function miniature(quand)
if MARNAL_HIGHLAND_MINI then return end
MARNAL_HIGHLAND_MINI = quand
local CAM, E = Vector(0, 0, -7904), 16
local PORTEE = 13700   -- rayon de visibilité compilé dans la carte par VVIS (mesuré par mini_portee.py) : au-delà, le vrai décor n'est
                       -- jamais dessiné, quel que soit le farz de la carte ou le zfar demandé par un addon. En deçà, le vrai décor recouvre la copie
-- soleil de la carte tel que le moteur le connaît (lumière du monde) : sert aux props, les autres couches portent déjà leur lumière
local SOLEIL = { { type = MATERIAL_LIGHT_DIRECTIONAL, color = Vector(2.386, 1.629, 0.936), dir = Vector(-0.646, 0.718, -0.259) } }
local M = {}
for i, t in ipairs({
    { "mur_00_0", -7652, -7584, 1155, 7204, 7592, 1411, "u" },
    { "mur_00_1", -7115, -7484, 1244, 7379, 7748, 1349, "u" },
    { "mur_01_0", -7232, 7736, 818, 7496, 7776, 1166, "u" },
    { "mur_01_1", -7128, 1932, 1186, 7392, 2518, 1276, "u" },
    { "mur_10", 7048, -7534, 978, 7888, 7702, 1370, "u" },
    { "mur_11_0", 7029, 7386, 662, 7843, 8274, 1050, "u" },
    { "mur_11_1", 6188, 7128, 1372, 6452, 7392, 1236, "u" },
    { "sol_00", -11445, -11613, 539, 3261, 3515, 507, "u" },
    { "sol_01", -11504, -4108, 605, 3384, 4116, 713, "u" },
    { "sol_02", -11561, 4288, 500, 3377, 4296, 672, "u" },
    { "sol_03", -11330, 11625, 697, 3622, 3722, 671, "u" },
    { "sol_10", -4096, -11579, 812, 4104, 3395, 808, "u" },
    { "sol_11_0", -4122, -4096, 1364, 4130, 4104, 1308, "u" },
    { "sol_11_1", -3892, -3593, 898, 3900, 3601, 640, "u" },
    { "sol_12", -4096, 4096, 1334, 4104, 4104, 1369, "u" },
    { "sol_13", -4247, 11773, 526, 4255, 3589, 852, "u" },
    { "sol_20", 4134, -11577, 791, 4142, 3393, 939, "u" },
    { "sol_21_0", 4114, -4096, 1526, 4122, 4104, 1113, "u" },
    { "sol_21_1", 4113, -4096, 1082, 4121, 4104, 658, "u" },
    { "sol_22", 4096, 4096, 1287, 4104, 4104, 1304, "u" },
    { "sol_23", 4096, 11786, 423, 4104, 3602, 895, "u" },
    { "sol_30", 11415, -11710, 628, 3231, 3526, 801, "u" },
    { "sol_31", 11403, -4200, 703, 3246, 4208, 1014, "u" },
    { "sol_32", 11576, 4096, 825, 3392, 4104, 1006, "u" },
    { "sol_33", 11647, 11638, 439, 3465, 3479, 654, "u" },
    { "vg00_0", 10938, -11865, 17, 3054, 2730, 169, "u" },
    { "vg08_0", -2780, -530, 605, 807, 3999, 238, "u" },
    { "pro_11", -10209, -9627, 76, 174, 271, 48, "o", { 0.104, 0.125, 0.149, 0.168, 0.192, 0.228, 0.138, 0.162, 0.195, 0.161, 0.195, 0.239, 0.276, 0.347, 0.474, 0.060, 0.064, 0.037 } },
    { "pro_16", -9840, 10056, 320, 1484, 1472, 177, "o", { 0.095, 0.113, 0.141, 0.119, 0.133, 0.152, 0.112, 0.126, 0.147, 0.095, 0.111, 0.135, 0.170, 0.212, 0.288, 0.039, 0.038, 0.023 } },
    { "pro_57", 7134, 13228, 108, 312, 286, 61, "o", { 0.183, 0.218, 0.265, 0.147, 0.164, 0.194, 0.157, 0.172, 0.193, 0.179, 0.216, 0.270, 0.305, 0.383, 0.526, 0.080, 0.077, 0.041 } },
    { "prs_11", -10423, -9736, 140, 192, 445, 92, "s", { 0.223, 0.264, 0.322, 0.234, 0.262, 0.312, 0.238, 0.269, 0.328, 0.227, 0.269, 0.328, 0.394, 0.496, 0.684, 0.102, 0.095, 0.051 } },
    { "prs_16", -10680, 9269, 202, 12, 39, 58, "s", { 0.185, 0.230, 0.297, 0.238, 0.262, 0.287, 0.244, 0.277, 0.315, 0.150, 0.182, 0.223, 0.371, 0.465, 0.637, 0.086, 0.094, 0.056 } },
    { "prs_26", -7858, 9344, 346, 58, 76, 60, "s", { 0.072, 0.088, 0.118, 0.129, 0.159, 0.215, 0.112, 0.140, 0.189, 0.132, 0.165, 0.225, 0.332, 0.414, 0.570, 0.001, 0.001, 0.000 } },
    { "prs_57", 7134, 13312, 129, 401, 135, 102, "s", { 0.165, 0.191, 0.217, 0.156, 0.175, 0.195, 0.142, 0.142, 0.132, 0.126, 0.151, 0.176, 0.294, 0.362, 0.487, 0.084, 0.089, 0.048 } },
    { "vg01_0", -11112, 10736, 256, 1548, 3207, 284, "s", { 0.223, 0.252, 0.290, 0.254, 0.263, 0.279, 0.241, 0.242, 0.254, 0.239, 0.275, 0.321, 0.388, 0.482, 0.655, 0.154, 0.133, 0.057 } },
    { "vg02_0", -11112, 10736, 251, 1505, 3181, 248, "s", { 0.223, 0.252, 0.290, 0.254, 0.263, 0.279, 0.241, 0.242, 0.254, 0.239, 0.275, 0.321, 0.388, 0.482, 0.655, 0.154, 0.133, 0.057 } },
    { "vg03_0", 905, 922, 415, 12835, 6763, 398, "o", { 0.187, 0.231, 0.298, 0.254, 0.288, 0.344, 0.226, 0.267, 0.330, 0.210, 0.254, 0.317, 0.383, 0.481, 0.661, 0.046, 0.050, 0.029 } },
    { "vg04_0", -879, 1199, 378, 11011, 6030, 361, "s", { 0.210, 0.252, 0.320, 0.263, 0.286, 0.342, 0.250, 0.280, 0.339, 0.223, 0.261, 0.331, 0.397, 0.499, 0.682, 0.068, 0.056, 0.030 } },
    { "vg05_0", 6064, -10296, 594, 668, 444, 79, "s", { 0.231, 0.253, 0.312, 0.227, 0.238, 0.288, 0.235, 0.242, 0.289, 0.232, 0.254, 0.315, 0.389, 0.487, 0.667, 0.117, 0.067, 0.028 } },
    { "vg06_0", 200, 100, 526, 14384, 14999, 1027, "o", { 0.175, 0.209, 0.262, 0.227, 0.247, 0.290, 0.221, 0.246, 0.292, 0.184, 0.217, 0.272, 0.355, 0.442, 0.599, 0.081, 0.082, 0.068 } },
    { "vg07_0", -1192, 1274, 569, 13204, 13720, 978, "s", { 0.228, 0.257, 0.308, 0.271, 0.275, 0.302, 0.274, 0.277, 0.303, 0.233, 0.262, 0.317, 0.388, 0.477, 0.643, 0.139, 0.111, 0.069 } },
    { "vg09_0", -4835, 2775, 292, 6746, 5935, 224, "o", { 0.235, 0.286, 0.382, 0.355, 0.366, 0.423, 0.295, 0.331, 0.414, 0.265, 0.311, 0.405, 0.388, 0.484, 0.659, 0.173, 0.185, 0.220 } },
    { "vg10_0", -5885, 838, 452, 5385, 4722, 319, "s", { 0.265, 0.305, 0.390, 0.325, 0.336, 0.385, 0.359, 0.372, 0.433, 0.243, 0.277, 0.341, 0.398, 0.492, 0.666, 0.187, 0.170, 0.160 } },
}) do
    local e = Vector(t[5], t[6], t[7])
    M[i] = { nom = t[1], c = Vector(t[2], t[3], t[4]), e = e, r = e:Length(), genre = t[8], amb = t[9] }
end
-- Ancien décor lointain de la skybox (lisière d'arbres des collines, raccords de roche du bord) : il déborde par endroits sur la carte.
-- La vraie carte le recouvre toujours ; pour que la miniature fasse pareil, le script le dessine lui-même, avant elle.
local V = {}
for i, t in ipairs({
    { "models/marnal_highland/panorama/est1.mdl", 1011.7353, -696.7985, -7861.5713, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/panorama/est2.mdl", 1020.9100, 671.4092, -7847.8726, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/panorama/ouest1.mdl", -1027.1766, -763.2688, -7883.0864, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/panorama/ouest2.mdl", -1007.3503, 783.7244, -7876.1748, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/panorama/nord1.mdl", -703.0978, 1033.9537, -7875.7827, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/panorama/nord2.mdl", 679.3301, 1040.0968, -7853.7666, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/panorama/sud1.mdl", -707.1655, -1021.9552, -7888.4229, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/panorama/sud2.mdl", 698.5204, -1016.3016, -7878.5508, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/raccords/terrain_0_2_1.mdl", -768.0000, 256.0000, -7904.0000, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/raccords/terrain_2_3_1.mdl", 256.0000, 768.0000, -7904.0000, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/relais/bord_0.mdl", 505.0536, 543.8021, -7864.1777, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/relais/bord_1.mdl", -496.8729, 542.5185, -7855.5430, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/relais/bord_2.mdl", -505.4423, -514.2078, -7872.4072, 0.0000, 270.0000, 0.0000 },
    { "models/marnal_highland/relais/bord_3.mdl", 502.5510, -520.8852, -7848.8911, 0.0000, 270.0000, 0.0000 },
}) do V[i] = { nom = RELAI3 and string.Replace(t[1], "/relais/", "/relai3/") or t[1], pos = Vector(t[2], t[3], t[4]), ang = Angle(t[5], t[6], t[7]) } end
local function pret()
    for _, d in ipairs(M) do
        if not IsValid(d.ent) then
            local m = ClientsideModel("models/marnal_highland/mini/" .. d.nom .. ".mdl", RENDERGROUP_OPAQUE)
            if IsValid(m) then m:SetNoDraw(true); m:SetPos(CAM); m:SetAngles(Angle(0, 0, 0)); d.ent = m end
        end
    end
    for _, d in ipairs(V) do
        if not IsValid(d.ent) then
            local m = ClientsideModel(d.nom, RENDERGROUP_OPAQUE)
            if IsValid(m) then
                m:SetNoDraw(true); m:SetPos(d.pos); m:SetAngles(d.ang); d.ent = m; d.c = nil
                local a, b = m:GetModelBounds()      -- boîte du modèle, tournée comme lui ; sans boîte connue, il est toujours dessiné
                if a and b and a:DistToSqr(b) > 1 then
                    local mn, mx = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
                    for k = 0, 7 do
                        local p = LocalToWorld(Vector(k % 2 < 1 and a.x or b.x, k % 4 < 2 and a.y or b.y, k < 4 and a.z or b.z), angle_zero, d.pos, d.ang)
                        for i = 1, 3 do mn[i] = math.min(mn[i], p[i]); mx[i] = math.max(mx[i], p[i]) end
                    end
                    d.c, d.e = (mn + mx) * .5, (mx - mn) * .5 + Vector(4, 4, 4)
                end
            end
        end
    end
end
hook.Add("InitPostEntity", "Marnal.Highland.Mini", pret)
timer.Create("Marnal.Highland.Mini", 5, 0, pret)
local PRES = 1536      -- unités du monde : même distance que le script du 7 décembre
local oeil, avant, droite, haut, tl, th, coupe, vue
-- 26/12 : ce qui est entièrement hors de l'écran n'est plus dessiné. Un modèle est écarté seulement quand toute sa boîte est du mauvais côté d'un des quatre bords
-- de l'image (ou plus près que la coupure) : l'image ne change pas. Avant, les 14 modèles du fond étaient dessinés même derrière le joueur.
local BORDS, abs = {}, math.abs
local function bord(i, k, d, s) local n = avant * k + d * s; BORDS[i], BORDS[i + 1], BORDS[i + 2], BORDS[i + 3], BORDS[i + 4], BORDS[i + 5] = n.x, n.y, n.z, abs(n.x), abs(n.y), abs(n.z) end
local function bords()
    local a, b = tl * 1.02, th * 1.02      -- 2 % de marge
    bord(1, a, droite, 1); bord(7, a, droite, -1); bord(13, b, haut, 1); bord(19, b, haut, -1); bord(25, 1, avant, 0)
end
local function visible(c, e, ox, oy, oz, pres)
    local x, y, z, u, v, w = c.x - ox, c.y - oy, c.z - oz, e.x, e.y, e.z; local B = BORDS
    if B[25] * x + B[26] * y + B[27] * z + B[28] * u + B[29] * v + B[30] * w <= pres then return false end
    for i = 1, 19, 6 do if B[i] * x + B[i + 1] * y + B[i + 2] * z + B[i + 3] * u + B[i + 4] * v + B[i + 5] * w < 0 then return false end end
    return true
end
-- 25/12 : les vrais arbres et objets s'effacent selon leur taille à l'écran, et leur copie fixe prend la suite. Le premier vrai objet entièrement copié s'efface à
-- 2 728 unités en 1080p à 75 degrés (outils/disparition.py) ; les copies commencent juste avant, et suivent la définition et le zoom comme le moteur.
local RELAIS = 2700 / 938
local presque
-- 24/12 : les copies fixes de la skybox (postes de contrôle, rochers, arbres) contiennent aussi l'endroit où se tient le joueur. Dans la cabine d'un poste,
-- l'oeil du ciel se trouvait dans la petite cabine, qui cachait le ciel derrière les vitres. 25/12 : dehors aussi, des copies d'arbres dépassaient des vrais, à quelques
-- mètres du joueur. On coupe donc ces copies jusqu'à l'endroit où
-- les vrais objets commencent à s'effacer (RELAIS, plus haut) : plus près, la vraie carte est toujours là. Le plan est posé après la miniature et retiré à la fin des objets opaques du ciel.
local pres, presClip = false, nil
local function sansPres() if pres then pres = false; render.PopCustomClipPlane(); render.EnableClipping(presClip) end end
local function avecPres()
    sansPres()
    if not coupe then return end
    presClip = render.EnableClipping(true); pres = true
    render.PushCustomClipPlane(avant, avant:Dot(CAM + oeil / E) + presque / E)
end
hook.Add("PostDrawOpaqueRenderables", "Marnal.Highland.Mini.Pres", function(profondeur, ciel, ciel3d) if ciel or ciel3d then sansPres() end end)
hook.Add("PreDrawTranslucentRenderables", "Marnal.Highland.Mini.Pres", function(profondeur, ciel, ciel3d) if not profondeur and (ciel or ciel3d) then avecPres() end end)
hook.Add("PostDrawTranslucentRenderables", "Marnal.Highland.Mini.Pres", function(profondeur, ciel, ciel3d) if ciel or ciel3d then sansPres() end end)
hook.Add("PostDrawSkyBox", "Marnal.Highland.Mini.Pres", sansPres)
hook.Add("PreDrawSkyBox", "Marnal.Highland.Mini", function()
    sansPres()
    coupe, vue = nil, nil
    local v = render.GetViewSetup(true)
    if not v or not v.origin or v.origin.z < -5000 then v = render.GetViewSetup() end
    -- 25/12 : quand la seule vue connue est celle du ciel, on retrouve l'oeil du joueur ; avant, tout le décor proche était alors dessiné sans être coupé
    if v and v.origin and v.origin.z < -5000 then
        local c = MARNAL_HIGHLAND_COUPE and MARNAL_HIGHLAND_COUPE.Portee
        v.origin = (v.origin - CAM) * E; v.zfar = c and c(v.fov) or PORTEE
    end
    if not v or not v.origin or not v.angles or v.ortho then return end
    oeil, avant, droite, haut = v.origin, v.angles:Forward(), v.angles:Right(), v.angles:Up()
    tl = math.tan(math.rad(math.Clamp(v.fov or 90, 10, 165)) * .5)
    local r = v.aspectratio
    if not r or r <= 0 then r = ScrW() / math.max(1, ScrH()) end
    th = tl / r
    vue = v; bords()
    local z = math.min(v.zfar or PORTEE, PORTEE)
    -- le monde réel s'arrête à zfar en distance radiale : aux coins de l'écran, c'est plus près en profondeur
    coupe = math.max(16, z / math.sqrt(1 + tl * tl + th * th) - 1280)
    local h = v.height or v.h
    if not h or h <= 0 then h = ScrH() end
    presque = math.min(coupe, math.max(256, RELAIS * h * .5 / th))
end)
-- Ordre du dessin dans la skybox : collines du fond (monde), puis ce crochet (ancien décor, remise à zéro de la profondeur, miniature),
-- puis les props statiques de la carte, c'est-à-dire les copies exactes des arbres, qui se trient avec la miniature.
hook.Add("PreDrawOpaqueRenderables", "Marnal.Highland.Mini", function(profondeur, ciel, ciel3d)
    if profondeur or not (ciel3d or ciel) then return end
    -- Dans les quatre coins de la carte, on marche tout près de ces collines : en deçà de PRES, on ne les dessine pas (falaises étirées, arbres géants).
    local clip
    if coupe then clip = render.EnableClipping(true); render.PushCustomClipPlane(avant, avant:Dot(CAM + oeil / E) + math.min(PRES, coupe) / E) end
    local cx, cy, cz, pc
    if coupe then cx, cy, cz, pc = CAM.x + oeil.x / E, CAM.y + oeil.y / E, CAM.z + oeil.z / E, math.min(PRES, coupe) / E end
    -- 26/12 : le fond, le sol et les murs portent déjà leur lumière (matières sans éclairage). On évite au moteur de la calculer pour rien, l'image est la même.
    render.SuppressEngineLighting(true)
    for _, d in ipairs(V) do
        if IsValid(d.ent) and (not coupe or not d.c or visible(d.c, d.e, cx, cy, cz, pc)) then d.ent:DrawModel() end
    end
    if not coupe then render.SuppressEngineLighting(false); return end
    render.PopCustomClipPlane()
    render.EnableClipping(clip)
    render.ClearDepth(false)
    local avantClip = render.EnableClipping(true)
    render.PushCustomClipPlane(avant, avant:Dot(CAM + oeil / E) + coupe / E)
    local soleil = nil
    local ox, oy, oz = oeil.x, oeil.y, oeil.z
    for _, d in ipairs(M) do
        local ent = d.ent
        if IsValid(ent) then
            if visible(d.c, d.e, ox, oy, oz, coupe) then
                local a = d.amb
                if a then
                    for k = 0, 5 do render.SetModelLighting(k, a[k * 3 + 1], a[k * 3 + 2], a[k * 3 + 3]) end
                    if soleil ~= d.genre then soleil = d.genre; if soleil == "s" then render.SetLocalModelLights(SOLEIL) else render.SetLocalModelLights() end end
                end
                ent:DrawModel()
            end
        end
    end
    if soleil then render.SetLocalModelLights() end
    render.SuppressEngineLighting(false)
    render.PopCustomClipPlane()
    render.EnableClipping(avantClip)
    if MARNAL_HIGHLAND_COUPE then MARNAL_HIGHLAND_COUPE.Dessine(vue) end      -- joueurs et véhicules au-delà de la coupure (cl_highland_coupe.lua)
    avecPres()
end)
-- L'ancien relais (cl_highland_relais.lua, carte du 7 décembre) coupait tous les modèles de la skybox près du joueur : la bordure et la forêt
-- lointaine sont maintenant des modèles de la carte, il ne doit plus agir. On retire ses crochets, ainsi que ceux de l'essai précédent.
local function sansAncien()
    hook.Remove("PreDrawSkyBox", "Marnal.Highland.Relais"); hook.Remove("RenderScene", "Marnal.Highland.Vue")
    for _, h in ipairs({ "PreDrawOpaqueRenderables", "PostDrawOpaqueRenderables", "PreDrawTranslucentRenderables", "PostDrawTranslucentRenderables" }) do hook.Remove(h, "Marnal.Highland.Distant") end
    hook.Remove("PostDrawSkyBox", "Marnal.Highland.Fin"); hook.Remove("PostRender", "Marnal.Highland.Fin")
    hook.Remove("InitPostEntity", "Marnal.Highland.Bord")
    hook.Remove("PreDrawSkyBox", "Marnal.Highland.Copie"); hook.Remove("PostDrawOpaqueRenderables", "Marnal.Highland.Copie"); hook.Remove("InitPostEntity", "Marnal.Highland.Copie")
    hook.Remove("PostDrawOpaqueRenderables", "Marnal.Highland.Mini")   -- version précédente de ce script (dessin après les props)
    timer.Remove("Marnal.Highland.Copie"); timer.Remove("Marnal.Highland.Copie.Relais")
end
sansAncien(); hook.Add("InitPostEntity", "Marnal.Highland.Mini.Relais", sansAncien); timer.Create("Marnal.Highland.Mini.Relais", 2, 0, sansAncien)
if quand ~= "scripts" or IsValid(LocalPlayer()) then pret() end
end
-- Le contenu de la carte n'est pas toujours lisible dès le chargement des scripts : second essai une fois la carte en place.
if presente() then
    miniature("scripts")
else
    hook.Add("InitPostEntity", "Marnal.Highland.Mini.Attente", function()
        timer.Simple(0, function() if presente() then miniature("carte") end end)
    end)
    -- 24/12 : un autre addon qui rend une valeur sur InitPostEntity empêche le crochet ci-dessus de passer ; on vérifie aussi chaque seconde.
    timer.Create("Marnal.Highland.Mini.Attente", 1, 120, function() if MARNAL_HIGHLAND_MINI or presente() then timer.Remove("Marnal.Highland.Mini.Attente"); miniature("minuterie") end end)
end

