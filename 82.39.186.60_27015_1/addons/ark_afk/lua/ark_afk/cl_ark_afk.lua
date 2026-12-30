-- oink.industries
-- lua source: addons/ark_afk/lua/ark_afk/cl_ark_afk.lua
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

if not CLIENT then return end

local isAFK, startTime, countdown = false, 0, 0
local scaleX, scaleY = 1, 1

local function InitHUDScaling()
    scaleX = ScrW() / 1920
    scaleY = ScrH() / 1080
end
InitHUDScaling()
hook.Add("OnScreenSizeChanged","Ark_AFK_Scale",InitHUDScaling)

local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end

net.Receive("Ark_AFK_Start", function()
    countdown = net.ReadFloat()
    startTime = CurTime()
    isAFK = true
    if IsValid(LocalPlayer()) then
        LocalPlayer():EmitSound("ark_sound/ark_error.wav", 80, 100)
    end
end)

net.Receive("Ark_AFK_Stop", function()
    isAFK = false
end)

-- Activite que les commandes de jeu ne portent pas, donc invisible pour le
-- serveur : curseur, clic ou saisie dans une fenetre, prise de parole, vue
-- libre de la camera. Sondage une fois par seconde ; un signal au plus toutes
-- les 20 s, et toutes les secondes pendant l'avertissement pour que l'alerte
-- tombe aussitot. Une activite vue pendant l'attente n'est pas perdue : elle
-- part a la fin de l'attente. Le serveur l'apprend en retard, jamais trop tot.
local curX, curY, texteSaisi, parlait = -1, -1, nil, false
local vueYaw, vuePitch = nil, 0
local clicMenu, enAttente = false, false
local dernierSignal = -math.huge

-- Un clic dans une fenetre ne deplace pas forcement le curseur : un bouton
-- « Suivant » clique plusieurs fois de suite, par exemple.
hook.Add("VGUIMousePressed", "Ark_AFK_ClicMenu", function()
    clicMenu = true
end)

-- Vue libre de la camera (style 4 de cl_ark_camera.lua) : la souris y fait
-- tourner l'orbite mais la commande part a zero, le serveur ne voit rien
-- bouger. On compare l'orbite d'une seconde a l'autre, et seulement quand la
-- camera n'est pas plaquee contre un obstacle : de pres, un simple mouvement
-- de tete ferait tourner l'angle tout seul.
local function VueLibreTournee(lp)
    if currentCamStyle ~= 4 or not ARK_GetArkCameraTPSView then
        vueYaw = nil
        return false
    end
    local vue = ARK_GetArkCameraTPSView(lp)
    local a, o = vue and vue.angles, vue and vue.origin
    if not (a and o) or o:DistToSqr(lp:EyePos()) < 3600 then
        vueYaw = nil
        return false
    end
    local tournee = vueYaw ~= nil and math.abs(math.AngleDifference(a.y, vueYaw))
        + math.abs(math.AngleDifference(a.p, vuePitch)) > 10
    vueYaw, vuePitch = a.y, a.p
    return tournee
end

