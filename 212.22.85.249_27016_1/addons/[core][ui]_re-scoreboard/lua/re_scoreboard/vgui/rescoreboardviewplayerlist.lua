-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardviewplayerlist.lua
---@class ReScoreboardViewPlayerList : PANEL, DScrollPanel
---@field players CLibLego
---
---@field pvpersCanvas CLibLego
---@field pvpersHeaderIcon DImage
---@field pvpersHeaderLabel DLabel
---@field pvpersHeaderColumns CLibLego
---@field pvpers CLibLego
---
---@field buildersCanvas CLibLego
---@field buildersHeaderIcon DImage
---@field buildersHeaderLabel DLabel
---@field buildersHeaderColumns CLibLego
---@field builders CLibLego
---
---@field main ReScoreboardMain
---
---@field plyToRow { [Player]?: ReScoreboardPlayer }
---
---@field protected _sortPlayerRowsNextThink boolean
local PANEL = {}

PANEL._sortPlayerRowsNextThink = false

local DScrollPanel = baseclass.Get("DScrollPanel") --[[@as PANEL]]

function PANEL:ThinkPlayerRows()
	-- 1. remove players that are switched build mode state
	if BuildMode then
		for _, ply in player.Iterator() do
			---@cast ply Player

			local row = self.plyToRow[ply]

			if IsValid(row) then
				local remove = false

				if ply:IsInBuild() and not self.builders.ElementStateByKey[ply] then
					remove = true
				elseif ply:IsInPvP() and not self.pvpers.ElementStateByKey[ply] then
					remove = true
				end

				if remove then
					self.pvpers:RemoveElement(ply, true)
					self.builders:RemoveElement(ply, true)

					self.plyToRow[ply] = nil
					self._sortPlayerRowsNextThink = true

					self:InvalidateLayout()
				end
			end
		end
	end

	-- 2. create rows
	for _, ply in player.Iterator() do
		local row = self.plyToRow[ply]

		if not IsValid(row) then
			row = self:Add("ReScoreboardPlayer") --[[@as ReScoreboardPlayer]]
			row:Setup(self.main, ply)

			self.plyToRow[ply] = row

			---@type CLibLego.Element.Panel<ReScoreboardPlayer>
			local element = { row, Key = ply, Rules = { InheritLength = true } }

			if not BuildMode then
				self.players:AddElements({ element })
			else
				if ply:IsInBuild() then
					self.builders:AddElements({ element })
				else
					self.pvpers:AddElements({ element })
				end
			end

			self._sortPlayerRowsNextThink = true

			self:InvalidateLayout()
		end
	end

	-- 3. remove invalid panels
	do
		local doResize = false

		for ply in pairs(self.plyToRow) do
			if not IsValid(ply) then
				if not BuildMode then
					self.players:RemoveElement(ply)
				else
					self.builders:RemoveElement(ply, true)
					self.pvpers:RemoveElement(ply, true)
				end

				self.plyToRow[ply] = nil

				doResize = true
			end
		end

		if doResize then
			self._sortPlayerRowsNextThink = true

			if not BuildMode then
				self.players:RequestResize()
			else
				self.pvpers:RequestResize()
				self.builders:RequestResize()
			end
		end
	end
end

function PANEL:SortPlayerRows()
	self._sortPlayerRowsNextThink = false

	if not BuildMode then
		---@param a ReScoreboardPlayer
		---@param b ReScoreboardPlayer
		self.players:Sort(function(a, b)
			return (a.player:Frags() - a.player:Deaths()) > (b.player:Frags() - b.player:Deaths())
		end)
	else
		---@param a ReScoreboardPlayer
		---@param b ReScoreboardPlayer
		self.pvpers:Sort(function(a, b)
			return (a.player:Frags() - a.player:Deaths()) > (b.player:Frags() - b.player:Deaths())
		end)

		---@param a ReScoreboardPlayer
		---@param b ReScoreboardPlayer
		self.builders:Sort(function(a, b)
			return a.player:GetTotalPlayTime() > b.player:GetTotalPlayTime()
		end)
	end
end

