-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardvoicevolume.lua
---@class ReScoreboardVoiceVolume : PANEL
---@field image DImage
---@field voiceChannelIcon DImage
---@field volume DLabel
---
---@field tooltipCanvas CLibLego
---@field voiceChannelTooltip ReScoreboardTooltip
---@field muteTooltip ReScoreboardTooltip
---@field volumeTooltip ReScoreboardTooltip
---
---@field player Player
---@field muted? boolean
---@field voiceChannel? boolean
---@field baseSize number
local PANEL = {}

PANEL.baseSize = 24

function PANEL:PerformLayout(w, h)
	self.baseSize = math.ceil(math.min(w, h) * 0.7)

	self.tooltipCanvas.Spacing = ScreenScaleH(1)

	self.volume:SetFont(surface.QuickFont("Roboto Bold", self.baseSize / 1.5))
	self.volume:SizeToContents()
	self.volume:Center()
end

function PANEL:OnMousePressed(mouse)
	if mouse == MOUSE_LEFT then
		self.player:SetMuted(not self.muted)

		if math.random() > 0.5 then
			ReScoreboard:sayRandomFormatted(
				self.player:IsMuted() and ReScoreboard.muteMsgs or ReScoreboard.unmuteMsgs,
				self.player
			)
		end

		self:InvalidateLayout()
	end
end

function PANEL:OnMouseWheeled(delta)
	self.player:SetVoiceVolumeScale(self.player:GetVoiceVolumeScale() + delta * 0.05)

	if math.random() > 0.5 then
		ReScoreboard:sayRandomFormatted(ReScoreboard.voiceVolumeMsgs, self.player)
	end

	self:InvalidateLayout()
end

---@protected
function PANEL:Think()
	if not IsValid(self.player) then
		return
	end

	if self:IsHovered() then
		self.volume:Show()
		self.volume:SetText(
			self.player:IsMuted() and "мут" or ("%d%%"):format(math.Round(self.player:GetVoiceVolumeScale() * 100))
		)

		self.image:SetAlpha(180)
		self.voiceChannelIcon:SetAlpha(180)
	else
		self.volume:Hide()
		self.image:SetAlpha(255)
		self.voiceChannelIcon:SetAlpha(255)
	end

	if self.muted ~= self.player:IsMuted() then
		self.muted = self.player:IsMuted()

		self.image:SetMaterial(
			Material(self.muted and "icon32/muted.png" or "icon32/unmuted.png", "smooth mips") --[[@as IMaterial]]
		)

		self.muteTooltip:SetText(
			self.player:IsMuted() and "Размутить голосовой чат"
				or "Замутить голосовой чат"
		)

		self.tooltipCanvas:InvalidateParent()
	end

	if self.voiceChannel ~= self.player:GetLocalVoiceState() then
		self.voiceChannel = self.player:GetLocalVoiceState()

		self.voiceChannelIcon:SetMaterial(
			Material(self.voiceChannel and "icon16/transmit.png" or "icon16/world.png", "smooth mips") --[[@as IMaterial]]
		)

		self.voiceChannelTooltip:SetIcon(self.voiceChannel and "icon16/transmit.png" or "icon16/world.png"):SetText(
			self.voiceChannel and "В локальном войс чате"
				or "В глобальном войс чате"
		)

		self.tooltipCanvas:InvalidateParent()
	end

	if not self.player:IsSpeaking() then
		self.image:SetSize(self.baseSize, self.baseSize)
		self.image:Center()

		self.voiceChannelIcon:SetPos(
			self:GetWide() - self.voiceChannelIcon:GetWide(),
			self:GetTall() - self.voiceChannelIcon:GetTall()
		)
	else
		local w, h = self:GetSize()
		local size = math.min(w, h)

		local vol = self.player:VoiceVolume() / self.player:GetVoiceVolumeScale()

		local wantedSize = self.baseSize + (size - self.baseSize) * vol

		local pxToEdge = math.ceil((wantedSize - self.baseSize) / 2)

		local x, y = w / 2 - wantedSize / 2, h / 2 - wantedSize / 2

		self.image:SetSize(wantedSize, wantedSize)
		self.image:SetPos(x + math.random(-pxToEdge, pxToEdge), y + math.random(-pxToEdge, pxToEdge))
	end

	self.voiceChannelIcon:SetPos(
		self.image:GetX() + self.image:GetWide() - self.voiceChannelIcon:GetWide(),
		self.image:GetY() + self.image:GetTall() - self.voiceChannelIcon:GetTall()
	)
end

---@private
function PANEL:Init()
	self:SetMouseInputEnabled(true)
	self:SetCursor("hand")

	-- tooltip
	do
		self.tooltipCanvas = self:Add("CLibLego") --[[@as CLibLego]]
		self.tooltipCanvas.AutoStretch = "both"
		self.tooltipCanvas.IsRow = true
		---@diagnostic disable-next-line: inject-field
		self.tooltipCanvas.placeOn = { panel = self, side = "right" }
		self.tooltipCanvas:AddElements({
			{
				"ReScoreboardTooltip",
				Key = "voiceChannelTooltip",
				Rules = { InheritLength = { SizeToContents = true } },
			},
			{ "*space*", 2 },
			{
				"ReScoreboardTooltip",
				Key = "muteTooltip",
				Rules = { InheritLength = { SizeToContents = true } },
			},
			{
				"ReScoreboardTooltip",
				Key = "volumeTooltip",
				Rules = { InheritLength = { SizeToContents = true } },
			},
		})

		-- HACK: size it before auto stretch
		self.tooltipCanvas:InvalidateChildren(true)
		self.tooltipCanvas:InvalidateLayout(true)

		self.tooltipCanvas:Hide()

		---@diagnostic disable: undefined-field
		self.voiceChannelTooltip = self.tooltipCanvas.voiceChannelTooltip
		self.muteTooltip = self.tooltipCanvas.muteTooltip
		self.volumeTooltip = self.tooltipCanvas.volumeTooltip
		---@diagnostic enable: undefined-field

		self.muteTooltip:SetIcon("gui/lmb.png"):SetDrawIconOutline(true)
		self.volumeTooltip
			:SetIcon("gui/mwheel.png")
			:SetDrawIconOutline(true)
			:SetText("Изменить громкость")

		self:SetTooltipDelay(0)
		self:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
		self:SetTooltipPanel(self.tooltipCanvas)
	end

	self.volume = self:Add("DLabel") --[[@as DLabel]]
	self.volume:SetTextColor(color_black)
	self.volume:SetZPos(10)
	self.volume:SetMouseInputEnabled(false)

	self.image = self:Add("DImage") --[[@as DImage]]
	self.image:SetImage("icon16/user.png")
	self.image:SetZPos(-10)
	self.image:SetMouseInputEnabled(false)

	self.voiceChannelIcon = self:Add("DImage") --[[@as DImage]]
	self.voiceChannelIcon:SetZPos(-20)
	self.voiceChannelIcon:SetMouseInputEnabled(false)
	self.voiceChannelIcon:SetSize(12, 12)
end

vgui.Register("ReScoreboardVoiceVolume", PANEL, "Panel")

