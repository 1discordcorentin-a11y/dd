-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_94b9142b9e16.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/opti_sunset_jailsys/lua/","sunset_jail/sh_config.lua",[=[
--[[
    SunsetEasyRP - Jail System V2
    Configuration partagee
]]--

SJail = SJail or {}
SJail.Config = SJail.Config or {}

-- Mode debug : active les prints verbeux (a laisser sur false en production)
SJail.Config.Debug = false

-- Grades admin autorises
SJail.Config.AdminRanks = {
    ["superadmin"] = true,
    ["responsablestaff"] = true,
    ["adminsnr"] = true,
    ["admin"] = true,
    ["adminjnr"] = true,
    ["chefmodo"] = true,
    ["supermodo"] = true,
    ["modosnr"] = true,
    ["modo"] = true,
    ["modojnr"] = true,
    ["modostg"] = true
}

-- Commande pour ouvrir le menu jail
SJail.Config.JailCommand = "!sjail"

-- Commande pour unjail un joueur
SJail.Config.UnjailCommand = "!sunjail"

-- Position de la jail (hors map)
SJail.Config.JailPos = Vector(-19947, 2123, -6327)

-- Distance max avant teleportation forcee
SJail.Config.MaxDistance = 500 ^ 2

-- Argent gagne par minute en jail
SJail.Config.MoneyPerMinute = 500

-- Temps entre chaque gain d'argent (en secondes)
SJail.Config.MoneyInterval = 60

-- Mute le chat en jail
SJail.Config.MuteChatWhileJailed = true