---@protected
function PANEL:Think()
	self:ThinkPlayerRows()

	if self._sortPlayerRowsNextThink then
		self:SortPlayerRows()
	end

	if BuildMode then
		local buildersCnt, pvpersCnt = 0, 0

		for _, ply in player.Iterator() do
			if ply:IsInBuild() then
				buildersCnt = buildersCnt + 1
			else
				pvpersCnt = pvpersCnt + 1
			end
		end

		local hasBuilders = buildersCnt ~= 0
		local hasPvpers = pvpersCnt ~= 0

		if self.buildersCanvas:IsVisible() ~= hasBuilders then
			self.buildersCanvas:SetVisible(hasBuilders)
			self.buildersCanvas:RequestResize()

			self:InvalidateLayout()
		end

		if self.pvpersCanvas:IsVisible() ~= hasPvpers then
			self.pvpersCanvas:SetVisible(hasPvpers)
			self.pvpersCanvas:RequestResize()

			self:InvalidateLayout()
		end

		if hasBuilders then
			self.buildersHeaderLabel:SetText(("В строительствовании (%d)"):format(buildersCnt))
		end

		if hasPvpers then
			self.pvpersHeaderLabel:SetText(("В убивании (%d)"):format(pvpersCnt))
		end
	end
end

---@protected
function PANEL:PerformLayout(w, h)
	local playerRowTall

	if self.main.styleKind == "compact" then
		playerRowTall = math.max(24, ScreenScaleH(12))
	else
		playerRowTall = math.max(32, ScreenScaleH(14))
	end

	local canvasSpacing = self.main.spacingSm

	if not BuildMode then
		self.players.Spacing = canvasSpacing
	else
		self.buildersCanvas.Spacing = canvasSpacing
		self.builders.Spacing = canvasSpacing

		self.pvpersCanvas.Spacing = canvasSpacing
		self.pvpers.Spacing = canvasSpacing
	end

	if BuildMode then
		self.pvpersHeaderLabel:SetFont(self.main.fontMd)
		self.buildersHeaderLabel:SetFont(self.main.fontMd)
	end

	for _, row in pairs(self.plyToRow) do
		if IsValid(row) then
			row:SetTall(playerRowTall)
		end
	end

	self:GetCanvas():InvalidateChildren()

	DScrollPanel.PerformLayout(self, w, h)
end

---@param main ReScoreboardMain
function PANEL:Setup(main)
	self.main = main

	self:InvalidateLayout()
	self:GetCanvas():InvalidateChildren()
end

function PANEL:OnVScroll(offset)
	-- don't scroll on volume change
	for _, row in pairs(self.plyToRow) do
		---@cast row ReScoreboardPlayer

		if
			IsValid(row)
			and IsValid(row.voiceVolume)
			and (row.voiceVolume:IsHovered() or row.voiceVolume:IsChildHovered())
		then
			return
		end
	end

	DScrollPanel.OnVScroll(self, offset)
end

---@private
function PANEL:Init()
	self.plyToRow = setmetatable({}, { __mode = "k" })

	if not BuildMode then
		self.players = self:Add("CLibLego") --[[@as CLibLego]]
		self.players:Dock(TOP --[[@as DOCK]])
		self.players.IsRow = true
		self.players.AutoStretch = true
	else
		for _, prefix in ipairs({ "pvpers", "builders" }) do
			local canvas = self:Add("CLibLego") --[[@as CLibLego]]
			canvas:Dock(TOP --[[@as DOCK]])
			canvas.IsRow = true
			canvas.AutoStretch = true
			canvas.PutSpacingAtEnd = true

			canvas:AddElements({
				{
					"column",
					Spacing = 4,
					Rules = { InheritLength = { SizeToContents = { Y = true } } },
					Elements = {
						{
							"DImage",
							Key = prefix .. "HeaderIcon",
							Rules = {
								InheritLength = { CrossAxisProportion = 1 },
								Pos = { X = 0.5, Y = 0.5, W = 16, H = 16 },
							},
						},
						{
							"DLabel",
							Key = prefix .. "HeaderLabel",
							Rules = { InheritLength = { SizeToContents = { Y = true } } },
							---@param pnl DLabel
							OnSetup = function(pnl)
								pnl:SetDark(true)
							end,
						},
					},
					---@param pnl PANEL
					OnSetup = function(pnl)
						---@diagnostic disable-next-line: unused
						function pnl:Paint(w, h)
							RNDX.Rect(0, 0, w, h):Rad(4, 4, 4, 4):Color(255, 255, 255):Draw()
						end
					end,
				},
				{ "row", Key = prefix, Rules = { InheritLength = { SizeToContents = { Y = true } } }, Elements = {} },
			})

			self[prefix .. "Canvas"] = canvas
			self[prefix] = canvas[prefix]
			self[prefix .. "HeaderIcon"] = canvas[prefix .. "HeaderIcon"]
			self[prefix .. "HeaderLabel"] = canvas[prefix .. "HeaderLabel"]
		end

		self.pvpersHeaderIcon:SetImage("icon16/gun.png")
		self.buildersHeaderIcon:SetImage("icon16/bricks.png")
	end
end

vgui.Register("ReScoreboardViewPlayerList", PANEL, "DScrollPanel")

