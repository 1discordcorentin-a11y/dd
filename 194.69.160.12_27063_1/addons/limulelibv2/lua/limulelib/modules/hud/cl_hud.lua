-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/hud/cl_hud.lua
--[[ Module HUD — HUD custom : vie/armure animees, nom + job/argent/niveau,
     bloc munitions (chargeur/reserve/mode de tir/enrayage + "+N" ramassage),
     encadre de statut (Mojito) et indicateur micro. Remplace le HUD HL2 + DarkRP.

     Les munitions passent par LimuleLib.Weapons (sh_weapons) : aucune base
     d'armes n'est connue ici, TFA/MW/moteur sont geres par leurs adaptateurs.
     Integrations DarkRP / Mojito : optionnelles (gardees, degradent en douceur).
     Desactivation : LimuleLib.DisabledModules.hud = true (gere par le loader). ]]

LimuleLib = LimuleLib or {}
LimuleLib.HUD = LimuleLib.HUD or {}
LimuleLib.HUD.PickupTexts = LimuleLib.HUD.PickupTexts or {}

-- Toggles d'affichage (un acheteur du module peut les couper).
LimuleLib.HUD.Config = LimuleLib.HUD.Config or {
    ShowMoney = true, -- argent DarkRP a cote du job
    ShowLevel = true, -- niveau (DarkRP leveling) a cote du job
}

-- Expose ces toggles dans le menu de reglages (limule_menu).
if LimuleLib.Settings then
    LimuleLib.Settings.Register({
        id = "hud",
        name = "HUD",
        bind = LimuleLib.HUD.Config,
        options = {
            { key = "ShowMoney", name = "Afficher l'argent (DarkRP)", type = "bool", default = true },
            { key = "ShowLevel", name = "Afficher le niveau",         type = "bool", default = true },
        },
    })
end

-- Opacite de tout ce qui reste affiche une fois le HUD replie (nom, job, arme, barres) ; seuls les chiffres de munitions disparaissent tout a fait.
local MINIMIZED_OPACITY = 0.50

local HUD_SCALE = 1.0 
local HUD_PADDING = LimuleLib.UI.ScaleW(50) 
local BAR_HEIGHT = LimuleLib.UI.ScaleH(8) 
local BAR_WIDTH = LimuleLib.UI.ScaleW(250) 

local HUDState = {
    Health = 100,
    Armor = 0,
    Ammo = 0,
    AmmoReserve = 0,

    HealthFlash = 0,
    LowHealthPulse = 0,

    WeaponAlpha = 0,
    WeaponYOffset = 20,
    LastWeapon = nil,
    VoiceAlpha = 0,

    -- libelle d'indice -> { a, slide, y, slot } : etat d'animation par ligne.
    HintAnim = {},
}

local ICON_HEART = utf8.char(0xf004) 
local ICON_SHIELD = utf8.char(0xf132) 
local ICON_AMMO = utf8.char(0xf555) 

local hide = {
    ["CHudHealth"] = true,
    ["CHudBattery"] = true,
    ["CHudAmmo"] = true,
    ["CHudSecondaryAmmo"] = true,

    ["DarkRP_HUD"] = true,
    ["DarkRP_EntityDisplay"] = false, 
    ["DarkRP_LocalPlayerHUD"] = true,
    ["DarkRP_Hungermod"] = true,
    ["DarkRP_Agenda"] = true, 
    ["DarkRP_LockdownHUD"] = true, 
    ["DarkRP_ArrestedHUD"] = true,
    ["DarkRP_ChatReceivers"] = false, 
}

hook.Add("HUDShouldDraw", "LimuleLib_HideHUD", function(name)
    if hide[name] then return false end
end)

surface.CreateFont("LimuleLib_Font_HUD_Icon", {
    font = "Font Awesome 6 Free Solid", 
    size = LimuleLib.UI.ScaleH(32), 
    weight = 900,
    antialias = true,
    extended = true, 
})

surface.CreateFont("LimuleLib_Font_Voice", {
    font = "Font Awesome 6 Free Solid", 
    size = LimuleLib.UI.ScaleH(26), 
    weight = 900,
    antialias = true,
    extended = true, 
})

local mat = Matrix() 
local vecScale = Vector(1, 1, 1) 
local vecCenter = Vector(0, 0, 0)

-- LBDH perf : meme matrice d'echelle autour d'un point qu'avant, sans allouer
-- trois Vector par bloc et par image.
local vecTranslate = Vector(0, 0, 0)
local function SetScaleMatrix(originX, originY, s)
    mat:Identity()
    vecTranslate:SetUnpacked(originX, originY, 0)
    mat:Translate(vecTranslate)
    vecScale:SetUnpacked(s, s, 1)
    mat:Scale(vecScale)
    vecTranslate:SetUnpacked(-originX, -originY, 0)
    mat:Translate(vecTranslate)
end

-- Meme resultat que Color(r, g, b, a), ecrit dans une couleur reutilisee.
local function SetCol(c, r, g, b, a)
    c.r, c.g, c.b, c.a = math.min(r, 255), math.min(g, 255), math.min(b, 255), math.min(a or 255, 255)
    return c
end
local col_stat_bg, col_stat_fill = Color(255, 255, 255), Color(255, 255, 255)
local col_ammo_bg, col_sec = Color(255, 255, 255), Color(255, 200, 50)
local col_wep_name, col_wep_safe = Color(255, 255, 255), Color(255, 255, 255)

local color_white_alpha = Color(255, 255, 255, 255)
local color_accent_alpha = table.Copy(LimuleLib.UI.Colors.Accent)
local color_reserve = Color(150, 150, 150, 255)
local color_clip = Color(255, 255, 255, 255)
local color_bar_lerp = Color(255, 255, 255, 255) 
local color_text_reserve = Color(255, 255, 255, 255)
local color_text_clip = Color(255, 255, 255, 255)
-- Couleurs constantes hissées (évitent une allocation Color() par frame).
local color_overheal  = Color(100, 200, 255) -- vie > 100
local color_armor     = Color(100, 180, 255)
local color_status_bg = Color(20, 20, 25, 200)

