-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_menu.lua
local UI = Aeris.Police.UI
local COLORS = UI.Colors

local CONTENT_W, CONTENT_H = 1824, 1012
local SIDE_W = 340
local MAIN_X, MAIN_W = 366, 1458
local PAD = 36
local HEADER_H = 112
local NAV_H = 58
local FADE_TIME = 0.15

local ORDER = {"dashboard", "reports", "citizens", "wanted", "complaints", "events", "roster"}
local TAB_KEYS = {report = "reports", record = "citizens"}

local tCurrent = {}
local vFrame

UI.BodyW = MAIN_W - PAD * 2
UI.BodyH = CONTENT_H - HEADER_H - PAD

function UI.RegisterView(sView, tView)
	UI.Views[sView] = tView
end

function UI.SetHeader(sTitle, sSubtitle)
	tCurrent.title = sTitle
	tCurrent.subtitle = sSubtitle
end

function UI.Navigate(sView, tParams)
	if not IsValid(vFrame) then return end

	local tView = UI.Views[sView]
	tCurrent = {id = sView, params = tParams or {}, title = tView.name, subtitle = tView.subtitle}
	UI.Handlers = {}

	vFrame.vBody:Clear()
	vFrame.vBody:SetAlpha(0)
	vFrame.vBody:AlphaTo(255, FADE_TIME)
	tView.build(vFrame.vBody, tCurrent.params)
end

function UI.Refresh()
	if IsValid(vFrame) then UI.Navigate(tCurrent.id, tCurrent.params) end
end

function UI.IsOpen()
	return IsValid(vFrame)
end

function UI.Close()
	UI.Handlers = {}
	if IsValid(vFrame) then vFrame:Remove() end
end

