-- oink.industries
-- lua source: addons/ark_hud/lua/ark_basehud/cl_hud.lua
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

ArkRender = ArkRender or {}

if not CLIENT then return end

local surface, render, draw = surface, render, draw
local math, table = math, table
local ScrW, ScrH = ScrW, ScrH
local Lerp, FrameTime = Lerp, FrameTime
local IsValid = IsValid
local Vector, Color = Vector, Color
local Material, ClientsideModel = Material, ClientsideModel
local TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, TEXT_ALIGN_LEFT = TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, TEXT_ALIGN_LEFT
local color_white = color_white or Color(255,255,255)

local scale = 1
local function InitHUDScaling()
    scale = ScrH() / 1080
end
InitHUDScaling()
hook.Add("OnScreenSizeChanged","Arkaia_HUD_Scale",InitHUDScaling)

local function RSX(v) return v * scale end
local function RSY(v) return v * scale end

local HUD_CONFIG = {

    VISAGE_X = RSX(82),
    VISAGE_Y = ScrH() - RSY(1080 - 850),
    VISAGE_W = RSX(150),
    VISAGE_H = RSY(164),

    LVL_BEHIND_X = RSX(50),
    LVL_BEHIND_Y = ScrH() - RSY(1080 - 860),
    LVL_BEHIND_W = RSX(95),
    LVL_BEHIND_H = RSY(177),

    LVL_TOP_X = RSX(50),
    LVL_TOP_Y = ScrH() - RSY(1080 - 860),
    LVL_TOP_W = RSX(95),
    LVL_TOP_H = RSY(177),

    FACTION_LOGO_X = RSX(252),
    FACTION_LOGO_Y = ScrH() - RSY(1080 - 877),
    FACTION_LOGO_SIZE_W = RSX(26),
    FACTION_LOGO_SIZE_H = RSY(23),

    HEAL_BEHIND_X = RSX(241),
    HEAL_BEHIND_Y = ScrH() - RSY(1080 - 900),
    HEAL_BEHIND_W = RSX(249),
    HEAL_BEHIND_H = RSY(44),

    HEAL_TOP_X = RSX(241),
    HEAL_TOP_Y = ScrH() - RSY(1080 - 899),
    HEAL_TOP_W = RSX(249),
    HEAL_TOP_H = RSY(44),

    HEAL_LOGO_X = RSX(250),
    HEAL_LOGO_Y = ScrH() - RSY(1080 - 912),
    HEAL_LOGO_SIZE = RSX(28),

    HEAL_TEXT_X = RSX(277),
    HEAL_TEXT_Y = ScrH() - RSY(1080 - 915),
    HEAL_FONT_SIZE = RSY(20),

    CHAKRA_BEHIND_X = RSX(232),
    CHAKRA_BEHIND_Y = ScrH() - RSY(1080 - 947),
    CHAKRA_BEHIND_W = RSX(267),
    CHAKRA_BEHIND_H = RSY(32),

    CHAKRA_TOP_X = RSX(232),
    CHAKRA_TOP_Y = ScrH() - RSY(1080 - 946),
    CHAKRA_TOP_W = RSX(267),
    CHAKRA_TOP_H = RSY(32),

    CHAKRA_LOGO_X = RSX(250),
    CHAKRA_LOGO_Y = ScrH() - RSY(1080 - 948),
    CHAKRA_LOGO_SIZE = RSX(25),

    CHAKRA_TEXT_X = RSX(277),
    CHAKRA_TEXT_Y = ScrH() - RSY(1080 - 952),
    CHAKRA_FONT_SIZE = RSY(20),

    HUNGER_BEHIND_X = RSX(244),
    HUNGER_BEHIND_Y = ScrH() - RSY(1080 - 986),
    HUNGER_BEHIND_W = RSX(223),
    HUNGER_BEHIND_H = RSY(10),

    HUNGER_TOP_X = RSX(244),
    HUNGER_TOP_Y = ScrH() - RSY(1080 - 985),
    HUNGER_TOP_W = RSX(223),
    HUNGER_TOP_H = RSY(10),

    OXYGEN_BEHIND_X = RSX(244),
    OXYGEN_BEHIND_Y = ScrH() - RSY(1080 - 1000),
    OXYGEN_BEHIND_W = RSX(223),
    OXYGEN_BEHIND_H = RSY(10),

    RYOS_ICON_X = RSX(244),
    RYOS_ICON_Y = ScrH() - RSY(1080 - 1001),
    RYOS_ICON_SIZE = RSX(26),

    RYOS_TEXT_X = RSX(275),
    RYOS_TEXT_Y = ScrH() - RSY(1080 - 1002),
    RYOS_FONT_SIZE = RSY(23),

    SLOT_LVL_X = RSX(136),
    SLOT_LVL_Y = ScrH() - RSY(1080 - 837),
    SLOT_LVL_W = RSX(70),
    SLOT_LVL_H = RSY(15),

    LVL_TEXT_X = RSX(120),
    LVL_TEXT_Y = ScrH() - RSY(1080 - 840),
    LVL_FONT_SIZE = RSY(23),

    SLOT_1_X = RSX(336),
    SLOT_1_Y = ScrH() - RSY(1080 - 997),
    SLOT_2_X = RSX(419),
    SLOT_2_Y = ScrH() - RSY(1080 - 997),
    SLOT_W = RSX(32),
    SLOT_H = RSY(25),

    KUNAI_ICON_X = RSX(338),
    KUNAI_ICON_Y = ScrH() - RSY(1080 - 999),
    KUNAI_ICON_SIZE = RSX(28),

    BINGO_ICON_X = RSX(422),
    BINGO_ICON_Y = ScrH() - RSY(1080 - 999),
    BINGO_ICON_SIZE = RSX(26),

    MUNITION_TEXT_X = RSX(368),
    MUNITION_TEXT_Y = ScrH() - RSY(1080 - 1004),
    MUNITION_FONT_SIZE = RSY(20),

    PSEUDO_X = RSX(285),
    PSEUDO_Y = ScrH() - RSY(1080 - 872),
    PSEUDO_FONT_SIZE = RSY(30),

    MODEL_3D_ZOOM = RSX(13),
    MODEL_3D_OFFSET = Vector(0, 0, 2),

    LOGO_SERVER_MARGIN_RIGHT = RSX(35),
    LOGO_SERVER_Y = RSY(15),
    LOGO_SERVER_SIZE = RSX(135),
}

