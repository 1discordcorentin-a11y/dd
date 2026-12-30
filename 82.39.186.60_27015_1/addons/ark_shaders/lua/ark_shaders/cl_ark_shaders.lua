-- oink.industries
-- lua source: addons/ark_shaders/lua/ark_shaders/cl_ark_shaders.lua
-- ARK_SHADERS (client) : pile de post-traitement dessinée après toute la 3D, avant l'interface.
--
-- Ordre : [profondeur de champ] -> [brume de profondeur] -> mesure d'exposition -> bloom -> pile fusionnée en une passe
-- (ajout du bloom, tonemap filmique qui garde le gris moyen, exposition automatique, vignette, table de couleurs de la
-- zone). Shaders : shaders/fxc/arkaia_*_ps30.vcs + arkaia_pp_vs30.vcs ; matières : materials/slayn/arkaia/arkaia_shaders/.
--
-- Qualité (ark_shaders_qualite, mémorisée sur le PC du joueur ; -1 = celle du serveur) :
--   1 Bas    tonemap + table de couleurs + exposition auto            ~0,10 ms (1600x900)
--   2 Moyen  + bloom 1/4                                              ~0,16 ms
--   3 Haut   bloom en chaîne + brume de profondeur (passe de profondeur du moteur : ~0,6 à 1,8 ms CPU sur Konoha)
--   4 Ultra  Haut + effets GShaders du joueur réglés par zone (SSAO, rayons de soleil, SMAA), s'il y est abonné
-- Style (ark_shaders_style ; vide = celui du serveur) : « dore » réchauffe les extérieurs de jour (Konoha, pays neutre,
-- Kiri, coucher) ; nuit, Chinoike et intérieurs gardent leur rendu.
--
-- Presets discrets (le filtre ne doit pas se voir dans les bâtiments) : intérieurs quasi neutres, fondus d'une seconde.

if SERVER then return end

ARK_SHADERS = ARK_SHADERS or {}
local P = ARK_SHADERS
P.VERSION = "1 (20/11/2026)"
local DOSSIER = "slayn/arkaia/arkaia_shaders/"

local cvActif = CreateClientConVar("ark_shaders", "1", false, false,
    "Effets visuels : 1 actifs, 0 coupés pour cette session", 0, 1)
local cvQualite = CreateClientConVar("ark_shaders_qualite", "-1", true, false,
    "Effets visuels : -1 réglage du serveur, 0 désactivés, 1 bas, 2 moyen, 3 haut, 4 ultra (GShaders)", -1, 4)
local cvStyle = CreateClientConVar("ark_shaders_style", "", true, false,
    "Style des extérieurs de jour : vide = réglage du serveur, dore, arkaia")
local cvPreset = CreateClientConVar("ark_shaders_preset", "", false, false,
    "Preset forcé : konoha_jour konoha_coucher nuit kiri chinoike interieur neutre (vide = selon la zone)")
local cvGsDdof = CreateClientConVar("ark_shaders_gs_ddof", "0", false, false,
    "Ultra : profondeur de champ bokeh de GShaders en plus, 1 active", 0, 1)
local cvGsSmaa = CreateClientConVar("ark_shaders_gs_smaa", "1", false, false,
    "Ultra : anticrénelage SMAA de GShaders, 1 actif", 0, 1)
-- profondeur de champ : rendus de présentation seulement (trop forte pour jouer)
local cvDof = CreateClientConVar("ark_shaders_dof", "0", false, false, "Arrière-plan flou : 1 actif", 0, 1)
local cvDofForce = CreateClientConVar("ark_shaders_dof_force", "0.45", false, false, "Force du flou d'arrière-plan", 0, 1)
local cvDofDist = CreateClientConVar("ark_shaders_dof_distance", "-1", false, false,
    "Distance nette en unités (-1 = mise au point automatique au centre)")
local cvDofMin = CreateClientConVar("ark_shaders_dof_min", "3000", false, false,
    "Mise au point minimale en unités (tout ce qui est plus près reste net)")
local cvBrume = CreateClientConVar("ark_shaders_brume", "1", false, false, "Brume de profondeur en qualité Haut", 0, 1)
local cvExpo = CreateClientConVar("ark_shaders_expo_auto", "1", false, false, "Exposition automatique", 0, 1)
local cvDebug = CreateClientConVar("ark_shaders_debug", "0", false, false, "1 = affiche la zone et les poids")

local cvServeur = P.cvServeur or GetConVar("ark_shaders_serveur")
local cvQualiteDef = P.cvQualiteDefaut or GetConVar("ark_shaders_qualite_defaut")
local cvStyleDef = P.cvStyleDefaut or GetConVar("ark_shaders_style_defaut")

P.QUALITES = {
    [0] = { nom = "Désactivé" },
    [1] = { nom = "Bas", tonemap = true, lut = true, expo = true },
    [2] = { nom = "Moyen", tonemap = true, lut = true, expo = true, bloom = true },
    [3] = { nom = "Haut", tonemap = true, lut = true, expo = true, chaine = true, brume = true },
    [4] = { nom = "Ultra", tonemap = true, lut = true, expo = true, chaine = true, brume = true, gs = true },
}
P.CHAINE_GAIN = 0.3   -- la chaîne additionne 4 niveaux : même halo perçu qu'avec le bloom simple

