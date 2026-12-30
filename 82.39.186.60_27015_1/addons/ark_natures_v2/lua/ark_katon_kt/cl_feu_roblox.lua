-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_katon_kt/cl_feu_roblox.lua
-- cl_feu_roblox.lua (27/11/2026, Toshi : « tente un rendu katon avec roblox fait les 2 et fait la comparaison ») : rendu « roblox » du Katon D.
-- Les effets Roblox Studio de Toshi (ref_toshi/roblox : « Version1 » = boule de feu + etincelles + beams, « Ray » = rayon Start / End) sont
-- rejoues par un petit moteur de particules qui suit LEURS parametres (Rate, Lifetime, Speed, SpreadAngle, EmissionDirection, Acceleration,
-- Drag, Orientation, Rotation / RotSpeed, Size / Transparency / Squash avec enveloppes, Color, Brightness, LightEmission, ZOffset, Flipbook,
-- LockedToPart, VelocityInheritance ; Beams : Width0/1, CurveSize0/1, Segments, FaceCamera, TextureLength / Speed, Color, Transparency).
-- Donnees ecrites par outils/gen_rbx.py (bloc DONNEES), textures peintes + luminosite cuite par le meme outil (materials/.../rbx/).
-- Unites : 1 stud = K unites Source (14,7 a l'echelle reelle ; K plus grand = feu plus gros). Brightness cuite dans la texture
-- (clamp(gris x Color0 x Brightness)), couleur de vie = Color(t) / Color0 ; LightEmission L : passe alpha (a.(1 - L)) + passe additive (a.L).
-- Choix du rendu : convar client ark_katon_d_rendu (rubans | storm | roblox, d.lua) ; au banc, le fichier data/ark_katon_d_rendu_banc.txt
-- (pose par outils/banc_auto_kt_voies_rbx.sh dans SA racine de banc seulement, frais de moins de 40 min) impose « roblox » sans toucher la convar.
-- Gameplay du D inchange (partie serveur de d.lua).
local S = ARK_KATON_KT
if not S then return end
local RB = S.RBX or {}
S.RBX = RB
local sin, cos, sqrt, floor, max, min, exp, pi, abs = math.sin, math.cos, math.sqrt, math.floor, math.max, math.min, math.exp, math.pi, math.abs
local LN2 = math.log(2)
RB.K = RB.K or 18                                     -- unites Source par stud
local MATS = {}
local function Mat(n)
    local m = MATS[n]
    if not m then m = Material("slayn/arkaia/arkaia_katon/rbx/" .. n) MATS[n] = m end
    return m
end
-- ===== DONNEES (gen_rbx.py, 24 emetteurs, 11 beams) =====
local EM = {
    { nom = "Sparks1", grp = "balle", at = { 0, 0, 0 }, rate = 200, life = { 0.525, 0.525 }, speed = { 25, 25 }, spread = { 0.5, 0.5 }, dir = 4, acc = { 0, 0, 0 }, drag = 0, orient = 2, rot = { 90, 90 }, rotspd = { 0, 0 }, size = { { 0, 0, 0 }, { 0.0399, 2.125, 0 }, { 0.15, 3.5, 0 }, { 0.4, 2, 0 }, { 0.5, 1.5, 0 }, { 0.7, 0.75, 0 }, { 0.85, 0.3, 0 }, { 1, 0, 0 } }, trans = { { 0, 0, 0 }, { 0.2698, 0.0864, 0 }, { 0.4747, 0.1667, 0 }, { 0.6436, 0.3148, 0 }, { 0.7973, 0.5123, 0 }, { 0.9286, 0.7901, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.3333, 0 }, { 0.475, 1, 0.316, 0 }, { 1, 1, 0, 0 } }, squash = { { 0, 0, 0 }, { 1, -0.75, 0 } }, le = 0, br = 35, z = 0, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.3333, 0 }, tex = "rbx_etincelle_1" },
    { nom = "Fire1", grp = "balle", at = { 0, 0, 0 }, rate = 15, life = { 0.5, 0.6 }, speed = { 2.5, 5 }, spread = { 360, -360 }, dir = 2, acc = { 0, -110, 0 }, drag = 3.5, orient = 0, rot = { -360, 360 }, rotspd = { 0, 0 }, size = { { 0, 1.0625, 0 }, { 0.122, 1.8125, 0 }, { 0.2104, 2.25, 0 }, { 0.718, 1.875, 0 }, { 1, 0, 0 } }, trans = { { 0, 1, 0 }, { 0.0107, 0.4688, 0 }, { 0.0305, 0.2188, 0 }, { 0.0716, 0, 0 }, { 0.4878, 0, 0 }, { 0.6067, 0.0375, 0 }, { 0.7439, 0.1562, 0 }, { 0.8796, 0.3687, 0 }, { 0.9573, 0.6625, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.702, 0 }, { 0.0588, 1, 0.6661, 0 }, { 0.1834, 1, 0.502, 0 }, { 0.6142, 1, 0.336, 0 }, { 1, 1, 0.1176, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0.1, br = 5, z = 1, flip = { 2, 0, 25, 25 }, locked = true, vinh = 0, c0 = { 1, 0.702, 0 }, tex = "rbx_flamme_1" },
    { nom = "Shockwave1", grp = "balle", at = { 0, 0, 0 }, rate = 5, life = { 0.35, 0.45 }, speed = { -7.5, -7.5 }, spread = { 0, 0 }, dir = 1, acc = { 0, 0, 0 }, drag = 0, orient = 3, rot = { -360, 360 }, rotspd = { 0, 0 }, size = { { 0, 1, 0 }, { 1, 5, 0 } }, trans = { { 0, 0, 0 }, { 0.5, 0, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.2824, 0 }, { 1, 1, 0.2824, 0 } }, squash = { { 0, -0.075, 0 }, { 0.5, 0.075, 0 }, { 1, 0, 0 } }, le = 1, br = 8, z = 0.5, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.2824, 0 }, tex = "rbx_anneau_1" },
    { nom = "Sparks2", grp = "balle", at = { 0, 1, 0 }, rate = 100, life = { 0.6, 0.6 }, speed = { -3, -3 }, spread = { 260, 260 }, dir = 1, acc = { 0, -30, 0 }, drag = 0, orient = 2, rot = { 90, 90 }, rotspd = { 0, 0 }, size = { { 0, 0, 0 }, { 0.5123, 0.75, 0 }, { 1, 0, 0 } }, trans = { { 0, 1, 0 }, { 0.075, 0.4, 0 }, { 0.175, 0, 0 }, { 0.55, 0, 0 }, { 0.75, 0.25, 0 }, { 0.992, 1, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.3333, 0 }, { 1, 1, 0.3333, 0 } }, squash = { { 0, -0.5, 0 }, { 1, 0, 0 } }, le = 0, br = 12.5, z = 0.5, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.3333, 0 }, tex = "rbx_etincelle_2" },
    { nom = "Sparks1", grp = "balle", at = { 0, 1, 0 }, rate = 75, life = { 0.5, 0.5 }, speed = { 12.6, 12.6 }, spread = { 25, 25 }, dir = 4, acc = { 0, 0, 0 }, drag = 0, orient = 2, rot = { 90, 90 }, rotspd = { 0, 0 }, size = { { 0, 0, 0 }, { 0.2, 1.8, 0 }, { 0.394, 1.25, 0 }, { 0.7, 0.5, 0 }, { 1, 0, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, col = { { 0, 1, 0.3686, 0 }, { 0.6142, 1, 0.3477, 0 }, { 1, 1, 0, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0.1, br = 5, z = 1, flip = { 0, 0, 1, 1 }, locked = true, vinh = 1, c0 = { 1, 0.3686, 0 }, tex = "rbx_etincelle_3" },
    { nom = "Wind", grp = "balle", at = { 0, 1, 0 }, rate = 3, life = { 0.65, 0.65 }, speed = { 0.1, 1 }, spread = { 360, -360 }, dir = 0, acc = { 0, -3, 0 }, drag = 0, orient = 3, rot = { 0, 180 }, rotspd = { 450, 450 }, size = { { 0, 2, 0 }, { 1, 3, 0 } }, trans = { { 0, 1, 0 }, { 0.1, 0, 0 }, { 0.6159, 0, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.549, 0 }, { 0.4014, 1, 0.3377, 0 }, { 1, 1, 0.1647, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 5, z = 0.7177, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.549, 0 }, tex = "rbx_volute_1" },
    { nom = "Sparks3", grp = "balle", at = { 0, 1, 0 }, rate = 30, life = { 0.75, 0.75 }, speed = { -2, -1.5 }, spread = { 260, 260 }, dir = 1, acc = { 0, -50, 0 }, drag = 0, orient = 2, rot = { 90, 90 }, rotspd = { 0, 0 }, size = { { 0, 0, 0 }, { 0.5123, 0.75, 0 }, { 1, 0, 0 } }, trans = { { 0, 1, 0 }, { 0.075, 0.4, 0 }, { 0.175, 0, 0 }, { 0.55, 0, 0 }, { 0.75, 0.25, 0 }, { 0.8838, 0.5123, 0 }, { 0.992, 1, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.3333, 0 }, { 1, 1, 0.3333, 0 } }, squash = { { 0, -0.5, 0 }, { 1, 0, 0 } }, le = 0, br = 25, z = 0.5, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.3333, 0 }, tex = "rbx_etincelle_4" },
    { nom = "ShockwaveInner", grp = "depart", at = { 0, 0, 0 }, rate = 15, life = { 0.5, 0.5 }, speed = { 0.0424, 0.0424 }, spread = { 360, 360 }, dir = 1, acc = { 0, 0, 0 }, drag = 0, orient = 0, rot = { 0, 0 }, rotspd = { 0, 0 }, size = { { 0, 0, 0 }, { 0.0077, 1.0199, 0 }, { 0.023, 1.7999, 0 }, { 0.1273, 2.3999, 0 }, { 0.4255, 2.6998, 0 }, { 1, 3.5398, 0 } }, trans = { { 0, 0, 0 }, { 0.0046, 0, 0 }, { 0.0198, 0, 0 }, { 0.0534, 0, 0 }, { 0.0976, 0, 0 }, { 0.15, 0, 0 }, { 0.4996, 0, 0 }, { 0.6, 0.25, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.3176, 0 }, { 1, 1, 0.3176, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0.2, br = 0.25, z = 0, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.3176, 0 }, tex = "rbx_anneau_2" },
    { nom = "Fire1", grp = "depart", at = { 0, 0, 0 }, rate = 8, life = { 0.5, 0.75 }, speed = { 27, 33.75 }, spread = { 20000, 0 }, dir = 0, acc = { 0, 0, 67.5 }, drag = 10, orient = 0, rot = { -360, 360 }, rotspd = { 0, 0 }, size = { { 0, 2.7, 0 }, { 0.6459, 1.8562, 0 }, { 1, 0, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, col = { { 0, 1, 0.4157, 0 }, { 1, 1, 0.4157, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 5, z = 0.135, flip = { 2, 1, 25, 25 }, locked = true, vinh = 0, c0 = { 1, 0.4157, 0 }, tex = "rbx_flamme_2" },
    { nom = "Texture", grp = "depart", at = { 0, 0, 0 }, rate = 4, life = { 0.5, 0.5 }, speed = { 0.0007, 0.0007 }, spread = { -360, 360 }, dir = 1, acc = { 0, 0, 0 }, drag = 0, orient = 0, rot = { -360, 360 }, rotspd = { 0, 0 }, size = { { 0, 3, 0 }, { 1, 3, 0 } }, trans = { { 0, 1, 0 }, { 0.5, 0, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.5843, 0 }, { 1, 1, 0.5843, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 5, z = 10.4279, flip = { 2, 1, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.5843, 0 }, tex = "rbx_eclat_1" },
    { nom = "Glow", grp = "depart", at = { 0, 0, 0 }, rate = 3, life = { 1, 1 }, speed = { 0, 0 }, spread = { 0, 0 }, dir = 1, acc = { 0, 0, 0 }, drag = 0, orient = 0, rot = { 0, 0 }, rotspd = { 0, 0 }, size = { { 0, 6.75, 0 }, { 1, 6.75, 0 } }, trans = { { 0, 1, 0 }, { 0.4983, 0.9187, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.1647, 0 }, { 1, 1, 0.1647, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 1, br = 1, z = 5.5712, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.1647, 0 }, tex = "rbx_halo_1" },
    { nom = "Fire2", grp = "depart", at = { 0, 0, 0 }, rate = 4, life = { 0.75, 0.75 }, speed = { 2.7, 3.375 }, spread = { 360, 360 }, dir = 4, acc = { 0, 0, 101.25 }, drag = 5, orient = 2, rot = { -360, 360 }, rotspd = { 0, 0 }, size = { { 0, 5.4, 0 }, { 1, 5.4, 0 } }, trans = { { 0, 1, 0 }, { 0.1799, 0, 0 }, { 0.7942, 0, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.251, 0 }, { 1, 1, 0.251, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 1, br = 10, z = 8, flip = { 2, 0, 30, 30 }, locked = true, vinh = 0, c0 = { 1, 0.251, 0 }, tex = "rbx_flamme_3" },
    { nom = "Specs", grp = "depart", at = { 0, 0, 0 }, rate = 8, life = { 0.2, 0.4 }, speed = { 81, 108 }, spread = { -360, 360 }, dir = 1, acc = { 0, 0, 675 }, drag = 25, orient = 0, rot = { 0, 0 }, rotspd = { 0, 0 }, size = { { 0, 0, 0 }, { 0.355, 3.375, 1.485 }, { 0.6799, 0.7594, 0.723 }, { 0.8125, 0.1687, 0.1687 }, { 1, 0, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, col = { { 0, 1, 0.2353, 0 }, { 1, 1, 0.2353, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 1, br = 4, z = 8.1, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.2353, 0 }, tex = "rbx_point_1" },
    { nom = "w", grp = "depart", at = { 0, 0, 0 }, rate = 5, life = { 0.35, 0.35 }, speed = { 0.0115, 0.0115 }, spread = { 0, 0 }, dir = 5, acc = { 0, 0, 0 }, drag = 0, orient = 3, rot = { -360, 360 }, rotspd = { 0, 0 }, size = { { 0, 5, 0 }, { 1, 5, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, col = { { 0, 1, 0.4, 0 }, { 1, 1, 0.4, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 1, br = 2, z = 1.35, flip = { 2, 1, 30, 30 }, locked = true, vinh = 0, c0 = { 1, 0.4, 0 }, tex = "rbx_onde_1" },
    { nom = "Specs2", grp = "depart", at = { 0, 0, 0 }, rate = 10, life = { 0.6, 0.8 }, speed = { 75, 100 }, spread = { -360, 360 }, dir = 1, acc = { 0, 0, 500 }, drag = 25, orient = 0, rot = { 0, 0 }, rotspd = { 0, 0 }, size = { { 0, 0, 0 }, { 0.3488, 1.7674, 1.7094 }, { 1, 0, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, col = { { 0, 1, 0.5059, 0.0118 }, { 1, 1, 0.5059, 0.0118 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 4, z = 5, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.5059, 0.0118 }, tex = "rbx_point_2" },
    { nom = "Specs2", grp = "fin", at = { 0, 0, 0 }, rate = 15, life = { 0.4, 0.6 }, speed = { 100, 130 }, spread = { -360, 360 }, dir = 1, acc = { 0, 0, 0 }, drag = 25, orient = 0, rot = { 0, 0 }, rotspd = { 0, 0 }, size = { { 0, 0, 0 }, { 0.3488, 1.7674, 1.7094 }, { 1, 0, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, col = { { 0, 1, 0.5059, 0.0118 }, { 1, 1, 0.5059, 0.0118 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 4, z = 5, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.5059, 0.0118 }, tex = "rbx_point_2" },
    { nom = "Y2", grp = "fin", at = { 0, 0, 0 }, rate = 10, life = { 0.4, 0.5 }, speed = { 28.125, 28.125 }, spread = { 360, -360 }, dir = 1, acc = { 0, 0, 0 }, drag = 5, orient = 0, rot = { -360, 360 }, rotspd = { -25, 25 }, size = { { 0, 5, 0 }, { 1, 5, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, col = { { 0, 1, 0.4667, 0 }, { 1, 1, 0.4667, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 5, z = 0.3376, flip = { 2, 1, 1, 1 }, locked = false, vinh = 0, c0 = { 1, 0.4667, 0 }, tex = "rbx_flamme_4" },
    { nom = "Glow", grp = "fin", at = { 0, 0, 0 }, rate = 3, life = { 1, 1 }, speed = { 0.0034, 0.0034 }, spread = { 0, 0 }, dir = 5, acc = { 0, 0, 0 }, drag = 0, orient = 0, rot = { 0, 0 }, rotspd = { 0, 0 }, size = { { 0, 6, 0 }, { 1, 6, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, col = { { 0, 1, 0.2824, 0 }, { 1, 1, 0.2824, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 1, z = 3.375, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.2824, 0 }, tex = "rbx_halo_2" },
    { nom = "Outline", grp = "fin", at = { 0, 0, 0 }, rate = 12, life = { 0.5, 0.5 }, speed = { 0, 0 }, spread = { 0, 0 }, dir = 1, acc = { 0, 0, 0 }, drag = 0, orient = 0, rot = { 0, 0 }, rotspd = { 0, 0 }, size = { { 0, 5.4178, 0 }, { 1, 5.4178, 0 } }, trans = { { 0, 1, 0 }, { 0.0323, 0, 0 }, { 0.9508, 0, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.3333, 0 }, { 1, 1, 0.3333, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0.35, br = 1.965, z = 0.3476, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.3333, 0 }, tex = "rbx_disque_1" },
    { nom = "Specs", grp = "fin", at = { 0, 0, 0 }, rate = 25, life = { 0.4, 0.5 }, speed = { 25, 30 }, spread = { -360, 360 }, dir = 1, acc = { 0, 0, 0 }, drag = 5, orient = 2, rot = { 90, 90 }, rotspd = { 0, 0 }, size = { { 0, 0, 0 }, { 0.2304, 14.5082, 1.741 }, { 0.4974, 5.5711, 0.6964 }, { 0.7511, 1.741, 0.3724 }, { 1, 0, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, col = { { 0, 1, 0.4, 0 }, { 1, 1, 0.4, 0 } }, squash = { { 0, 0, 0 }, { 1, 1.5, 0 } }, le = 0, br = 3, z = 11.1423, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.4, 0 }, tex = "rbx_etincelle_5" },
    { nom = "Texture", grp = "fin", at = { 0, 0, 0 }, rate = 4, life = { 0.5, 0.5 }, speed = { 0.0007, 0.0007 }, spread = { -360, 360 }, dir = 1, acc = { 0, 0, 0 }, drag = 0, orient = 0, rot = { -360, 360 }, rotspd = { 0, 0 }, size = { { 0, 5.214, 0 }, { 1, 5.214, 0 } }, trans = { { 0, 1, 0 }, { 0.5, 0, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.5843, 0 }, { 1, 1, 0.5843, 0 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 5, z = 10.4279, flip = { 2, 1, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.5843, 0 }, tex = "rbx_eclat_1" },
    { nom = "Fire2", grp = "dash", at = { 0, 0, 0 }, rate = 15, life = { 0.3, 0.4 }, speed = { 0, 0 }, spread = { 360, -360 }, dir = 2, acc = { 300, 0, 0 }, drag = 10, orient = 0, rot = { -360, 360 }, rotspd = { -100, 100 }, size = { { 0, 0, 0 }, { 0.0381, 0.9286, 0.9286 }, { 0.0846, 1.0679, 1.0679 }, { 0.4181, 1.8571, 1.0866 }, { 1, 2.4143, 1.0866 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, col = { { 0, 1, 0.4471, 0.1882 }, { 1, 1, 0.4471, 0.1882 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = -0.5, br = 5, z = 1, flip = { 2, 1, 30, 30 }, locked = true, vinh = 0, c0 = { 1, 0.4471, 0.1882 }, tex = "rbx_flamme_5", boite = { 31.4762, 10.375, 10.0952 } },
    { nom = "Sparks", grp = "dash", at = { 0, 0, 0 }, rate = 3, life = { 0.375, 0.45 }, speed = { 0.0275, 0.0275 }, spread = { 360, -360 }, dir = 2, acc = { 0, 0, 0 }, drag = 25, orient = 0, rot = { 0, 0 }, rotspd = { 0, 0 }, size = { { 0, 0, 0 }, { 0.165, 1.0997, 0.3437 }, { 0.3684, 4.4677, 0.7561 }, { 0.55, 0.3437, 0.3437 }, { 1, 0, 0 } }, trans = { { 0, 1, 0 }, { 0.5, 0.48, 0 }, { 1, 1, 0 } }, col = { { 0, 1, 0.451, 0 }, { 1, 1, 0.451, 0 } }, squash = { { 0, 0, 0 }, { 1, 0.25, 0 } }, le = 0, br = 12, z = 0, flip = { 0, 0, 1, 1 }, locked = false, vinh = 0, c0 = { 1, 0.451, 0 }, tex = "rbx_etincelle_6", boite = { 31.4762, 10.375, 10.0952 } },
    { nom = "Specs2", grp = "dash", at = { 0, 0, 0 }, rate = 15, life = { 0.25, 0.3 }, speed = { 0.1087, 0.1087 }, spread = { -360, 360 }, dir = 1, acc = { 742.8572, 0, 0 }, drag = 50, orient = 0, rot = { 0, 0 }, rotspd = { 0, 0 }, size = { { 0, 0, 0 }, { 0.2072, 0, 0 }, { 0.355, 4.3464, 1.1953 }, { 1, 0, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, col = { { 0, 1, 0.502, 0.149 }, { 1, 1, 0.502, 0.149 } }, squash = { { 0, 0, 0 }, { 1, 0, 0 } }, le = -1, br = 5, z = 1.2, flip = { 0, 0, 1, 1 }, locked = true, vinh = 0, c0 = { 1, 0.502, 0.149 }, tex = "rbx_point_3", boite = { 31.4762, 10.375, 10.0952 } },
}
local BM = {
    { nom = "Beam02", grp = "balle", a0 = { 0, 0.57, -0.04 }, a1 = { 0, -12.92, -0.03 }, ax0 = { 0, 0, 1 }, ax1 = { 1, 0, 0 }, cs0 = 0, cs1 = 0, w0 = 3.5, w1 = 0, seg = 5, face = true, tlen = 0.75, tspd = 1.75, tmode = 0, col = { { 0, 1, 0.4, 0 }, { 0.75, 1, 0.4, 0 }, { 1, 1, 0.1647, 0 } }, trans = { { 0, 1, 0 }, { 0.2, 0.525, 0 }, { 0.3997, 0, 0 }, { 0.85, 0, 0 }, { 1, 1, 0 } }, le = 0, br = 4, z = 0, c0 = { 1, 0.4, 0 }, tex = "rbx_trainee_1" },
    { nom = "Beam01", grp = "balle", a0 = { 0, 0.57, -0.04 }, a1 = { 0, -12.92, -0.03 }, ax0 = { 0, 0, 1 }, ax1 = { 1, 0, 0 }, cs0 = 0, cs1 = 0, w0 = 2.5, w1 = 0, seg = 5, face = true, tlen = 0.75, tspd = 1.75, tmode = 0, col = { { 0, 1, 1, 1 }, { 1, 1, 1, 1 } }, trans = { { 0, 1, 0 }, { 0.2, 0.525, 0 }, { 0.3997, 0, 0 }, { 0.8005, 0, 0 }, { 1, 1, 0 } }, le = 0, br = 10, z = 1, c0 = { 1, 1, 1 }, tex = "rbx_trainee_2" },
    { nom = "Beam01", grp = "rayon", a0 = { -0.1773, -0.281, -1.4867 }, a1 = { -0.0261, 0.0716, 30.3158 }, ax0 = { 0, -1, 0 }, ax1 = { 0, -1, 0 }, cs0 = -2, cs1 = 2, w0 = 4, w1 = 4, seg = 8, face = false, tlen = 3.5, tspd = 5.5, tmode = 0, col = { { 0, 1, 0.3647, 0 }, { 1, 1, 0.3647, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 1, br = 0.8, z = 1, c0 = { 1, 0.3647, 0 }, tex = "rbx_rayon_a_1" },
    { nom = "Beam02", grp = "rayon", a0 = { -0.0261, 0.0716, -1.4867 }, a1 = { -0.1773, -0.281, 30.3158 }, ax0 = { 0, 1, 0 }, ax1 = { 0, 1, 0 }, cs0 = -1.75, cs1 = 1.75, w0 = 4, w1 = 4, seg = 8, face = false, tlen = 0.1, tspd = 5.5, tmode = 0, col = { { 0, 1, 0.2824, 0 }, { 1, 1, 0.2824, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 1, z = -1, c0 = { 1, 0.2824, 0 }, tex = "rbx_rayon_b_1" },
    { nom = "Beam01", grp = "rayon", a0 = { 0.0746, -0.1803, -1.4867 }, a1 = { -0.278, -0.029, 30.3158 }, ax0 = { 1, 0, 0 }, ax1 = { 1, 0, 0 }, cs0 = -2, cs1 = 2, w0 = 4, w1 = 4, seg = 8, face = false, tlen = 3.5, tspd = 5.5, tmode = 0, col = { { 0, 1, 0.3647, 0 }, { 1, 1, 0.3647, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 1, br = 0.8, z = 1, c0 = { 1, 0.3647, 0 }, tex = "rbx_rayon_a_1" },
    { nom = "Beam02", grp = "rayon", a0 = { 0.0746, -0.1803, -1.4867 }, a1 = { -0.278, -0.029, 30.3158 }, ax0 = { 1, 0, 0 }, ax1 = { 1, 0, 0 }, cs0 = -1.75, cs1 = 1.75, w0 = 4, w1 = 4, seg = 8, face = false, tlen = 0.1, tspd = 5.5, tmode = 0, col = { { 0, 1, 0.2824, 0 }, { 1, 1, 0.2824, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 1, z = -1, c0 = { 1, 0.2824, 0 }, tex = "rbx_rayon_b_1" },
    { nom = "Beam02", grp = "rayon", a0 = { -0.1773, -0.281, -1.4867 }, a1 = { -0.0261, 0.0716, 30.3158 }, ax0 = { 0, -1, 0 }, ax1 = { 0, -1, 0 }, cs0 = -1.75, cs1 = 1.75, w0 = 4, w1 = 4, seg = 8, face = false, tlen = 0.1, tspd = 5.5, tmode = 0, col = { { 0, 1, 0.2824, 0 }, { 1, 1, 0.2824, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 1, z = -1, c0 = { 1, 0.2824, 0 }, tex = "rbx_rayon_b_1" },
    { nom = "Beam01", grp = "rayon", a0 = { -0.278, -0.0291, -1.4867 }, a1 = { 0.0746, -0.1803, 30.3158 }, ax0 = { -1, 0, 0 }, ax1 = { -1, 0, 0 }, cs0 = -2, cs1 = 2, w0 = 4, w1 = 4, seg = 8, face = false, tlen = 3.5, tspd = 5.5, tmode = 0, col = { { 0, 1, 0.3647, 0 }, { 1, 1, 0.3647, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 1, br = 0.8, z = 1, c0 = { 1, 0.3647, 0 }, tex = "rbx_rayon_a_1" },
    { nom = "Beam01", grp = "rayon", a0 = { -0.0261, 0.0716, -1.4867 }, a1 = { -0.1773, -0.281, 30.3158 }, ax0 = { 0, 1, 0 }, ax1 = { 0, 1, 0 }, cs0 = -2, cs1 = 2, w0 = 4, w1 = 4, seg = 8, face = false, tlen = 3.5, tspd = 5.5, tmode = 0, col = { { 0, 1, 0.3647, 0 }, { 1, 1, 0.3647, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 1, br = 0.8, z = 1, c0 = { 1, 0.3647, 0 }, tex = "rbx_rayon_a_1" },
    { nom = "Beam02", grp = "rayon", a0 = { -0.278, -0.0291, -1.4867 }, a1 = { 0.0746, -0.1803, 30.3158 }, ax0 = { -1, 0, 0 }, ax1 = { -1, 0, 0 }, cs0 = -1.75, cs1 = 1.75, w0 = 4, w1 = 4, seg = 8, face = false, tlen = 0.1, tspd = 5.5, tmode = 0, col = { { 0, 1, 0.2824, 0 }, { 1, 1, 0.2824, 0 } }, trans = { { 0, 0, 0 }, { 1, 0, 0 } }, le = 0, br = 1, z = -1, c0 = { 1, 0.2824, 0 }, tex = "rbx_rayon_b_1" },
    { nom = "Wind2", grp = "rayon", a0 = { 0.0439, 0.1415, -1.4736 }, a1 = { -0.1007, -0.1108, 30.3318 }, ax0 = { -1, 0, 0 }, ax1 = { -1, 0, 0 }, cs0 = 0, cs1 = 0, w0 = 12, w1 = 6, seg = 5, face = true, tlen = 1, tspd = 2.5, tmode = 0, col = { { 0, 1, 0.4667, 0 }, { 1, 1, 0.4667, 0 } }, trans = { { 0, 1, 0 }, { 0.15, 0, 0 }, { 0.875, 0, 0 }, { 1, 1, 0 } }, le = 0, br = 5, z = 1, c0 = { 1, 0.4667, 0 }, tex = "rbx_vent_1" },
}
local PL = { br = 10, col = { 1, 0.3333, 0 }, range = 3 }
-- ===== FIN DONNEES =====
RB.EM, RB.BM, RB.PL = EM, BM, PL

-- ---------------------------------------------------------------- courbes Roblox (NumberSequence / ColorSequence)
local function Seq(q, x, rn)
    local n = #q
    if x <= q[1][1] then return q[1][2] + (q[1][3] or 0) * rn end
    for i = 1, n - 1 do
        local a, b = q[i], q[i + 1]
        if x <= b[1] then
            local k = (x - a[1]) / max(b[1] - a[1], 1e-6)
            return a[2] + (b[2] - a[2]) * k + ((a[3] or 0) + ((b[3] or 0) - (a[3] or 0)) * k) * rn
        end
    end
    return q[n][2] + (q[n][3] or 0) * rn
end
local function Coul(q, x)
    local n = #q
    if x <= q[1][1] then return q[1][2], q[1][3], q[1][4] end
    for i = 1, n - 1 do
        local a, b = q[i], q[i + 1]
        if x <= b[1] then
            local k = (x - a[1]) / max(b[1] - a[1], 1e-6)
            return a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k, a[4] + (b[4] - a[4]) * k
        end
    end
    return q[n][2], q[n][3], q[n][4]
end
local function Rnd(st)                                 -- Park-Miller (exact en double)
    st.s = (st.s * 16807) % 2147483647
    return st.s / 2147483647
end
local function Entre(st, a, b) return a + (b - a) * Rnd(st) end

-- ---------------------------------------------------------------- systeme : groupes (hotes = Part / Attachment) + particules
-- groupe : o = origine monde, X / Y / Z = axes locaux Roblox exprimes dans le monde, on = emission, mult = multiplicateur de Rate
local DIRS = { [0] = { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 }, { -1, 0, 0 }, { 0, -1, 0 }, { 0, 0, -1 } }   -- NormalId
function RB.Systeme(graine)
    return { rs = { s = (graine or 1) % 2147483646 + 1 }, P = {}, G = {} }
end
function RB.Groupe(sy, nom, o, X, Y, Z)
    local g = { nom = nom, o = o, X = X, Y = Y, Z = Z, on = true, mult = 1, acc = {}, vx = 0, vy = 0, vz = 0 }
    sy.G[#sy.G + 1] = g
    return g
end
local function Base(g, x, y, z) -- local Roblox -> monde (vecteur)
    local X, Y, Z = g.X, g.Y, g.Z
    return X.x * x + Y.x * y + Z.x * z, X.y * x + Y.y * y + Z.y * z, X.z * x + Y.z * y + Z.z * z
end
local function Naitre(sy, g, em)
    local rs, K = sy.rs, RB.K
    local d = DIRS[em.dir] or DIRS[1]
    local dx, dy, dz = d[1], d[2], d[3]
    -- SpreadAngle : rotation aleatoire autour des 2 axes perpendiculaires a la direction d'emission
    local sx, sy2 = em.spread[1], em.spread[2]
    if sx ~= 0 or sy2 ~= 0 then
        local ax = math.rad(Entre(rs, -abs(sx), abs(sx)))
        local ay = math.rad(Entre(rs, -abs(sy2), abs(sy2)))
        -- axes perpendiculaires
        local px, py, pz, qx, qy, qz
        if abs(dx) > 0.5 then px, py, pz = 0, 1, 0 else px, py, pz = 1, 0, 0 end
        qx, qy, qz = dy * pz - dz * py, dz * px - dx * pz, dx * py - dy * px
        local l = sqrt(qx * qx + qy * qy + qz * qz) qx, qy, qz = qx / l, qy / l, qz / l
        px, py, pz = qy * dz - qz * dy, qz * dx - qx * dz, qx * dy - qy * dx
        local c1, s1 = cos(ax), sin(ax)
        dx, dy, dz = dx * c1 + px * s1, dy * c1 + py * s1, dz * c1 + pz * s1
        local c2, s2 = cos(ay), sin(ay)
        dx, dy, dz = dx * c2 + qx * s2, dy * c2 + qy * s2, dz * c2 + qz * s2
    end
    local v = Entre(rs, em.speed[1], em.speed[2]) * K
    local p = { em = em, g = g, age = 0, life = Entre(rs, em.life[1], em.life[2]), rot = Entre(rs, em.rot[1], em.rot[2]),
        rsp = Entre(rs, em.rotspd[1], em.rotspd[2]), se = Entre(rs, -1, 1), te = Entre(rs, -1, 1), qe = Entre(rs, -1, 1),
        fps = Entre(rs, em.flip[3], em.flip[4]), fr = floor(Rnd(rs) * 64) }
    local ax, ay, az = em.at[1] * K, em.at[2] * K, em.at[3] * K
    if em.boite then                                     -- Shape Box (Dash) : dans le volume de la Part
        ax, ay, az = ax + Entre(rs, -0.5, 0.5) * em.boite[1] * K * (g.boite or 1), ay + Entre(rs, -0.5, 0.5) * em.boite[2] * K * (g.boiteL or 1),
            az + Entre(rs, -0.5, 0.5) * em.boite[3] * K * (g.boiteL or 1)
    end
    if em.locked then
        p.x, p.y, p.z = ax, ay, az
        p.vx, p.vy, p.vz = dx * v, dy * v, dz * v
    else
        local wx, wy, wz = Base(g, ax, ay, az)
        p.x, p.y, p.z = g.o.x + wx, g.o.y + wy, g.o.z + wz
        local vx, vy, vz = Base(g, dx * v, dy * v, dz * v)
        p.vx, p.vy, p.vz = vx + g.vx * em.vinh, vy + g.vy * em.vinh, vz + g.vz * em.vinh
    end
    sy.P[#sy.P + 1] = p
end
function RB.Emettre(sy, g, em, n) for _ = 1, n do Naitre(sy, g, em) end end
function RB.Pas(sy, dt)
    if dt <= 0 then return end
    local K = RB.K
    for _, g in ipairs(sy.G) do
        if g.on then
            for i, em in ipairs(g.ems) do
                local a = (g.acc[i] or Rnd(sy.rs)) + em.rate * g.mult * dt
                while a >= 1 do Naitre(sy, g, em) a = a - 1 end
                g.acc[i] = a
            end
        end
    end
    local P = sy.P
    local j = 0
    for i = 1, #P do
        local p = P[i]
        p.age = p.age + dt
        if p.age < p.life then
            local em = p.em
            local fd = exp(-em.drag * LN2 * dt)
            local acc = em.acc
            local ax, ay, az = acc[1] * K, acc[2] * K, acc[3] * K
            if not em.locked then ax, ay, az = Base(p.g, ax, ay, az) end
            p.vx, p.vy, p.vz = p.vx * fd + ax * dt, p.vy * fd + ay * dt, p.vz * fd + az * dt
            p.x, p.y, p.z = p.x + p.vx * dt, p.y + p.vy * dt, p.z + p.vz * dt
            p.rot = p.rot + p.rsp * dt
            j = j + 1
            P[j] = p
        end
    end
    for i = #P, j + 1, -1 do P[i] = nil end
end

-- ---------------------------------------------------------------- dessin
local V1 = Vector()
local PO, TC, CO, AV = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex
local function Q(x, y, z, u, v, r, gg, b, a)
    V1:SetUnpacked(x, y, z) PO(V1) TC(0, u, v) CO(r, gg, b, a) AV()
end
local CAMX, CAMY, CAMZ = 0, 0, 0
-- une particule -> 4 coins ; L = liste de quads { x.. } pour un materiau
local function Coins(p, out, pass)
    local em, g, K = p.em, p.g, RB.K
    local f = p.age / p.life
    local x, y, z, vx, vy, vz = p.x, p.y, p.z, p.vx, p.vy, p.vz
    if em.locked then
        local wx, wy, wz = Base(g, x, y, z)
        x, y, z = g.o.x + wx, g.o.y + wy, g.o.z + wz
        vx, vy, vz = Base(g, vx, vy, vz)
    end
    local sz = max(Seq(em.size, f, p.se), 0) * K * (g.taille or 1)
    if sz < 0.05 then return end
    local al = 1 - math.Clamp(Seq(em.trans, f, p.te), 0, 1)
    al = al * (g.alpha or 1)
    if pass == 1 then al = al * (1 - max(em.le, 0)) else al = al * max(em.le, 0) end
    if al < 0.004 then return end
    local cr, cg, cb = Coul(em.col, f)
    local c0 = em.c0
    cr = c0[1] > 0 and min(cr / c0[1], 1) or 1
    cg = c0[2] > 0 and min(cg / c0[2], 1) or 1
    cb = c0[3] > 0 and min(cb / c0[3], 1) or 1
    if em.le < 0 then local k = 1 + 0.5 * em.le cr, cg, cb = cr * k, cg * k, cb * k end
    local sq = Seq(em.squash, f, p.qe)
    local hw, hh = sz * 0.5 * 2 ^ (-sq), sz * 0.5 * 2 ^ sq
    -- direction de vue
    local dx, dy, dz = x - CAMX, y - CAMY, z - CAMZ
    local dl = sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
    dx, dy, dz = dx / dl, dy / dl, dz / dl
    local rx, ry, rz, ux, uy, uz
    local o = em.orient
    local vl = sqrt(vx * vx + vy * vy + vz * vz)
    if (o == 2 or o == 3) and vl > 1e-3 then
        local ax, ay, az = vx / vl, vy / vl, vz / vl
        if o == 2 then                                   -- VelocityParallel : le haut = la vitesse, face camera autour
            ux, uy, uz = ax, ay, az
            rx, ry, rz = dy * az - dz * ay, dz * ax - dx * az, dx * ay - dy * ax
            local l = sqrt(rx * rx + ry * ry + rz * rz) + 1e-6
            rx, ry, rz = rx / l, ry / l, rz / l
        else                                             -- VelocityPerpendicular : plan perpendiculaire a la vitesse
            if abs(az) < 0.9 then rx, ry, rz = ay, -ax, 0 else rx, ry, rz = 0, az, -ay end
            local l = sqrt(rx * rx + ry * ry + rz * rz) + 1e-6
            rx, ry, rz = rx / l, ry / l, rz / l
            ux, uy, uz = ay * rz - az * ry, az * rx - ax * rz, ax * ry - ay * rx
            local a = math.rad(p.rot)
            local c, s = cos(a), sin(a)
            rx, ry, rz, ux, uy, uz = rx * c + ux * s, ry * c + uy * s, rz * c + uz * s, -rx * s + ux * c, -ry * s + uy * c, -rz * s + uz * c
        end
    else                                                 -- FacingCamera (+ WorldUp)
        rx, ry, rz = dy, -dx, 0
        local l = sqrt(rx * rx + ry * ry) + 1e-6
        rx, ry = rx / l, ry / l
        ux, uy, uz = ry * dz - rz * dy, rz * dx - rx * dz, rx * dy - ry * dx
        if o ~= 1 then
            local a = math.rad(p.rot)
            local c, s = cos(a), sin(a)
            rx, ry, rz, ux, uy, uz = rx * c + ux * s, ry * c + uy * s, rz * c + uz * s, -rx * s + ux * c, -ry * s + uy * c, -rz * s + uz * c
        end
    end
    -- flipbook
    local u0, v0, du = 0, 0, 1
    local lay = em.flip[1]
    if lay and lay > 0 then
        local n = lay == 1 and 2 or lay == 2 and 4 or 8
        local N = n * n
        local md, k = em.flip[2], 0
        if md == 1 then k = min(floor(f * N), N - 1)
        elseif md == 2 then k = floor(p.age * p.fps) % (2 * N - 2) if k >= N then k = 2 * N - 2 - k end
        elseif md == 3 then k = p.fr % N
        else k = floor(p.age * p.fps) % N end
        du = 1 / n
        u0, v0 = (k % n) * du, floor(k / n) * du
    end
    local R, G, B, A = 255 * cr, 255 * cg, 255 * cb, 255 * min(al, 1)
    rx, ry, rz, ux, uy, uz = rx * hw, ry * hw, rz * hw, ux * hh, uy * hh, uz * hh
    out[#out + 1] = { x, y, z, rx, ry, rz, ux, uy, uz, u0, v0, du, R, G, B, A, dl }
end
local function Tracer(mat, L, trier)
    local n = #L
    if n == 0 then return end
    if trier then table.sort(L, function(a, b) return a[17] > b[17] end) end
    render.SetMaterial(mat)
    local i0 = 1
    while i0 <= n do
        local i1 = min(n, i0 + 4000)
        mesh.Begin(MATERIAL_QUADS, i1 - i0 + 1)
        for i = i0, i1 do
            local q = L[i]
            local x, y, z, rx, ry, rz, ux, uy, uz, u0, v0, du = q[1], q[2], q[3], q[4], q[5], q[6], q[7], q[8], q[9], q[10], q[11], q[12]
            local R, G, B, A = q[13], q[14], q[15], q[16]
            Q(x - rx + ux, y - ry + uy, z - rz + uz, u0, v0, R, G, B, A)
            Q(x + rx + ux, y + ry + uy, z + rz + uz, u0 + du, v0, R, G, B, A)
            Q(x + rx - ux, y + ry - uy, z + rz - uz, u0 + du, v0 + du, R, G, B, A)
            Q(x - rx - ux, y - ry - uy, z - rz - uz, u0, v0 + du, R, G, B, A)
        end
        mesh.End()
        i0 = i1 + 1
    end
end
-- beam Roblox : de P0 a P1 (monde), axes des attachments (monde) pour CurveSize, t = temps (defilement), al = alpha global
function RB.Beam(bm, P0, P1, A0, A1, t, al, sortie)
    local K = RB.K
    local c0x, c0y, c0z = P0.x + A0.x * bm.cs0 * K, P0.y + A0.y * bm.cs0 * K, P0.z + A0.z * bm.cs0 * K
    local c1x, c1y, c1z = P1.x - A1.x * bm.cs1 * K, P1.y - A1.y * bm.cs1 * K, P1.z - A1.z * bm.cs1 * K
    local n = max(bm.seg, 14)
    local pts = {}
    for i = 0, n do
        local s = i / n
        local a, b, c, d = (1 - s) ^ 3, 3 * s * (1 - s) ^ 2, 3 * s * s * (1 - s), s ^ 3
        pts[i] = { a * P0.x + b * c0x + c * c1x + d * P1.x, a * P0.y + b * c0y + c * c1y + d * P1.y, a * P0.z + b * c0z + c * c1z + d * P1.z }
    end
    local c0 = bm.c0
    for pass = 1, 2 do
        local k = pass == 1 and (1 - max(bm.le, 0)) or max(bm.le, 0)
        if k > 0.004 then
            local L = sortie[bm.tex .. (pass == 2 and "_add" or "")]
            if not L then L = { z = bm.z, add = pass == 2, b = true } sortie[bm.tex .. (pass == 2 and "_add" or "")] = L end
            for i = 0, n - 1 do
                local s0, s1 = i / n, (i + 1) / n
                local A, Bq = pts[i], pts[i + 1]
                local tx, ty, tz = Bq[1] - A[1], Bq[2] - A[2], Bq[3] - A[3]
                local function Bord(P, s)
                    local w = (bm.w0 + (bm.w1 - bm.w0) * s) * K * 0.5
                    local nx, ny, nz
                    if bm.face or (bm.cs0 == 0 and bm.cs1 == 0) then
                        local vx, vy, vz = CAMX - P[1], CAMY - P[2], CAMZ - P[3]
                        nx, ny, nz = ty * vz - tz * vy, tz * vx - tx * vz, tx * vy - ty * vx
                    else                                         -- ruban oriente par l'axe de courbure
                        local ax, ay, az = A0.x, A0.y, A0.z
                        nx, ny, nz = ty * az - tz * ay, tz * ax - tx * az, tx * ay - ty * ax
                    end
                    local l = sqrt(nx * nx + ny * ny + nz * nz) + 1e-6
                    local cr, cg, cb = Coul(bm.col, s)
                    cr = c0[1] > 0 and min(cr / c0[1], 1) or 1
                    cg = c0[2] > 0 and min(cg / c0[2], 1) or 1
                    cb = c0[3] > 0 and min(cb / c0[3], 1) or 1
                    local a = (1 - math.Clamp(Seq(bm.trans, s, 0), 0, 1)) * al * k
                    return nx / l * w, ny / l * w, nz / l * w, 255 * cr, 255 * cg, 255 * cb, 255 * min(a, 1)
                end
                local ax, ay, az, r0, g0, b0, a0 = Bord(A, s0)
                local bx, by, bz, r1, g1, b1, a1 = Bord(Bq, s1)
                local u0, u1 = s0 * bm.tlen - t * bm.tspd, s1 * bm.tlen - t * bm.tspd
                L[#L + 1] = { A[1], A[2], A[3], ax, ay, az, Bq[1], Bq[2], Bq[3], bx, by, bz, u0, u1, r0, g0, b0, a0, r1, g1, b1, a1 }
            end
        end
    end
end
local function TracerBeams(mat, L)
    local n = #L
    if n == 0 then return end
    render.SetMaterial(mat)
    mesh.Begin(MATERIAL_QUADS, n)
    for i = 1, n do
        local q = L[i]
        Q(q[1] - q[4], q[2] - q[5], q[3] - q[6], q[13], 1, q[15], q[16], q[17], q[18])
        Q(q[1] + q[4], q[2] + q[5], q[3] + q[6], q[13], 0, q[15], q[16], q[17], q[18])
        Q(q[7] + q[10], q[8] + q[11], q[9] + q[12], q[14], 0, q[19], q[20], q[21], q[22])
        Q(q[7] - q[10], q[8] - q[11], q[9] - q[12], q[14], 1, q[19], q[20], q[21], q[22])
    end
    mesh.End()
end
-- dessine particules (par emetteur, ordre ZOffset, passe alpha triee puis additive) + beams deja empiles dans sortie
function RB.Dessiner(sy, cam, sortie)
    CAMX, CAMY, CAMZ = cam.x, cam.y, cam.z
    sortie = sortie or {}
    for _, p in ipairs(sy.P) do
        local em = p.em
        for pass = 1, 2 do
            if (pass == 1 and em.le < 1) or (pass == 2 and em.le > 0) then
                local nom = em.tex .. (pass == 2 and "_add" or "")
                local L = sortie[nom .. "#" .. em.z]
                if not L then L = { z = em.z, add = pass == 2, mat = nom } sortie[nom .. "#" .. em.z] = L end
                Coins(p, L, pass)
            end
        end
    end
    local ordre = {}
    for k, L in pairs(sortie) do L.cle = k ordre[#ordre + 1] = L end
    table.sort(ordre, function(a, b) if a.z ~= b.z then return a.z < b.z end if a.add ~= b.add then return not a.add end return a.cle < b.cle end)
    for _, L in ipairs(ordre) do
        if L.b then TracerBeams(Mat(L.cle), L) else Tracer(Mat(L.mat), L, not L.add) end
    end
end
-- emetteurs d'un groupe de donnees ("balle", "depart", "fin", "dash"), filtre facultatif par nom
function RB.Ems(grp, noms)
    local r = {}
    for _, em in ipairs(EM) do
        if em.grp == grp and (not noms or noms[em.nom]) then r[#r + 1] = em end
    end
    return r
end
function RB.Bms(grp)
    local r = {}
    for _, bm in ipairs(BM) do if bm.grp == grp then r[#r + 1] = bm end end
    return r
end

-- ---------------------------------------------------------------- Katon D « roblox »
local Z = Vector(0, 0, 1)
local function Cp(v) return Vector(v.x, v.y, v.z) end
local function Repere(f)                              -- f = avant ; renvoie droite, haut
    local r = f:Cross(Z)
    if r:Length() < 1e-3 then r = Vector(0, -1, 0) end
    r:Normalize()
    local u = r:Cross(f)
    return r, u
end
local function L01(a, b, x) local k = math.Clamp((x - a) / (b - a), 0, 1) return k * k * (3 - 2 * k) end
local function Pas(R, dt)
    local n = math.ceil(dt / (1 / 60))
    for _ = 1, n do RB.Pas(R.sy, dt / n) end
end
function S.DessinerDRoblox(e, t, cam)
    local D = S.SORTS.d
    local _, tk, tf, ta = D.Temps(e)
    local R = e.RBXS
    if not R or t < R.last - 0.05 then
        R = { sy = RB.Systeme(e:GetGraine() or 1), last = t }
        e.RBXS = R
    end
    local dt = math.Clamp(t - R.last, 0, 0.1)
    R.last = t
    local K = RB.K
    local lan = e:GetLanceur()
    local f0 = e:GetCap():Forward()
    local p = e:GetDepart()
    local fin = e:GetC1()
    local ci = e:GetC3().x > 0 and Entity and Entity(e:GetC3().x)
    if ci and IsValid(ci) and t < ta then fin = ci:WorldSpaceCenter() end
    if t >= ta and R.fin then fin = R.fin end
    local bouche = p + Z * 62 + f0 * 16
    if IsValid(lan) and lan.LookupBone then
        local b = lan:LookupBone("ValveBiped.Bip01_Head1")
        local m = b and lan.GetBoneMatrix and lan:GetBoneMatrix(b)
        if m then
            local h = m:GetTranslation()
            local v = fin - h
            v.z = 0
            v:Normalize()
            bouche = h + v * 9 + Z * 1
        end
    end
    local sy = R.sy
    -- 1. bouche : « Start » du Ray (eclair de depart, jets, halo) de tf - 0,08 a tf + 0,3, oriente vers la cible
    if t >= tf - 0.08 and not R.gD then
        local dep = R.dep or Cp(bouche)
        local f = fin - dep f:Normalize()
        local r, u = Repere(f)
        R.gD = RB.Groupe(sy, "depart", dep, r, u, f)
        R.gD.ems = RB.Ems("depart")
    end
    if R.gD then
        if t < tf then R.gD.o = Cp(bouche) end
        R.gD.on = t < tf + 0.18                    -- V3 : moins de bouffees de depart qui restent en l air
    end
    -- 2. vol : « Version1 » (feu, etincelles, onde, volute, beams, lumiere) sur la boule, de la bouche (tf) a la cible (ta)
    if t >= tf and not R.gB then
        R.dep = Cp(bouche)
        local f = fin - R.dep f:Normalize()
        local r, u = Repere(f)
        R.gB = RB.Groupe(sy, "balle", Cp(R.dep), r, f, u)            -- Roblox local : +Y = avant (trainee vers -Y)
        R.gB.ems = RB.Ems("balle")
        R.gB.taille = RB.TAILLE_BALLE or 1.35                -- V2 : boule plus lisible de loin
        for _ = 1, 9 do RB.Pas(sy, 1 / 60) end                       -- amorce (0,15 s) : la boule nait formee
    end
    local pos
    if R.gB then
        local u = math.Clamp((t - tf) / max(ta - tf, 0.05), 0, 1)
        if t < ta then R.fin = Cp(fin) end
        local cible = R.fin or fin
        pos = R.dep + (cible - R.dep) * u
        local f = cible - R.dep f:Normalize()
        local r, uu = Repere(f)
        local g = R.gB
        if dt > 0 then g.vx, g.vy, g.vz = (pos.x - g.o.x) / dt, (pos.y - g.o.y) / dt, (pos.z - g.o.z) / dt end
        g.o, g.X, g.Y, g.Z = pos, r, f, uu
        g.on = t < ta
        if t >= ta then g.vx, g.vy, g.vz = 0, 0, 0 end
        R.f = f
    end
    -- 3. impact : « End » du Ray (gerbe, flammes Y2, halo, contour, traits, eclat) + onde / etincelles de Version1, en rafale 0,35 s
    if t >= ta and not R.gF and R.f then
        local f = R.f
        local r, u = Repere(f)
        R.gF = RB.Groupe(sy, "fin", Cp(R.fin), r, u, f)
        R.gF.ems = RB.Ems("fin")
        R.gF.mult = RB.MULT_FIN or 2.5
        R.gX = RB.Groupe(sy, "balle", Cp(R.fin), r, f, u)
        R.gX.ems = RB.Ems("balle", { Shockwave1 = true, Sparks2 = true, Sparks3 = true, Fire1 = true })
        R.gX.mult = RB.MULT_FIN or 2
        R.gX.taille = RB.TAILLE_FIN or 1.6
        if S.Secouer and cam:Distance(R.fin) < 900 then S.Secouer(2 + 4.5 * (1 - cam:Distance(R.fin) / 900), 0.45) end
    end
    if R.gF then R.gF.on = t < ta + 0.22 R.gX.on = t < ta + 0.3 end   -- V3 : rafale « End » plus courte (contours empiles = bouclier)
    Pas(R, dt)
    -- beams : trainee de Version1 derriere la boule (bornee a la distance parcourue) + cage du Ray de la bouche a la boule
    local sortie = {}
    if R.gB and t < ta + 0.06 then
        local g = R.gB
        local al = 1 - L01(ta, ta + 0.06, t)
        local par = (pos - R.dep):Length()
        for _, bm in ipairs(RB.Bms("balle")) do
            local a0 = bm.a0
            local a1y = math.max(bm.a1[2], -par / K)
            local P0 = pos + g.X * (a0[1] * K) + g.Y * (a0[2] * K) + g.Z * (a0[3] * K)
            local P1 = pos + g.X * (bm.a1[1] * K) + g.Y * (a1y * K) + g.Z * (bm.a1[3] * K)
            RB.Beam(bm, P0, P1, g.X, g.X, t, al, sortie)
        end
    end
    if R.gB and t < ta + 0.45 and RB.RAYON ~= false then
        local g = R.gB
        local al = L01(tf, tf + 0.06, t) * (1 - L01(ta + 0.05, ta + 0.45, t)) * (RB.ALPHA_RAYON or 0.7)
        local f = R.f or g.Y
        local r, u = Repere(f)
        for _, bm in ipairs(RB.Bms("rayon")) do
            local A0 = r * bm.ax0[1] + u * bm.ax0[2] + f * bm.ax0[3]
            local A1 = r * bm.ax1[1] + u * bm.ax1[2] + f * bm.ax1[3]
            local q = (pos - R.dep):Length()                    -- V2 : le Ray = TRAINEE de 12 studs derriere la boule (plus un tube bouche -> cible)
            local d0 = R.dep + f * math.max(0, q - (RB.L_RAYON or 12) * K)
            local P0 = d0 + r * (bm.a0[1] * K) + u * (bm.a0[2] * K)
            local P1 = pos + r * (bm.a1[1] * K) + u * (bm.a1[2] * K)
            if (P1 - P0):Length() > 4 then RB.Beam(bm, P0, P1, A0, A1, t, al, sortie) end
        end
    end
    RB.Dessiner(sy, cam, sortie)
    -- lumiere (PointLight de Version1, portee agrandie pour se voir au sol) puis eclair d'impact
    local id = e:EntIndex() * 16
    if R.gB and t < ta then S.Lumiere(id, pos, 260, 3.5) end
    if R.gF and t < ta + 1.1 then S.Lumiere(id + 1, R.fin, 800, 7 * (1 - L01(ta, ta + 1.1, t))) end
end

-- ---------------------------------------------------------------- banc : rendu impose par fichier (sa racine seulement), sans toucher la convar
local MQ, MQT = nil, -1e9
function RB.Force()
    local now = RealTime and RealTime() or 0
    if now - MQT < 20 then return MQ end
    MQT = now
    MQ = nil
    if file and file.Read and file.Exists and file.Exists("ark_katon_d_rendu_banc.txt", "DATA") then
        local s = file.Read("ark_katon_d_rendu_banc.txt", "DATA") or ""
        local tm = file.Time and file.Time("ark_katon_d_rendu_banc.txt", "DATA") or 0
        if os.time() - tm < 2400 and s:find("roblox") then MQ = "roblox" end
    end
    return MQ
end
local function Envelopper()
    local D = S.SORTS and S.SORTS.d
    if not D or D.RbxEnveloppe or not D.Dessiner then return end
    local orig = D.Dessiner
    D.Dessiner = function(e, t, cam)
        if RB.Force() == "roblox" then return S.DessinerDRoblox(e, t, cam) end
        return orig(e, t, cam)
    end
    D.RbxEnveloppe = true
end
RB.Envelopper = Envelopper
-- Arkaia (natures V2) : le fichier de banc ark_katon_d_rendu_banc.txt ne choisit plus rien : l'enveloppe de D.Dessiner n'est plus posee
-- (rendu « storm » fige dans sorts/d.lua ; le rendu roblox n'est plus atteint, assets non livres).
-- if hook and hook.Add then hook.Add("InitPostEntity", "ArkKatonKT_Roblox", Envelopper) end
-- if timer and timer.Simple then timer.Simple(0, Envelopper) timer.Simple(2, Envelopper) end