local HUD_MATS = {

    Visage          = Material("ark_hudv2/ark_visage.png", "smooth"),

    HealBehind      = Material("ark_hudv2/ark_heal_behind.png", "smooth"),
    HealTop         = Material("ark_hudv2/ark_heal_top.png", "smooth"),
    HealLogo        = Material("ark_hudv2/ark_heal_logo.png", "smooth"),

    ChakraBehind    = Material("ark_hudv2/ark_chakra_behind.png", "smooth"),
    ChakraTop       = Material("ark_hudv2/ark_chakra_top.png", "smooth"),
    ChakraLogo      = Material("ark_hudv2/ark_chakra_logo.png", "smooth"),

    HungerBehind    = Material("ark_hudv2/ark_hunger_behind.png", "smooth"),
    HungerTop       = Material("ark_hudv2/ark_hunger_top.png", "smooth"),
    WhiteFlat       = Material("slayn/arkaia/arkaia_vgui/white"),

    IconKiri        = Material("ark_hudv2/ark_kiri.png", "smooth"),
    IconKonoha      = Material("ark_hudv2/ark_konoha.png", "smooth"),
    IconSuna        = Material("ark_hudv2/ark_suna.png", "smooth"),

    IconRyos        = Material("ark_hudv2/ark_ryos.png", "smooth"),
    IconKunai       = Material("ark_hudv2/ark_kunai_icon.png", "smooth"),
    IconBingo       = Material("ark_hudv2/ark_bingobook_icon.png", "smooth"),

    Slot            = Material("ark_hudv2/ark_slot.png", "smooth"),
    SlotLvl         = Material("ark_hudv2/ark_slot_lvl.png", "smooth"),
    LvlBehind       = Material("ark_hudv2/ark_lvl_behind.png", "smooth"),
    LvlTop          = Material("ark_hudv2/ark_lvl_top.png", "smooth"),
    LogoServer      = Material("slayn/arkaia/arkaia_autres/ark_logo.png", "smooth"),

    Icons = {
        stun = Material("ark_icons/ark_stun.png"),
        chakra_recover = Material("ark_icons/ark_chakra_recovery_v2.png"),
        sharingan = Material("ark_icons/ark_sharingan.png"),
        prison_aqueuse = Material("ark_icons/ark_prison_aqueuse.png"),
        combat = Material("ark_icons/ark_combat.png", "smooth"),
        ralentissement = Material("ark_icons/ark_ralentissement.png"),
        susano = Material("ark_icons/ark_susano.png"),
        force = Material("ark_icons/ark_force.png"),
        speed = Material("ark_icons/ark_vitesse.png", "smooth"),
        chakraforce = Material("ark_icons/ark_senjchakra.png"),
        ermite = Material("ark_icons/ark_ermite.png"),
        revit = Material("ark_icons/ark_revit.png"),
        armureoss = Material("ark_icons/ark_armureoss.png"),
    }
}

surface.CreateFont("ArkHUD_Pseudo", {
    font = "Chinese Rocks Rg",
    size = HUD_CONFIG.PSEUDO_FONT_SIZE,
    weight = 400,
    antialias = true
})

surface.CreateFont("ArkHUD_Heal", {
    font = "Acme",
    size = HUD_CONFIG.HEAL_FONT_SIZE,
    weight = 400,
    antialias = true
})

surface.CreateFont("ArkHUD_Chakra", {
    font = "Acme",
    size = HUD_CONFIG.CHAKRA_FONT_SIZE,
    weight = 400,
    antialias = true
})

surface.CreateFont("ArkHUD_Ryos", {
    font = "Acme",
    size = HUD_CONFIG.RYOS_FONT_SIZE,
    weight = 400,
    antialias = true
})

surface.CreateFont("ArkHUD_Level", {
    font = "Acme",
    size = HUD_CONFIG.LVL_FONT_SIZE,
    weight = 400,
    antialias = true
})

surface.CreateFont("ArkHUD_Munition", {
    font = "Acme",
    size = HUD_CONFIG.MUNITION_FONT_SIZE,
    weight = 400,
    antialias = true
})

local smoothHP, smoothChakra, smoothFaim, smoothOxygen, smoothXP = 100, 100, 100, 100, 0

local COLOR_OXYGEN_SKY_OVERLAY = Color(210, 238, 255, 125)
local lerpSpeed = 5

