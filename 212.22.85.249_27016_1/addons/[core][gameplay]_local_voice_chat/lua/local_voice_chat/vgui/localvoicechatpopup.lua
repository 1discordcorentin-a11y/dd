-- oink.industries
-- lua source: addons/[core][gameplay]_local_voice_chat/lua/local_voice_chat/vgui/localvoicechatpopup.lua
---@class LocalVoiceChatPopup : DPanel, PANEL
---@field players Player[]
---@field labels table<Player, DLabel>
---@field headerLabel DLabel
---@field alpha number
---@field alphaFrom number
---@field alphaTarget number
---@field alphaStart number
local PANEL = {}

PANEL.lineHeight = 20
PANEL.margin = ScreenScaleH(10)
PANEL.noListenersText = "Никто тебя не слышит в локальном чате"
PANEL.listenersText = "Тебя слышат:"
PANEL.textColor = Color(255, 255, 255)
PANEL.emptyTextColor = Color(255, 90, 90)
PANEL.listenersTextColor = Color(90, 220, 90)
PANEL.fadeTime = 0.5

function PANEL:Init()
	self.players = {}
	self.labels = {}
	self.alpha = 0
	self.alphaFrom = 0
	self.alphaTarget = 0
	self.alphaStart = SysTime()

	self.headerLabel = vgui.Create("DLabel", self)

	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)
	self:SetVisible(false)

	self:SetAlphaTarget(1)
end

---@return string
function PANEL:GetFont()
	return surface.QuickFont("Roboto", math.max(16, ScreenScale(6)))
end

---@param target number
function PANEL:SetAlphaTarget(target)
	if self.alphaTarget == target then
		return
	end

	self.alphaFrom = self.alpha
	self.alphaTarget = target
	self.alphaStart = SysTime()
end

---@param players Player[]
function PANEL:SetPlayers(players)
	self.players = players

	local present = {}

	for _, ply in ipairs(players) do
		present[ply] = true

		local label = self.labels[ply]

		if not label then
			label = vgui.Create("DLabel", self)

			self.labels[ply] = label
		end

		label:SetText(ply:Nick())
	end

	for ply, label in pairs(self.labels) do
		if not present[ply] then
			label:Remove()
			self.labels[ply] = nil
		end
	end

	self:SetVisible(true)
	self:UpdateSize()
end

function PANEL:Close()
	self:SetAlphaTarget(0)
end

function PANEL:UpdateSize()
	local font = self:GetFont()

	if #self.players == 0 then
		self.headerLabel:SetText(self.noListenersText)
		self.headerLabel:SetTextColor(self.emptyTextColor)
	else
		self.headerLabel:SetText(self.listenersText)
		self.headerLabel:SetTextColor(self.listenersTextColor)
	end

	self.headerLabel:SetFont(font)
	self.headerLabel:SizeToContents()

	local width = self.headerLabel:GetWide()
	local y = self.headerLabel:GetTall()

	for _, ply in ipairs(self.players) do
		local label = self.labels[ply]

		label:SetFont(font)
		label:SetTextColor(self.textColor)
		label:SizeToContents()
		label:SetPos(0, y)

		width = math.max(width, label:GetWide())
		y = y + self.lineHeight
	end

	self.headerLabel:SetPos(0, 0)

	self:SetSize(width, y)
	self:SetPos(ScrW() - self.margin - width, ScrH() - self.margin - y)
end

function PANEL:Think()
	local fraction = math.Clamp((SysTime() - self.alphaStart) / self.fadeTime, 0, 1)

	self.alpha = Lerp(fraction, self.alphaFrom, self.alphaTarget)

	self:SetAlpha(self.alpha * 255)

	if self.alphaTarget == 0 and fraction >= 1 then
		self:Remove()
	end
end

vgui.Register("LocalVoiceChatPopup", PANEL, "Panel")

