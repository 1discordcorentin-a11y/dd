-- oink.industries
-- lua source: addons/[core][ui]_re-scoreboard/lua/re_scoreboard/vgui/rescoreboardviewsettings.lua
---@class ReScoreboardViewSettings : PANEL, CLibLego
---@field search DTextEntry
---
---@field smallLabels (DLabel|DTextEntry|DButton)[]
---@field largeLabels (DLabel|DTextEntry|DButton)[]
---@field smallLegos CLibLego[]
---@field largeLegos CLibLego[]
---
---@field searchHays { [string]: Panel[] }
---
---@field main ReScoreboardMain
local PANEL = {}

local CLibLego = baseclass.Get("CLibLego") --[[@as PANEL]]

local VALUE_LENGTH = 200

---@param needle string
function PANEL:Search(needle)
	needle = needle:lower()

	for hay, panels in pairs(self.searchHays) do
		local found = needle == "" or hay:lower():find(needle)

		for _, panel in ipairs(panels) do
			panel:SetAlpha(found and 255 or 100)
		end
	end
end

---@protected
---@param label string
---@param icon string?
---@param callback fun()
---@return CLibLego.Element.Panel<DButton>
function PANEL:Button(label, icon, callback)
	return {
		"DButton",
		32,
		---@param btn DButton
		OnSetup = function(btn)
			btn:SetText(label)

			if icon then
				btn:SetIcon(icon)
			end

			---@diagnostic disable-next-line: unused, undefined-field
			function btn:DoClick()
				surface.PlaySound("buttons/button9.wav")

				callback()
			end

			self.searchHays[label] = { btn }

			table.insert(self.smallLabels, btn)
		end,
	} --[[@as CLibLego.Element.Panel<DButton>]]
end

---@protected
---@param label string
---@param icon string?
---@param ... string # console command args
---@return CLibLego.Element.Panel<DButton>
function PANEL:ButtonConsoleCommand(label, icon, ...)
	local args = { ... }

	return self:Button(label, icon, function()
		RunConsoleCommand(unpack(args))
	end)
end

---@protected
---@param label string
---@param icon string
---@param cvar string
---@return CLibLego.Element.Lego
function PANEL:Checkbox(label, icon, cvar)
	return {
		"column",
		Rules = { InheritLength = { SizeToContents = { Y = true } } },
		---@param lego CLibLego
		OnSetup = function(lego)
			table.insert(self.smallLegos, lego)
		end,
		Elements = {
			{
				"DCheckBox",
				Rules = { InheritLength = true, Pos = { Y = 0.5, H = 15 } },
				---@param box DCheckBox
				OnSetup = function(box)
					box:SetChecked(cvars.Bool(cvar))

					---@diagnostic disable-next-line: unused, undefined-field
					function box:OnChange(val)
						surface.PlaySound(val and "buttons/combine_button1.wav" or "buttons/combine_button7.wav")

						RunConsoleCommand(cvar, val and 1 or 0)
					end

					table.insert(self.searchHays[label], box)
				end,
			},
			{
				"DImage",
				16,
				Rules = { Pos = { H = 16, Y = 0.5 } },
				---@param img DImage
				OnSetup = function(img)
					img:SetImage(icon)

					table.insert(self.searchHays[label], img)
				end,
			},
			{
				"DLabel",
				Rules = { InheritLength = { SizeToContents = { Y = true } } },
				---@param lbl DLabel
				OnSetup = function(lbl)
					lbl:SetText(label)
					lbl:SetDark(true)

					table.insert(self.smallLabels, lbl)
					table.insert(self.searchHays[label], lbl)
				end,
			},
		},
	}
end

---@protected
---@param label string
---@param cvar string
---@param min? number
---@param max? number
---@return CLibLego.Element.Panel<DNumSlider>
function PANEL:Slider(label, cvar, min, max)
	min = min or GetConVar(cvar):GetMin()
	max = max or GetConVar(cvar):GetMax()

	local element = {
		"DNumSlider",
		24,
		---@param numSlider DNumSlider
		OnSetup = function(numSlider)
			numSlider:SetConVar(cvar)
			numSlider:SetMinMax(min, max)
			numSlider:SetDecimals(0)
			numSlider:SetDark(true)

			numSlider.Label:SetText(label)
			numSlider.Label:Dock(FILL)

			numSlider.Slider:Dock(RIGHT)
			numSlider.Slider:SetWide(VALUE_LENGTH)

			---@diagnostic disable-next-line: undefined-field
			function numSlider.PerformLayout() end

			table.insert(self.smallLabels, numSlider.Label)
			table.insert(self.smallLabels, numSlider:GetTextArea())

			table.insert(self.searchHays[label], numSlider)
		end,
	} --[[@as CLibLego.Element.Panel<DNumSlider>]]

	return element
