-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tutorial/client/cl_menu.lua
local Tutorial = Aeris.Tutorial
local CFG = Tutorial.Config
local ACTIONS = Tutorial.ACTIONS
local STATES = Tutorial.STATES

local MENU_W = 620
local HEADER_H, FOOTER_H = 112, 92
local PAD = 28
local LIST_TOP = 16
local ROW_H, ROW_GAP = 50, 6
local DISCOVERY_H = 70
local KEY_H, KEY_PAD = 32, 12
local BADGE_SIZE = 30
local MAT_HEADER = "aeris/police/report.png"
local MAT_CHECK = "aeris/rewards/check.png"

local vMenu

local function paintBadge(UI, iStep, iState, bCurrent, iCY)
	local iCX = RY(16 + BADGE_SIZE / 2)
	if iState == STATES.Done then
		local iIcon = RY(BADGE_SIZE * 0.6)
		Argon.RNDX.DrawCircle(iCX, iCY, RY(BADGE_SIZE), UI.Colors.green)
		Argon.RNDX.DrawMaterial(0, iCX - iIcon / 2, iCY - iIcon / 2, iIcon, iIcon, color_white, Argon:Material(MAT_CHECK))

		return
	end

	Argon.RNDX.DrawCircle(iCX, iCY, RY(BADGE_SIZE), bCurrent and UI.Colors.brand or UI.Colors.border)
	draw.SimpleText(iStep, UI.Font(15, "Bold"), iCX, iCY, bCurrent and UI.Colors.white or UI.Colors.muted,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function paintRow(self, w, h)
	local UI = Aeris.Police.UI
	local iState = Tutorial.Kind and Tutorial.States[self.iStep] or STATES.Todo
	local bCurrent = Tutorial:GetCurrent() == self.iStep
	UI.Box(RY(14), 0, 0, w, h, bCurrent and UI.Colors.surface or UI.Colors.soft)
	paintBadge(UI, self.iStep, iState, bCurrent, h / 2)
	draw.SimpleText(self.sTitle, UI.Font(17, "Bold"), RY(BADGE_SIZE + 32), h / 2,
		iState == STATES.Todo and UI.Colors.ink or UI.Colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if iState ~= STATES.Skipped then return end

	draw.SimpleText("Passée", UI.Font(15, "Medium"), w - RY(18), h / 2, UI.Colors.muted, TEXT_ALIGN_RIGHT,
		TEXT_ALIGN_CENTER)
end

local function paintDiscovery(self, w, h)
	local UI = Aeris.Police.UI
	local tDiscovery = self.tDiscovery
	local sFont, sTextFont = UI.Font(14, "Bold"), UI.Font(13, "Medium")
	local sLabel = tDiscovery.bind and Tutorial:GetKeyLabel(tDiscovery.bind) or tDiscovery.place
	local iKeyW = math.max(RY(KEY_H), UI.TextWidth(sLabel, sFont) + RY(KEY_PAD * 2))
	local iPad = RY(18)
	local iKeyX = w - iKeyW - iPad
	UI.Box(RY(14), 0, 0, w, h, UI.Colors.soft)
	draw.SimpleText(tDiscovery.title, UI.Font(17, "Bold"), iPad, h / 2, UI.Colors.ink, TEXT_ALIGN_LEFT,
		TEXT_ALIGN_BOTTOM)
	draw.SimpleText(UI.Fit(tDiscovery.text, sTextFont, iKeyX - iPad * 2), sTextFont, iPad, h / 2 + RY(3),
		UI.Colors.muted)
	UI.Box(RY(9), iKeyX, (h - RY(KEY_H)) / 2, iKeyW, RY(KEY_H), tDiscovery.bind and UI.Colors.brand or UI.Colors.surface)
	draw.SimpleText(sLabel, sFont, iKeyX + iKeyW / 2, h / 2, tDiscovery.bind and UI.Colors.white or UI.Colors.brand,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function paintMenu(self, w, h)
	local UI = Aeris.Police.UI
	local bClipping = DisableClipping(true)
	surface.SetDrawColor(0, 0, 0, 110)
	surface.DrawRect(-self:GetX(), -self:GetY(), ScrW(), ScrH())
	DisableClipping(bClipping)

	UI.Card(RY(28), 0, 0, w, h, UI.Colors.white)
	Argon.RNDX.DrawCircle(RY(PAD + 30), RY(HEADER_H / 2), RY(60), UI.Colors.brand)
	Argon.RNDX.DrawMaterial(0, RY(PAD + 12), RY(HEADER_H / 2 - 18), RY(36), RY(36), color_white,
		Argon:Material(MAT_HEADER))
	draw.SimpleText("Tutoriel", UI.Font(27, "Bold"), RY(PAD + 78), RY(HEADER_H / 2 + 3), UI.Colors.ink,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(self.sSubtitle, UI.Font(17, "Medium"), RY(PAD + 78), RY(HEADER_H / 2 + 5), UI.Colors.muted)
end

local function send(iAction, iStep)
	vMenu:Remove()
	Tutorial:SendAction(iAction, iStep)
end

local function confirmSkipAll()
	vMenu:Remove()
	Aeris.Modals:CreateModal({
		title = "Tout passer ?",
		content = "Tu pourras refaire le tutoriel avec !tutoriel.",
		type = "two-choices",
		confirm = "Tout passer",
		second_choice_text = "Continuer",
		callback = function()
			Tutorial:SendAction(ACTIONS.SkipAll)
		end,
	})
end

local function addButton(iX, iW, sText, sStyle, fnClick)
	local vButton = Aeris.Police.UI.Button(vMenu, sText, sStyle, fnClick)
	vButton:SetPos(iX, vMenu:GetTall() - RY(FOOTER_H - 14))
	vButton:SetWide(iW)
end

local function addButtons()
	local iInner, iGap = RY(MENU_W - PAD * 2), RY(12)
	local iStep = Tutorial:GetCurrent()
	if not iStep then
		return addButton(RY(PAD), iInner, "Faire le tutoriel (5 à 8 min)", "primary", function() send(ACTIONS.Start) end)
	end

	local iHalf = (iInner - iGap) / 2
	addButton(RY(PAD), iHalf, "Tout passer", "danger", confirmSkipAll)
	addButton(RY(PAD) + iHalf + iGap, iHalf, "Passer cette étape", "primary", function()
		send(ACTIONS.SkipStep, iStep)
	end)
end

local function addRow(iRow, iRowH, fnPaint)
	local vRow = Aeris.Police.UI.Panel(vMenu, fnPaint)
	vRow:SetPos(RY(PAD), RY(HEADER_H + (iRow - 1) * (iRowH + ROW_GAP)))
	vRow:SetSize(RY(MENU_W - PAD * 2), RY(iRowH))

	return vRow
end

local function addSteps(tOrder)
	for iStep, sStep in ipairs(tOrder) do
		local vRow = addRow(iStep, ROW_H, paintRow)
		vRow.iStep = iStep
		vRow.sTitle = CFG.List[sStep].title
	end
end

local function addDiscoveries(tDiscoveries)
	for iRow, tDiscovery in ipairs(tDiscoveries) do
		addRow(iRow, DISCOVERY_H, paintDiscovery).tDiscovery = tDiscovery
	end
end

function Tutorial:OpenMenu()
	if IsValid(vMenu) then return vMenu:Remove() end

	local sKind = LocalPlayer():GetCharacterType()
	if not CFG.Order[sKind] or Aeris.Epreuve.AreMenusBlocked() then return end

	local bPlaying = self:GetCurrent() ~= nil
	local tRows = bPlaying and CFG.Order[sKind] or CFG.Discoveries[sKind]
	local iRowH = bPlaying and ROW_H or DISCOVERY_H
	vMenu = vgui.Create("Aeris:Frame")
	vMenu:SetSize(RY(MENU_W), RY(HEADER_H + LIST_TOP + #tRows * (iRowH + ROW_GAP) + FOOTER_H))
	vMenu:Center()
	vMenu:MakePopup()
	vMenu.Paint = paintMenu
	vMenu.sSubtitle = bPlaying and "Les bases du jeu, étape par étape" or "Ce que tu peux découvrir sur Aeris"

	if bPlaying then
		addSteps(tRows)
	else
		addDiscoveries(tRows)
	end
	addButtons()

	local vClose = Aeris.Police.UI.CloseButton(vMenu, function() vMenu:Remove() end)
	vClose:SetPos(RY(MENU_W - PAD - 48), RY(HEADER_H / 2 - 24))
end