-- Prefixes autorises en jail
SJail.Config.ChatMuteWhitelist = { "/report", "@", "!ticket" }
]=])
A("addons/opti_sunset_jailsys/lua/","sunset_jail/shared/sh_functions.lua",[=[
--[[
    SunsetEasyRP - Jail System V2
    Shared Functions
]]--

-- Print conditionnel : n'affiche que si le mode debug est actif.
-- Evite le flood console / I/O sur un serveur charge (100 joueurs).
function SJail:DebugPrint(...)
    if SJail.Config and SJail.Config.Debug then
        print(...)
    end
end

function SJail:CheckPlayerBySteamID(steamid)
    if not isstring(steamid) then return nil end
    
    for _, ply in ipairs(player.GetAll()) do
        if ply:SteamID() == steamid then
            return ply
        end
    end
    
    return nil
end

function SJail:CheckPlayerByName(sName)
    if not isstring(sName) then return nil end

    sName = sName:Trim():lower()
    
    if sName:find('"') then
        sName = sName:gsub('"', '')
    elseif sName:find('_') then
        sName = sName:gsub("_", " ")
    end

    for _, p in ipairs(player.GetAll()) do
        if p:Nick():lower():find(sName) or p:SteamID():lower():find(sName) then
            return p
        end
    end
    
    return nil
end

-- Normalise un SteamID en SteamID64.
-- Accepte le format STEAM_X:Y:Z (ID32) ou un SteamID64 (17 chiffres).
-- Retourne nil si l'entree n'est pas un SteamID valide.
function SJail:NormalizeToSteamID64(input)
    if not isstring(input) then return nil end

    input = string.Trim(input)
    if input == "" then return nil end

    -- SteamID64 : suite de 17 chiffres (ex: 76561198XXXXXXXXX)
    if string.match(input, "^%d+$") then
        if #input == 17 then
            return input
        end
        return nil
    end

    -- SteamID classique STEAM_X:Y:Z -> conversion en SteamID64
    if string.match(input, "^STEAM_%d+:[01]:%d+$") then
        local sid64 = util.SteamIDTo64(input)
        if sid64 and sid64 ~= "0" and #tostring(sid64) == 17 then
            return tostring(sid64)
        end
    end

    return nil
end

function SJail:FormatTime(seconds)
    local hours = math.floor(seconds / 3600)
    local mins = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60
    
    if hours > 0 then
        return string.format("%dh %02dm %02ds", hours, mins, secs)
    elseif mins > 0 then
        return string.format("%dm %02ds", mins, secs)
    else
        return string.format("%ds", secs)
    end
end
]=])
A("addons/opti_sunset_jailsys/lua/","sunset_jail/shared/sh_meta.lua",[=[
--[[
    SunsetEasyRP - Jail System V2
    Shared Meta Functions
]]--

local PLAYER = FindMetaTable("Player")

function PLAYER:GetJailTime()
    return self:GetNWInt("SJail:TimeJail", 0)
end

function PLAYER:IsJailed()
    return self:GetNWBool("SJail:InJail", false)
end

function PLAYER:GetJailReason()
    return self:GetNWString("SJail:ReasonJail", "Aucune raison")
end

function PLAYER:GetJailStaff()
    return self:GetNWString("SJail:StaffName", "Inconnu")
end

function PLAYER:GetJailMoney()
    return self:GetNWInt("SJail:MoneyEarned", 0)
end
]=])
A("addons/opti_sunset_lockpick/lua/","sunset_lockpick/client/cl_hooks.lua",[=[
-- Check if the player press his mouse when his lockpicking
hook.Add("VGUIMousePressed", "SLP:VGUIMousePressed", function(vPanel, iMouse)

    if not IsValid(SLP.vLockpickMenu) then return end
    local vFrame = SLP.vLockpickMenu

    if iMouse == MOUSE_LEFT then
        vFrame:CheckPosition()
    elseif iMouse == MOUSE_RIGHT then
        vFrame:Fail()
    end

end)]=])
A("addons/opti_sunset_lockpick/lua/","sunset_lockpick/client/cl_interfaces.lua",[=[
-- Open the main menu
function SLP:OpenLockpickMenu(eEntity)

    if not IsValid(eEntity) or not SLP.Config.EntitiesLockpicked[eEntity:GetClass()] then return end

    if IsValid(self.vLockpickMenu) then
        self.vLockpickMenu:Remove()
    end

    local iLockProgress = CurTime() + SLP.Config.LockTime
    local vFrame = vgui.Create("EditablePanel")
    vFrame:SetSize(Sunset:RX(280), Sunset:RY(280))
    vFrame:Center()
    vFrame:MakePopup()
    vFrame:SetAlpha(0)
    vFrame.cColor = color_white
    vFrame.iAngle = 0
    vFrame.bPressed = false
    vFrame.iRadius = 105
    function vFrame:Paint(w, h)

        local iProgress = math.Clamp((iLockProgress - CurTime()) / SLP.Config.LockTime, 0, 1)
        Sunset:DrawDisc(w/2, h/2, w / 2, 360, ColorAlpha(Sunset:GetColor("black_bg1"), 210))

        self.iRadius = Lerp(FrameTime() * 5, self.iRadius, (self.bPressed and 114 or 105))

        Sunset:DrawArc(w / 2, h/2, Sunset:RX(self.iRadius), Sunset:RX(14), 320, ColorAlpha(color_white, 30), -199)
        Sunset:DrawArc(w / 2, h/2, Sunset:RX(105), Sunset:RX(14), 34, ColorAlpha(self.cColor, 150), -162)

        surface.SetDrawColor(ColorAlpha(color_white, 150))
        surface.SetMaterial(Sunset:GetMaterial("lockpick"))
        surface.DrawTexturedRect(Sunset:RX(40), h/2 - Sunset:RY(100), Sunset:RX(200), Sunset:RY(200))

        Sunset:DrawStencilMask(function()
        
            surface.SetDrawColor(ColorAlpha(Sunset:GetColor("black_bg1"), 240))
            surface.SetMaterial(Sunset:GetMaterial("lockpick"))
            surface.DrawTexturedRect(Sunset:RX(40), h/2 - Sunset:RY(100), Sunset:RX(200), Sunset:RY(200))
            
        end, function()
            draw.RoundedBox(0, w / 2 - Sunset:RX(100), h/2 - Sunset:RY(90), Sunset:RX(200), Sunset:RY(iProgress * 180), ColorAlpha(Sunset:GetColor("black_bg1"), 240))
        end)

        if not self.bPressed then self.iAngle = self.iAngle + FrameTime() * SLP.Config.SpeedLock end
        if self.iAngle >= 360 then self.iAngle = 0 end

        Sunset:DrawArc(w / 2, h/2, Sunset:RX((self.bPressed and (vFrame:PassInArc() and 105 or self.iRadius) or 105)), Sunset:RX(14), 4, self.cColor, -self.iAngle)
        if iProgress == 0 then return self:Success() end

    end
    function vFrame:PassInArc()

        local iStart = 160
        local iEnd = iStart + 40
    
        local iAngle = self.iAngle % 360
    
        if iEnd > iStart then
            return iAngle >= iStart and iAngle <= iEnd
        else
            return iAngle >= iStart or iAngle <= iEnd
        end

    end    
    function vFrame:Success()

        self:AlphaTo(0, 0.3, 0, function()

            net.Start("SLP:ActionsLockpick")
                net.WriteEntity(eEntity)
                net.WriteBool(true)
            net.SendToServer()

            self:Remove()

        end)

    end
    function vFrame:Fail()
            
        self:AlphaTo(0, 0.3, 0, function()

            self:Remove()
            notification.AddLegacy("Vous avez arrêté de crocheter la serrure.", 1, 5)

            net.Start("SLP:ActionsLockpick")
                net.WriteEntity(eEntity)
                net.WriteBool(false)
            net.SendToServer()

        end)

    end
    function vFrame:CheckPosition()

        if vFrame:PassInArc() then
            iLockProgress = iLockProgress - SLP.Config.TimeLoose
        end

        self.cColor = (vFrame:PassInArc() and Sunset:GetColor("green_bg2") or Sunset:GetColor("red_bg2"))
        self.bPressed = true
        self.iAngle = self.iAngle

        timer.Simple(0.4, function() 

            if IsValid(self) then 

                self.cColor = color_white
                self.iAngle = self.iAngle + FrameTime() * 150
                self.bPressed = false

            end 

        end)

    end

    vFrame:AlphaTo(255, 0.3, 0)
    self.vLockpickMenu = vFrame

end]=])
A("addons/opti_sunset_lockpick/lua/","sunset_lockpick/client/cl_network.lua",[=[
-- When a player want to lockpick a door
net.Receive("SLP:ActionsLockpick", function()

    local iAction = net.ReadUInt(8)
    local eEntity = net.ReadEntity()

    if iAction == 1 then -- Open the menu
        SLP:OpenLockpickMenu(eEntity)
    end

end)]=])
A("addons/opti_sunset_lockpick/lua/","sunset_lockpick/sh_config.lua",[=[
SLP = SLP or {}
SLP.Config = SLP.Config or {}

-- Time before the number is hidden
SLP.Config.TimeBeforeHide = 2.5

-- Distance to hack the entity
SLP.Config.DistanceHack = 100 ^ 2

-- Time loose by successfull lockpick
SLP.Config.TimeLoose = 2

-- Speed the lockpick
SLP.Config.SpeedLock = 300

-- Time to lockpick a door
SLP.Config.LockTime = 20

-- [ANTI-EXPLOIT] Temps minimum (secondes) imposé CÔTÉ SERVEUR avant d'accepter
-- un crochetage réussi. Empêche le déverrouillage instantané par un client triché.
-- Doit rester sous le temps minimum réellement atteignable par un joueur légitime
-- (~9 s en jeu normal). 3 s laisse une grande marge sans jamais rejeter un vrai joueur.
-- Rejet SILENCIEUX (aucun message/print) pour ne pas révéler la sécurité au tricheur.
SLP.Config.MinServerLockTime = 3

-- [ANTI-SPAM] Délai minimum (secondes) entre deux paquets réseau de crochetage
-- traités par joueur. Bloque le flood du net message (DoS / spam de logs).
SLP.Config.NetCooldown = 0.5

-- Entity who can be lockpicked
SLP.Config.EntitiesLockpicked = {
    ["prop_door_rotating"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        eEntity:keysUnLock()

        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté la porte !")

    end,
    ["func_door"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        eEntity:keysUnLock()

        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté la porte !")

    end,
    ["func_door_rotating"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        eEntity:keysUnLock()

        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté la porte !")

    end,
    ["prop_vehicle_jeep"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        eEntity:keysUnLock()

        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté ce véhicule !")

    end,
    ["player"] = function(eEntity, pPlayer)
    if not IsValid(eEntity) then return end

    local did = false

    -- Compat RHC (ton code d’origine)
    if eEntity.CleanUpRHC then
        eEntity:CleanUpRHC(true)
        did = true
    end
    if eEntity.RHC_IsArrested and eEntity:RHC_IsArrested() and eEntity.RHC_UnArrest then
        eEntity:RHC_UnArrest(pPlayer)
        did = true
    end

    -- APIs courantes d'autres menottes
    if not did and eEntity.Uncuff then local ok = pcall(eEntity.Uncuff, eEntity, pPlayer); if ok then did = true end end
    if not did and eEntity.UnCuff then local ok = pcall(eEntity.UnCuff, eEntity, pPlayer); if ok then did = true end end
    if not did and eEntity.RemoveHandcuffs then local ok = pcall(eEntity.RemoveHandcuffs, eEntity, pPlayer); if ok then did = true end end
    if not did and eEntity.SetCuffed then local ok = pcall(eEntity.SetCuffed, eEntity, false); if ok then did = true end end

    -- Namespaces possibles
    if not did and GMSPolice and GMSPolice.Uncuff then local ok = pcall(GMSPolice.Uncuff, GMSPolice, eEntity, pPlayer); if ok then did = true end end
    if not did and GMS_Police and GMS_Police.Uncuff then local ok = pcall(GMS_Police.Uncuff, GMS_Police, eEntity, pPlayer); if ok then did = true end end
    if not did and GMPolice  and GMPolice.Uncuff  then local ok = pcall(GMPolice.Uncuff,  GMPolice,  eEntity, pPlayer); if ok then did = true end end

    -- Fallback : on descend les flags NW si aucune API n'a fonctionné
    if not did then
        if eEntity.SetNWBool then
            eEntity:SetNWBool("rhc_cuffed", false)
            eEntity:SetNWBool("weapon_rpt_cuffed", false)
            eEntity:SetNWBool("GMSPolice_Cuffed", false)
            eEntity:SetNWBool("handcuffed", false)
            eEntity:SetNWBool("Cuffed", false)
        end
        if eEntity.SetNWInt then
            eEntity:SetNWInt("weapon_rpt_cuffed", 0)
        end
        if eEntity.SetNWEntity then
            eEntity:SetNWEntity("GMS_CuffEntity", NULL)
            eEntity:SetNWEntity("CuffEntity", NULL)
            eEntity:SetNWEntity("HandcuffEntity", NULL)
        end
        did = true
    end

    if DarkRP and DarkRP.notify then
        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté ces menottes !")
    end
    end,

    ["tbfy_pdr_lock"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        if eEntity:GetNWBool("Lockpicked", false) then return end

        eEntity:Unlock()
        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté le cadenas !")

    end,
    ["tbfy_pdr_depositbox"] = function(eEntity, pPlayer)

        if not IsValid(eEntity) then return end
        if eEntity:GetNWBool("Lockpicked", false) then return end

        eEntity:OpenDepositbox()
        DarkRP.notify(pPlayer, 0, 5, "Vous avez crocheté le petit coffre !")

    end,
}]=])
A("addons/opti_sunset_medicmod/lua/","sunset_medicmod/client/cl_hooks.lua",[=[
local tPoisonEffect = {

	[ "$pp_colour_addr" ] = 0.3,
	[ "$pp_colour_addg" ] = 0.3,
	[ "$pp_colour_addb" ] = 0,
	[ "$pp_colour_brightness" ] = 0,
	[ "$pp_colour_contrast" ] = 1,
	[ "$pp_colour_colour" ] = 0.8,
	[ "$pp_colour_mulr" ] = 0,
	[ "$pp_colour_mulg" ] = 0,
	[ "$pp_colour_mulb" ] = 0

}

-- Like GTA V death
local cColorModel = {r = 0.239, g = 0.340, b = 0.409}
local iColorPlus = 0.1
local iColorMinus = 2.5

local tAliveEffect = {

    [ "$pp_colour_addr" ] = cColorModel.r * iColorPlus * iColorMinus,
    [ "$pp_colour_addg" ] = cColorModel.g * iColorPlus * iColorMinus,
    [ "$pp_colour_addb" ] = cColorModel.b * iColorPlus * iColorMinus,
    [ "$pp_colour_brightness" ] = 0,
    [ "$pp_colour_contrast" ] = 0.6,
    [ "$pp_colour_colour" ] = 0,
    [ "$pp_colour_mulr" ] = 0,
    [ "$pp_colour_mulg" ] = 0,
    [ "$pp_colour_mulb" ] = 0

}
	
-- Cache des matériaux Imgur : on les récupère une seule fois au chargement
-- au lieu d'allouer une closure + faire un lookup d'URL à chaque frame du HUD.
local mPoisonIcon, mComaIcon, mMedicIcon
WasiedImgur:GetMaterial("https://i.imgur.com/c9o4iBI.png", function(m) mPoisonIcon = m end)
WasiedImgur:GetMaterial("https://i.imgur.com/ZhgU3Li.png", function(m) mComaIcon = m end)
WasiedImgur:GetMaterial("https://i.imgur.com/eA1N2gM.png", function(m) mMedicIcon = m end)

-- When a player is poisoned, we show the effect for it
hook.Add("RenderScreenspaceEffects", "SMedicMod:RenderScreenspaceEffects", function()

    if LocalPlayer():IsPoisoned() then
        
        DrawColorModify( tPoisonEffect )
        DrawMotionBlur( 0.1, 0.7, 0.05 )

    end

    -- Zone GF / purge : pas d'effet ecran de mort (gere par sunseteasy_zonegf / sunseteasy_purge)
    if not LocalPlayer():Alive() and not LocalPlayer():GetNWBool("ZoneGF:InZone", false) and not GetGlobalBool("SPurge:Active", false) then
        tAliveEffect[ "$pp_colour_addr" ] = math.abs(math.sin( CurTime() * 1.8 )) * 0.2
        DrawColorModify( tAliveEffect )
    end

end)

-- When a player is poisoned, we show the HUD for it
-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset) : plus de
-- boîtes bleues pour le coma, textes sans fond, barre de soin fine.
local iAlphaLerp = 0
local bPolicesPretes = false
local cPoison = Color(46, 230, 168)
local cSoin = Color(46, 230, 168)

hook.Add("HUDPaint", "SMedicMod:HUDPaint", function()

    local E = Sunset and Sunset.Epure
    if not E then return end

    local ply = LocalPlayer()
    local U = E.U

    if ply:IsPoisoned() then

        local fPoison = Sunset:CreateFont("Bold", 24)
        local iIco = U(32)
        -- en bas à droite, au-dessus des munitions (et de « SAFEZONE » s'il est affiché)
        local cy = E.Pile("bd", "poison", 2, iIco) + iIco / 2
        local x = Sunset.ScrW - U(20) - E.Largeur("Empoisonné", fPoison)

        E.Texte("Empoisonné", fPoison, x, cy, cPoison)
        if mPoisonIcon then
            E.Image(mPoisonIcon, x - U(10) - iIco, cy - iIco / 2, iIco, iIco)
        end

    end

    -- Zone GF : pas d'ecran de coma (alpha force a 0 -> tout le bloc disparait)
    iAlphaLerp = (ply:GetNWBool("ZoneGF:InZone", false) or GetGlobalBool("SPurge:Active", false)) and 0
        or Lerp(FrameTime() * 6, iAlphaLerp, (not ply:Alive() and 255 or 0))

    -- SUNSET PERF 29/10/2026 : l'ecran de coma n'est plus dessine chez les vivants (alpha sous 1 :
    -- rien de visible). Les deux polices restent creees ici (Sunset:CreateFont les cree au premier appel).
    -- SUNSET PERF 22/12/2026 : demandees une seule fois chez les vivants, plus a chaque image.
    local fComa, fComaSous
    if iAlphaLerp >= 1 or not bPolicesPretes then
        fComa, fComaSous = Sunset:CreateFont("Bold", 26), Sunset:CreateFont("Bold", 20)
        bPolicesPretes = true
    end
    if iAlphaLerp >= 1 then

        local fA = iAlphaLerp / 255
        local cx = Sunset.ScrW / 2

        if mComaIcon then
            surface.SetMaterial(mComaIcon)
            surface.SetDrawColor(0, 0, 0, 150 * fA)
            surface.DrawTexturedRectRotated(cx + math.max(1, U(1)), Sunset.ScrH - RY(232) + math.max(1, U(2)), RX(64), RY(64), math.sin(CurTime() * 2) * 10)
            surface.SetDrawColor(255, 255, 255, iAlphaLerp)
            surface.DrawTexturedRectRotated(cx, Sunset.ScrH - RY(232), RX(64), RY(64), math.sin(CurTime() * 2) * 10)
        end

        local iDeathTime = ply:GetDeathTime()
        local sSous
        if ply:IsCantBeRevived() then
            sSous = "Vous avez été pris en charge par un médecin"
        elseif iDeathTime == 0 then
            sSous = "Appuyez sur n'importe quelle touche pour réapparaître"
        else
            sSous = ("Vous devez attendre %i secondes avant de réapparaître"):format(iDeathTime)
        end

        E.Texte("VOUS ÊTES DANS LE COMA", fComa, cx, Sunset.ScrH - RY(172), E.cTexte, TEXT_ALIGN_CENTER, nil, fA)
        E.Texte(sSous, fComaSous, cx, Sunset.ScrH - RY(142), iDeathTime == 0 and E.cAmbre or E.cGris, TEXT_ALIGN_CENTER, nil, fA)

    end

    if SMedicMod.Config.MedicTeams[team.GetName(ply:Team())] and ply:Alive() then

        local fDist = Sunset:CreateFont("Bold", 20)

        -- SUNSET PERF 22/12/2026 : plus de table de tous les joueurs a chaque image ; purge et position lues une fois
        local bPurge = GetGlobalBool("SPurge:Active", false)
        local vecMoi = ply:GetPos()

        for i, p in player.Iterator() do

            if p == ply then continue end
            if not IsValid(p) or p:Alive() then continue end
    
            if p:IsCantBeRevived() then continue end

            -- Zone GF : pas de reperes medecin (mort geree par sunseteasy_zonegf, respawn auto)
            if bPurge or p:GetNWBool("ZoneGF:InZone", false) then continue end

            local vecPos = p:GetRagdollPos()
    
            local tScreen = vecPos:ToScreen()
            local x, y = tScreen.x, tScreen.y
            local iDistance = vecPos:DistToSqr(vecMoi)

            E.Texte(Sunset:ConvertMeters(iDistance), fDist, x, y - Sunset:RY(10), E.cTexte, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

            if mMedicIcon then
                E.Image(mMedicIcon, x - RX(20), y - RY(50), math.Round(RX(40)), math.Round(RY(40)))
            end

        end

    end

    if ply:GetNWBool("SMedicMod:IsHealing", false) then

        local sPoints = ""
        local iPointsCount = math.floor(CurTime() % 3) + 1

        for i = 1, iPointsCount do sPoints = sPoints .. "." end
        local fFrac = math.Clamp(ply:GetNWInt("SMedicMod:HealTime", 0) / SMedicMod.Config.TimeToHeal, 0, 1)

        -- l'écran noir reste (le joueur est sur la table de soin), le reste passe en fin
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawRect(0, 0, Sunset.ScrW, Sunset.ScrH)

        local cx, cy = Sunset.ScrW / 2, Sunset.ScrH / 2
        local wB, hB = U(320), math.max(4, U(5))
        local sTexte = "Vous êtes en train de vous faire soigner"
        local fSoin = Sunset:CreateFont("Bold", 24)
        local wTexte = E.Largeur(sTexte, fSoin)
        E.Texte(sTexte .. sPoints, fSoin, cx - wTexte / 2, cy - U(8), E.cTexte)
        -- piste claire : sur l'écran noir, la piste sombre d'E.Barre ne se verrait pas
        surface.SetDrawColor(255, 255, 255, 45)
        surface.DrawRect(math.Round(cx - wB / 2), cy + U(22), wB, hB)
        surface.SetDrawColor(cSoin)
        surface.DrawRect(math.Round(cx - wB / 2), cy + U(22), math.Round(wB * fFrac), hB)
        E.Texte(math.floor(fFrac * 100) .. " %", Sunset:CreateFont("Bold", 18), cx + wB / 2 + U(12), cy + U(22) + hB / 2, E.cTexte)

    end

end)

-- When a ragdoll need to be transported to the hospital
-- ents.FindByClass est coûteux (alloue une table + scan), on met le résultat
-- en cache 0,5 s au lieu de le refaire à chaque frame.
local tRagdollCache, fNextRagdollScan = {}, 0
hook.Add("PostDrawTranslucentRenderables", "SMedicMod:PostDrawTranslucentRenderables", function(bDepth, bSky)

    if bDepth or bSky then return end
    if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end

    if CurTime() > fNextRagdollScan then
        tRagdollCache = ents.FindByClass("prop_ragdoll")
        fNextRagdollScan = CurTime() + 0.5
    end

    for i, e in ipairs(tRagdollCache) do
        
        if not IsValid(e) then continue end
        if not IsValid(e:GetRagdollOwner()) then continue end

        local pOwner = e:GetRagdollOwner()
        if not pOwner:WantRespawnAtHospital() then continue end

        local vecPos = e:GetPos() + e:GetUp() * 50.5
        local angPos = Angle(0, math.sin(CurTime() * 2) * 5 + LocalPlayer():EyeAngles().y - 90, 90)
    
        if LocalPlayer():GetPos():DistToSqr(e:GetPos()) > 500 ^ 2 then continue end -- SUNSET 22/12/2026 : un corps loin cachait le texte des suivants
    
        cam.Start3D2D(vecPos, angPos, 0.05)
    
            draw.SimpleText("Transporter le corps à l'hopital", Sunset:CreateFont("Bold", 60), 0, 300, color_white, 1, 1)
    
        cam.End3D2D()

    end

end)]=])
A("addons/opti_sunset_medicmod/lua/","sunset_medicmod/client/cl_interfaces.lua",[=[
-- Open the first stage of saving a player
function SMedicMod:OpenStageOne(eDeadRagdoll)

    if IsValid(self.vStageOne) then self.vStageOne:Remove() end
    if not IsValid(eDeadRagdoll) then return end

    local iCount = 10
    local bClickHeart = false
    local iCooldown = 0

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(500), RY(400))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Sauver une personne #1")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)
    function vFrame:CustomPaint(w, h)
        if not IsValid(eDeadRagdoll) or not IsValid(eDeadRagdoll:GetNWEntity("SMedicMod:Owner", nil)) then self:Remove() return end
        draw.SimpleText("Tape plusieurs fois pour relancer le coeur", Sunset:CreateFont("Bold", 26), w/2, h - RY(40), color_white, 1, 1)
    end

    vFrame:ActiveOpenAnim(true)
    self.vStageOne = vFrame

    local vHeart = vgui.Create("DButton", vFrame)
    vHeart:SetSize(RX(240), RY(240))
    vHeart:Center()
    vHeart:SetText("")
    function vHeart:Paint(w, h)

        WasiedImgur:GetMaterial("https://i.imgur.com/mAYVoZU.png", function(mIcon)

            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(w/2, h/2, w - (bClickHeart and 0 or RX(40)), h - (bClickHeart and 0 or RY(40)), 0)

        end)

        draw.SimpleText(iCount, Sunset:CreateFont("Bold", 40), w/2, h/2, color_white, 1, 1)
        
    end
    function vHeart:DoClick()

        if iCooldown > CurTime() then return end
        iCooldown = CurTime() + 0.1

        bClickHeart = true
        iCount = iCount - 1

        timer.Simple(0.1, function()  bClickHeart = false end)

        if iCount <= 0 then

            net.Start("SMedicMod:ActionsMenu")
                net.WriteUInt(1, 8)
                net.WriteEntity(eDeadRagdoll)
                net.WriteUInt(1, 8)
            net.SendToServer()

        end

    end

end

-- Open the two stage of saving a player
function SMedicMod:OpenStageTwo(eDeadRagdoll)

    if IsValid(self.vStageOne) then self.vStageOne:Remove() end
    if not IsValid(eDeadRagdoll) then return end

    local iCount = 0
    local bLungsPressed = false

    local iLungsLerp = 80

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(500), RY(400))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Sauver une personne #2")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)
    function vFrame:CustomPaint(w, h)
        if not IsValid(eDeadRagdoll) or not IsValid(eDeadRagdoll:GetNWEntity("SMedicMod:Owner", nil)) then self:Remove() return end
        draw.SimpleText("Restez appuyé pour lui administrer de l'oxygene", Sunset:CreateFont("Bold", 24), w/2, h - RY(40), color_white, 1, 1)
        iLungsLerp = Lerp(2 * FrameTime(), iLungsLerp, (bLungsPressed and 40 or 80))
    end

    vFrame:ActiveOpenAnim(true)
    self.vStageOne = vFrame

    local vLungs = vgui.Create("DButton", vFrame)
    vLungs:SetSize(RX(240), RY(240))
    vLungs:Center()
    vLungs:SetText("")
    function vLungs:Paint(w, h)

        Sunset:DrawDisc(w/2, h/2 + RY(6), RX(106), (iCount / 300 * 360), Sunset:GetColor("green_bg1"))

        WasiedImgur:GetMaterial("https://i.imgur.com/w9BBnnu.png", function(mIcon)

            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(w/2, h/2, w - RX(iLungsLerp), h - RY(iLungsLerp), 0)

        end)

        if input.IsMouseDown(MOUSE_LEFT) then
            bLungsPressed = true
            iCount = iCount + 1
        else
            iCount = 0
            bLungsPressed = false
        end

        if iCount == 300 then

            net.Start("SMedicMod:ActionsMenu")
                net.WriteUInt(1, 8)
                net.WriteEntity(eDeadRagdoll)
                net.WriteUInt(2, 8)
            net.SendToServer()

            return

        end

    end
    function vLungs:DoClick()
    end

end

-- Open the three stage of saving a player
function SMedicMod:OpenStageThree(eDeadRagdoll)

    if IsValid(self.vStageThree) then self.vStageThree:Remove() end

    if not IsValid(eDeadRagdoll) then return end
    local bDefrib = false

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(500), RY(400))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Sauver une personne #3")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)
    function vFrame:CustomPaint(w, h)
        if not IsValid(eDeadRagdoll) or not IsValid(eDeadRagdoll:GetNWEntity("SMedicMod:Owner", nil)) then self:Remove() return end
        draw.SimpleText("Clique pour choquer le coeur !", Sunset:CreateFont("Bold", 24), w/2, h - RY(40), color_white, 1, 1)
    end

    vFrame:ActiveOpenAnim(true)
    self.vStageThree = vFrame

    local vDefrib = vgui.Create("DButton", vFrame)
    vDefrib:SetSize(RX(240), RY(240))
    vDefrib:Center()
    vDefrib:SetText("")
    function vDefrib:Paint(w, h)

        WasiedImgur:GetMaterial("https://i.imgur.com/aE92ljt.png", function(mIcon)

            WasiedImgur:GetMaterial("https://i.imgur.com/aE92ljt.png", function(mFlashIcon)
                
                surface.SetDrawColor((bDefrib and Sunset:GetColor("yellow_bg1") or color_white))
                surface.SetMaterial((bDefrib and mFlashIcon or mIcon))
                surface.DrawTexturedRectRotated(w/2, h/2, w, h, 0)

            end)

        end)

    end
    function vDefrib:DoClick()

        if bDefrib then return end
        bDefrib = true 

        timer.Simple(1, function()

            net.Start("SMedicMod:ActionsMenu")
                net.WriteUInt(2, 8)
                net.WriteEntity(eDeadRagdoll)
            net.SendToServer()

        end)

    end

end

-- Open the ask menu
function SMedicMod:OpenAskMenu(pMedic)

    if IsValid(self.vAskMenu) then self.vAskMenu:Remove() end
    if not IsValid(pMedic) then return end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(600), RY(280))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Faire un choix")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)
    function vFrame:CustomPaint(w, h)
        draw.SimpleText(("Vous avez %i seconde(s) pour faire un choix"):format(LocalPlayer():GetWaitTime()), Sunset:CreateFont("Bold", 24), w/2, RY(90), color_white, 1, 1)
        draw.SimpleText("Vous préférez:", Sunset:CreateFont("Bold", 24), w/2, RY(115), color_white, 1, 1)
    end

    vFrame:ActiveOpenAnim(true)
    vFrame:ActiveCloseAnim(true)

    self.vAskMenu = vFrame

    local vSpawnHere = vgui.Create("DButton", vFrame)
    vSpawnHere:SetSize(RX(275), RY(45))
    vSpawnHere:SetPos(RX(20), RY(150))
    vSpawnHere:SetText("")
    function vSpawnHere:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("green_bg2"))
        draw.SimpleText("Revivre ici", Sunset:CreateFont((self:IsHovered() and "Bold" or "Medium"), 24), w/2, h/2, color_white, 1, 1)

    end
    function vSpawnHere:DoClick()

        net.Start("SMedicMod:ActionsMenu")
            net.WriteUInt(3, 8)
            net.WriteUInt(1, 8)
            net.WriteEntity(pMedic)
        net.SendToServer()

    end

    local vSpawnAtHospital = vgui.Create("DButton", vFrame)
    vSpawnAtHospital:SetSize(RX(275), RY(45))
    vSpawnAtHospital:SetPos(RX(305), RY(150))
    vSpawnAtHospital:SetText("")
    function vSpawnAtHospital:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("green_bg2"))
        draw.SimpleText("Être transporter à l'hôpital", Sunset:CreateFont((self:IsHovered() and "Bold" or "Medium"), 24), w/2, h/2, color_white, 1, 1)

    end
    function vSpawnAtHospital:DoClick()

        net.Start("SMedicMod:ActionsMenu")
            net.WriteUInt(3, 8)
            net.WriteUInt(2, 8)
            net.WriteEntity(pMedic)
        net.SendToServer()

    end

    local vDied = vgui.Create("DButton", vFrame)
    vDied:SetSize(RX(560), RY(45))
    vDied:SetPos(RX(20), RY(210))
    vDied:SetText("")
    function vDied:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("red_bg1"))
        draw.SimpleText("Rester mort (Respawn)", Sunset:CreateFont((self:IsHovered() and "Bold" or "Medium"), 24), w/2, h/2, color_white, 1, 1)

    end
    function vDied:DoClick()

        net.Start("SMedicMod:ActionsMenu")
            net.WriteUInt(3, 8)
            net.WriteUInt(3, 8)
            net.WriteEntity(pMedic)
        net.SendToServer()

    end

end

-- Open the wait menu
function SMedicMod:OpenWaitMenu(pVictim)

    if IsValid(self.vWaitMenu) then self.vWaitMenu:Remove() end
    if not IsValid(pVictim) then return end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(600), RY(160))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Attente d'une réponse")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)
    function vFrame:CustomPaint(w, h)

        if not IsValid(pVictim) or pVictim:GetWaitTime() == 0 then self:CustomRemove() return end
        draw.SimpleText(("%s a %i seconde(s) pour faire un choix"):format(pVictim:Nick(), pVictim:GetWaitTime()), Sunset:CreateFont("Bold", 24), w/2, RY(90), color_white, 1, 1)
        
        local sPoints = ""
        local iPointsCount = math.floor(CurTime() % 3) + 1

        for i = 1, iPointsCount do sPoints = sPoints .. "." end
        draw.SimpleText("Vous devez patienter" .. sPoints, Sunset:CreateFont("Bold", 24), w/2, RY(115), color_white, 1, 1)

    end

    vFrame:ActiveOpenAnim(true)
    vFrame:ActiveCloseAnim(true)

    self.vWaitMenu = vFrame

end

-- Open the heal npc menu
function SMedicMod:OpenHealMenu()

    if IsValid(self.vHealMenu) then self.vHealMenu:Remove() end

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(425), RY(425))
    vFrame:Center()
    vFrame:SetTitle("Sunset - Médecin généraliste")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(false)
    function vFrame:CustomPaint(w, h)

        WasiedImgur:GetMaterial("https://i.imgur.com/9Kes9TR.png", function(mIcon)
                
            surface.SetDrawColor(color_white)
            surface.SetMaterial(mIcon)
            surface.DrawTexturedRectRotated(w/2, h/2 - RY(40), w/2 - RX(30), h/2 - RY(30), 0)

        end)

        draw.SimpleText("Se faire soigner", Sunset:CreateFont("Bold", 26), w/2, h - RY(110), color_white, 1, 1)
        

    end

    vFrame:ActiveOpenAnim(true)
    vFrame:ActiveCloseAnim(true)

    self.vHealMenu = vFrame

    local vBuyHeal = vgui.Create("DButton", vFrame)
    vBuyHeal:SetSize(RX(385), RY(40))
    vBuyHeal:SetPos(RX(20), vFrame:GetTall() - RY(60))
    vBuyHeal:SetText("")
    function vBuyHeal:Paint(w, h)

        draw.RoundedBox(0, 0, 0, w, h, Sunset:GetColor("green_bg2"))
        draw.SimpleText(Sunset:FormatMoney(SMedicMod.Config.PriceFullHeal), Sunset:CreateFont("Medium", 22), w/2, h/2, color_white, 1, 1)

    end
    function vBuyHeal:DoClick()

        net.Start("SMedicMod:ActionsNPC")
            net.WriteUInt(3, 8)
        net.SendToServer()

    end