end

---@protected
---@param label string
---@param placeholder string
---@param cvar string
---@param presets? string[]
---@return CLibLego.Element.Lego
function PANEL:TextEntry(label, placeholder, cvar, presets)
	---@type DTextEntry
	local entryPanel

	local lego = {
		"column",
		24,
		Elements = {
			{
				"DLabel",
				---@param lbl DLabel
				OnSetup = function(lbl)
					lbl:SetText(label)
					lbl:SetDark(true)

					table.insert(self.smallLabels, lbl)
					table.insert(self.searchHays[label], lbl)
				end,
			},
			{
				"DTextEntry",
				VALUE_LENGTH,
				---@param entry DTextEntry
				OnSetup = function(entry)
					entryPanel = entry

					entry:SetText(cvars.String(cvar, ""))
					entry:SetPlaceholderText(placeholder)

					---@diagnostic disable-next-line: unused, undefined-field
					function entry:OnChange(text)
						RunConsoleCommand(cvar, text)
					end

					table.insert(self.smallLabels, entry)
					table.insert(self.searchHays[label], entry)
				end,
			},
		},
	} --[[@as CLibLego.Element.Lego]]

	if presets then
		table.insert(lego.Elements, {
			"DButton",
			Rules = { InheritLength = { CrossAxisProportion = 1 } },
			---@param btn DButton
			OnSetup = function(btn)
				btn:SetFont("Marlett")
				btn:SetText("6")

				---@diagnostic disable-next-line: undefined-field
				function btn.DoClick()
					surface.PlaySound("buttons/lightswitch2.wav")

					local menu = DermaMenu()

					for _, preset in ipairs(presets) do
						menu:AddOption(preset, function()
							surface.PlaySound("garrysmod/ui_click.wav")

							entryPanel:SetText(preset)
						end)
					end

					menu:Open()
				end

				table.insert(self.searchHays[label], btn)
			end,
		})
	end

	return lego
end

---@protected
---@param label string
---@param cvar string
---@param choices { label: string, icon?: string, value: any }[]
---@return CLibLego.Element.Lego
function PANEL:Combo(label, cvar, choices)
	local lego = {
		"column",
		24,
		Elements = {
			{
				"DLabel",
				---@param lbl DLabel
				OnSetup = function(lbl)
					lbl:SetText(label)
					lbl:SetDark(true)

					table.insert(self.smallLabels, lbl)
					table.insert(self.searchHays[label], lbl)
				end,
			},
			{
				"DComboBox",
				VALUE_LENGTH,
				---@param box DComboBox
				OnSetup = function(box)
					for _, choice in ipairs(choices) do
						local eq

						if isnumber(choice.value) then
							eq = cvars.Number(cvar) == choice.value
						else
							eq = cvars.String(cvar) == choice.value
						end

						box:AddChoice(choice.label, choice.value, eq, choice.icon)
					end

					---@diagnostic disable-next-line: unused, undefined-field
					function box:OnSelect(_, _, v)
						surface.PlaySound("garrysmod/ui_click.wav")

						RunConsoleCommand(cvar, v)
					end

					table.insert(self.searchHays[label], box)
				end,
			},
		},
	} --[[@as CLibLego.Element.Lego]]

	return lego
end

---@protected
---@param elements CLibLego.Element<Panel>[]
---@return CLibLego.Element.Lego
function PANEL:Group(showIfCvar, elements)
	local element = {
		"column",
		Rules = { InheritLength = { SizeToContents = { Y = true } } },
		Elements = {
			{ "*space*", 16 },
			{
				"row",
				---@param lego CLibLego
				OnSetup = function(lego)
					table.insert(self.smallLegos, lego)
				end,
				Elements = elements,
			},
		},
		---@param lego CLibLego
		OnSetup = function(lego)
			hook.Add("Tick", lego, function()
				local newVisible = cvars.Bool(showIfCvar)

				if lego:IsVisible() ~= newVisible then
					lego:RequestResize()
					self:RequestResize()

					lego:SetVisible(newVisible)
				end
			end)
		end,
	} --[[@as CLibLego.Element.Lego]]

	return element
end

