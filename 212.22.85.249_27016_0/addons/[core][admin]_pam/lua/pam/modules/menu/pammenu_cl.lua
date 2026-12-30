-- oink.industries
-- lua source: addons/[core][admin]_pam/lua/pam/modules/menu/pammenu_cl.lua
---@class PamMenu : PANEL, CLibLego
---@field search DTextEntry
---@field commandList DScrollPanel
---@field commandArgs CLibLego
---@field run DButton
---@field runStatus DLabel
---
---@field cmdToBtn { [string]?: DButton }
---@field btnToCmd { [DButton]?: string }
---
---@field selectedCmd? PAM.SyncedCommand
---@field selectedCmdArgsGetter? fun(): any[]
local PANEL = {}

PANEL.IsRow = false
PANEL.Spacing = 16

---@param cmd PAM.SyncedCommand
function PANEL:SelectCommand(cmd)
	self.selectedCmd = cmd

	self.commandArgs:Clear()

	---@type (fun(): any)[]
	local getters = {}

	function self.selectedCmdArgsGetter()
		local args = {}

		for i, getter in ipairs(getters) do
			args[i] = getter()
		end

		return args
	end

	for i, wrap in ipairs(cmd.args) do
		---@cast wrap PAM.AnyWrappedArgument

		local factory = PAM.menu.argUiFactory[
			assert(wrap.arg.id, "did you forget to call PAM:identifyArgs()?") --[[@as string]]
		]

		if not factory then
			print("no argument factory for", tostring(wrap.arg.id), wrap.arg.name, "!")
		else
			local element, getter = factory(wrap)

			if wrap.opts and wrap.opts.optional then
				element, getter = PAM.menu.optional(element, getter)
			end

			getters[i] = getter

			element.Rules = element.Rules or {}
			element.Rules.Padding = { Left = 16 }

			self.commandArgs:AddElements({
				{
					"row",
					Rules = { InheritLength = { SizeToContents = { Y = true } } },
					Spacing = 16,
					Elements = {
						-- kind of argument
						{
							"column",
							Spacing = 16,
							Rules = { InheritLength = { SizeToContents = { Y = true } } },
							Elements = {
								{
									"DLabel",
									Rules = { InheritLength = { SizeToContents = true } },
									---@param label DLabel
									OnSetup = function(label)
										label:SetFont(surface.QuickFont("Roboto Regular", 24))
										label:SetText(i .. ". " .. (wrap.opts and wrap.opts.desc or wrap.arg.name))
										label:SetContentAlignment(4 --[[ left-center ]])
										label:SetTextColor(color_white)
									end,
								},
								{
									"DShape",
									Rules = { Pos = { H = 2, Y = 0.5 } },
									---@param shape DShape
									OnSetup = function(shape)
										shape:SetType("Rect")
										shape:SetColor(color_white)
									end,
								},
							},
						},
						element,
					},
				},
			})
		end
	end

	self.commandArgs:InvalidateParent()

	self.run:Show()

	self.runStatus:Hide()

	for cmdForBtn, btn in pairs(self.cmdToBtn) do
		---@cast btn DButton

		btn:SetEnabled(cmdForBtn ~= cmd.name)
	end
end

---@param cmd PAM.SyncedCommand
function PANEL:AddCommand(cmd)
	local menu = self

	local btn = self.commandList:Add("DButton") --[[@as DButton]]
	btn:Dock(TOP --[[@as DOCK]])
	btn:SetText(table.concat(table.Add({}, table.Add({ cmd.name }, cmd.aliases or {})), " / "))

	---@diagnostic disable-next-line: undefined-field
	function btn.DoClick()
		menu:SelectCommand(cmd)
	end

	self.cmdToBtn[cmd.name] = btn
	self.btnToCmd[btn] = cmd.name
end