local function DrawStatBlock(x, y, value, max, icon, color, label, alignRight, alphaMult, scaleMult)
    alphaMult = alphaMult or 1
    scaleMult = scaleMult or 1
    if alphaMult <= 0.01 then return end

    local w = BAR_WIDTH
    local h = BAR_HEIGHT

    local textValFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(56), 800) 

    local originX = alignRight and (x + w) or x
    local originY = y + h

    SetScaleMatrix(originX, originY, scaleMult)

    cam.PushModelMatrix(mat)

    local bgBaseAlpha = 20 * alphaMult
    local bgColor = SetCol(col_stat_bg, 255, 255, 255, bgBaseAlpha)

    local isCritical = false
    if icon == ICON_HEART then
        if value < 60 then isCritical = true end
    elseif max > 0 and (value / max) < 0.2 then
        isCritical = true
    end

    if isCritical then
         local pulse = math.abs(math.sin(CurTime() * 10))
         bgColor = SetCol(col_stat_bg,
            LimuleLib.UI.Colors.Danger.r,
            LimuleLib.UI.Colors.Danger.g,
            LimuleLib.UI.Colors.Danger.b,
            (20 + (pulse * 50)) * alphaMult
         )
    end

    draw.RoundedBox(h/2, x, y, w, h, bgColor) 

    local drawColor = SetCol(col_stat_fill, color.r, color.g, color.b, (color.a or 255) * alphaMult)
    local fillW = math.Clamp(value / max, 0, 1) * w
    if fillW > 1 then
        draw.RoundedBox(h/2, alignRight and (x + w - fillW) or x, y, fillW, h, drawColor)
    end

    local valStr = math.Round(value)

    local valSpacingY = LimuleLib.UI.ScaleH(5)
    local iconSpacingX = LimuleLib.UI.ScaleW(10) 
    local iconSpacingY = LimuleLib.UI.ScaleH(12) 

    local iconDrawColor = drawColor -- c'etait une copie aux memes valeurs

    if scaleMult >= 0.95 then
        if alignRight then

            draw.SimpleText(valStr, textValFont, x + w, y - valSpacingY, drawColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)

            surface.SetFont(textValFont)
            local valW, valH = surface.GetTextSize(valStr)

            draw.SimpleText(icon, "LimuleLib_Font_HUD_Icon", x + w - valW - iconSpacingX, y - valSpacingY - iconSpacingY, iconDrawColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)

        else

            draw.SimpleText(valStr, textValFont, x, y - valSpacingY, drawColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

            surface.SetFont(textValFont)
            local valW, valH = surface.GetTextSize(valStr)

            draw.SimpleText(icon, "LimuleLib_Font_HUD_Icon", x + valW + iconSpacingX, y - valSpacingY - iconSpacingY, iconDrawColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        end
    end

    cam.PopModelMatrix()
end

local HUD_CONFIG = {
    OFFSET_X = 0,               
    OFFSET_Y = 0,               

    SCALE_MAIN = 64,            
    SCALE_SECONDARY = 0.45,     

    PADDING_BETWEEN = 20,      

    BAR_WIDTH_ACTIVE = BAR_WIDTH,       
    BAR_WIDTH_INACTIVE = BAR_WIDTH * 0.4, 

    AUTO_HIDE_DELAY = 5,
}

-- Clignotement de l'indicateur de surchauffe verrouillee.
-- PERIOD : duree d'un aller-retour complet, en secondes.
-- FLOOR  : opacite minimale ; au-dessus de zero pour que l'indicateur ne
--          disparaisse jamais completement entre deux battements.
local HEAT_BLINK_PERIOD = 0.9
local HEAT_BLINK_FLOOR = 0.3

-- Espace entre la jauge de surchauffe et ce qui se trouve au-dessus dans la pile.
-- Interpole avec l'apparition de la jauge, d'ou la constante separee.
local HEAT_STACK_GAP = LimuleLib.UI.ScaleH(14)

-- Couleurs mutees en place : ces blocs tournent a chaque frame, pas la peine
-- d'allouer une Color par passage.
local heatColor = Color(255, 255, 255)
local badgeText = Color(255, 255, 255)
local nameColor = Color(255, 255, 255)
local jobColor = Color(255, 255, 255)
local wepColor = Color(255, 255, 255)

-- Reprend une couleur du theme avec un facteur d'opacite, sans allouer : on repasse ici a chaque frame.
local function tinted(dst, src, mult)
    dst.r, dst.g, dst.b = src.r, src.g, src.b
    dst.a = math.Clamp((src.a or 255) * mult, 0, 255)
    return dst
end

-- Libelles du bipied, en capitales comme tout le reste du HUD.
-- La touche qui accompagne l'invite vient de GetInputName.
local BIPOD_ACTION = "DÉPLOYER LE BIPIED"
local BIPOD_DEPLOYED = "DÉPLOYÉ"

-- Tables de travail des aides contextuelles, reutilisees : le bloc tourne a chaque
-- frame et n'a aucune raison d'allouer.
local hintSeen = {}
local hintOrder = {}

-- Aides contextuelles. 400, la graisse de Font_Body : c'est peripherique, ca ne
-- doit pas peser autant que le bloc arme.
local HINT_FONT_SIZE = 24
local HINT_FONT_WEIGHT = 400
local HINT_LINE_HEIGHT = 36

-- Affiche entre parentheses a la suite du mode de tir : "M1919 (AUTO) (SURETE)".
local SAFETY_LABEL = "Sûreté"

-- barAlphaMult est distinct de textAlphaMult : une fois replie, les chiffres tombent a zero et la barre s'arrete au plancher.
local function DrawAmmoBlock(finalRightX, baseY, subOffsetY, textAlphaMult, scaleMult, val, res, max, col, isSecondary, animVal, bigFont, smallFont, accentCol, barAlphaMult)

    scaleMult = scaleMult or 1
    barAlphaMult = barAlphaMult or 1
    local currentScaleMult = scaleMult

    if isSecondary and animVal <= 0 and max <= 0 then return end

    local originX = finalRightX

    local originY = baseY + BAR_HEIGHT

    SetScaleMatrix(originX, originY, currentScaleMult)
    cam.PushModelMatrix(mat)

    local alphaMult = animVal > 0.5 and 1 or 0.6

    local curY = Lerp(animVal, baseY + subOffsetY, baseY)

    local curAlpha = 255 * (HUDState.WeaponAlpha/255) * alphaMult

    local curTextAlpha = curAlpha * textAlphaMult

    local curScale = Lerp(animVal, HUD_CONFIG.SCALE_SECONDARY, 1.0) 

    local resStr = "/ " .. res
    local effResFont = animVal > 0.5 and "LimuleLib_Font_Subtitle" or "LimuleLib_Font_Subtitle_Small"

    surface.SetFont(effResFont)
    local rW, rH = surface.GetTextSize(resStr)

    local rY = curY - LimuleLib.UI.ScaleH(12) * curScale

    color_text_reserve.r = 200
    color_text_reserve.g = 200
    color_text_reserve.b = 200
    color_text_reserve.a = curTextAlpha

    if animVal > 0.5 and curTextAlpha > 1 then
        if res > 0 then
            draw.SimpleText(resStr, effResFont, finalRightX, rY, color_text_reserve, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        end
    end

    local clipStr = tostring(math.Round(val))
    local extra = math.Round(val - max)
    if max > -1 and val > max and extra > 0 then 
        clipStr = max .. " + " .. tostring(extra) 
    end

    local effFont = animVal > 0.5 and bigFont or smallFont
    surface.SetFont(effFont)
    local cW, cH = surface.GetTextSize(clipStr)

    local clipX = finalRightX - rW - LimuleLib.UI.ScaleW(8)

    local finalY = curY
    if animVal < 0.5 then finalY = finalY - LimuleLib.UI.ScaleH(2) end 

    if animVal > 0.5 and curTextAlpha > 1 then
        color_text_clip.r = col.r
        color_text_clip.g = col.g
        color_text_clip.b = col.b
        color_text_clip.a = curTextAlpha

        if res > 0 then
            draw.SimpleText(clipStr, effFont, clipX, finalY, color_text_clip, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        else
            draw.SimpleText(clipStr, effFont, finalRightX, finalY, color_text_clip, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        end
    end

    if max > 0 then
        local fillRatio = math.Clamp(val / max, 0, 1)

        local bW = Lerp(animVal, HUD_CONFIG.BAR_WIDTH_INACTIVE, HUD_CONFIG.BAR_WIDTH_ACTIVE)
        local bH = Lerp(animVal, LimuleLib.UI.ScaleH(3), BAR_HEIGHT)

        local bY = Lerp(animVal, curY + LimuleLib.UI.ScaleH(2), curY)

        local bgAlpha = Lerp(animVal, 5, 20) * (HUDState.WeaponAlpha/255) * barAlphaMult
        local bgColor = SetCol(col_ammo_bg, 255, 255, 255, bgAlpha)

        if max > 0 and (val / max) < 0.2 then
             local pulse = math.abs(math.sin(CurTime() * 10))
             bgColor = SetCol(col_ammo_bg,
                LimuleLib.UI.Colors.Danger.r,
                LimuleLib.UI.Colors.Danger.g,
                LimuleLib.UI.Colors.Danger.b,
                bgAlpha * (2 + pulse * 2)
             )
        end

        draw.RoundedBox(bH/2, finalRightX - bW, bY, bW, bH, bgColor)

        if fillRatio > 0 then

            local targetR, targetG, targetB
            if isSecondary then
                targetR, targetG, targetB = 255, 200, 50 
            else
                targetR, targetG, targetB = accentCol.r, accentCol.g, accentCol.b 
            end

            local baseR, baseG, baseB = col.r, col.g, col.b

            color_bar_lerp.r = Lerp(animVal, baseR, targetR)
            color_bar_lerp.g = Lerp(animVal, baseG, targetG)
            color_bar_lerp.b = Lerp(animVal, baseB, targetB)
            color_bar_lerp.a = curAlpha * barAlphaMult

            draw.RoundedBox(bH/2, finalRightX - bW, bY, bW * fillRatio, bH, color_bar_lerp)
        end
    end

    cam.PopModelMatrix()
end

hook.Add("HUDPaint", "LimuleLib_DrawHUD", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end

    -- LBDH : un addon peut demander à effacer ce HUD le temps d'un état particulier,
    -- quand il a besoin du même coin de l'écran. Premier cas : le blessé à terre, dont
    -- la carte de réanimation occupe elle aussi le bas à gauche (lbdh_reanimation).
    if hook.Run("LimuleLib.HUD.Masquer", ply) == true then return end

    local health = ply:Health()
    local armor = ply:Armor()
    local activeWep = ply:GetActiveWeapon()

    local frameTime = FrameTime() * 8

    HUDState.LastActionTime = HUDState.LastActionTime or CurTime()
    HUDState.LastRawHealth = HUDState.LastRawHealth or health
    HUDState.LastRawArmor = HUDState.LastRawArmor or armor

    if health ~= HUDState.LastRawHealth or armor ~= HUDState.LastRawArmor then
        HUDState.LastActionTime = CurTime()
    end
    HUDState.LastRawHealth = health
    HUDState.LastRawArmor = armor

    local idleTime = CurTime() - HUDState.LastActionTime
    local isIdle = idleTime > HUD_CONFIG.AUTO_HIDE_DELAY

    local ammoTargetAlpha = isIdle and 0 or 1
    HUDState.AmmoTextAlpha = math.Approach(HUDState.AmmoTextAlpha or 1, ammoTargetAlpha, FrameTime() * 4)
    local ammoFade = math.ease.InOutQuad(HUDState.AmmoTextAlpha)

    -- Meme courbe, deux fins : ce que la barre rend redondant (chiffres, nom de l'arme) va a zero, ce qui reste seul s'arrete au plancher.
    local ammoAlphaMult = ammoFade
    local idleDim = Lerp(ammoFade, MINIMIZED_OPACITY, 1)

    local targetAlpha = 1
    local maxHealth = ply:GetMaxHealth() or 100

    if isIdle and health >= maxHealth and armor <= 0 then
        targetAlpha = 0
    end

    if health <= 20 then
        targetAlpha = 1
        HUDState.LastActionTime = CurTime()
    end

    HUDState.TextAlpha = math.Approach(HUDState.TextAlpha or 1, targetAlpha, FrameTime() * 4) 
    local globalAlphaMult = math.ease.InOutQuad(HUDState.TextAlpha) 

    local targetScale = 1
    if isIdle and (health < maxHealth or armor > 0) then
        targetScale = 0.65 
    end
    HUDState.HealthScale = math.Approach(HUDState.HealthScale or 1, targetScale, FrameTime() * 4)
    local healthScaleMult = math.ease.InOutQuad(HUDState.HealthScale)

    if health < HUDState.Health then
        HUDState.HealthFlash = 150 
    end
    HUDState.HealthFlash = Lerp(1 - math.exp(-10 * FrameTime()), HUDState.HealthFlash, 0)

    HUDState.Health = Lerp(1 - math.exp(-15 * FrameTime()), HUDState.Health, health)
    HUDState.Armor = Lerp(1 - math.exp(-15 * FrameTime()), HUDState.Armor, armor)

    local leftX = HUD_PADDING
    local leftY = ScrH() - HUD_PADDING + LimuleLib.UI.ScaleH(0)

    local healthColor = color_white 
    if health < 60 then
        healthColor = LimuleLib.UI.Colors.Danger
    elseif health > 100 then
         healthColor = color_overheal
    end

    local hpY = leftY - BAR_HEIGHT
    DrawStatBlock(leftX, hpY, HUDState.Health, ply:GetMaxHealth(), ICON_HEART, healthColor, "", false, globalAlphaMult * idleDim, healthScaleMult)

    local normalNameY = hpY - LimuleLib.UI.ScaleH(100)

    local idleNameY = hpY - LimuleLib.UI.ScaleH(15)

    local targetNamePosAlpha = isIdle and 0 or 1
    HUDState.NamePosAlpha = math.Approach(HUDState.NamePosAlpha or 1, targetNamePosAlpha, FrameTime() * 4)
    local namePosMult = math.ease.InOutQuad(HUDState.NamePosAlpha)

    -- namePosMult vaut 1 en plein et 0 une fois replie : le texte s'estompe donc au rythme exact ou il retrecit.
    local dimMult = Lerp(namePosMult, MINIMIZED_OPACITY, 1)

    local currentNameY = Lerp(namePosMult, idleNameY, normalNameY)

    local targetNameScale = isIdle and 0.7 or 1.0
    HUDState.NameScaleMult = math.Approach(HUDState.NameScaleMult or 1, targetNameScale, FrameTime() * 4)
    local currentScaleMult = math.ease.InOutQuad(HUDState.NameScaleMult)

    local originX = leftX
    local originY = currentNameY

    SetScaleMatrix(originX, originY, currentScaleMult)

    cam.PushModelMatrix(mat)

    local nameFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(40), 700)
    draw.SimpleText(LimuleLib.UI.Upper(ply:Nick()), nameFont, originX, originY,
        tinted(nameColor, LimuleLib.UI.Colors.Text, dimMult), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

    if currentScaleMult > 0.95 then
        local jobName = "Autres"
        if DarkRP then jobName = ply:getDarkRPVar("job") or "" end
        if team and team.GetName then jobName = team.GetName(ply:Team()) end

        if LimuleLib.HUD.Config.ShowMoney and DarkRP and ply.getDarkRPVar then
            local money = ply:getDarkRPVar("money")
            if money then
                jobName = jobName .. " - " .. DarkRP.formatMoney(money)
            end
        end

        if LimuleLib.HUD.Config.ShowLevel then
            local level = 0
            if ply.getLevel then level = ply:getLevel()
            elseif ply.GetLevel then level = ply:GetLevel()
            elseif ply.GetDarkRPLevel then level = ply:GetDarkRPLevel()
            elseif ply.getDarkRPLevel then level = ply:getDarkRPLevel()
            elseif ply.getDarkRPVar and ply:getDarkRPVar("level") then level = ply:getDarkRPVar("level") end

            if level and level > 0 then
                jobName = jobName .. "  |  NIV. " .. level
            end
        end

        local jobFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(28), 600)
        draw.SimpleText(jobName, jobFont, originX, originY + LimuleLib.UI.ScaleH(30),
            tinted(jobColor, LimuleLib.UI.Colors.Accent, dimMult), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end

    cam.PopModelMatrix()

    if HUDState.Armor > 1 then

         local armorX = leftX + (BAR_WIDTH * healthScaleMult) + LimuleLib.UI.ScaleW(60) * healthScaleMult
         DrawStatBlock(armorX, hpY, HUDState.Armor, 100, ICON_SHIELD, color_armor, "", false, globalAlphaMult * idleDim, healthScaleMult)
    end

    if IsValid(activeWep) and not ply:InVehicle() then
        local wep = activeWep

        if HUDState.LastWeapon ~= wep then
            HUDState.WeaponAlpha = 0
            HUDState.WeaponYOffset = 30
            HUDState.LastWeapon = wep

            HUDState.AmmoScale = 1
            HUDState.AmmoFlash = 0

            HUDState.ReserveScale = 1
            HUDState.ReserveFlash = 0

            HUDState.LastRawAmmo = nil
            HUDState.LastRawReserve = nil

            --[[ Changer d'arme est une action : sans ca on rejouait l'animation
                 d'apparition sur un bloc qui restait invisible, puisque le fondu
                 d'inactivite maintenait le texte a zero.
                 Note : idleTime est calcule plus haut dans la fonction, donc ce
                 reveil prend effet a la frame suivante. Un cran de 16 ms, aucun
                 interet a compliquer le code pour le rattraper. ]]
            HUDState.LastActionTime = CurTime()

            -- Le bipied et la jauge de surchauffe appartiennent a l'arme
            -- precedente : on les coupe net plutot que de les laisser s'animer
            -- par-dessus la nouvelle, qui n'a peut-etre ni l'un ni l'autre.
            HUDState.BipodShow = 0
            HUDState.BipodMode = 0
            HUDState.HeatShow = 0
            HUDState.HeatLast = nil
        end

        HUDState.WeaponAlpha = Lerp(1 - math.exp(-10 * FrameTime()), HUDState.WeaponAlpha, 255)
        HUDState.WeaponYOffset = Lerp(1 - math.exp(-10 * FrameTime()), HUDState.WeaponYOffset, 0)

        local rightX = ScrW() - HUD_PADDING
        local rightY = ScrH() - HUD_PADDING - BAR_HEIGHT + HUDState.WeaponYOffset

        -- Munitions lues via l'abstraction : le HUD ne connait aucune base d'armes.
        local wepInfo = LimuleLib.Weapons and LimuleLib.Weapons.GetInfo(wep, ply) or nil

        local clip = wepInfo and wepInfo.clip or 0
        local maxClip = wepInfo and wepInfo.maxClip or -1
        local reserve = wepInfo and wepInfo.reserve or 0

        HUDState.AmmoScale = HUDState.AmmoScale or 1
        HUDState.AmmoFlash = HUDState.AmmoFlash or 0
        HUDState.LastRawAmmo = HUDState.LastRawAmmo or clip
        HUDState.LastRawReserve = HUDState.LastRawReserve or reserve

        -- A capturer ICI, avant que les deux blocs suivants n'ecrasent
        -- LastRawAmmo / LastRawReserve. Le reveil du HUD plus bas refaisait la
        -- comparaison apres coup, sur des valeurs deja synchronisees : le terme
        -- etait donc toujours faux et tirer ne reveillait jamais l'affichage.
        local ammoChanged = clip ~= HUDState.LastRawAmmo
        local reserveChanged = reserve ~= HUDState.LastRawReserve

        if clip ~= HUDState.LastRawAmmo then
            if clip > HUDState.LastRawAmmo then

                HUDState.AmmoScale = 1.3 
                HUDState.AmmoFlash = 150 
            else

                HUDState.AmmoScale = 1.10
            end
            HUDState.LastRawAmmo = clip
        end

        if reserve ~= HUDState.LastRawReserve then
            if reserve > HUDState.LastRawReserve then

                 HUDState.ReserveScale = 1.5
                 HUDState.ReserveFlash = 255 

                 local diff = reserve - HUDState.LastRawReserve
                 table.insert(LimuleLib.HUD.PickupTexts, {
                     amount = diff,
                     time = CurTime(),
                     lifeTime = 2,
                     startX = rightX - LimuleLib.UI.ScaleW(10),
                     startY = rightY - LimuleLib.UI.ScaleH(70)
                 })
            end
             HUDState.LastRawReserve = reserve
        end

        HUDState.AmmoScale = math.Approach(HUDState.AmmoScale, 1, FrameTime() * 1.5)
        HUDState.ReserveScale = math.Approach(HUDState.ReserveScale, 1, FrameTime() * 1.5)

        HUDState.AmmoFlash = math.Approach(HUDState.AmmoFlash, 0, FrameTime() * 600)
        HUDState.ReserveFlash = math.Approach(HUDState.ReserveFlash, 0, FrameTime() * 600)

        if clip >= 0 then
            HUDState.Ammo = Lerp(1 - math.exp(-15 * FrameTime()), HUDState.Ammo, clip)
        else
            HUDState.Ammo = 0
        end

        local secClip = (wepInfo and wepInfo.secondary and wepInfo.secondary.clip) or 0
        if secClip >= 0 then
             HUDState.SecAmmo = Lerp(1 - math.exp(-15 * FrameTime()), HUDState.SecAmmo or 0, secClip)
        else
             HUDState.SecAmmo = 0
        end

        color_white_alpha.r = 255
        color_white_alpha.g = 255
        color_white_alpha.b = 255
        color_white_alpha.a = HUDState.WeaponAlpha
        local alphaCol = color_white_alpha

        color_accent_alpha.r = LimuleLib.UI.Colors.Accent.r
        color_accent_alpha.g = LimuleLib.UI.Colors.Accent.g
        color_accent_alpha.b = LimuleLib.UI.Colors.Accent.b
        color_accent_alpha.a = HUDState.WeaponAlpha
        local accentCol = color_accent_alpha

        local isJammed = (wepInfo and wepInfo.jammed) == true

        if isJammed then

             local pulse = math.abs(math.sin(CurTime() * 8)) 

             color_accent_alpha.r = 255
             color_accent_alpha.g = 0 
             color_accent_alpha.b = 0
             color_accent_alpha.a = HUDState.WeaponAlpha * (0.5 + (pulse * 0.5))

             color_white_alpha.r = 255
             color_white_alpha.g = 50
             color_white_alpha.b = 50

        end

        color_clip.r = alphaCol.r
        color_clip.g = alphaCol.g
        color_clip.b = alphaCol.b
        color_clip.a = HUDState.WeaponAlpha

        if HUDState.AmmoFlash > 1 then
             color_clip.r = math.min(255, color_clip.r + HUDState.AmmoFlash)
             color_clip.g = math.min(255, color_clip.g + HUDState.AmmoFlash)
             color_clip.b = math.min(255, color_clip.b + HUDState.AmmoFlash)
        end
        local clipColor = color_clip

        if maxClip > -1 then

            local fireMode = wepInfo and wepInfo.fireMode or ""
            local targetMode = (wepInfo and wepInfo.secondaryActive) and 1 or 0
            -- Etat que l'abstraction expose mais que toutes les bases ne gerent
            -- pas : reste faux pour celles qui ne le remontent pas.
            local isSafe = (wepInfo and wepInfo.safe) == true

            HUDState.SwitchProgress = math.Approach(HUDState.SwitchProgress or 0, targetMode, FrameTime() * 5)

            local isBusy = (wepInfo and wepInfo.busy) == true
            HUDState.LastFireMode = HUDState.LastFireMode or fireMode
            HUDState.LastTargetMode = HUDState.LastTargetMode or targetMode

            if ammoChanged or reserveChanged or fireMode ~= HUDState.LastFireMode or targetMode ~= HUDState.LastTargetMode then
                isBusy = true
            end

            if isBusy then
                HUDState.LastActionTime = CurTime()
            end

            HUDState.LastFireMode = fireMode
            HUDState.LastTargetMode = targetMode 

            local textAlphaMult = ammoAlphaMult or 1

            local pAmmo = HUDState.Ammo 
            local pReserve = reserve
            local pMax = maxClip
            local pCol = clipColor

            local sAmmo = 0
            local sReserve = 0
            local sMax = -1
            local sCol = SetCol(col_sec, 255, 200, 50, HUDState.WeaponAlpha)

            local secondary = wepInfo and wepInfo.secondary
            if secondary then
                sAmmo = HUDState.SecAmmo or 0
                sMax = secondary.maxClip or -1
                sReserve = secondary.reserve or 0
            end

            local bigFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(HUD_CONFIG.SCALE_MAIN), 800)
            local smallFont = "LimuleLib_Font_Subtitle"

            local subOffsetY = LimuleLib.UI.ScaleH(HUD_CONFIG.PADDING_BETWEEN) 

            local finalRightX = rightX + LimuleLib.UI.ScaleW(HUD_CONFIG.OFFSET_X)
            local finalRightY = rightY + LimuleLib.UI.ScaleH(HUD_CONFIG.OFFSET_Y)

            local hasSecondary = sMax > 0
            local baseY = hasSecondary and (finalRightY - subOffsetY) or finalRightY

            if hasSecondary then
                -- Bascule animee entre l'arme principale et la secondaire
                -- (lance-grenades TFA, sous-canon MW...).
                DrawAmmoBlock(finalRightX, baseY, subOffsetY, textAlphaMult, healthScaleMult, pAmmo, pReserve, pMax, pCol, false, 1 - HUDState.SwitchProgress, bigFont, smallFont, accentCol, idleDim)
                DrawAmmoBlock(finalRightX, baseY, subOffsetY, textAlphaMult, healthScaleMult, sAmmo, sReserve, sMax, sCol, true, HUDState.SwitchProgress, bigFont, smallFont, accentCol, idleDim)
            else
                DrawAmmoBlock(finalRightX, baseY, subOffsetY, textAlphaMult, healthScaleMult, pAmmo, pReserve, pMax, pCol, false, 1, bigFont, smallFont, accentCol, idleDim)
            end

            -- Il y a une barre de munitions sous ce nom : il s'efface avec les chiffres, la barre suffit a dire qu'on est arme.
            if textAlphaMult > 0 then
                local nameY = finalRightY - LimuleLib.UI.ScaleH(75)
                local wepFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(40), 500)
                local nameStr = LimuleLib.UI.Upper(wep:GetPrintName())

                if fireMode ~= "" then
                    nameStr = nameStr .. " (" .. LimuleLib.UI.Upper(fireMode) .. ")"
                end

                --[[ La surete est une parenthese de plus, a la suite du mode de
                     tir : "M1919 (AUTO) (SURETE)". Elle garde sa couleur d'alerte,
                     donc on ne peut pas la concatener a nameStr — on la dessine a
                     part et on decale le nom de sa largeur. Le tout est aligne a
                     droite, d'ou le calcul a l'envers : la surete occupe le bord,
                     le nom se pousse vers la gauche. ]]
                local nameX = finalRightX

                if isSafe then
                    local dng = LimuleLib.UI.Colors.Danger
                    local safeStr = " (" .. LimuleLib.UI.Upper(SAFETY_LABEL) .. ")"

                    surface.SetFont(wepFont)
                    nameX = nameX - surface.GetTextSize(safeStr)

                    draw.SimpleText(safeStr, wepFont, finalRightX, nameY,
                        SetCol(col_wep_safe, dng.r, dng.g, dng.b, alphaCol.a * textAlphaMult),
                        TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
                end

                draw.SimpleText(nameStr, wepFont, nameX, nameY,
                    SetCol(col_wep_name, alphaCol.r, alphaCol.g, alphaCol.b, alphaCol.a * textAlphaMult),
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            end
        else

            -- Arme sans barre de munitions (corps a corps, outil) : le nom garde le plancher, c'est la seule chose qui reste a droite.
            local wepFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(40), 500)
            draw.SimpleText(LimuleLib.UI.Upper(wep:GetPrintName()), wepFont, rightX, rightY,
                tinted(wepColor, alphaCol, idleDim or 1), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        end
        --[[ Indicateurs de combat, bas centre.
             Ce qui doit sauter aux yeux pendant un engagement va ici ; le bloc
             arme du coin droit reste du contexte (nom, mode, munitions). La pile
             monte depuis la ligne d'enrayage. Aucun de ces elements ne suit le
             fade d'inactivite : une arme enrayee ou en surchauffe doit rester
             visible meme si le joueur ne fait rien. ]]
        if IsValid(wep) then
            local cx = ScrW() / 2
            local cy = ScrH() - HUD_PADDING - LimuleLib.UI.ScaleH(5)

            -- heat est nil quand l'arme n'a pas de surchauffe : rien a dessiner.
            local heat = wepInfo and wepInfo.heat

            --[[ Sur une arme a surchauffe, l'enrayage EST la surchauffe : ARC9
                 pose SetJammed(true) quand la chaleur plafonne. Afficher les deux
                 messages ferait doublon, et la jauge est la plus informative des
                 deux — elle montre aussi la descente. ARC9 applique exactement la
                 meme regle chez lui (cl_hud.lua, l'indice d'enrayage est saute
                 quand l'arme a Overheat). ]]
            if isJammed and not heat then
                local jamFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(40), 700)
                local pulse = math.abs(math.sin(CurTime() * 8))

                draw.SimpleText("ARME ENRAYÉE", jamFont, cx, cy,
                    Color(255, 0, 0, 255 * (0.5 + pulse * 0.5)), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

                cy = cy - LimuleLib.UI.ScaleH(46)
            end

            --[[ Apparition / disparition de la jauge.
                 L'animation pilote l'OPACITE mais aussi la HAUTEUR RESERVEE dans
                 la pile : sans ca, l'arrivee de la barre faisait sauter d'un cran
                 tout ce qui est au-dessus. En interpolant l'espace, le texte du
                 bipied glisse au lieu de sauter.
                 On memorise la derniere valeur de chaleur pour pouvoir dessiner la
                 barre pendant sa disparition, y compris quand l'arme n'a plus de
                 surchauffe du tout (heat repasse a nil au changement d'arme). ]]
            local heatVisible = heat ~= nil and heat > 0.02
            if heatVisible then HUDState.HeatLast = heat end

            HUDState.HeatShow = LimuleLib.UI.Lerp(HUDState.HeatShow or 0, heatVisible and 1 or 0, 12)
            local heatShow = HUDState.HeatShow

            if heatShow > 0.01 and HUDState.HeatLast then
                local shown = HUDState.HeatLast
                local locked = heatVisible and wepInfo.heatLocked
                local acc, dng = LimuleLib.UI.Colors.Accent, LimuleLib.UI.Colors.Danger

                -- Clignotement du verrouillage : onde triangulaire adoucie par une
                -- ease in/out, pas un abs(sin). Le sinus redresse pique aux deux
                -- extremes et rebondit sec sur zero ; la ease donne une respiration
                -- qui reste lisible longtemps sans devenir agressive.
                local pulse = 1
                if locked then
                    local t = (CurTime() % HEAT_BLINK_PERIOD) / HEAT_BLINK_PERIOD
                    local tri = t < 0.5 and (t * 2) or (2 - t * 2)
                    pulse = HEAT_BLINK_FLOOR + math.ease.InOutQuad(tri) * (1 - HEAT_BLINK_FLOOR)
                end

                -- Barre du toolkit plutot que deux DrawRect : coins arrondis et
                -- fond coherents avec le reste de l'UI, et l'alpha pilote tout
                -- d'un coup pour le clignotement.
                local bw = LimuleLib.UI.ScaleW(260)
                local bh = LimuleLib.UI.ScaleH(10)

                heatColor.r = Lerp(shown, acc.r, dng.r)
                heatColor.g = Lerp(shown, acc.g, dng.g)
                heatColor.b = Lerp(shown, acc.b, dng.b)

                -- Glisse depuis le bas en apparaissant, comme le bipied.
                local by = cy - bh + LimuleLib.UI.ScaleH(8) * (1 - heatShow)

                LimuleLib.UI.DrawProgressBar(cx - bw / 2, by, bw, bh, shown, nil, heatColor,
                    255 * pulse * heatShow)

                cy = cy - (bh + HEAT_STACK_GAP) * heatShow

                if locked then
                    local hotFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(24), 700)
                    draw.SimpleText("SURCHAUFFE", hotFont, cx, cy,
                        Color(dng.r, dng.g, dng.b, 255 * pulse * heatShow), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

                    cy = cy - LimuleLib.UI.ScaleH(28)
                end
            end

            --[[ Le bipied est passe dans les hints a gauche, cote GetHints.
                 On garde l'ancienne version sous le coude, elle ne tourne plus.
                 Le niveau du bloc est monte d'un cran parce que le code commente
                 contient lui-meme des commentaires longs. ]]--
            --[==[
            local bipOn = (wepInfo and wepInfo.bipod) == true
            local bipReady = (wepInfo and wepInfo.bipodAvailable) == true
            local bipVisible = bipOn or bipReady

            --[[ Le bipied qui devient deployable est un EVENEMENT : il doit
                 reveiller le HUD au meme titre qu'un tir ou un changement d'arme.
                 Sans ca l'invite naissait invisible, parce que CanBipod exige
                 d'etre a l'arret — soit exactement les conditions dans lesquelles
                 le fondu d'inactivite a deja tout efface.
                 On ne reveille que sur le FRONT montant : le maintenir eveille
                 tant qu'on longe un rebord empecherait le HUD de s'effacer. ]]
            if bipVisible and not HUDState.BipodWasVisible then
                HUDState.LastActionTime = CurTime()
            end
            HUDState.BipodWasVisible = bipVisible

            HUDState.BipodShow = LimuleLib.UI.Lerp(HUDState.BipodShow or 0, bipVisible and 1 or 0, 14)
            HUDState.BipodMode = LimuleLib.UI.Lerp(HUDState.BipodMode or 0, bipOn and 1 or 0, 11)

            local show, mode = HUDState.BipodShow, HUDState.BipodMode

            if show > 0.01 then
                local acc = LimuleLib.UI.Colors.Accent
                -- Upper comme le mode de tir et le nom d'arme ailleurs dans le HUD.
                local key = LimuleLib.UI.Upper(LimuleLib.UI.GetInputName("+attack2", "CD"))

                --[[ Texte nu, sans fond, tout en capitales comme le reste du HUD.
                     La hierarchie passe par la COULEUR : l'action en blanc (c'est
                     elle qui compte), la touche en dore comme information de
                     service, un filet fin entre les deux.

                     Ce bloc SUIT le fondu global du HUD (globalAlphaMult) :
                     contrairement a l'enrayage et a la surchauffe qui sont des
                     alertes et restent affiches, le bipied est une commodite et
                     disparait avec le reste quand le HUD s'efface. ]]
                local promptFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(26), 700)

                surface.SetFont(promptFont)
                local kw, kh = surface.GetTextSize(key)
                local aw = surface.GetTextSize(BIPOD_ACTION)

                local sep = LimuleLib.UI.ScaleW(14)
                local wReady = kw + sep * 2 + aw

                local alpha = show * globalAlphaMult
                local y = cy + LimuleLib.UI.ScaleH(10) * (1 - show) -- monte en apparaissant

                --[[ Fondu SEQUENCE, pas croise. Avec un croise lineaire les deux
                     contenus s'affichent a 50 % au meme moment, au meme endroit,
                     et se superposent en bouillie illisible a mi-course. Ici le
                     sortant a disparu avant que l'entrant commence. ]]
                local aReady = math.Clamp(1 - mode * 2, 0, 1) * alpha
                local aOn = math.Clamp(mode * 2 - 1, 0, 1) * alpha

                if aReady > 0.01 then
                    local bx = cx - wReady / 2

                    badgeText.r, badgeText.g, badgeText.b, badgeText.a = acc.r, acc.g, acc.b, 255 * aReady
                    draw.SimpleText(key, promptFont, bx, y, badgeText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

                    surface.SetDrawColor(255, 255, 255, 55 * aReady)
                    surface.DrawRect(bx + kw + sep - LimuleLib.UI.ScaleW(1), y - kh + LimuleLib.UI.ScaleH(4),
                        LimuleLib.UI.ScaleW(1), kh - LimuleLib.UI.ScaleH(8))

                    badgeText.r, badgeText.g, badgeText.b, badgeText.a = 255, 255, 255, 235 * aReady
                    draw.SimpleText(BIPOD_ACTION, promptFont, bx + kw + sep * 2, y, badgeText,
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
                end

                if aOn > 0.01 then
                    badgeText.r, badgeText.g, badgeText.b, badgeText.a = acc.r, acc.g, acc.b, 255 * aOn
                    draw.SimpleText(BIPOD_DEPLOYED, promptFont, cx, y, badgeText, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
                end
            end
            ]==]
        end

        --[[ Aides contextuelles, a l'emplacement d'ARC9 : bord gauche, centrees
             verticalement. Meme grammaire que l'invite du bipied — touche en dore,
             filet, action en blanc — pour que tout ce qui apprend une touche se
             ressemble d'un bout a l'autre du HUD.

             Elles suivent le fondu global, sauf celles marquees `alert` : le cycle
             manuel bloque le tir, il doit se voir meme quand le joueur ne fait
             rien, comme l'enrayage. ]]
        --[[ Chaque indice garde son propre etat d'animation, indexe par son libelle.
             Trois choses bougent :
               a      opacite, pour que rien n'apparaisse ni ne disparaisse d'un coup
               slide  glissement depuis la gauche a l'apparition
               y      position verticale, animee elle aussi

             La position est le point important : sans elle, un indice qui s'ajoute
             au-dessus d'un autre fait sauter toute la pile d'un cran. La hauteur du
             bloc est la SOMME DES OPACITES et pas le nombre d'entrees, donc il se
             recentre progressivement pendant qu'une ligne s'efface. ]]
        local hints = wepInfo and wepInfo.hints
        local anim = HUDState.HintAnim

        table.Empty(hintSeen)

        if hints then
            for i, hint in ipairs(hints) do
                local key = hint.action
                hintSeen[key] = true

                local st = anim[key]
                if not st then
                    st = { a = 0, slide = 1, y = nil }
                    anim[key] = st

                    --[[ Un hint qui apparait est un evenement, il reveille le HUD.
                         Sans ca il naissait invisible : CanBipod exige d'etre a
                         l'arret, donc l'invite du bipied tombait toujours pendant
                         le fondu d'inactivite. Effet a la frame suivante, idleTime
                         est calcule plus haut — 16 ms, personne ne le voit. ]]--
                    HUDState.LastActionTime = CurTime()
                end

                st.hint, st.slot, st.alive = hint, i, true
            end
        end

        -- Les indices disparus s'effacent au lieu d'etre retires seance tenante.
        local order, total = hintOrder, 0
        table.Empty(order)

        for key, st in pairs(anim) do
            st.a = LimuleLib.UI.Lerp(st.a, hintSeen[key] and 1 or 0, 12)
            st.slide = LimuleLib.UI.Lerp(st.slide, hintSeen[key] and 0 or 1, 12)

            if st.a < 0.01 and not hintSeen[key] then
                anim[key] = nil
            else
                order[#order + 1] = st
                total = total + st.a
            end
        end

        if #order > 0 then
            table.sort(order, function(a, b) return (a.slot or 99) < (b.slot or 99) end)

            local hintFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(HINT_FONT_SIZE), HINT_FONT_WEIGHT)
            local lineH = LimuleLib.UI.ScaleH(HINT_LINE_HEIGHT)
            local sep = LimuleLib.UI.ScaleW(10)
            local hx = LimuleLib.UI.ScaleW(24)

            surface.SetFont(hintFont)

            local cursor = ScrH() / 2 - (total * lineH) / 2

            for _, st in ipairs(order) do
                local hint = st.hint
                local targetY = cursor + (st.a * lineH) / 2
                cursor = cursor + st.a * lineH

                -- Premiere apparition : on se pose directement a la bonne hauteur,
                -- sinon la ligne traverse l'ecran depuis 0.
                st.y = st.y and LimuleLib.UI.Lerp(st.y, targetY, 12) or targetY

                local base = hint.alert and 255 or (255 * globalAlphaMult)
                local alpha = base * st.a

                if alpha > 1 then
                    local x = hx - LimuleLib.UI.ScaleW(14) * st.slide

                    -- "E + CLIC DROIT" quand la base impose une combinaison faute
                    -- de touche dediee assignee.
                    local keys = ""
                    for k2, bind in ipairs(hint.binds or {}) do
                        keys = keys .. (k2 > 1 and " + " or "")
                            .. LimuleLib.UI.Upper(LimuleLib.UI.GetInputName(bind, "?"))
                    end

                    local kw = surface.GetTextSize(keys)
                    local col = hint.alert and LimuleLib.UI.Colors.Danger or LimuleLib.UI.Colors.Accent

                    badgeText.r, badgeText.g, badgeText.b, badgeText.a = col.r, col.g, col.b, alpha
                    draw.SimpleText(keys, hintFont, x, st.y, badgeText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                    surface.SetDrawColor(255, 255, 255, 55 * (alpha / 255))
                    surface.DrawRect(x + kw + sep, st.y - LimuleLib.UI.ScaleH(9),
                        LimuleLib.UI.ScaleW(1), LimuleLib.UI.ScaleH(18))

                    badgeText.r, badgeText.g, badgeText.b, badgeText.a = 255, 255, 255, alpha * 0.9
                    draw.SimpleText(hint.action, hintFont, x + kw + sep * 2, st.y, badgeText,
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
        end

        for k, v in pairs(LimuleLib.HUD.PickupTexts) do
            local life = CurTime() - v.time
            if life > v.lifeTime then
                LimuleLib.HUD.PickupTexts[k] = nil
            else
                local progress = life / v.lifeTime
                local alpha = 255 * (1 - math.pow(progress, 2)) 
                local yOffset = progress * LimuleLib.UI.ScaleH(60)
                local font = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(26), 700)
                draw.SimpleText("+" .. v.amount, font, v.startX, v.startY - yOffset, Color(46, 204, 113, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            end
        end
    end

    -- Statut Actif/Passif (Top Right)
    local statusStr = Mojito and Mojito.HUD and Mojito.HUD.globalStatus
    if statusStr then
        statusStr = LimuleLib.UI.Upper(statusStr)
        local posY = LimuleLib.UI.ScaleH(50) + LimuleLib.UI.ScaleH(15)

        local titleFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(14), 700)
        local titleStr = "ACTIVITÉ DU FRONT"
        surface.SetFont(titleFont)
        local titleW, titleH = surface.GetTextSize(titleStr)
        draw.SimpleText(titleStr, titleFont, ScrW() - HUD_PADDING, posY - titleH - LimuleLib.UI.ScaleH(4), LimuleLib.UI.Colors.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)

        local statusFont = LimuleLib.UI.GetFont(LimuleLib.UI.ScaleH(20), 800)
        surface.SetFont(statusFont)
        local txtW, txtH = surface.GetTextSize(statusStr)

        local paddingW = LimuleLib.UI.ScaleW(15)
        local paddingH = LimuleLib.UI.ScaleH(8)

        local boxW = txtW + (paddingW * 2)
        local boxH = txtH + (paddingH * 2)

        local posX = ScrW() - HUD_PADDING - boxW

        -- Background
        draw.RoundedBox(4, posX, posY, boxW, boxH, color_status_bg)

        -- Border Color
        local statusColor = LimuleLib.UI.Colors.Accent
        local lowerStatus = string.lower(statusStr)
        if string.find(lowerStatus, "hosilité") or string.find(lowerStatus, "hostilité") or string.find(lowerStatus, "attaque") then
            statusColor = LimuleLib.UI.Colors.Danger
        elseif string.find(lowerStatus, "trêve") or string.find(lowerStatus, "formation") or string.find(lowerStatus, "ceremonie") then
            statusColor = LimuleLib.UI.Colors.Success
        end

        surface.SetDrawColor(statusColor)
        surface.DrawOutlinedRect(posX, posY, boxW, boxH, 1)

        -- Text
        draw.SimpleText(statusStr, statusFont, posX + boxW / 2, posY + boxH / 2, color_white_alpha, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- Indicateur de micro vocal (Centre Bas)
    local isSpeaking = ply.IsSpeaking and ply:IsSpeaking()
    HUDState.VoiceAlpha = math.Approach(HUDState.VoiceAlpha or 0, isSpeaking and 255 or 0, FrameTime() * 1000)

    if HUDState.VoiceAlpha > 0 then
        local iconMic = utf8.char(0xf130)
        local colors = LimuleLib.UI.Colors

        -- Positionné au milieu en bas sans overlap avec le reste du HUD
        local micX = ScrW() * .97
        local micY = ScrH() / 2 -- Monté plus haut pour éviter les superpositions
        local boxSize = LimuleLib.UI.ScaleH(54) -- Boîte carrée pour un cercle parfait

        local currentAlpha = (HUDState.VoiceAlpha / 255)

        -- Fond sombre circulaire (RoundedBox avec un rayon égal à la moitié de sa taille)
        local bgCol = Color(20, 20, 25, 220 * currentAlpha)
        draw.RoundedBox(boxSize / 2, micX - boxSize / 2, micY - boxSize / 2, boxSize, boxSize, bgCol)

        -- Icône Font Awesome du microphone colorée en blanc
        local micCol = Color(255, 255, 255, 255 * currentAlpha)
        draw.SimpleText(iconMic, "LimuleLib_Font_Voice", micX, micY, micCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)