---@protected
---@param label string
---@param icon string
---@param elements CLibLego.Element<Panel>[]
---@return CLibLego.Element.Lego
function PANEL:Section(label, icon, elements)
	return {
		"row",
		Rules = { SizeToContents = { Y = true } },
		---@param lego CLibLego
		OnSetup = function(lego)
			table.insert(self.smallLegos, lego)

			-- HACK: to make derma.SkinHook work
			---@diagnostic disable-next-line: inject-field
			lego.m_bBackground = true

			function lego:Paint(w, h)
				derma.SkinHook("Paint", "Tree", self, w, h)
			end
		end,
		Elements = {
			{
				"column",
				Rules = { InheritLength = { SizeToContents = true }, Pos = { X = 0.5 } },
				---@param lego CLibLego
				OnSetup = function(lego)
					table.insert(self.smallLegos, lego)
				end,
				Elements = {
					{
						"DImage",
						16,
						Rules = { Pos = { Y = 0.5, H = 16 } },
						---@param img DImage
						OnSetup = function(img)
							img:SetImage(icon)
						end,
					},
					{
						"DLabel",
						Rules = { InheritLength = { SizeToContents = true } },
						---@param lbl DLabel
						OnSetup = function(lbl)
							lbl:SetText(label)
							lbl:SetDark(true)

							table.insert(self.largeLabels, lbl)
						end,
					},
				},
			},
			unpack(elements),
		},
	} --[[@as CLibLego.Element.Lego]]
end

---@protected
---@param leftLabel string
---@param leftIcon string
---@param leftElements CLibLego.Element<Panel>[]
---@param rightLabel string
---@param rightIcon string
---@param rightElements CLibLego.Element<Panel>[]
---@return CLibLego.Element.Lego
function PANEL:SectionTwoColumns(leftLabel, leftIcon, leftElements, rightLabel, rightIcon, rightElements)
	return {
		"column",
		Rules = { InheritLength = { SizeToContents = { Y = true } } },
		---@param lego CLibLego
		OnSetup = function(lego)
			table.insert(self.smallLegos, lego)
		end,
		Elements = {
			self:Section(leftLabel, leftIcon, leftElements),
			self:Section(rightLabel, rightIcon, rightElements),
		},
	}
end

---@protected
function PANEL:PerformLayout(w, h)
	self.search:SetFontInternal(self.main.fontMd)

	for _, lbl in ipairs(self.smallLabels) do
		lbl:SetFont(self.main.fontSm)
	end

	for _, lbl in ipairs(self.largeLabels) do
		lbl:SetFont(self.main.fontLg)
	end

	for _, lego in ipairs(self.smallLegos) do
		lego.Spacing = self.main.spacingSm
	end

	for _, lego in ipairs(self.largeLegos) do
		lego.Spacing = self.main.spacingLg
	end

	self.Spacing = self.main.spacingSm

	CLibLego.PerformLayout(self, w, h)
end

---@param main ReScoreboardMain
function PANEL:Setup(main)
	self.main = main

	self:InvalidateLayout()
end

