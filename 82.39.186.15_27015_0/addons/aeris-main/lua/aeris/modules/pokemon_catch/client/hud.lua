-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pokemon_catch/client/hud.lua
local iSelectedSlot = 1
local iCenterVisualIndex = 3

local sBindUse = "aeris_trainer_team_use"

local RY = function(x) return ScrH() * (x / 1080) end

local iBaseSize = RY(48)
local iSelectedSize = RY(60)
local iSlotGap = RY(12)
local iKeyW, iKeyH = RY(26), RY(22)
local iHudX = RY(40)
local iRowCenterY = RY(156) + iSelectedSize / 2

local COLOR_INK_25 = Color(11, 34, 82, 255 * 0.25)
local COLOR_INK_35 = Color(11, 34, 82, 255 * 0.35)
local COLOR_WHITE_25 = Color(255, 255, 255, 255 * 0.25)
local COLOR_WHITE_45 = Color(255, 255, 255, 255 * 0.45)
local COLOR_WHITE_70 = Color(255, 255, 255, 255 * 0.7)
local COLOR_BRAND = Color(28, 123, 236)
local COLOR_SURFACE = Color(231, 242, 253)

local function GetUsePromptKey()
    if Aeris.Bind and Aeris.Bind.GetBindValue then
        return Aeris.Bind:GetBindValue(sBindUse, KEY_E)
    end

    return "E"
end

local function GetSlotCenters()
    local tCenters = {}
    local x = iHudX + iKeyW + iSlotGap

    for iVisual = 1, Aeris.PokemonCatch:GetTeamMaxSlots() do
        local iSize = (iVisual == iCenterVisualIndex) and iSelectedSize or iBaseSize

        tCenters[iVisual] = {
            x = x + iSize / 2,
            y = iRowCenterY,
            size = iSize,
        }

        x = x + iSize + iSlotGap
    end

    return tCenters
end

local function WrapTeamSlot(iSlot, iMaxSlots)
    return ((iSlot - 1) % iMaxSlots) + 1
end

local function GetTeamSlotForVisualIndex(iVisualIndex)
    local iMaxSlots = Aeris.PokemonCatch:GetTeamMaxSlots()
    local iOffset = iVisualIndex - iCenterVisualIndex

    return WrapTeamSlot(iSelectedSlot + iOffset, iMaxSlots)
end

local function GetTeamSlotEntry(iTeamSlot)
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or not Aeris.PokemonCatch then return end

    return Aeris.PokemonCatch:GetLocalTrainerTeamEntry(iTeamSlot)
end

local function GetTeamSlotLabel(iTeamSlot)
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or not Aeris.PokemonCatch then return "Slot vide" end

    local tEntry = GetTeamSlotEntry(iTeamSlot)

    if Aeris.PokemonCatch.GetTeamSlotLabel then
        return Aeris.PokemonCatch:GetTeamSlotLabel(pLocal, iTeamSlot, tEntry)
    end

    return "Slot vide"
end

local function PaintHealthBar(RNDX, iCenterX, iY, iSize, flHealthPercent)
	local iBarW, iBarH = iSize - RY(8), RY(5)
	local iBarX = iCenterX - iBarW / 2
	local flRatio = math.Clamp(flHealthPercent, 0, 1)

	RNDX.Draw(iBarH / 2, iBarX, iY, iBarW, iBarH, COLOR_WHITE_25)
	RNDX.Draw(iBarH / 2, iBarX, iY, iBarW * flRatio, iBarH, Aeris.HUD.GetHealthColor(flRatio))
end

