-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/scoreboard/client/staff_panel.lua
local SCOREBOARD = Aeris.Scoreboard
local CFG = SCOREBOARD.Config

local TITLE_HEIGHT = 40
local CLOSE_SIZE = 34
local CLOSE_ICON_SIZE = 14
local SHADOW_COLOR = Color(11, 34, 82, 60)

local function PaintPanel(_, w, h)
	local RNDX = Argon.RNDX
	local radius = RY(20)

	RNDX.DrawShadows(radius, 0, 0, w, h, SHADOW_COLOR, RY(10), RY(20))
	RNDX.Draw(radius, 0, 0, w, h, Aeris.Settings.UI.Colors.Background)
	RNDX.DrawOutlined(radius, 0, 0, w, h, color_white, RY(3))
	draw.SimpleText("ACTIONS STAFF", Aeris:Font(22, "Bold"), RY(CFG.StaffPanel.padding), RY(20), CFG.Colors.headerText)
end

function SCOREBOARD:GetStaffTarget()
	return IsValid(self.vStaffPanel) and self.vStaffPanel.Target or nil
end

function SCOREBOARD:CloseStaffPanel()
	if IsValid(self.vStaffPanel) then self.vStaffPanel:Remove() end
end

function SCOREBOARD:OpenStaffPanel(target)
	local frame = self.vMainFrame
	if not IsValid(frame) or frame.bClosing or not IsValid(target) then return end
	if not Aeris.StaffMenu:CanOpen(LocalPlayer()) then return end

	self:CloseStaffPanel()
	frame:MakePopup()

	local layout = CFG.StaffPanel
	local padding = RY(layout.padding)
	local panel = frame:Add("DPanel")
	panel:SetSize(RY(layout.width), RY(layout.height))
	panel:SetPos(RY(layout.right) - panel:GetWide(), RY(layout.top))
	panel:DockPadding(padding, padding + RY(TITLE_HEIGHT), padding - Aeris.Settings.UI.ScrollSpace() / 2, padding)
	panel.Target = target
	panel.Paint = PaintPanel
	panel:SetAlpha(0)
	panel:AlphaTo(255, CFG.Anim.open)
	self.vStaffPanel = panel

	local closeSize = RY(CLOSE_SIZE)
	local close = Aeris.Settings.UI.AddIconButton(panel, CFG.Icons.close, closeSize, RY(CLOSE_ICON_SIZE))
	close:SetPos(panel:GetWide() - closeSize - padding, RY(14))
	close.ClickSound = "common_cancel"
	close.DoClick = function()
		self:CloseStaffPanel()
	end

	local content = panel:Add("DPanel")
	content:Dock(FILL)
	content:SetPaintBackground(false)
	Aeris.StaffMenu:FillProfile(content, target)
end

hook.Add("SAM.ChangedPlayerRank", "aeris/scoreboard/close-on-rank-change", function(ply)
	if ply == LocalPlayer() and IsValid(SCOREBOARD.vMainFrame) then SCOREBOARD:CloseScoreboard(true) end
end)