---@private
function PANEL:Init()
	local view = self

	self.smallLabels = {}
	self.largeLabels = {}
	self.smallLegos = {}
	self.largeLegos = {}

	self.searchHays = setmetatable({}, {
		__index = function(t, k)
			t[k] = {}

			return t[k]
		end,
	})

	self:AddElements({
		{ "DTextEntry", Key = "search", Rules = { InheritLength = true } },
		self:SectionTwoColumns("Чат", "icon16/comment.png", not GetConVar("chat_enable_extras") and {} or {
			self:Checkbox(
				"Включить дополнительные функции",
				"icon16/accept.png",
				"chat_enable_extras"
			),
			self:Group("chat_enable_extras", {
				self:TextEntry(
					"Звук сообщения",
					"путь/до/звука.mp3",
					"chat_sound",
					{ "friends/friend_join.wav", "HudChat.Message", "friends/message.wav" }
				),
				self:Checkbox('Функции чата "рядом"', "icon16/feed.png", "chat_nearby"),
				self:Group("chat_nearby", {
					self:TextEntry(
						"Звук сообщения рядом",
						"путь/до/звука.mp3",
						"chat_nearby_sound",
						{ "friends/friend_join.wav", "HudChat.Message", "friends/message.wav" }
					),
					self:Slider("Максимальная дистанция", "chat_nearby_dist", 100, 2000),
					self:Checkbox(
						"Мигать окно игры при сообщении рядом",
						"icon16/application_lightning.png",
						"chat_nearby_flash_window"
					),
				}),
				self:Checkbox(
					"Включить упоминание об упущенных сообщениях\n(при сворачивании игры)",
					"icon16/application_double.png",
					"chat_missed_notifier"
				),
				self:Checkbox(
					"Мигать окно игры при упоминании моего ника",
					"icon16/application_lightning.png",
					"chat_mention_flash_window"
				),
				self:Checkbox(
					"Включить определение упоминание моего ника",
					"icon16/lightbulb.png",
					"chat_mention_my_nick"
				),
				self:TextEntry(
					"Звук упоминания",
					"путь/до/звука.mp3",
					"chat_mention_sound",
					{ "friends/friend_join.wav", "HudChat.Message", "friends/message.wav" }
				),
			}),
		}, "Защита пропов", "icon16/bricks.png", not PPP and {} or {
			self:Checkbox(
				"Выключить возможность СЕБЕ трогать чужие пропы",
				"icon16/mouse_delete.png",
				"ppp_i_dont_wanna_touch_other_props"
			),
			{
				"PppPermissionsMenu",
				250,
				---@param menu PppPermissionsMenu
				OnSetup = function(menu)
					menu.AutoStretch = true
					menu:SetDark(true)

					table.insert(self.smallLabels, menu)
				end,
			},
		}),
		self:SectionTwoColumns("Голосования", "icon16/accept.png", not Votes and {} or {
			self:Checkbox(
				"Голосование через кнопки клавиатуры",
				"icon16/keyboard.png",
				"vote_use_keys"
			),
			self:Checkbox(
				"Скрывать меню сразу после выбора варианта голосования",
				"icon16/application_form_delete.png",
				"vote_hide_after_vote"
			),
		}, "Админ(-ка)", "icon16/shield.png", not PAM and {} or {
			self:Checkbox(
				"Включить подбор игроков с помощью физгана?\n(для админов и выше)",
				"icon16/mouse.png",
				"pam_i_wanna_pickup_players"
			),
			self:Checkbox(
				"Включить анонимные выполнения команд в чате?",
				"icon16/comment_edit.png",
				"pam_anonymous_execute"
			),
			self:Checkbox(
				"Выключить отображение выполнения своих команд в чате?",
				"icon16/comment_delete.png",
				"pam_no_echo_execute"
			),
		}),
		self:SectionTwoColumns(
			"Прорисовка",
			"icon16/paintbrush.png",
			(function()
				local opts = {}

				if GetConVar("performantrender_enable") then
					table.insert(
						opts,
						self:Checkbox(
							"Экспериментальая оптимизация прорисовки для повышения FPS\n(если моргают пропы то отключите)",
							"icon16/chart_curve_error.png",
							"performantrender_enable"
						)
					)
				end

				if GetConVar("catvis_cl_enable_players") then
					table.insert(
						opts,
						self:Checkbox(
							"Экспериментальая оптимизация прорисовки игроков для\nповышения FPS (если игроки несразу появляются из-за\nугла то отключите)",
							"icon16/chart_curve_error.png",
							"catvis_cl_enable_players"
						)
					)
				end

				if GetConVar("catvis_cl_enable_entities") then
					table.insert(
						opts,
						self:Checkbox(
							"Экспериментальая оптимизация прорисовки энтити для\nповышения FPS (если пропы не сразу появляются из-за\nугла то отключите)",
							"icon16/chart_curve_error.png",
							"catvis_cl_enable_entities"
						)
					)
				end

				if BuildMode then
					table.insert(
						opts,
						self:Checkbox(
							"Выключить прорисовку игроков в противоположном (билд/пвп) режиме",
							"icon16/eye.png",
							"ru_dont_render_opposite_mode"
						)
					)
				end

				if ChuSnow then
					table.Add(opts, {
						self:Checkbox(
							"Включить снегопад?",
							"icon16/weather_snow.png",
							"chusnow_snowflakes"
						),
						self:Group("chusnow_snowflakes", {
							self:Checkbox(
								"Упрощенный режим снегопада (для слабых ЭВМ)",
								"icon16/weather_snow.png",
								"chusnow_cheap"
							),
						}),
					})
				end

				return opts
			end)(),
			"Другое",
			"icon16/tag_blue.png",
			(function()
				local elements = {}

				if GetConVar("rus_enable_watermark") ~= nil then
					table.insert(
						elements,
						self:Checkbox(
							"Включить крутые плавающие подсказки на краях экрана?",
							"icon16/lightning.png",
							"rus_enable_watermark"
						)
					)
				end

				table.insert(
					elements,
					self:Combo("Вид таба", "re_scoreboard_view", {
						{ label = "Обычный", value = "default", icon = "icon16/application_osx.png" },
						{ label = "Компактный", value = "compact", icon = "icon16/arrow_in.png" },
					})
				)

				if BuildMode and BuildMode.buildmode_disable_notify then
					table.insert(
						elements,
						self:Checkbox(
							"Да, я знаю что я не могу нахуй наносить урон в билдмоде\n(отключить уведомления в чат)",
							"icon16/information.png",
							BuildMode.buildmode_disable_notify:GetName()
						)
					)
				end

				return elements
			end)()
		),
	})

	-- search
	do
		self.search:SetPlaceholderText("поиск...")

		---@diagnostic disable-next-line: undefined-field
		function self.search:OnChange()
			view:Search(self:GetValue())
		end
	end
end

vgui.Register("ReScoreboardViewSettings", PANEL, "CLibLego")

