-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tips/client/main.lua
local Config = Aeris.Tips.Config

local CHECK_INTERVAL = 1
local SLIDE_DURATION = 0.4
local DEFAULT_Y = 40
local COMBAT_Y = 150
local COLOR_SEPARATOR = Color(0, 0, 0, 255 * 0.1)

local cvTips = CreateClientConVar("aeris_tips", "1", true, false, "Affiche les astuces à l'écran")

local tCurrent
local bUrgent = false
local flShownAt = 0
local flNextTip = 0
local iLastTip = 0

local function CanDisplay(pPlayer)
	if not Aeris.HUD.ShouldDraw() or not pPlayer:Alive() then return false end
	if vgui.CursorVisible() or IsValid(Aeris.NPC.vDialog) then return false end

	return not pPlayer:InPVP()
end

local function ShowTip(tTip, bStaff)
	tCurrent, bUrgent, flShownAt = tTip, bStaff, RealTime()
	Aeris:PlaySound("common_message_on", 0.3)
end

function Aeris.Tips:Build(tTip)
	local tAction = Config.Actions[tTip.actionID]
	tTip.icon = Config.CustomIcon
	tTip.tinted = true
	tTip.action = tAction and tAction.command

	return tTip
end

local function GetNextTip(pPlayer)
	local tList = table.Add(table.Copy(Config.List), Aeris.Tips.Custom)

	for iOffset = 1, #tList do
		local iTip = (iLastTip + iOffset - 1) % #tList + 1
		local tTip = tList[iTip]

		if not tTip.canShow or tTip.canShow(pPlayer) then
			return tTip, iTip
		end
	end
end

local function CheckTips()
	if tCurrent or not cvTips:GetBool() then return end

	local pPlayer = LocalPlayer()
	if not IsValid(pPlayer) or not pPlayer:GetCharacterType() then return end

	local flNow = RealTime()
	if flNextTip == 0 then
		flNextTip = flNow + Config.FirstDelay
	end

	if flNow < flNextTip or not CanDisplay(pPlayer) then return end

	flNextTip = flNow + Config.Interval

	local tTip, iTip = GetNextTip(pPlayer)
	if not tTip then return end

	iLastTip = iTip
	ShowTip(tTip, false)
end

local function GetBind()
	return Aeris.Bind:GetBindValue("aeris_tip_open", KEY_F7):upper()
end

local function GetVisibility()
	local flElapsed = RealTime() - flShownAt
	local flFraction = math.min(flElapsed, Config.Duration - flElapsed) / SLIDE_DURATION

	return 1 - (1 - math.Clamp(flFraction, 0, 1)) ^ 3
end

local function DrawAction(RNDX, iX, iCY, sBind, iKeyW, sKeyFont, sLabelFont)
	local tColors = Aeris.HUD.Colors
	local iSepH, iKeyH = RY(36), RY(32)

	RNDX.Draw(0, iX, iCY - iSepH / 2, RY(2), iSepH, COLOR_SEPARATOR)

	local iKeyX = iX + RY(16)
	RNDX.Draw(RY(10), iKeyX, iCY - iKeyH / 2, iKeyW, iKeyH, tColors.Brand)
	draw.SimpleText(sBind, sKeyFont, iKeyX + iKeyW / 2, iCY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Ouvrir", sLabelFont, iKeyX + iKeyW + RY(10), iCY, tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function DrawTip(RNDX, tTip, flVisibility)
	local tColors = Aeris.HUD.Colors
	local sTitleFont, sTextFont = Aeris.HUD.Font(15, "Bold"), Aeris.HUD.Font(11, "Medium")
	local sKeyFont, sLabelFont = Aeris.HUD.Font(12, "Bold"), Aeris.HUD.Font(11, "Bold")
	local iPad, iGap, iIconBg, iIcon = RY(12), RY(14), RY(48), RY(26)
	local iTextW = math.max(Argon:GetTextWidth(tTip.title, sTitleFont), Argon:GetTextWidth(tTip.text, sTextFont))

	local bAction = tTip.action ~= nil and GetBind() ~= ""
	local sBind = bAction and GetBind() or ""
	local iKeyW = math.max(RY(32), Argon:GetTextWidth(sBind, sKeyFont) + RY(16))
	local iActionW = bAction and RY(16 + 16 + 10) + iKeyW + Argon:GetTextWidth("Ouvrir", sLabelFont) or 0

	local iH = RY(72)
	local iW = iPad + iIconBg + iGap + iTextW + iActionW + RY(24)
	local iX = (ScrW() - iW) / 2
	local iShownY = RY((LocalPlayer():InPVP() and COMBAT_Y or DEFAULT_Y) + (Aeris.HUD.iTopInset or 0))
	local iY = Lerp(flVisibility, -iH - RY(30), iShownY)
	local iCY = iY + iH / 2

	RNDX.DrawShadows(RY(22), iX, iY, iW, iH, tColors.Shadow, RY(10), RY(24))
	RNDX.Draw(RY(22), iX, iY, iW, iH, tColors.Panel)

	local iIconCX = iX + iPad + iIconBg / 2
	RNDX.DrawCircle(iIconCX, iCY, iIconBg, tColors.Surface)
	RNDX.DrawMaterial(0, iIconCX - iIcon / 2, iCY - iIcon / 2, iIcon, iIcon,
		tTip.tinted and tColors.Brand or color_white, Argon:Material(tTip.icon))

	local iTextX = iX + iPad + iIconBg + iGap
	draw.SimpleText(tTip.title, sTitleFont, iTextX, iCY - RY(12), tColors.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(tTip.text, sTextFont, iTextX, iCY + RY(13), tColors.Muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if not bAction then return end

	DrawAction(RNDX, iTextX + iTextW + RY(16), iCY, sBind, iKeyW, sKeyFont, sLabelFont)
end

timer.Create("aeris/tips/check", CHECK_INTERVAL, 0, CheckTips)

hook.Add("HUDPaint", "aeris/tips/draw", function()
	if not tCurrent then return end

	local bHidden = LocalPlayer():InPVP() and not bUrgent
	if RealTime() - flShownAt >= Config.Duration or bHidden then
		tCurrent = nil
		return
	end

	if not Aeris.HUD.ShouldDraw() or IsValid(Aeris.NPC.vDialog) then return end

	local RNDX = Argon.RNDX
	if not RNDX then return end

	DrawTip(RNDX, tCurrent, GetVisibility())
end)

hook.Add("PlayerButtonDown", "aeris/tips/open", function(pPlayer, iButton)
	if not tCurrent or not tCurrent.action then return end
	if pPlayer ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	if iButton ~= Aeris.Bind:GetBindCode("aeris_tip_open") then return end

	local tAction = tCurrent.action
	tCurrent = nil
	RunConsoleCommand(unpack(tAction))
end)

concommand.Add("aeris_tip_test", function()
	local tTip, iTip = GetNextTip(LocalPlayer())
	if not tTip then return end

	iLastTip = iTip
	ShowTip(tTip, false)
end)

net.Receive("Aeris.Tips:Announce", function()
	ShowTip(Aeris.Tips:Build({
		title = net.ReadString(),
		text = net.ReadString(),
		actionID = net.ReadString(),
	}), true)
end)

