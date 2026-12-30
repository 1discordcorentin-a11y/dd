-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardplayertags.lua
---@class ReScoreboardPlayerTags : PANEL, CLibLego
---@field player Player
---@field protected _cachedTags integer
local PANEL = {}

PANEL.IsRow = false
PANEL._cachedTags = 0

---@param ply Player
function PANEL:SetPlayer(ply)
	self.player = ply

	self:Rebuild()
end

function PANEL:Rebuild()
	self._cachedTags = self.player:GetPlayerTags()

	if self._cachedTags == 0 then
		self:Hide()

		return
	end

	self:Show()
	self:Clear()

	for _, tagId in ipairs(PlayerTags.ALL) do
		if self.player:HasPlayerTag(tagId) then
			local tag = PlayerTags.info[tagId]

			self:AddElements({
				{
					"DImage",
					16,
					Rules = { Pos = { X = 0.5, Y = 0.5, W = 16, H = 16 } },
					---@param img DImage
					OnSetup = function(img)
						-- TODO: set tooltip
						--img:SetTooltipDelay(0)
						--img:SetTooltipPanelOverride("ScoreboardExtTooltip")
						--img:SetTooltip(tag.name)
						img:SetMouseInputEnabled(true)
						img:SetImage(tag.icon)

						img:SetTooltipDelay(0)
						img:SetTooltipPanel(self:Add("ReScoreboardTooltip"):SetText(tag.name):SetIcon(tag.icon))
						img:SetTooltipPanelOverride("ReScoreboardTooltipCanvas")
					end,
				},
			})
		end
	end

	self:RequestResize()
end

---@private
function PANEL:Init()
	hook.Add("Tick", self, function()
		if IsValid(self.player) and self.player:GetPlayerTags() ~= self._cachedTags then
			self:Rebuild()
		end
	end)
end

vgui.Register("ReScoreboardPlayerTags", PANEL, "CLibLego")