-- Fantome de la part perdue + chiffre qui defile (cl_hud_jauges.lua).
local jaugePV, jaugeChakra = ARK_HUD_JAUGES.Nouvelle(), ARK_HUD_JAUGES.Nouvelle()
local COL_FANTOME_PV     = Color(255, 255, 255, 120)
local COL_FANTOME_CHAKRA = Color(255, 255, 255, 120)
local COL_REFUS_CHAKRA   = Color(255, 255, 255, 0)
local COL_TEXTE_CHAKRA   = Color(255, 255, 255, 255)

local function DrawProgressBar(x, y, w, h, frac, matBehind, matTop, topColor, topOverlay)
    frac = math.Clamp(frac, 0, 1)

    surface.SetMaterial(matBehind)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(x, y, w, h)

    if frac > 0 then
        local fillW = w * frac

        surface.SetMaterial(matTop)
        if topColor then
            surface.SetDrawColor(topColor.r, topColor.g, topColor.b, topColor.a)
        else
            surface.SetDrawColor(255, 255, 255, 255)
        end

        surface.DrawTexturedRectUV(x, y, fillW, h, 0, 0, frac, 1)

        if topOverlay then
            surface.SetMaterial(HUD_MATS.WhiteFlat)
            surface.SetDrawColor(topOverlay.r, topOverlay.g, topOverlay.b, topOverlay.a)
            surface.DrawTexturedRectUV(x, y, fillW, h, 0, 0, frac, 1)
        end
    end
end

-- Polygone du cercle caché : 65 tables étaient allouées à CHAQUE frame.
-- Les paramètres ne changent qu'au changement de résolution.
local circleCache = nil
local circleCacheKey = nil

local function drawCircle(x, y, radius, seg)
    local key = x * 16777216 + y * 4096 + radius * 8 + seg
    if circleCacheKey ~= key then
        circleCacheKey = key
        circleCache = {}
        for i = 0, seg do
            local a = math.rad((i / seg) * -360)
            circleCache[#circleCache + 1] = { x = x + math.sin(a) * radius, y = y + math.cos(a) * radius }
        end
    end
    surface.DrawPoly(circleCache)
end

-- Cache du bone de tête : LookupBone fait un lookup par string à chaque appel
local hudBodyBoneEnt, hudBodyBoneIdx = nil, nil
local FALLBACK_LOOKAT = Vector(0, 0, 65)

-- Vecteurs scratch : plus aucune allocation Vector par frame dans le calcul
-- camera du portrait (5 allocs/frame avant).
local camScratch  = Vector(0, 0, 0)
local lookScratch = Vector(0, 0, 0)

-- Cadence d'animation du portrait : FrameAdvance etait paye a CHAQUE frame
-- (144Hz) pour une anim de ~100px. A 30Hz avec dt accumule, la VITESSE de
-- l'anim est identique, seul le pas d'echantillonnage change — imperceptible
-- a cette taille. 0 = chaque frame (comportement historique) si jamais.
local cvPortraitHz = CreateClientConVar("ark_hud_portrait_hz", "30", true, false,
    "Cadence d'animation du portrait 3D du HUD (Hz). 0 = chaque frame", 0, 144)
local portraitAnimAccum = 0

-- Place de la caméra du portrait : la même pour le dessin direct et pour l'image figée (19/12).
local function PoseCamera(figmaPortrait)
    if hudBodyBoneEnt ~= ArkRender.BodyEnt then
        hudBodyBoneEnt = ArkRender.BodyEnt
        hudBodyBoneIdx = ArkRender.BodyEnt:LookupBone("ValveBiped.Bip01_Head1")
    end
    local bone = hudBodyBoneIdx
    local lookAt = FALLBACK_LOOKAT
    if bone then
        local pos = ArkRender.BodyEnt:GetBonePosition(bone)
        if pos then lookAt = pos end
    end

    camScratch:Set(lookAt)
    -- La distance 3D ne dépend pas des pixels de l'écran.
    camScratch.x = camScratch.x + (figmaPortrait and 13 or HUD_CONFIG.MODEL_3D_ZOOM)
    camScratch:Add(HUD_CONFIG.MODEL_3D_OFFSET)
    if figmaPortrait then camScratch.z = camScratch.z + 1 end
    local camPos = camScratch

    -- Cadrage légèrement plus haut pour laisser de la place au-dessus du visage.
    local offY = figmaPortrait and 0.5 or 2
    lookScratch:Set(lookAt)
    lookScratch:Sub(camPos)
    local ang = lookScratch:Angle()
    local up = ang:Up()
    lookScratch:Set(lookAt)
    lookScratch.x = lookScratch.x + up.x * offY
    lookScratch.y = lookScratch.y + up.y * offY
    lookScratch.z = lookScratch.z + up.z * offY
    lookScratch:Sub(camPos)
    return camPos, lookScratch:Angle()
end

-- Les expressions du visage : identifiants résolus une fois, poids reposés sur la tête.
local function AppliquerFlexes()
    local flexes = ArkRender.HeadEnt.ARK_Flexes
    if flexes then
        -- IDs de flex resolus UNE fois (GetFlexIDByName = lookup string
        -- par flex par frame sinon). On ne fige la liste QUE quand les
        -- controleurs de la tete existent (GetFlexNum > 0) — jamais de
        -- resolution ratee figee (lecon des expressions figees).
        local head = ArkRender.HeadEnt
        local fc = head.ARK_FlexIDList
        if not fc or fc.src ~= flexes then
            fc = { src = flexes, n = 0, done = false }
            head.ARK_FlexIDList = fc
        end
        if not fc.done and head:GetFlexNum() > 0 then
            fc.n = 0
            for flexName, weight in pairs(flexes) do
                local id = head:GetFlexIDByName(flexName)
                if id and id >= 0 then
                    fc.n = fc.n + 1
                    fc[fc.n * 2 - 1] = id
                    fc[fc.n * 2] = weight
                end
            end
            fc.done = true
        end
        if fc.done then
            for i = 1, fc.n do
                head:SetFlexWeight(fc[i * 2 - 1], fc[i * 2])
            end
        else
            -- controleurs pas encore prets : comportement historique
            for flexName, weight in pairs(flexes) do
                local flexID = head:GetFlexIDByName(flexName)
                if flexID and flexID >= 0 then head:SetFlexWeight(flexID, weight) end
            end
        end
    end
end

-- 19/12 : PORTRAIT FIGÉ pendant la bataille (ArkHUD.Allege : convoi, grosse mêlée). Le portrait du bas à gauche est un
-- vrai modèle 3D redessiné à chaque image (cam.Start3D, deux DrawModel, les cheveux). Pendant la bataille il est rendu
-- UNE fois dans une cible, puis la cible est posée sous le même rond. Refait si l'apparence change (ArkRender.Version,
-- nouveaux modèles, expressions) et toutes les 20 s par sécurité. La cible naît à la première bataille, pas au chargement.
local GEL_TAILLE, GEL_RAFRAICHIR = 256, 20
local gel = { rt = nil, mat = nil, corps = nil, tete = nil, version = -1, flexes = nil, a = -1e9 }