timer.Create("Ark_AFK_ActiviteMenus", 1, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    -- Comme pour les touches, seul le DEBUT d'une prise de parole compte : un
    -- micro laisse ouvert en continu ne retient personne.
    local parle = lp:IsSpeaking()
    local actif = parle and not parlait
    parlait = parle

    if clicMenu then clicMenu, actif = false, true end

    -- Jeu en arriere-plan : le curseur suit alors la souris dans les autres
    -- applications (navigateur, Discord), et un texte peut changer par le
    -- code ; rien de cela ne vient du jeu. Sans ce garde, laisser un menu
    -- ouvert, ou l'ecran de selection du personnage, puis basculer ailleurs
    -- suffisait a ne jamais etre expulse. La voix, elle, compte toujours.
    if system.HasFocus() then
        if vgui.CursorVisible() then
            vueYaw = nil
            local x, y = input.GetCursorPos()
            if x ~= curX or y ~= curY then
                curX, curY, actif = x, y, true
            end
        elseif VueLibreTournee(lp) then
            actif = true
        end

        local focus = vgui.GetKeyboardFocus()
        if IsValid(focus) and focus:GetClassName() == "TextEntry" then
            local texte = focus:GetText()
            if texte ~= texteSaisi then
                texteSaisi, actif = texte, true
            end
        end
    end

    if actif then enAttente = true end
    if not enAttente then return end
    local now = RealTime()
    if now - dernierSignal < (isAFK and 1 or 20) then return end
    -- Serveur pas encore a jour : un net.Start sur un nom inconnu leverait une
    -- erreur que l'antispam lit comme une forge de paquet.
    if util.NetworkStringToID("Ark_AFK_Activite") == 0 then return end
    dernierSignal, enAttente = now, false
    net.Start("Ark_AFK_Activite")
    net.SendToServer()
end)

surface.CreateFont("ArkAFK_Title", {
    font = "Poppins SemiBold",
    size = RSY(30),
    weight = 700,
    antialias = true
})

surface.CreateFont("ArkAFK_Subtitle", {
    font = "Poppins SemiBold",
    size = RSY(24),
    weight = 500,
    antialias = true
})

-- Dessine APRES les fenetres, pas dans HUDPaint : un menu plein ecran,
-- l'ecran de selection du personnage ou un ecran noir (qui coupe tout le HUD)
-- cachaient l'alerte, et le joueur se faisait expulser sans l'avoir vue.
hook.Remove("HUDPaint", "Ark_AFK_HUD")
hook.Add("PostRenderVGUI", "Ark_AFK_HUD", function()
    if ArkCam and ArkCam.PropreStaff then return end   -- mode propre du staff ; l'alerte reste visible en écran vide (F6)
    if not isAFK then return end
    local sw, sh = ScrW(), ScrH()

    local panelW, panelH = RSX(400), RSY(110)
    local marginX = RSX(20)

    local marginY = RSY(130)

    local panelX, panelY = sw - panelW - marginX, marginY

    local elapsed = CurTime() - startTime
    local remaining = math.max(0, countdown - elapsed)
    local minutes = math.floor(remaining / 60)
    local seconds = math.floor(remaining % 60)
    local timeText = string.format("%02d:%02d", minutes, seconds)
    local ratio = remaining / countdown

    draw.RoundedBox(RSY(12), panelX, panelY, panelW, panelH, Color(20, 20, 25, 245))

    local barreLateraleW = RSX(10)
    draw.RoundedBoxEx(RSY(8), panelX, panelY, barreLateraleW, panelH, Color(220, 50, 50, 255), true, false, true, false)

    local iconSize = RSY(40)
    local iconX = panelX + barreLateraleW + RSX(15)
    local iconY = panelY + (panelH - iconSize) / 2
    draw.RoundedBox(iconSize / 2, iconX, iconY, iconSize, iconSize, Color(220, 50, 50, 255))
    draw.SimpleText("!", "ArkAFK_Subtitle", iconX + iconSize / 2, iconY + iconSize / 2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local textX = iconX + iconSize + RSX(15)
    draw.SimpleText("VOUS ÊTES AFK", "ArkAFK_Title", textX, panelY + RSY(30), Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("Déconnexion : " .. timeText, "ArkAFK_Subtitle", textX, panelY + RSY(58), Color(220, 220, 220), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local barH = RSY(10)
    local barW = panelW - (textX - panelX) - RSX(15)
    local barX = textX
    local barY = panelY + panelH - RSY(25)

    local fullW = barW * ratio

    draw.RoundedBox(barH / 2, barX, barY, barW, barH, Color(60, 60, 60, 255))

    if fullW > 0 then
        draw.RoundedBox(barH / 2, barX, barY, fullW, barH, Color(220, 50, 50, 255))
    end
end)