local function createNavItem(vNav, sView)
	local tView = UI.Views[sView]
	local vItem = vNav:Add("Aeris:Button")
	vItem:SetText("")
	vItem:Dock(TOP)
	vItem:DockMargin(0, 0, 0, RY(6))
	vItem:SetTall(RY(NAV_H))
	vItem.ClickSound = "common_tab"
	vItem.Paint = function(self, w, h)
		local bActive = (TAB_KEYS[tCurrent.id] or tCurrent.id) == sView
		self.flHover = UI.Approach(self.flHover, self:IsHovered() or bActive)
		UI.Box(RY(14), 0, 0, w, h, ColorAlpha(COLORS.navyLight, 255 * self.flHover))
		if bActive then UI.Box(RY(3), 0, RY(14), RY(5), h - RY(28), COLORS.gold) end
		UI.Icon(tView.icon, RY(22), h / 2 - RY(13), RY(26), bActive and COLORS.gold or COLORS.navyText)
		draw.SimpleText(tView.name, UI.Font(20, bActive and "Bold" or "SemiBold"), RY(64), h / 2,
			bActive and COLORS.white or COLORS.navyText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	vItem.DoClick = function()
		UI.Navigate(sView)
	end
end

local function createSidebar(vContent, tOfficer)
	local vSide = UI.Panel(vContent, function(_, w, h)
		UI.Card(RY(35), 0, 0, w, h, COLORS.navyDark)
		UI.Icon("emblem", w / 2 - RY(58), RY(26), RY(116), COLORS.white)
		draw.SimpleText("POKÉPOLICE", UI.Font(31, "ExtraBold"), w / 2, RY(146), COLORS.white, TEXT_ALIGN_CENTER)

		UI.Box(RY(18), RY(20), RY(200), w - RY(40), RY(112), COLORS.navy)
		draw.SimpleText(UI.Fit(tOfficer.name, UI.Font(22, "Bold"), w - RY(80)), UI.Font(22, "Bold"), RY(40), RY(216),
			COLORS.white)
		draw.SimpleText(Aeris.Police.GetGradeName(Aeris.Police.GetGrade(LocalPlayer())), UI.Font(18, "SemiBold"),
			RY(40), RY(246), COLORS.gold)
		draw.SimpleText("Matricule " .. tOfficer.badge, UI.Font(16, "Medium"), RY(40), RY(274), COLORS.navyText)
	end)
	vSide:SetSize(RY(SIDE_W), RY(CONTENT_H))

	local vNav = UI.Panel(vSide)
	vNav:SetPos(RY(20), RY(334))
	vNav:SetSize(RY(SIDE_W - 40), RY(#ORDER * (NAV_H + 6)))
	for _, sView in ipairs(ORDER) do
		createNavItem(vNav, sView)
	end

	local vDuty = UI.Button(vSide, "", "gold", function()
		Aeris.Police.Request("duty", {on = not Aeris.Police.IsOnDuty(LocalPlayer())})
	end)
	vDuty:SetPos(RY(20), RY(CONTENT_H - 80))
	vDuty:SetSize(RY(SIDE_W - 40), RY(58))
	vDuty.Think = function(self)
		self.sLabel = Aeris.Police.IsOnDuty(LocalPlayer()) and "Terminer mon service" or "Prendre mon service"
	end

	local vState = UI.Panel(vSide, function(_, w, h)
		local bOnDuty = Aeris.Police.IsOnDuty(LocalPlayer())
		local cState = bOnDuty and COLORS.green or COLORS.red
		Argon.RNDX.DrawCircle(RY(14), h / 2, RY(14), cState)
		draw.SimpleText(bOnDuty and "En service" or "Hors service : lecture seule", UI.Font(17, "SemiBold"), RY(32),
			h / 2, COLORS.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end)
	vState:SetPos(RY(24), RY(CONTENT_H - 122))
	vState:SetSize(RY(SIDE_W - 48), RY(30))
end

local function createMain(vContent)
	local vMain = UI.Panel(vContent, function(_, w, h)
		UI.Card(RY(35), 0, 0, w, h, COLORS.white)
		UI.Box(RY(3), RY(PAD), RY(34), RY(6), RY(54), COLORS.gold)
		draw.SimpleText(UI.Fit(tCurrent.title, UI.Font(38, "ExtraBold"), w - RY(200)), UI.Font(38, "ExtraBold"),
			RY(PAD + 22), RY(26), COLORS.ink)
		draw.SimpleText(UI.Fit(tCurrent.subtitle, UI.Font(19, "Medium"), w - RY(200)), UI.Font(19, "Medium"),
			RY(PAD + 22), RY(68), COLORS.muted)
	end)
	vMain:SetPos(RY(MAIN_X), 0)
	vMain:SetSize(RY(MAIN_W), RY(CONTENT_H))

	local vClose = UI.CloseButton(vMain, UI.Close)
	vClose:SetPos(RY(MAIN_W - PAD - 48), RY(34))

	local vBody = UI.Panel(vMain)
	vBody:SetPos(RY(PAD), RY(HEADER_H))
	vBody:SetSize(RY(UI.BodyW), RY(UI.BodyH))

	return vBody
end

Aeris.Police.On("open", function(tData)
	UI.Close()
	if not tData.officer then return UI.OpenCounter(tData) end

	vFrame = vgui.Create("Aeris:Frame")
	vFrame:SetSize(ScrW(), ScrH())
	vFrame:MakePopup()
	vFrame.Paint = UI.PaintSky
	vFrame.Think = function()
		if not Aeris.Police.IsOfficer(LocalPlayer()) then UI.Close() end
	end

	local vContent = UI.Panel(vFrame)
	vContent:SetSize(RY(CONTENT_W), RY(CONTENT_H))
	vContent:Center()

	createSidebar(vContent, tData)
	vFrame.vBody = createMain(vContent)
	UI.Navigate("dashboard")
end)

local function showToast(sText, bError)
	if IsValid(vFrame) or IsValid(UI.vPopup) then UI.Toast(sText, bError) end
end

Aeris.Police.On("refused", function(tData)
	showToast(tData.text, true)
end)

Aeris.Police.On("done", function(tData)
	showToast(tData.text)
	if IsValid(UI.vCounter) then return Aeris.Police.Request("citizen") end
	if not IsValid(vFrame) then return end

	if tData.report then return UI.Navigate("report", {id = tData.report}) end
	if tData.deleted then return UI.Navigate("reports") end

	UI.Refresh()
end)