local function PaintUsePrompt(RNDX, iCenterX, iCenterY, iSize)
	local iBadge = RY(24)
	local iBorder = RY(2)
	local iBadgeX = iCenterX + iSize / 2 - iBadge + RY(4)
	local iBadgeY = iCenterY + iSize / 2 - iBadge + RY(4)

	RNDX.Draw(RY(8) + iBorder, iBadgeX - iBorder, iBadgeY - iBorder, iBadge + iBorder * 2, iBadge + iBorder * 2, color_white)
	RNDX.Draw(RY(8), iBadgeX, iBadgeY, iBadge, iBadge, COLOR_SURFACE)
	draw.SimpleText(GetUsePromptKey(), Aeris.HUD.Font(13, "Bold"), iBadgeX + iBadge / 2, iBadgeY + iBadge / 2,
		COLOR_BRAND, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function PaintArrowKey(RNDX, iX, iDir)
	local iY = iRowCenterY - iKeyH / 2
	local iIcon = RY(14)

	RNDX.Draw(RY(6), iX, iY, iKeyW, iKeyH, COLOR_INK_25)
	RNDX.DrawOutlined(RY(6), iX, iY, iKeyW, iKeyH, COLOR_WHITE_70, RY(1.5))

	local mArrow = Argon:Material(iDir < 0 and "aeris/hud_v2/arrow_left.png" or "aeris/hud_v2/arrow_right.png")
	RNDX.DrawMaterial(0, iX + (iKeyW - iIcon) / 2, iRowCenterY - iIcon / 2, iIcon, iIcon, color_white, mArrow)
end

local function PaintAskingToDeploy(RNDX, iCenterX, iCenterY, iSize, bSelected)

    local iIconSize = RY(30)
    if bSelected then
        iIconSize = RY(34)
    end

    local mIcon = Argon:Material("aeris/hud/ask_deploy.png")

    local iOffsetY = math.sin(CurTime() * 8) * RY(2)

    RNDX.DrawMaterial(0, iCenterX+RY(6), iCenterY-iSize/2-RY(14)+iOffsetY, iIconSize, iIconSize, color_white, mIcon)

end

local function PaintInPVP(RNDX, iCenterX, iCenterY, iSize, bSelected)

    local iIconSize = RY(30)
    if bSelected then
        iIconSize = RY(34)
    end

    local mIcon = Argon:Material("aeris/hud/pokemon_inpvp.png")

    local iAlpha = 0.75 + 0.25 * math.sin(CurTime() * 8)
    
    surface.SetAlphaMultiplier(iAlpha)
    RNDX.DrawMaterial(0, iCenterX+RY(6), iCenterY-iSize/2-RY(6), iIconSize, iIconSize, color_white, mIcon)
    surface.SetAlphaMultiplier(1)

end

local function PaintSlot(RNDX, tCenter, iTeamSlot, bSelected)
    local iCenterX = tCenter.x
    local iCenterY = tCenter.y
    local iSize = tCenter.size

    local sLabel = GetTeamSlotLabel(iTeamSlot)
    local tPokemonConfig = Aeris.Config.Pokemons[sLabel]
    local bHasPokemon = tPokemonConfig ~= nil

    RNDX.DrawCircle(iCenterX, iCenterY, iSize, COLOR_INK_35)

    if bSelected then
        RNDX.DrawCircleOutlined(iCenterX, iCenterY, iSize, COLOR_BRAND, RY(3))
    else
        RNDX.DrawCircleOutlined(iCenterX, iCenterY, iSize, COLOR_WHITE_45, RY(1.5))
    end

    if bHasPokemon then
        local tEntry = GetTeamSlotEntry(iTeamSlot)
        local tLive = tEntry and Aeris.PokemonCatch.GetTeamPokemonLiveStats
            and Aeris.PokemonCatch:GetTeamPokemonLiveStats(tEntry)

        local iIconSize = iSize - RY(12)
        local iIconX = iCenterX - iIconSize / 2
        local iIconY = iCenterY - iIconSize / 2

        Argon:StencilMask(function()
            RNDX.DrawCircle(iCenterX, iCenterY, iSize, color_white)
        end, function()
            Aeris.PokemonIcon:Draw(RNDX, sLabel, iIconX, iIconY, iIconSize, iIconSize)
        end)

        local bAskingToDeploy = tLive and IsValid(tLive.player)
            and tLive.player:GetNWBool("AerisRequestingDeploy", false)

        local bInPVP = tLive and IsValid(tLive.player)
            and tLive.player:InPVP()

        if bInPVP then
            PaintInPVP(RNDX, iCenterX, iCenterY, iSize, bSelected)
        end

        if bAskingToDeploy then
            PaintAskingToDeploy(RNDX, iCenterX, iCenterY, iSize, bSelected)
        end

        if tLive then
            local iMaxHealth = math.max(tLive.maxHealth, 1)
            local flHealthRatio = tLive.health / iMaxHealth
            if IsValid(tLive.player) and tLive.player:GetNWBool("AerisFainted", false) then
                flHealthRatio = 0
            end
            PaintHealthBar(RNDX, iCenterX, iCenterY + iSize / 2 + RY(6), iSize, flHealthRatio)
        end

        if bSelected then
            PaintUsePrompt(RNDX, iCenterX, iCenterY, iSize)
        end
    end
end

local function ShouldDrawTrainerHUD()
    if not Aeris.HUD.ShouldDraw() then return false end
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) or not pLocal:Alive() then return false end
    if not Aeris.PokemonCatch then return false end
    if pLocal:GetCharacterType() ~= "trainer" then return false end
    if Aeris.PokemonCatch:ShouldHideHUD() then return false end
    if IsValid(Aeris.NPC.vDialog) then return false end

    return true
