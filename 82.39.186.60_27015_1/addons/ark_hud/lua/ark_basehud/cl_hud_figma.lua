-- oink.industries
-- lua source: addons/ark_hud/lua/ark_basehud/cl_hud_figma.lua
-- Arkaia HUD v3 - implementation directe de la frame Figma "hud" (node 128:2).
-- Repere logique : 1920x1080. Assets officiels Figma exportes en PNG x2 :
-- leur definition est double, mais leur taille de dessin reste celle de Figma.
if not CLIENT then return end

ArkHUD = ArkHUD or {}
local enabled = CreateClientConVar("ark_hud_figma", "1", true, false, "HUD Arkaia")
local assetsReady = file.Exists("materials/ark_hud_v3/ark_hud_profile_frame.png", "GAME")
    and file.Exists("materials/ark_hud_v3/ark_hud_bindmenu_bg.png", "GAME")
function ArkHUD.IsEnabled() return enabled:GetBool() and assetsReady end


-- Nettoie les anciens identifiants lors d'un rechargement a chaud depuis la v2.
hook.Remove("HUDPaint", "Arkaia_HUD_Player")
hook.Remove("OnScreenSizeChanged", "ArkHUD_Scale")

local DESIGN_W, DESIGN_H = 1920, 1080
local scale, offsetY = 1, 0
local hudScale = CreateClientConVar("ark_hud_scale", "1.25", true, false, "Echelle du HUD Arkaia", 0.75, 1.35)

-- 06/12 (FPS) : Z() et ZS() lisaient la convar ~135 fois par image. Même valeur, relue à chaque changement de la convar.
-- Une seule table pour tous les caches du fichier : il est près de la limite des 200 locales.
local HUDC = {zoom = math.Clamp(hudScale:GetFloat(), 0.75, 1.35), cos = {}, sin = {}}
cvars.AddChangeCallback("ark_hud_scale", function()
    HUDC.zoom = math.Clamp(hudScale:GetFloat(), 0.75, 1.35)
end, "ArkHUD3_ZoomCache")
local function Z()
    return HUDC.zoom
end

