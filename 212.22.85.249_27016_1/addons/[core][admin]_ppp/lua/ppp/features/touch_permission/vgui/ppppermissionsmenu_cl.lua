-- oink.industries
-- lua source: addons/[core][admin]_ppp/lua/ppp/features/touch_permission/vgui/ppppermissionsmenu_cl.lua
---@class PppPermissionsMenu : PANEL, CLibLego
---@field globalTouchType PppPermissionsComboBox
---@field globalTouchTypeLabel DLabel
---@field search DTextEntry
---@field scroll DScrollPanel
---@field players CLibLego
---
---@field plyToRow { [Player]?: CLibLego }
---
---@field protected font string
---@field protected dark boolean
local PANEL = {}

PANEL.font = "DermaDefault"
PANEL.dark = false

PANEL.Spacing = 16

---@param dark boolean
function PANEL:SetDark(dark)
	self.dark = true

	self.globalTouchTypeLabel:SetDark(dark)

	self:UpdatePlayers()
end

---@param font string
function PANEL:SetFont(font)
	self.font = font

	self.globalTouchTypeLabel:SetFont(font)

	self:UpdatePlayers()
	self:InvalidateLayout()
end

---@param needle string
function PANEL:DoSearch(needle)
	needle = needle:Trim()

	for ply, row in pairs(self.plyToRow) do
		---@cast ply Player
		---@cast row CLibLego

		if not IsValid(ply) then
			self.players:RemoveElement(ply)
		else
			local match = needle == ""
				or ply:Nick():lower():find(needle) ~= nil
				or ply:SteamID():find(needle) ~= nil
				or ply:SteamID64():lower():find(needle) ~= nil

			row:SetVisible(match)
		end
	end

	self.players:RequestResize()
end

function PANEL:UpdatePlayers()
	self.plyToRow = {}

	local oScroll = self.scroll:GetVBar():GetScroll()

	self.players:Clear()

	for _, ply in player.Iterator() do
		---@cast ply Player

		if ply ~= LocalPlayer() then
			self.players:AddElements({
				{
					"column",
					32,
					Key = ply,
					Spacing = 4,
					Rules = { InheritLength = { SizeToContents = { Y = true } } },
					Elements = {
						{
							"AvatarImage",
							Rules = { InheritLength = { CrossAxisProportion = 1 } },
							---@param avatar AvatarImage
							OnSetup = function(avatar)
								avatar:SetPlayer(ply, 64)
							end,
						},
						{
							"DLabel",
							---@param label DLabel
							OnSetup = function(label)
								label:SetText(ply:Nick())
								label:SetDark(self.dark)
								label:SetFont(self.font)
							end,
						},
						{
							"PppPermissionsComboBox",
							Rules = { InheritLength = { CrossAxis = true } },
							---@param combo PppPermissionsComboBox
							OnSetup = function(combo)
								combo:Update(PPP:GetTouchPermission(ply))

								---@diagnostic disable-next-line: unused
								function combo:OnChoose(touchPerm)
									PPP:RequestSetTouchPermission(ply, touchPerm)
								end

								---@param targetSid64 string
								---@param touchPerm PPP.TouchPermission
								hook.Add("PPP_TouchPermissionSynced", combo, function(_, targetSid64, touchPerm)
									if IsValid(ply) and targetSid64 == ply:SteamID64() then
										combo:Update(touchPerm)
									end
								end)
							end,
						},
					},
					OnSetup = function(row)
						self.plyToRow[ply] = row

						local uid = ply:UserID()

						gameevent.Listen("player_disconnect")
						---@param data player_disconnect
						hook.Add("player_disconnect", row, function(_, data)
							if data.userid == uid then
								self.players:RemoveElement(ply)

								self.plyToRow[ply] = nil
							end
						end)
					end,
				},
			})
		end
	end

	self.scroll:GetVBar():SetScroll(oScroll)
end

function PANEL:Init()
	local menu = self

	self:AddElements({
		{
			"column",
			Rules = { InheritLength = { SizeToContents = { Y = true } } },
			Elements = {
				{
					"DLabel",
					Key = "globalTouchTypeLabel",
					Rules = { InheritLength = { SizeToContents = { Y = true } } },
				},
				{ "PppPermissionsComboBox", Key = "globalTouchType", Rules = { InheritLength = { CrossAxis = true } } },
			},
		},
		{ "DTextEntry", Key = "search", Rules = { InheritLength = true } },
		{ "DScrollPanel", Key = "scroll" },
	})

	do
		self.search:SetPlaceholderText("поиск...")

		---@diagnostic disable-next-line: unused, undefined-field
		function self.search:OnChange()
			menu:DoSearch(self:GetValue())
		end
	end

	self.globalTouchTypeLabel:SetText("Разрешение к твоим энтити по-умолчанию")

	do
		self.globalTouchType:Update(PPP.intToTouchPermission[PPP.ppp_default_touch_permission:GetInt()])

		---@diagnostic disable-next-line: unused
		function self.globalTouchType:OnChoose(_, touchPermInt)
			PPP.ppp_default_touch_permission:SetInt(touchPermInt)
		end
	end

	self.players = self.scroll:Add("CLibLego") --[[@as CLibLego]]
	self.players.AutoStretch = true
	self.players.Spacing = 4
	self.players:Dock(TOP --[[@as DOCK]])

	self:UpdatePlayers()

	gameevent.Listen("player_activate")
	---@param data player_activate
	hook.Add("player_activate", self, function(_, data)
		local lastUnconnectedNick

		-- HACK: player is not valid right now
		local function waitForValid()
			if not IsValid(self) then
				return
			end

			local ply = Player(data.userid)

			if IsValid(ply) then
				-- HACK: player's data still not fetched at this frame
				if ply:Nick() == "unconnected" then
					if not lastUnconnectedNick then
						lastUnconnectedNick = CurTime()
					elseif (lastUnconnectedNick + 1) < CurTime() then
						-- HACK: fuck it
						return self:UpdatePlayers()
					end
				else
					return self:UpdatePlayers()
				end
			end

			timer.Simple(engine.TickInterval(), waitForValid)
		end

		waitForValid()
	end)
end

vgui.Register("PppPermissionsMenu", PANEL, "CLibLego")