function PANEL:FilterCommands(text)
	text = text:lower()

	for cmd, btn in pairs(self.cmdToBtn) do
		local visible

		if text == "" then
			visible = true
		elseif cmd:lower():find(text) then
			visible = true
		else
			visible = false

			for _, alias in ipairs(PAM.syncedCommands[cmd].aliases) do
				if alias:lower():find(text) then
					visible = true

					break
				end
			end
		end

		btn:SetVisible(visible)
	end

	self.commandList:InvalidateChildren(true)
end

function PANEL:AddCommands()
	self.cmdToBtn = {}

	self.commandList:Clear()

	for _, cmd in SortedPairsByMemberValue(PAM.syncedCommands, "name") do
		self:AddCommand(cmd)
	end

	if self.selectedCmd then
		self:SelectCommand(self.selectedCmd)
	end
end

function PANEL:Init()
	local menu = self

	self.cmdToBtn = {}
	self.btnToCmd = {}

	self:AddElements({
		{
			"row",
			0.5,
			MinLength = 200,
			Elements = {
				{ "DTextEntry", Key = "search", Rules = { InheritLength = true } },
				{ "DScrollPanel", Key = "commandList" },
			},
		},
		{
			"row",
			Elements = {
				{
					"CLibLego",
					Key = "commandArgs",
					Spacing = 24,
					Rules = { InheritLength = { SizeToContents = { Y = true } } },
				},
				"*space*",
				{ "DLabel", 48, Key = "runStatus" },
			},
		},
		{ "DButton", Key = "run", Rules = { InheritLength = { SizeToContents = { X = true } } } },
	})

	self:AddCommands()

	self.search:RequestFocus()
	self.search:SetPlaceholderText("поиск...")

	---@diagnostic disable-next-line: inject-field
	function self.search:OnChange()
		menu:FilterCommands(self:GetValue())
	end

	---@diagnostic disable-next-line: inject-field
	function self.search:OnEnter()
		local firstVisibleBtn

		for _, btn in ipairs(menu.commandList:GetCanvas():GetChildren()) do
			---@cast btn DButton

			if btn:IsVisible() then
				firstVisibleBtn = btn

				break
			end
		end

		if IsValid(firstVisibleBtn) then
			menu:SelectCommand(PAM.syncedCommands[menu.btnToCmd[firstVisibleBtn]])
		end
	end

	self.run:SetText(">>>")
	self.run:Hide()

	self.runStatus:SetFont(surface.QuickFont("Roboto Bold", 18))
	self.runStatus:SetContentAlignment(5 --[[ center ]])
	self.runStatus:SetWrap(true)
	self.runStatus:Hide()

	---@diagnostic disable-next-line: undefined-field
	function self.run.DoClick()
		---@diagnostic disable-next-line: need-check-nil
		PAM:requestCommandExecute(
			self
				.selectedCmd--[[@cast -?]]
				.name,
			---@diagnostic disable-next-line: need-check-nil
			self.selectedCmdArgsGetter(),
			function(err)
				self.runStatus:Show()

				if not err then
					self.runStatus:SetText("Команда успешно запущена!")
					self.runStatus:SetTextColor(Color(50, 200, 50) --[[@as Color]])

					return true
				end

				local prettyErr

				if err.err == "no_permission" then
					prettyErr = "недостаточно прав"
				elseif err.err == "cant_target" then
					prettyErr = "ты не можешь исполнять эту команду на "
						.. tostring(err.what)
				elseif err.err == "disallowed" then
					prettyErr = "тебе запрещено выполнять команду"
				elseif err.err == "invalid_arg" then
					prettyErr = ("аргумент %s (#%d) имеет неправильный формат"):format(
						self.selectedCmd.args[err.arg].arg.name,
						err.arg
					)
				elseif err.err == "in_cooldown" then
					prettyErr = string.format(
						"ты сможешь выполнить эту команду через %d сек.",
						err.endTime - CurTime()
					)
				end

				if prettyErr then
					self.runStatus:SetText("Ошибка: " .. prettyErr .. "!")
					self.runStatus:SetTextColor(Color(200, 50, 50) --[[@as Color]])
					self.runStatus:Show()

					return true
				end
			end
		)
	end
end

vgui.Register("PamMenu", PANEL, "CLibLego")