-- 19/12 : HUD ALLÉGÉ DANS LA BATAILLE (Slayn, devant le convoi : « on se perd dans l'écran tellement il y a de choses »).
-- Vrai pendant la bataille d'un convoi (ARK_CONVOI.EnBataille) ou dans une grosse mêlée : au moins 8 autres joueurs à
-- moins de 1 800 unités, le joueur ayant combattu dans les 6 dernières secondes (sortie à 6 joueurs ou 2 200 unités).
-- Alors : les portraits d'escouade ne sont plus dessinés (nom et barre de vie restent), le portrait du bas à gauche est
-- une image figée (cl_hud.lua) et la carte de mission est cachée. Rien d'autre ne bouge. Coupe-circuits serveur :
-- ark_hud_allege_convoi, ark_hud_allege_melee (sh_ark_hud_reglages.lua). Lu une fois par image.
HUDC.al = { image = -1, etat = false, melee = false, meleeAt = 0, combatAt = -100, cvConvoi = nil, cvMelee = nil }
function HUDC.alMelee(al)
    local now = RealTime()
    if now < al.meleeAt then return al.melee end
    al.meleeAt = now + 0.5
    local cv = al.cvMelee
    if cv == nil then cv = GetConVar("ark_hud_allege_melee") al.cvMelee = cv end
    local lp = LocalPlayer()
    if (cv ~= nil and not cv:GetBool()) or not IsValid(lp) then al.melee = false return false end
    if lp:GetNWBool("Ark_InCombat", false) then al.combatAt = now end
    if now - al.combatAt > 6 then al.melee = false return false end
    local pos, lim, n = lp:GetPos(), al.melee and 2200 * 2200 or 1800 * 1800, 0
    for _, p in player.Iterator() do
        if p ~= lp and p:Alive() and p:GetPos():DistToSqr(pos) < lim then n = n + 1 end
    end
    al.melee = n >= (al.melee and 6 or 8)
    return al.melee
end
function ArkHUD.Allege()
    local al = HUDC.al
    local image = FrameNumber()
    if image == al.image then return al.etat end
    al.image = image
    local cv = al.cvConvoi
    if cv == nil then cv = GetConVar("ark_hud_allege_convoi") al.cvConvoi = cv end
    local convoi = ARK_CONVOI
    if (cv == nil or cv:GetBool()) and convoi and convoi.EnBataille and convoi.EnBataille() then
        al.etat = true
    else
        al.etat = HUDC.alMelee(al)
    end
    return al.etat
end

local function InitScale()
    scale = math.min(ScrW() / DESIGN_W, ScrH() / DESIGN_H)
    offsetY = ScrH() - DESIGN_H * scale
end

-- Le joueur grandit depuis le coin bas-gauche : rien ne sort de l'ecran.
local function X(v) return v * scale * Z() end
local function Y(v) return offsetY + (DESIGN_H - (DESIGN_H - v) * Z()) * scale end
local function S(v) return v * scale * Z() end
-- Les sorts ont leur PROPRE echelle (defaut 1.0 = mesures Figma exactes a l'ecran),
-- independante du zoom 125% du panneau joueur. Ancrage centre-bas.
local skillScale = CreateClientConVar("ark_hud_scale_sorts", "1", true, false, "Echelle de la barre de sorts", 0.75, 1.35)
HUDC.zoomS = math.Clamp(skillScale:GetFloat(), 0.75, 1.35)
cvars.AddChangeCallback("ark_hud_scale_sorts", function()
    HUDC.zoomS = math.Clamp(skillScale:GetFloat(), 0.75, 1.35)
end, "ArkHUD3_ZoomSortsCache")
local function ZS() return HUDC.zoomS end
local function XS(v) return ScrW() / 2 + (v - DESIGN_W / 2) * scale * ZS() end
local function YS(v) return offsetY + (DESIGN_H - (DESIGN_H - v) * ZS()) * scale end
local function SS(v) return v * scale * ZS() end
local function PX(v) return math.Round(v) end

-- Figma : Chinese Rocks Regular. Le poste de production possede la police.
-- Le fichier TTF sous licence devra etre ajoute dans resource/fonts pour la distribution.
local FONT_FACE = "Chinese Rocks Rg"

local function BuildFonts()
    local fonts = {
        { "ArkHUD3_Name",       22.000, 500 },
        { "ArkHUD3_HPCurrent",  21.170, 500 },
        { "ArkHUD3_HPMax",      17.424, 500 },
        { "ArkHUD3_Food",       18.818, 500 },
        { "ArkHUD3_FoodPct",    20.500, 500 },
        { "ArkHUD3_Money",      14.300, 500 },
        { "ArkHUD3_Level",      17.600, 500 },
        { "ArkHUD3_SkillCost",  13.200, 500 },
        -- Banniere de kill : JANSINA 24 (Figma), suit l'echelle des sorts.
        { "ArkHUD3_Kill",       24.000, 400, "JANSINA" },
        -- Timer de technique (Figma "duration cd") : JANSINA 16 / 20.
        { "ArkHUD3_TechName",   16.000, 400, "JANSINA" },
        { "ArkHUD3_TechTimer",  20.000, 400, "JANSINA" },
        -- Escouade : titre 48, sous-titre 24 (espacement 24% gere au dessin), noms 16.
        { "ArkHUD3_SquadTitle", 48.000, 400, "JANSINA" },
        { "ArkHUD3_SquadSub",   24.000, 400, "JANSINA" },
        { "ArkHUD3_SquadName",  16.000, 400, "JANSINA" },
        -- Annonce du village : titre 40, auteur 24 (espacement 29%), message 36.
        { "ArkHUD3_AnnTitle",   32.000, 400, "JANSINA" },
        { "ArkHUD3_AnnSub",     20.000, 400, "JANSINA" },
        { "ArkHUD3_AnnMsg",     30.000, 400, "JANSINA" },
        -- Menu d'escouade : compteur 28.8, noms 26, boutons 38.4, volume 24.
        { "ArkHUD3_MenuCount",  28.800, 400, "JANSINA" },
        { "ArkHUD3_MenuName",   26.000, 400, "JANSINA" },
        { "ArkHUD3_MenuBtn",    38.400, 400, "JANSINA" },
        { "ArkHUD3_MenuVol",    24.000, 400, "JANSINA" },
        -- Menu des binds : libelles 32, touche 26, bouton 36.
        { "ArkHUD3_BindLabel",  32.000, 400, "JANSINA" },
        { "ArkHUD3_BindKey",    26.000, 400, "JANSINA" },
        { "ArkHUD3_BindSave",   36.000, 400, "JANSINA" },
    }

    local COMBAT_FONTS = {
        ArkHUD3_SkillCost = true, ArkHUD3_Kill = true,
        ArkHUD3_TechName = true, ArkHUD3_TechTimer = true,
        ArkHUD3_SquadTitle = true, ArkHUD3_SquadSub = true, ArkHUD3_SquadName = true,
        ArkHUD3_AnnTitle = true, ArkHUD3_AnnSub = true, ArkHUD3_AnnMsg = true,
        ArkHUD3_MenuCount = true, ArkHUD3_MenuName = true, ArkHUD3_MenuBtn = true, ArkHUD3_MenuVol = true,
        ArkHUD3_BindLabel = true, ArkHUD3_BindKey = true, ArkHUD3_BindSave = true,
    }
    -- Les polices des MENUS suivent aussi ark_hud_scale_menu (binds : x0.75 en plus).
    local MENU_FONTS = {
        ArkHUD3_MenuCount = 1, ArkHUD3_MenuName = 1, ArkHUD3_MenuBtn = 1, ArkHUD3_MenuVol = 1,
        ArkHUD3_BindLabel = 0.75, ArkHUD3_BindKey = 0.75, ArkHUD3_BindSave = 0.75,
    }
    local mcv = GetConVar("ark_hud_scale_menu")
    local ms = math.Clamp(mcv and mcv:GetFloat() or 0.85, 0.5, 1.5)
    for _, f in ipairs(fonts) do
        -- Les elements de combat (cout de sort, banniere kill, timer tech) suivent l'echelle des sorts.
        local zoom = COMBAT_FONTS[f[1]] and ZS() or Z()
        if MENU_FONTS[f[1]] then zoom = ZS() * ms * MENU_FONTS[f[1]] end
        surface.CreateFont(f[1], {
            font = f[4] or FONT_FACE,
            size = math.max(7, math.Round(f[2] * scale * zoom)),
            weight = f[3],
            antialias = true,
            extended = true,
            blursize = 0,
            scanlines = 0,
        })
    end
    HUDC.lettres = nil      -- largeurs à remesurer avec les nouvelles polices
end

InitScale()
BuildFonts()
hook.Add("OnScreenSizeChanged", "ArkHUD3_Scale", function()
    InitScale()
    BuildFonts()
    if ArkHUD.CloseSquadMenu then ArkHUD.CloseSquadMenu() end
    if ArkHUD.CloseBindMenu then ArkHUD.CloseBindMenu() end
end)
cvars.AddChangeCallback("ark_hud_scale_sorts", function()
    timer.Simple(0, BuildFonts)
end, "ArkHUD3_SkillFonts")
cvars.AddChangeCallback("ark_hud_scale_menu", function()
    timer.Simple(0, BuildFonts)
end, "ArkHUD3_MenuFonts")
cvars.AddChangeCallback("ark_hud_scale", function()
    timer.Simple(0, BuildFonts)
end, "ArkHUD3_FontScale")

local function M(name)
    local path = "ark_hud_v3/" .. name .. ".png"
    if not file.Exists("materials/" .. path, "GAME") then assetsReady = false end
    return Material(path, "smooth noclamp")
end

local mats = {
    profile         = M("ark_hud_profile_frame"),
    level           = M("ark_hud_level_badge"),
    nameLine        = M("ark_hud_name_line"),
    health          = M("ark_hud_health_bar"),
    food            = M("ark_hud_food_bar"),
    healthIcon      = M("ark_hud_health_icon"),
    foodIcon        = M("ark_hud_food_icon"),
    chakraIcon      = M("ark_hud_chakra_icon"),
    moneyIcon       = M("ark_hud_ryo_icon"),
    missive         = M("ark_hud_missive_icon"),
    voice           = M("ark_hud_voice_panel"),
    headset         = M("ark_hud_headset_icon"),
    microphone      = M("ark_hud_microphone_icon"),
    skillEmpty      = M("ark_hud_skill_slot_empty"),
    skillOuter      = M("ark_hud_skill_selected_outer"),
    skillOverlay    = M("ark_hud_skill_selected_overlay"),
    skillCost       = M("ark_hud_skill_cost_badge"),
    skillDemoIcon   = M("ark_hud_skill_icon_01_masked"),
    killBanner      = M("ark_hud_kill_banner"),
    techTrack       = M("ark_hud_tech_timer_track"),
    squadBar        = M("ark_hud_squad_bar"),
    annBand         = M("ark_hud_annonce_band"),
    passiveMain     = M("ark_hud_passive_slot_main"),
    passiveMini     = M("ark_hud_passive_slot_mini"),
    sqmBG           = M("ark_hud_squadmenu_bg"),
    sqmChef         = M("ark_hud_squadmenu_chef"),
    sqmMember       = M("ark_hud_squadmenu_member"),
    sqmEmpty        = M("ark_hud_squadmenu_empty"),
    sqmUp           = M("ark_hud_squadmenu_up"),
    sqmKick         = M("ark_hud_squadmenu_kick"),
    sqmExit         = M("ark_hud_squadmenu_exit"),
    sqmLeave        = M("ark_hud_squadmenu_leave"),
    sqmInvite       = M("ark_hud_squadmenu_invite"),
    sqmCursor       = M("ark_hud_squadmenu_sound"),
    bindBG          = M("ark_hud_bindmenu_bg"),
    bindCase        = M("ark_hud_bindmenu_case"),
    bindSave        = M("ark_hud_bindmenu_save"),
    bindThumb       = M("ark_hud_bindmenu_thumb"),
    bindTrack       = M("ark_hud_bindmenu_track"),
    gaugeJump       = M("ark_hud_gauge_jump"),
    gaugeDash       = M("ark_hud_gauge_dash"),
    gaugeFill       = M("ark_hud_gauge_bar_fill"),
    gaugeTrack      = M("ark_hud_gauge_bar_track"),
    squadProfile    = M("ark_hud_squad_profile"),
    squadProfileBot = M("ark_hud_squad_profile_bottom"),
    techFill        = M("ark_hud_tech_timer_fill"),
}

local C_WHITE = Color(255, 255, 255, 255)
local C_TEXT = Color(255, 255, 255, 212)
local C_LEVEL = Color(255, 255, 255, 128)
local C_BLACK = Color(0, 0, 0, 255)
local C_SHADOW = Color(0, 0, 0, 110)

-- Positions absolues mesurees dans la frame Figma 1920x1080.
local GEO = {
    profile = { x = 7, y = 876, w = 174.812, h = 203.883 },
    -- Ouverture intérieure du PNG 350×408 : centre (217,200), rayon 90.
    -- Marge intérieure de 1 px de maquette pour garder le modèle sous le bord.
    portrait = { cx = 115.38, cy = 975.94, r = 43.97 },

    -- Le SVG du badge contient 19.47 px d'effet autour du groupe Figma 30.8x30.8.
    levelAsset = { x = 43.1096, y = 902.7292, w = 69.74, h = 69.74 },
    -- Centre optique du texte dans le badge (legerement au-dessus du centre geometrique).
    levelText = { x = 77.9796, y = 932.7 },  -- centre optique (réglage user)

    -- Valeurs exactes du panneau Figma : rel. (160.08,37), 152x26, rotation 3.06 deg.
    name = { x = 167.08, y = 913.0, w = 152, h = 26, px = 243.08, py = 926.0, rot = -3.06 },
    nameLine = { x = 147.48, y = 922.36, w = 201.92, h = 44.1291, px = 248.4066, py = 943.8514, rot = -2.71 },
    missive = { x = 327.0, y = 914.0, w = 20.8359, h = 18.6145 },

    health = { x = 173.5266, y = 945.7805, w = 236.095, h = 37.0881, px = 291.5741, py = 964.3245, rot = -3.43 },
    healthIcon = { x = 181.0428, y = 962.8411, w = 17.5172, h = 17.5172, px = 190.3014, py = 971.5977, rot = -3.36 },
    healthText = { x = 200.3796, y = 958.0289, px = 231.2496, py = 972.5354, rot = -3.21 },

    -- La barre bleue devient la barre de chakra : flamme + valeurs, meme layout que la vie.
    food = { x = 171.3560, y = 985.1690, w = 165.76, h = 28.9639, px = 254.2357, py = 999.6510, rot = -3.43 },
    -- Flamme et texte centres verticalement dans la barre (mesure capture).
    chakraIcon = { x = 183.6, y = 994.7, w = 13, h = 14.5, px = 190.1, py = 1001.95, rot = -3.94 },
    chakraText = { x = 198.21, y = 989.60, px = 229.08, py = 1004.11, rot = -3.21 },

    -- Bouffe en % sous la barre : groupe Figma bol+texte a +81/-7 du groupe ryos.
    foodIcon = { x = 254.34, y = 1018.6, w = 16.5, h = 16.5, px = 262.59, py = 1026.85, rot = -3.94 },
    foodText = { x = 272.84, y = 1014.67, px = 286.84, py = 1026.67, rot = -3.93 },

    voice = { x = 342.9541, y = 975.6709, w = 62.6888, h = 29.7432, px = 374.2985, py = 990.5425, rot = -4.63 },
    -- Micro + casque recentres comme un seul groupe sur le centre du panneau voix.
    headset = { x = 376.56, y = 983.83, w = 13.3705, h = 13.3705, px = 383.245, py = 990.515, rot = -2.05 },
    -- Centre d'encre aligne sur le casque en suivant la pente du panneau (mesure capture).
    microphone = { x = 357.9602, y = 986.09, w = 14.775, h = 14.732, px = 365.348, py = 993.46, rot = -2.43 },

    moneyIcon = { x = 173.3384, y = 1025.598, w = 14.1405, h = 14.1405, px = 180.409, py = 1032.668, rot = -4.75 },
    moneyText = { x = 190.2036, y = 1021.6736, px = 212.735, py = 1031.663, rot = -3.93 },
}

-- Tailles/espacements Figma exacts, mais groupe RECENTRE sur le milieu ecran
-- (le groupe Figma a un centre a 941, pas 960 — verifie a l'oeil par l'user).
local SKILL_X = { 750.97, 822.05, 893.55, 965.05, 1036.55, 1108.05 }
local SKILL_Y, SKILL_SIZE = 980.0, 60.98
-- Badge de cout centre exactement sous chaque slot : dx = (60.98 - 25.3) / 2.
local COST = { dx = 17.84, y = 1027.872, w = 25.3, h = 18.7 }

local function drawM(mat, x, y, w, h, col)
    surface.SetMaterial(mat)
    surface.SetDrawColor(col or C_WHITE)
    surface.DrawTexturedRect(x, y, w, h)
end

local function drawMSnapped(mat, x, y, w, h, col)
    drawM(mat, PX(x), PX(y), PX(w), PX(h), col)
end

-- Rotation autour d'un pivot ecran absolu. Aucun dessin en coordonnees locales negatives.
-- 21/11 (FPS du convoi) : matrice, vecteur et angle de travail reutilises (cam.PushModelMatrix copie la valeur
-- dans la pile du moteur) ; avant : 4 objets neufs par element tourne, ~15 elements par image.
local _rotM, _rotV, _rotA = Matrix(), Vector(), Angle()
local function pushRotation(px, py, deg)
    local m = _rotM
    m:Identity()
    _rotV:SetUnpacked(px, py, 0)
    m:Translate(_rotV)
    _rotA:SetUnpacked(0, deg, 0)
    m:Rotate(_rotA)
    _rotV:SetUnpacked(-px, -py, 0)
    m:Translate(_rotV)
    cam.PushModelMatrix(m, false)
end

local function drawRotated(mat, g, col)
    pushRotation(X(g.px), Y(g.py), g.rot)
    drawM(mat, X(g.x), Y(g.y), S(g.w), S(g.h), col)
    cam.PopModelMatrix()
end

if ArkHUD.TextShadow == nil then ArkHUD.TextShadow = false end
local function textCrisp(text, font, x, y, col, ax, ay)
    x, y = PX(x), PX(y)
    if ArkHUD.TextShadow then
        draw.SimpleText(text, font, x + math.max(1, PX(scale)), y + math.max(1, PX(scale)), C_SHADOW, ax, ay)
    end
    draw.SimpleText(text, font, x, y, col or C_WHITE, ax, ay)
end

-- Portrait : point d'integration conserve pour l'autre developpeur.
local circle = {}
-- 06/12 (FPS) : cos/sin du cercle unité calculés une fois par nombre de côtés (7 à 17 masques par image). Mêmes
-- expressions, mêmes indices écrits : sommets identiques au bit près.
local function circlePoly(cx, cy, r, segments)
    local cs, sn = HUDC.cos[segments], HUDC.sin[segments]
    if not cs then
        cs, sn = {}, {}
        for i = 0, segments - 1 do
            local a = math.rad((i / segments) * 360)
            cs[i + 1], sn[i + 1] = math.cos(a), math.sin(a)
        end
        HUDC.cos[segments], HUDC.sin[segments] = cs, sn
    end
    for i = 1, segments do
        local point = circle[i] or {}
        point.x, point.y = cx + cs[i] * r, cy + sn[i] * r
        circle[i] = point
    end
    return circle
end

-- 17/12 (FPS) : les masques ne bougent presque jamais. Un rond revu au même endroit garde ses 64 points ; un rond en
-- mouvement (roue des potions) reste sur la table de travail, sans rien créer d'autre que sa case.
HUDC.ronds, HUDC.nRonds = {}, 0
local function rondPret(cx, cy, r)
    local col = HUDC.ronds[cx]
    local e = col and col[cy]
    if e and e.r == r then
        if not e.pts then
            local src, pts = circlePoly(cx, cy, r, 64), {}
            for i = 1, 64 do pts[i] = { x = src[i].x, y = src[i].y } end
            e.pts = pts
        end
        return e.pts
    end
    if not e then
        if HUDC.nRonds >= 64 then HUDC.ronds, HUDC.nRonds, col = {}, 0, nil end
        if not col then col = {} HUDC.ronds[cx] = col end
        e = {}
        col[cy] = e
        HUDC.nRonds = HUDC.nRonds + 1
    end
    e.r, e.pts = r, nil
    return circlePoly(cx, cy, r, 64)
end

function ArkHUD.GetPortraitRegion()
    return X(GEO.portrait.cx), Y(GEO.portrait.cy), S(GEO.portrait.r)
end

function ArkHUD.StencilCircle(cx, cy, cr)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    -- render.SetBlend(0) ne s'applique pas a surface.DrawPoly : sans couper
    -- l'ecriture couleur, le disque du masque se peint vraiment en blanc.
    render.OverrideColorWriteEnable(true, false)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawPoly(rondPret(cx, cy, cr))
    render.OverrideColorWriteEnable(false, false)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
end

function ArkHUD.StencilEnd()
    render.SetStencilEnable(false)
end

-- 18/12 (FPS) : plusieurs ronds qui ne se touchent pas, un seul effacement du masque. Le masque garde leur union ;
-- chaque dessin masque d'un rond reste dans son rond, donc chaque pixel sort comme avec un StencilCircle par rond.
-- Begin, un Add par rond, End, puis render.SetStencilEnable(true) autour de chaque dessin et StencilEnd.
function ArkHUD.StencilCirclesBegin()
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    render.OverrideColorWriteEnable(true, false)
    draw.NoTexture()
    surface.SetDrawColor(255, 255, 255, 255)
end

function ArkHUD.StencilCirclesAdd(cx, cy, cr)
    surface.DrawPoly(rondPret(cx, cy, cr))
end

function ArkHUD.StencilCirclesEnd()
    render.OverrideColorWriteEnable(false, false)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilPassOperation(STENCILOPERATION_KEEP)
    render.SetStencilEnable(false)
end

-- API sorts : le gameplay peut remplacer chaque icone/cout sans modifier le HUD.
ArkHUD.SkillSlots = ArkHUD.SkillSlots or {}
ArkHUD.SelectedSkill = ArkHUD.SelectedSkill or 1

function ArkHUD.SetSkillSlot(index, materialPath, chakraCost, alreadyMasked)
    index = math.Clamp(math.floor(tonumber(index) or 1), 1, 6)
    ArkHUD.SkillSlots[index] = {
        material = materialPath and Material(materialPath, "smooth noclamp") or nil,
        cost = tonumber(chakraCost),
        masked = tobool(alreadyMasked),
    }
end

function ArkHUD.SetSelectedSkill(index)
    ArkHUD.SelectedSkill = math.Clamp(math.floor(tonumber(index) or 1), 1, 6)
end

local function getHP(ply)
    if ArkHUD.Health then return (ArkHUD.Health(ply)) end
    if ArkHUD.Demo then return 500 end
    if ARK_GetHP then return ARK_GetHP(ply) end
    return ply:Health()
end

local function getMaxHP(ply)
    if ArkHUD.Health then local _, maxHP = ArkHUD.Health(ply) return maxHP end
    if ArkHUD.Demo then return 500 end
    return ply:GetNWInt("Ark_MaxHP", math.max(1, ply:GetMaxHealth()))
end

local function getFood()
    if ArkHUD.Demo then return 50 end
    if Ark_GetHunger then return Ark_GetHunger() end
    return 100
end

local function getChakra(ply)
    if ArkHUD.Demo then return 500 end
    if ARK_GetChakra then return ARK_GetChakra(ply) end
    return ply:GetNWInt("Ark_Chakra", 0)
end

local function getMaxChakra(ply)
    if ArkHUD.Demo then return 500 end
    return math.max(1, ply:GetNWInt("Ark_MaxChakra", 100))
end

-- Radio coupee -> micro rouge. Le dev serveur pilote via ArkHUD.SetRadioCut(bool)
-- ou le NWBool "Ark_RadioCut".
function ArkHUD.SetRadioCut(cut)
    ArkHUD.RadioCut = tobool(cut)
end

local function isRadioCut(ply)
    if ArkHUD.Demo then return true end
    if ArkHUD.RadioCut ~= nil then return ArkHUD.RadioCut end
    return ply:GetNWBool("Ark_RadioCut", false)
end

local function getLevel(ply)
    if ArkHUD.Demo then return 35 end
    return ply:GetNWInt("CharacterLevel", 1)
end

local function getMoney(ply)
    if ArkHUD.Demo then return 100000 end
    return ply:GetNWInt("CharacterMoney", 0)
end

local function getName(ply)
    if ArkHUD.Demo then return "AEMOND TARGARYEN" end
    local value = ply:GetNWString("CharacterName", "")
    if value == "" then value = ply:Nick() end
    if value ~= HUDC.nomBrut then HUDC.nomBrut, HUDC.nomMaj = value, string.upper(value) end      -- 06/12 : refait au changement
    return HUDC.nomMaj
end

local function hasMissive(ply)
    if ArkHUD.Demo then return true end
    return ArkHUD.HasMissive == true
end

local _argentVal, _argentTxt = nil, nil
local function fmtMoney(value)
    -- meme texte tant que la somme ne change pas (avant : tostring + gsub en boucle a chaque image)
    if value == _argentVal and _argentTxt then return _argentTxt end
    _argentVal = value
    local s = tostring(math.max(0, math.floor(tonumber(value) or 0)))
    local result = s
    while true do
        local changed
        result, changed = result:gsub("^(%-?%d+)(%d%d%d)", "%1 %2")
        if changed == 0 then break end
    end
    _argentTxt = result
    return result
end

local smoothHP, smoothFood, smoothChakra = 1, 1, 1
local smoothReady = false

-- Fantome de la part perdue + chiffre qui defile (cl_hud_jauges.lua).
local jaugePV, jaugeChakra = ARK_HUD_JAUGES.Nouvelle(), ARK_HUD_JAUGES.Nouvelle()
local C_FANTOME_PV     = Color(255, 255, 255, 120)
local C_FANTOME_CHAKRA = Color(255, 255, 255, 120)
local C_REFUS_CHAKRA   = Color(255, 255, 255, 0)
local C_TEXTE_REFUS    = Color(255, 212, 212, 212)

-- Le fantome : la meme forme que la barre, translucide, jusqu'ou elle etait.
-- Plus vif juste apres le coup, il s'eteint en se vidant.
local function DrawFantome(mat, g, fraction, fantome, eclat, col)
    if fantome <= fraction + 0.001 then return end
    col.a = 95 + 105 * eclat
    render.SetScissorRect(math.floor(X(g.x - 4)), math.floor(Y(g.y - 12)),
        math.ceil(X(g.x + g.w * fantome + 4)), math.ceil(Y(g.y + g.h + 12)), true)
    drawRotated(mat, g, col)
    render.SetScissorRect(0, 0, 0, 0, false)
end

local C_XP_NIVEAU = Color(255, 195, 0, 180)
local function DrawProfile(ply)
    local g = GEO.profile
    drawMSnapped(mats.profile, X(g.x), Y(g.y), S(g.w), S(g.h))

    -- Le callback se dessine au-dessus du fond noir mais reste coupe dans le vrai trou.
    local cx, cy, cr = ArkHUD.GetPortraitRegion()
    local portraitHooks = hook.GetTable()["ArkHUD_DrawPortrait"]
    if isfunction(ArkHUD.DrawPortrait) or portraitHooks then
        -- 17/12 (FPS) : le portrait du HUD (cl_hud.lua) efface le masque et pose le sien. Le poser aussi ici le
        -- faisait dessiner deux fois par image pour rien.
        if portraitHooks or ArkHUD.DrawPortrait ~= ArkHUD.PortraitAutoMasque then ArkHUD.StencilCircle(cx, cy, cr) end
        if isfunction(ArkHUD.DrawPortrait) then
            local ok, err = pcall(ArkHUD.DrawPortrait, ply, cx, cy, cr)
            if not ok then ErrorNoHalt("[ARK - HUD] portrait : " .. tostring(err) .. "\n") end
        end
        if portraitHooks then hook.Run("ArkHUD_DrawPortrait", ply, cx, cy, cr) end
        ArkHUD.StencilEnd()
    end

    local b = GEO.levelAsset
    drawMSnapped(mats.level, X(b.x), Y(b.y), S(b.w), S(b.h))
    local xp = math.Clamp(ply:GetNWInt("CharacterXP", 0) / math.max(1, ply:GetNWInt("CharacterXPRequired", 100)), 0, 1)
    if xp > 0 then
        render.SetScissorRect(X(b.x), Y(b.y+b.h*(1-xp)), X(b.x+b.w), Y(b.y+b.h), true)
        drawMSnapped(mats.level, X(b.x), Y(b.y), S(b.w), S(b.h), C_XP_NIVEAU)
        render.SetScissorRect(0,0,0,0,false)
    end
    textCrisp(tostring(getLevel(ply)), "ArkHUD3_Level", X(GEO.levelText.x), Y(GEO.levelText.y), C_LEVEL, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawNameAndMail(ply)
    drawRotated(mats.nameLine, GEO.nameLine)

    local g = GEO.name
    pushRotation(X(g.px), Y(g.py), g.rot)
    textCrisp(getName(ply), "ArkHUD3_Name", X(GEO.nameLine.px), Y(g.y), C_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) -- centré sur la barre du dessous

    if hasMissive(ply) then
        -- L'enveloppe partage la rotation du nom : elle suit sa fin (bord droit
        -- dynamique + espacement Figma 7.92) et reste au meme niveau vertical.
        local m = GEO.missive
        surface.SetFont("ArkHUD3_Name")
        local tw = surface.GetTextSize(getName(ply))
        local mx = X(GEO.nameLine.px) + tw / 2 + S(7.92)
        drawMSnapped(mats.missive, mx, Y(m.y), S(m.w), S(m.h))
    end
    cam.PopModelMatrix()
end

local function DrawHealth(fraction, hp, maxHP, fantome, eclat, now)
    local g = GEO.health

    -- La meme forme Figma sert de piste noire puis de remplissage colore.
    drawRotated(mats.health, g, C_BLACK)
    DrawFantome(mats.health, g, fraction, fantome, eclat, C_FANTOME_PV)
    if fraction > 0 then
        local sx1 = math.floor(X(g.x - 4))
        local sy1 = math.floor(Y(g.y - 12))
        local sx2 = math.ceil(X(g.x + g.w * fraction + 4))
        local sy2 = math.ceil(Y(g.y + g.h + 12))
        render.SetScissorRect(sx1, sy1, sx2, sy2, true)
        drawRotated(mats.health, g, C_WHITE)
        render.SetScissorRect(0, 0, 0, 0, false)
    end

    drawRotated(mats.healthIcon, GEO.healthIcon)

    local t = GEO.healthText
    pushRotation(X(t.px), Y(t.py), t.rot)
    local current = jaugePV:Chiffre(hp, now)
    textCrisp(current, "ArkHUD3_HPCurrent", X(t.x), Y(t.y), C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    surface.SetFont("ArkHUD3_HPCurrent")
    local currentW = surface.GetTextSize(current)
    textCrisp(jaugePV:TexteMax(maxHP, "/"), "ArkHUD3_HPMax", X(t.x) + currentW, Y(t.y + 3), C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    cam.PopModelMatrix()
end

local function DrawChakra(fraction, chakra, maxChakra, fantome, eclat, now)
    local g = GEO.food

    -- Meme mecanique que la vie : piste noire puis remplissage bleu scissore.
    drawRotated(mats.food, g, C_BLACK)
    DrawFantome(mats.food, g, fraction, fantome, eclat, C_FANTOME_CHAKRA)
    if fraction > 0 then
        local sx1 = math.floor(X(g.x - 4))
        local sy1 = math.floor(Y(g.y - 12))
        local sx2 = math.ceil(X(g.x + g.w * fraction + 4))
        local sy2 = math.ceil(Y(g.y + g.h + 12))
        render.SetScissorRect(sx1, sy1, sx2, sy2, true)
        drawRotated(mats.food, g, C_WHITE)
        render.SetScissorRect(0, 0, 0, 0, false)
    end

    -- Refus faute de chakra : la barre clignote en rouge. Le pinceau rouge de
    -- la barre de vie, pose sur la forme du chakra : meme trait, sans
    -- nouvelle texture.
    local refus = ARK_HUD_JAUGES.Refus("chakra", RealTime())
    if refus > 0 then
        C_REFUS_CHAKRA.a = 235 * refus
        drawRotated(mats.health, g, C_REFUS_CHAKRA)
    end

    drawRotated(mats.chakraIcon, GEO.chakraIcon)

    local t = GEO.chakraText
    local couleur = C_TEXT
    if refus > 0 then
        C_TEXTE_REFUS.g = 212 - 170 * refus
        C_TEXTE_REFUS.b = 212 - 170 * refus
        couleur = C_TEXTE_REFUS
    end
    pushRotation(X(t.px), Y(t.py), t.rot)
    local current = jaugeChakra:Chiffre(chakra, now)
    textCrisp(current, "ArkHUD3_HPCurrent", X(t.x), Y(t.y), couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    surface.SetFont("ArkHUD3_HPCurrent")
    local currentW = surface.GetTextSize(current)
    textCrisp(jaugeChakra:TexteMax(maxChakra, "/"), "ArkHUD3_HPMax", X(t.x) + currentW, Y(t.y + 3), couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    cam.PopModelMatrix()
end

local C_FOOD = Color(228, 178, 69) -- E4B245 (maquette Figma)

local medicalIcon=Material("icon16/pill.png")
local function DrawFoodPct(fraction)
    drawRotated(Ark_MedicalDependent and Ark_MedicalDependent() and medicalIcon or mats.foodIcon, GEO.foodIcon, C_FOOD)

    local t = GEO.foodText
    pushRotation(X(t.px), Y(t.py), t.rot)
    textCrisp(tostring(math.Round(fraction * 100)) .. "%", "ArkHUD3_FoodPct", X(t.x), Y(t.y), C_FOOD, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    cam.PopModelMatrix()
end

-- ===== Slots passifs (3 ronds sous le panneau joueur, Figma frame hud) =====
-- Rotation 92.53 deja cuite dans les exports (bbox) : dessin droit aux X/Y Figma.
local PASSIVE = {
    { x = 316.00, y = 1016.81, s = 29.5, mini = true },
    { x = 348.81, y = 1011.00, s = 36.5 },
    { x = 388.48, y = 1012.05, s = 29.5, mini = true },
}
-- Roue des POTIONS (3 slots, touche E) : le dev serveur fournit une icone par
-- slot (1..3), chemin materiel ou nil pour vider.
ArkHUD.PassiveSlots = ArkHUD.PassiveSlots or {}

function ArkHUD.SetPotionSlot(i, materialPath)
    if materialPath and not file.Exists("materials/"..materialPath, "GAME")
        and file.Exists("materials/"..materialPath..".png", "GAME") then materialPath=materialPath..".png" end
    ArkHUD.PassiveSlots[i] = materialPath and Material(materialPath, "smooth noclamp") or nil
end
ArkHUD.SetPassiveSlot = ArkHUD.SetPotionSlot   -- ancien nom, conserve

-- Carrousel : E fait tourner la roue vers la gauche (droite -> principal -> gauche
-- -> repasse a droite par-dessous avec un creux d'echelle).
local passiveAnim = { offset = 0, from = 0, t0 = 0, dur = 0.32, active = false }

function ArkHUD.CyclePotions()
    if passiveAnim.active then return end
    passiveAnim.from = passiveAnim.offset
    passiveAnim.offset = (passiveAnim.offset + 1) % 3
    passiveAnim.t0 = CurTime()
    passiveAnim.active = true
end

ArkHUD.CyclePassives = ArkHUD.CyclePotions   -- ancien nom, conserve
concommand.Add("ark_hud_potion_next", function() ArkHUD.CyclePotions() end)
concommand.Add("ark_hud_passive_next", function() ArkHUD.CyclePotions() end)

-- Potion actuellement au centre de la roue (pour le dev serveur).
function ArkHUD.GetMainPotion()
    return ((1 + passiveAnim.offset) % 3) + 1
end
ArkHUD.GetMainPassive = ArkHUD.GetMainPotion   -- ancien nom, conserve

local function drawPassiveSlot(j, e)
    local posNew = ((j - 1 - passiveAnim.offset) % 3) + 1
    local posOld = ((j - 1 - passiveAnim.from) % 3) + 1
    local gN, gO = PASSIVE[posNew], PASSIVE[posOld]
    local cx = Lerp(e, gO.x + gO.s / 2, gN.x + gN.s / 2)
    local cy = Lerp(e, gO.y + gO.s / 2, gN.y + gN.s / 2)
    local sz = Lerp(e, gO.s, gN.s)
    if posOld == 1 and posNew == 3 and e < 1 then
        sz = sz * (1 - 0.35 * math.sin(math.pi * e)) -- passe par-dessous
    end

    -- Le PNG du slot a un centre noir opaque : il se dessine SOUS l'icone,
    -- sinon il la recouvre entierement.
    local ring = (sz > 33) and mats.passiveMain or mats.passiveMini
    drawMSnapped(ring, X(cx - sz / 2), Y(cy - sz / 2), S(sz), S(sz))

    local icon = ArkHUD.PassiveSlots[j]
    if icon and not icon:IsError() then
        local pcx, pcy, r = X(cx), Y(cy), S(sz * 0.42)
        ArkHUD.StencilCircle(pcx, pcy, r)
        drawM(icon, pcx - r, pcy - r, r * 2, r * 2)
        ArkHUD.StencilEnd()
    end
end

local function DrawPassives()
    local e = 1
    if passiveAnim.active then
        local t = math.Clamp((CurTime() - passiveAnim.t0) / passiveAnim.dur, 0, 1)
        if t >= 1 then passiveAnim.active = false end
        e = 1 - (1 - t) * (1 - t)
    end
    -- Celui qui repasse a droite d'abord (dessine dessous), puis les autres.
    for j = 1, 3 do
        local posOld = ((j - 1 - passiveAnim.from) % 3) + 1
        local posNew = ((j - 1 - passiveAnim.offset) % 3) + 1
        if posOld == 1 and posNew == 3 then drawPassiveSlot(j, e) end
    end
    for j = 1, 3 do
        local posOld = ((j - 1 - passiveAnim.from) % 3) + 1
        local posNew = ((j - 1 - passiveAnim.offset) % 3) + 1
        if not (posOld == 1 and posNew == 3) then drawPassiveSlot(j, e) end
    end
end

local C_RADIO_CUT = Color(200, 35, 35)
local C_CASQUE = Color(255, 255, 255, 164)

local function DrawVoiceAndMoney(ply)
    drawRotated(mats.voice, GEO.voice)
    drawRotated(mats.headset, GEO.headset, ArkHUD.RadioReceptionCut and C_RADIO_CUT or C_CASQUE)
    drawRotated(mats.microphone, GEO.microphone, isRadioCut(ply) and C_RADIO_CUT or nil)
    drawRotated(mats.moneyIcon, GEO.moneyIcon)

    local t = GEO.moneyText
    pushRotation(X(t.px), Y(t.py), t.rot)
    local money = ArkHUD.Demo and "1 000 00" or fmtMoney(getMoney(ply))
    textCrisp(money, "ArkHUD3_Money", X(t.x), Y(t.y), C_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    cam.PopModelMatrix()
end

local function DrawSkillIcon(icon, x, y, size)
    local cx, cy, cr = XS(x + size / 2), YS(y + size / 2), SS(size * 0.455)
    ArkHUD.StencilCircle(cx, cy, cr)
    drawMSnapped(icon, XS(x - 0.42), YS(y - 0.53), SS(size + 0.84), SS(size + 1.06))
    ArkHUD.StencilEnd()
end

-- ===== Jauges droite : double saut + course chakra (Figma X~1837-1840) =====
-- Icone + barre : piste "behind" pleine, remplissage "top" scissore par la charge.
-- Barre Figma : rect 51x4 stroke 4 -> PNG 54x8 centre sur le rect.
local GAUGES = {
    { icon = "gaugeJump", ix = 1840, iy = 477, iw = 50, ih = 53, bx = 1835.5, by = 533 },
    { icon = "gaugeDash", ix = 1838, iy = 563, iw = 50, ih = 30, bx = 1835.5, by = 596 },
}
local GAUGE_BW, GAUGE_BH = 54, 8
ArkHUD.JumpGauge, ArkHUD.DashGauge = nil, nil

-- Le dev serveur peut FIGER une valeur (affichage permanent) via ces setters.
function ArkHUD.SetJumpGauge(frac) ArkHUD.JumpGauge = tonumber(frac) end
function ArkHUD.SetDashGauge(frac) ArkHUD.DashGauge = tonumber(frac) end



-- COOLDOWN : la jauge apparait au declenchement, la barre se vide sur la duree,
-- puis tout disparait (fondu) = on peut refaire l'action.
local gaugeCD = { { active = false, t0 = 0, dur = 1 }, { active = false, t0 = 0, dur = 1 } }
local GAUGE_FADE = 0.4

local function startGaugeCD(i, dur)
    gaugeCD[i].dur = math.max(0.1, tonumber(dur) or 5)
    gaugeCD[i].t0 = CurTime()
    gaugeCD[i].active = true
end

-- API dev : ArkHUD.StartJumpCooldown(duree) / StartDashCooldown(duree),
-- ou net messages "Ark_JumpCD" / "Ark_DashCD" (float duree).
function ArkHUD.StartJumpCooldown(dur) startGaugeCD(1, dur) end
function ArkHUD.StartDashCooldown(dur) startGaugeCD(2, dur) end





-- Etat d'une jauge : fraction + alpha, ou nil = cachee.
local function gaugeState(i)
    local cd = gaugeCD[i]
    if cd.active then
        local t = CurTime() - cd.t0
        if t >= cd.dur + GAUGE_FADE then
            cd.active = false
        else
            local frac = math.Clamp(1 - t / cd.dur, 0, 1)
            local alpha = (t > cd.dur) and 255 * (1 - (t - cd.dur) / GAUGE_FADE) or 255
            return frac, alpha
        end
    end
    local manual
    if i == 1 then manual = ArkHUD.JumpGauge else manual = ArkHUD.DashGauge end
    if manual then return math.Clamp(manual, 0, 1), 255 end
    return nil
end

-- Ancrage bord DROIT + centre vertical, echelle des sorts.
-- (YQ de l'escouade est defini plus bas : version locale ici.)
local function XR(v) return ScrW() - (DESIGN_W - v) * scale * ZS() end
local function YR(v) return ScrH() / 2 + (v - DESIGN_H / 2) * scale * ZS() end

local function DrawGauges(ply)
    for i, g in ipairs(GAUGES) do
        local frac, alpha = gaugeState(i)
        if frac then
            -- 09/12 (FPS) : deux couleurs de travail au lieu de deux Color neuves par jauge et par image.
            local cw, ct = HUDC.jaugeCw, HUDC.jaugeCt
            if not cw then
                cw, ct = Color(255, 255, 255, 255), Color(255, 255, 255, 255)
                HUDC.jaugeCw, HUDC.jaugeCt = cw, ct
            end
            cw.a, ct.a = alpha, alpha * 0.24
            drawM(mats[g.icon], XR(g.ix), YR(g.iy), SS(g.iw), SS(g.ih), cw)
            local bx, by = XR(g.bx), YR(g.by)
            local bw, bh = SS(GAUGE_BW), SS(GAUGE_BH)
            drawM(mats.gaugeTrack, bx, by, bw, bh, ct)
            if frac > 0 then
                render.SetScissorRect(math.floor(bx), math.floor(by), math.ceil(bx + bw * frac), math.ceil(by + bh), true)
                drawM(mats.gaugeFill, bx, by, bw, bh, cw)
                render.SetScissorRect(0, 0, 0, 0, false)
            end
        end
    end
end

-- ===== Annonce du village (Figma "annonce") =====
-- Groupe (487,135) 947x128.19 centre sur le canvas. Titre JANSINA 40 (799,149.24),
-- auteur 24 espacement 29% (800,184.85), message 36 centre. Cloche : asset a fournir.
local ANN = {
    -- PNG x2 "Annonce village" (bande gradient + cloche integree) centre sur le groupe.
    band = { x = 485.25, y = 132.6, w = 950.5, h = 133 },
    title = { x = 799, y = 149.24 },
    sub = { x = 800, y = 184.85 },
    msgY = 219.57,
    fadeIn = 0.25, fadeOut = 0.6,
}
local annState = { author = nil, msg = "", endTime = 0 }

-- Le dev serveur appelle ArkHUD.ShowAnnouncement(auteur, message, dureeSecondes)
-- ou envoie le net message "Ark_Annonce" (string auteur, string message, float duree).
function ArkHUD.ShowAnnouncement(author, msg, duration)
    annState.author = tostring(author or "")
    annState.msg = string.upper(tostring(msg or ""))
    annState.t0 = CurTime()
    annState.endTime = CurTime() + (tonumber(duration) or 8)
end





-- Ancrage centre horizontal + haut d'ecran, echelle des sorts.
local function XA(v) return ScrW() / 2 + (v - DESIGN_W / 2) * scale * ZS() end
local function YA(v) return v * scale * ZS() end

local function DrawAnnouncement()
    if not annState.author then return end
    local now = CurTime()
    if now > annState.endTime + ANN.fadeOut then annState.author = nil return end

    local alpha = 255
    if now < annState.t0 + ANN.fadeIn then
        alpha = 255 * (now - annState.t0) / ANN.fadeIn
    elseif now > annState.endTime then
        alpha = 255 * (1 - (now - annState.endTime) / ANN.fadeOut)
    end

    local cw = Color(255, 255, 255, alpha)
    drawM(mats.annBand, XA(ANN.band.x), YA(ANN.band.y), SS(ANN.band.w), SS(ANN.band.h), cw)
    draw.SimpleText("ANNONCE DU VILLAGE", "ArkHUD3_AnnTitle", XA(ANN.title.x), YA(ANN.title.y), cw, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    -- Auteur : espacement 29% caractere par caractere.
    surface.SetFont("ArkHUD3_AnnSub")
    local sx = XA(ANN.sub.x)
    for _, code in utf8.codes(annState.author) do
        local ch = utf8.char(code)
        draw.SimpleText(ch, "ArkHUD3_AnnSub", sx, YA(ANN.sub.y), cw, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        sx = sx + surface.GetTextSize(ch) + SS(24 * 0.29)
    end
    draw.SimpleText("\"" .. annState.msg .. "\"", "ArkHUD3_AnnMsg", ScrW() / 2, YA(ANN.msgY), cw, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

-- ===== Escouade (Figma "squad") =====
-- Titre JANSINA 48 a (59,398), sous-titre 24 espacement 24% a (59,440).
-- 5 lignes max : ring (32, 457 + i*67) 76.65x67.04 (variante "bottom" 89.5 pour la
-- derniere), nom JANSINA 16 a (114, ligne+22), barre de vie 177.02x23.09 a (114, ligne+35).
-- Groupe deplace en (15,75) par l'user (delta -17/-323 sur tout le bloc).
local SQUAD = {
    title = { x = 42, y = 75 },
    sub = { x = 42, y = 117 },
    row0 = 134, step = 67,
    ring = { x = 15, w = 76.65, h = 67.04, hBottom = 89.5 },
    circle = { cx = 47.25, cy = 43.04, r = 21.5 }, -- disque du PNG (fit moindres carres)
    -- dy remontes de 5 : les metriques de boite texte Figma ne correspondent pas
    -- aux cellules GMod (verifie par mesure croisee zoom Figma vs capture).
    name = { x = 97, dy = 17 },
    bar = { x = 97, dy = 30, w = 177.02, h = 23.09 },
    max = 5,
}

-- Ancrage gauche + centre vertical, echelle des sorts (mesures Figma exactes).
local function XQ(v) return v * scale * ZS() end
local function YQ(v) return ScrH() / 2 + (v - DESIGN_H / 2) * scale * ZS() end

-- Le dev serveur appelle ArkHUD.SetSquad(nomEscouade, { {name=..., hp=0..1}, ... })
-- / ArkHUD.ClearSquad(), ou envoie le net message "Ark_Squad"
-- (string nom, uint8 count, puis par membre : string nom + float hp).
-- isLeader : le joueur LOCAL est-il le chef (droits kick/up/inviter). Defaut true.
function ArkHUD.SetSquad(squadName, members, isLeader)
    ArkHUD.Squad = { name = tostring(squadName or ""), members = members or {}, leader = isLeader ~= false }
end

function ArkHUD.ClearSquad()
    ArkHUD.Squad = nil
end





-- Sous-titre Figma : letter-spacing 24% -> dessin caractere par caractere.
-- 17/12 (FPS) : lettres et largeurs relevées une fois par texte (HUDC.lettres, oublié quand BuildFonts refait les
-- polices) ; avant, chaque lettre était redécoupée et mesurée deux fois par image. Mêmes positions, au calcul près.
local function textSpaced(text, font, x, y, col, spacing)
    surface.SetFont(font)
    local e = HUDC.lettres
    if not e or e.text ~= text or e.font ~= font then
        e = { text = text, font = font, ch = {}, w = {}, n = 0 }
        for _, code in utf8.codes(text) do
            local ch = utf8.char(code)
            e.n = e.n + 1
            e.ch[e.n], e.w[e.n] = ch, (surface.GetTextSize(ch))
        end
        HUDC.lettres = e
    end
    surface.SetTextColor(col.r, col.g, col.b, col.a)
    local cx, cy = x, math.ceil(y)
    for i = 1, e.n do
        if e.ch[i] ~= " " then
            surface.SetTextPos(math.ceil(cx), cy)
            surface.DrawText(e.ch[i])
        end
        cx = cx + e.w[i] + spacing
    end
end

-- Ombre portee Figma (0,4, blur 4, noir 44%) approximee par un decalage doux.
HUDC.ombre = Color(0, 0, 0, 112)
local function textDrop(text, font, x, y, col, ax, ay)
    draw.SimpleText(text, font, x, y + SS(2), HUDC.ombre, ax, ay)
    draw.SimpleText(text, font, x, y, col, ax, ay)
end

function ArkHUD.GetSquadPortraitRegion(i)
    local rowY = SQUAD.row0 + (i - 1) * SQUAD.step
    return XQ(SQUAD.ring.x + SQUAD.circle.cx), YQ(rowY + SQUAD.circle.cy), SS(SQUAD.circle.r)
end

local function DrawSquad()
    local squad = ArkHUD.Squad
    if not squad and ArkHUD.Demo then
        squad = { name = "de Feitan Fuma", members = {
            { name = "Wess Wes", hp = 1 }, { name = "Wess Wes", hp = 1 },
            { name = "Wess Wes", hp = 1 }, { name = "Wess Wes", hp = 1 },
            { name = "Wess Wes", hp = 1 },
        } }
    end
    if not squad or #squad.members == 0 then return end

    textDrop("Escouade", "ArkHUD3_SquadTitle", XQ(SQUAD.title.x), YQ(SQUAD.title.y), C_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    -- LIEN TELEPATHIQUE : la resistance partagee, a droite du titre, sur sa
    -- ligne de base. Elle vient de cl_hud_liaisons (H.Squad.resist) et n'existe
    -- qu'en telepathie. Pas d'allocation : deux mesures de texte et un format.
    if squad.resist then
        surface.SetFont("ArkHUD3_SquadTitle")
        local tw, th = surface.GetTextSize("Escouade")
        textDrop(string.format("%d%% résistance", squad.resist), "ArkHUD3_SquadSub",
            XQ(SQUAD.title.x) + tw + SS(14), YQ(SQUAD.title.y) + th - SS(8),
            C_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end

    surface.SetFont("ArkHUD3_SquadSub")
    textSpaced(squad.name, "ArkHUD3_SquadSub", XQ(SQUAD.sub.x), YQ(SQUAD.sub.y), C_WHITE, SS(24 * 0.24))

    local count = math.min(#squad.members, SQUAD.max)
    local autresPortraits = hook.GetTable()["ArkHUD_DrawSquadPortrait"]
    for i = 1, count do
        local m = squad.members[i]
        local rowY = SQUAD.row0 + (i - 1) * SQUAD.step

        -- Le PNG du ring contient deja le disque noir rempli : on ne dessine RIEN
        -- en dessous (un disque ajoute depassait, decalage vu par l'user).
        -- Le stencil ne sert qu'au portrait du dev.
        local cx, cy, cr = ArkHUD.GetSquadPortraitRegion(i)
        local ringMat = (i == count) and mats.squadProfileBot or mats.squadProfile
        local ringH = (i == count) and SQUAD.ring.hBottom or SQUAD.ring.h
        drawMSnapped(ringMat, XQ(SQUAD.ring.x), YQ(rowY), SS(SQUAD.ring.w), SS(ringH))
        -- 17/12 (FPS) : PortraitEscouade (cl_hud_liaisons.lua) pose son propre masque ; celui d'ici ne sert plus
        -- qu'aux portraits ajoutés par crochet.
        if ArkHUD.PortraitEscouade then ArkHUD.PortraitEscouade(m, cx, cy, cr) end
        if autresPortraits then
            ArkHUD.StencilCircle(cx, cy, cr)
            hook.Run("ArkHUD_DrawSquadPortrait", i, m, cx, cy, cr)
            ArkHUD.StencilEnd()
        end

        textDrop(m.name or "", "ArkHUD3_SquadName", XQ(SQUAD.name.x), YQ(rowY + SQUAD.name.dy), C_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        -- Piste noire en fond (meme forme teintee noir), rouge scissore par les HP.
        local hp = math.Clamp(tonumber(m.hp) or 1, 0, 1)
        local bx, by = XQ(SQUAD.bar.x), YQ(rowY + SQUAD.bar.dy)
        local bw, bh = SS(SQUAD.bar.w), SS(SQUAD.bar.h)
        drawM(mats.squadBar, bx, by, bw, bh, C_BLACK)
        if hp > 0 then
            render.SetScissorRect(math.floor(bx), math.floor(by - SS(2)), math.ceil(bx + bw * hp), math.ceil(by + bh + SS(2)), true)
            drawM(mats.squadBar, bx, by, bw, bh)
            render.SetScissorRect(0, 0, 0, 0, false)
        end
    end
end

-- ===== Menu d'escouade (Derma, Figma groupe (675,195) 617x666) =====
-- Coords locales au panneau (origine Figma 675,195). Assets x2, marges cuites.
local SQM = {
    w = 617, h = 666,
    bg = { x = -17.25, y = -17, w = 651.5, h = 700 },
    close = { x = 570, y = 16, w = 30, h = 30 },
    count = { x = 541.14, y = 90.48 },
    rowX = 38.62, rowW = 550.42, rowH = 46.47, row0 = 135.6, rowStep = 73.47,
    nameDX = 48, nameDY = 9,
    kick = { dx = 487.6, dy = 9, w = 34, h = 24 },
    up = { dx = 524.4, dy = 9.4, w = 15, h = 24 },
    volText = { x = 90, y = 496 }, -- decale a droite de l'icone muet cuite dans le fond
    -- Plage du curseur mesuree dans Figma : X 697 -> 1250 (canvas), centre a +11.44.
    track = { x0 = 33.4, x1 = 586.4, y = 530 },
    btnQuit = { x = 51.44, y = 574.44, w = 241.2, h = 51.6 },
    btnInv = { x = 328.62, y = 574.43, w = 241.2, h = 51.6 },
}
local C_BEIGE = Color(198, 190, 175)
local radioVol = CreateClientConVar("ark_hud_radio_volume", "100", true, false, "Volume de la radio d'escouade", 0, 100)
local menuScale = CreateClientConVar("ark_hud_scale_menu", "0.85", true, false, "Echelle du menu d'escouade", 0.5, 1.5)
local squadMenu

-- Toute action part en hook clientside + net "Ark_SquadAction" (string action, uint8 index)
-- si le serveur l'a enregistre. Actions : "leave", "invite", "kick", "promote".
local function sqAction(action, idx)
    if ArkHUD.SquadAction then ArkHUD.SquadAction(action, idx) end
end

function ArkHUD.CloseSquadMenu()
    if IsValid(squadMenu) then squadMenu:Remove() end
    squadMenu = nil
end

function ArkHUD.OpenSquadMenu()
    if ARK_MENU and ARK_MENU.Locked and IsValid(ARK_MENU.Current) then return end
    ArkHUD.CloseSquadMenu()
    local k = scale * ZS() * math.Clamp(menuScale:GetFloat(), 0.5, 1.5)
    local function L(v) return math.Round(v * k) end

    local squad = ArkHUD.Squad
    if not squad and ArkHUD.Demo then
        squad = { name = "de Feitan Fuma", leader = true, members = {
            { name = "Wess Wes" }, { name = "Wess Wes" }, { name = "Wess Wes" }, { name = "" },
        } }
    end
    local isLeader = not squad or (squad.leader ~= false and not squad.telepathy)

    local f = vgui.Create("DPanel")
    squadMenu = f
    ArkHUD.SquadMenu = f
    if ARK_MENU then ARK_MENU:Set(f) end
    f:SetSize(L(SQM.w), L(SQM.h))
    f:Center()
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    -- Anim d'ouverture : fondu + petite montee.
    do
        local px, py = f:GetPos()
        f:SetPos(px, py + L(22))
        f:MoveTo(px, py, 0.18, 0, 0.6)
        f:SetAlpha(0)
        f:AlphaTo(255, 0.18, 0)
    end
    f.spin = 0
    f.Paint = function(_, w, h)
        -- Les bords dechires du fond depassent de la boite : ne pas les clipper.
        DisableClipping(true)
        drawM(mats.sqmBG, L(SQM.bg.x), L(SQM.bg.y), L(SQM.bg.w), L(SQM.bg.h))
        DisableClipping(false)
        local n = squad and #squad.members or 0
        draw.SimpleText(n .. "/5", "ArkHUD3_MenuCount", L(SQM.count.x), L(SQM.count.y), C_BEIGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local mx, my = f:CursorPos()
        for i = 1, 5 do
            local ry = L(SQM.row0 + (i - 1) * SQM.rowStep)
            local mbr = squad and squad.members[i]
            local mat = (not mbr) and mats.sqmEmpty or (i == 1 and mats.sqmChef or mats.sqmMember)
            -- Ligne survolee : elle se souleve legerement.
            local hovered = mbr and mx >= L(SQM.rowX) and mx <= L(SQM.rowX + SQM.rowW) and my >= ry and my <= ry + L(SQM.rowH)
            local lift = hovered and -L(2.5) or 0
            drawM(mat, L(SQM.rowX - 3), ry - L(3.3) + lift, L(556.5), L(53))
            if mbr and (mbr.name or "") ~= "" then
                local nx,ny=f:LocalToScreen(L(SQM.rowX+SQM.nameDX),ry+lift)
                render.SetScissorRect(nx,ny,nx+L(260),ny+L(SQM.rowH),true)
                draw.SimpleText(mbr.name, "ArkHUD3_MenuName", L(SQM.rowX + SQM.nameDX), ry + L(SQM.nameDY) + lift, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                render.SetScissorRect(0,0,0,0,false)
            end
        end
        draw.SimpleText("Volume radio", "ArkHUD3_MenuVol", L(SQM.volText.x), L(SQM.volText.y), C_BEIGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        -- Curseur du slider : shuriken qui TOURNE pendant le glissement.
        local vol = radioVol:GetFloat() / 100
        local cx = L(SQM.track.x0 + (SQM.track.x1 - SQM.track.x0) * vol)
        local cy = L(SQM.track.y)
        surface.SetMaterial(mats.sqmCursor)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRectRotated(cx, cy, L(28), L(30), -f.spin)
    end

    -- Hover anime : facteur 0->1 lisse + curseur main. S'enfonce au clic.
    local function hoverLerp(self)
        self.hf = Lerp(math.min(FrameTime() * 12, 1), self.hf or 0, self:IsHovered() and 1 or 0)
        return self:IsDown() and -0.6 or self.hf
    end

    local function mkBtn(x, y, w, h, paint, click)
        local b = vgui.Create("DButton", f)
        b:SetPos(L(x), L(y))
        b:SetSize(L(w), L(h))
        b:SetText("")
        b:SetCursor("hand")
        b.Paint = paint
        b.DoClick = click
        return b
    end

    -- X ferme
    mkBtn(SQM.close.x, SQM.close.y, SQM.close.w, SQM.close.h, function(self, w, h)
        local e = 1 + 0.2 * hoverLerp(self)
        local iw, ih = L(20) * e, L(19.5) * e
        drawM(mats.sqmExit, w / 2 - iw / 2, h / 2 - ih / 2, iw, ih)
    end, function() ArkHUD.CloseSquadMenu() end)

    -- Quitter
    mkBtn(SQM.btnQuit.x, SQM.btnQuit.y, SQM.btnQuit.w, SQM.btnQuit.h, function(self, w, h)
        local e = 1 + 0.05 * hoverLerp(self)
        local bw, bh = L(254) * e, L(63) * e
        DisableClipping(true)
        drawM(mats.sqmLeave, -L(6.4) - (bw - L(254)) / 2, -L(5.7) - (bh - L(63)) / 2, bw, bh)
        DisableClipping(false)
        draw.SimpleText(squad and squad.telepathy and "Lien actif" or (squad and squad.leader and "Dissoudre" or "Quitter"), "ArkHUD3_MenuBtn", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end, function()
        if squad and squad.telepathy then return end
        sqAction("leave")
        ArkHUD.CloseSquadMenu()
    end)

    -- Inviter (texte dessine)
    -- Inviter : reserve au chef (grise sinon).
    mkBtn(SQM.btnInv.x, SQM.btnInv.y, SQM.btnInv.w, SQM.btnInv.h, function(self, w, h)
        local e = isLeader and (1 + 0.05 * hoverLerp(self)) or 1
        local a = isLeader and 255 or 90
        local bw, bh = L(254) * e, L(63) * e
        DisableClipping(true)
        drawM(mats.sqmInvite, -L(6.4) - (bw - L(254)) / 2, -L(5.7) - (bh - L(63)) / 2, bw, bh, Color(255, 255, 255, a))
        DisableClipping(false)
        draw.SimpleText("Inviter", "ArkHUD3_MenuBtn", w / 2, h / 2, Color(255, 255, 255, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end, function()
        if isLeader then sqAction("invite") end
    end)

    -- Kick / promotion par ligne occupee (sauf le chef) : reserves au chef.
    if squad and isLeader then
        for i = 2, math.min(#squad.members, 5) do
            local ry = SQM.row0 + (i - 1) * SQM.rowStep
            mkBtn(SQM.rowX + SQM.kick.dx, ry + SQM.kick.dy, SQM.kick.w, SQM.kick.h, function(self, w, h)
                local e = 1 + 0.18 * hoverLerp(self)
                DisableClipping(true)
                drawM(mats.sqmKick, w / 2 - w * e / 2, h / 2 - h * e / 2, w * e, h * e)
                DisableClipping(false)
            end, function() ArkHUD.SquadAction("kick", nil, squad.members[i].ply) end)
            mkBtn(SQM.rowX+SQM.up.dx, ry+SQM.up.dy, SQM.up.w, SQM.up.h, function(self,w,h)
                drawM(mats.sqmUp, 0, 0, w, h)
            end, function() ArkHUD.SquadAction("promote", nil, squad.members[i].ply) end)


        end
    end

    -- Un clic sur le nom conserve le réglage de voix par joueur.
    for i, member in ipairs(squad and squad.members or {}) do
        local target = member.ply
        if IsValid(target) and target ~= LocalPlayer() then
            mkBtn(SQM.rowX+SQM.nameDX, SQM.row0+(i-1)*SQM.rowStep,
                260, SQM.rowH, function() end, function() ArkHUD.OpenMemberVolume(target, member.name) end)
            local ry=SQM.row0+(i-1)*SQM.rowStep
            for j=1,2 do
                local direction=j==1 and -1 or 1
                local control=mkBtn(SQM.rowX+355+(j-1)*88,ry+7,28,32,function(self,w,h)
                    surface.SetDrawColor(self:IsHovered() and C_BEIGE or Color(32,30,25))
                    surface.DrawRect(0,0,w,h)
                    draw.SimpleText(direction<0 and "−" or "+","ArkHUD3_SquadName",w/2,h/2,self:IsHovered() and C_BLACK or C_WHITE,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
                end,function()
                    if IsValid(target) and ARK_SQUAD_VOICE then
                        ARK_SQUAD_VOICE.Set(target,math.Clamp(ARK_SQUAD_VOICE.Get(target)+direction*.1,0,1))
                    end
                end)
                control:SetTooltip("Volume de "..member.name)
            end
            mkBtn(SQM.rowX+385,ry+7,56,32,function(_,w,h)
                local value=IsValid(target) and ARK_SQUAD_VOICE and ARK_SQUAD_VOICE.Get(target) or 1
                draw.SimpleText(math.Round(value*100).."%","ArkHUD3_SquadName",w/2,h/2,C_BLACK,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            end,function() ArkHUD.OpenMemberVolume(target,member.name) end)
        end
    end

    -- Slider volume : zone cliquable/draggable sur la piste.
    local sl = vgui.Create("DButton", f)
    sl:SetPos(L(SQM.track.x0 - 12), L(SQM.track.y - 14))
    sl:SetSize(L(SQM.track.x1 - SQM.track.x0 + 24), L(28))
    sl:SetText("")
    sl.Paint = nil
    local function applyVol(px)
        local frac = math.Clamp((px - L(12)) / (L(SQM.track.x1 - SQM.track.x0)), 0, 1)
        local old = radioVol:GetFloat() / 100
        if math.Round(frac*100) == math.Round(old*100) then return end
        f.spin = f.spin + (frac - old) * 1080 -- le shuriken tourne avec le mouvement
        RunConsoleCommand("ark_hud_radio_volume", tostring(math.Round(frac * 100)))
        hook.Run("ArkHUD_RadioVolume", frac)
    end
    sl.OnMousePressed = function(self, mc)
        if mc == MOUSE_LEFT then
            self.dragging = true
            self:MouseCapture(true)
            applyVol(select(1, self:CursorPos()))
        end
    end
    sl.OnMouseReleased = function(self)
        self.dragging = false
        self:MouseCapture(false)
    end
    sl.Think = function(self)
        if self.dragging then applyVol(select(1, self:CursorPos())) end
    end
end

concommand.Add("ark_hud_squadmenu", function()
    if IsValid(squadMenu) then ArkHUD.CloseSquadMenu() else ArkHUD.OpenSquadMenu() end
end)

local wrapCache, wrapCount = {}, 0
-- 19/12 (FPS) : wrapGen change a chaque vidage du cache ; un appelant qui garde les lignes chez lui
-- (annonces) les redemande alors, comme il aurait recalcule ici.
local wrapGen = 0
local function wrapText(text, font, maxW)
    local key = font..":"..maxW..":"..tostring(text)
    if wrapCache[key] then return wrapCache[key] end
    surface.SetFont(font)
    local lines, cur = {}, ""
    for word in string.gmatch(tostring(text), "%S+") do
        local trial = cur == "" and word or (cur .. " " .. word)
        if surface.GetTextSize(trial) > maxW and cur ~= "" then
            lines[#lines + 1] = cur
            cur = word
        else
            cur = trial
        end
    end
    if cur ~= "" then lines[#lines + 1] = cur end
    if wrapCount >= 128 then wrapCache, wrapCount, wrapGen = {}, 0, wrapGen + 1 end
    wrapCache[key], wrapCount = lines, wrapCount + 1
    return lines
end

-- ===== Menu des binds (Derma, Figma frame "binds", menu 923x842) =====
-- Deux colonnes aérées, recherche et sauvegarde explicite des touches.
local BM = {
    w = 923, h = 842,
    bg = { x = -19.75, y = -16.5, w = 962.5, h = 875 },
    close = { x = 848, y = 8, w = 36, h = 36 },
    -- Colonnes (locales, origine menu (510,134) dans la frame Figma).
    labelX = { 45, 485 }, keyX = { 340, 780 },
    row0 = 220, rowStep = 88, labelW = 270,
    area = { y = 220, h = 484 },
    key = { w = 88, h = 48 },
    track = { x = 904, y = 220, w = 12, h = 484 }, -- collee au bord droit, degage la colonne 3
    save = { x = 257, y = 740, w = 409.38, h = 62 },
}
ArkHUD.Binds = {}

-- Le dev enregistre ses actions : ArkHUD.RegisterBind("menu_perso", "Ouvrir le menu personnage", KEY_F2).
-- La touche est stockee dans la convar ark_bind_<id> ; a l'appui : hook "ArkHUD_Bind" (id).
function ArkHUD.RegisterBind(id, label, defaultKey)
    for _, b in ipairs(ArkHUD.Binds) do
        if b.id == id then return end
    end
    table.insert(ArkHUD.Binds, {
        id = id, label = tostring(label or id),
        cv = CreateClientConVar("ark_bind_" .. id, tostring(defaultKey or 0), true, false, label or id, 0, 200),
    })
end

function ArkHUD.GetBindKey(id)
    for _, b in ipairs(ArkHUD.Binds) do
        if b.id == id then return b.cv:GetInt() end
    end
    return 0
end

local bindMenu
local BIND_GOLD = Color(255,195,0)
local BIND_RED  = Color(214,76,76)
local function bindSound(kind)
    local path = "arkaia/inventaire/ark_inv_" .. kind .. ".wav"
    local ply = LocalPlayer()
    if sound and sound.Play and IsValid(ply) and file.Exists("sound/"..path, "GAME") then
        sound.Play(path, ply:GetPos(), 0, 100, 0.22)
    else
        surface.PlaySound("buttons/lightswitch2.wav")
    end
end
local bindLabels = {
    character_menu="Personnage", combat_menu="Menu jutsu", camera_switch="Caméra",
    cinema_mode="Mode cinéma", inventory_toggle="Inventaire", hdv_toggle="Hôtel des ventes",
    ost_menu="Musique", voice_mode_switch="Mode vocal", squad_menu="Escouade",
    keybindings_menu="Raccourcis", missive_menu="Missives", staff_menu="Menu staff",
    toggle_combat_mode="Mode combat", police_cuffs="Menottes", combat_switch_bar="Changer de deck",
    toshi_garde="Parade", toggle_kenjutsu="Kenjutsu",
    sword_special="Coup spécial", toggle_boutique="Boutique", radio_mute_reception="Radio : réception",
    radio_mute_emission="Radio : émission", anim_stop="Arrêter l’animation",
    emote_menu="Animations", emote_stop="Arrêter l’emote", carry_drop="Déposer la personne",
    pupille_special="Action de pupille", clone_return="Retour au clone",
    aburame_marquer="Insecte espion : marquer",
    aburame_purger="Kikaichu : arracher / rappeler",
}
local function bindSearchText(value)
    local text = string.lower(tostring(value or ""))
    for from, to in pairs({["é"]="e",["è"]="e",["ê"]="e",["É"]="e",["à"]="a",["â"]="a",["ô"]="o",["î"]="i",["ç"]="c"}) do
        text = string.gsub(text, from, to)
    end
    return text
end

function ArkHUD.CloseBindMenu()
    if IsValid(bindMenu) then bindSound("close"); bindMenu:Remove() end
    bindMenu = nil
end

function ArkHUD.OpenBindMenu()
    if ARK_MENU and ARK_MENU.Locked and IsValid(ARK_MENU.Current) then return end
    ArkHUD.CloseBindMenu()
    -- La maquette binds fait 78% de la hauteur ecran : facteur 0.75 pour rester sobre.
    local k = scale * ZS() * math.Clamp(menuScale:GetFloat(), 0.5, 1.5) * 0.75
    local function L(v) return math.Round(v * k) end

    -- Entrees : celles du dev, sinon 24 exemples (visu maquette).
    local binds = ArkHUD.GetGameBinds and ArkHUD.GetGameBinds() or ArkHUD.Binds
    if #binds == 0 and ArkHUD.Demo then
        binds = {}
        for i = 1, 24 do
            binds[i] = { id = "demo" .. i, label = "Ouvrir le menu personnage", demoKey = (i == 1) and KEY_F2 or 0 }
        end
    end

    -- EditablePanel est nécessaire pour le focus des DTextEntry enfants.
    local f = vgui.Create("EditablePanel")
    bindMenu = f
    ArkHUD.BindMenu = f
    if ARK_MENU then ARK_MENU:Set(f) end
    f:SetSize(L(BM.w), L(BM.h))
    f:Center()
    f:MakePopup()
    f:SetKeyboardInputEnabled(true)
    bindSound("open")
    do
        local px, py = f:GetPos()
        f:SetPos(px, py + L(22))
        f:MoveTo(px, py, 0.18, 0, 0.6)
        f:SetAlpha(0)
        f:AlphaTo(255, 0.18, 0)
    end

    local visible = {}
    for i,b in ipairs(binds) do
        b.shortLabel = bindLabels[b.id] or b.label
        b.searchText = bindSearchText(b.label.." "..b.shortLabel)
        visible[i] = i
    end
    local rows = math.ceil(#visible / 2)
    local maxScroll = math.max(0, rows * BM.rowStep - BM.area.h)
    f.scroll = 0
    f.listening = nil -- index du bind en attente d'une touche

    -- ===== Doublons de touches =====
    -- Deux actions ne partagent une touche QUE si elles ont ete concues pour :
    -- meme touche PAR DEFAUT (E : pupille, coup special, retour au clone ;
    -- G : lacher, kunai -- des actions exclusives par contexte). Tout autre
    -- partage est un conflit : la touche est REFUSEE a l'affectation, et la
    -- case comme le libelle des deux actions passent en rouge.
    -- `conflictWith[i]` = index de l'action qui tient deja la touche de i.
    -- Recalcule a chaque changement, jamais dans un Paint.
    local function effectiveCode(b) return b.pending or (b.get and b.get()) or 0 end
    local function compatible(a, b)
        return (a.defaultCode or 0) ~= 0 and a.defaultCode == b.defaultCode
    end
    f.conflictWith = {}
    function f:RecomputeConflicts()
        local cw = self.conflictWith
        for i = 1, #binds do cw[i] = nil end
        for i = 1, #binds do
            local code = effectiveCode(binds[i])
            if code ~= 0 then
                for j = i + 1, #binds do
                    if effectiveCode(binds[j]) == code and not compatible(binds[i], binds[j]) then
                        cw[i] = cw[i] or j
                        cw[j] = cw[j] or i
                    end
                end
            end
        end
    end
    -- Qui tient deja `code`, hors l'action `except` et ses compagnes de touche ?
    function f:FindHolder(code, except)
        if code == 0 then return nil end
        for j, other in ipairs(binds) do
            if j ~= except and effectiveCode(other) == code and not compatible(binds[except], other) then
                return j
            end
        end
        return nil
    end
    local function inConflict(i)
        return f.conflictWith[i] ~= nil or (binds[i].refusedUntil or 0) > CurTime()
    end

    local function hoverLerp(self)
        self.hf = Lerp(math.min(FrameTime() * 12, 1), self.hf or 0, self:IsHovered() and 1 or 0)
        return self:IsDown() and -0.6 or self.hf
    end

    f.Paint = function(_, w, h)
        DisableClipping(true)
        drawM(mats.bindBG, L(BM.bg.x), L(BM.bg.y), L(BM.bg.w), L(BM.bg.h))
        DisableClipping(false)
        -- Scrollbar : piste + pouce proportionnel.
        drawM(mats.bindTrack, L(BM.track.x), L(BM.track.y), L(BM.track.w), L(BM.track.h))
        if maxScroll > 0 then
            local th = math.max(60, BM.track.h * (BM.area.h / (rows * BM.rowStep)))
            local ty = BM.track.y + (BM.track.h - th) * (f.scroll / maxScroll)
            drawM(mats.bindThumb, L(BM.track.x - 1.5), L(ty), L(10.5), L(th))
        else
            drawM(mats.bindThumb, L(BM.track.x - 1.5), L(BM.track.y), L(10.5), L(BM.track.h * 0.8))
        end
    end

    f.OnMouseWheeled = function(_, delta)
        f.scroll = math.Clamp(f.scroll - delta * 60, 0, maxScroll)
        f:RebuildRows()
    end

    -- Zone scrollable : libelles peints, cases = boutons repositionnes.
    local area = vgui.Create("DPanel", f)
    area:SetPos(L(30), L(BM.area.y))
    area:SetSize(L(BM.track.x - 34), L(BM.area.h))
    area.Paint = function(_, w, h)
        for i, index in ipairs(visible) do
            local b = binds[index]
            local row = math.floor((i - 1) / 2)
            local col = (i - 1) % 2 + 1
            local ly = row * BM.rowStep - f.scroll
            if ly > -BM.rowStep and ly < BM.area.h then
                local lines = wrapText(b.shortLabel, "ArkHUD3_BindLabel", L(BM.labelW))
                local labelCol = inConflict(index) and BIND_RED or C_BEIGE
                for li = 1, math.min(#lines, 2) do
                    draw.SimpleText(lines[li], "ArkHUD3_BindLabel", L(BM.labelX[col] - 30), L(ly + (li - 1) * 34.5), labelCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                end
            end
        end
    end
    area.OnMouseWheeled = f.OnMouseWheeled

    local keyBtns = {}
    f.filteredPositions = {}
    for i in ipairs(binds) do f.filteredPositions[i] = i end
    function f:RebuildRows()
        for i, btn in ipairs(keyBtns) do
            local position = self.filteredPositions[i]
            btn:SetVisible(position ~= nil)
            if position then
            local row = math.floor((position - 1) / 2)
            local col = (position - 1) % 2 + 1
            local ly = row * BM.rowStep - f.scroll + 11
            btn:SetPos(L(BM.keyX[col] - 30), L(ly))
            btn:SetVisible(ly >= 0 and ly + BM.key.h <= BM.area.h)
            end
        end
    end

    local function keyName(code)
        if not code or code <= 0 then return "" end
        local name = string.upper(input.GetKeyName(code) or "?")
        return name:gsub("MOUSE", "S."):gsub("MWHEELUP", "M.+"):gsub("MWHEELDOWN", "M.-"):gsub("LSHIFT", "MAJ G"):gsub("LALT", "ALT G"):gsub("LCONTROL", "CTRL G")
    end

    for i, b in ipairs(binds) do
        local btn = vgui.Create("DButton", area)
        btn:SetSize(L(BM.key.w), L(BM.key.h))
        btn:SetText("")
        btn:SetCursor("hand")
        btn.Paint = function(self, w, h)
            local e = 1 + 0.12 * hoverLerp(self)
            -- En ecoute : la case pulse.
            if f.listening == i then e = e + 0.06 * math.sin(CurTime() * 9) end
            local cw, ch = L(98) * e, L(61.5) * e
            local conflict = inConflict(i)
            DisableClipping(true)
            drawM(mats.bindCase, w / 2 - cw / 2, h / 2 - ch / 2, cw, ch)
            if conflict then
                surface.SetDrawColor(BIND_RED)
                surface.DrawOutlinedRect(w / 2 - cw / 2, h / 2 - ch / 2, cw, ch, 2)
            end
            DisableClipping(false)
            local code = b.pending or (b.get and b.get()) or 0
            local txt = (f.listening == i) and "..." or keyName(code)
            draw.SimpleText(txt, "ArkHUD3_BindKey", w / 2, h / 2, conflict and BIND_RED or color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        btn.DoClick = function()
            bindSound("select")
            f.SearchEntry:KillFocus()
            f.listening = (f.listening ~= i) and i or nil
            f.heldKeys = {}
            for code=1,160 do f.heldKeys[code] = input.IsButtonDown(code) end
        end
        btn:SetTooltip(b.label.."\nClic droit : touche par défaut. Retour arrière : aucune touche.")
        btn.DoRightClick = function() bindSound("toggle"); f.listening=nil; b.pending = b.defaultCode or 0; f:RecomputeConflicts() end
        keyBtns[i] = btn
    end
    local search = vgui.Create("DTextEntry", f)
    f.SearchEntry = search
    search:SetPos(L(45), L(136))
    search:SetSize(L(823), L(54))
    search:SetFont("ArkHUD3_BindLabel")
    search:SetUpdateOnType(true)
    search:SetText("")
    search.Paint = function(self,w,h)
        surface.SetDrawColor(23,22,19,245); surface.DrawRect(0,0,w,h)
        surface.SetDrawColor(self:HasFocus() and BIND_GOLD or C_BEIGE)
        surface.DrawOutlinedRect(0,0,w,h,1)
        self:DrawTextEntryText(C_BEIGE, Color(120,100,35), C_BEIGE)
        if self:GetValue()=="" and not self:HasFocus() then
            draw.SimpleText("Rechercher une action…", "ArkHUD3_BindLabel", L(12), h/2, C_BEIGE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    search.OnGetFocus = function() f.listening=nil end
    search.OnValueChange = function(_,value)
        local query=bindSearchText(value)
        visible={}; f.filteredPositions={}; f.scroll=0; f.listening=nil
        for i,b in ipairs(binds) do
            if b.searchText:find(query,1,true) then
                visible[#visible+1]=i; f.filteredPositions[i]=#visible
            end
        end
        rows=math.ceil(#visible/2)
        maxScroll=math.max(0,rows*BM.rowStep-BM.area.h)
        f:RebuildRows()
    end
    local paintRows=area.Paint
    area.Paint=function(self,w,h)
        paintRows(self,w,h)
        if #visible==0 then draw.SimpleText("Aucun raccourci trouvé", "ArkHUD3_BindLabel",w/2,L(30),C_BEIGE,TEXT_ALIGN_CENTER) end
    end
    -- Ligne d'avertissement entre la recherche et les lignes : le refus du
    -- moment, sinon un rappel tant qu'un doublon subsiste (touches deja en
    -- conflit avant cette regle, ou reset par defaut sur une touche prise).
    local paintFrame = f.Paint
    f.Paint = function(self, w, h)
        paintFrame(self, w, h)
        local msg
        if (f.noticeUntil or 0) > CurTime() then
            msg = f.notice
        elseif next(f.conflictWith) then
            msg = "Deux actions se partagent une touche : les cases en rouge"
        end
        if msg then
            draw.SimpleText(msg, "ArkHUD3_BindLabel", w / 2, L(205), BIND_RED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    f:RecomputeConflicts()
    f:RebuildRows()

    -- Capture de la prochaine touche pendant l'ecoute.
    f.Think = function()
        if not f.listening then return end
        for code = 1, 160 do
            local down = input.IsButtonDown(code)
            local fresh = down and not f.heldKeys[code]
            f.heldKeys[code] = down
            if fresh then
                local b = binds[f.listening]
                -- Echap, ou un clic gauche ailleurs : on annule l'attente. Le
                -- clic gauche n'est jamais enregistre comme touche (il sert a
                -- l'interface ; lie au menu jutsu, il bloquait ce menu-ci).
                if code == KEY_ESCAPE or code == MOUSE_LEFT then
                    f.listening = nil
                elseif b then
                    local newCode = code == KEY_BACKSPACE and 0 or code
                    local holder = f:FindHolder(newCode, f.listening)
                    if holder then
                        -- Refus : rien n'est affecte, on montre qui tient la touche.
                        local flashUntil = CurTime() + 1.2
                        b.refusedUntil = flashUntil
                        binds[holder].refusedUntil = flashUntil
                        f.notice = "Touche déjà utilisée par : " .. binds[holder].shortLabel
                        f.noticeUntil = flashUntil + 1.5
                        bindSound("toggle")
                    else
                        b.pending = newCode
                        hook.Run("ArkHUD_BindChanged", b.id, newCode)
                        f:RecomputeConflicts()
                    end
                    f.listening = nil
                end
                return
            end
        end
    end

    -- X ferme (meme bouton que le menu squad).
    local cls = vgui.Create("DButton", f)
    cls:SetPos(L(BM.close.x), L(BM.close.y))
    cls:SetSize(L(BM.close.w), L(BM.close.h))
    cls:SetText("")
    cls:SetCursor("hand")
    cls.Paint = function(self, w, h)
        local e = 1 + 0.2 * hoverLerp(self)
        local iw, ih = L(21) * e, L(21) * e
        drawM(mats.sqmExit, w / 2 - iw / 2, h / 2 - ih / 2, iw, ih)
    end
    cls.DoClick = function() ArkHUD.CloseBindMenu() end

    -- Enregistrer et fermer (convars deja persistees ; on notifie et on ferme).
    local sv = vgui.Create("DButton", f)
    f.SaveButton = sv
    sv:SetPos(L(BM.save.x), L(BM.save.y))
    sv:SetSize(L(BM.save.w), L(BM.save.h))
    sv:SetText("")
    sv:SetCursor("hand")
    sv.Paint = function(self, w, h)
        local e = 1 + 0.05 * hoverLerp(self)
        local bw, bh = L(421.5) * e, L(73.5) * e
        DisableClipping(true)
        drawM(mats.bindSave, w / 2 - bw / 2, h / 2 - bh / 2, bw, bh)
        DisableClipping(false)
        draw.SimpleText("Enregistrer et fermer", "ArkHUD3_BindSave", w / 2, h / 2, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    sv.DoClick = function()
        for _, b in ipairs(binds) do if b.pending ~= nil and b.save then b.save(b.pending) end end
        hook.Run("ArkHUD_BindsSaved")
        ArkHUD.CloseBindMenu()
    end
end

concommand.Add("ark_hud_bindmenu", function()
    if IsValid(bindMenu) then ArkHUD.CloseBindMenu() else ArkHUD.OpenBindMenu() end
end)

-- ===== Mission en cours, bas-droite =====
-- Refaite le 12/12/2026 dans cl_hud_mission.lua (ArkHUD.DessinerMission) : l'ancien
-- cadre parchemin (mission_panel, mission_bar_*) n'est plus dessine.
ArkHUD.Mission = nil

-- Le dev serveur appelle ArkHUD.SetMission({name=, objective=, progress=0..1, footer=})
-- / ClearMission(), ou net "Ark_Mission" (string nom, string objectif, float prog, string pied).
function ArkHUD.SetMission(m) ArkHUD.Mission = m end
function ArkHUD.ClearMission() ArkHUD.Mission = nil end

local function DrawMission()
    if ArkHUD.Allege() then return end    -- 19/12 : la carte de mission se cache pendant la bataille
    if ArkHUD.DessinerMission then ArkHUD.DessinerMission() end
end

-- ===== Timer de technique (Figma "duration cd") =====
-- Piste noire 318.42x16.13 a (779.06,817.73) rot 0.37, remplissage rouge FF3737,
-- titre JANSINA 16 a (779.06,798.97), compte a rebours JANSINA 20 a (1109.06,817.97).
-- Les PNG x2 incluent le stroke Figma : dessines centres sur les rects.
local TECH = {
    title = { x = 779.06, y = 798.97 },
    track = { x = 777.77, y = 815.30, w = 321, h = 21, px = 938.27, py = 825.80, rot = 0.37 },
    -- Rectangle rouge PLEIN sur la TOTALITE de la barre noire (demande user).
    inner = { x = 779.06, y = 817.73, w = 318.42, h = 16.13 },
    timer = { x = 1109.06, y = 817.97 },
}
local techAnim = { name = nil, endTime = 0, duration = 1 }

-- Le dev serveur appelle ArkHUD.StartTechTimer(nom, dureeSecondes) / StopTechTimer(),
-- ou envoie le net message "Ark_TechTimer" (string nom, float duree).
function ArkHUD.StartTechTimer(name, duration)
    techAnim.name = tostring(name or "")
    techAnim.duration = math.max(0.05, tonumber(duration) or 1)
    techAnim.endTime = CurTime() + techAnim.duration
end

function ArkHUD.StopTechTimer()
    techAnim.name = nil
end





local function drawRotatedCombat(mat, g, col)
    pushRotation(XS(g.px), YS(g.py), g.rot)
    drawM(mat, XS(g.x), YS(g.y), SS(g.w), SS(g.h), col)
    cam.PopModelMatrix()
end

-- Petit halo sombre pour garder les textes JANSINA lisibles sur fond clair
-- (approxime le drop shadow blur 6.8 de la maquette).
local C_HALO_TEXTE = Color(0, 0, 0, 110)
local function textGlow(text, font, x, y, col, ax, ay)
    for dx = -1, 1 do
        for dy = -1, 1 do
            if dx ~= 0 or dy ~= 0 then
                draw.SimpleText(text, font, x + dx, y + dy, C_HALO_TEXTE, ax, ay)
            end
        end
    end
    draw.SimpleText(text, font, x, y, col, ax, ay)
end

-- ===== Banniere de kill (Figma : groupe 441x56.47 a (737,851), textes JANSINA 24 a y=867) =====
local KILL = {
    band = { x = 737, y = 851, w = 441, h = 56.47 },
    textY = 867,
    textDX = -7.5, -- composite texte decale a gauche (~10px ecran 2K, demande user)
    popTime = 0.18, holdTime = 2.6, fadeTime = 0.45,
}
local C_KILL_NAME = Color(255, 195, 0) -- FFC300
local killAnim = { name = nil, t0 = 0 }

-- Le dev serveur appelle ArkHUD.ShowKill(nom) ou envoie le net message "Ark_KillBanner".
function ArkHUD.ShowKill(victim)
    killAnim.name = string.upper(tostring(victim or ""))
    killAnim.t0 = CurTime()
end





hook.Add("HUDPaint", "Arkaia_HUD_Figma", function()
    if not ArkHUD.IsEnabled() or _G.ARK_CINEMA_ACTIVE then return end
    if ARK_MENU and ARK_MENU.Locked and IsValid(ARK_MENU.Current) then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if ArkHUD.DemoBG then
        surface.SetDrawColor(38, 39, 42, 255)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end

    local hp, maxHP = getHP(ply), math.max(1, getMaxHP(ply))
    local chakra, maxChakra = getChakra(ply), math.max(1, getMaxChakra(ply))
    local food = math.Clamp(getFood() / 100, 0, 1)
    local health = math.Clamp(hp / maxHP, 0, 1)
    local chakraFrac = math.Clamp(chakra / maxChakra, 0, 1)

    if ArkHUD.Demo or not smoothReady then
        smoothReady = true
        smoothHP, smoothFood, smoothChakra = health, food, chakraFrac
    else
        local speed = math.min(FrameTime() * 8, 1)
        smoothHP = Lerp(speed, smoothHP, health)
        smoothFood = Lerp(speed, smoothFood, food)
        smoothChakra = Lerp(speed, smoothChakra, chakraFrac)
    end

    local now, ft = RealTime(), FrameTime()
    local fantomePV, eclatPV = jaugePV:Fantome(health, smoothHP, now, ft)
    local fantomeCk, eclatCk = jaugeChakra:Fantome(chakraFrac, smoothChakra, now, ft)

    DrawProfile(ply)
    DrawNameAndMail(ply)
    DrawHealth(smoothHP, hp, maxHP, fantomePV, eclatPV, now)
    DrawChakra(smoothChakra, chakra, maxChakra, fantomeCk, eclatCk, now)
    DrawFoodPct(smoothFood)
    DrawVoiceAndMoney(ply)
    local oxygen = math.Clamp(ply:GetNWFloat("Ark_Oxygen", 100), 0, 100)
    if ply:GetNWString("CharacterClan", "") ~= "Hoshigaki" and (ply:WaterLevel() >= 3 or oxygen < 99.5) then
        local ox, oy, ow, oh = X(176), Y(1043), S(165), S(12)
        drawM(mats.food, ox, oy, ow, oh, C_BLACK)
        render.SetScissorRect(ox,oy,ox+ow*oxygen/100,oy+oh,true)
        drawM(mats.food, ox,oy,ow,oh)
        render.SetScissorRect(0,0,0,0,false)
        textCrisp("O₂ "..math.floor(oxygen).." %", "ArkHUD3_Money", ox+ow+S(5),oy,C_WHITE)
    end

    if next(ArkHUD.PassiveSlots) then DrawPassives() end
    DrawGauges(ply)
    -- La barre de combat garde ses modes, raccourcis et cooldowns dans ark_combat.
    DrawSquad()
    DrawMission()
    -- Les techniques sont peintes par ARK_Duration, avec tous les effets actifs.
    -- Les éliminations gardent la file du serveur.
    -- Les annonces gardent leur file, leur son et leur thème.
end)

local HIDE = {
    CHudHealth = true,
    CHudBattery = true,
    CHudAmmo = true,
    CHudSecondaryAmmo = true,
    CHudSuitPower = true,
}

hook.Add("HUDShouldDraw", "Arkaia_HUD_Hide", function(name)
    if HIDE[name] and ArkHUD.IsEnabled() then return false end      -- 06/12 : la table d'abord (~40 appels par image)
end)








-- Habillage partagé avec les systèmes métier, sans second état réseau.
ArkHUD.Materials = mats
function ArkHUD.CombatLayout()
    -- Taille intermédiaire après essai en jeu ; la barre reste centrée.
    local size, step = SS(70), SS(94)
    return (ScrW() - (size + 5*step))/2, YS(970), size, step
end
function ArkHUD.DrawCombatCost(x, y, size, value)
    local k = size / SKILL_SIZE
    local badgeY = y + size + 2*k
    drawMSnapped(mats.skillCost, x + COST.dx*k, badgeY, COST.w*k, COST.h*k)
    textCrisp(tostring(value), "ArkHUD3_SkillCost", x+size/2,
        badgeY+COST.h*k/2, C_BLACK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- 09/12 (FPS) : objets de travail des minuteurs (avant : Matrix + Vector + Color neufs par technique active et par
-- image, plus une chaine "Ns"). cam.PushModelMatrix copie la matrice : la reutiliser est sans effet sur le dessin.
HUDC.durM, HUDC.durV, HUDC.durC = Matrix(), Vector(), Color(255, 255, 255, 255)
HUDC.durC2, HUDC.secTxt = Color(255, 195, 0, 255), {}
local function SecTxt(n)
    local s = HUDC.secTxt[n]
    if not s then s = n .. "s" HUDC.secTxt[n] = s end
    return s
end

function ArkHUD.DrawDuration(d, index, alpha)
    if _G.ARK_CINEMA_ACTIVE then return end
    local dy = -SS(index * 54)
    local matrix = HUDC.durM
    matrix:Identity()
    HUDC.durV:SetUnpacked(0, dy, 0)
    matrix:Translate(HUDC.durV)
    cam.PushModelMatrix(matrix, true)
    local white = HUDC.durC
    white.a = math.min(tonumber(alpha or 255), 255)
    drawRotatedCombat(mats.techTrack, TECH.track, white)
    local remaining = math.max(0, d.endTime - CurTime())
    local frac = d.infinite and 1 or math.Clamp(remaining / math.max(0.01, d.duration), 0, 1)
    local g = TECH.track
    if frac > 0 then
        render.SetScissorRect(XS(g.x-2), YS(g.y-4)+dy, XS(g.x+g.w*frac), YS(g.y+g.h+4)+dy, true)
        drawRotatedCombat(mats.techFill, g, white)
        render.SetScissorRect(0, 0, 0, 0, false)
    end
    textCrisp(d.name, "ArkHUD3_TechName", XS(TECH.title.x), YS(TECH.title.y), white)
    textCrisp(d.infinite and "∞" or SecTxt(math.ceil(remaining)), "ArkHUD3_TechTimer", XS(TECH.timer.x), YS(TECH.timer.y), white)
    cam.PopModelMatrix()
end

function ArkHUD.DrawMovement(cd, index, alpha)
    if _G.ARK_CINEMA_ACTIVE then return end
    local x, y = XR(1840), YR(477) + SS(index*76)
    local white = HUDC.durC
    white.a = math.min(tonumber(alpha or 255), 255)
    local icon = string.StartWith(cd.id, "dash") and mats.gaugeDash or mats.gaugeJump
    drawM(icon, x, y, SS(50), SS(43), white)
    textCrisp(cd.name, "ArkHUD3_TechName", x-SS(10), y+SS(12), white, TEXT_ALIGN_RIGHT)
    local ratio = math.Clamp((cd.endTime-CurTime())/math.max(0.01,cd.duration), 0, 1)
    y = y+SS(48)
    drawM(mats.gaugeTrack, x, y, SS(54), SS(8), white)
    if ratio > 0 then
        render.SetScissorRect(x, y, x+SS(54)*ratio, y+SS(8), true)
        drawM(mats.gaugeFill, x, y, SS(54), SS(8), white)
        render.SetScissorRect(0, 0, 0, 0, false)
    end
end

function ArkHUD.DrawKill(entry, index, alpha)
    if _G.ARK_CINEMA_ACTIVE then return end
    local g, dy = KILL.band, SS(math.min(index, 3)*58)
    local white = HUDC.durC
    white.a = math.min(tonumber(alpha or 255), 255)
    drawM(mats.killBanner, XS(g.x), YS(g.y)-dy, SS(g.w), SS(g.h), white)
    local prefix, name = "VOUS AVEZ TUÉ ", tostring(entry.name or "")
    surface.SetFont("ArkHUD3_Kill")
    local pw, nw = surface.GetTextSize(prefix), surface.GetTextSize(name)
    local left = ScrW()/2-(pw+nw)/2-SS(7.5)
    textCrisp(prefix, "ArkHUD3_Kill", left, YS(KILL.textY)-dy, white)
    local jaune = HUDC.durC2
    jaune.a = math.min(tonumber(alpha or 255), 255)
    textCrisp(name, "ArkHUD3_Kill", left+pw, YS(KILL.textY)-dy, jaune)
end

-- Bas du panneau d'escouade à l'écran, nil s'il n'est pas affiché. Même règle
-- que DrawSquad : nombre de membres, 5 lignes au plus, démo comprise.
local function BasEscouade()
    local squad = ArkHUD.Squad
    local n
    if squad then
        n = squad.members and #squad.members or 0
    elseif ArkHUD.Demo then
        n = SQUAD.max
    else
        return nil
    end
    if n <= 0 then return nil end
    n = math.min(n, SQUAD.max)
    return YQ(SQUAD.row0 + (n - 1) * SQUAD.step) + SS(SQUAD.ring.hBottom)
end

-- Le panneau s'étend si le texte dépasse la maquette, sans tronquer l'alerte.
--
-- SOUS L'ESCOUADE QUAND ELLE EST LÀ. Les annonces (cloche, barrière) et le
-- panneau d'escouade occupent tous deux le haut gauche : l'annonce passait
-- derrière les membres et ne se lisait plus (report du 14 octobre 2026). Elle
-- descend donc sous le dernier membre, et reprend sa place sans escouade.
function ArkHUD.AnnouncementStartY()
    local y = scale * 195
    local bas = BasEscouade()
    if bas then y = math.max(y, bas + SS(16)) end
    return y
end

-- 19/12 (FPS) : chaque annonce garde ses lignes (meme message, meme largeur, cache de decoupe pas vide
-- depuis) : wrapText rendrait la meme table, sans refaire sa cle a chaque image. La couleur est une
-- couleur de travail remplie comme Color() la remplissait (alpha borne a 255).
local annBlanc = Color(255, 255, 255, 255)
function ArkHUD.DrawAnnouncementEntry(entry, y, alpha)
    if _G.ARK_CINEMA_ACTIVE then return 0 end
    local width = SS(700)
    local msg, maxW = entry.message or "", width-SS(40)
    local lines = entry.ArkHUD_AnnLignes
    if not lines or entry.ArkHUD_AnnMsg ~= msg or entry.ArkHUD_AnnW ~= maxW or entry.ArkHUD_AnnGen ~= wrapGen then
        lines = wrapText(msg, "ArkHUD3_AnnMsg", maxW)
        entry.ArkHUD_AnnLignes, entry.ArkHUD_AnnMsg, entry.ArkHUD_AnnW, entry.ArkHUD_AnnGen = lines, msg, maxW, wrapGen
    end
    local height = SS(105 + #lines*38)
    local x, white = 0, annBlanc
    white.a = math.min(tonumber(alpha), 255)
    -- Le bas du PNG fournit le dégradé sans sa cloche centrée.
    -- La cloche est reprise séparément dans le même matériau, à gauche.
    surface.SetMaterial(mats.annBand)
    surface.SetDrawColor(white)
    surface.DrawTexturedRectUV(x, y, width, height, 0.4, 0.6, 1, 1)
    surface.DrawTexturedRectUV(x+SS(12), y+SS(16), SS(52), SS(55), 0.268, 0.12, 0.323, 0.535)
    textCrisp(entry.title, "ArkHUD3_AnnTitle", x+SS(72), y+SS(12), white, TEXT_ALIGN_LEFT)
    textCrisp(entry.subtitle, "ArkHUD3_AnnSub", x+SS(72), y+SS(49), white, TEXT_ALIGN_LEFT)
    for i, line in ipairs(lines) do
        textCrisp(line, "ArkHUD3_AnnMsg", x+SS(16), y+SS(90+(i-1)*38), white, TEXT_ALIGN_LEFT)
    end
    return height + SS(12)
end

function ArkHUD.OpenChoice(title, choices, options)
    options=options or {}
    if ARK_MENU and ARK_MENU.Locked and IsValid(ARK_MENU.Current) then return end
    if IsValid(ArkHUD.ChoiceMenu) then ArkHUD.ChoiceMenu:Remove() end
    local k = math.min(ScrW()/1920, ScrH()/1080)
    local f = vgui.Create("DFrame")
    ArkHUD.ChoiceMenu = f
    local height=math.Clamp(220+#choices*60,360,650)
    f:SetSize(640*k,height*k)
    f:Center(); f:SetTitle(""); f:ShowCloseButton(false)
    f:MakePopup()
    if ARK_MENU then ARK_MENU:Set(f) end
    local titleLines=wrapText(title,"ArkHUD3_MenuName",540*k)
    local header=math.max(96,30+#titleLines*34)
    f.Paint=function(_,w,h)
        surface.SetDrawColor(13,12,10,248); surface.DrawRect(0,0,w,h)
        surface.SetDrawColor(C_BEIGE); surface.DrawOutlinedRect(5*k,5*k,w-10*k,h-10*k,2*k)
        surface.SetDrawColor(90,79,58); surface.DrawLine(24*k,header*k,w-24*k,header*k)
        for i,line in ipairs(titleLines) do
            textCrisp(line,"ArkHUD3_MenuName",28*k,(24+(i-1)*34)*k,C_BEIGE)
        end
        if #choices==0 then
            textCrisp("Aucun joueur disponible", "ArkHUD3_MenuName",w/2,145*k,C_BEIGE,TEXT_ALIGN_CENTER)
            textCrisp("Rapproche-toi d’un joueur pour l’inviter.","ArkHUD3_SquadName",w/2,190*k,C_WHITE,TEXT_ALIGN_CENTER)
        end
    end
    local close=vgui.Create("DButton",f)
    close:SetPos(588*k,18*k);close:SetSize(30*k,30*k);close:SetText("")
    close.Paint=function(_,w,h) drawM(mats.sqmExit,6*k,6*k,w-12*k,h-12*k) end
    close.DoClick=function() f:Remove() end
    local list=vgui.Create("DScrollPanel",f)
    list:SetPos(26*k,(header+14)*k);list:SetSize(588*k,(height-header-94)*k)
    for _,choice in ipairs(choices) do
        local b=list:Add("DButton");b:Dock(TOP);b:DockMargin(0,0,0,10*k)
        b:SetTall(50*k);b:SetText("");b:SetTooltip(choice.label)
        b.Paint=function(self,w,h)
            surface.SetDrawColor(self:IsHovered() and Color(231,216,176) or C_BEIGE);surface.DrawRect(0,0,w,h)
            textCrisp(choice.label,"ArkHUD3_MenuName",14*k,h/2,C_BLACK,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        end
        b.DoClick=function() f:Remove();choice.action() end
    end
    local back=vgui.Create("DButton",f)
    back:SetPos(26*k,(height-62)*k);back:SetSize(280*k,38*k);back:SetText("")
    back.Paint=function(_,w,h) textCrisp("Retour à l’escouade","ArkHUD3_SquadName",w/2,h/2,C_BEIGE,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER) end
    back.DoClick=function() f:Remove();ArkHUD.OpenSquadMenu() end
    if options.refresh then
        local refresh=vgui.Create("DButton",f)
        refresh:SetPos(330*k,(height-62)*k);refresh:SetSize(284*k,38*k);refresh:SetText("")
        refresh.Paint=function(_,w,h)
            surface.SetDrawColor(C_BEIGE);surface.DrawRect(0,0,w,h)
            textCrisp("Actualiser","ArkHUD3_SquadName",w/2,h/2,C_BLACK,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        end
        refresh.DoClick=function() options.refresh() end
    end
    return f
end

