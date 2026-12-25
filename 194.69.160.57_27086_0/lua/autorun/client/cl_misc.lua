-- oink.industries
-- lua source: lua/autorun/client/cl_misc.lua
if not CLIENT then return end

cvars.AddChangeCallback("physgun_wheelspeed", function()
	RunConsoleCommand("physgun_wheelspeed", "10")
end)

local hide = {
	["CHudDamageIndicator"] = true,
}

hook.Add("HUDShouldDraw", "RemoveThatShit", function(name) 
	if hide[name] then return false end
end)

local blocked = {"gm_spawn ", "gm_spawnvehicle", "say"}

hook.Add("PlayerBindPress", "HuhCheck", function(_, bind)
	bind:lower()
	for _, command in ipairs(blocked) do
		if bind:find(command, 1, true) then
			return true
		end
	end
end)

hook.Add("InitPostEntity", "client", function()
	RunConsoleCommand("r_flushlod")
	timer.Simple(10, function()
	RunConsoleCommand("physgun_wheelspeed", "10")
	RunConsoleCommand("ss_render_range", "2500")
	RunConsoleCommand("actmod_key_iconmenu", "20")
	end)
end)

timer.Create("ClientCleanup", 60, 0, function()
	game.RemoveRagdolls()
	RunConsoleCommand("r_cleardecals")
end)

list.Set( "GlideCategories", "AV8B_Harrier_Pack", {
	name = "AV-8B Harrier II Pack",
	icon = "glide/icons/naki/av8b_harrier_ii_pack.png"
})

concommand.Add("eprotect_screengrab", function(ply, cmd, args)
	if not ULib.ucl.query(ply, "ulx ban") then return end
	net.Start("eP:Handeler2")
	net.WriteUInt(args[1], 14)
	net.WriteUInt(1, 2)
	net.SendToServer()
end)

concommand.Add("eprotect_screengrab2", function(ply, cmd, args)
	if not ULib.ucl.query(ply, "ulx ban") then return end
	net.Start("eP:Handeler2")
	net.WriteUInt(args[1], 14)
	net.WriteUInt(2, 2)
	net.SendToServer()
end)

local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local draw_SimpleText = draw.SimpleText
local nameFont = "TargetID"
local statsFont = "TargetIDSmall"
local color1 = Color(0, 0, 0, 120)
local color2 = Color(0, 0, 0, 50)

hook.Add("PostGamemodeLoaded", "BuildModeTargetID", function()
	function GAMEMODE:HUDDrawTargetID()
		local ply = LocalPlayer():GetEyeTrace().Entity
		if not ply:IsValid() or not ply:IsPlayer() then return end

		local text = ply:Nick()
		local teamcolor = self:GetTeamColor(ply)

		surface_SetFont(nameFont)
		local w, h = surface_GetTextSize(text)

		local MouseX, MouseY = input.GetCursorPos()

		if (MouseX == 0 and MouseY == 0) or not vgui.CursorVisible() then
			MouseX = ScrW() / 2
			MouseY = ScrH() / 2
		end

		local x = MouseX - w / 2
		local y = MouseY + 30

		draw_SimpleText(text, nameFont, x + 1, y + 1, color1)
		draw_SimpleText(text, nameFont, x + 2, y + 2, color2)
		draw_SimpleText(text, nameFont, x, y, teamcolor)

		y = y + h + 5

		text = ply:Health() .. "%"

		surface_SetFont(statsFont)
		w, h = surface_GetTextSize(text)
		x = MouseX - w / 2

		draw_SimpleText(text, statsFont, x + 1, y + 1, color1)
		draw_SimpleText(text, statsFont, x + 2, y + 2, color2)
		draw_SimpleText(text, statsFont, x, y, teamcolor)
		
		y = y + h + 5

		text = (ply:GetNW2Bool("BuildMode", false) and ply:HasGodMode()) and "Builder" or "PVPer"

		surface_SetFont(statsFont)
		w, h = surface_GetTextSize(text)
		x = MouseX - w / 2

		draw_SimpleText(text, statsFont, x + 1, y + 1, color1)
		draw_SimpleText(text, statsFont, x + 2, y + 2, color2)
		draw_SimpleText(text, statsFont, x, y, teamcolor)
	end
end)