local function RendreGele()
    if not gel.rt then
        gel.rt = GetRenderTarget("ArkHUD_PortraitGele", GEL_TAILLE, GEL_TAILLE)
        if not gel.rt then return false end
        gel.mat = CreateMaterial("ArkHUD_PortraitGele_mat", "UnlitGeneric", {
            ["$basetexture"] = gel.rt:GetName(),
            -- PAS de $translucent ni $vertexalpha : avec eux le visage ressort 4 fois trop sombre (essai en banc 19/12).
            -- Le rond du masque coupe déjà tout ce qui est hors du visage.
            ["$vertexcolor"] = "1",
        })
        if not gel.mat then gel.rt = nil return false end
    end
    local body, head = ArkRender.BodyEnt, ArkRender.HeadEnt
    local camPos, viewAng = PoseCamera(true)

    -- ClearStencil remet le masque à 0 dans la cible : le rendu s'y fait sans masque (comme les vignettes d'escouade)
    render.SetStencilEnable(false)
    render.PushRenderTarget(gel.rt)
        render.Clear(0, 0, 0, 0, true, true)
        cam.Start3D(camPos, viewAng, 70, 0, 0, GEL_TAILLE, GEL_TAILLE, 5, 4096)
            render.SuppressEngineLighting(true)
            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)
            render.SetAmbientLight(0.3, 0.3, 0.3)
            render.SetModelLighting(BOX_TOP, 1, 1, 1)
            render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
            render.SetModelLighting(BOX_RIGHT, 0.4, 0.4, 0.4)
            render.SetModelLighting(BOX_LEFT, 0.4, 0.4, 0.4)
            render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
            render.SetModelLighting(BOX_BACK, 0.2, 0.2, 0.2)
            AppliquerFlexes()
            body:DrawModel()
            head:DrawModel()
            if ARK_DessinerCheveux then ARK_DessinerCheveux(head) end
            render.SuppressEngineLighting(false)
        cam.End3D()
    render.PopRenderTarget()

    gel.corps, gel.tete, gel.version, gel.flexes, gel.a = body, head, ArkRender.Version, head.ARK_Flexes, RealTime()
    return true
end

local function DessinerGele(x, y, size)
    local head = ArkRender.HeadEnt
    if not gel.mat or gel.corps ~= ArkRender.BodyEnt or gel.tete ~= head or gel.version ~= ArkRender.Version
        or gel.flexes ~= head.ARK_Flexes or RealTime() - gel.a > GEL_RAFRAICHIR then
        if not RendreGele() then return false end
    end

    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)

    draw.NoTexture()
    surface.SetDrawColor(0, 0, 0, 1)
    drawCircle(x + size * 0.5, y + size * 0.5, size * 0.5, 64)

    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    surface.SetMaterial(gel.mat)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(x, y, size, size)
    render.SetStencilEnable(false)
    return true
end