-- PRESETS. Couleurs de brume et de soleil en valeurs affichées 0..255 (converties en linéaire). Distances en unités.
--   bloom = {seuil (luminance linéaire), genou, gain, intensité, chaleur (sources chaudes favorisées, 0 = non)}
--   auto = force de l'exposition automatique
--   brume = {r, g, b, opacité max, début, densité pour 4000 u} ; soleil = {r, g, b, force, rayon (part d'écran)}
--   gs = réglages GShaders en Ultra (mélangés entre presets ; ≥ 0,5 = effet allumé) : ssao, ao_contraste
--        (pp_ssao_contrast), ao_rayon (pp_ssao_radius), rayons (pp_ssss), r_expo, r_poids, r_densite, r_decroissance
--        (pp_ssss_exposure/weight/density/decay), r_soleil (pp_ssss_sunscale)
local function preset(t)
    t.balance = t.balance or { 1, 1, 1 }
    t.bloom[5] = t.bloom[5] or 0
    t.auto = t.auto or 0.15
    t.brume = t.brume or { 0, 0, 0, 0, 2000, 0.2 }
    t.soleil = t.soleil or { 255, 255, 255, 0, 0.25 }
    t.dof = t.dof or 1
    local g = t.gs or {}
    t.gs = g
    g.ssao = g.ssao or 1
    -- rayon 20 = simple liseré sur un plan large ; sunscale > 3 = anneau de halo autour du soleil
    g.ao_contraste = g.ao_contraste or 4
    g.ao_rayon = g.ao_rayon or 40
    g.rayons = g.rayons or 0
    g.r_expo = g.r_expo or 0.10
    g.r_poids = g.r_poids or 0.50
    g.r_densite = g.r_densite or 0.85
    g.r_decroissance = g.r_decroissance or 0.70
    g.r_soleil = g.r_soleil or 3.5
    return t
end
-- Seuil du halo de JOUR à 0,80 (20/11, retour de Slayn en jeu : cheveux blancs au soleil « trop blancs ») : à 0,55-0,62
-- une surface blanche en plein soleil (cheveux, tissu) passait le seuil et bavait sur le décor ; à 0,80 le halo reste
-- sur le ciel, le soleil et les reflets vifs. Banc : PLANCHE_CHEVEUX_BLANCS (pixels cramés des cheveux 65 -> 59 %).
P.PRESETS = {
    neutre    = preset{ lut = "lut_neutre", expo = 1.00, contraste = 1.04, sat = 1.00, vignette = 0.06,
                 bloom = { 0.80, 0.20, 1.0, 0.25 }, gs = { rayons = 1 } },
    -- contraste au-delà de 1,03 : rues presque noires (15 % -> 32 % des pixels)
    konoha    = preset{ lut = "lut_konoha", expo = 1.12, contraste = 1.03, sat = 1.09, vignette = 0.12,
                 balance = { 1.015, 1.00, 0.985 }, bloom = { 0.80, 0.20, 1.0, 0.34, 0.3 },
                 brume = { 176, 196, 214, 0.26, 2500, 0.24 }, soleil = { 255, 232, 190, 0.40, 0.32 },
                 gs = { rayons = 1, r_expo = 0.10 } },
    kiri      = preset{ lut = "lut_kiri", expo = 1.04, contraste = 1.10, sat = 0.97, vignette = 0.12,
                 balance = { 0.99, 1.00, 1.01 }, bloom = { 0.80, 0.25, 1.0, 0.35 },
                 brume = { 178, 190, 202, 0.45, 700, 0.45 }, soleil = { 235, 238, 240, 0.20, 0.30 },
                 gs = { rayons = 1, r_expo = 0.07, ao_contraste = 3.5 } },
    -- caverne : pas de ciel (rayons inutiles), occlusion plus marquée pour détacher les volumes
    chinoike  = preset{ lut = "lut_chinoike", expo = 1.00, contraste = 1.10, sat = 0.98, vignette = 0.20,
                 bloom = { 0.50, 0.20, 1.0, 0.35 }, auto = 0.10, brume = { 70, 10, 10, 0.30, 400, 0.55 },
                 gs = { ao_contraste = 5, ao_rayon = 40 } },
    -- nuit : ombres bleu-nuit, fenêtres et lanternes qui brillent (sources chaudes favorisées), brume froide au loin ;
    -- l'exposition automatique garde les rues lisibles. Halo à 0,75 / 0,50 (26/12) : à 0,16 / 0,85, un tiers de l'image
    -- passait le seuil (peaux, neige, sol) et les visages viraient au blanc bleuté près des lanternes.
    nuit      = preset{ lut = "lut_nuit", expo = 1.30, contraste = 1.02, sat = 0.95, vignette = 0.14,
                 balance = { 0.97, 1.00, 1.05 }, bloom = { 0.75, 0.15, 1.0, 0.50, 1.5 }, auto = 0.15,
                 brume = { 54, 70, 104, 0.30, 3200, 0.30 }, gs = { ao_contraste = 3, ao_rayon = 32 } },
    interieur = preset{ lut = "lut_interieur", expo = 1.00, contraste = 1.03, sat = 1.00, vignette = 0.04,
                 bloom = { 0.60, 0.20, 1.0, 0.18 }, auto = 0.15, dof = 0, gs = { ao_rayon = 24 } },
    -- coucher (rendus de présentation, ark_shaders_preset konoha_coucher) : or rasant, ombres bleutées, courbe en S
    konoha_coucher = preset{ lut = "lut_konoha_coucher", expo = 1.10, contraste = 1.12, sat = 1.10, vignette = 0.20,
                 bloom = { 0.42, 0.22, 1.0, 0.55, 0.8 }, auto = 0.25,
                 brume = { 232, 166, 104, 0.34, 2000, 0.32 }, soleil = { 255, 176, 92, 0.85, 0.42 },
                 gs = { rayons = 1, r_expo = 0.11, r_poids = 0.50, r_densite = 0.85, r_decroissance = 0.70, r_soleil = 2,
                        ao_contraste = 4.5 } },
}

-- STYLES : couche posée preset par preset AVANT le mélange, sur une liste explicite de presets (appliquée au mélange,
-- elle grisait la nuit et vidait le Chinoike de son rouge).
--   mul = multiplicateurs, set = valeurs imposées ; « a.b » = élément b de la table a ; lut = table remplacée
P.STYLES = {
    -- « dore » : look chaud et doré, tons moyens relevés, dominante jaune dans les moyens et les hautes lumières,
    -- ombres un peu sarcelle, contraste doux, brume lumineuse, bloom large. Table dorée sur Konoha et le pays neutre
    -- seulement (elle rend olive la pierre grise de Kiri).
    dore = {
        presets = { konoha = true, neutre = true, kiri = true, konoha_coucher = true },
        lut = { konoha = "lut_doree", neutre = "lut_doree" },
        mul = { expo = 1.16, contraste = 0.89, sat = 1.04, ["bloom.4"] = 1.50, ["brume.4"] = 1.30, ["brume.5"] = 0.80,
                ["gs.r_expo"] = 1.30 },
        -- exposition auto presque coupée : elle assombrissait Konoha de jour sous ce style
        set = { auto = 0.10, ["brume.1"] = 236, ["brume.2"] = 220, ["brume.3"] = 168 },
    },
}
P.ALIAS = { konoha_jour = "konoha", jour = "konoha", coucher = "konoha_coucher", konoha_nuit = "nuit",
    soir = "konoha_coucher", day = "konoha", night = "nuit" }

-- chemins complets des tables de couleurs (calculés une fois : aucune concaténation par image)
local LUTS = {}
for n, t in pairs(P.PRESETS) do LUTS[n] = DOSSIER .. t.lut end
-- Nuit : « lut_nuit_2 » garde les couleurs (la première table retirait 30 % de saturation). Elle vient de l'article 1 ;
-- contenu pas encore à jour chez le joueur = la première table reste en place.
local function tableNuit()
    local f = DOSSIER .. "lut_nuit_2"
    if file.Exists("materials/" .. f .. ".vtf", "GAME") then LUTS.nuit = f end
end
local LUTS_STYLE = {}
for s, S in pairs(P.STYLES) do
    LUTS_STYLE[s] = {}
    for n, l in pairs(S.lut or {}) do LUTS_STYLE[s][n] = DOSSIER .. l end
end

-- zones de rp_arkaia_actuelle (= arkaia_v1_1 en ligne) : la première boîte qui contient l'œil gagne. Bandes de hauteur
-- du cycle jour/nuit (Kiri z -11 800..-5 100, ciel de Kiri relevé à -5 152 le 13/12, pays neutre -5 000..1 680,
-- ciel du neutre relevé à 1 650 le 14/12 (1 232 sous Hozuki, qui commence à 1 268 : sa boîte passe avant) ;
-- Konoha > 9 900). Chinoike = domaine sous Kiri.
-- Sous Kiri hors Chinoike = intérieurs téléportés.
P.CARTES = { rp_arkaia_actuelle = true, rp_arkaia_v2 = true, arkaia_v1_1 = true }
P.ZONES = {
    { "chinoike",  Vector(-15500, -15500, -16400), Vector(-2000, -4000, -12400), true },
    { "interieur", Vector(-16384, -16384, -16384), Vector(16384, 16384, -11800), true },
    { "kiri",      Vector(-16384, -16384, -11800), Vector(16384, 16384, -5100) },
    { "interieur", Vector(6260, -15840, 1260),      Vector(16260, -10680, 9600), true },  -- domaine Hozuki (grotte, 14/12)
    { "konoha",    Vector(-16384, -16384, -5000),  Vector(16384, 16384, 1680) },
    { "konoha",    Vector(-16384, -16384, 9900),   Vector(16384, 16384, 16384) },
}
local INTERIEUR = {}
for _, z in ipairs(P.ZONES) do if z[4] then INTERIEUR[z[1]] = true end end
-- resserrement (lot pc3, repère ark_resserrement_v1) : ciel du neutre à 2 700, la bande monte à 2 730
ARK_RESSERRE = ARK_RESSERRE or { rappels = {} }
ARK_RESSERRE.rappels.shaders = function()
    for _, z in ipairs(P.ZONES) do
        if z[1] == "konoha" and z[3].z == 1680 then z[3] = Vector(z[3].x, z[3].y, ARK_RESSERRE.NEUTRE_APRES) end
    end
end
if ARK_RESSERRE._fait then ARK_RESSERRE.rappels.shaders() end

---------------------------------------------------------------------------------------------------------------------
-- disponibilité : les .vcs viennent de l'article 1 (V1-1 Content #1). Absents = rien ne tourne.
local SHADERS = { "arkaia_pp_vs30", "arkaia_pile_ps30", "arkaia_lut_ps30", "arkaia_bloom_seuil_ps30",
    "arkaia_bloom_flou_ps30", "arkaia_bloom_reduire_ps30", "arkaia_bloom_monter_ps30", "arkaia_lum_ps30",
    "arkaia_lum_reduire_ps30", "arkaia_expo_ps30", "arkaia_brume_ps30", "arkaia_dof_ps30" }
local dispo, raison = nil, nil
function P.Disponible()
    if dispo ~= nil then return dispo, raison end
    if render.GetDXLevel() < 95 then
        dispo, raison = false, "DirectX " .. render.GetDXLevel() .. " : Shader Model 3 requis (mat_dxlevel 95)"
        return dispo, raison
    end
    for _, n in ipairs(SHADERS) do
        if not file.Exists("shaders/fxc/" .. n .. ".vcs", "GAME") then
            -- pas de mémoire du « non » : l'article peut finir de se monter après le chargement du fichier
            return false, "contenu absent (article 1) : " .. n
        end
    end
    dispo, raison = true, nil
    return dispo, raison
end

function P.ServeurActif()
    return not cvServeur or cvServeur:GetBool()
end

--- Qualité effective 0..4 : choix du joueur, sinon celle du serveur (coupée d'office hors Windows : couche ToGL).
-- 09/12/2026 (FPS) : en mode /fps ULTRA, la qualite PAR DEFAUT (celle du serveur, quand le joueur n'a rien
-- choisi) descend a Bas. Un choix du joueur (ark_shaders_qualite >= 0) reste prioritaire. Mode relu toutes les
-- 3 s, comme la meteo. Coupe-circuit serveur : ark_ultra_shaders_bas 0.
local ultraVu, ultraLu, cvUltraShaders = false, -1, nil
local function EnUltra()
    local t = RealTime()
    if t >= ultraLu then
        ultraLu = t + 3
        ultraVu = file.Read("ark_fps_choice.txt", "DATA") == "ultra"
    end
    if not ultraVu then return false end
    cvUltraShaders = cvUltraShaders or GetConVar("ark_ultra_shaders_bas")
    return cvUltraShaders == nil or cvUltraShaders:GetBool()
end

function P.Qualite()
    if not P.ServeurActif() then return 0 end
    local q = cvQualite:GetInt()
    if q < 0 then
        if not system.IsWindows() then return 0 end
        q = cvQualiteDef and cvQualiteDef:GetInt() or 2
        if q > 1 and EnUltra() then q = 1 end
    end
    if q >= 4 and not P.GS.Present() then q = 3 end
    return math.Clamp(q, 0, 4)
end

--- Nom du style effectif (« dore », « arkaia ») : choix du joueur, sinon celui du serveur.
function P.NomStyle()
    local s = string.lower(string.Trim(cvStyle:GetString()))
    if s == "" then s = cvStyleDef and string.lower(string.Trim(cvStyleDef:GetString())) or "arkaia" end
    return P.STYLES[s] and s or "arkaia"
end

local function actif()
    return cvActif:GetBool() and P.Qualite() > 0 and (P.Disponible())
end

---------------------------------------------------------------------------------------------------------------------
-- matières et cibles
local MAT = {}
local function mat(n)
    local m = MAT[n]
    if not m then m = Material(DOSSIER .. n) MAT[n] = m end
    return m
end

local RT = {}
local DRAPEAUX = bit.bor(4, 8, 256, 512, 32768)   -- CLAMPS | CLAMPT | NOMIP | NOLOD | RENDERTARGET
local F16 = IMAGE_FORMAT_RGBA16161616F or 24
local function cible(nom, w, h, fmt)
    return GetRenderTargetEx(nom, math.max(1, w), math.max(1, h), RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, DRAPEAUX, 0,
        fmt or IMAGE_FORMAT_RGBA8888)
end
local RTW, RTH = 0, 0
local function cibles()
    local w, h = ScrW(), ScrH()
    if RTW == w and RTH == h then return end
    RTW, RTH = w, h
    local cle = w .. "x" .. h
    -- bloom simple (Moyen) : 1/4
    RT.bw, RT.bh = math.max(1, math.floor(w / 4)), math.max(1, math.floor(h / 4))
    RT.a = cible("_rt_arkaia_shaders_bloom_a_" .. cle, RT.bw, RT.bh)
    RT.b = cible("_rt_arkaia_shaders_bloom_b_" .. cle, RT.bw, RT.bh)
    RT.texelA = { 1 / RT.bw, 1 / RT.bh }
    -- bloom en chaîne (Haut) : descente 1/2, 1/4, 1/8, 1/16 puis remontée
    RT.D, RT.U, RT.Dt = {}, {}, {}
    for k = 1, 4 do
        local dw, dh = math.max(1, math.floor(w / 2 ^ k)), math.max(1, math.floor(h / 2 ^ k))
        RT.D[k] = cible("_rt_arkaia_shaders_bd" .. k .. "_" .. cle, dw, dh)
        RT.Dt[k] = { 1 / dw, 1 / dh }
        if k < 4 then RT.U[k] = cible("_rt_arkaia_shaders_bu" .. k .. "_" .. cle, dw, dh) end
    end
    for k = 2, 4 do mat("arkaia_bloom_red_" .. k):SetTexture("$basetexture", RT.D[k - 1]) end
    mat("arkaia_bloom_mon_3"):SetTexture("$basetexture", RT.D[4])
    mat("arkaia_bloom_mon_3"):SetTexture("$texture1", RT.D[3])
    mat("arkaia_bloom_mon_2"):SetTexture("$basetexture", RT.U[3])
    mat("arkaia_bloom_mon_2"):SetTexture("$texture1", RT.D[2])
    mat("arkaia_bloom_mon_1"):SetTexture("$basetexture", RT.U[2])
    mat("arkaia_bloom_mon_1"):SetTexture("$texture1", RT.D[1])
    -- profondeur de champ : copie floue 1/2
    RT.fw, RT.fh = math.max(1, math.floor(w / 2)), math.max(1, math.floor(h / 2))
    RT.f1 = cible("_rt_arkaia_shaders_dof1_" .. cle, RT.fw, RT.fh)
    RT.f2 = cible("_rt_arkaia_shaders_dof2_" .. cle, RT.fw, RT.fh)
    mat("arkaia_dof_flou_h"):SetTexture("$basetexture", RT.f1)
    mat("arkaia_dof_flou_v"):SetTexture("$basetexture", RT.f2)
    mat("arkaia_dof"):SetTexture("$texture1", RT.f1)
    -- exposition : mesure 1/8 puis réductions par 4 jusqu'à 4x4, puis une dernière qui moyenne le tout (lue au centre).
    -- Jamais plus petit : render.DrawScreenQuad ne dessine RIEN dans une cible 1x1 et un quart d'une 2x2.
    RT.L = {}
    local lw, lh = math.ceil(w / 8), math.ceil(h / 8)
    RT.L[1] = { cible("_rt_arkaia_shaders_lum1_" .. cle, lw, lh, F16), lw, lh }
    local fin
    repeat
        fin = lw <= 4 and lh <= 4
        lw, lh = math.max(4, math.ceil(lw / 4)), math.max(4, math.ceil(lh / 4))
        local k = #RT.L + 1
        RT.L[k] = { cible("_rt_arkaia_shaders_lum4_" .. k .. "_" .. cle, lw, lh, F16), lw, lh }
        mat("arkaia_lum_reduire_" .. (k - 1)):SetTexture("$basetexture", RT.L[k - 1][1])
    until fin
    RT.expoA = RT.expoA or cible("_rt_arkaia_shaders_expo4_a", 4, 4, F16)
    RT.expoB = RT.expoB or cible("_rt_arkaia_shaders_expo4_b", 4, 4, F16)
    mat("arkaia_expo_a"):SetTexture("$basetexture", RT.L[#RT.L][1])
    mat("arkaia_expo_a"):SetTexture("$texture1", RT.expoB)
    mat("arkaia_expo_b"):SetTexture("$basetexture", RT.L[#RT.L][1])
    mat("arkaia_expo_b"):SetTexture("$texture1", RT.expoA)
    -- table de couleurs effective (zone + nuit + fondu)
    RT.lut = RT.lut or cible("_rt_arkaia_shaders_lut", 1024, 32)
    mat("arkaia_pile"):SetTexture("$texture2", RT.lut)
    P.lutSale, P.expoInit = true, true
end

-- profondeur de la scène : _rt_ResolvedFullFrameDepth (distance / 4000 u, ciel = 1), remplie si NeedsDepthPass -> true.
-- Sans GShader Library (qui la recrée déjà en flottant), on la recrée en R32F : en RGBA8 elle plafonne à 4000 u.
local profPrete = false
local function profondeur()
    if not profPrete then
        profPrete = true
        if not GetConVar("r_shaderlib") and system.IsWindows() then
            local t = render.GetResolvedFullFrameDepth()
            GetRenderTargetEx(t:GetName(), 1, 1, RT_SIZE_FULL_FRAME_BUFFER, MATERIAL_RT_DEPTH_SEPARATE, DRAPEAUX, 0,
                IMAGE_FORMAT_R32F or 27)
        end
    end
    return render.GetResolvedFullFrameDepth()
end
P.besoinProfondeur = false

---------------------------------------------------------------------------------------------------------------------
-- état : zone, nuit, dehors, poids des presets (lissés), réglages mélangés
local OEIL = Vector(0, 0, 0)

local function lisse(a, b, x) x = math.Clamp((x - a) / (b - a), 0, 1) return x * x * (3 - 2 * x) end
-- même horloge que le cycle de la map : ark_cycle_heure (aperçu) sinon ARK_JOUR_NUIT.Heure()
local cvCycleHeure
local function heure()
    cvCycleHeure = cvCycleHeure or GetConVar("ark_cycle_heure")
    local h0 = cvCycleHeure and cvCycleHeure:GetFloat() or -1
    if h0 >= 0 then return h0 end
    if ARK_JOUR_NUIT and ARK_JOUR_NUIT.Heure then return ARK_JOUR_NUIT.Heure() end
    return 12
end
local function nuit()
    local h = heure() % 24
    return math.Clamp(1 - lisse(5.0, 7.2, h) + lisse(18.2, 21.0, h), 0, 1)
end

local function zoneDe(p)
    local carte = game.GetMap()
    if not P.CARTES[carte] then
        -- maps de maquette (rework de Konoha) : preset Konoha, dedans/dehors par le ciel
        if string.find(carte, "konoha", 1, true) then return "konoha", false end
        return "neutre", false
    end
    for _, z in ipairs(P.ZONES) do
        if p:WithinAABox(z[2], z[3]) then return z[1], z[4] end
    end
    return "neutre", false
end

local DIRS = { Vector(0, 0, 1), Vector(0.5, 0, 0.87), Vector(-0.5, 0, 0.87), Vector(0, 0.5, 0.87), Vector(0, -0.5, 0.87) }
local FIN_RAYON = Vector()
local TR_SORTIE = {}
local trDeh = { mask = MASK_SOLID_BRUSHONLY, output = TR_SORTIE }
local function partDeCiel(p)
    local n = 0
    for _, d in ipairs(DIRS) do
        FIN_RAYON:Set(d)
        FIN_RAYON:Mul(8000)
        FIN_RAYON:Add(p)
        trDeh.start = p
        trDeh.endpos = FIN_RAYON
        util.TraceLine(trDeh)
        if TR_SORTIE.HitSky or not TR_SORTIE.Hit then n = n + 1 end
    end
    return math.Clamp(n / 2, 0, 1)
end

P.poids = P.poids or {}          -- preset -> poids lissé
P.zone, P.dehors, P.nuit = "neutre", 1, 0
P.Instantane = P.Instantane or false   -- rendus de banc : pas de fondu, exposition prise sur l'image
local dehorsCible, prochain = 1, 0
local presetForce, styleNom, styleObj = nil, nil, nil
local styleCache = {}
local soleil = nil

local function champ(R, cle)
    local a, b = string.match(cle, "^(%w+)%.([%w_]+)$")
    if not a then return R, cle end
    return R[a], tonumber(b) or b
end
local function appliquerStyle(R, S)
    for cle, v in pairs(S.mul or {}) do local t, k = champ(R, cle) if t and t[k] then t[k] = t[k] * v end end
    for cle, v in pairs(S.set or {}) do local t, k = champ(R, cle) if t and t[k] then t[k] = v end end
end
-- preset n sous le style courant (copie gardée en cache ; les presets d'origine ne bougent jamais)
local function presetStyle(n)
    local S = styleObj
    if not S or not S.presets[n] then return P.PRESETS[n] end
    local c = styleCache[n]
    if not c then
        c = table.Copy(P.PRESETS[n])
        appliquerStyle(c, S)
        styleCache[n] = c
    end
    return c
end
function P.PresetStyle(n) return presetStyle(n) end

local function lirePresetForce()
    local n = string.lower(string.Trim(cvPreset:GetString()))
    n = P.ALIAS[n] or n
    return P.PRESETS[n] and n or nil
end
function P.PresetForce() return presetForce end

-- cibles de poids (table réutilisée)
local CIB = {}
local function ciblesPoids()
    for k in pairs(CIB) do CIB[k] = nil end
    if presetForce then CIB[presetForce] = 1 return CIB end
    local z = P.zone
    if INTERIEUR[z] then CIB[z] = 1 return CIB end
    local deh, n = P.dehors, P.nuit
    CIB[z] = (1 - n) * deh
    CIB.nuit = (CIB.nuit or 0) + n * deh
    CIB.interieur = (CIB.interieur or 0) + (1 - deh)
    return CIB
end

-- réglages mélangés : P.R, mis à jour SUR PLACE (aucune table créée une fois le premier mélange fait)
local R = {}
P.R = nil
local function zero(t)
    for k, v in pairs(t) do
        if type(v) == "number" then t[k] = 0 elseif type(v) == "table" then zero(v) end
    end
end
local function accumuler(dst, src, w)
    for k, v in pairs(src) do
        if type(v) == "number" then
            dst[k] = (dst[k] or 0) + v * w
        elseif type(v) == "table" then
            local d = dst[k]
            if not d then d = {} dst[k] = d end
            accumuler(d, v, w)
        end
    end
end
local function diviser(t, d)
    for k, v in pairs(t) do
        if type(v) == "number" then t[k] = v / d elseif type(v) == "table" then diviser(v, d) end
    end
end

local melangeSale = true
function P.MettreAJour(dt)
    if RealTime() >= prochain or P.Instantane then
        prochain = RealTime() + 0.25
        local z, interieur = zoneDe(OEIL)
        P.zone = z
        dehorsCible = interieur and 0 or partDeCiel(OEIL)
        P.nuit = nuit()
        presetForce = lirePresetForce()
        local s = P.NomStyle()
        if s ~= styleNom then
            styleNom, styleObj = s, P.STYLES[s]
            styleCache = {}
            P.lutSale, melangeSale = true, true
        end
        soleil = util.GetSunInfo()
    end
    local k = P.Instantane and 1 or math.min(1, dt * 1.5)
    P.dehors = P.dehors + (dehorsCible - P.dehors) * k
    local cib = ciblesPoids()
    for n in pairs(P.PRESETS) do
        local c = cib[n] or 0
        local v = P.poids[n] or 0
        local nv = v + (c - v) * k
        if nv < 0.002 and c == 0 then nv = 0 end
        if math.abs(nv - v) > 0.0005 then melangeSale = true end
        if math.abs(nv - v) > 0.002 then P.lutSale = true end
        P.poids[n] = nv
    end
    if not melangeSale then return end
    melangeSale = false
    zero(R)
    local tot = 0
    for n, w in pairs(P.poids) do
        if w > 0 then
            tot = tot + w
            accumuler(R, presetStyle(n), w)
        end
    end
    if tot <= 0 then return end
    diviser(R, tot)
    P.R = R
end

---------------------------------------------------------------------------------------------------------------------
-- GShaders (Workshop : SSAO 3453258660, rayons de soleil 3647783822, SMAA 3455761038, DDoF 3614258237, sur GShader
-- Library 3542644649). Abonnements du joueur, jamais embarqués : on règle seulement LEURS convars selon le preset, en
-- qualité Ultra. Ces convars sont ARCHIVÉES (config du joueur) : valeurs d'origine notées avant le premier réglage
-- (mémoire + data/ark_shaders/gshaders_origine.txt) et remises dès qu'on ne pilote plus (qualité < Ultra,
-- ark_shaders 0, fermeture du jeu) ; journal relu au chargement suivant si le jeu a planté.
local GS = {}
P.GS = GS
GS.JOURNAL = "ark_shaders/gshaders_origine.txt"
GS.CONVARS = { "pp_ssao", "pp_ssao_quality", "pp_ssao_contrast", "pp_ssao_radius",
    "pp_ssss", "pp_ssss_quality", "pp_ssss_exposure", "pp_ssss_weight", "pp_ssss_density", "pp_ssss_decay",
    "pp_ssss_sunscale", "pp_ssss_densitymode", "r_ddof_gshader", "r_ddof_gshader_manual",
    "r_smaa", "r_smaa_edgedetect" }
function GS.Present()
    return GSHADER == true and GetConVar("r_shaderlib") ~= nil
end
function GS.Liste()
    local t = {}
    if GetConVar("pp_ssao") then t[#t + 1] = "SSAO" end
    if GetConVar("pp_ssss") then t[#t + 1] = "rayons" end
    if GetConVar("r_ddof_gshader") then t[#t + 1] = "DDoF" end
    if GetConVar("r_smaa") then t[#t + 1] = "SMAA" end
    return t
end
-- ConVar:SetString est immédiat (RunConsoleCommand attend l'image suivante : trop tard à la fermeture du jeu)
local function poser(n, v)
    local c = GetConVar(n)
    if c and c:GetString() ~= v then c:SetString(v) end
end
local function nombre(x)
    local s = string.format("%.2f", x)
    s = string.gsub(s, "0+$", "")
    s = string.gsub(s, "%.$", "")
    return s
end
function GS.Prendre()
    if GS.origine then return end
    local o = {}
    for _, n in ipairs(GS.CONVARS) do
        local c = GetConVar(n)
        if c then o[n] = c:GetString() end
    end
    GS.origine = o
    file.CreateDir("ark_shaders")
    file.Write(GS.JOURNAL, util.TableToJSON(o))
end
function GS.Rendre()
    if not GS.origine then return end
    for n, v in pairs(GS.origine) do poser(n, v) end
    GS.origine = nil
    if file.Exists(GS.JOURNAL, "DATA") then file.Delete(GS.JOURNAL) end
end
-- jeu fermé sans passer par ShutDown (plantage) : le journal est encore là au chargement suivant
function GS.Reprise()
    if GS.origine or not file.Exists(GS.JOURNAL, "DATA") then return end
    local o = util.JSONToTable(file.Read(GS.JOURNAL, "DATA") or "")
    if istable(o) then for n, v in pairs(o) do poser(n, tostring(v)) end end
    file.Delete(GS.JOURNAL)
end
local GST = {}
function GS.Cible()
    local g = P.R and P.R.gs
    if not g then return nil end
    GST.pp_ssao = g.ssao >= 0.5 and "1" or "0"
    GST.pp_ssao_quality = "3"
    GST.pp_ssao_contrast = nombre(g.ao_contraste)
    GST.pp_ssao_radius = nombre(g.ao_rayon)
    -- sans env_sun, leur effet écrit « Sun in invalid » dans le tchat : on ne l'allume pas
    GST.pp_ssss = (g.rayons >= 0.5 and soleil) and "1" or "0"
    GST.pp_ssss_quality = "2"
    GST.pp_ssss_exposure = nombre(g.r_expo)
    GST.pp_ssss_weight = nombre(g.r_poids)
    GST.pp_ssss_density = nombre(g.r_densite)
    GST.pp_ssss_decay = nombre(g.r_decroissance)
    GST.pp_ssss_sunscale = nombre(g.r_soleil)
    GST.pp_ssss_densitymode = "0"
    GST.r_ddof_gshader = cvGsDdof:GetBool() and "1" or "0"
    GST.r_ddof_gshader_manual = "0"
    -- anticrénelage SMAA par luminance : le moins cher, sans profondeur
    GST.r_smaa = cvGsSmaa:GetBool() and "1" or "0"
    GST.r_smaa_edgedetect = "1"
    return GST
end
local prochainGS = 0
function GS.MettreAJour(veut)
    if not veut or not GS.Present() then
        GS.Rendre()
        return
    end
    if RealTime() < prochainGS and not P.Instantane then return end
    prochainGS = RealTime() + 0.5
    local t = GS.Cible()
    if not t then return end
    GS.Prendre()
    for n, v in pairs(t) do poser(n, v) end
end

-- effets de cette image (table réutilisée)
local FX = {}
local QUALITE = 0
local function effets(q)
    local Q = P.QUALITES[q] or P.QUALITES[0]
    FX.tonemap = Q.tonemap or false
    FX.lut = Q.lut or false
    FX.chaine = Q.chaine or false
    FX.bloom = (Q.bloom and not Q.chaine) or false
    FX.expo = (Q.expo and cvExpo:GetBool()) or false
    -- Sous un genjutsu, la profondeur de la map ne correspond plus à l'image : brume et flou s'effacent avec l'arrivée
    -- de la vision et reviennent avec le monde réel (voile 0 -> 1 -> 0).
    local voile = ARK_GENJUTSU ~= nil and ARK_GENJUTSU.Voile ~= nil and ARK_GENJUTSU.Voile() or 0
    FX.clair = 1 - voile
    FX.brume = (Q.brume and cvBrume:GetBool() and P.R ~= nil and P.R.brume[4] * FX.clair >= 0.01) or false
    FX.dof = cvDof:GetBool() and voile == 0
    FX.gs = Q.gs or false
    return FX
end

---------------------------------------------------------------------------------------------------------------------
-- passes
local function quad(m)
    render.SetMaterial(m)
    render.DrawScreenQuad()
end
local function dans(rt, m)
    render.PushRenderTarget(rt)
    quad(m)
    render.PopRenderTarget()
end
local function lin(c) return (c / 255) ^ 2.2 end

-- table effective = mélange des 3 plus gros poids, écrit dans _rt_arkaia_shaders_lut À CHAQUE IMAGE (1024x32, coût
-- négligeable). Banc du 20/11 : refaite seulement quand les poids bougeaient, elle restait vide si la carte graphique
-- perdait le contenu de la cible (alt-tab en plein écran, mémoire vidéo reprise) -> écran entièrement NOIR jusqu'au
-- changement de zone suivant.
local TRI = { {}, {}, {} }
local CLES_LUT = { "$c0_x", "$c0_y", "$c0_z" }
local TEX_LUT = { "$texture1", "$texture2", "$texture3" }
local function melangerLut()
    -- les 3 plus gros poids, sans table temporaire
    for i = 1, 3 do TRI[i][1], TRI[i][2] = "neutre", 0 end
    for n, w in pairs(P.poids) do
        if w > TRI[3][2] then
            if w > TRI[1][2] then
                TRI[3][1], TRI[3][2] = TRI[2][1], TRI[2][2]
                TRI[2][1], TRI[2][2] = TRI[1][1], TRI[1][2]
                TRI[1][1], TRI[1][2] = n, w
            elseif w > TRI[2][2] then
                TRI[3][1], TRI[3][2] = TRI[2][1], TRI[2][2]
                TRI[2][1], TRI[2][2] = n, w
            else
                TRI[3][1], TRI[3][2] = n, w
            end
        end
    end
    if TRI[1][2] <= 0 then TRI[1][2] = 1 end
    local m = mat("arkaia_lut_mix")
    local LS = LUTS_STYLE[styleNom or ""]
    for i = 1, 3 do
        local n = TRI[i][1]
        m:SetTexture(TEX_LUT[i], (LS and LS[n]) or LUTS[n])
        m:SetFloat(CLES_LUT[i], TRI[i][2])
    end
    m:SetFloat("$c0_w", 1)
    m:SetFloat("$c1_x", 0)
    dans(RT.lut, m)
    P.lutSale = false
end

-- seuil + réduction de l'écran (bloom, ou copie floue de la profondeur de champ si seuil = 0)
local function seuil(m, fb, rt, sx, sy, s, genou, gain, dec, chaleur)
    m:SetTexture("$basetexture", fb)
    m:SetFloat("$c0_x", s) m:SetFloat("$c0_y", genou) m:SetFloat("$c0_z", gain) m:SetFloat("$c0_w", chaleur or 0)
    m:SetFloat("$c1_x", dec / sx) m:SetFloat("$c1_y", dec / sy)
    dans(rt, m)
end

local bloomTex, bloomTexel, bloomGain = nil, nil, 1
local function bloomSimple(fb)
    local B = P.R.bloom
    seuil(mat("arkaia_bloom_seuil"), fb, RT.a, ScrW(), ScrH(), B[1], B[2], B[3], 1, B[5])
    local fh, fv = mat("arkaia_bloom_flou_h"), mat("arkaia_bloom_flou_v")
    fh:SetTexture("$basetexture", RT.a) fh:SetFloat("$c0_x", 1 / RT.bw) fh:SetFloat("$c0_y", 0)
    fv:SetTexture("$basetexture", RT.b) fv:SetFloat("$c0_x", 0) fv:SetFloat("$c0_y", 1 / RT.bh)
    dans(RT.b, fh)
    dans(RT.a, fv)
    bloomTex, bloomTexel, bloomGain = RT.a, RT.texelA, 1
end

local function bloomChaine(fb)
    local B = P.R.bloom
    seuil(mat("arkaia_bloom_seuil"), fb, RT.D[1], ScrW(), ScrH(), B[1], B[2], B[3], 0.5, B[5])
    for k = 2, 4 do
        local m = mat("arkaia_bloom_red_" .. k)
        m:SetFloat("$c0_x", RT.Dt[k - 1][1]) m:SetFloat("$c0_y", RT.Dt[k - 1][2])
        dans(RT.D[k], m)
    end
    for k = 3, 1, -1 do
        local m = mat("arkaia_bloom_mon_" .. k)
        m:SetFloat("$c0_x", RT.Dt[k + 1][1]) m:SetFloat("$c0_y", RT.Dt[k + 1][2]) m:SetFloat("$c0_z", 1)
        dans(RT.U[k], m)
    end
    bloomTex, bloomTexel, bloomGain = RT.U[1], RT.Dt[1], P.CHAINE_GAIN
end

local ping, expoTex = false, nil
local function exposition(fb)
    local m = mat("arkaia_lum")
    m:SetTexture("$basetexture", fb)
    m:SetFloat("$c0_x", 2 / ScrW()) m:SetFloat("$c0_y", 2 / ScrH())
    dans(RT.L[1][1], m)
    for k = 2, #RT.L do
        local r = mat("arkaia_lum_reduire_" .. (k - 1))
        r:SetFloat("$c0_x", 1 / RT.L[k - 1][2]) r:SetFloat("$c0_y", 1 / RT.L[k - 1][3])
        dans(RT.L[k][1], r)
    end
    ping = not ping
    local e = mat(ping and "arkaia_expo_a" or "arkaia_expo_b")
    e:SetFloat("$c0_x", 1 - math.exp(-RealFrameTime() * 1.2))
    e:SetFloat("$c0_y", (P.Instantane or P.expoInit) and 1 or 0)
    dans(ping and RT.expoA or RT.expoB, e)
    P.expoInit = false
    expoTex = ping and RT.expoA or RT.expoB
end

local VERS_SOLEIL = Vector()
local function brume(fb)
    local R0, m = P.R, mat("arkaia_brume")
    local b, s = R0.brume, R0.soleil
    m:SetTexture("$basetexture", fb)
    m:SetTexture("$texture1", profondeur())
    m:SetFloat("$c0_x", lin(b[1])) m:SetFloat("$c0_y", lin(b[2])) m:SetFloat("$c0_z", lin(b[3])) m:SetFloat("$c0_w", b[4] * FX.clair)
    m:SetFloat("$c1_x", b[5] / 4000) m:SetFloat("$c1_y", b[6]) m:SetFloat("$c1_z", ScrW() / ScrH()) m:SetFloat("$c1_w", 1)
    -- éclat de brume vers le soleil de la map, s'il est devant la caméra
    local force, u, v = 0, 0.5, -1
    if soleil and s[4] > 0 then
        VERS_SOLEIL:Set(soleil.direction)
        VERS_SOLEIL:Mul(100000)
        VERS_SOLEIL:Add(OEIL)
        local p = VERS_SOLEIL:ToScreen()
        if p.visible then
            force = s[4] * (1 - (soleil.obstruction or 0) * 0.5) * FX.clair
            u, v = p.x / ScrW(), p.y / ScrH()
        end
    end
    m:SetFloat("$c2_x", lin(s[1])) m:SetFloat("$c2_y", lin(s[2])) m:SetFloat("$c2_z", lin(s[3])) m:SetFloat("$c2_w", force)
    m:SetFloat("$c3_x", u) m:SetFloat("$c3_y", v) m:SetFloat("$c3_z", s[5]) m:SetFloat("$c3_w", 0)
    quad(m)
end

local function dof(fb)
    seuil(mat("arkaia_dof_reduire"), fb, RT.f1, ScrW(), ScrH(), 0, 0.0001, 1, 0.5)
    local fh, fv = mat("arkaia_dof_flou_h"), mat("arkaia_dof_flou_v")
    fh:SetFloat("$c0_x", 1.5 / RT.fw) fh:SetFloat("$c0_y", 0)
    fv:SetFloat("$c0_x", 0) fv:SetFloat("$c0_y", 1.5 / RT.fh)
    for _ = 1, 2 do
        dans(RT.f2, fh)
        dans(RT.f1, fv)
    end
    local m = mat("arkaia_dof")
    m:SetTexture("$basetexture", fb)
    m:SetTexture("$texture2", profondeur())
    local d = cvDofDist:GetFloat()
    m:SetFloat("$c0_x", d < 0 and -1 or d / 4000)
    m:SetFloat("$c0_y", 800 / 4000) m:SetFloat("$c0_z", 6000 / 4000)
    m:SetFloat("$c0_w", cvDofForce:GetFloat() * (P.R.dof or 1))
    m:SetFloat("$c1_x", 1) m:SetFloat("$c1_y", 1) m:SetFloat("$c1_z", math.max(cvDofMin:GetFloat(), 0) / 4000)
    quad(m)
end

-- pile fusionnée : ajout du bloom, tonemap, exposition, vignette, table de couleurs
local function pile(fx)
    local R0, m = P.R, mat("arkaia_pile")
    local avecBloom = (fx.bloom or fx.chaine) and bloomTex
    m:SetFloat("$c0_x", R0.expo) m:SetFloat("$c0_y", R0.contraste) m:SetFloat("$c0_z", R0.sat)
    m:SetFloat("$c0_w", R0.vignette)
    m:SetFloat("$c1_x", R0.balance[1]) m:SetFloat("$c1_y", R0.balance[2]) m:SetFloat("$c1_z", R0.balance[3])
    m:SetFloat("$c1_w", 1)
    if avecBloom then
        m:SetTexture("$texture1", bloomTex)
        m:SetFloat("$c2_x", R0.bloom[4] * bloomGain)
        m:SetFloat("$c2_y", bloomTexel[1]) m:SetFloat("$c2_z", bloomTexel[2])
    else
        m:SetFloat("$c2_x", 0)
    end
    m:SetFloat("$c2_w", 1)
    m:SetFloat("$c3_x", ScrW() / ScrH()) m:SetFloat("$c3_y", 1)
    m:SetFloat("$c3_z", 0)
    if fx.expo and expoTex then
        m:SetTexture("$texture3", expoTex)
        m:SetFloat("$c3_w", R0.auto or 0)
    else
        m:SetFloat("$c3_w", 0)
    end
    quad(m)
end

function P.Dessiner()
    local fx = P.fx
    if not fx or not P.R then return end
    if not (fx.tonemap or fx.brume or fx.dof) then return end
    cibles()
    melangerLut()
    render.UpdateScreenEffectTexture()
    local fb = render.GetScreenEffectTexture()
    if fx.dof then
        dof(fb)
        render.UpdateScreenEffectTexture()
    end
    if fx.brume then
        brume(fb)
        render.UpdateScreenEffectTexture()
    end
    if fx.expo then exposition(fb) end
    if fx.chaine then bloomChaine(fb) elseif fx.bloom then bloomSimple(fb) end
    if fx.tonemap then pile(fx) end
end

---------------------------------------------------------------------------------------------------------------------
-- hooks : posés seulement quand le contenu est là (sinon rien ne tourne)
local function surThink()
    if not actif() then
        if P.fx then
            P.fx = nil
            P.besoinProfondeur = false
        end
        if GS.origine then GS.Rendre() end
        return
    end
    QUALITE = P.Qualite()
    P.MettreAJour(FrameTime())
    local fx = effets(QUALITE)
    P.fx = fx
    P.besoinProfondeur = fx.brume or fx.dof
    GS.MettreAJour(fx.gs)
end

local hooksPoses = false
function P.Installer()
    if hooksPoses or not P.Disponible() then return false end
    hooksPoses = true
    tableNuit()
    hook.Add("NeedsDepthPass", "ark_shaders", function()
        if P.besoinProfondeur then return true end
    end)
    hook.Add("RenderScene", "ark_shaders_oeil", function(o)
        if ARK_KIRI_RENDU then return end
        OEIL = o
    end)
    hook.Add("Think", "ark_shaders", surThink)
    -- après toute la 3D (effets d'écran du jeu, halos du cycle compris), avant le HUD : l'interface n'est pas étalonnée
    hook.Add("PreDrawHUD", "ark_shaders", P.Dessiner)
    hook.Add("ShutDown", "ark_shaders_gs", GS.Rendre)
    GS.Reprise()
    -- preset de lancement (rendus de présentation) : data/ark_shaders/preset_<map>.txt contenant le nom du preset.
    -- « +ark_shaders_preset x » sur la ligne de commande est ignoré : la convar n'existe pas encore à sa lecture.
    local f = "ark_shaders/preset_" .. game.GetMap() .. ".txt"
    if file.Exists(f, "DATA") then
        local n = string.Trim(file.Read(f, "DATA") or "")
        if n ~= "" then RunConsoleCommand("ark_shaders_preset", n) end
    end
    return true
end
hook.Add("InitPostEntity", "ark_shaders", function() P.Installer() end)
if IsValid(LocalPlayer()) then P.Installer() end   -- rechargement du fichier en cours de partie

---------------------------------------------------------------------------------------------------------------------
-- affichage de contrôle (ark_shaders_debug 1) : hook posé seulement pendant qu'il sert
local function debugHUD()
    local t = { "ark_shaders " .. P.VERSION .. " | qualité " .. P.Qualite() .. " (choix " .. cvQualite:GetInt()
        .. ") | style " .. tostring(styleNom) .. " | zone " .. tostring(P.zone) .. " | preset forcé " .. tostring(presetForce)
        .. string.format(" | dehors %.2f | nuit %.2f", P.dehors or 0, P.nuit or 0) }
    for n, w in pairs(P.poids or {}) do if w > 0 then t[#t + 1] = string.format("  %s %.2f", n, w) end end
    local fx = {}
    for k, v in pairs(P.fx or {}) do if v then fx[#fx + 1] = k end end
    t[#t + 1] = "  effets : " .. table.concat(fx, ", ") .. (P.besoinProfondeur and " (passe de profondeur)" or "")
    local gsT = {}
    for _, n in ipairs({ "pp_ssao", "pp_ssss", "r_ddof_gshader", "r_smaa", "r_shaderlib" }) do
        local c = GetConVar(n)
        gsT[#gsT + 1] = n .. "=" .. (c and c:GetString() or "-")
    end
    t[#t + 1] = "  GShaders " .. (GS.origine and "pilotés" or "libres") .. " : " .. table.concat(gsT, " ")
    local ok, r = P.Disponible()
    if not ok then t[#t + 1] = "  indisponible : " .. tostring(r) end
    if not P.ServeurActif() then t[#t + 1] = "  coupé par le serveur (ark_shaders_serveur 0)" end
    for i, s in ipairs(t) do draw.SimpleText(s, "DebugFixed", 12, 12 + (i - 1) * 14, color_white) end
end
local function majDebug()
    if cvDebug:GetBool() then hook.Add("HUDPaint", "ark_shaders_debug", debugHUD)
    else hook.Remove("HUDPaint", "ark_shaders_debug") end
end
cvars.AddChangeCallback("ark_shaders_debug", majDebug, "ark_shaders")
majDebug()