hook.Add("PreRegisterPANEL", "ToolFavorites", function(class, panel, base)
	if class ~= "ToolPanel" then return end

	local star_material = Material("icon16/star.png")
	local x_material = Material("icon16/cross.png")
	local favorites = util.JSONToTable(file.Read("tools_favorites.txt", "DATA") or "{}") or {}

	local function SaveFavorite(item, toolpanel, save)
		favorites[item.Name] = save
		toolpanel:PerformToolFiltering(string.lower(string.Trim(toolpanel.SearchBar:GetText())))
		file.Write("tools_favorites.txt", util.TableToJSON(favorites))
		surface.PlaySound("garrysmod/content_downloaded.wav")
	end

	function panel:PerformToolFiltering(text)
		if self.ClearSearchButton then
			self.ClearSearchButton:SetVisible(text ~= "")
		end

		for _, category in ipairs(self.List.pnlCanvas:GetChildren()) do
			local count = 0
			local category_matched = false

			if text == "" or string.find(string.lower(category.Header:GetText()), text, nil, true) then
				category_matched = true
			end

			for id, item in ipairs(category:GetChildren()) do
				if item == category.Header then continue end
				local str = item.Text
				if string.StartsWith(str, "#") then str = string.sub(str, 2) end
				str = language.GetPhrase(str)
				if (self.FavoritesOnly and not favorites[item.Name]) or (not category_matched and not string.find(string.lower(str), text, nil, true)) or item._disabledHidden then
					item:SetVisible(false)
				else
					item:SetVisible(true)
					count = count + 1
				end

				item:InvalidateLayout()
			end

			if count < 1 and (not category_matched or self.FavoritesOnly) then
				category:SetVisible(false)
			else
				category:SetVisible(true)

				if text == "" then
					if category._preSearchState ~= nil then
						category:SetExpanded(category._preSearchState)
						category._preSearchState = nil
					end
				else
					if category._preSearchState == nil then category._preSearchState = category:GetExpanded() end
					category:SetExpanded(true)
				end
			end

			category:InvalidateLayout()
		end

		self.List.pnlCanvas:InvalidateLayout()
		self.List:InvalidateLayout()
	end

	function panel:AddCategory(name, cat_name, items)
		if not self.ClearSearchButton then
			self.ClearSearchButton = vgui.Create("DButton", self.SearchBar)
			self.ClearSearchButton:SetText("")
			self.ClearSearchButton:SetWide(20)
			self.ClearSearchButton:SetTall(20)
			self.ClearSearchButton:Dock(RIGHT)
			self.ClearSearchButton:DockMargin(0, 0, 2, 0)
			self.ClearSearchButton:SetVisible(false)

			self.ClearSearchButton.Paint = function(btn, w, h)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.SetMaterial(x_material)
				surface.DrawTexturedRect(2, 2, w - 4, h - 4)
			end

			self.ClearSearchButton.DoClick = function()
				self.SearchBar:SetText("")
				self:PerformToolFiltering("")
			end
		end
	
		if not self.FavoritesButton then
			self.FavoritesButton = vgui.Create("DCheckBoxLabel", self.List:GetParent())
			self.FavoritesButton:SetText("Show Favorites Only")
            self.FavoritesButton:SetTextColor(Color(255, 255, 255, 255))
			self.FavoritesButton:SetTall(20)
			self.FavoritesButton:DockMargin(0, 0, 0, 0)
			self.FavoritesButton:Dock(TOP)

            self.FavoritesButton.OnChange = function(pnl, val)
                 self.FavoritesOnly = val
                self:PerformToolFiltering(string.lower(string.Trim(self.SearchBar:GetText())))
            end
		end

		local category = self.List:Add(cat_name)
		category:SetCookieName("ToolMenu." .. tostring(self:GetTabID()) .. "." .. tostring(name))

		local tools = {}

		for k, v in ipairs(items) do
			local toolname = v.Text or v.ItemName or v.Controls or v.Command or tostring(k)
			if string.StartsWith(toolname, "#") then toolname = string.sub(toolname, 2) end
			tools[language.GetPhrase(toolname)] = v
		end

		local current_mode = cvars.String("gmod_toolmode")

		for k, v in SortedPairs(tools) do
			local item = category:Add(v.Text or k)
			item.PaintOver = function(item, w, h)
				if favorites[item.Name] then
					surface.SetDrawColor(255, 255, 255)
					surface.SetMaterial(star_material)
					surface.DrawTexturedRect(w - 16, 0, 16, 16)
				end
			end

			item.DoClick = function()
				spawnmenu.ActivateTool(item.Name)
			end

			item.DoRightClick = function()
				local menu = DermaMenu()
				menu:AddOption("#spawnmenu.menu.copy", function() SetClipboardText(item.Name) end):SetIcon("icon16/page_copy.png")

				if favorites[item.Name] then
					menu:AddOption("#fav.removefrom", function() SaveFavorite(item, self, nil) end):SetIcon("icon16/star.png")
				else
					menu:AddOption("#fav.addto", function() SaveFavorite(item, self, true) end):SetIcon("icon16/star.png")
				end

				menu:Open()
			end

			item.ControlPanelBuildFunction = v.CPanelFunction
			item.Command = v.Command
			item.Name = v.ItemName
			item.Controls = v.Controls
			item.Text = v.Text
			item.ConVar = GetConVar("toolmode_allow_" .. tostring(v.ItemName))

			if current_mode == v.ItemName then
				timer.Simple(0, function()
					g_SpawnMenu.StartupTool = item
				end)
			end
		end

		self:InvalidateLayout()
	end

	local cvar_hide_disabled = GetConVar("spawnmenu_hide_disabled_tools")

	function panel:UpdateToolDisabledStatus()
		local should_hide = cvar_hide_disabled:GetBool()
		local search_text = string.lower(string.Trim(self.SearchBar:GetText()))
		local fake_trace = {Entity = game.GetWorld(), Hit = false}
		local favorites_only = self.FavoritesOnly
		local any_changed

		for cid, category in ipairs(self.List.pnlCanvas:GetChildren()) do
			local count = 0

			for id, item in ipairs(category:GetChildren()) do
				if item == category.Header then continue end
				local enabled = not item.ConVar or item.ConVar:GetBool()

				if item.ConVar and enabled and not hook.Run("CanTool", LocalPlayer(), fake_trace, item.Name, LocalPlayer():GetTool(item.Name), 4) then
					enabled = false
				end

				if enabled ~= item:IsEnabled() then
					item:SetEnabled(enabled)
					item:SetTooltip(not enabled and "#spawnmenu.tools.disabled" or nil)
					any_changed = true
				end

				local disabled_hidden = should_hide and not enabled
				local visible = not disabled_hidden

				if search_text == "" then
					if favorites_only and not favorites[item.Name] then
						visible = false
					end

					if item:IsVisible() ~= visible then
						item:SetVisible(visible)
						any_changed = true
					end

					if visible then
						count = count + 1
					end
				end

				item._disabledHidden = disabled_hidden
			end

			if search_text == "" then
				category:SetVisible(count > 0)
			end

			if any_changed then
				category:InvalidateLayout()
			end
		end

		if any_changed then
			self.List.pnlCanvas:InvalidateLayout()
			self.List:InvalidateLayout()
		end

		if search_text ~= "" then
			self:PerformToolFiltering(search_text)
		end
	end
end)