local function DrawHUDCircle(x, y, size, figmaPortrait)

    if not IsValid(ArkRender.BodyEnt) or not IsValid(ArkRender.HeadEnt) then return end

    -- bataille : l'image figée à la place du modèle (si la cible ne se crée pas, on garde le dessin direct)
    if figmaPortrait and ArkHUD and ArkHUD.Allege and ArkHUD.Allege() and DessinerGele(x, y, size) then return end

    local camPos, viewAng = PoseCamera(figmaPortrait)

    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    -- posées ici et plus par le masque du HUD, qui n'est plus dessiné avant ce portrait (17/12, FPS)
    render.SetStencilFailOperation(STENCILOPERATION_KEEP)
    render.SetStencilZFailOperation(STENCILOPERATION_KEEP)

    local circleScale = 1
    local adjSize = size * circleScale
    local adjX = x + (size - adjSize) / 3.2
    local adjY = y + (size - adjSize) / 1.90

    draw.NoTexture()
    surface.SetDrawColor(0, 0, 0, 1)
    drawCircle(adjX + adjSize*0.5, adjY + adjSize*0.5, adjSize*0.5, 64)

    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)

    cam.Start3D(camPos, viewAng, figmaPortrait and 70 or 90, adjX, adjY, adjSize, adjSize, 5, 4096)
        render.SuppressEngineLighting(true)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)

        render.SetAmbientLight(0.3, 0.3, 0.3)
        render.SetModelLighting(BOX_TOP, 1, 1, 1)
        render.SetModelLighting(BOX_FRONT, 0.8, 0.8, 0.8)
        render.SetModelLighting(BOX_RIGHT, 0.4, 0.4, 0.4)
        render.SetModelLighting(BOX_LEFT, 0.4, 0.4, 0.4)
        render.SetModelLighting(BOX_BOTTOM, 0.2, 0.2, 0.2)
        render.SetModelLighting(BOX_BACK, 0.2, 0.2, 0.2)

        -- Tick d'anim throttle (dt accumule -> vitesse strictement identique,
        -- seule la cadence d'echantillonnage baisse). Le DrawModel reste par
        -- frame : le rendu ne saute jamais.
        local hz = cvPortraitHz:GetInt()
        if hz <= 0 then
            ArkRender.BodyEnt:FrameAdvance(FrameTime())
        else
            portraitAnimAccum = portraitAnimAccum + FrameTime()
            if portraitAnimAccum >= 1 / hz then
                ArkRender.BodyEnt:FrameAdvance(portraitAnimAccum)
                portraitAnimAccum = 0
            end
        end
        ArkRender.BodyEnt:DrawModel()
        ArkRender.HeadEnt:DrawModel()
        if ARK_DessinerCheveux then ARK_DessinerCheveux(ArkRender.HeadEnt) end

        AppliquerFlexes()
        render.SuppressEngineLighting(false)
    cam.End3D()

    render.SetStencilEnable(false)
end

Ark_DrawHUDPortrait = function(ply, cx, cy, radius)
    DrawHUDCircle(cx - radius, cy - radius, radius * 2, true)
end

local function DrawStatusIcons(startX, startY, icons)
    local x = startX
    local y = startY

    for _, mat in ipairs(icons) do
        surface.SetMaterial(mat)
        surface.SetDrawColor(255,255,255)
        surface.DrawTexturedRect(x, y, HUD_CONFIG.STATUS_ICON_SIZE, HUD_CONFIG.STATUS_ICON_SIZE)

        x = x + HUD_CONFIG.STATUS_ICON_SIZE + HUD_CONFIG.STATUS_ICON_SPACING
    end
end

function ArkRender.ApplyVisuals(targetBody, targetHead, hairBG, flexes, subMats, skin)
    if not IsValid(targetBody) or not IsValid(targetHead) then return end
    -- le portrait figé de la bataille se refait quand l'apparence change (DrawHUDCircle)
    ArkRender.Version = (ArkRender.Version or 0) + 1

    -- Coiffure, bandeau, cheveux, yeux, cicatrices, peau et flexes passent
    -- desormais par la porte commune : c'est elle qui sait ce qu'une tete
    -- porte, et les nouveautes (iris regle, cicatrices) arrivent ici sans
    -- qu'on ait a y repenser.
    --
    -- `owner` reste NIL a dessein : cet apercu sert aussi a regarder la fiche
    -- d'un AUTRE personnage (vue inventaire du staff), et un proprietaire
    -- collerait a cette tete les pupilles speciales du joueur LOCAL. La seule
    -- chose que l'ancien bloc empruntait au joueur local, c'est l'override de
    -- peau (Hoshigaki) : on le resout donc a la main, juste avant.
    local skinVec = skin
    if skin then
        skinVec = ARK_ToVector and ARK_ToVector(skin) or Vector(1,1,1)
        if isvector(skin) then skinVec = skin end
        if ARK_ResolveEffectiveSkin then skinVec = ARK_ResolveEffectiveSkin(LocalPlayer(), skinVec) end
    end

    ARK_HabillerTete(targetHead, targetBody, {
        subMats = subMats,
        skin    = skinVec,
        flexes  = flexes,
        hairBG  = hairBG,
    })

    -- LE REPLI, ET RIEN QUE LE REPLI. Une fiche sans bande de tissu renverrait
    -- le sous-materiau au defaut du modele, qui sort rose : on lui donne la
    -- premiere bande. Mais l'imposer a TOUT LE MONDE, comme c'etait le cas,
    -- rendait le portrait menteur — bandeau noir en jeu, bleu sur le portrait,
    -- et toute couleur libre perdue.
    if not (subMats.bandeau_base and subMats.bandeau_base ~= "") then
        targetHead:SetSubMaterial(6, "models/ark_characters/ark_bandeau/ark_bandeau_1")
    end

    targetBody:InvalidateBoneCache(); targetBody:SetupBones()
    targetHead:InvalidateBoneCache(); targetHead:SetupBones()
end