end]=])
A("addons/opti_sunset_medicmod/lua/","sunset_medicmod/client/cl_network.lua",[=[
-- When a EMS need to open a stage
net.Receive("SMedicMod:ActionsMenu", function()

    local iAction = net.ReadUInt(8)

    if iAction == 1 then

        if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end

        local eDeadRagdoll = net.ReadEntity()

        if eDeadRagdoll:IsPlayer() then eDeadRagdoll = eDeadRagdoll:GetCurrentRagdoll() end
        if not IsValid(eDeadRagdoll) or not eDeadRagdoll:GetNWBool("SMedicMod:Ragdoll") then return end

        SMedicMod:OpenStageOne(eDeadRagdoll)

    elseif iAction == 2 then

        if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end
        if IsValid(SMedicMod.vStageOne) then SMedicMod.vStageOne:Remove() end

        local eDeadRagdoll = net.ReadEntity()
        if not IsValid(eDeadRagdoll) or not eDeadRagdoll:GetNWBool("SMedicMod:Ragdoll") then return end

        SMedicMod:OpenStageTwo(eDeadRagdoll)

    elseif iAction == 3 then

        if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end
        
        if IsValid(SMedicMod.vStageOne) then SMedicMod.vStageOne:Remove() end
        if IsValid(SMedicMod.vStageTwo) then SMedicMod.vStageTwo:Remove() end

        local eDeadRagdoll = net.ReadEntity()
        if not IsValid(eDeadRagdoll) or not eDeadRagdoll:GetNWBool("SMedicMod:Ragdoll") then return end

        SMedicMod:OpenStageThree(eDeadRagdoll)

    elseif iAction == 4 then

        if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end

        if IsValid(SMedicMod.vStageOne) then SMedicMod.vStageOne:CustomRemove() end
        if IsValid(SMedicMod.vStageTwo) then SMedicMod.vStageTwo:CustomRemove() end
        if IsValid(SMedicMod.vStageThree) then SMedicMod.vStageThree:CustomRemove() end

    elseif iAction == 5 then

        if not SMedicMod.Config.MedicTeams[team.GetName(LocalPlayer():Team())] then return end

        local pVictim = net.ReadEntity()
        if not IsValid(pVictim) then return end

        SMedicMod:OpenWaitMenu(pVictim)

    elseif iAction == 6 then

        local pMedic = net.ReadEntity()
        if not IsValid(pMedic) then return end

        SMedicMod:OpenAskMenu(pMedic)

    elseif iAction == 7 then

        if IsValid(SMedicMod.vAskMenu) then SMedicMod.vAskMenu:Remove() end
        if IsValid(SMedicMod.vWaitMenu) then SMedicMod.vWaitMenu:Remove() end

    end

end)

-- When a player press E on the NPC
net.Receive("SMedicMod:ActionsNPC", function()

    local iAction = net.ReadUInt(8)
    if iAction == 2 then
        SMedicMod:OpenHealMenu()
    elseif iAction == 3 then
        if IsValid(SMedicMod.vHealMenu) then SMedicMod.vHealMenu:Remove() end
    end

end)
]=])
A("addons/opti_sunset_medicmod/lua/","sunset_medicmod/sh_config.lua",[=[
SMedicMod = SMedicMod or {}
SMedicMod.Config = SMedicMod.Config or {}

DMG_MEDICMOD = 8589934592

-- Price to fully heal a player
SMedicMod.Config.PriceFullHeal = 5000

-- Max distance from the NPC to be heal
SMedicMod.Config.NPCDistanceHeal = 150 ^ 2

-- Position to TP the player when he is healed
SMedicMod.Config.VecHealPos = Vector(-436.733124, -2068.889893, -447.968750)

-- Time to heal a player
SMedicMod.Config.TimeToHeal = 8

-- Admin ranks who can revive his self
SMedicMod.Config.AdminRanks = {
    ["superadmin"] = true,
    ["responsablestaff"] = true,
    ["adminsnr"] = true,
    ["admin"] = true,
    ["adminjnr"] = true,
    ["chefmodo"] = true,
    ["supermodo"] = true,
    ["modosnr"] = true,
	["modo"] = true,
}

-- Config for the medic job
SMedicMod.Config.MedicTeams = {
    ["Medecin"] = true,
}

-- Amount of money for a EMS to win
SMedicMod.Config.MoneyToWin = 7500

-- Time before the system choose for you
SMedicMod.Config.WaitTime = 15

-- Time to wait before reanimate a player from a bed
SMedicMod.Config.TimeToReanimate = 10

-- Time to wait before the player can respawn / Without EMS
SMedicMod.Config.DeathTime = 20

-- Time to wait before can respawn at the hospital
SMedicMod.Config.TimeToRespawnAtHospital = 150

-- Time to wait before the player can respawn / With EMS
SMedicMod.Config.DeathTimeWithEMS = 70

-- Command to revive his self (for admin)
SMedicMod.Config.CommandRevive = "!reviveme"

-- Damage per seconds during the poisoned
SMedicMod.Config.DamagePerSecsDuringPoisoned = 0.25

-- Vehicles who can have a ragdoll in it
SMedicMod.Config.VehiclesConfig = {

    ["perryn_2015_mercedes_nhs_ambulance"] = {
        vecPos = Vector(19, -94, 50),
        angPos = Angle(0, 180, 0),
        vecButtonPos = Vector(-41.5,-159, 65.5),
        angButtonPos = Angle(0,0,90),
        vecExitPos = Vector(0,-250,50)
    }

}

-- Enable/Disable the devmod
SMedicMod.Config.DevMode = true

-- Bones of a body // Don't touch that !!
SMedicMod.Config.Bones = {

    [1] = {
		sBone = "ValveBiped.Bip01_R_Foot",
		angPos = Angle(0, 0, 0)
	},
	[2] = {
		sBone = "ValveBiped.Bip01_L_Foot",
		angPos = Angle(-0, 0, 0)
	},
	[3] = {
		sBone = "ValveBiped.Bip01_R_ForeArm",
		angPos = Angle(-20, 0, 0)
	},
	[4] = {
		sBone = "ValveBiped.Bip01_L_ForeArm",
		angPos = Angle(20, 0, 0)
	},
	[5] = {
		sBone = "ValveBiped.Bip01_L_UpperArm",
		angPos = Angle(20,-0, 0)
	},
	[6] = {
		sBone = "ValveBiped.Bip01_R_UpperArm",
		angPos = Angle(-20, -0, 0)
	},
	[7] = {
		sBone = "ValveBiped.Bip01_Head1",
		angPos = Angle(20, 0, 45)
	}

}]=])
A("addons/opti_sunset_medicmod/lua/","sunset_medicmod/shared/sh_functions.lua",[=[
-- Get the nums of EMS available
function SMedicMod:GetEMSNum()

    local iCount = 0

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end
        if SMedicMod.Config.MedicTeams[team.GetName(p:Team())] then
            iCount = iCount + 1
        end

    end

    return iCount

end

-- Find the nearest NPC Medic
function SMedicMod:FindNearestNPCMedic(pPlayer)

    local iDistance = SMedicMod.Config.NPCDistanceHeal
    local eFindedNPC = nil

    for i, eEntity in ipairs(ents.FindByClass("smedicmod_healnpc")) do

        if not IsValid(eEntity) then continue end
        local iDist = pPlayer:GetPos():DistToSqr(eEntity:GetPos())

        if iDist < iDistance then
            iDistance = iDist
            eFindedNPC = eEntity
        end

    end

    return eFindedNPC

end]=])
A("addons/opti_sunset_medicmod/lua/","sunset_medicmod/shared/sh_meta.lua",[=[
local PLAYER = FindMetaTable("Player")

-- Get the bleeding of a player
function PLAYER:IsBleeding()
    return self:GetNWBool("SMedicMod:IsBleeding", false)
end

-- Get the poisoned of a player
function PLAYER:IsPoisoned()
    return self:GetNWBool("SMedicMod:IsPoisoned", false)
end

-- Get the death time remaining of a player
function PLAYER:GetDeathTime()
    return self:GetNWInt("SMedicMod:DeathTime", 0)
end

-- Get the current position of the ragdoll
function PLAYER:GetCurrentRagdoll()
    return self:GetNWEntity("SMedicMod:Ragdoll", nil)
end

-- Get the current position of the ragdoll
function PLAYER:GetRagdollPos()
    return self:GetNWVector("SMedicMod:RagdollPos", nil)
end

-- Get if the player cant be revived
function PLAYER:IsCantBeRevived()
    return self:GetNWBool("SMedicMod:CantRespawn", false)
end

-- Get the wait time of a player
function PLAYER:GetWaitTime()
    return self:GetNWInt("SMedicMod:WaitTime", 0)
end

-- Get if the player want to respawn at the hospital
function PLAYER:WantRespawnAtHospital()
    return self:GetNWBool("SMedicMod:HospitalRespawn", false)
end

-- Get the damage of a player during the poisonned
function PLAYER:GetDamageMedic()

    if not IsValid(self) then return end
    local iDamage = 0

    if self:IsPoisoned() then
        iDamage = iDamage + SMedicMod.Config.DamagePerSecsDuringPoisoned * 4
    end
   
    return iDamage or 0
   
end

local ENTITY = FindMetaTable("Entity")

-- Get the player that owns this ragdoll
function ENTITY:GetRagdollOwner()
    return self:GetNWEntity("SMedicMod:Owner", nil)
end

-- Get the reanition time remaining of a player
function ENTITY:GetReanimationTime()
    return self:GetNWInt("SMedicMod:ReanimationTime", 0)
end]=])
A("addons/opti_sunset_npcrobbery/lua/","sunset_npcrobbery/client/cl_hooks.lua",[=[
local fBarLerp = 0

-- Fonts are cached once instead of being rebuilt every frame
local fHUD, fHUDBold, fPetit

-- Called when a new robbery start
-- SUNSET 13/12/2026 : style « Épuré » (outils communs Sunset.Epure de la lib Sunset) : textes
-- sans fond, barre fine à la place de la grosse barre blanche. L'alerte de la police se range
-- en haut au centre, la progression du braquage en bas au centre (Sunset.Epure.Pile).
hook.Add("HUDPaint", "SNR:HUDPaint", function()

    local E = Sunset and Sunset.Epure
    if not E then return end

    fHUD = fHUD or Sunset:CreateFont("Bold", 20)
    fHUDBold = fHUDBold or Sunset:CreateFont("Bold", 18)
    fPetit = fPetit or Sunset:CreateFont("Bold", 16)

    if SNR.Config.PoliceTeams[team.GetName(LocalPlayer():Team())] and #SNR.tRobberys > 0 then

        local _, hTexte = E.Largeur("Ay", fHUD)
        local y = E.Pile("hc", "braquage", 5, hTexte)
        local sTexte = "Un braquage vient d'être signalé !"
        local wTexte = E.Largeur(sTexte, fHUD)
        local x = math.Round(Sunset.ScrW / 2 - wTexte / 2)
        E.Trait(x - E.U(13), y, hTexte, E.cRouge, 0.45 + 0.55 * math.abs(math.sin(CurTime() * 5)))
        E.Texte(sTexte, fHUD, x, y, E.cTexte, nil, TEXT_ALIGN_TOP)

        for i, t in ipairs(SNR.tRobberys) do
            
            if t.bBool then
                    
            	local vecPos = t.vecEntPos:ToScreen()
    
                if not vecPos.visible then continue end
                local x, y = vecPos.x, vecPos.y

                local iDistance = SNR:GetDistance(LocalPlayer():GetPos(), t.vecEntPos)
                E.Texte(SNR:ConvertMeters(iDistance), fHUD, x, y + Sunset:RY(32), E.cAmbre, TEXT_ALIGN_CENTER)

            end
               
        end

    end

    if SNR.tRobberysZones then

        for e, b in pairs(SNR.tRobberysZones) do

            if not IsValid(e) then continue end
            if not b then continue end

            local iTime = e:GetNWInt("SNR:TimeRobbery", 0)
            local fFrac = math.Clamp(iTime / (SNR.Config.TimeBeforeBags or 60), 0, 1)
            fBarLerp = Lerp(math.min(1, FrameTime() * 3), fBarLerp, fFrac)

            local U = E.U
            local wB, hB = U(240), math.max(4, U(5))
            local h = U(40)
            local y = E.Pile("bc", "braquage", 3, h)
            local cx = Sunset.ScrW / 2
            local xB = math.Round(cx - wB / 2)

            E.Texte("BRAQUAGE EN COURS", fPetit, cx, y + U(9), E.cTexte, TEXT_ALIGN_CENTER)
            E.Barre(xB, y + h - hB - U(8), wB, hB, fBarLerp, E.cAmbre)
            E.Texte(("%i %%"):format(math.Round(fFrac * 100)), fHUDBold, xB + wB + U(12), y + h - hB / 2 - U(8), E.cTexte)

            break -- une seule barre à l'écran

        end

    end

end)]=])
A("addons/opti_sunset_npcrobbery/lua/","sunset_npcrobbery/client/cl_interfaces.lua",[=[
SNR.tRobberys = SNR.tRobberys or {}
SNR.tRobberysZones = SNR.tRobberysZones or {}

-- Set the name of this entity
function SNR:OpenCreationMenu(vecPos, angPos, tBox)

    if not SNR.Config.AdminRanks[LocalPlayer():GetUserGroup()] then return end

    if IsValid(self.vCreation) then
        self.vCreation:Remove()
    end

    local vFrame = vgui.Create("DFrame")
    vFrame:SetSize(Sunset:RX(400), Sunset:RY(240))
    vFrame:Center()
    vFrame:SetTitle("")
    vFrame:SetDraggable(false)
    vFrame:MakePopup()
    function vFrame:Paint(w, h)

        -- draw.RoundedBox(8, 0, 0, w, h, Sunset:GetConst()) -- wtf joey??? getconst with no arg?
        draw.RoundedBoxEx(8, 0, 0, w, Sunset:RY(50), Sunset:GetColor("black_bg2"), true, true, false, false)

        draw.SimpleText(("%s - Menu de création"):format(SNR.Config.ServerName), Sunset:CreateFont(22, "Medium"), Sunset:RX(15), Sunset:RY(25) / 2, color_white)

    end

    self.vCreation = vFrame

    local vTitle = vgui.Create("DTextEntry", vFrame)
    vTitle:SetSize(Sunset:RX(380), Sunset:RY(50))
    vTitle:SetPos(Sunset:RX(10), Sunset:RY(60))
    vTitle:SetFont(Sunset:CreateFont(20, "Medium"))
    vTitle:SetPlaceholderText("Nom du NPC (ex: Epicier du coin)")
    vTitle:SetDrawLanguageID(false)
    function vTitle:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg2"))
        self:DrawTextEntryText(color_white, color_white, color_white)

        if #self:GetValue() == 0 then
            draw.SimpleText(self:GetPlaceholderText(), Sunset:CreateFont(20, "Medium"), Sunset:RX(10), h / 2,color_white, 0, 1)
        end

    end

    local vModel = vgui.Create("DTextEntry", vFrame)
    vModel:SetSize(Sunset:RX(380), Sunset:RY(50))
    vModel:SetPos(Sunset:RX(10), Sunset:RY(120))
    vModel:SetFont(Sunset:CreateFont(20, "Medium"))
    vModel:SetPlaceholderText("Model du NPC (facultatif)")
    vModel:SetDrawLanguageID(false)
    function vModel:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor("black_bg2"))
        self:DrawTextEntryText(color_white, color_white, color_white)

        if #self:GetValue() == 0 then
            draw.SimpleText(self:GetPlaceholderText(), Sunset:CreateFont(20, "Medium"), Sunset:RX(10), h / 2,color_white, 0, 1)
        end

    end

    local vValid = vgui.Create("DButton", vFrame)
    vValid:SetSize(Sunset:RX(380), Sunset:RY(50))
    vValid:SetPos(Sunset:RX(10), Sunset:RY(180))
    vValid:SetText("")
    function vValid:Paint(w, h)
        
        local cColor = (#vTitle:GetValue() > 4 and "green_bg1" or "red_bg1")

        draw.RoundedBox(4, 0, 0, w, h, Sunset:GetColor(cColor))
        draw.SimpleText("Valider la création", Sunset:CreateFont(20, (self:IsHovered() and "Bold" or "Medium")), w / 2, h / 2, color_white, 1, 1)
            
    end
    function vValid:DoClick()

        if not SNR.Config.AdminRanks[LocalPlayer():GetUserGroup()] then return end

        if #vTitle:GetValue() < 4 then
            notification.AddLegacy("Le nom du NPC doit faire plus de 4 caractères", NOTIFY_ERROR, 4)
            return 
        end

        net.Start("SNR:ActionsNPCs", true)
            net.WriteUInt(1, 6)
            net.WriteString(vTitle:GetValue())
            net.WriteString((#vModel:GetValue() > 3 and vModel:GetValue() or "models/Humans/Group01/male_02.mdl"))
            net.WriteVector(vecPos)
            net.WriteAngle(angPos)
            Sunset:SendTableCompressed(tBox)
        net.SendToServer()

        vFrame:Remove()
            
    end

end]=])
A("addons/opti_sunset_npcrobbery/lua/","sunset_npcrobbery/client/cl_network.lua",[=[
-- Registered once at load instead of on every alert
sound.Add({
    name = "snr_alarmsound2",
    channel = CHAN_STREAM,
    volume = SNR.Config.AlarmSoundVolume,
    level = 80,
    pitch = { 95, 110 },
    sound = SNR.Config.PoliceSoundEffect
})

-- When the robbery start, the policemans see the position
net.Receive("SNR:StatusRobbery", function()

    if not IsValid(LocalPlayer()) then return end

    local sEntName = net.ReadString()
    local vecEntPos = net.ReadVector()
    local bBoolean = net.ReadBool()

    if SNR.Config.PoliceTeams[team.GetName(LocalPlayer():Team())] then

        SNR.tRobberys[#SNR.tRobberys + 1] = {
                sNameEnt = sEntName,
             	vecEntPos = vecEntPos,
                bBool = bBoolean
       	}

        if bBoolean then
                
            notification.AddLegacy(("Un braquage viens d'être signaler à %s !"):format(sEntName), NOTIFY_ERROR, 30)

            LocalPlayer():EmitSound("snr_alarmsound2")

            timer.Simple(3, function()
                LocalPlayer():StopSound("snr_alarmsound2")
            end)
       	else
        	SNR.tRobberys = {}
        end

    end

end)

-- When a person enter in a robbery zone
net.Receive("SNR:EnterZone", function()

    if not IsValid(LocalPlayer()) then return end

    local eNPC = net.ReadEntity()
    local bBoolean = net.ReadBool()

    SNR.tRobberysZones[eNPC] = bBoolean

end)]=])
A("addons/opti_sunset_npcrobbery/lua/","sunset_npcrobbery/sh_config.lua",[=[
SNR = SNR or {}
SNR.Config = SNR.Config or {}

-- The name of the garry's mod Server
SNR.Config.ServerName = "Sunset EasyRP"

-- Distance to display the NPC and bag 3D2D
SNR.Config.Distance3D2D = 350 ^ 2

-- Min police to start a robbery
SNR.Config.MinPoliceRobbery = 4

-- The time before the NPC drop the bag
SNR.Config.TimeBeforeBags = 30

-- Cooldown before a another robbery
SNR.Config.CooldownRobbery = 30 * 60 -- 30 minutes

-- Cooldown between two robberys
SNR.Config.CooldownBetweenRobberys = 10

-- The speedtime up by second when the player aiming the NPC
SNR.Config.AimingSpeed = 1.5

-- Jobs who can do robbery
SNR.Config.JobsRobbery = {
    ["Voleur"] = true,
    ["Braqueur"] = true
}

-- The class of the weapons to up the speed time when the NPC is aiming
SNR.Config.ClassWeapon = {
    ["tfa_"] = true,
	["tigg_"] = true,
    ["doi_"] = true
}

-- Min Wining price at the end of the robbery
SNR.Config.MinPriceRobbery = 30000

-- Max Wining price at the end of the robbery
SNR.Config.MaxPriceRobbery = 40000

-- Police sound when a robbery started
SNR.Config.PoliceSoundEffect = "ambient/alarms/siren.wav"

-- Model of the money bag
SNR.Config.ModelMoneyBag = "models/props_c17/SuitCase_Passenger_Physics.mdl"

-- Min amount of bags to spawn
SNR.Config.MinMoneyBagsSpawn = 1

-- Max amount of bags to spawn
SNR.Config.MaxMoneyBagsSpawn = 3

-- The discount for the cops
SNR.Config.DiscountCops = 0.20 -- 0.20 = 20% | 1 = 100%

-- The list of jobs that will receive an alert when a robbery starts
SNR.Config.PoliceTeams = {
    ["Policier"] = true,
    ["*VIP* Chef de Police"] = true,
}

-- The list of admin ranks to have access to create or delete a npc
SNR.Config.AdminRanks = {
    ["superadmin"] = true
}

-- Enable or not the alarm sound
SNR.Config.EnableAlarmSound = true

-- The dir of the alarm
-- For a list of all the usable sounds, go to: https://maurits.tv/data/garrysmod/wiki/wiki.garrysmod.com/index8f77.html
SNR.Config.AlarmSoundDir = "ambient/alarms/alarm1.wav"

-- The volume of the alarm
SNR.Config.AlarmSoundVolume = 0.5 -- 0.5 = 50% | 1.0 = 100%

-- Enable the animation for fear
SNR.Config.EnableFearAnimation = true

-- The name of the animation
-- For a list of all the usable ainimations, go to: https://pastebin.com/7Ezumawk
SNR.Config.FearAnimationName = "cower_Idle"]=])
A("addons/opti_sunset_npcrobbery/lua/","sunset_npcrobbery/shared/sh_functions.lua",[=[
-- Get all players in the police jobs
function SNR:GetPlayersPolice()

    local tPlayers = {}

    for i, p in ipairs(player.GetAll()) do
        
        if not IsValid(p) then continue end

        if SNR.Config.PoliceTeams[team.GetName(p:Team())] then
            tPlayers[#tPlayers + 1] = p
        end

    end

    return tPlayers

end

-- Find a NPC by ID
function SNR:FindNPCByID(iId)

    for i, e in pairs(ents.FindByClass("snr_npc")) do
        
        if not IsValid(e) then continue end

        if e:GetNWInt('SNR:NPCId') == iId then
            return e
        end

    end

end

local tMeters = {
    [6] = function(iDistance)
        return string.sub(iDistance, 0, 1).."m"
    end,
    [7] = function(iDistance)
        return string.sub(iDistance, 0, 2).."m"
    end,
    [8] = function(iDistance)
        return string.sub(iDistance, 0, 3).."m"
    end,
    [9] = function(iDistance)
        local sDistance = iDistance
        return string.sub(iDistance, 0, 1).."."..string.sub(sDistance, 2, 3).."km"
    end,
    [10] = function(iDistance)
        return string.sub(iDistance, 0, 2).."."..string.sub(iDistance, 2, 3).."km"
    end,
    [11] = function(iDistance)
        return string.sub(iDistance, 0, 3).."."..string.sub(iDistance, 3, 4).."km"
    end
}

-- Convert meters to km
function SNR:ConvertMeters(iDistance)

    if not isnumber(iDistance) then return end

    iDistance = math.floor(iDistance)
    local sDistance = tostring(iDistance)

    if not tMeters[string.len(sDistance)] then return "0m" end
    if not isfunction(tMeters[string.len(sDistance)]) then return "0m" end
    
    return tMeters[string.len(sDistance)](iDistance)

end

-- Get distance between two vectors
function SNR:GetDistance(vecPos1, vecPos2)

    if not isvector(vecPos1) or not isvector(vecPos2) then return end
    return vecPos1:DistToSqr(vecPos2)
        
end

function ents.FindPlayersInBox( vCorner1, vCorner2 )

	local tEntities = ents.FindInBox( vCorner1, vCorner2 )
	local tPlayers = {}
	
	for i = 1, #tEntities do

		if ( tEntities[ i ]:IsPlayer() ) then
			tPlayers[ tEntities[ i ] ] = true
		end
        
	end
	
	return tPlayers

end

-- Get the persons in the zone
function SNR:GetPlayersInZone(tZone)

    if not istable(tZone) then return end

    local iInZone = 0
    for i, t in pairs(tZone) do

        if not IsValid(t.pPlayer) then continue end
        if not t.pPlayer:Alive() then continue end
 
        if t.bActive then
            iInZone = iInZone + 1
        end

    end

    return iInZone

end

-- Get the top number of the table zone
function SNR:GetIndexByPlayer(tZone, pPlayer)

    if not istable(tZone) then return nil end
    if not IsValid(pPlayer) then return nil end

    for i, t in ipairs(tZone) do

        if pPlayer == t.pPlayer then
            return i or nil
        end
    
    end

end

-- Add a new person in the zone
function SNR:AddPersonInZone(tZone)

    if not istable(tZone) then return end

    for p, i in pairs(tZone) do

        if IsValid(p) and p:Alive() then
            return p
        end

    end

end

-- Get all the active robberys
function SNR:GetActiveRobberys(tRobberys)

    if not istable(tRobberys) then return end

    local iActive = 0
    for sName, t in pairs(tRobberys) do

        if t.bBoolean then
            iActive = iActive + 1
        end

    end

    return iActive

end

-- Remove the NPC invalid from the police table
function SNR:RemoveInValidNPCTable()

    if not SNR.tRobberys then return end

    for i, t in ipairs(SNR.tRobberys) do
        
        if not t.bBool then
            table.remove(SNR.tRobberys, i)
        end

    end

end

-- Get active persons in the zone
function SNR:GetActivePersons(tZone)

    if not istable(tZone) then return end

    local tActive = {}

    for i, t in ipairs(tZone) do

        if not IsValid(t.pPlayer) then continue end
        if not t.pPlayer:Alive() then continue end

        if t.bActive then
            tActive[#tActive + 1] = t.pPlayer
        end

    end

    return tActive
    
end

-- Check if the class is in the config
function SNR:CheckClass(sClass)

    if not isstring(sClass) then return false end

    for s, b in pairs(SNR.Config.ClassWeapon) do

        if sClass:find(s) then
            return true
        end
    
    end

end

-- Get all the players weapons line on a NPC
function SNR:GetPlayersAimingNPC(tZone, eNPC)

    if not istable(tZone) then return end
    if not IsValid(eNPC) then return end

    local tActive = SNR:GetActivePersons(tZone)
    local iAiming = 0

    for i, p in ipairs(tActive) do

        if not IsValid(p) then continue end
        if SNR.Config.PoliceTeams[team.GetName(p:Team())] then continue end

        local tTrace = p:GetEyeTrace()

        if IsValid(tTrace.Entity) and tTrace.Entity == eNPC then

            if IsValid(p:GetActiveWeapon()) then
                
                local sClass = p:GetActiveWeapon():GetClass()

                if SNR:CheckClass(sClass) then
                    iAiming = iAiming + 1
                end

            end

        end
            
    end

    return iAiming

end]=])
A("addons/opti_sunset_optimize/lua/","sunset_optimize/client/cl_multicore.lua",[=[
local RunConsoleCommand = RunConsoleCommand

local function setMulticore( bool )
	RunConsoleCommand( "mat_queue_mode", -1 )
	RunConsoleCommand( "gmod_mcore_test", (bool and 1 or 0) )
	RunConsoleCommand( "cl_threaded_bone_setup", (bool and 1 or 0) )
	RunConsoleCommand( "r_performant_enable", (bool and 1 or 0) )
end

setMulticore( CreateClientConVar( "cl_multicore", "1", true, true, "Enables/disables multi-core game processing.", 0, 1 ):GetBool() )
cvars.AddChangeCallback( "cl_multicore", function( _, __, value ) setMulticore( value == "1" ) end, "GMod" )]=])
A("addons/opti_sunset_optimize/lua/","sunset_optimize/client/cl_perf_bkeypads.lua",[=[
-- SUNSET PERF 24/09/2026 : ecrans 3D2D des keypads (Billy's Keypads)
-- En mode "auto" (defaut), bKeypads ne coupe les ecrans lointains que si le joueur tombe
-- sous ~45 FPS : au-dessus, chaque keypad a l'ecran dessine son interface complete, a
-- toute distance (1 a 4 ms par image dans les rues de bases).
-- Ici on applique TOUJOURS le fondu de distance deja prevu par l'addon (reglage
-- "optimizations_3d2d_distance", 1000 par defaut), sans activer ses autres degradations
-- "potato" (pluie Matrix, arc-en-ciel, etincelles...) : bKeypads.Performance:Optimizing()
-- n'est pas touche. Un joueur qui a choisi "Aucune" optimisation garde un rendu complet.
-- Aucun fichier de gms_bkeypads n'est modifie (un upload a chaud y efface les liens keypad-porte).

-- Copie de ENT:CanDraw3D2D (gms_bkeypads/lua/entities/bkeypad/cl_init.lua), seule la
-- condition du fondu change : reglage different de "none" au lieu de Optimizing().
local function CanDraw3D2D(self)
	if halo.RenderedEntity() == self then return end

	local entPos = self:GetPos()
	if not entPos:ToScreen().visible then return false end

	local alpha = surface.GetAlphaMultiplier()
	if self:EntIndex() ~= -1 and bKeypads.Settings:Get("optimizations") ~= "none" then
		alpha = alpha * bKeypads.ease.InOutSine(bKeypads.Performance:Alpha3D2D(entPos:DistToSqr(LocalPlayer():GetPos())))
	end

	return alpha > 0, alpha
end

local function apply()
	if not bKeypads or not bKeypads.Performance or not bKeypads.Settings or not bKeypads.ease then return end

	local stored = scripted_ents.GetStored("bkeypad")
	if not stored or not stored.t then return end

	-- Keypads crees plus tard : copies depuis la classe
	stored.t.CanDraw3D2D = CanDraw3D2D

	-- Keypads deja presents : la fonction a ete copiee dans leur table a la creation
	for _, ent in ipairs(ents.FindByClass("bkeypad")) do
		ent.CanDraw3D2D = CanDraw3D2D
	end
end

hook.Add("InitPostEntity", "SunsetPerf.bKeypads.Distance3D2D", apply)

-- Rechargement du fichier en cours de partie
if IsValid(LocalPlayer()) then apply() end
]=])
A("addons/opti_sunset_optimize/lua/","sunset_optimize/client/cl_perf_tfa.lua",[=[
-- SUNSET PERF 24/09/2026 : reglages client TFA appliques UNE SEULE FOIS (cookie),
-- le joueur peut ensuite les remettre comme il veut dans le menu TFA.
--  - cl_tfa_3dscope_quality 1       : lunettes a rendu (SUSAT, VUDU, L115) en demi-resolution
--                                     au lieu de plein ecran (reste net en visee).
--  - cl_tfa_fx_rtscopeblur_passes 1 : flou autour de ces lunettes en 1 passe au lieu de 3.
--  - cl_tfa_fx_muzzleflashsmoke 0   : pas de fumee eclairee a chaque tir (le flash reste).
--  - cl_tfa_fx_ejectionsmoke 0      : pas de fumee d'ejection (douilles deja coupees).

hook.Add("InitPostEntity", "SunsetPerf_TFA_ClientDefaults", function()
	if cookie.GetNumber("sunset_perf_tfa", 0) < 1 then
		RunConsoleCommand("cl_tfa_3dscope_quality", "1")
		RunConsoleCommand("cl_tfa_fx_rtscopeblur_passes", "1")
		RunConsoleCommand("cl_tfa_fx_muzzleflashsmoke", "0")
		RunConsoleCommand("cl_tfa_fx_ejectionsmoke", "0")

		cookie.Set("sunset_perf_tfa", "1")
	end
end)
]=])
A("addons/opti_sunset_optimize/lua/","sunset_optimize/client/cl_perf_zeros.lua",[=[
-- SUNSET PERF 24/09/2026 : reglages client par defaut pour les scripts Zeros (weed zgo2 / meth zmlab2)
-- Applique UNE seule fois par joueur (cookie) : ce sont des preferences, le joueur peut les remettre ensuite.
--   zgo2_cl_smoothgrow 0          : plus de SetModel/SetupBones par plante a chaque frame (croissance par pas de 1 s)
--   zgo2_cl_drawskank 0           : plus de fumee translucide au-dessus des plantes mures
--   zmlab2_cl_vfx_dynamiclight 0  : plus de lumieres dynamiques sur les machines de meth

hook.Add("InitPostEntity", "sunset_perf_zeros", function()
	if cookie.GetNumber("sunset_perf_zeros", 0) < 1 then
		RunConsoleCommand("zgo2_cl_smoothgrow", "0")
		RunConsoleCommand("zgo2_cl_drawskank", "0")
		RunConsoleCommand("zmlab2_cl_vfx_dynamiclight", "0")
		cookie.Set("sunset_perf_zeros", "1")
	end
end)
]=])
A("addons/opti_sunset_optimize/lua/","sunset_optimize/shared/sh_localvoicevolume.lua",[=[
if util.NetworkStringToID("LocalVoiceVolume.Relay") ~= 0 then return end

local plyBits = math.ceil(math.log(game.MaxPlayers(), 2))
local voiceVolumeBits = math.ceil(math.log(100, 2))
local voiceVolumePoll = math.max(0.25, engine.TickInterval())

local PLAYER = FindMetaTable("Player")
local ENTITY = FindMetaTable("Entity")

local PLAYER_IsSpeaking = PLAYER.IsSpeaking
local PLAYER_VoiceVolume = PLAYER.VoiceVolume
local ENTITY_IsValid = ENTITY.IsValid
local ENTITY_IsPlayer = ENTITY.IsPlayer
local ENTITY_EntIndex = ENTITY.EntIndex

if SERVER then
	util.AddNetworkString("LocalVoiceVolume.Claim")
	util.AddNetworkString("LocalVoiceVolume.Relay")

	local function relay(ply, voiceVolume)
		net.Start("LocalVoiceVolume.Relay", true)
			net.WriteUInt(voiceVolume, voiceVolumeBits)
		net.Send(ply)
	end

	local claimed = {}
	net.Receive("LocalVoiceVolume.Claim", function(_, sender)
		local ply = Entity(net.ReadUInt(plyBits))
		-- ply comes straight from the client. Reject anything that isn't a real player:
		-- without this, PLAYER_IsSpeaking() below errors when fed a non-player entindex,
		-- which a malicious client can spam to flood server errors.
		if not ENTITY_IsValid(ply) or not ENTITY_IsPlayer(ply) then return end

		local claim = net.ReadBool()
		if claim then
			if claimed[ply] or not PLAYER_IsSpeaking(ply) then return end

			claimed[ply] = sender

			relay(ply, net.ReadUInt(voiceVolumeBits))

			net.Start("LocalVoiceVolume.Claim")
				net.WriteUInt(ENTITY_EntIndex(ply), plyBits)
			net.Send(sender)
		elseif claimed[ply] == sender then
			claimed[ply] = nil
		end
	end)

	net.Receive("LocalVoiceVolume.Relay", function(_, sender)
		local ply = Entity(net.ReadUInt(plyBits))
		-- Same client-controlled entindex hardening as the Claim handler above.
		if not ENTITY_IsPlayer(ply) or claimed[ply] ~= sender or not PLAYER_IsSpeaking(ply) then return end

		relay(ply, net.ReadUInt(voiceVolumeBits))
	end)

	hook.Add("PlayerDisconnected", "LocalVoiceVolume", function(ply)
		claimed[ply] = nil
	end)

	return
end

LVV_VANILLA_VOICE_VOLUME = LVV_VANILLA_VOICE_VOLUME or PLAYER.VoiceVolume
local LVV_VANILLA_VOICE_VOLUME = LVV_VANILLA_VOICE_VOLUME

local Me
timer.Create("LocalVoiceVolume.LocalPlayer", 0, 0, function()
	if IsValid(LocalPlayer()) then
		Me = LocalPlayer()
		timer.Remove("LocalVoiceVolume.LocalPlayer")
	end
end)

local networkedVoiceVolume = 0
local voice_loopback = GetConVar("voice_loopback")
local claimed = {}

function PLAYER:VoiceVolume()
	if self == Me and not voice_loopback:GetBool() then
		return networkedVoiceVolume
	else
		return LVV_VANILLA_VOICE_VOLUME(self)
	end
end

net.Receive("LocalVoiceVolume.Relay", function()
	networkedVoiceVolume = math.min(net.ReadUInt(voiceVolumeBits) / 100, 100)
end)

hook.Add("PlayerStartVoice", "LocalVoiceVolume", function(ply)
	if not Me or not IsValid(ply) or ply == Me or ply:IsBot() or ply:GetVoiceVolumeScale() ~= 1 then return end

	local timerEndName = "LocalVoiceVolume.End:" .. ply:AccountID()
	if timer.Exists(timerEndName) then
		timer.Start(timerEndName)
	else
		net.Start("LocalVoiceVolume.Claim", true)
			net.WriteUInt(ENTITY_EntIndex(ply), plyBits)
			net.WriteBool(true)
			net.WriteUInt(PLAYER_VoiceVolume(ply), voiceVolumeBits)
		net.SendToServer()
	end
end)

hook.Add("PlayerEndVoice", "LocalVoiceVolume", function(ply)
	if Me and ply == Me then
		networkedVoiceVolume = 0
	end
end)

net.Receive("LocalVoiceVolume.Claim", function()
	local plyId = net.ReadUInt(plyBits)
	local ply = Entity(plyId)
	if not ENTITY_IsValid(ply) then return end

	local timerName = "LocalVoiceVolume:" .. ply:AccountID()
	local timerEndName = "LocalVoiceVolume.End:" .. ply:AccountID()

	timer.Create(timerEndName, 1, 1, function()
		timer.Remove(timerName)
		claimed[ply] = nil

		if ENTITY_IsValid(ply) then
			net.Start("LocalVoiceVolume.Claim")
				net.WriteUInt(plyId, plyBits)
				net.WriteBool(false)
			net.SendToServer()
		end
	end)

	timer.Create(timerName, voiceVolumePoll, 0, function()
		if not ENTITY_IsValid(ply) then
			timer.Remove(timerName)
			timer.Remove(timerEndName)
			claimed[ply] = nil
			return
		end

		if PLAYER_IsSpeaking(ply) and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() then
			timer.Start(timerEndName)

			net.Start("LocalVoiceVolume.Relay", true)
				net.WriteUInt(plyId, plyBits)
				net.WriteUInt(math.Round(PLAYER_VoiceVolume(ply) * 100), voiceVolumeBits)
			net.SendToServer()
		end
	end)
end)]=])
A("addons/opti_sunset_optimize/lua/","sunset_optimize/shared/sh_shootposfix.lua",[=[
-- local addonName = 'Player Shoot Position Fix'
-- local PLAYER = FindMetaTable( 'Player' )
-- function PLAYER:GetRealShootPos()
-- 	if self.m_RealShootPos then
-- 		return self.m_RealShootPos
-- 	end

-- 	return self:GetShootPos()
-- end

-- hook.Add('EntityFireBullets', addonName, function( ply, data )
-- 	if ply:IsPlayer() and ply:Alive() then
-- 		if ply:IsBot() then return end
-- 		if (data.Src == ply:GetShootPos()) then
-- 			data.Src = ply:GetRealShootPos()
-- 			return true
-- 		end
-- 	end
-- end)

-- hook.Add('SetupMove', addonName, function(ply)
-- 	if ply:Alive() then
-- 		if ply:IsBot() then return end
-- 		ply.m_RealShootPos = ply:GetShootPos()
-- 	end
-- end)]=])
A("addons/opti_sunset_pepperspray/lua/","dps/client/cl_functions.lua",[=[
-- Make the player screen good
function DPS:MakeScreenNice()

    timer.Create('DPS:ScreenGood2', 0.05, 0,function()

        local ply = LocalPlayer()

        if ply.iSens and ply.iSens > 0 then
            ply.iSens = ply.iSens - 2
        end

        if ply.iAlpha and ply.iAlpha > 0 then
            ply.iAlpha = ply.iAlpha - 2
        end

        if ply.iRelation and ply.iRelation > 0 then
            ply.iRelation = ply.iRelation - 0.02
        end

        if ply.iBloom and ply.iBloom < 1 then
            ply.iBloom = ply.iBloom + 0.01
        end

        -- Tout est revenu à la normale : on arrête le timer 20Hz
        -- (sinon il tourne indéfiniment sur le client de la victime)
        if (ply.iSens or 0) <= 0 and (ply.iAlpha or 0) <= 0
            and (ply.iRelation or 0) <= 0 and (ply.iBloom or 1) >= 1 then
            timer.Remove('DPS:ScreenGood2')
        end

    end)

end]=])
A("addons/opti_sunset_pepperspray/lua/","dps/client/cl_hooks.lua",[=[
-- Display the Spray on the player screen
hook.Add('HUDPaint','DrawPPbaloon',function()

    local ply = LocalPlayer()
    if not ply.iSens then return end

    local iSens = ply.iSens
    local iBloom = ply.iBloom or 0
    local iRelation = ply.iRelation or 0

    -- Effet totalement dissipé : on coupe le rendu. Sans ce garde,
    -- DrawTexturedRect plein écran + DrawBloom tournent à chaque frame
    -- indéfiniment après une seule pulvérisation.
    if iSens <= 0 and iRelation <= 0 and iBloom >= 1 then return end

    surface.SetDrawColor( ColorAlpha(color_white, iSens/2) )
    surface.DrawTexturedRect( 0, 0, ScrW(), ScrH() )

        -- DrawColorModify est commenté en aval : on n'alloue plus la table
        -- tColorsModif à chaque frame (code mort).

        DrawBloom( iBloom, 5, 9, 9, 1, 1, 1, 0.9, 0.9 )
    --	DrawMotionBlur( 110.35, LocalPlayer().iAlpha, 0)
    --	DrawMotionBlur( 0.35, LocalPlayer().iRelation, 0)

end)]=])
A("addons/opti_sunset_pepperspray/lua/","dps/client/cl_network.lua",[=[
-- When a player use the pepperspray
net.Receive("DPS:ActionsSWEP", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then
        
        local eWeapon = net.ReadEntity()
		if IsValid(eWeapon) and eWeapon:GetClass()== "dps_weapon" then
			eWeapon.SmokeTimer = CurTime() - 5
			eWeapon:EffectThinkSmoke()
		end	

    elseif iAction == 2 then

        local pTarget = net.ReadEntity()
        if not IsValid(pTarget) then return end

        pTarget:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_RANGE_FRENZY, true)		
		
		if pTarget == LocalPlayer() then

			LocalPlayer().bStunShit = false
			LocalPlayer().iSens = LocalPlayer().iSens or 0
			LocalPlayer().iRelation = math.Clamp((LocalPlayer().iRelation or 0) + 330.33,0,1)
			LocalPlayer().iAlpha = math.Clamp( (LocalPlayer().iAlpha or 0)+333,0,100)
			LocalPlayer().iBloom = 0

			timer.Create('DPS:ScreenGood', 3, 1, DPS.MakeScreenNice)

		end
			
		timer.Create('ShittyFuckFuckStun2gavno',0.33,3,function()
            if not IsValid(pTarget) then return end
			pTarget:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_RANGE_FRENZY, true)		
		end)
        
		timer.Create('ShittyFuckFuckStun3gavno',1,1,function()
			if not IsValid(pTarget) then return end
			pTarget:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD,ACT_HL2MP_WALK_ZOMBIE_01, true)	
		end)

    end

end)]=])
A("addons/opti_sunset_pepperspray/lua/","dps/sh_config.lua",[=[
-- Enable/Disable the gas song
DPS.Config.EnableGasSong = true

-- Name of the weapon (Defaullt: "Pepper Spray")
DPS.Config.WeaponName = "Pepper Spray"

-- Max Distance to Spray a player
DPS.Config.MaxDistanceSpray = 400 ^ 2]=])
A("addons/opti_sunset_playerload/lua/","sunset_playerload/client/cl_functions.lua",[=[
--[[
    Sunset PlayerLoad - Fonctions Client
    Version optimisée et standalone
]]

SPL = SPL or {}
SPL.IsInMenu = false
SPL.DisabledHooks = {}

-- ============================================
-- DÉTECTION 32 / 64 BITS
-- ============================================

-- Forçage pour tester le pop-up depuis un client 64 bits (spl_debug_32bits)
SPL.Force32Bit = SPL.Force32Bit or false

-- La branche x86-64 de GMod embarque LuaJIT compilé en x64. Sur la branche
-- 32 bits, jit.arch vaut "x86". Si jit est indisponible (cas théorique), on
-- ne montre rien plutôt que d'afficher un faux positif.
function SPL:Is32Bit()
    if self.Force32Bit then return true end
    if not jit or not isstring(jit.arch) then return false end

    return string.lower(jit.arch) ~= "x64"
end

-- ============================================
-- GESTION DU PRÉCACHE DES MODÈLES
-- ============================================

-- Précacher les modèles un par un
function SPL:PrecacheModels(tModels, fcProgress, fcComplete)
    if not tModels or #tModels == 0 then
        if fcComplete then fcComplete() end
        return
    end
    
    local iCurrent = 0
    local iTotal = #tModels
    local sTimerName = "SPL:PrecacheModels"
    
    if timer.Exists(sTimerName) then
        timer.Remove(sTimerName)
    end
    
    timer.Create(sTimerName, self.Config.TimePerModel, iTotal, function()
        iCurrent = iCurrent + 1
        
        local sModel = tModels[iCurrent]
        if sModel then
            util.PrecacheModel(sModel)
        end
        
        if fcProgress then
            fcProgress(iCurrent, iTotal, sModel)
        end
        
        if iCurrent >= iTotal then
            timer.Remove(sTimerName)
            if fcComplete then fcComplete() end
        end
    end)
end

-- ============================================
-- OPTIMISATIONS
-- ============================================

-- Désactiver les hooks pour optimiser
function SPL:DisableHooks()
    if not self.Config.HooksToDisable then return end
    
    for _, sHookName in ipairs(self.Config.HooksToDisable) do
        local tHooks = hook.GetTable()[sHookName]
        if tHooks then
            self.DisabledHooks[sHookName] = self.DisabledHooks[sHookName] or {}
            for sName, fcCallback in pairs(tHooks) do
                if isstring(sName) and not string.StartWith(sName, "SPL:") then
                    self.DisabledHooks[sHookName][sName] = fcCallback
                    hook.Remove(sHookName, sName)
                end
            end
        end
    end
end

-- Réactiver les hooks
function SPL:EnableHooks()
    for sHookName, tCallbacks in pairs(self.DisabledHooks) do
        for sName, fcCallback in pairs(tCallbacks) do
            hook.Add(sHookName, sName, fcCallback)
        end
    end
    self.DisabledHooks = {}
end

-- ============================================
-- SONS
-- ============================================

function SPL:PlaySound(sType)
    local sSound = self.Config.Sounds[sType]
    if sSound then
        surface.PlaySound(sSound)
    end
end
]=])
A("addons/opti_sunset_playerload/lua/","sunset_playerload/client/cl_interfaces.lua",[=[
--[[
    Sunset PlayerLoad - Interfaces Client (UI DHTML)

    Toute l'interface (accueil + écran de chargement) est rendue en HTML/CSS/JS
    dans un panel DHTML plein écran, même pattern que opti_sunset_f4menu.

    Communication:
      - Lua -> JS : payload JSON injecté dans le HTML à l'ouverture, puis
                    progression poussée via QueueJavascript (SPLProgress/SPLData/SPLDone)
      - JS -> Lua : interface "gmod" (DHTML:AddFunction)

    Une seule page avec 2 vues (accueil / chargement), le JS bascule entre les
    deux. Le fond HTML est opaque: le hook RenderScene (cl_network) coupe le
    rendu du monde tant que GetAlpha() >= 255, le fondu de fermeture se fait
    donc côté Lua (AlphaTo) pour relancer le rendu du monde pendant le fade.

    Clients 32 bits (ou "sunset_ui_lua 1") : même écran en Lua pur, construit
    sur le même cadre par cl_interfaces_lua.lua (vFrame.bLuaMenu = true). Les
    appels Lua -> JS y deviennent des méthodes du cadre (vFrame:SPLProgress...).
]]

SPL = SPL or {}
SPL.MainMenu = nil

-- Sons UI joués depuis le JS (whitelist, le JS n'envoie qu'une clé)
local tUISounds = {
    ["click"] = "ButtonClick",
    ["hover"] = "ButtonHover"
}

-- Échappe une string pour l'injecter dans un string literal JS entre quotes
local function JsStr(s)
    s = tostring(s or "")
    return (s:gsub("\\", "\\\\"):gsub("'", "\\'"):gsub("\r", ""):gsub("\n", "\\n"))
end

-- Construit le payload envoyé au JS (textes, logo, boutons, AFK auto)
local function BuildPayload(sView)

    local sJoinLabel = "Rejoindre"
    local tButtons = {}

    for i, tBtn in ipairs(SPL.Config.Buttons or {}) do
        if tBtn.bIsJoinButton then
            sJoinLabel = tBtn.sName or sJoinLabel
        else
            tButtons[#tButtons + 1] = {
                idx = i,
                name = tBtn.sName or "",
                type = string.lower(tBtn.sType or "default")
            }
        end
    end

    local tPayload = {
        view = sView or "home",
        logo = SPL.Config.LogoURL or "",
        server = SPL.Config.ServerName or "",
        welcome = SPL.Config.WelcomeText or "",
        joinLabel = sJoinLabel,
        buttons = tButtons,
        warning = SPL.Config.EnableWarningText and SPL.Config.WarningText or ""
    }

    if SPL.Config.EnableAutoAFK then
        tPayload.afk = {
            delay = SPL.Config.AutoAFKDelay or 300,
            text = SPL.Config.AutoAFKText or "%s"
        }
    end

    -- Avertissement 32 bits (uniquement si le client tourne en x86)
    if SPL.Config.Enable32BitWarning and SPL:Is32Bit() then
        local tSteps = {}
        for _, sStep in ipairs(SPL.Config.Warning32BitSteps or {}) do
            tSteps[#tSteps + 1] = sStep
        end

        tPayload.x86 = {
            title = SPL.Config.Warning32BitTitle or "",
            text = SPL.Config.Warning32BitText or "",
            steps = tSteps,
            note = SPL.Config.Warning32BitNote or "",
            btn = SPL.Config.Warning32BitButton or "J'ai compris",
            delay = math.max(0, tonumber(SPL.Config.Warning32BitDelay) or 0)
        }
    end

    return tPayload

end

local sMenuHTML = [==[<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
:root{
    --bg0:#0a0d1c; --bg1:#0f1326;
    --card:rgba(255,255,255,.04); --card2:rgba(255,255,255,.08);
    --stroke:rgba(255,255,255,.09); --stroke2:rgba(255,255,255,.18);
    --txt:#eef0ff; --muted:#9aa0c3; --muted2:#6e7494;
    --acc1:#ffb155; --acc2:#ff7a48; --acc3:#ff4d6d;
    --grad:linear-gradient(135deg,#ffb155,#ff7a48 45%,#ff4d6d);
    --green:#2ee6a8; --red:#ff5d6c; --amber:#ffc24b;
}
*{margin:0;padding:0;box-sizing:border-box;-webkit-user-select:none;user-select:none}
html{font-size:calc(min(100vh / 56, 100vw / 100))}
body{font-family:'Plus Jakarta Sans','Segoe UI',Tahoma,sans-serif;width:100vw;height:100vh;overflow:hidden;color:var(--txt);background:var(--bg0)}
svg{width:1.1rem;height:1.1rem;flex-shrink:0}
button{font-family:inherit}

#app{position:absolute;left:0;top:0;right:0;bottom:0;transition:opacity .3s ease}
body.closing #app{opacity:0}

/* ---------- Fond ---------- */
#bg{position:absolute;left:0;top:0;right:0;bottom:0;background:
    radial-gradient(ellipse at 50% -20%, #1a2142 0%, rgba(26,33,66,0) 55%),
    radial-gradient(ellipse at 50% 120%, #120f22 0%, rgba(18,15,34,0) 60%),
    linear-gradient(180deg,#0e1228,#0a0d1c 60%,#08090f)}
.orb{position:absolute;border-radius:50%;pointer-events:none}
#orb1{width:52rem;height:52rem;left:-16rem;top:-18rem;background:radial-gradient(circle,rgba(255,122,72,.16) 0%,rgba(255,122,72,.07) 40%,transparent 68%);animation:drift1 16s ease-in-out infinite alternate}
#orb2{width:56rem;height:56rem;right:-18rem;bottom:-20rem;background:radial-gradient(circle,rgba(120,80,255,.15) 0%,rgba(120,80,255,.06) 40%,transparent 68%);animation:drift2 19s ease-in-out infinite alternate}
@keyframes drift1{to{transform:translate(4rem,3rem)}}
@keyframes drift2{to{transform:translate(-4rem,-3rem)}}
#grid{position:absolute;left:0;top:0;right:0;bottom:0;pointer-events:none;
    background-image:linear-gradient(rgba(255,255,255,.03) 1px,transparent 1px),linear-gradient(90deg,rgba(255,255,255,.03) 1px,transparent 1px);
    background-size:3.2rem 3.2rem;
    -webkit-mask-image:radial-gradient(ellipse at 50% 45%,#000 15%,transparent 75%)}
#pts{position:absolute;left:0;top:0;right:0;bottom:0;overflow:hidden;pointer-events:none}
#pts i{position:absolute;border-radius:50%;background:rgba(255,255,255,.4);box-shadow:0 0 .4rem rgba(255,255,255,.3);animation:floaty linear infinite;opacity:0}
@keyframes floaty{0%{transform:translateY(0);opacity:0}25%{opacity:.6}60%{opacity:.35}100%{transform:translateY(-7rem);opacity:0}}
#vig{position:absolute;left:0;top:0;right:0;bottom:0;background:radial-gradient(ellipse at center,transparent 55%,rgba(0,0,0,.45));pointer-events:none}

/* ---------- Vues ---------- */
.view{position:absolute;left:0;top:0;right:0;bottom:0;display:flex;flex-direction:column;align-items:center;justify-content:center;opacity:0;pointer-events:none;transform:scale(.985);transition:opacity .35s ease,transform .35s ease}
.view.on{opacity:1;pointer-events:auto;transform:scale(1)}

/* ---------- Accueil ---------- */
.hero{display:flex;flex-direction:column;align-items:center}
.hero>*{opacity:0;animation:rise .6s cubic-bezier(.2,.7,.3,1) forwards}
.hero>*:nth-child(1){animation-delay:.08s}
.hero>*:nth-child(2){animation-delay:.16s}
.hero>*:nth-child(3){animation-delay:.28s}
.hero>*:nth-child(4){animation-delay:.38s}
.hero>*:nth-child(5){animation-delay:.46s}
.hero>*:nth-child(6){animation-delay:.56s}
@keyframes rise{from{opacity:0;transform:translateY(1.1rem)}to{opacity:1;transform:translateY(0)}}

.eyebrow{font-size:.92rem;letter-spacing:.45em;text-indent:.45em;text-transform:uppercase;color:var(--muted);font-weight:800;margin-bottom:1.2rem}
#logoBox{height:7.5rem;display:flex;align-items:center;justify-content:center;margin-bottom:2.4rem}
#logoBox img{max-height:100%;max-width:32rem;filter:drop-shadow(0 .8rem 2rem rgba(0,0,0,.55))}
#logoFb{display:none;font-size:4.2rem;font-weight:800;letter-spacing:.06em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent;filter:drop-shadow(0 .6rem 1.6rem rgba(255,99,79,.3))}

#joinBtn{position:relative;display:flex;align-items:center;gap:.9rem;padding:1.05rem 2.4rem 1.05rem 1.4rem;border:none;border-radius:1rem;background:var(--grad);color:#fff;font-weight:800;font-size:1.15rem;cursor:pointer;transition:transform .18s ease,filter .18s ease;box-shadow:0 .9rem 2.6rem rgba(255,99,79,.38)}
#joinBtn:hover{transform:translateY(-2px);filter:brightness(1.1)}
#joinBtn:active{transform:scale(.97)}
#joinBtn:before{content:'';position:absolute;left:-3px;top:-3px;right:-3px;bottom:-3px;border-radius:1.2rem;background:var(--grad);filter:blur(16px);z-index:-1;animation:breath 2.6s ease-in-out infinite}
@keyframes breath{0%,100%{opacity:.3;transform:scale(.97)}50%{opacity:.65;transform:scale(1.04)}}
#joinBtn .jIco{display:flex;width:2.2rem;height:2.2rem;border-radius:.65rem;background:rgba(255,255,255,.18);align-items:center;justify-content:center}
#joinBtn .jIco svg{width:1rem;height:1rem}
#joinBtn .arr{display:flex;opacity:.85;transition:transform .18s ease}
#joinBtn:hover .arr{transform:translateX(.3rem)}
#joinBtn .arr svg{width:1rem;height:1rem}

.orWrap{display:flex;align-items:center;gap:1rem;margin-top:1.9rem;color:var(--muted2);font-size:.7rem;font-weight:800;letter-spacing:.22em;text-indent:.22em;text-transform:uppercase}
.orWrap:before,.orWrap:after{content:'';width:6rem;height:1px;background:linear-gradient(90deg,transparent,var(--stroke2));}
.orWrap:after{background:linear-gradient(90deg,var(--stroke2),transparent)}

#secRow{display:flex;gap:.8rem;margin-top:1rem}
.sb{display:flex;align-items:center;gap:.65rem;padding:.78rem 1.2rem;border-radius:.8rem;background:var(--card);border:1px solid var(--stroke);color:var(--muted);font-weight:700;font-size:.95rem;cursor:pointer;transition:all .18s ease}
.sb:hover{color:var(--txt);background:var(--card2);transform:translateY(-2px);border-color:var(--stroke2)}
.sb:active{transform:scale(.97)}
.sb svg{width:1.05rem;height:1.05rem}
.sb .ext{display:flex;opacity:.4}
.sb .ext svg{width:.8rem;height:.8rem}
.sb.discord:hover{border-color:rgba(88,101,242,.65);color:#b6bdff;box-shadow:0 .4rem 1.4rem rgba(88,101,242,.25)}
.sb.boutique:hover{border-color:rgba(255,194,75,.55);color:var(--amber);box-shadow:0 .4rem 1.4rem rgba(255,194,75,.18)}

#afkChip{display:none;align-items:center;gap:.6rem;margin-top:2rem;padding:.6rem 1.15rem;border-radius:2rem;background:rgba(255,194,75,.07);border:1px solid rgba(255,194,75,.25);color:var(--amber);font-size:.84rem;font-weight:600}
#afkChip .ico{display:flex}
#afkChip svg{width:.95rem;height:.95rem}
#afkChip b{font-variant-numeric:tabular-nums;font-weight:800;margin:0 .25rem}

/* ---------- Chargement ---------- */
.loadBox{display:flex;flex-direction:column;align-items:center;width:40rem;max-width:88vw}
#loadLogoBox{height:4.2rem;display:flex;align-items:center;justify-content:center;margin-bottom:2.2rem}
#loadLogoBox img{max-height:100%;max-width:18rem;filter:drop-shadow(0 .5rem 1.4rem rgba(0,0,0,.5))}
#loadLogoFb{display:none;font-size:2rem;font-weight:800;letter-spacing:.06em;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}

#doneIco{display:none;width:5rem;height:5rem;border-radius:50%;background:rgba(46,230,168,.1);border:1px solid rgba(46,230,168,.45);color:var(--green);align-items:center;justify-content:center;margin-bottom:1.4rem;box-shadow:0 0 2.4rem rgba(46,230,168,.25);animation:pop .5s cubic-bezier(.2,.85,.3,1.35)}
#doneIco svg{width:2.2rem;height:2.2rem}
@keyframes pop{from{opacity:0;transform:scale(.4)}to{opacity:1;transform:scale(1)}}

#steps{display:flex;align-items:center;gap:.7rem;margin-bottom:1.5rem}
.stepDot{width:2.5rem;height:2.5rem;border-radius:50%;background:var(--card2);border:1px solid var(--stroke);display:flex;align-items:center;justify-content:center;color:var(--muted2);transition:all .35s ease}
.stepDot svg{width:1.05rem;height:1.05rem}
.stepDot.on{background:var(--grad);color:#fff;border-color:transparent;box-shadow:0 .35rem 1.4rem rgba(255,99,79,.45)}
.stepDot.done{background:rgba(46,230,168,.12);color:var(--green);border-color:rgba(46,230,168,.45)}
.stepLine{width:4.5rem;height:2px;background:var(--stroke);position:relative;overflow:hidden;border-radius:1px}
.stepLine i{position:absolute;left:0;top:0;bottom:0;width:0;background:var(--grad);transition:width .5s ease}
.stepLine.done i{width:100%}

#stTitle{font-size:1.5rem;font-weight:800;text-align:center}
#stDesc{font-size:.9rem;color:var(--muted);font-weight:500;margin-top:.45rem;text-align:center}

.barWrap{width:100%;margin-top:2.1rem}
.barTop{display:flex;align-items:baseline;justify-content:space-between;margin-bottom:.55rem}
#pct{font-size:1.5rem;font-weight:800;font-variant-numeric:tabular-nums;background:var(--grad);-webkit-background-clip:text;-webkit-text-fill-color:transparent}
#cnt{font-size:.8rem;color:var(--muted2);font-weight:700;font-variant-numeric:tabular-nums}
.bar{width:100%;height:1.05rem;border-radius:1rem;background:rgba(255,255,255,.06);border:1px solid var(--stroke);overflow:hidden;position:relative}
#fill{height:100%;width:0%;border-radius:1rem;background:var(--grad);box-shadow:0 0 1.2rem rgba(255,122,72,.55);position:relative;overflow:hidden;min-width:0}
.sheen{position:absolute;left:0;top:0;right:0;bottom:0;background:linear-gradient(110deg,transparent 30%,rgba(255,255,255,.4) 50%,transparent 70%);animation:sheen 1.5s linear infinite}
@keyframes sheen{from{transform:translateX(-100%)}to{transform:translateX(100%)}}
.mChip{height:1.8rem;margin-top:.8rem;display:flex;align-items:center;justify-content:center}
#mName{font-family:Consolas,monospace;font-size:.76rem;color:var(--muted2);background:var(--card);border:1px solid var(--stroke);border-radius:.5rem;padding:.28rem .7rem;max-width:100%;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#mName:empty{display:none}

/* ---------- Avertissement bas de page ---------- */
#warn{position:absolute;bottom:1.7rem;left:0;right:0;display:none;align-items:center;justify-content:center;gap:.55rem;color:var(--muted2);font-size:.84rem;font-weight:600}
#warn svg{width:.95rem;height:.95rem;color:var(--amber);opacity:.8}

/* ---------- Pop-up "jeu en 32 bits" ---------- */
#m32{position:absolute;left:0;top:0;right:0;bottom:0;z-index:50;display:none;align-items:center;justify-content:center;background:rgba(4,6,14,.72)}
#m32.on{display:flex;animation:fade .28s ease}
@keyframes fade{from{opacity:0}to{opacity:1}}
#m32card{width:60rem;max-width:92vw;border-radius:1.2rem;background:linear-gradient(180deg,#151a33,#0d1122);border:1px solid rgba(255,194,75,.3);box-shadow:0 1.8rem 5rem rgba(0,0,0,.65),0 0 3rem rgba(255,177,85,.07);animation:mIn .38s cubic-bezier(.2,.85,.3,1.25);overflow:hidden}
@keyframes mIn{from{opacity:0;transform:translateY(1.2rem) scale(.96)}to{opacity:1;transform:none}}
#m32card .hd{display:flex;align-items:center;gap:1rem;padding:1.5rem 1.8rem 0}
#m32card .hd .ic{width:2.8rem;height:2.8rem;flex-shrink:0;border-radius:.75rem;display:flex;align-items:center;justify-content:center;color:var(--amber);background:rgba(255,194,75,.12);border:1px solid rgba(255,194,75,.42)}
#m32card .hd .ic svg{width:1.45rem;height:1.45rem}
#m32card .hd h3{font-size:1.45rem;font-weight:800;line-height:1.2}
#m32card .hd .tag{margin-left:auto;flex-shrink:0;padding:.3rem .7rem;border-radius:.45rem;background:rgba(255,93,108,.12);border:1px solid rgba(255,93,108,.4);color:var(--red);font-size:.68rem;font-weight:800;letter-spacing:.12em;text-indent:.12em;text-transform:uppercase}
#m32txt{padding:1rem 1.8rem 0;font-size:.92rem;line-height:1.6;color:var(--muted);font-weight:500}
#m32cols{display:flex;gap:1.6rem;align-items:center;padding:1.4rem 1.8rem 0}
#m32steps{flex:1;display:flex;flex-direction:column;gap:.85rem}
#m32steps li{list-style:none;display:flex;align-items:flex-start;gap:.75rem;font-size:.92rem;line-height:1.45;color:var(--txt);font-weight:600}
#m32steps .n{width:1.6rem;height:1.6rem;flex-shrink:0;margin-top:.05rem;border-radius:50%;background:var(--grad);color:#fff;font-size:.78rem;font-weight:800;display:flex;align-items:center;justify-content:center;box-shadow:0 .2rem .8rem rgba(255,99,79,.35)}
#m32note{margin-top:.3rem;display:flex;gap:.55rem;align-items:flex-start;font-size:.78rem;line-height:1.45;color:var(--muted2);font-weight:500}
#m32note svg{width:.9rem;height:.9rem;margin-top:.12rem;opacity:.7}
#m32foot{display:flex;align-items:center;gap:1rem;padding:1.5rem 1.8rem 1.6rem}
#m32ok{margin-left:auto;padding:.85rem 1.9rem;border:none;border-radius:.8rem;background:var(--grad);color:#fff;font-size:1rem;font-weight:800;cursor:pointer;transition:transform .18s ease,filter .18s ease;box-shadow:0 .6rem 1.8rem rgba(255,99,79,.32)}
#m32ok:hover{transform:translateY(-2px);filter:brightness(1.1)}
#m32ok:active{transform:scale(.97)}
#m32ok.wait{background:var(--card2);color:var(--muted2);box-shadow:none;cursor:default;pointer-events:none}
#m32hint{font-size:.8rem;color:var(--muted2);font-weight:600}

/* Reproduction de la fenêtre Steam */
.stw{width:24rem;flex-shrink:0;border-radius:.6rem;background:#22252c;border:1px solid rgba(255,255,255,.08);box-shadow:0 .8rem 2.2rem rgba(0,0,0,.45);padding:1rem;font-size:.8rem;color:#c7d0dd}
.stw .sTitle{display:flex;align-items:center;font-size:1.05rem;font-weight:700;color:#fff;margin-bottom:.9rem}
.stw .sTitle i{margin-left:auto;font-style:normal;color:#6b7280}
.stw .sLbl{font-size:.62rem;font-weight:800;letter-spacing:.1em;text-indent:.1em;text-transform:uppercase;color:#7b91a8;margin-bottom:.5rem}
.stw .sList{background:#1a1d23;border-radius:.35rem;padding:.5rem}
.stw .sOpt{position:relative;display:flex;align-items:center;gap:.6rem;padding:.55rem .6rem;border-radius:.3rem}
.stw .sOpt.sel{background:rgba(42,127,212,.1);outline:2px solid var(--amber);outline-offset:-1px;color:#fff;font-weight:700}
.stw .rad{width:.85rem;height:.85rem;border-radius:50%;background:#fff;flex-shrink:0;position:relative}
.stw .rad.on{background:#1a9fff;box-shadow:inset 0 0 0 .18rem #fff}
.stw .sChk{position:relative;display:flex;align-items:center;gap:.6rem;margin-top:.8rem;padding:.2rem 0}
.stw .box{width:.95rem;height:.95rem;border-radius:.2rem;background:#1a9fff;color:#fff;font-size:.65rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;outline:2px solid var(--amber);outline-offset:2px}
.stw .sFoot{display:flex;justify-content:center;gap:.6rem;margin-top:1.1rem}
.stw .sBtn{position:relative;padding:.45rem 1.5rem;border-radius:.25rem;background:#3d4450;color:#c7d0dd;font-weight:600}
.stw .sBtn.play{background:#2a7fd4;color:#fff;outline:2px solid var(--amber);outline-offset:2px}
</style>
</head>
<body>
<div id="app">
    <div id="bg"></div>
    <div class="orb" id="orb1"></div>
    <div class="orb" id="orb2"></div>
    <div id="grid"></div>
    <div id="pts"></div>
    <div id="vig"></div>

    <div id="vHome" class="view">
        <div class="hero">
            <div class="eyebrow" id="welcome"></div>
            <div id="logoBox"><img id="logo" alt=""><span id="logoFb"></span></div>
            <button id="joinBtn"><span class="jIco" id="jIco"></span><span id="jLabel"></span><span class="arr" id="jArr"></span></button>
            <div class="orWrap" id="orWrap">Liens utiles</div>
            <div id="secRow"></div>
            <div id="afkChip"></div>
        </div>
    </div>

    <div id="vLoad" class="view">
        <div class="loadBox">
            <div id="loadLogoBox"><img id="loadLogo" alt=""><span id="loadLogoFb"></span></div>
            <div id="doneIco"></div>
            <div id="steps">
                <div class="stepDot" id="dot1"></div>
                <div class="stepLine" id="line1"><i></i></div>
                <div class="stepDot" id="dot2"></div>
            </div>
            <h2 id="stTitle"></h2>
            <p id="stDesc"></p>
            <div class="barWrap">
                <div class="barTop"><span id="pct">0%</span><span id="cnt"></span></div>
                <div class="bar"><div id="fill"><div class="sheen"></div></div></div>
                <div class="mChip"><span id="mName"></span></div>
            </div>
        </div>
    </div>

    <div id="warn"><span id="warnIco"></span><span id="warnTxt"></span></div>

    <div id="m32">
        <div id="m32card">
            <div class="hd">
                <span class="ic" id="m32ico"></span>
                <h3 id="m32title"></h3>
                <span class="tag">32 bits</span>
            </div>
            <p id="m32txt"></p>
            <div id="m32cols">
                <div class="stw">
                    <div class="sTitle">Garry's Mod<i>&#10005;</i></div>
                    <div class="sLbl">Sélectionnez une option de lancement (2)</div>
                    <div class="sList">
                        <div class="sOpt"><span class="rad"></span>Jouer à Garry's Mod</div>
                        <div class="sOpt sel"><span class="rad on"></span>Play Garry's Mod (64-bit)</div>
                    </div>
                    <div class="sChk"><span class="box">&#10003;</span>Toujours utiliser cette option</div>
                    <div class="sFoot">
                        <span class="sBtn play">Jouer</span>
                        <span class="sBtn">Annuler</span>
                    </div>
                </div>
                <div>
                    <ol id="m32steps"></ol>
                    <div id="m32note"></div>
                </div>
            </div>
            <div id="m32foot">
                <span id="m32hint"></span>
                <button id="m32ok"></button>
            </div>
        </div>
    </div>
</div>
<script>
var DATA = __PAYLOAD__;

/* ---------- Icônes (style feather, stroke) ---------- */
var ICONS = {
    play:'<polygon points="6 4 20 12 6 20 6 4"/>',
    msg:'<path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z"/>',
    tool:'<path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>',
    cart:'<circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/>',
    external:'<path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/>',
    clock:'<circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/>',
    alert:'<path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/>',
    check:'<polyline points="20 6 9 17 4 12"/>',
    box:'<path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/>',
    db:'<ellipse cx="12" cy="5" rx="9" ry="3"/><path d="M21 12c0 1.66-4 3-9 3s-9-1.34-9-3"/><path d="M3 5v14c0 1.66 4 3 9 3s9-1.34 9-3V5"/>',
    chevR:'<polyline points="9 18 15 12 9 6"/>'
};
function I(n){return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+(ICONS[n]||ICONS.external)+'</svg>';}
function esc(s){return String(s==null?'':s).replace(/[&<>"']/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c];});}
function snd(k){try{gmod.PlaySound(k||'click');}catch(e){}}

var STAGES={
    1:{t:'Chargement des modèles',d:'Préparation des modèles pour votre expérience de jeu...'},
    2:{t:'Synchronisation des données',d:'Synchronisation de vos données avec le serveur...'},
    3:{t:'Chargement terminé !',d:'Téléportation en ville...'}
};

var state={started:false,closing:false,stage:0,target:0,shown:0,dataT0:0,dataDur:0};

function showView(v){
    document.getElementById('vHome').classList.toggle('on',v==='home');
    document.getElementById('vLoad').classList.toggle('on',v==='load');
}

/* ---------- Étapes du chargement ---------- */
function setStage(n){
    if(state.stage===n)return;
    state.stage=n;
    var d1=document.getElementById('dot1'),d2=document.getElementById('dot2'),l1=document.getElementById('line1');
    var st=STAGES[n]||STAGES[1];
    document.getElementById('stTitle').textContent=st.t;
    document.getElementById('stDesc').textContent=st.d;
    if(n===1){
        d1.className='stepDot on';d2.className='stepDot';l1.className='stepLine';
    }else if(n===2){
        d1.className='stepDot done';d1.innerHTML=I('check');
        d2.className='stepDot on';l1.className='stepLine done';
        state.shown=0;state.target=0;
        document.getElementById('cnt').textContent='';
        document.getElementById('mName').textContent='';
    }else if(n===3){
        d1.className='stepDot done';d2.className='stepDot done';d2.innerHTML=I('check');
        document.getElementById('steps').style.display='none';
        document.getElementById('doneIco').style.display='flex';
        state.target=100;state.dataDur=0;
        document.getElementById('cnt').textContent='';
        document.getElementById('mName').textContent='';
    }
}

/* ---------- Animation de la barre (lissée via rAF) ---------- */
function loop(){
    if(state.stage===2&&state.dataDur>0){
        state.target=Math.min(100,(Date.now()-state.dataT0)/state.dataDur*100);
    }
    state.shown+=(state.target-state.shown)*0.12;
    if(state.target-state.shown<0.05)state.shown=state.target;
    document.getElementById('fill').style.width=state.shown+'%';
    document.getElementById('pct').textContent=Math.floor(state.shown)+'%';
    requestAnimationFrame(loop);
}

/* ---------- API appelée depuis le Lua ---------- */
window.SPLShowLoading=function(){
    if(state.started)return;
    state.started=true;setStage(1);showView('load');
};
window.SPLProgress=function(p,i,t,m){
    if(state.stage!==1)setStage(1);
    state.target=Math.max(0,Math.min(100,Number(p)||0));
    document.getElementById('cnt').textContent=(t>0)?(i+' / '+t):'';
    var base=String(m||'');
    var sl=base.lastIndexOf('/');
    document.getElementById('mName').textContent=(sl>=0)?base.substring(sl+1):base;
};
window.SPLData=function(ms){
    setStage(2);
    state.dataT0=Date.now();
    state.dataDur=Math.max(300,Number(ms)||1000);
};
window.SPLDone=function(){setStage(3);};
window.SPLClose=function(){
    state.closing=true;
    document.body.classList.add('closing');
};

/* ---------- Pop-up "jeu en 32 bits" ---------- */
function hide32(){
    var m=document.getElementById('m32');
    if(m)m.classList.remove('on');
}
window.SPLShow32=function(d){
    d=d||DATA.x86;
    if(!d)return;
    var ok=document.getElementById('m32ok');
    document.getElementById('m32ico').innerHTML=I('alert');
    document.getElementById('m32title').textContent=d.title||'';
    document.getElementById('m32txt').textContent=d.text||'';

    var ol=document.getElementById('m32steps');
    ol.innerHTML='';
    // util.TableToJSON sérialise une table vide en objet: on sécurise
    var steps=(d.steps&&d.steps.length)?d.steps:[];
    steps.forEach(function(s,i){
        var li=document.createElement('li');
        li.innerHTML='<span class="n">'+(i+1)+'</span><span>'+esc(s)+'</span>';
        ol.appendChild(li);
    });

    var note=document.getElementById('m32note');
    if(d.note){note.innerHTML=I('alert')+'<span>'+esc(d.note)+'</span>';note.style.display='flex';}
    else{note.style.display='none';}

    var lbl=d.btn||'J\'ai compris';
    ok.textContent=lbl;
    ok.onclick=function(){snd('click');hide32();};
    ok.onmouseenter=function(){snd('hover');};

    var left=Math.floor(Number(d.delay)||0);
    if(left>0){
        ok.className='wait';
        ok.textContent=lbl+' ('+left+')';
        var iv=setInterval(function(){
            left--;
            if(left>0){ok.textContent=lbl+' ('+left+')';return;}
            clearInterval(iv);
            ok.className='';
            ok.textContent=lbl;
        },1000);
    }else{
        ok.className='';
    }

    document.getElementById('m32').classList.add('on');
};

/* ---------- Lancement du chargement ---------- */
function startLoading(afk){
    if(state.started||state.closing)return;
    state.started=true;
    hide32();
    setStage(1);
    showView('load');
    try{gmod.StartLoading(afk?true:false);}catch(e){}
}

/* ---------- Init ---------- */
function btnIcon(name){
    name=(name||'').toLowerCase();
    if(name.indexOf('disc')>=0)return 'msg';
    if(name.indexOf('work')>=0)return 'tool';
    if(name.indexOf('bout')>=0||name.indexOf('shop')>=0)return 'cart';
    return 'external';
}
function initLogo(imgId,fbId){
    var im=document.getElementById(imgId),fb=document.getElementById(fbId);
    fb.textContent=DATA.server||'';
    if(DATA.logo){
        im.src=DATA.logo;
        im.onerror=function(){im.style.display='none';fb.style.display='inline';};
    }else{
        im.style.display='none';fb.style.display='inline';
    }
}
function init(){
    document.getElementById('welcome').textContent=DATA.welcome||'';
    initLogo('logo','logoFb');
    initLogo('loadLogo','loadLogoFb');
    document.getElementById('jIco').innerHTML=I('play');
    document.getElementById('jArr').innerHTML=I('chevR');
    document.getElementById('jLabel').textContent=DATA.joinLabel||'Rejoindre';
    document.getElementById('dot1').innerHTML=I('box');
    document.getElementById('dot2').innerHTML=I('db');
    document.getElementById('doneIco').innerHTML=I('check');

    var jb=document.getElementById('joinBtn');
    jb.onclick=function(){snd('click');startLoading(false);};
    jb.onmouseenter=function(){snd('hover');};

    // util.TableToJSON peut sérialiser une table vide en objet: on sécurise
    var btns=(DATA.buttons&&DATA.buttons.length)?DATA.buttons:[];
    var row=document.getElementById('secRow');
    btns.forEach(function(b){
        var el=document.createElement('button');
        el.className='sb '+String(b.type||'default').toLowerCase();
        el.innerHTML=I(btnIcon(b.name))+'<span>'+esc(b.name)+'</span><span class="ext">'+I('external')+'</span>';
        el.onclick=function(){snd('click');try{gmod.Action(b.idx);}catch(e){}};
        el.onmouseenter=function(){snd('hover');};
        row.appendChild(el);
    });
    if(!btns.length){
        row.style.display='none';
        document.getElementById('orWrap').style.display='none';
    }

    if(DATA.warning){
        document.getElementById('warnIco').innerHTML=I('alert');
        document.getElementById('warnTxt').textContent=DATA.warning;
        document.getElementById('warn').style.display='flex';
    }

    if(DATA.afk&&DATA.afk.delay>0){
        var chip=document.getElementById('afkChip');
        var parts=String(DATA.afk.text||'%s').split('%s');
        chip.innerHTML='<span class="ico">'+I('clock')+'</span><span>'+esc(parts[0]||'')+'<b id="afkT">--:--</b>'+esc(parts.slice(1).join(''))+'</span>';
        chip.style.display='inline-flex';
        var end=Date.now()+DATA.afk.delay*1000;
        setInterval(function(){
            var r=Math.max(0,Math.ceil((end-Date.now())/1000));
            var mm=Math.floor(r/60),ss=r%60;
            var el=document.getElementById('afkT');
            if(el)el.textContent=(mm<10?'0':'')+mm+':'+(ss<10?'0':'')+ss;
            if(r<=0)startLoading(true);
        },250);
    }

    // Particules décoratives du fond
    var pts=document.getElementById('pts');
    for(var i=0;i<22;i++){
        var s=document.createElement('i');
        var sz=0.12+(i%4)*0.05;
        s.style.left=((i*37+13)%100)+'%';
        s.style.top=(18+(i*53)%72)+'%';
        s.style.width=sz+'rem';
        s.style.height=sz+'rem';
        s.style.animationDuration=(7+(i%7)*1.7)+'s';
        s.style.animationDelay=(-(i*1.3))+'s';
        pts.appendChild(s);
    }

    if(DATA.view==='loading'){
        state.started=true;
        setStage(1);
        showView('load');
    }else{
        showView('home');
        // Avertissement 32 bits par dessus l'accueil (jamais pendant le chargement)
        if(DATA.x86)SPLShow32(DATA.x86);
    }
    requestAnimationFrame(loop);
    try{gmod.Ready();}catch(e){}
}
init();
</script>
</body>
</html>]==]

-- ============================================
-- CRÉATION DU PANEL DHTML PLEIN ÉCRAN
-- ============================================

local function CreateMenuPanel(sView)

    if IsValid(SPL.MainMenu) then
        SPL.MainMenu:Remove()
    end

    SPL.IsInMenu = true
    SPL.LoadingStarted = false

    -- Désactiver les hooks de rendu pour optimiser pendant le menu
    SPL:DisableHooks()

    local vFrame = vgui.Create("DPanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    -- Pas de saisie clavier nécessaire (aucun champ texte), on laisse les
    -- binds bloqués par le hook PlayerBindPress (cl_network)
    vFrame:SetKeyboardInputEnabled(false)
    function vFrame:Paint(w, h) end

    function vFrame:OnRemove()
        -- Sécurité: stoppe les timers de chargement si le menu disparaît
        timer.Remove("SPL:PrecacheModels")
        timer.Remove("SPL:DataStage")
    end

    -- Client 32 bits : version Lua (cl_interfaces_lua.lua). Le DHTML plein
    -- écran lance un navigateur Chromium que l'espace mémoire 32 bits ne peut
    -- plus contenir (crash à l'ouverture). Même cadre, même payload.
    if SPL.UseLuaMenu and SPL:UseLuaMenu() then
        local bOk, sErr = pcall(SPL.BuildLuaMenu, SPL, vFrame, BuildPayload(sView))
        if bOk then
            SPL.MainMenu = vFrame
            return vFrame
        end
        ErrorNoHalt("[SPL] Interface Lua indisponible, retour au HTML : " .. tostring(sErr) .. "\n")
        vFrame:Clear()
    end

    local vHTML = vgui.Create("DHTML", vFrame)
    vHTML:Dock(FILL)
    vHTML:SetMouseInputEnabled(true)
    vFrame.vHTML = vHTML

    -- ============================================
    -- BRIDGE JS -> LUA
    -- ============================================

    -- Clic sur "Rejoindre" ou compte à rebours AFK écoulé (bAfk = true)
    vHTML:AddFunction("gmod", "StartLoading", function(bAfk)
        SPL:BeginLoading(tobool(bAfk))
    end)

    -- Boutons secondaires: exécute la fcFunction de la config (Discord, etc.)
    vHTML:AddFunction("gmod", "Action", function(iIdx)
        local tBtn = SPL.Config.Buttons[math.floor(tonumber(iIdx) or 0)]
        if tBtn and not tBtn.bIsJoinButton and isfunction(tBtn.fcFunction) then
            tBtn.fcFunction()
        end
    end)

    vHTML:AddFunction("gmod", "PlaySound", function(sKey)
        local sType = tUISounds[sKey]
        if sType then SPL:PlaySound(sType) end
    end)

    -- Page chargée (rien à faire ici: pas de focus clavier à donner)
    vHTML:AddFunction("gmod", "Ready", function() end)

    -- Injection du payload initial directement dans le HTML
    -- ("</" échappé pour ne pas pouvoir fermer la balise <script>)
    local sJson = util.TableToJSON(BuildPayload(sView)) or "{}"
    sJson = sJson:gsub("</", "<\\/")

    local sHtml = sMenuHTML:gsub("__PAYLOAD__", function() return sJson end, 1)
    vHTML:SetHTML(sHtml)

    SPL.MainMenu = vFrame

    return vFrame

end

-- ============================================
-- MENU PRINCIPAL
-- ============================================

function SPL:OpenMainMenu()
    CreateMenuPanel("home")
end

-- ============================================
-- CHARGEMENT (précache modèles + données)
-- ============================================

-- Pilote le chargement et pousse la progression au JS (ou au panel Lua des
-- clients 32 bits : mêmes appels, en méthodes du cadre).
-- Appelé par le bridge (clic Rejoindre / AFK auto) ou par OpenLoadingMenu.
function SPL:BeginLoading(bAutoAFK)

    if self.LoadingStarted then return end

    local vFrame = self.MainMenu
    if not IsValid(vFrame) or not (vFrame.bLuaMenu or IsValid(vFrame.vHTML)) then return end

    self.LoadingStarted = true
    bAutoAFK = bAutoAFK and true or false

    local vHTML = vFrame.vHTML       -- nil en version Lua
    local bLua = vFrame.bLuaMenu == true

    -- Stage 2: données serveur (la barre s'anime toute seule côté JS, le
    -- serveur charge les données en parallèle sur la même durée)
    local function StartStage2()
        if not IsValid(vFrame) then return end

        -- Modèles chargés -> le serveur lance le chargement des données.
        -- Toujours envoyé, même sans modèle à précharger, pour que
        -- LoadPlayerDatas tourne dans tous les cas (machine à états 0->1->2).
        net.Start("SPL:LoadingProgress")
            net.WriteUInt(1, 8)
        net.SendToServer()

        timer.Simple(0.5, function()
            if not IsValid(vFrame) or not (bLua or IsValid(vHTML)) then return end

            local iDataCount = #SPL:GetAllDatas()
            local fDuration = math.max(1, iDataCount * SPL.Config.TimePerData)
            if bLua then
                vFrame:SPLData(math.floor(fDuration * 1000))
            else
                vHTML:QueueJavascript("window.SPLData && SPLData(" .. math.floor(fDuration * 1000) .. ");")
            end

            timer.Create("SPL:DataStage", fDuration + 0.2, 1, function()
                if not IsValid(vFrame) then return end

                SPL:PlaySound("LoadingComplete")

                net.Start("SPL:LoadingProgress")
                    net.WriteUInt(2, 8)
                    net.WriteBool(bAutoAFK) -- Envoi auto en Zone AFK ?
                net.SendToServer()

                if bLua then
                    vFrame:SPLDone()
                elseif IsValid(vHTML) then
                    vHTML:QueueJavascript("window.SPLDone && SPLDone();")
                end

                -- Laisser l'écran "terminé" visible un instant, puis fondu.
                -- AlphaTo < 255 => le hook RenderScene (cl_network) relance le
                -- rendu du monde pendant le fondu (pas de flash noir).
                timer.Simple(0.9, function()
                    if not IsValid(vFrame) then return end
                    vFrame:AlphaTo(0, 0.4, 0, function()
                        if IsValid(vFrame) then vFrame:Remove() end
                        SPL.IsInMenu = false
                        SPL:EnableHooks()
                    end)
                end)
            end)
        end)
    end

    -- Stage 1: précache des modèles, progression poussée au JS
    local tModels = self:GetModelsToLoad()

    if #tModels > 0 then
        if bLua then
            vFrame:SPLProgress(0, 0, #tModels, "")
        else
            vHTML:QueueJavascript("window.SPLProgress && SPLProgress(0,0," .. #tModels .. ",'');")
        end

        self:PrecacheModels(tModels,
            function(iCurrent, iTotal, sModel)
                if bLua then
                    if IsValid(vFrame) then vFrame:SPLProgress((iCurrent / iTotal) * 100, iCurrent, iTotal, sModel) end
                    return
                end
                if not IsValid(vHTML) then return end
                vHTML:QueueJavascript(string.format(
                    "window.SPLProgress && SPLProgress(%.2f,%d,%d,'%s');",
                    (iCurrent / iTotal) * 100, iCurrent, iTotal, JsStr(sModel)
                ))
            end,
            StartStage2
        )
    else
        StartStage2()
    end

end

-- Ouvre directement l'écran de chargement (net action 2 / debug).
-- Si le menu est déjà ouvert, on bascule juste la vue côté JS.
function SPL:OpenLoadingMenu(bAutoAFK)

    bAutoAFK = bAutoAFK and true or false

    if IsValid(self.MainMenu) and IsValid(self.MainMenu.vHTML) then
        self.MainMenu.vHTML:QueueJavascript("window.SPLShowLoading && SPLShowLoading();")
    elseif IsValid(self.MainMenu) and self.MainMenu.bLuaMenu then
        self.MainMenu:SPLShowLoading()
    else
        CreateMenuPanel("loading")
    end

    self:BeginLoading(bAutoAFK)

end

-- ============================================
-- FERMER LE MENU
-- ============================================

function SPL:CloseMenu()

    local vFrame = self.MainMenu

    if IsValid(vFrame) then
        if IsValid(vFrame.vHTML) then
            vFrame.vHTML:QueueJavascript("window.SPLClose && SPLClose();")
        elseif vFrame.bLuaMenu then
            vFrame:SPLClose()
        end
        vFrame:AlphaTo(0, 0.25, 0, function()
            if IsValid(vFrame) then vFrame:Remove() end
        end)
    end

    self.IsInMenu = false
    self:EnableHooks()

end
]=])

