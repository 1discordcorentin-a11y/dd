-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/settings.lua
local FRAME_W, FRAME_H = 640, 662
local PAD, HEADER_H = 28, 104
local ROW_H = 50
local KEY_W, KEY_H = 110, 32

local SETTINGS = {
	{id = "bind_menu", name = "Touche du menu", type = "bind", default = KEY_LALT},
	{id = "distance_esp", name = "Distance ESP", type = "slider", default = 5000, min_value = 500, max_value = 10000},
	{id = "vitesse_noclip", name = "Vitesse Noclip", type = "slider", default = 5, min_value = 1, max_value = 20},
	{id = "affichage_hp", name = "Affichage PV", type = "checkbox", default = 1},
	{id = "affichage_niveau", name = "Affichage Niveau", type = "checkbox", default = 1},
	{id = "affichage_usergroup", name = "Affichage Usergroup", type = "checkbox", default = 1},
	{id = "affichage_service", name = "Affichage Service", type = "checkbox", default = 1},
	{id = "affichage_name", name = "Affichage Nom", type = "checkbox", default = 1},
	{id = "affichage_point", name = "Affichage Point", type = "checkbox", default = 1}
}

Aeris.Admin.Settings = {}

local function registerSetting(tSetting)
	local cvSetting = CreateClientConVar("aeris_admin_" .. tSetting.id, tSetting.default, true, false)
	Aeris.Admin.Settings[tSetting.id] = tSetting

	if tSetting.type == "checkbox" then
		tSetting.get_value = function() return cvSetting:GetBool() end
		tSetting.set_value = function(bValue) cvSetting:SetBool(bValue) end

		return
	end

	tSetting.get_value = function() return cvSetting:GetInt() end
	tSetting.set_value = function(iValue)
		if tSetting.min_value then iValue = math.Clamp(math.Round(iValue), tSetting.min_value, tSetting.max_value) end
		cvSetting:SetInt(iValue)
	end
end

for _, tSetting in ipairs(SETTINGS) do
	registerSetting(tSetting)
end

local function addBind(vFrame, vCard, tSetting)
	local UI = Aeris.Settings.UI
	local COLORS = UI.Colors
	local vRow = UI.AddRow(vCard, ROW_H)
	vRow.Paint = function(self, w, h)
		UI.PaintLine(self, w)
		draw.SimpleText(tSetting.name, Aeris:Font(17, "Medium"), RY(18), h / 2, COLORS.Text, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
	end

	local vBind = vRow:Add("DBinder")
	vBind:Dock(RIGHT)
	vBind:DockMargin(0, RY((ROW_H - KEY_H) / 2), RY(18), RY((ROW_H - KEY_H) / 2))
	vBind:SetWide(RY(KEY_W))
	vBind:SetTooltip(false)
	vBind.UpdateText = function(self) self:SetText("") end
	vBind:SetSelectedNumber(tSetting.get_value())
	vBind.OnChange = function(_, iKey)
		if iKey > 0 then tSetting.set_value(iKey) end
	end
	vBind.Paint = function(self, w, h)
		vFrame.Capture = self.Trapping and self or nil
		self:SetText("")

		local sLabel = self.Trapping and "…" or (input.GetKeyName(tSetting.get_value()) or "?"):upper()
		local bActive = self.Trapping or self:IsHovered()
		Argon.RNDX.Draw(RY(8), 0, 0, w, h, bActive and COLORS.Accent or COLORS.Track)
		draw.SimpleText(sLabel, Aeris:Font(16, "Bold"), w / 2, h / 2, bActive and COLORS.White or COLORS.Text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function sendNoclipSpeed()
	net.Start("Aeris.Admin:ChangeNoclipSpeed")
	net.WriteInt(Aeris.Admin.Settings["vitesse_noclip"].get_value(), 8)
	net.SendToServer()
end

function Aeris.Admin:OpenSettings()
	local UI = Aeris.Settings.UI
	local COLORS = UI.Colors

	if IsValid(self.vSettingsMenu) then
		self.vSettingsMenu:Remove()
	end

	local vFrame = UI.CreateFrame(RY(FRAME_W), RY(FRAME_H))
	self.vSettingsMenu = vFrame
	vFrame:Center()
	vFrame.OnRemove = sendNoclipSpeed

	local fnPaint = vFrame.Paint
	vFrame.Paint = function(self, w, h)
		fnPaint(self, w, h)
		draw.SimpleText("Paramètres", Aeris:Font(30, "Bold"), RY(PAD), RY(26), COLORS.Text)
		draw.SimpleText("Modifiez les paramètres du mode staff.", Aeris:Font(17, "Medium"), RY(PAD), RY(59),
			COLORS.Muted)
	end

	local vContent = UI.AddScroll(vFrame)
	vContent:Dock(FILL)
	vContent:DockMargin(RY(PAD), RY(HEADER_H), RY(PAD) - UI.ScrollSpace(), RY(PAD))

	UI.AddSection(vContent, "GÉNÉRAL")
	local vGeneral = UI.AddCard(vContent)
	UI.AddSection(vContent, "INFORMATIONS SUR LES JOUEURS")
	local vDisplay = UI.AddCard(vContent)

	for _, tSetting in ipairs(SETTINGS) do
		if tSetting.type == "bind" then
			addBind(vFrame, vGeneral, tSetting)
		elseif tSetting.type == "slider" then
			UI.AddSlider(vGeneral, {
				name = tSetting.name,
				min = tSetting.min_value,
				max = tSetting.max_value,
				get = tSetting.get_value,
				set = tSetting.set_value,
				format = tostring
			})
		else
			UI.AddToggle(vDisplay, {
				name = tSetting.name,
				height = ROW_H,
				get = tSetting.get_value,
				set = tSetting.set_value
			})
		end
	end
end

concommand.Add("aeris_admin_settings", function()
	Aeris.Admin:OpenSettings()
end)