end
Aeris.PokemonCatch.ShouldDrawTrainerHUD = ShouldDrawTrainerHUD

hook.Add("HUDPaint", "PokemonCatch.TrainerHUD", function()
    if not ShouldDrawTrainerHUD() then return end

    local RNDX = Argon.RNDX
    if not RNDX then return end

    local tCenters = GetSlotCenters()
    local iMaxSlots = Aeris.PokemonCatch:GetTeamMaxSlots()

    for iVisual = 1, iMaxSlots do
        if iVisual == iCenterVisualIndex then continue end

        PaintSlot(RNDX, tCenters[iVisual], GetTeamSlotForVisualIndex(iVisual), false)
    end

    PaintSlot(RNDX, tCenters[iCenterVisualIndex], GetTeamSlotForVisualIndex(iCenterVisualIndex), true)

    local iRowW = (iMaxSlots - 1) * (iBaseSize + iSlotGap) + iSelectedSize + iSlotGap
    PaintArrowKey(RNDX, iHudX, -1)
    PaintArrowKey(RNDX, iHudX + iKeyW + iSlotGap + iRowW, 1)
end)

local function GetTrainerBindCode(sConVar, iDefault)
    if not Aeris.Bind or not Aeris.Bind.GetBindCode then return iDefault end

    local iCode = Aeris.Bind:GetBindCode(sConVar, iDefault)
    if not iCode or iCode == KEY_NONE or iCode == 0 then
        return iDefault
    end

    return iCode
end

local function ChangeSelectedSlot(iDelta)
    if not ShouldDrawTrainerHUD() then return end

    local iMaxSlots = Aeris.PokemonCatch:GetTeamMaxSlots()
    iSelectedSlot = WrapTeamSlot(iSelectedSlot + iDelta, iMaxSlots)
    Aeris:PlaySound("hud_ball_select", 0.4)
end

function Aeris.PokemonCatch:GetSelectedTrainerTeamSlot()
    return iSelectedSlot
end

function Aeris.PokemonCatch:UseSelectedTrainerTeamSlot()
    if not ShouldDrawTrainerHUD() then return end

    net.Start("Aeris.PokemonCatch:ToggleTeamSlot")
        net.WriteUInt(iSelectedSlot, 3)
    net.SendToServer()
end

local function RegisterTrainerHudBinds()
    if not Aeris.Bind or not Aeris.Bind.RegisterAction then return end

    Aeris.Bind:RegisterAction("aeris_trainer_team_use", function()
        if Aeris.Seats.IsUsePress() or Aeris.Bushes.IsUsePress() or Aeris.Casino.IsUsePress() then return end

        local eUsed = LocalPlayer():GetUseEntity()
        if IsValid(eUsed) and eUsed:GetClass() == "aeris_dropped_item" then return end

        Aeris.PokemonCatch:UseSelectedTrainerTeamSlot()
    end)
end

RegisterTrainerHudBinds()
hook.Add("Aeris:Loaded", "Aeris.PokemonCatch:TrainerHudBinds", RegisterTrainerHudBinds)

hook.Add("PlayerButtonDown", "PokemonCatch.TrainerHUD:CycleSlots", function(pPlayer, iButton)
    if not IsFirstTimePredicted() then return end
    if pPlayer ~= LocalPlayer() then return end
    if not ShouldDrawTrainerHUD() then return end

    local iPrev = GetTrainerBindCode("aeris_trainer_team_prev", KEY_LEFT)
    local iNext = GetTrainerBindCode("aeris_trainer_team_next", KEY_RIGHT)

    if iButton == iPrev then
        ChangeSelectedSlot(-1)
        return true
    end

    if iButton == iNext then
        ChangeSelectedSlot(1)
        return true
    end
end)

net.Receive("Aeris.PokemonCatch:NotifyDeployRequest", function()
    local pPokemon = net.ReadEntity()

    local sSound = "buttons/button14.wav"
    surface.PlaySound(sSound)
end)