net.Receive("Ark_UpdateHUDModels", function()
    local bodyModel = net.ReadString()
    local headModel = net.ReadString()
    local hairBG    = net.ReadUInt(9)

    local flexCount = net.ReadUInt(8)
    local flexes = {}
    for i = 1, flexCount do
        flexes[net.ReadString()] = net.ReadFloat()
    end
    local subMats = {
        hair = net.ReadString(),
        eyes = net.ReadString(),
        face = net.ReadString(),
        bandeau = net.ReadString(),
        bandeau_base = net.ReadString(),
        -- SIXIEME CHAINE : l'oeil DROIT. `WriteSubMatsNet` l'envoie toujours
        -- (vide quand il est identique au gauche), et ce lecteur ne la lisait
        -- pas. Le `net.ReadType` juste en dessous tombait donc sur le premier
        -- octet de ce materiau — d'ou le « Couldn't read type 109 » a repetition
        -- (109, c'est le « m » de "models/..."). Une trame ne se lit pas a
        -- moitie : ce qui est ecrit doit etre lu, meme si on n'en fait rien.
        eyes_r = net.ReadString(),
        -- HUITIEME CHAINE : les cicatrices. Meme raison que l'oeil droit
        -- au-dessus : ce qui est ecrit doit etre lu, meme si le portrait du
        -- HUD n'en fait rien.
        marques = net.ReadString(),
        -- NEUVIEME CHAINE : l'iris. Meme raison que les deux precedentes : ce
        -- qui est ecrit doit etre lu, meme si le portrait n'en fait rien.
        yeux = net.ReadString(),
        -- DIXIEME CHAINE : la couleur des sourcils. Meme raison que les trois
        -- precedentes : ce qui est ecrit doit etre lu.
        brow = net.ReadString(),
        -- ONZIEME CHAINE : les cicatrices du corps.
        marques_corps = net.ReadString(),
    }
    if subMats.eyes_r == "" then subMats.eyes_r = subMats.eyes end
    local skin      = net.ReadType()

    if IsValid(ArkRender.BodyEnt) then ArkRender.BodyEnt:Remove() end
    if IsValid(ArkRender.HeadEnt) then ArkRender.HeadEnt:Remove() end

    ArkRender.BodyEnt = ClientsideModel(bodyModel, RENDERGROUP_OPAQUE)
    ArkRender.BodyEnt:SetNoDraw(true)
    ArkRender.BodyEnt:ResetSequence("walk_all")

    ArkRender.HeadEnt = ClientsideModel(headModel, RENDERGROUP_OPAQUE)
    if IsValid(ArkRender.HeadEnt) then ArkRender.HeadEnt:SetFlexScale(ARK_TETE_ECHELLE_FLEX or 1.08) end -- yeux : trait et cils (rendu visuel 21/12)
    ArkRender.HeadEnt:SetNoDraw(true)
    ArkRender.HeadEnt:SetParent(ArkRender.BodyEnt)
    ArkRender.HeadEnt:AddEffects(EF_BONEMERGE)

    ArkRender.ApplyVisuals(ArkRender.BodyEnt, ArkRender.HeadEnt, hairBG, flexes, subMats, skin)
end)

local function DrawDynamicIcons(x, y, icons)
    local size = RSX(26)
    local spacing = RSX(6)
    local offset = 0

    for _, mat in ipairs(icons) do
        surface.SetMaterial(mat)
        surface.SetDrawColor(255, 255, 255)
        surface.DrawTexturedRect(x + offset, y, size, size)

        offset = offset + size + spacing
    end
end

-- Caches de textes : les concaténations ne sont refaites que quand la valeur change
local lastHpVal, lastMaxHpVal, lastHpText = nil, nil, ""
local lastCkVal, lastMaxCkVal, lastCkText = nil, nil, ""
local lastRyosVal, lastRyosText = nil, ""
local lastLevelVal, lastLevelText = nil, ""

hook.Add("HUDPaint", "Arkaia_HUD_Custom", function()
    if ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled() then return end
    if _G.ARK_CINEMA_ACTIVE then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local hp, maxHP
    if ply:GetNWBool("Ark_IsWaterClone", false) then
        if _G.ARK_CloneHP and _G.ARK_CloneHP.current then
            hp = _G.ARK_CloneHP.current
            maxHP = _G.ARK_CloneHP.max or 300
        else
            hp = ply:GetNWInt("Ark_CloneCurrentHP", 0)
            maxHP = ply:GetNWInt("Ark_CloneMaxHP", 100)
        end
    elseif ply:GetNWBool("Ark_Itononome_CloneMode", false) then
        hp    = ply:GetNWInt("Ark_Itononome_CoffinHP",    0)
        maxHP = ply:GetNWInt("Ark_Itononome_CoffinMaxHP", 1)
    else
        hp = ARK_GetHP(ply)
        maxHP = ply:GetNWInt("Ark_MaxHP", 100)
        if _G.ARK_CloneHP then
            _G.ARK_CloneHP.current = nil
            _G.ARK_CloneHP.max = nil
        end
    end

    local chakra    = ARK_GetChakra(ply) or 0
    local maxChakra = ply:GetNWInt("Ark_MaxChakra", 100)
    local faim      = Ark_GetHunger() or 100
    local maxFaim   = 100
    local clan      = ply:GetNWString("CharacterClan", "")
    local o2nw      = ply:GetNWFloat("Ark_Oxygen", 100)
    local ryos      = ply:GetNWInt("CharacterMoney", 0)
    local level     = ply:GetNWInt("CharacterLevel", 1)
    local name      = ply:GetNWString("CharacterName", "")
    local faction   = ply:GetNWString("CharacterFaction", "")

    local ft = FrameTime()
    smoothHP     = Lerp(ft * lerpSpeed, smoothHP, hp)
    smoothChakra = Lerp(ft * lerpSpeed, smoothChakra, chakra)
    smoothFaim   = Lerp(ft * lerpSpeed, smoothFaim, faim)
    smoothOxygen = Lerp(ft * lerpSpeed, smoothOxygen, o2nw)

    local fracHP     = math.Clamp(smoothHP / math.max(maxHP, 1), 0, 1)
    local fracChakra = math.Clamp(smoothChakra / math.max(maxChakra, 1), 0, 1)
    local fracFaim   = math.Clamp(smoothFaim / math.max(maxFaim, 1), 0, 1)

    -- Le fantome tient la part perdue derriere la barre, puis se vide.
    local now = RealTime()
    local fracCatchHP, eclatHP = jaugePV:Fantome(math.Clamp(hp / math.max(maxHP, 1), 0, 1), fracHP, now, ft)
    local fracCatchChakra, eclatCk = jaugeChakra:Fantome(math.Clamp(chakra / math.max(maxChakra, 1), 0, 1), fracChakra, now, ft)

    surface.SetMaterial(HUD_MATS.Visage)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(HUD_CONFIG.VISAGE_X, HUD_CONFIG.VISAGE_Y, HUD_CONFIG.VISAGE_W, HUD_CONFIG.VISAGE_H)

    DrawHUDCircle(HUD_CONFIG.VISAGE_X, HUD_CONFIG.VISAGE_Y, HUD_CONFIG.VISAGE_W)

    local currentXP = ply:GetNWInt("CharacterXP", 0)
    local maxXP = ply:GetNWInt("CharacterXPRequired", 100)
    local fracXP = math.Clamp(currentXP / math.max(maxXP, 1), 0, 1)

    smoothXP = Lerp(ft * lerpSpeed, smoothXP, fracXP)

    surface.SetMaterial(HUD_MATS.LvlTop)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(HUD_CONFIG.LVL_TOP_X, HUD_CONFIG.LVL_TOP_Y, HUD_CONFIG.LVL_TOP_W, HUD_CONFIG.LVL_TOP_H)

    if smoothXP > 0 then
        local fillH = HUD_CONFIG.LVL_BEHIND_H * smoothXP
        local startY = HUD_CONFIG.LVL_BEHIND_Y + (HUD_CONFIG.LVL_BEHIND_H - fillH)

        surface.SetMaterial(HUD_MATS.LvlBehind)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRectUV(HUD_CONFIG.LVL_BEHIND_X, startY, HUD_CONFIG.LVL_BEHIND_W, fillH, 0, 1 - smoothXP, 1, 1)
    end

    local factionLogo = nil
    local logoW, logoH = HUD_CONFIG.FACTION_LOGO_SIZE_W, HUD_CONFIG.FACTION_LOGO_SIZE_H

    if faction == "Konoha" then
        factionLogo = HUD_MATS.IconKonoha
    elseif faction == "Kiri" then
        factionLogo = HUD_MATS.IconKiri
        logoW, logoH = RSX(26), RSY(17)
    elseif faction == "Suna" then
        factionLogo = HUD_MATS.IconSuna
        logoW, logoH = RSX(13), RSY(19)
    end

    if factionLogo then
        surface.SetMaterial(factionLogo)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(HUD_CONFIG.FACTION_LOGO_X, HUD_CONFIG.FACTION_LOGO_Y, logoW, logoH)
    end

    if name ~= "" then
        draw.SimpleText(name, "ArkHUD_Pseudo", HUD_CONFIG.PSEUDO_X, HUD_CONFIG.PSEUDO_Y, color_white, TEXT_ALIGN_LEFT)
    end

    surface.SetMaterial(HUD_MATS.HealBehind)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(HUD_CONFIG.HEAL_BEHIND_X, HUD_CONFIG.HEAL_BEHIND_Y, HUD_CONFIG.HEAL_BEHIND_W, HUD_CONFIG.HEAL_BEHIND_H)

    if fracCatchHP > fracHP + 0.001 then
        COL_FANTOME_PV.a = 95 + 105 * eclatHP
        surface.SetMaterial(HUD_MATS.HealTop)
        surface.SetDrawColor(COL_FANTOME_PV)
        surface.DrawTexturedRectUV(HUD_CONFIG.HEAL_TOP_X, HUD_CONFIG.HEAL_TOP_Y, HUD_CONFIG.HEAL_TOP_W * fracCatchHP, HUD_CONFIG.HEAL_TOP_H, 0, 0, fracCatchHP, 1)
    end

    if fracHP > 0 then
        local fillW = HUD_CONFIG.HEAL_TOP_W * fracHP
        surface.SetMaterial(HUD_MATS.HealTop)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRectUV(HUD_CONFIG.HEAL_TOP_X, HUD_CONFIG.HEAL_TOP_Y, fillW, HUD_CONFIG.HEAL_TOP_H, 0, 0, fracHP, 1)
    end

    surface.SetMaterial(HUD_MATS.HealLogo)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(HUD_CONFIG.HEAL_LOGO_X, HUD_CONFIG.HEAL_LOGO_Y, HUD_CONFIG.HEAL_LOGO_SIZE, HUD_CONFIG.HEAL_LOGO_SIZE)

    local _, hpFloor = jaugePV:Chiffre(hp, now)
    local maxHPFloor = math.floor(maxHP)
    if hpFloor ~= lastHpVal or maxHPFloor ~= lastMaxHpVal then
        lastHpVal, lastMaxHpVal = hpFloor, maxHPFloor
        lastHpText = hpFloor .. " / " .. maxHPFloor
    end
    draw.SimpleText(lastHpText, "ArkHUD_Heal", HUD_CONFIG.HEAL_TEXT_X, HUD_CONFIG.HEAL_TEXT_Y, color_white, TEXT_ALIGN_LEFT)

    surface.SetMaterial(HUD_MATS.ChakraBehind)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(HUD_CONFIG.CHAKRA_BEHIND_X, HUD_CONFIG.CHAKRA_BEHIND_Y, HUD_CONFIG.CHAKRA_BEHIND_W, HUD_CONFIG.CHAKRA_BEHIND_H)

    if fracCatchChakra > fracChakra + 0.001 then
        COL_FANTOME_CHAKRA.a = 95 + 105 * eclatCk
        surface.SetMaterial(HUD_MATS.ChakraTop)
        surface.SetDrawColor(COL_FANTOME_CHAKRA)
        surface.DrawTexturedRectUV(HUD_CONFIG.CHAKRA_TOP_X, HUD_CONFIG.CHAKRA_TOP_Y, HUD_CONFIG.CHAKRA_TOP_W * fracCatchChakra, HUD_CONFIG.CHAKRA_TOP_H, 0, 0, fracCatchChakra, 1)
    end

    if fracChakra > 0 then
        local fillW = HUD_CONFIG.CHAKRA_TOP_W * fracChakra
        surface.SetMaterial(HUD_MATS.ChakraTop)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRectUV(HUD_CONFIG.CHAKRA_TOP_X, HUD_CONFIG.CHAKRA_TOP_Y, fillW, HUD_CONFIG.CHAKRA_TOP_H, 0, 0, fracChakra, 1)
    end

    -- Refus faute de chakra : la barre clignote en rouge (le remplissage de la
    -- barre de vie, pose sur toute la barre de chakra).
    local refusCk = ARK_HUD_JAUGES.Refus("chakra", now)
    if refusCk > 0 then
        COL_REFUS_CHAKRA.a = 235 * refusCk
        surface.SetMaterial(HUD_MATS.HealTop)
        surface.SetDrawColor(COL_REFUS_CHAKRA)
        surface.DrawTexturedRect(HUD_CONFIG.CHAKRA_TOP_X, HUD_CONFIG.CHAKRA_TOP_Y, HUD_CONFIG.CHAKRA_TOP_W, HUD_CONFIG.CHAKRA_TOP_H)
    end

    surface.SetMaterial(HUD_MATS.ChakraLogo)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(HUD_CONFIG.CHAKRA_LOGO_X, HUD_CONFIG.CHAKRA_LOGO_Y, HUD_CONFIG.CHAKRA_LOGO_SIZE, HUD_CONFIG.CHAKRA_LOGO_SIZE)

    local _, ckFloor = jaugeChakra:Chiffre(chakra, now)
    local maxCkFloor = math.floor(maxChakra)
    if ckFloor ~= lastCkVal or maxCkFloor ~= lastMaxCkVal then
        lastCkVal, lastMaxCkVal = ckFloor, maxCkFloor
        lastCkText = ckFloor .. " / " .. maxCkFloor
    end
    COL_TEXTE_CHAKRA.g = 255 - 200 * refusCk
    COL_TEXTE_CHAKRA.b = 255 - 200 * refusCk
    draw.SimpleText(lastCkText, "ArkHUD_Chakra", HUD_CONFIG.CHAKRA_TEXT_X, HUD_CONFIG.CHAKRA_TEXT_Y, COL_TEXTE_CHAKRA, TEXT_ALIGN_LEFT)

    local showOxygenBar = clan ~= "Hoshigaki" and ply:GetNWInt("CharacterId", 0) > 0
        and (ply:WaterLevel() >= 3 or smoothOxygen < 99.5)
    local ryosPushY = showOxygenBar and (HUD_CONFIG.OXYGEN_BEHIND_H + RSY(4)) or 0

    DrawProgressBar(
        HUD_CONFIG.HUNGER_BEHIND_X, HUD_CONFIG.HUNGER_BEHIND_Y,
        HUD_CONFIG.HUNGER_BEHIND_W, HUD_CONFIG.HUNGER_BEHIND_H,
        fracFaim,
        HUD_MATS.HungerBehind, HUD_MATS.HungerTop
    )

    if showOxygenBar then
        local fracO2 = math.Clamp(smoothOxygen / 100, 0, 1)

        DrawProgressBar(
            HUD_CONFIG.OXYGEN_BEHIND_X, HUD_CONFIG.OXYGEN_BEHIND_Y,
            HUD_CONFIG.OXYGEN_BEHIND_W, HUD_CONFIG.OXYGEN_BEHIND_H,
            fracO2,
            HUD_MATS.HungerBehind, HUD_MATS.ChakraTop,
            nil, COLOR_OXYGEN_SKY_OVERLAY
        )
    end

    surface.SetMaterial(HUD_MATS.IconRyos)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(HUD_CONFIG.RYOS_ICON_X, HUD_CONFIG.RYOS_ICON_Y + ryosPushY, HUD_CONFIG.RYOS_ICON_SIZE, HUD_CONFIG.RYOS_ICON_SIZE)

    if ryos ~= lastRyosVal then
        lastRyosVal = ryos
        lastRyosText = tostring(ryos)
    end
    draw.SimpleText(lastRyosText, "ArkHUD_Ryos", HUD_CONFIG.RYOS_TEXT_X, HUD_CONFIG.RYOS_TEXT_Y + ryosPushY, color_white, TEXT_ALIGN_LEFT)

    if level ~= lastLevelVal then
        lastLevelVal = level
        lastLevelText = "Level : " .. level
    end
    draw.SimpleText(lastLevelText, "ArkHUD_Level", HUD_CONFIG.LVL_TEXT_X, HUD_CONFIG.LVL_TEXT_Y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

end)

