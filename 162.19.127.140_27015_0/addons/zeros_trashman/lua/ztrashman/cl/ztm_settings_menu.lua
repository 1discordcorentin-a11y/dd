-- oink.industries
-- lua source: addons/zeros_trashman/lua/ztrashman/cl/ztm_settings_menu.lua
if not CLIENT then return end
CreateConVar("ztm_cl_vfx_drawui", "1", {FCVAR_ARCHIVE})



local function ztm_OptionPanel(name, CPanel, cmds)
	local panel = vgui.Create("DPanel")
	panel:SetSize(250 , 40 + (35 * table.Count(cmds)))
	panel.Paint = function(s, w, h)
		draw.RoundedBox(4, 0, 0, w, h, ztm.default_colors["blue03"])
	end

	local title = vgui.Create("DLabel", panel)
	title:SetPos(10, 2.5)
	title:SetText(name)
	title:SetFont("ztm_settings_font01")
	title:SetSize(panel:GetWide(), 30)
	title:SetTextColor(ztm.default_colors["white01"])

	for k, v in pairs(cmds) do
		if v.class == "DNumSlider" then

			local item = vgui.Create("DNumSlider", panel)
			item:SetPos(10, 35 * k)
			item:SetSize(panel:GetWide(), 30)
			item:SetText(v.name)
			item:SetMin(v.min)
			item:SetMax(v.max)
			item:SetDecimals(v.decimal)
			item:SetDefaultValue(math.Clamp(math.Round(GetConVar(v.cmd):GetFloat(),v.decimal),v.min,v.max))
			item:ResetToDefaultValue()

			item.OnValueChanged = function(self, val)

				if (not Created) then
					RunConsoleCommand(v.cmd, tostring(val))
				end
			end

			timer.Simple(0.1, function()
				if (item) then
					item:SetValue(math.Clamp(math.Round(GetConVar(v.cmd):GetFloat(),v.decimal),v.min,v.max))
				end
			end)
		elseif v.class == "DCheckBoxLabel" then

			local item = vgui.Create("DCheckBoxLabel", panel)
			item:SetPos(10, 35 * k)
			item:SetSize(panel:GetWide(), 30)
			item:SetText( v.name )
			item:SetConVar( v.cmd )
			item:SetValue(0)
			item.OnChange = function(self, val)

				if (not Created) then
					if ((bVal and 1 or 0) == cvars.Number(v.cmd)) then return end
					RunConsoleCommand(v.cmd, tostring(val))
				end
			end

			timer.Simple(0.1, function()
				if (item) then
					item:SetValue(GetConVar(v.cmd):GetInt())
				end
			end)
		elseif v.class == "DButton" then
			local item = vgui.Create("DButton", panel)
			item:SetPos(10, 35 * k)
			item:SetSize(panel:GetWide(), 30)
			item:SetText( "" )
			//item:SetConsoleCommand( v.cmd )
			item.Paint = function(s, w, h)
				draw.RoundedBox(5, 0, 0, w, h, ztm.default_colors["blue02"])
				draw.SimpleText(v.name, "ztm_settings_font02", w / 2, h / 2, ztm.default_colors["white01"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

				if s.Hovered then
					draw.RoundedBox(5, 0, 0, w, h, ztm.default_colors["white03"])
				end
			end
			item.DoClick = function()

				if ztm.f.IsAdmin(LocalPlayer()) == false then return end

				LocalPlayer():EmitSound("ztm_ui_click")

				if v.notify then

					notification.AddLegacy(  v.notify, NOTIFY_GENERIC, 2 )
				end
				LocalPlayer():ConCommand( v.cmd )

			end
		end
	end

	CPanel:AddPanel(panel)
end


local function ztrashman_admin_settings(CPanel)

	ztm_OptionPanel("All",CPanel,{
		[1] = {name = "Save", class = "DButton",cmd = "ztm_save_all"},
		[2] = {name = "Remove", class = "DButton",cmd = "ztm_remove_all"},
	})
	// 416932157
	ztm_OptionPanel("Trashburners",CPanel,{
		[1] = {name = "Save", class = "DButton",cmd = "ztm_save_trashburner"},
		[2] = {name = "Remove",class = "DButton", cmd = "ztm_remove_trashburner"},
	})

	ztm_OptionPanel("Recyclers",CPanel,{
		[1] = {name = "Save", class = "DButton",cmd = "ztm_save_recycler"},
		[2] = {name = "Remove",class = "DButton", cmd = "ztm_remove_recycler"},
	})

	ztm_OptionPanel("Buyermachines",CPanel,{
		[1] = {name = "Save", class = "DButton",cmd = "ztm_save_buyermachine"},
		[2] = {name = "Remove", class = "DButton",cmd = "ztm_remove_buyermachine"},
	})

	ztm_OptionPanel("Leafpiles",CPanel,{
		[1] = {name = "Save",class = "DButton", cmd = "ztm_save_leafpile"},
		[2] = {name = "Refresh",class = "DButton", cmd = "ztm_debug_leafpile_refresh"},
		[3] = {name = "Remove",class = "DButton", cmd = "ztm_remove_leafpile"},
	})

	ztm_OptionPanel("Manholes",CPanel,{
		[1] = {name = "Save", class = "DButton",cmd = "ztm_save_manhole"},
		[2] = {name = "Remove", class = "DButton",cmd = "ztm_remove_manhole"},
	})

	ztm_OptionPanel("Trash Spawns",CPanel,{
		[1] = {name = "Save", class = "DButton",cmd = "ztm_save_trash"},
		[2] = {name = "Remove", class = "DButton",cmd = "ztm_remove_trash"},
	})
end


hook.Add( "PopulateToolMenu", "ztm_PopulateMenus", function()
	spawnmenu.AddToolMenuOption("Options", "Trashman", "ztm_Admin_Settings", "Admin Settings", "", "", ztrashman_admin_settings)
end )

hook.Add( "AddToolMenuCategories", "ztm_CreateCategories", function()
	spawnmenu.AddToolCategory( "Options", "Trashman", "Trashman" );
end )

