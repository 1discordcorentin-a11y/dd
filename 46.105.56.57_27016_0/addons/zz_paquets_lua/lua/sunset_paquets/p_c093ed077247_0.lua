-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_c093ed077247.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_zero_weed/lua/","zgo2/plant/cl_plant_editor_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}
zgo2.Plant.Editor = zgo2.Plant.Editor or {}

concommand.Add("zgo2_plant_editor", function(ply, cmd, args)
    if zclib.Player.IsAdmin(ply) then
        zgo2.Plant.Editor.MainMenu()
    end
end)

// Stores the plant data we are currently working on
local PlantData

// If we edit a existing config then this is the id we overwrite after saving
local OverwriteID

// The Root model of the plant
local PlantRoot

/*
    Updates the provided models lua materials
*/
local function UpdateMaterials()

	zgo2.Plant.RebuildMaterial(PlantData,true)

	timer.Simple(0,function()
		if not IsValid(PlantRoot) then return end
		// Update the root material
		zgo2.Plant.UpdateMaterial(PlantRoot,PlantData,true)
	end)
end

/*
	Update / Rebuild the models scale, bend, branch count
*/
local function UpdateModel()

	zgo2.Plant.Update(PlantRoot,PlantData,1)

	zclib.Timer.Remove("zgo2_editor_preview_update")
	zclib.Timer.Create("zgo2_editor_preview_update", 0.3, 1, function()
		if not IsValid(PlantRoot) then return end
		zgo2.Plant.Update(PlantRoot,PlantData,1)

		UpdateMaterials()

		zclib.Timer.Remove("zgo2_editor_preview_update")
	end)
end

/*
	This editor is special and only used for the plant editor
*/
local function DesignEditor(parent,DesignData,TextureList,MaterialID)

	local texture_DComboBox = zgo2.Editor.ComboBox(parent, DesignData.texture, function(index, value, pnl)
		DesignData.texture = pnl:GetOptionData(index)
		UpdateMaterials()
	end, function(s)
		s:SetValue(DesignData.texture)
	end)
	for k, v in ipairs(TextureList) do texture_DComboBox:AddChoice(v, v) end

	local pattern_DComboBox = zgo2.Editor.ComboBox(parent, zgo2.Plant.Patterns[DesignData.pattern_id].name, function(index, value, pnl)
		DesignData.pattern_id = pnl:GetOptionData(index)
		UpdateMaterials()
	end, function(s)
		s:SetValue(zgo2.Plant.Patterns[DesignData.pattern_id].name)
	end)
	for k, v in ipairs(zgo2.Plant.Patterns) do pattern_DComboBox:AddChoice(v.name, k) end


	zgo2.Editor.ColorMixer(parent, DesignData.color01,zgo2.language[ "Color01" ], false, function(col)
		DesignData.color01 = Color(col.r, col.g, col.b, 255)
		UpdateMaterials()
	end,function(s)
		s:SetColor(DesignData.color01)
	end)

	zgo2.Editor.ColorMixer(parent, DesignData.color02,zgo2.language[ "Color02" ], false, function(col)
		DesignData.color02 = Color(col.r, col.g, col.b, 255)
		UpdateMaterials()
	end,function(s)
		s:SetColor(DesignData.color02)
	end)

	local preview = vgui.Create("DPanel", parent)
	preview:SetSize(350 * zclib.wM, 350 * zclib.hM)
	preview:Dock(TOP)
	preview:DockMargin(10 * zclib.wM,10 * zclib.hM,10 * zclib.wM,0 * zclib.hM)
	preview.Paint = function(s, w, h)
		zgo2.Plant.DrawTexture(w, h, DesignData.pattern_id, DesignData.texture, DesignData.color01, DesignData.color02,DesignData.x,DesignData.y)
	end
end

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

local SelectedPage = "whitelist"

/*
    Opens the Plant selection menu
*/
LocalPlayer().zgo2_plant_editor_showspliced = false
function zgo2.Plant.Editor.MainMenu()

	// Request the current activity for each plant
	zgo2.Plant.RequestActivityList()

	SelectedPage = "whitelist"

    zclib.vgui.Page(zgo2.language[ "Plant Selection" ], function(main, top)
        main:SetSize(1200 * zclib.wM, 1000 * zclib.hM)

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
            main:Close()
        end,function() return false end,zgo2.language[ "Close" ])

        local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

        local SelectedID = -1

        local function InvalidPlant() return not zgo2.Plant.GetData(SelectedID) end

        // Only admins can edit the skins
        if zclib.Player.IsAdmin(LocalPlayer()) then

            zgo2.vgui.ImageButton(top, zclib.Materials.Get("delete"), zclib.colors["red01"], function()
                if SelectedID and zgo2.Plant.GetData(SelectedID) then

                    zgo2.vgui.ConfirmationWindow(zgo2.language[ "confirm_delete" ],function()
                        zgo2.config.Plants[SelectedID] = nil
                        SelectedID = nil

						// Update the config on the SERVER
						zclib.Data.UpdateConfig("zgo2_plant_config")

                        zgo2.vgui.Wait(zgo2.language[ "Plant Editor" ],function()
							zgo2.Plant.Editor.MainMenu()
						end)
                    end)
                end
            end, function() return InvalidPlant() end, zgo2.language[ "Delete" ])

            zgo2.vgui.ImageButton(top, zclib.Materials.Get("edit"), zclib.colors["orange01"], function()
                if SelectedID and zgo2.Plant.GetData(SelectedID) then

					local FoundPlantData = zgo2.Plant.GetData(SelectedID)
					PlantData = table.Copy(FoundPlantData)
					PlantData = zgo2.Plant.VerifyData(PlantData)

					zgo2.Plant.RebuildMaterial(PlantData,true)

					OverwriteID = SelectedID

                    zgo2.Plant.Editor.Start()
                end
            end,function() return InvalidPlant() end,zgo2.language[ "Edit" ])

            zgo2.vgui.ImageButton(top, zclib.Materials.Get("duplicate"), zclib.colors["blue02"], function()
                if SelectedID and zgo2.Plant.GetData(SelectedID) then

                    zgo2.vgui.ConfirmationWindow(zgo2.language[ "confirm_duplicate" ],function()
                        local m_PlantData = table.Copy(zgo2.Plant.GetData(SelectedID))
                        m_PlantData.uniqueid = zclib.util.GenerateUniqueID("xxxxxxxxxx")

						m_PlantData.name = m_PlantData.name .. " Copy"

                        table.insert(zgo2.config.Plants,m_PlantData)

						// Update the config on the SERVER
						zclib.Data.UpdateConfig("zgo2_plant_config")

                        // NOTE We need to build the material before the snapshoter is gonna use it in the next frame to render the thumbnail
                        // Its something about the Imgur material not being present in the current frame

						// Build every single part of the plants material
						zgo2.Plant.RebuildMaterial(m_PlantData,true)

						zgo2.vgui.Wait(zgo2.language[ "Plant Editor" ],function()
							zgo2.Plant.Editor.MainMenu()
						end)
                    end)
                end
            end,function() return InvalidPlant() end,zgo2.language[ "Duplicate" ])

			zgo2.vgui.ImageButton(top, zclib.Materials.Get("clipboard"), zclib.colors[ "blue02" ], function()
				if SelectedID and zgo2.Plant.GetData(SelectedID) then
					// Copys/Formats the select plants data to the clipboard
					local dat = zgo2.Plant.GetData(SelectedID)
					if dat == nil then return end

					// Convert any job ids to job commands
					dat = zgo2.util.ConvertJobIDToCommand(dat)

					SetClipboardText(zgo2.Editor.BuildClipboard(dat,"AddPlant"))

					zclib.vgui.Notify(zgo2.language[ "ClipboardNotify" ], NOTIFY_GENERIC)
				end
			end, function() return InvalidPlant() end,  zgo2.language[ "ClipboardTooltip" ] )

            zgo2.vgui.ImageButton(top, zclib.Materials.Get("plus"), zclib.colors["green01"], function()

				PlantData = {}
				PlantData.uniqueid = zclib.util.GenerateUniqueID("xxxxxxxxxx")
		        PlantData = zgo2.Plant.VerifyData(PlantData)
				OverwriteID = nil

				zgo2.Plant.RebuildMaterial(PlantData,true)

				zgo2.vgui.Wait(zgo2.language[ "Plant Editor" ],function()
					zgo2.Plant.Editor.Start()
				end)
            end,function() return false end,zgo2.language[ "Create" ])

            local seperator = zclib.vgui.AddSeperator(top)
            seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
            seperator:Dock(RIGHT)
            seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

			zgo2.vgui.ImageButton(top, zclib.Materials.Get("zgo2_icon_splice"), zgo2.colors[ "violett01" ], function()
				LocalPlayer().zgo2_plant_editor_showspliced = not LocalPlayer().zgo2_plant_editor_showspliced
				zgo2.Plant.Editor.MainMenu()
			end, function() return false end, zgo2.language["DisplaySplicedPlantConfigs"])
        end

        local Machines_content = vgui.Create("DPanel", main)
        Machines_content:SetSize(1000 * zclib.wM, 1000 * zclib.hM)
        Machines_content:Dock(FILL)
        Machines_content:DockMargin(50 * zclib.wM, 5 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
        Machines_content.Paint = function(s, w, h)
            draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"])
            draw.RoundedBox(5, w - 15 * zclib.wM, 0, 15 * zclib.wM, h, zclib.colors["black_a50"])
        end

        local list,scroll = zclib.vgui.List(Machines_content)
        scroll:DockMargin(10 * zclib.wM,0 * zclib.hM,0 * zclib.wM,0 * zclib.hM)
        list:DockMargin(0 * zclib.wM,10 * zclib.hM,0 * zclib.wM,0 * zclib.hM)
        list:SetSpaceY( 10 * zclib.hM)
        list:SetSpaceX( 10 * zclib.wM)

		for k, v in pairs(zgo2.config.Plants) do

			// If the plant config is a spliced data one then ignore it
			if not LocalPlayer().zgo2_plant_editor_showspliced and zgo2.Plant.IsSplice(k) then continue end

			zgo2.vgui.PlantPanel(list, 205, k, v, function() return SelectedID == k end, function(id)
				SelectedID = id
			end,false)
		end
    end)
end

/*
    Opens the Plant editor
*/
local WindowMode = true
local Titles = {[ "whitelist" ] = zgo2.language[ "Stat Editor" ],[ "zgo2_icon_weed" ] = zgo2.language[ "Plant Editor" ],[ "zgo2_icon_seed" ] = zgo2.language[ "Seed Editor" ],[ "zgo2_icon_screeneffect" ] = zgo2.language[ "Effect Editor" ]}
local vec01 = Vector(0,0,-15)
local vec02 = Vector(15,0,-15)
local vec03 = Vector(0,5,5)
local vec04 = Vector(15,0,15)
local ang01 = Angle(0,90,0)
local ang02 = Angle(0,90,-90)
local sideLight = Color(200,200,200)
function zgo2.Plant.Editor.Start()
    zclib.vgui.Page(Titles[SelectedPage] or "nil", function(main, top)

		if WindowMode then
			main:SetSize(1200 * zclib.wM, 1000 * zclib.hM)
			main:SetDraggable(true)
		else
			main:SetSize(ScrW(), ScrH())
			main:SetDraggable(false)
		end
		main:Center()

		local Randomizing = false

		top.OnRemove = function()
			zgo2.ScreenEffect.Stop()
			zgo2.ScreenEffect.StopMusic()
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
			//zgo2.Plant.Editor.MainMenu()
            main:Close()
        end,function() return false end,zgo2.language["Close"])


		local windowButton = zgo2.vgui.ImageButton(top, zclib.Materials.Get("fullscreen"), zclib.colors[ "orange01" ], function(s)
			WindowMode = not WindowMode

			if WindowMode then
				main:SetSize(1200 * zclib.wM, 1000 * zclib.hM)
				main:SetDraggable(true)
			else
				main:SetSize(ScrW(), ScrH())
				main:SetDraggable(false)
			end

			main:Center()
			s.IconImage = WindowMode and zclib.Materials.Get("fullscreen") or zclib.Materials.Get("minimize")
		end, function() return SelectedPage == "zgo2_icon_screeneffect" end)
		windowButton.IconImage = WindowMode and zclib.Materials.Get("fullscreen") or zclib.Materials.Get("minimize")

        local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("save"), zclib.colors["green01"], function()

            if OverwriteID then
                // Overwrite existing one
                zgo2.config.Plants[OverwriteID] = table.Copy(PlantData)

				// Send out net Message to all Clients to remove this file so it gets rebuild
				zclib.Snapshoter.Delete("zgo2/plant_" .. PlantData.uniqueid,true)
            else
                // Create new
                table.insert(zgo2.config.Plants,PlantData)
            end

			// Update the config on the SERVER
			zclib.Data.UpdateConfig("zgo2_plant_config")

            // NOTE We need to build the material before the snapshoter is gonna use it in the next frame to render the thumbnail
            // Its something about the Imgur material not being present in the current frame

			// Build every single part of the plants material
			zgo2.Plant.RebuildMaterial(PlantData,true)

			zgo2.vgui.Wait(zgo2.language[ "Plant Editor" ],function()
				zgo2.Plant.Editor.MainMenu()
			end)
        end,function() return false end, zgo2.language["Save"])

		local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		///////////////////////////////////////////////
		// Randomize the whole plant
		local RandomizeStart
		local RandomizeDur = 0
		local plant_rndstyle , plant_rndcolor , plant_rndscreen
		local function RemoveRandomButtons()
			if IsValid(plant_rndstyle) then plant_rndstyle:Remove() end
			if IsValid(plant_rndcolor) then plant_rndcolor:Remove() end
			if IsValid(plant_rndscreen) then plant_rndscreen:Remove() end
		end
		local function RebuildRandomButtons()

			RemoveRandomButtons()

			if SelectedPage == "zgo2_icon_screeneffect" then
				plant_rndscreen = zgo2.vgui.ImageButton(top, zclib.Materials.Get("random"), zclib.colors["orange01"], function()

					PlantData = zgo2.Plant.RandomizeScreeneffectData(PlantData)

					zgo2.Editor.UpdateControlls()

					// Rebuild screeneffect
					zgo2.ScreenEffect.RebuildMaterial(PlantData,true)

					// Displays the screeneffect on the screen
					zgo2.ScreenEffect.Start(PlantData,true)

				end,function() return false end, zgo2.language[ "Randomize" ])
				return
			end

			if SelectedPage == "zgo2_icon_weed" then

				// Add anoter button to randomize the style only
				plant_rndstyle = zgo2.vgui.ImageButton(top, zclib.Materials.Get("random_style"), zclib.colors["orange01"], function()

					// Randomize data
					PlantData = zgo2.Plant.RandomizeStyleData(PlantData)

					// Update model
					UpdateModel()

					zgo2.Editor.UpdateControlls()
				end,function() return false end, zgo2.language[ "Randomize Style" ])

				// Add anoter button to randomize the style only
				plant_rndcolor = zgo2.vgui.ImageButton(top, zclib.Materials.Get("random_style"), zclib.colors["orange01"], function()

					// Randomize data
					PlantData = zgo2.Plant.RandomizeColorData(PlantData)

					// Update model
					UpdateModel()

					zgo2.Editor.UpdateControlls()
				end,function() return false end, zgo2.language[ "Randomize Color" ])
			end
		end
		///////////////////////////////////////////////

        local PageContent = vgui.Create("DPanel", main)
        PageContent:SetSize(1000 * zclib.wM, 800 * zclib.hM)
        PageContent:Dock(FILL)
        PageContent:DockMargin(50 * zclib.wM, 5 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
        PageContent.Paint = function(s, w, h)
            draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"])
        end

		local PreviewContent = vgui.Create("DPanel", PageContent)
		PreviewContent:Dock(FILL)
		PreviewContent:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		PreviewContent.Paint = function(s, w, h)
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors["white_a15"])
		end

		///////////////////////////////////////////////
		local OptionsPnl = vgui.Create("DPanel", PageContent)
        OptionsPnl:SetSize(410 * zclib.wM, 800 * zclib.hM)
        OptionsPnl:Dock(LEFT)
        OptionsPnl:DockPadding(10 * zclib.wM, 10 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
        OptionsPnl:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
        OptionsPnl.Paint = function(s, w, h) draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"]) end

		local ButtonBox = vgui.Create("DPanel", OptionsPnl)
		ButtonBox:SetSize(410 * zclib.wM, 80 * zclib.hM)
		ButtonBox:Dock(TOP)
		ButtonBox.Paint = function(s, w, h) end
		ButtonBox:InvalidateLayout(true)
		ButtonBox:InvalidateParent(true)
		ButtonBox:InvalidateChildren(true)

		local ButtonWidth = ButtonBox:GetWide() / 4

		local OptionsContainer = vgui.Create("DPanel", OptionsPnl)
		OptionsContainer:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		OptionsContainer:SetSize(410 * zclib.wM, 800 * zclib.hM)
		OptionsContainer:Dock(FILL)
		OptionsContainer.Paint = function(s, w, h) end

		local Options
		local function RebuildOptions(content)
			if IsValid(Options) then Options:Remove() end

	        Options = vgui.Create("DCategoryList", OptionsContainer)
	        Options:SetSize(300 * zclib.wM, 200 * zclib.hM)
	        Options:DockPadding(0, 0 * zclib.hM, 0, 0 * zclib.hM)
	        Options:Dock(FILL)
	        Options.Paint = function(s, w, h) end
	        local sbar = Options:GetVBar()
	    	sbar:SetHideButtons(true)
	    	function sbar:Paint(w, h) draw.RoundedBox(5, w * 0.1, 0, w * 0.8, h, zclib.colors["black_a50"]) end
	    	function sbar.btnUp:Paint(w, h) end
	    	function sbar.btnDown:Paint(w, h) end
	        function sbar.btnGrip:Paint(w, h) draw.RoundedBox(5, w * 0.1, 0, w * 0.8, h, zclib.colors["text01"]) end

			pcall(content,Options)
		end

		local ButtonList = {}
		local function AddSwitchButton(icon)
			local btn = vgui.Create("DButton", ButtonBox)
			btn:SetText("")
			btn:SetWide(ButtonWidth)
			btn:SetTall(ButtonWidth)
			btn:Dock(LEFT)
			btn.Paint = function(s, w, h)

				draw.RoundedBox(10, w * 0.1, h * 0.1, w * 0.8, h * 0.8, zclib.colors[ "black_a50" ])

				surface.SetDrawColor(SelectedPage == icon and zclib.colors["blue02"] or zclib.colors["text01"])
				surface.SetMaterial(zclib.Materials.Get(icon))
				surface.DrawTexturedRectRotated(w / 2, h / 2, h, h, 0)

				if s:IsHovered() then
					surface.SetDrawColor(zclib.colors[ "white_a15" ])
					surface.SetMaterial(zclib.Materials.Get(icon))
					surface.DrawTexturedRectRotated(w / 2, h / 2, h, h, 0)
				end
			end
			btn.DoClick = function(s)
				zclib.vgui.PlaySound("UI/buttonclick.wav")
				SelectedPage = icon
				zgo2.Plant.Editor.Start()
			end
			ButtonList[icon] = btn

			if SelectedPage == nil then
				SelectedPage = icon
			end
		end
		///////////////////////////////////////////////

		// Creates either a 3d or 2d preview
		local preview
		local function BuildPreview()

			// CleanUp previews stuff

			if preview and IsValid(preview.PotModel) then
				preview.PotModel:Remove()
			end

			if preview and IsValid(preview.Photowall) then
				preview.Photowall:Remove()
			end

			if IsValid(preview) then preview:Remove() end

			zgo2.ScreenEffect.Stop()

			///////////////////////////////////////////////

			if SelectedPage == "zgo2_icon_screeneffect" then

				main:SetWide(650 * zclib.wM)

				PreviewContent:Remove()

				OptionsPnl:Dock(FILL)

				main:InvalidateLayout(true)
				main:SizeToChildren(true,false)

				main:Center()
				main:SetX(ScrW() - 700 * zclib.wM)

				// Displays the screeneffect on the screen
				zgo2.ScreenEffect.Start(PlantData,true)

				// We dont need the music to auto play in this case
				zgo2.ScreenEffect.StopMusic()

				// Rebuild screeneffect
				zgo2.ScreenEffect.RebuildMaterial(PlantData,true)

				return
			end

			main:SetWide(1200 * zclib.wM)

			local mdl = SelectedPage == "zgo2_icon_seed" and "models/zerochain/props_growop2/zgo2_weedseeds.mdl" or "models/zerochain/props_growop2/zgo2_plant_root.mdl"

			preview = zclib.vgui.DAdjustableModelPanel({model = mdl})
			preview:SetFOV(20)
			preview:OnMouseWheeled( -40 )
			preview:SetParent(PreviewContent)
			preview:Dock(FILL)

			preview:SetDirectionalLight(BOX_TOP, color_white)
			preview:SetDirectionalLight(BOX_FRONT, sideLight)
			preview:SetDirectionalLight(BOX_BACK, sideLight)
			preview:SetDirectionalLight(BOX_LEFT, sideLight)
			preview:SetDirectionalLight(BOX_RIGHT, sideLight)

			preview:OnMousePressed( MOUSE_LEFT )
			timer.Simple(0.1,function() if IsValid(preview) then preview:OnMouseReleased( MOUSE_LEFT ) end end)

			PlantRoot = preview.Entity
			PlantRoot.IsEditor = true

			local function SimpleTextBox(txt, color, font, x, y)
				local txtWidth, txtHeight = zclib.util.GetTextSize(txt, font)
				txtWidth = txtWidth + 20 * zclib.wM
				txtHeight = txtHeight + 5 * zclib.hM
				draw.RoundedBox(5, x - 10 * zclib.wM, y, txtWidth, txtHeight, zclib.colors["black_a100"])
				draw.SimpleText(txt, font, x, y + 3 * zclib.hM, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end

			function preview:PreDrawModel(ent)

				cam.Start2D()
					surface.SetDrawColor(zclib.colors["text01"])
					surface.SetMaterial(zclib.Materials.Get("zgo2_editor_bg"))
					surface.DrawTexturedRect(0, 0, preview:GetWide(), preview:GetTall())
				cam.End2D()

				if SelectedPage == "whitelist" or SelectedPage == "zgo2_icon_weed" then
					// Draw pot
					if not IsValid(self.PotModel) then
						self.PotModel = zclib.ClientModel.Add("models/zerochain/props_growop2/zgo2_pot01.mdl", RENDERGROUP_OTHER)
						self.PotModel:SetLOD( 0 )
						self.PotModel:SetBodygroup(0,1)
						self.PotModel:SetSkin(1)
					else
						render.Model({
							model = self.PotModel:GetModel(),
							pos = vec01,
							angle = angle_zero
						}, self.PotModel)
					end

					// Draw background wall
					if not IsValid(self.Photowall) then
						self.Photowall = zclib.ClientModel.Add("models/zerochain/props_growop2/zgo2_photowall.mdl", RENDERGROUP_OTHER)
						self.Photowall:SetLOD( 0 )
					else
						render.Model({
							model = self.Photowall:GetModel(),
							pos = vec02,
							angle = ang01
						}, self.Photowall)
					end
				end
			end

			function preview:PostDrawModel(ent)
				cam.Start2D()

					if Randomizing then
						local w,h = preview:GetWide(), preview:GetTall()

						surface.SetDrawColor(zclib.colors[ "text01" ])
						surface.SetMaterial(zclib.Materials.Get("zgo2_editor_bg"))
						surface.DrawTexturedRect(0, 0, w, h)

						draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a100" ])

						draw.SimpleText(zgo2.language[ "Randomizing" ], zclib.GetFont("zclib_font_big"), w / 2, h / 2 + 200 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

						if RandomizeStart then
							draw.RoundedBox(5, (w / 2) - w * 0.4, h / 2 + 300 * zclib.hM, w * 0.8, 16 * zclib.hM, zclib.colors[ "black_a100" ])
							local barW = ((w * 0.8) / RandomizeDur) * (CurTime() - RandomizeStart)
							barW = math.Clamp(barW, 0, w * 0.8)
							draw.RoundedBox(5, w / 2 - w * 0.4, h / 2 + 300 * zclib.hM, barW, 16 * zclib.hM, color_white)
						end
					else

						local name = PlantData.name
						if name then
							SimpleTextBox(name, zclib.colors["orange01"], zclib.GetFont("zclib_font_big"), 7 * zclib.wM, 10 * zclib.hM)
						end

						if SelectedPage == "whitelist" then
							local w,h = preview:GetWide(), preview:GetTall()
							draw.RoundedBox(5, 0, h - 80 * zclib.hM, w, 80 * zclib.hM, zclib.colors["black_a200"])
						end
					end
				cam.End2D()
			end

			function preview:OnRemove()
				if IsValid(self.PotModel) then
					self.PotModel:Remove()
				end
				if IsValid(self.Photowall) then
					self.Photowall:Remove()
				end
			end

			if SelectedPage == "whitelist" then zgo2.vgui.Restriction(preview,PlantData) end

			if SelectedPage == "zgo2_icon_seed" then
				// Set seedbox model
				preview.Entity:SetSubMaterial()
				preview.Entity:SetAngles(ang02)
				preview.Entity:SetPos(vec03)

				timer.Simple(0.01,function()
					if IsValid(preview) then
						preview:SetCamPos(vec04)
						preview:SetLookAt(vector_origin)
						preview:SetLookAng(angle_zero)

						preview:OnMousePressed( MOUSE_LEFT )
					end
					timer.Simple(0.1,function() if IsValid(preview) then preview:OnMouseReleased( MOUSE_LEFT ) end end)
				end)

				// Apply the seedbox texture
				zgo2.Seed.UpdateMaterial(preview.Entity,PlantData,true)
			else
				UpdateModel()
			end
		end

		// Display all the technical stats about the plant
		AddSwitchButton("whitelist")
		if SelectedPage == "whitelist" then
			timer.Simple(0,BuildPreview)

			RebuildRandomButtons()

			RebuildOptions(function(cat_list)
				zgo2.Editor.CategoryBox(cat_list,zgo2.language["Basic"],function(parent)

					zgo2.Editor.TextEntry(parent, zgo2.language["Name"] .. ":", PlantData.name, function(val)
						PlantData.name = val
					end)

					zgo2.Editor.Numslider(parent, PlantData.sell.value, string.Replace(zgo2.language[ "MoneyPer" ],"$Unit",zgo2.config.UoM), function(val)
						PlantData.sell.value = math.Round(val)
					end, 1, 1000, 0,function(s)
						s:SetValue(PlantData.sell.value)
					end)

					zgo2.vgui.Button(parent,zgo2.language["Rank Restriction"],zclib.GetFont("zclib_font_mediumsmall"), zclib.colors["orange01"], function()
						zgo2.vgui.ListEditor(PlantData,zgo2.language["Rank Restriction"],"ranks",zclib.colors["orange01"],function()
							zgo2.Plant.Editor.Start()
						end,function(data)
							PlantData = data
						end)
					end)

					zgo2.vgui.Button(parent,zgo2.language["Job Restriction"],zclib.GetFont("zclib_font_mediumsmall"), zclib.colors["blue02"], function()
						zgo2.vgui.ListEditor(PlantData,zgo2.language["Job Restriction"],"jobs",zclib.colors["blue02"],function()
							zgo2.Plant.Editor.Start()
						end,function(data)
							PlantData = data
						end)
					end)
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Grow Stats" ],function(parent)

					zgo2.Editor.Numslider(parent, PlantData.grow.time, zgo2.language[ "Grow Time" ] .. ":", function(val)
						PlantData.grow.time = math.Round(val)
					end, zgo2.config.Plant.grow_time.min, zgo2.config.Plant.grow_time.max, 0,function(s)
						s:SetValue(PlantData.grow.time)
					end)

					zgo2.Editor.Numslider(parent, PlantData.grow.water, zgo2.language[ "Water" ] .. ":", function(val)
						PlantData.grow.water = math.Round(val)
					end, zgo2.config.Plant.water_need.min, zgo2.config.Plant.water_need.max, 0,function(s)
						s:SetValue(PlantData.grow.water)
					end)

					zgo2.Editor.CategorySeperator(parent)

					local pref_lightcolor_color

					zgo2.Editor.CheckBox(parent, PlantData.grow.pref_lightcolor_req, zgo2.language[ "RequiereLightcolor" ], function()
						PlantData.grow.pref_lightcolor_req = not PlantData.grow.pref_lightcolor_req
						pref_lightcolor_color:SetDisabled(not PlantData.grow.pref_lightcolor_req)
					end,function(s)
						s:SetValue(PlantData.grow.pref_lightcolor_req)
						pref_lightcolor_color:SetDisabled(not PlantData.grow.pref_lightcolor_req)
					end)

					pref_lightcolor_color = zgo2.Editor.ColorMixer(parent, PlantData.grow.pref_lightcolor_color,zgo2.language[ "Lightcolor" ], false, function(col)
						PlantData.grow.pref_lightcolor_color = Color(col.r, col.g, col.b, 255)
					end,function(s)
						s:SetColor(PlantData.grow.pref_lightcolor_color)
					end)
					pref_lightcolor_color.PaintOver = function(s,w,h)
						if not PlantData.grow.pref_lightcolor_req then
							draw.RoundedBox(4, 0, 0, w, h, zclib.colors["black_a200"])
						end
					end
					pref_lightcolor_color:SetDisabled(not PlantData.grow.pref_lightcolor_req)
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Weed Stats" ],function(parent)

					zgo2.Editor.Numslider(parent, PlantData.weed.amount, zgo2.language[ "Amount" ] .. ":", function(val)
						PlantData.weed.amount = math.Round(val)
					end, zgo2.config.Plant.weed_amount.min, zgo2.config.Plant.weed_amount.max, 0,function(s)
						s:SetValue(PlantData.weed.amount)
					end)

					zgo2.Editor.Numslider(parent, PlantData.weed.thc, zgo2.language[ "THC" ] .. ":", function(val)
						PlantData.weed.thc = math.Round(val)
					end, 1, 100, 0,function(s)
						s:SetValue(PlantData.weed.thc)
					end)
				end)
			end)
		end

		// Display all the mesh / style options
		AddSwitchButton("zgo2_icon_weed")
		if SelectedPage == "zgo2_icon_weed" then
			timer.Simple(0,BuildPreview)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

			RebuildRandomButtons()

			RebuildOptions(function(cat_list)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Mesh" ],function(parent)

					// Select which model
					local PlantMesh_DComboBox = zgo2.Editor.ComboBox(parent, zgo2.language[ "Mesh" ] .. " - " .. PlantData.style.mesh, function(index, value, pnl)

						PlantData.style.mesh = pnl:GetOptionData(index)

						PlantRoot:SetModel(zgo2.Plant.GetMesh(PlantData))

						local mdl = zgo2.Plant.Shapes[PlantData.style.mesh]
						zclib.CacheModel(mdl)
						UpdateModel()
					end, function(s)
						s:SetValue(PlantData.style.mesh)
					end)
					for k, v in ipairs(zgo2.Plant.Shapes) do PlantMesh_DComboBox:AddChoice(zgo2.language[ "Mesh" ] .. " - " .. k, k) end

					zgo2.Editor.Numslider(parent, PlantData.style.scale, zgo2.language[ "Scale" ] .. ":", function(val)
						PlantData.style.scale = math.Round(val,2)
						UpdateModel()
					end, 0.5, 2, 2,function(s)
						s:SetValue(PlantData.style.scale)
					end)

					zgo2.Editor.Numslider(parent, PlantData.style.width, zgo2.language[ "Width" ] .. ":", function(val)
						PlantData.style.width = math.Round(val,2)
						UpdateModel()
					end, 0.5, 1.5, 2,function(s)
						s:SetValue(PlantData.style.width)
					end)

					zgo2.Editor.Numslider(parent, PlantData.style.height, zgo2.language[ "Height" ] .. ":", function(val)
						PlantData.style.height = math.Round(val,2)
						UpdateModel()
					end, 0.5, 1.5, 2,function(s)
						s:SetValue(PlantData.style.height)
					end)
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Style - Stem" ],function(parent)
					DesignEditor(parent,PlantData.style.stem,zgo2.Plant.Stems,"zgo2_plant_stem_" .. PlantData.uniqueid)
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Style - Leaf01" ],function(parent)
					DesignEditor(parent,PlantData.style.leaf01,zgo2.Plant.Leafs,"zgo2_plant_leaf01_" .. PlantData.uniqueid)
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Style - Leaf02" ],function(parent)
					DesignEditor(parent,PlantData.style.leaf02,zgo2.Plant.Leafs,"zgo2_plant_leaf02_" .. PlantData.uniqueid)
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Style - Bud" ],function(parent)
					DesignEditor(parent,PlantData.style.bud,zgo2.Plant.Buds,"zgo2_plant_bud_" .. PlantData.uniqueid)
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Style - Hair" ],function(parent)
					DesignEditor(parent,PlantData.style.hair,zgo2.Plant.BudHair,"zgo2_plant_hair_" .. PlantData.uniqueid)
				end)
			end)
		end

		// Display all the options for the seed / seedbox
		AddSwitchButton("zgo2_icon_seed")
		if SelectedPage == "zgo2_icon_seed" then
			timer.Simple(0,BuildPreview)

			RebuildRandomButtons()

			local function UpdateMaterial()
				zgo2.Seed.UpdateMaterial(preview.Entity,PlantData,true)
			end

			RebuildOptions(function(cat_list)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Main" ],function(parent)

					zgo2.Editor.ColorMixer(parent, PlantData.style.seedbox.main_color,zgo2.language[ "Color" ], false, function(col)
						PlantData.style.seedbox.main_color = Color(col.r, col.g, col.b, 255)
						UpdateMaterial()
					end,function(s)
						s:SetColor(PlantData.style.seedbox.main_color)
					end)
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Title" ],function(parent)

					zgo2.Editor.CheckBox(parent, PlantData.style.seedbox.title_enabled, zgo2.language[ "Display" ], function()
						PlantData.style.seedbox.title_enabled = not PlantData.style.seedbox.title_enabled
						UpdateMaterial()
					end,function(s)
						s:SetValue(PlantData.style.seedbox.title_enabled)
					end)

					zgo2.Editor.TextEntry(parent, zgo2.language["Name"] .. ":", PlantData.name, function(val)
						PlantData.name = val
						UpdateMaterial()
					end)

					zgo2.Editor.ColorMixer(parent, PlantData.style.seedbox.title_color,zgo2.language[ "Color" ], false, function(col)
						PlantData.style.seedbox.title_color = Color(col.r, col.g, col.b, 255)
						UpdateMaterial()
					end,function(s)
						s:SetColor(PlantData.style.seedbox.title_color)
					end)

					local CurrentSelectedID = 1
					local font_DComboBox = zgo2.Editor.ComboBox(parent, PlantData.style.seedbox.title_font, function(index, value, pnl)
						PlantData.style.seedbox.title_font = pnl:GetOptionData(index)
						CurrentSelectedID = index
						UpdateMaterial()
					end, function(s)
						s:SetValue(PlantData.style.seedbox.title_font)
					end)
					for k, v in pairs(zgo2.TrackedFonts) do font_DComboBox:AddChoice(k, k) end

					// This junk of code lets the player switch through the fonts using the UP / DOWN Arrow Keys
					font_DComboBox.Think = function(s)
						if s:IsMenuOpen() and (s.NextAction == nil or CurTime() > s.NextAction) then
							if input.IsKeyDown(KEY_UP) then
								CurrentSelectedID = CurrentSelectedID - 1

								if CurrentSelectedID <= 0 then
									CurrentSelectedID = table.Count(zgo2.TrackedFonts)
								end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

								font_DComboBox:ChooseOptionID(CurrentSelectedID)
								font_DComboBox:OpenMenu()
								s.NextAction = CurTime() + 0.25
							elseif input.IsKeyDown(KEY_DOWN) then
								CurrentSelectedID = CurrentSelectedID + 1

								if CurrentSelectedID > table.Count(zgo2.TrackedFonts) then
									CurrentSelectedID = 1
								end

								font_DComboBox:ChooseOptionID(CurrentSelectedID)
								font_DComboBox:OpenMenu()
								s.NextAction = CurTime() + 0.25
							end
						end
					end


					zgo2.Editor.Numslider(parent,PlantData.style.seedbox.title_pos_x,zgo2.language["PositionX"],function(val)
						PlantData.style.seedbox.title_pos_x = val
						UpdateMaterial()
					end,0,1,2,function(s)
						s:SetValue(PlantData.style.seedbox.title_pos_x)
					end)

					zgo2.Editor.Numslider(parent,PlantData.style.seedbox.title_pos_y,zgo2.language["PositionY"],function(val)
						PlantData.style.seedbox.title_pos_y = val
						UpdateMaterial()
					end,0,1,2,function(s)
						s:SetValue(PlantData.style.seedbox.title_pos_y)
					end)
				end)

				local LastFrame = CurTime()
				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Imgur" ],function(parent)

					zgo2.Editor.ColorMixer(parent, PlantData.style.seedbox.imgur_color,zgo2.language[ "Color" ], true, function(col)
						PlantData.style.seedbox.imgur_color = Color(col.r, col.g, col.b, col.a)
						UpdateMaterial()
					end,function(s)
						s:SetColor(PlantData.style.seedbox.imgur_color)
					end)

					zgo2.Editor.BlendMode(parent, PlantData.style.seedbox.imgur_blendmode or "Multiply", function(index, value, pnl)
						local val = pnl:GetOptionData(index)
						PlantData.style.seedbox.imgur_blendmode = val
						UpdateMaterial()
					end)

					local Entry = zgo2.vgui.ImgurEntry(parent,zgo2.language["ImgurID"],function(val,txt)
						PlantData.style.seedbox.imgur_url = val

						zclib.Imgur.GetMaterial(tostring(PlantData.style.seedbox.imgur_url), function(result)
							if not result then
								PlantData.style.seedbox.imgur_url = nil
							end

							UpdateMaterial()
						end)

						if LastFrame ~= CurTime() then
							txt:SetValue(PlantData.style.seedbox.imgur_url)
							LastFrame = CurTime()
						end
					end)
					if PlantData.style.seedbox.imgur_url then
						Entry:SetValue(PlantData.style.seedbox.imgur_url)
					end

					zgo2.Editor.Numslider(parent,PlantData.style.seedbox.imgur_pos_x,zgo2.language["PositionX"],function(val)
						PlantData.style.seedbox.imgur_pos_x = val
						UpdateMaterial()
					end,0,1,2,function(s)
						s:SetValue(PlantData.style.seedbox.imgur_pos_x)
					end)

					zgo2.Editor.Numslider(parent,PlantData.style.seedbox.imgur_pos_y,zgo2.language["PositionY"],function(val)
						PlantData.style.seedbox.imgur_pos_y = val
						UpdateMaterial()
					end,0,1,2,function(s)
						s:SetValue(PlantData.style.seedbox.imgur_pos_y)
					end)

					zgo2.Editor.Numslider(parent,PlantData.style.seedbox.imgur_scale,zgo2.language["Scale"],function(val)
						PlantData.style.seedbox.imgur_scale = val
						UpdateMaterial()
					end,0.1,15,2,function(s)
						s:SetValue(PlantData.style.seedbox.imgur_scale)
					end)

					if PlantData and PlantData.style.seedbox.imgur_url then
						zclib.Imgur.GetMaterial(tostring(PlantData.style.seedbox.imgur_url), function(result)
							if result then
								UpdateMaterial()
							end
						end)
					end
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language["Shine"],function(parent)

					zgo2.Editor.Numslider(parent,PlantData.style.seedbox.phongexponent,zgo2.language["Exponent"],function(val)
						PlantData.style.seedbox.phongexponent = val
						UpdateMaterial()
					end,1,25,2,function(s)
						s:SetValue(PlantData.style.seedbox.phongexponent)
					end)

					zgo2.Editor.Numslider(parent,PlantData.style.seedbox.phongboost,zgo2.language["Boost"],function(val)
						PlantData.style.seedbox.phongboost = val
						UpdateMaterial()
					end,0,25,2,function(s)
						s:SetValue(PlantData.style.seedbox.phongboost)
					end)

					zgo2.Editor.ColorMixer(parent, PlantData.style.seedbox.phongtint,zgo2.language["Tint"], false, function(col)
						PlantData.style.seedbox.phongtint = col
						UpdateMaterial()
					end,function(s)
						s:SetColor(PlantData.style.seedbox.phongtint)
					end)

					zgo2.Editor.Numslider(parent,PlantData.style.seedbox.fresnel,zgo2.language["Fresnel"],function(val)
						PlantData.style.seedbox.fresnel = val
						UpdateMaterial()
					end,0,3,2,function(s)
						s:SetValue(PlantData.style.seedbox.fresnel)
					end)
				end)


				local material = CreateMaterial("zgo2_seedbox_editor_texture", "VertexLitGeneric", {[ "$basetexture" ] = ""})

				local _2dpreview = vgui.Create("DButton", cat_list)
				_2dpreview:SetText("")
				_2dpreview:SetSize(350 * zclib.wM, 350 * zclib.hM)
				_2dpreview:Dock(TOP)
				_2dpreview:DockMargin(0 * zclib.wM, 10 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
				_2dpreview.DrawUV = false
				_2dpreview.Paint = function(s, w, h)
					if material and zgo2.Seed.CachedMaterials[ "zgo2_seedbox_editor" ] then
						material:SetTexture("$basetexture", zgo2.Seed.CachedMaterials[ "zgo2_seedbox_editor" ]:GetTexture("$basetexture"))
					end

					surface.SetDrawColor(color_white)
					surface.SetMaterial(material)
					surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)

					if s.DrawUV then
						surface.SetDrawColor(color_white)
						surface.SetMaterial(zclib.Materials.Get("zgo2_icon_seedbox_uv"))
						surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)
					end
				end
				_2dpreview.DoClick = function(s)
					zclib.vgui.PlaySound("UI/buttonclick.wav")
					s.DrawUV = not s.DrawUV
				end
			end)
		end

		// Display all the options for the visual effect
		AddSwitchButton("zgo2_icon_screeneffect")
		if SelectedPage == "zgo2_icon_screeneffect" then
			timer.Simple(0,BuildPreview)

			RebuildRandomButtons()

			// Rebuilt option list to only show plant options
			RebuildOptions(function(cat_list)

				local function UpdateScreenEffect()
					// Rebuild screeneffect
					zgo2.ScreenEffect.RebuildMaterial(PlantData,true)

					// Displays the screeneffect on the screen
					zgo2.ScreenEffect.Start(PlantData,true)

					zgo2.ScreenEffect.StopMusic()
				end

				local LastFrame = CurTime()

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Texture" ],function(parent)

					zgo2.Editor.ColorMixer(parent, PlantData.screeneffect.basetexture_color,zgo2.language[ "Color" ], false, function(col)

						PlantData.screeneffect.basetexture_color = Color(col.r, col.g, col.b, 255)
						UpdateScreenEffect()
					end,function(s)
						s:SetColor(PlantData.screeneffect.basetexture_color)
					end)

					zgo2.Editor.ImageGallery(parent,PlantData.screeneffect.basetexture_url,function(val,txt)
						PlantData.screeneffect.basetexture_url = val
						zclib.Imgur.GetMaterial(tostring(PlantData.screeneffect.basetexture_url), function(result)
							UpdateScreenEffect()
						end)

						if LastFrame ~= CurTime() then
							txt:SetValue(PlantData.screeneffect.basetexture_url)
							LastFrame = CurTime()
						end
					end,function(s)
						s:SetValue(PlantData.screeneffect.basetexture_url)
					end,1000 * zclib.wM)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.basetexture_scale,zgo2.language["Scale"], function(val)
						PlantData.screeneffect.basetexture_scale = val
						UpdateScreenEffect()
					end, 0.1, 15, 2,function(s)
						s:SetValue(PlantData.screeneffect.basetexture_scale)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.basetexture_alpha,zgo2.language[ "Alpha" ], function(val)
						PlantData.screeneffect.basetexture_alpha = val
						UpdateScreenEffect()
					end, 0, 1, 2,function(s)
						s:SetValue(PlantData.screeneffect.basetexture_alpha)
					end)

					zgo2.Editor.CategorySeperator(parent)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.basetexture_spin_speed,zgo2.language[ "Spin - Speed" ], function(val)
						PlantData.screeneffect.basetexture_spin_speed = val
						UpdateScreenEffect()
					end, -360, 360, 2,function(s)
						s:SetValue(PlantData.screeneffect.basetexture_spin_speed)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.basetexture_spin_snap,zgo2.language[ "Spin - Step" ], function(val)
						PlantData.screeneffect.basetexture_spin_snap = val
						UpdateScreenEffect()
					end, 0, 360, 2,function(s)
						s:SetValue(PlantData.screeneffect.basetexture_spin_snap)
					end)

					zgo2.Editor.CategorySeperator(parent)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.basetexture_blink_interval,zgo2.language[ "Blink - Interval" ], function(val)
						PlantData.screeneffect.basetexture_blink_interval = val
						UpdateScreenEffect()
					end, 0, 3, 2,function(s)
						s:SetValue(PlantData.screeneffect.basetexture_blink_interval)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.basetexture_blink_min,zgo2.language[ "Blink - Min" ], function(val)
						PlantData.screeneffect.basetexture_blink_min = val
						UpdateScreenEffect()
					end, 0, 1, 2,function(s)
						s:SetValue(PlantData.screeneffect.basetexture_blink_min)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.basetexture_blink_max,zgo2.language[ "Blink - Max" ], function(val)
						PlantData.screeneffect.basetexture_blink_max = val
						UpdateScreenEffect()
					end, 0.1, 1, 2,function(s)
						s:SetValue(PlantData.screeneffect.basetexture_blink_max)
					end)

					zgo2.Editor.CategorySeperator(parent)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.basetexture_bounce_interval,zgo2.language[ "Bounce - Interval" ], function(val)
						PlantData.screeneffect.basetexture_bounce_interval = val
						UpdateScreenEffect()
					end, 0, 3, 2,function(s)
						s:SetValue(PlantData.screeneffect.basetexture_bounce_interval)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.basetexture_bounce_min,zgo2.language[ "Bounce - Min" ], function(val)
						PlantData.screeneffect.basetexture_bounce_min = val
						UpdateScreenEffect()
					end, 0, 15, 2,function(s)
						s:SetValue(PlantData.screeneffect.basetexture_bounce_min)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.basetexture_bounce_max,zgo2.language[ "Bounce - Max" ], function(val)
						PlantData.screeneffect.basetexture_bounce_max = val
						UpdateScreenEffect()
					end, 0, 15, 2,function(s)
						s:SetValue(PlantData.screeneffect.basetexture_bounce_max)
					end)
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Warp (Normalmap Refraction)" ],function(parent)

					zgo2.Editor.ColorMixer(parent, PlantData.screeneffect.refract_tint,zgo2.language[ "Color" ], false, function(col)

						PlantData.screeneffect.refract_tint = Color(col.r, col.g, col.b, 255)

						UpdateScreenEffect()
					end,function(s)
						s:SetColor(PlantData.screeneffect.refract_tint)
					end)

					zgo2.Editor.ImageGallery(parent,PlantData.screeneffect.refract_url,function(val,txt)
						PlantData.screeneffect.refract_url = val
						zclib.Imgur.GetMaterial(tostring(PlantData.screeneffect.refract_url), function(result)
							UpdateScreenEffect()
						end)

						if LastFrame ~= CurTime() then
							txt:SetValue(PlantData.screeneffect.refract_url)
							LastFrame = CurTime()
						end
					end,function(s)
						s:SetValue(PlantData.screeneffect.refract_url)
					end,1000 * zclib.wM)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.refract_scale,zgo2.language["Scale"], function(val)
						PlantData.screeneffect.refract_scale = val
						UpdateScreenEffect()
					end, 0.1, 15, 2,function(s)
						s:SetValue(PlantData.screeneffect.refract_scale)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.refract_ref,zgo2.language[ "Refraction" ], function(val)
						PlantData.screeneffect.refract_ref = val
						UpdateScreenEffect()
					end, 0, 1, 3,function(s)
						s:SetValue(PlantData.screeneffect.refract_ref)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.refract_blur,zgo2.language[ "Blur" ], function(val)
						PlantData.screeneffect.refract_blur = val
						UpdateScreenEffect()
					end, 0, 3, 0,function(s)
						s:SetValue(PlantData.screeneffect.refract_blur)
					end)

					zgo2.Editor.CategorySeperator(parent)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.refract_spin_speed,zgo2.language[ "Spin - Speed" ], function(val)
						PlantData.screeneffect.refract_spin_speed = val
						UpdateScreenEffect()
					end, -360, 360, 2,function(s)
						s:SetValue(PlantData.screeneffect.refract_spin_speed)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.refract_spin_snap,zgo2.language[ "Spin - Step" ], function(val)
						PlantData.screeneffect.refract_spin_snap = val
						UpdateScreenEffect()
					end, 0, 360, 2,function(s)
						s:SetValue(PlantData.screeneffect.refract_spin_snap)
					end)

					zgo2.Editor.CategorySeperator(parent)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.refract_blink_interval,zgo2.language[ "Blink - Interval" ], function(val)
						PlantData.screeneffect.refract_blink_interval = val
						UpdateScreenEffect()
					end, 0, 3, 2,function(s)
						s:SetValue(PlantData.screeneffect.refract_blink_interval)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.refract_blink_min,zgo2.language[ "Blink - Min" ], function(val)
						PlantData.screeneffect.refract_blink_min = val
						UpdateScreenEffect()
					end, 0, 1, 2,function(s)
						s:SetValue(PlantData.screeneffect.refract_blink_min)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.refract_blink_max,zgo2.language[ "Blink - Max" ], function(val)
						PlantData.screeneffect.refract_blink_max = val
						UpdateScreenEffect()
					end, 0.1, 1, 2,function(s)
						s:SetValue(PlantData.screeneffect.refract_blink_max)
					end)

					zgo2.Editor.CategorySeperator(parent)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.refract_bounce_interval,zgo2.language[ "Bounce - Interval" ], function(val)
						PlantData.screeneffect.refract_bounce_interval = val
						UpdateScreenEffect()
					end, 0, 3, 2,function(s)
						s:SetValue(PlantData.screeneffect.refract_bounce_interval)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.refract_bounce_min,zgo2.language[ "Bounce - Min" ], function(val)
						PlantData.screeneffect.refract_bounce_min = val
						UpdateScreenEffect()
					end, 0, 15, 2,function(s)
						s:SetValue(PlantData.screeneffect.refract_bounce_min)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.refract_bounce_max,zgo2.language[ "Bounce - Max" ], function(val)
						PlantData.screeneffect.refract_bounce_max = val
						UpdateScreenEffect()
					end, 0, 15, 2,function(s)
						s:SetValue(PlantData.screeneffect.refract_bounce_max)
					end)
				end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Bloom" ],function(parent)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.bloom_darken,zgo2.language[ "Darken" ], function(val)
						PlantData.screeneffect.bloom_darken = val
					end, -1, 1, 2,function(s)
						s:SetValue(PlantData.screeneffect.bloom_darken)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.bloom_multiply,zgo2.language[ "Multiply" ], function(val)
						PlantData.screeneffect.bloom_multiply = val
					end, 0, 100, 2,function(s)
						s:SetValue(PlantData.screeneffect.bloom_multiply)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.bloom_sizex,zgo2.language[ "SizeX" ], function(val)
						PlantData.screeneffect.bloom_sizex = val
					end, 0, 100, 2,function(s)
						s:SetValue(PlantData.screeneffect.bloom_sizex)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.bloom_sizey,zgo2.language[ "SizeY" ], function(val)
						PlantData.screeneffect.bloom_sizey = val
					end, 0, 100, 2,function(s)
						s:SetValue(PlantData.screeneffect.bloom_sizey)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.bloom_passes,zgo2.language[ "Passes" ], function(val)
						PlantData.screeneffect.bloom_passes = math.Round(val)
					end, 1, 10, 0,function(s)
						s:SetValue(PlantData.screeneffect.bloom_passes)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.bloom_colormul,zgo2.language[ "ColorMultiply" ], function(val)
						PlantData.screeneffect.bloom_colormul = val
					end, 1, 100, 2,function(s)
						s:SetValue(PlantData.screeneffect.bloom_colormul)
					end)

					zgo2.Editor.ColorMixer(parent, PlantData.screeneffect.bloom_color,zgo2.language[ "Color" ], false, function(col)
						PlantData.screeneffect.bloom_color = Color(col.r, col.g, col.b, 255)
					end,function(s) s:SetColor(PlantData.screeneffect.bloom_color) end)
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Motion Blur" ],function(parent)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.mblur_addalpha,zgo2.language[ "AddAlpha" ], function(val)
						PlantData.screeneffect.mblur_addalpha = val
					end, 0, 50, 2,function(s)
						s:SetValue(PlantData.screeneffect.mblur_addalpha)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.mblur_drawalpha,zgo2.language[ "DrawAlpha" ], function(val)
						PlantData.screeneffect.mblur_drawalpha = val
					end, 0, 1, 2,function(s)
						s:SetValue(PlantData.screeneffect.mblur_drawalpha)
					end)

					zgo2.Editor.Numslider(parent, PlantData.screeneffect.mblur_delay,zgo2.language[ "Delay" ], function(val)
						PlantData.screeneffect.mblur_delay = val
					end, 0, 3, 2,function(s)
						s:SetValue(PlantData.screeneffect.mblur_delay)
					end)
				end)

				zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Audio" ],function(parent)

					local DSP_List = {
						[ 0 ] = "DSP [OFF]",
						[ 1 ] = "Generic",
						[ 2 ] = "Metal Small",
						[ 3 ] = "Metal Medium",
						[ 4 ] = "Metal Large",
						[ 5 ] = "Tunnel Small",
						[ 6 ] = "Tunnel Medium",
						[ 7 ] = "Tunnel Large",
						[ 8 ] = "Chamber Small",
						[ 9 ] = "Chamber Medium",
						[ 10 ] = "Chamber Large",
						[ 11 ] = "Bright Small",
						[ 12 ] = "Bright Medium",
						[ 13 ] = "Bright Large",
						[ 14 ] = "Water 1",
						[ 15 ] = "Water 2",
						[ 16 ] = "Water 3",
						[ 17 ] = "Concrete Small",
						[ 18 ] = "Concrete Medium",
						[ 19 ] = "Concrete Large",
						[ 20 ] = "Big 1",
						[ 21 ] = "Big 2",
						[ 22 ] = "Big 3",
						[ 23 ] = "Cavern Small",
						[ 24 ] = "Cavern Medium",
						[ 25 ] = "Cavern Large",
						[ 26 ] = "Weirdo 1",
						[ 27 ] = "Weirdo 2",
						[ 28 ] = "Weirdo 3",
						[ 29 ] = "Weirdo 4",
						[ 30 ] = "Lowpass",
						[ 31 ] = "Lowpass",
						[ 32 ] = "Explosion ring 1",
						[ 33 ] = "Explosion ring 2",
						[ 34 ] = "Explosion ring 3",
						[ 35 ] = "Shock muffle 1",
						[ 36 ] = "Shock muffle 2",
						[ 37 ] = "Shock muffle 3",
						[ 38 ] = "Distorted speaker 0",
						[ 39 ] = "Strider pre-fire",
						[ 40 ] = "player spatial (wall) delay",
						[ 41 ] = "spatial delay",
						[ 42 ] = "spatial delay",
						[ 43 ] = "spatial delay",
					}

					local dspSlider = zgo2.Editor.Numslider(parent, PlantData.screeneffect.audio_dsp,"DSP", function(val,pnl)
						PlantData.screeneffect.audio_dsp = math.Round(val)
						pnl:SetText(DSP_List[PlantData.screeneffect.audio_dsp])
					end, 0, 43, 0,function(s)
						s:SetValue(PlantData.screeneffect.audio_dsp)
						s:SetText(DSP_List[PlantData.screeneffect.audio_dsp])
					end)
					dspSlider:SetText(DSP_List[math.Round(PlantData.screeneffect.audio_dsp)])

					local entry = zgo2.Editor.TextEntry(parent, zgo2.language[ "Music File" ], PlantData.screeneffect.audio_music, function(path)
						zgo2.ScreenEffect.SetMusic(PlantData,path)
					end,function(s)
						s:SetValue(PlantData.screeneffect.audio_music)
					end)

					entry.PlayMusicPreview = function(s, play)
						entry.IsPlaying = play

						if play then
							zgo2.ScreenEffect.StopMusic()
							zgo2.ScreenEffect.PlayMusic(PlantData)
						else
							zgo2.ScreenEffect.StopMusic()
						end
					end

					zgo2.vgui.Button(parent,zgo2.language[ "Music Libary" ],zclib.GetFont("zclib_font_mediumsmall"), zclib.colors["blue02"], function()

			   			 // Open interface to change music
			   			 local bg = vgui.Create("DPanel", main)
			   			 bg:SetAutoDelete(true)
			   			 bg:SetSize(main:GetWide(), main:GetTall())
			   			 bg:SetPos(0 * zclib.wM, 0 * zclib.hM)
			   			 bg.Paint = function(s, w, h)
			   				 draw.RoundedBox(0, 0, 0, w, h, zclib.colors["black_a150"])
			   			 end

			   			 // Create song libary
			   			 zgo2.vgui.SongLibary(bg,function(song)

							zgo2.ScreenEffect.SetMusic(PlantData,song)

							entry:SetText(song)
							bg:Remove()
			   			 end,function()
			   				 bg:Remove()
			   			 end)
					end)

					zgo2.vgui.Button(parent,zgo2.language[ "Play" ],zclib.GetFont("zclib_font_mediumsmall"), zclib.colors["blue02"], function(s)
						entry.IsPlaying = not entry.IsPlaying
						entry:PlayMusicPreview(entry.IsPlaying)

						s:SetText(entry.IsPlaying and zgo2.language[ "Stop" ] or zgo2.language[ "Play" ])
					end)
				end)
			end)
		end
    end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/plant/cl_plant_material.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}

/*

    This system creates the custom Plant lua material

*/


/*
	Gets the pattern data
*/
local function GetPattern(id)
	return zgo2.Plant.Patterns[id]
end

local function BuildMateralString(Part, UniqueID, IsEditor, IsDried)
	local str = "zgo2_plant_" .. Part

	if IsDried then
		str = str .. "_dried"
	end

	if IsEditor then
		str = str .. "_editor"
	else
		str = str .. "_" .. UniqueID
	end

	return str
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Rebuilds / Updates all materials which are used for this plant
*/
function zgo2.Plant.RebuildMaterial(PlantData,IsEditor,IsDried)
	zgo2.Plant.GetMaterial("stem",BuildMateralString("stem", PlantData.uniqueid, IsEditor, IsDried), "Opaque", PlantData.style.stem,IsDried)
	zgo2.Plant.GetMaterial("leaf01",BuildMateralString("leaf01", PlantData.uniqueid, IsEditor, IsDried), "Alphatest", PlantData.style.leaf01,IsDried)
	zgo2.Plant.GetMaterial("leaf02",BuildMateralString("leaf02", PlantData.uniqueid, IsEditor, IsDried), "Alphatest", PlantData.style.leaf02,IsDried)
	zgo2.Plant.GetMaterial("bud",BuildMateralString("bud", PlantData.uniqueid, IsEditor, IsDried), "Opaque", PlantData.style.bud,IsDried)
	zgo2.Plant.GetMaterial("hair",BuildMateralString("hair", PlantData.uniqueid, IsEditor, IsDried), "Translucent", PlantData.style.hair,IsDried)
end

/*
	Update the plants material
*/
// SUNSET PERF 22/12/2026 : liste des materiaux lue une seule fois par UpdateMaterial au lieu de 5
local function FindMaterialIDByName(mats,name)
	local id
	for k,v in pairs(mats) do
		local _,ePos = string.find(v,name)
		if ePos and ePos >= string.len(v) then
			id = k - 1
			break
		end
	end
	return id
end
function zgo2.Plant.UpdateMaterial(Plant,PlantData,IsEditor,IsDried)
	if not IsValid(Plant) then return end
	if not PlantData then return end

	local mats = Plant:GetMaterials()

	local stem_id = FindMaterialIDByName(mats,"plant/zgo2_stem")
	if stem_id then Plant:SetSubMaterial(stem_id, "!" .. BuildMateralString("stem", PlantData.uniqueid, IsEditor, IsDried)) end

	local leaf01_id = FindMaterialIDByName(mats,"plant/zgo2_leaf")
	if leaf01_id then Plant:SetSubMaterial(leaf01_id, "!" .. BuildMateralString("leaf01", PlantData.uniqueid, IsEditor, IsDried)) end

	local leaf02_id = FindMaterialIDByName(mats,"plant/zgo2_leaf02")
	if leaf02_id then Plant:SetSubMaterial(leaf02_id, "!" .. BuildMateralString("leaf02", PlantData.uniqueid, IsEditor, IsDried)) end

	local bud_id = FindMaterialIDByName(mats,"plant/zgo2_bud")

	if bud_id then Plant:SetSubMaterial(bud_id, "!" .. BuildMateralString("bud", PlantData.uniqueid, IsEditor, IsDried)) end

	local hair_id = FindMaterialIDByName(mats,"plant/zgo2_hair")
	if hair_id then Plant:SetSubMaterial(hair_id, "!" .. BuildMateralString("hair", PlantData.uniqueid, IsEditor, IsDried)) end
end

/*
	Creates / Caches / Updates the final lua material
*/
local MaterialTypes = {
	["Opaque"] = {
		material = {
			["$basetexture"] = "",
			["$halflambert"] = 1,
			["$model"] = 1,
			["$nodecal"] = 1,
		},

		// $model + $nodecal + $halflambert
		flags = 2048 + 67108864 + 134217728
	},
	["Alphatest"] = {
		material = {
			["$basetexture"] = "",
			["$halflambert"] = 1,
			["$model"] = 1,
			["$nodecal"] = 1,
			["$nocull"] = 1,

			["$alphatest"] = 1,
			// NOTE The image might look smoother if we just use the allowalphatocoverage instead of alphatestreference
			//["$alphatestreference"] = 0.5,
			["$allowalphatocoverage"] = 1
		},

		// $model + $nodecal  + $nocull + $alphatest
		flags = 2048 + 67108864 + 134217728 + 8192 + 256,

		["$alphatestreference"] = 0.2,
	},
	["Translucent"] = {
		material = {
			["$basetexture"] = "",
			["$halflambert"] = 1,
			["$model"] = 1,
			["$nodecal"] = 1,
			["$nocull"] = 1,

			["$translucent"] = 1,
		},
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		// $model + $nodecal + $halflambert + $nocull + $translucent
		flags = 2048 + 67108864 + 134217728 + 8192 + 2097152,

		ReapplyMask = true,
	},
}
function zgo2.Plant.GetMaterialBase(MaterialType) return MaterialTypes[MaterialType] end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

local function GetDryColor(PlantPart,IsDried,col)
	if IsDried then
		// For the dried weed color we just decrease the saturation a bit and increase its brightness
		local h,s,v = ColorToHSV(col)
		if PlantPart == "bud" then
			return HSVToColor(h, math.Clamp(s * 1.05,0,1), math.Clamp(v * 1.05,0,1))
		else
			return col//HSVToColor(h, s * 0.75, v * 0.7)
		end
	else
		return col
	end
end

zgo2.Plant.CachedMaterials = {}
function zgo2.Plant.GetMaterial(PlantPart,MatID, MaterialType,MaterialData,IsDried)
	local m_material

	// Get the material base
	local MaterialBase = zgo2.Plant.GetMaterialBase(MaterialType)

	// Create / Cache the material
	if zgo2.Plant.CachedMaterials[MatID] == nil then
		local matData = {}
		table.Merge(matData,MaterialBase.material)
		// 67552322

		if not IsDried then
			table.Merge(matData, {
				[ "$treeSway" ] = 1,

				[ "$treeSwayStartHeight" ] = 0,
				[ "$treeSwayHeight" ] = 300,

				[ "$treeSwayStartRadius" ] = 0,
				[ "$treeSwayRadius" ] = 300,

				[ "$treeSwaySpeed" ] = 0.5,
				[ "$treeSwayStrength" ] = 1,
				[ "$treeSwayFalloffExp" ] = 0.8,

				[ "$treeSwayScrumbleSpeed" ] = 0.8,
				[ "$treeSwayScrumbleStrength" ] = 2,
				[ "$treeSwayScrumbleFrequency" ] = 5,
				[ "$treeSwayScrumbleFalloffExp" ] = 0.8,

				[ "$treeSwaySpeedHighWindMultiplier" ] = 1,
				[ "$treeSwaySpeedLerpStart" ] = 3,
				[ "$treeSwaySpeedLerpEnd" ] = 6,

				[ "$treeswaystatic" ] = 1,
			})
		end

		// Add some noise for increased detail
		table.Merge(matData, {
			[ "$detail" ] = "zerochain/zgo2/noise02",
			[ "$detailscale" ] = 10,
			[ "$detailblendfactor" ] = 0.5,
			[ "$detailblendmode" ] = 0,
			[ "$vertexcolor" ] = 1,
		})

		zgo2.Plant.CachedMaterials[MatID] = CreateMaterial(MatID, "VertexLitGeneric", matData)
	end

	m_material = zgo2.Plant.CachedMaterials[MatID]

	// Set the material flags
	m_material:SetInt("$flags", MaterialBase.flags )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	// Set the alpha reference if available
	if MaterialBase["$alphatestreference"] then m_material:SetFloat("$alphatestreference", MaterialBase["$alphatestreference"]) end

	local base_target = zgo2.util.PushTexture(0,0,0,255,MatID,function()
		local w,h = ScrW(), ScrH()

		zgo2.Plant.DrawTexture(w, h, MaterialData.pattern_id, MaterialData.texture, GetDryColor(PlantPart,IsDried,MaterialData.color01), GetDryColor(PlantPart,IsDried,MaterialData.color02),MaterialData.x, MaterialData.y)

		// Adds the ALPHA channel of the base texture over it again
		if MaterialBase.ReapplyMask then

			local BaseTexMat = zgo2.Plant.GetTextureMaterial(MaterialData.texture)
			if not BaseTexMat then return end

			zclib.Blendmodes.Blend("Additive",false,function()
				surface.SetDrawColor(GetDryColor(PlantPart,IsDried,MaterialData.color01))
				surface.SetMaterial(BaseTexMat)
				surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)
			end)
		end
	end)
	m_material:SetTexture("$basetexture", base_target)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	// Refresh the material
	m_material:Recompute()

	return m_material
end

/*
	Creates / Caches the base diffuse map as lua material and also its color mask png
*/
local CachedTextureMaterials = {}
function zgo2.Plant.GetTextureMaterial(imgpath)
	if CachedTextureMaterials[imgpath] == nil then CachedTextureMaterials[imgpath] = Material(imgpath .. ".png","ignorez smooth") end
	return CachedTextureMaterials[imgpath]
end

/*
	Draws the final texture using multiply blend modes and gradients
*/
function zgo2.Plant.DrawTexture(w, h, pattern_id,Image, color01, color02 ,xPos,yPos)
	local BaseTexMat = zgo2.Plant.GetTextureMaterial(Image)
	if not BaseTexMat then return end

	local pattern = GetPattern(pattern_id)

	local x, y = xPos or 0, yPos or 0
	local u0, v0 = 0 + x, 0 + y
	local u1, v1 = 1 + x, 1 + y

	// BASE
	zclib.Blendmodes.Blend("Additive",false,function()
		surface.SetDrawColor(color_white)
		surface.SetMaterial(BaseTexMat)
		surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)
	end)

	// Gradient END
	zclib.Blendmodes.Blend("Multiply",true,function()
		surface.SetDrawColor(color02)
		surface.SetMaterial(pattern.bottom)
		surface.DrawTexturedRectUV(0, 0, w, h, u0, v0, u1, v1)

		surface.SetDrawColor(color01)
		surface.SetMaterial(pattern.top)
		surface.DrawTexturedRectUV(0, 0, w, h, u0, v0, u1, v1)
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/plant/cl_plant_model.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}

/*

	This whole system was way more complex in previous versions (500 lines of code boi :I) where we procedurally generated weedplants (BranchCount, Distripution, BranchMorph)
	Because of performance reasons (Way to many client side entities) i removed all that and now the only thing thats changed on the mesh is the model and scale.

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Updates the model of the plant
*/
function zgo2.Plant.UpdateModel(Plant)
	if not Plant.GetPlantID then return end

	local plant_id = Plant:GetPlantID()
	local plant_data = zgo2.Plant.GetData(plant_id)

	local grow_scale = (1 / zgo2.Plant.GetGrowTime(plant_id,Plant)) * (Plant.LastProgress or 0)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	zgo2.Plant.Update(Plant,plant_data,grow_scale)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

/*
	Updates the plants visuals
*/
local GrowColor = Color(106,181,109,255)
function zgo2.Plant.Update(Plant,PlantData,grow_scale)
	if not IsValid(Plant) then return end

	// Set the model of the plant
	Plant:SetModel(zgo2.Plant.GetMesh(PlantData))

	if not PlantData then return end

	local width, height =  zgo2.Plant.GetFinalSize(Plant,PlantData)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	// Scale the root model
	local vmat = Matrix()
	local scale = Vector(width,width,height) * grow_scale
	vmat:Scale(scale)
	Plant:EnableMatrix( "RenderMultiply", vmat )

	local PotScale = 1
	if not zgo2.Plant.InsideTent(Plant) and IsValid(Plant:GetParent()) then
		PotScale = Plant:GetParent():GetModelScale()
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	Plant:SetModelScale(PlantData.style.scale * PotScale)
	Plant:SetupBones()

	// Update grow color
	Plant:SetColor(zclib.util.LerpColor(grow_scale, GrowColor, color_white))
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/plant/sh_plant.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}
zgo2.config.Plants = zgo2.config.Plants or {}
zgo2.config.Plants_ListID = zgo2.config.Plants_ListID or {}

/*

	The Weed plant is the core element of the game and it can have a lot of diffrent stats

*/

/*
	Creates a new spliced plant config
*/
function zgo2.Plant.CreateSplice(data)
	data = zgo2.util.ConvertJobCommandToJobID(data)

	data.uniqueid = zclib.util.GenerateUniqueID("xxxxxxxxxx")

	// Mark the weed config as being created through splicing
	// NOTE Those type of weed configs wont show up in the Editor and will be cleaned up if not used for long duration
	data.SplicedConfig = true

	zgo2.config.Plants_ListID[data.uniqueid] = table.insert(zgo2.config.Plants,zgo2.Plant.VerifyData(data))

	// Save the new config
	zclib.Data.Save(nil,"zgo2_plant_config",zgo2.config.Plants)

	return data.uniqueid
end

/*
	Removes a spliced plant config from the SERVER
*/
function zgo2.Plant.RemoveSplice(UniqueID)
	local dat = zgo2.Plant.GetData(UniqueID)
	if not dat then return end

	if not dat.SplicedConfig then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	local ListID = zgo2.config.Plants_ListID[UniqueID]
	if not ListID then return end

	zgo2.config.Plants[ListID] = nil

	zclib.Data.Save(nil,"zgo2_plant_config",zgo2.config.Plants)
end

/*
	Return all the plant configs that currently exist
*/
function zgo2.Plant.GetAll()
	return zgo2.config.Plants
end

/*
	Get the UniqueID
*/
function zgo2.Plant.GetID(ListID)
	if zgo2.config.Plants_ListID[ListID] then return ListID end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	local dat = zgo2.Plant.GetData(ListID)
	if not dat then return "nil" end
    return dat.uniqueid
end

/*
	Get the list id
*/
function zgo2.Plant.GetListID(UniqueID)
	if zgo2.config.Plants[UniqueID] then return UniqueID end
    return zgo2.config.Plants_ListID[UniqueID] or 0
end

/*
	Get the plant config data
*/
function zgo2.Plant.GetData(UniqueID)
    if UniqueID == nil then return end

    // If its a list id then lets return its data
    if zgo2.config.Plants[UniqueID] then return zgo2.config.Plants[UniqueID] end

    // If its a uniqueid then lets get its list id and return the data
    local id = zgo2.Plant.GetListID(UniqueID)
    if UniqueID and id and zgo2.config.Plants[id] then
        return zgo2.config.Plants[id]
    end
end

/*
	Returns if the provided id odes even exist
*/
function zgo2.Plant.IsValid(UniqueID)
    return zgo2.Plant.GetData(UniqueID) ~= nil
end

/*
	Returns if the provided PlantID is created via splicing
*/
function zgo2.Plant.IsSplice(UniqueID)
	local dat = zgo2.Plant.GetData(UniqueID)
	if not dat then return false end
    return dat.SplicedConfig == true
end

/*
	Get random plant id
*/
function zgo2.Plant.GetRandomID()
	return math.random(#zgo2.config.Plants)
end

/*
	Modify the provided plant data so its not missing any config value
*/
function zgo2.Plant.VerifyData(Data)
	local PlantData = table.Copy(Data)

	if PlantData.uniqueid then PlantData.uniqueid = tostring(PlantData.uniqueid) end

	PlantData.name = PlantData.name or "Plant"

	PlantData.ranks = PlantData.ranks or {}
	PlantData.jobs = PlantData.jobs or {}

	PlantData.style = PlantData.style or {}

	PlantData.style.mesh = PlantData.style.mesh or 1
	PlantData.style.scale = PlantData.style.scale or 1
	PlantData.style.width = PlantData.style.width or 1
	PlantData.style.height = PlantData.style.height or 1

	PlantData.style.stem = PlantData.style.stem or {}
	PlantData.style.stem.pattern_id = PlantData.style.stem.pattern_id or 1
	PlantData.style.stem.texture = PlantData.style.stem.texture or zgo2.Plant.Stems[1]
	PlantData.style.stem.color01 = PlantData.style.stem.color01 or Color(136,238,35)
	PlantData.style.stem.color02 = PlantData.style.stem.color02 or Color(238,35,64)

	PlantData.style.leaf01 = PlantData.style.leaf01 or {}
	PlantData.style.leaf01.pattern_id = PlantData.style.leaf01.pattern_id or 1
	PlantData.style.leaf01.texture = PlantData.style.leaf01.texture or zgo2.Plant.Leafs[7]
	PlantData.style.leaf01.color01 = PlantData.style.leaf01.color01 or Color(136,238,35)
	PlantData.style.leaf01.color02 = PlantData.style.leaf01.color02 or Color(238,35,64)

	PlantData.style.leaf02 = PlantData.style.leaf02 or {}
	PlantData.style.leaf02.pattern_id = PlantData.style.leaf02.pattern_id or 1
	PlantData.style.leaf02.texture = PlantData.style.leaf02.texture or zgo2.Plant.Leafs[7]
	PlantData.style.leaf02.color01 = PlantData.style.leaf02.color01 or Color(136,238,35)
	PlantData.style.leaf02.color02 = PlantData.style.leaf02.color02 or Color(238,35,64)


	PlantData.style.bud = PlantData.style.bud or {}
	PlantData.style.bud.pattern_id = PlantData.style.bud.pattern_id or 1
	PlantData.style.bud.texture = PlantData.style.bud.texture or zgo2.Plant.Buds[1]
	PlantData.style.bud.color01 = PlantData.style.bud.color01 or Color(136,238,35)
	PlantData.style.bud.color02 = PlantData.style.bud.color02 or Color(238,35,64)

	PlantData.style.hair = PlantData.style.hair or {}
	PlantData.style.hair.pattern_id = PlantData.style.hair.pattern_id or 1
	PlantData.style.hair.texture = PlantData.style.hair.texture or zgo2.Plant.BudHair[1]
	PlantData.style.hair.color01 = PlantData.style.hair.color01 or Color(136,238,35)
	PlantData.style.hair.color02 = PlantData.style.hair.color02 or Color(238,35,64)

	PlantData.style.seedbox = PlantData.style.seedbox or {}
	PlantData.style.seedbox.main_color = PlantData.style.seedbox.main_color or Color(255,255,255)
	PlantData.style.seedbox.imgur_blendmode = PlantData.style.seedbox.imgur_blendmode or "Multiply"
	PlantData.style.seedbox.imgur_color = PlantData.style.seedbox.imgur_color or Color(0,255,0)
	PlantData.style.seedbox.imgur_url = PlantData.style.seedbox.imgur_url or "Voh7Apg"
	PlantData.style.seedbox.imgur_pos_x = PlantData.style.seedbox.imgur_pos_x or 0
	PlantData.style.seedbox.imgur_pos_y = PlantData.style.seedbox.imgur_pos_y or 0
	PlantData.style.seedbox.imgur_scale = PlantData.style.seedbox.imgur_scale or 1

	PlantData.style.seedbox.title_enabled = PlantData.style.seedbox.title_enabled or false
	PlantData.style.seedbox.title_font = PlantData.style.seedbox.title_font or "zclib_world_font_small"
	PlantData.style.seedbox.title_pos_x = PlantData.style.seedbox.title_pos_x or 0.31
	PlantData.style.seedbox.title_pos_y = PlantData.style.seedbox.title_pos_y or 0.26
	PlantData.style.seedbox.title_color = PlantData.style.seedbox.title_color or color_white

	PlantData.style.seedbox.phongexponent = PlantData.style.seedbox.phongexponent or 15
	PlantData.style.seedbox.phongboost = PlantData.style.seedbox.phongboost or 0.5
	PlantData.style.seedbox.phongtint = PlantData.style.seedbox.phongtint or color_white
	PlantData.style.seedbox.fresnel = PlantData.style.seedbox.fresnel or 1


	PlantData.grow = PlantData.grow or {}
	PlantData.grow.time = PlantData.grow.time or 600
	PlantData.grow.water = PlantData.grow.water or 1000
	PlantData.grow.pref_lightcolor_req = PlantData.grow.pref_lightcolor_req or false
	PlantData.grow.pref_lightcolor_color = PlantData.grow.pref_lightcolor_color or color_white

	PlantData.weed = PlantData.weed or {}
	PlantData.weed.thc = PlantData.weed.thc or 50
	PlantData.weed.amount = PlantData.weed.amount or 500

	PlantData.sell = PlantData.sell or {}
	PlantData.sell.value = PlantData.sell.value or 10

	PlantData.screeneffect = PlantData.screeneffect or {}
	PlantData.screeneffect.basetexture_url = PlantData.screeneffect.basetexture_url or "vF0SWVr"
	PlantData.screeneffect.basetexture_scale = PlantData.screeneffect.basetexture_scale or 0.75
	PlantData.screeneffect.basetexture_color = PlantData.screeneffect.basetexture_color or color_white
	PlantData.screeneffect.basetexture_alpha = PlantData.screeneffect.basetexture_alpha or 1

	PlantData.screeneffect.basetexture_spin_speed = PlantData.screeneffect.basetexture_spin_speed or 45
	PlantData.screeneffect.basetexture_spin_snap = PlantData.screeneffect.basetexture_spin_snap or 0

	PlantData.screeneffect.basetexture_blink_interval = PlantData.screeneffect.basetexture_blink_interval or 0.25
	PlantData.screeneffect.basetexture_blink_min = PlantData.screeneffect.basetexture_blink_min or 0.1
	PlantData.screeneffect.basetexture_blink_max = PlantData.screeneffect.basetexture_blink_max or 0.2

	PlantData.screeneffect.basetexture_bounce_interval = PlantData.screeneffect.basetexture_bounce_interval or 0
	PlantData.screeneffect.basetexture_bounce_min = PlantData.screeneffect.basetexture_bounce_min or 1
	PlantData.screeneffect.basetexture_bounce_max = PlantData.screeneffect.basetexture_bounce_max or 1


	PlantData.screeneffect.refract_url = PlantData.screeneffect.refract_url or "7vud8Uc"
	PlantData.screeneffect.refract_scale = PlantData.screeneffect.refract_scale or 0.75
	PlantData.screeneffect.refract_blur = PlantData.screeneffect.refract_blur or 0
	PlantData.screeneffect.refract_ref = PlantData.screeneffect.refract_ref or 0.01
	PlantData.screeneffect.refract_alpha = PlantData.screeneffect.refract_alpha or 1
	PlantData.screeneffect.refract_color = PlantData.screeneffect.refract_color or color_white
	PlantData.screeneffect.refract_tint = PlantData.screeneffect.refract_tint or color_white

	PlantData.screeneffect.refract_spin_speed = PlantData.screeneffect.refract_spin_speed or 45
	PlantData.screeneffect.refract_spin_snap = PlantData.screeneffect.refract_spin_snap or 0

	PlantData.screeneffect.refract_blink_interval = PlantData.screeneffect.refract_blink_interval or 0.25
	PlantData.screeneffect.refract_blink_min = PlantData.screeneffect.refract_blink_min or 0.1
	PlantData.screeneffect.refract_blink_max = PlantData.screeneffect.refract_blink_max or 0.2

	PlantData.screeneffect.refract_bounce_interval = PlantData.screeneffect.refract_bounce_interval or 0
	PlantData.screeneffect.refract_bounce_min = PlantData.screeneffect.refract_bounce_min or 1
	PlantData.screeneffect.refract_bounce_max = PlantData.screeneffect.refract_bounce_max or 1

	PlantData.screeneffect.bloom_darken = PlantData.screeneffect.bloom_darken or 0.1
	PlantData.screeneffect.bloom_multiply = PlantData.screeneffect.bloom_multiply or 0.5
	PlantData.screeneffect.bloom_sizex = PlantData.screeneffect.bloom_sizex or 25
	PlantData.screeneffect.bloom_sizey = PlantData.screeneffect.bloom_sizey or 25
	PlantData.screeneffect.bloom_passes = PlantData.screeneffect.bloom_passes or 2
	PlantData.screeneffect.bloom_colormul = PlantData.screeneffect.bloom_colormul or 2
	PlantData.screeneffect.bloom_color = PlantData.screeneffect.bloom_color or color_white

	PlantData.screeneffect.mblur_addalpha = PlantData.screeneffect.mblur_addalpha or 0.4
	PlantData.screeneffect.mblur_drawalpha = PlantData.screeneffect.mblur_drawalpha or 0.8
	PlantData.screeneffect.mblur_delay = PlantData.screeneffect.mblur_delay or 0.01

	PlantData.screeneffect.audio_dsp = PlantData.screeneffect.audio_dsp or 0
	PlantData.screeneffect.audio_music = PlantData.screeneffect.audio_music or ""


	return PlantData
end

/*
	Randomizes the plant values of the provided data
*/
function zgo2.Plant.RandomizeData(Data)

	Data.style.scale = math.Rand(0.25,1)
	Data.style.width = math.Rand(0.75,1.5)
	Data.style.height = math.Rand(0.75,1.5)

	Data.style.stem.texture = zgo2.Plant.Stems[math.random(#zgo2.Plant.Stems)]
	Data.style.leaf01.texture = zgo2.Plant.Leafs[math.random(#zgo2.Plant.Leafs)]
	Data.style.bud.texture = zgo2.Plant.Buds[math.random(#zgo2.Plant.Buds)]
	Data.style.hair.texture = zgo2.Plant.BudHair[math.random(#zgo2.Plant.BudHair)]

	Data = zgo2.Plant.RandomizeStyleData(Data)

	return Data
end

/*
	Randomizes the plant style values of the provided data
*/
local ColorRange = 360
local SaturateMin = 0.65
local SaturateMax = 0.7
local BrightnessMin = 0.5
local BrightnessMax = 0.7
function zgo2.Plant.RandomizeStyleData(Data)

	Data.style.stem.pattern_id = math.random(#zgo2.Plant.Patterns)

	Data.style.leaf01.pattern_id = math.random(#zgo2.Plant.Patterns)

	Data.style.leaf02.pattern_id = math.random(#zgo2.Plant.Patterns)

	Data.style.bud.pattern_id = math.random(#zgo2.Plant.Patterns)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	Data.style.hair.pattern_id = math.random(#zgo2.Plant.Patterns)

	Data.style.hair.texture = zgo2.Plant.BudHair[math.random(#zgo2.Plant.BudHair)]

	zgo2.Plant.RandomizeColorData(Data)

	return Data
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

function zgo2.Plant.RandomizeColorData(Data)

	local col01 = HSVToColor(math.random(ColorRange),math.Rand(SaturateMin,SaturateMax),math.Rand(BrightnessMin,BrightnessMax))
	local col02 = HSVToColor(math.random(ColorRange),math.Rand(SaturateMin,SaturateMax),math.Rand(BrightnessMin,BrightnessMax))

	local Bud01 = HSVToColor(math.random(ColorRange),math.Rand(SaturateMin,SaturateMax),math.Rand(BrightnessMin,BrightnessMax))
	local Bud02 = HSVToColor(math.random(ColorRange),math.Rand(SaturateMin,SaturateMax),math.Rand(BrightnessMin,BrightnessMax))

	if math.random(10) > 5 then
		Bud01 = col02
	end

	local Hair01 = col01
	local Hair02 = Color(col02.r,col02.g,col02.b,150)

	Data.style.stem.color01 = col01
	Data.style.stem.color02 = col02

	Data.style.leaf01.color01 = col01
	Data.style.leaf01.color02 = col02


	Data.style.leaf02.color01 = HSVToColor(math.random(ColorRange),math.Rand(SaturateMin,SaturateMax),math.Rand(BrightnessMin,BrightnessMax))
	Data.style.leaf02.color02 = HSVToColor(math.random(ColorRange),math.Rand(SaturateMin,SaturateMax),math.Rand(BrightnessMin,BrightnessMax))


	Data.style.bud.color01 = Bud01
	Data.style.bud.color02 = Bud02

	Data.style.hair.color01 = Hair01
	Data.style.hair.color02 = Hair02

	return Data
end

/*
	Randomizes the plant screeneffect values of the provided data
*/
function zgo2.Plant.RandomizeScreeneffectData(Data)

	local _, imgid = table.Random(zclib.Imgur.CachedMaterials)

	Data.screeneffect = Data.screeneffect or {}
	Data.screeneffect.basetexture_url = imgid
	Data.screeneffect.basetexture_scale = math.Rand(0.1,1.5)
	Data.screeneffect.basetexture_color = ColorRand(false)
	Data.screeneffect.basetexture_alpha = math.Rand(0.1,1)

	Data.screeneffect.basetexture_spin_speed = math.random(-360,360)
	Data.screeneffect.basetexture_spin_snap = math.Rand(0,3)

	Data.screeneffect.basetexture_blink_interval = math.Rand(0,3)
	Data.screeneffect.basetexture_blink_min = math.Rand(0,1)
	Data.screeneffect.basetexture_blink_max = math.Rand(0.1,1)

	Data.screeneffect.basetexture_bounce_interval = math.Rand(0,3)
	Data.screeneffect.basetexture_bounce_min = math.Rand(0,15)
	Data.screeneffect.basetexture_bounce_max = math.Rand(0,15)


	Data.screeneffect.refract_url = imgid
	Data.screeneffect.refract_scale = math.Rand(0.1,1.5)
	Data.screeneffect.refract_blur = math.random(0,3)
	Data.screeneffect.refract_ref = math.Rand(0.001,0.1)
	Data.screeneffect.refract_alpha = math.Rand(0.1,1)
	Data.screeneffect.refract_color = ColorRand(false)
	Data.screeneffect.refract_tint = ColorRand(false)

	Data.screeneffect.refract_spin_speed = math.random(-360,360)
	Data.screeneffect.refract_spin_snap = math.Rand(0,3)

	Data.screeneffect.refract_blink_interval = math.Rand(0,3)
	Data.screeneffect.refract_blink_min = math.Rand(0,1)
	Data.screeneffect.refract_blink_max = math.Rand(0.1,1)

	Data.screeneffect.refract_bounce_interval = math.Rand(0,3)
	Data.screeneffect.refract_bounce_min = math.Rand(0,15)
	Data.screeneffect.refract_bounce_max = math.Rand(0,15)

	Data.screeneffect.bloom_darken = 0//math.Rand(-1,1)
	Data.screeneffect.bloom_multiply = math.Rand(0,1.5)
	Data.screeneffect.bloom_sizex = math.Rand(0,100)
	Data.screeneffect.bloom_sizey = math.Rand(0,100)
	Data.screeneffect.bloom_passes = math.random(1,10)
	Data.screeneffect.bloom_colormul = math.Rand(0,5)
	Data.screeneffect.bloom_color = ColorRand(false)

	Data.screeneffect.mblur_addalpha = math.Rand(0,50)
	Data.screeneffect.mblur_drawalpha = math.Rand(0,1)
	Data.screeneffect.mblur_delay = math.Rand(0,0.03)

	Data.screeneffect.audio_dsp = math.random(1,43)
	//PlantData.screeneffect.audio_music = PlantData.screeneffect.audio_music or ""

	return Data
end

file.CreateDir( "zgo2" )
local function LoadPlantData(data)

	// Convert any job command to job ids before loading
	data = zgo2.util.ConvertJobCommandToJobID(data)

	zgo2.config.Plants = table.Copy(data)

	// Verify the data
	for k,v in pairs(zgo2.config.Plants) do zgo2.config.Plants[k] = zgo2.Plant.VerifyData(v) end

	// Rebuild its materials
	if CLIENT then
		// Cache all the materials
		for k, v in pairs(zgo2.config.Plants) do

			// Build normal plant materials
			zgo2.Plant.RebuildMaterial(v)

			// Build dried plant materials
			zgo2.Plant.RebuildMaterial(v,nil,true)

			// Download ScreenEffect BaseTexture
			zclib.Imgur.GetMaterial(tostring(v.screeneffect.basetexture_url), function()

				// Download ScreenEffect refract texture
				zclib.Imgur.GetMaterial(tostring(v.screeneffect.refract_url), function()

					zgo2.ScreenEffect.RebuildMaterial(v)
				end)
			end)

			if v.screeneffect.audio_music and v.screeneffect.audio_music ~= "" then
				zgo2.ScreenEffect.SetMusic(v,v.screeneffect.audio_music)
			end
		end
	end

	hook.Run("zgo2_OnPlantConfigLoaded")
end

timer.Simple(0, function()
	zclib.Data.Setup("zgo2_plant_config", "[Zero´s GrowOP - 2]", "zgo2/config_plant.txt", function() return zgo2.config.Plants end, function(data)

		// OnLoaded
		LoadPlantData(data)

		// Perform the activity chgeck for spliced plant configs and remove the inactive ones
		if SERVER then zgo2.Plant.InitActivity() end

	end, function()
		// OnSend
	end, function(data)
		// OnReceived
		LoadPlantData(data)
	end, function(list)
		//OnIDListRebuild
		zgo2.config.Plants_ListID = table.Copy(list)
	end,function(data)
		// OnPreSave

		// Convert any job id to its job command before saving
		data = zgo2.util.ConvertJobIDToCommand(data)

		return data
	end)
end)

if SERVER then
	concommand.Add("zgo2_plant_factory_reset", function(ply, cmd, args)
		if zclib.Player.IsAdmin(ply) then

			zgo2.util.ConfirmAction(ply,function()

				// Delete config data
				zclib.Data.Remove(ply,"zgo2_plant_config")

				// Delete the spliced config plant activity
				zgo2.Plant.DeleteActivity()

				// Reload default config file
				include("sh_zgo2_config_plant.lua")

				// Update all clients
				zclib.Data.UpdateConfig("zgo2_plant_config")

				zclib.Notify(ply, "Plant config reset, restart server to have full effect.", 0)

				// Tell all clients to remove their thumbnails
				zclib.Snapshoter.Delete("zgo2")
			end)
		end
	end)
end

/////////////////////////////////////////////////////////////////////////////////////////

/*
	Return true if the plant is inside a grow tent
*/
function zgo2.Plant.InsideTent(Plant)
	local Pot = Plant:GetParent()

	if IsValid(Pot) then
		local tent = Pot:GetParent()
		if IsValid(tent) and tent:GetClass() == "zgo2_tent" then return tent end
	end

	return false
end

/*
	Returns the plant model according to its mesh id
*/
function zgo2.Plant.GetMesh(PlantData)
	if not PlantData then return "models/zerochain/props_growop2/zgo2_plant01.mdl" end
	if not PlantData.style.mesh then PlantData.style.mesh = 1 end
	return zgo2.Plant.Shapes[PlantData.style.mesh]
end

/*
	Returns the Width and Height of a plant config
*/
function zgo2.Plant.GetSize(PlantData)
	if not PlantData then return 1, 1 end
	return PlantData.style.width, PlantData.style.height
end

/*
	Returns the scale of a plant based on size
*/
function zgo2.Plant.GetScale(PlantData)
	local width, height = zgo2.Plant.GetSize(PlantData)
	return ((width + height) / 2) * PlantData.style.scale
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Returns the total size a plant can grow according to its config and its current surounding (GrowBox)
*/
function zgo2.Plant.GetFinalSize(Plant,PlantData)
	local width, height = zgo2.Plant.GetSize(PlantData)
	local Tent = zgo2.Plant.InsideTent(Plant)
	if Tent then
		local AllowedHeight = zgo2.Tent.GetHeight(Tent) * 0.45
		height = math.Clamp((1 / (80 * height  * PlantData.style.scale)) * AllowedHeight,0,1)
		width = math.Clamp((1 / (50 * width  * PlantData.style.scale)) * 50,0,1)
	end
	return width , height
end

/*
	Returns if the plant has water
*/
function zgo2.Plant.HasWater(Plant,Amount)
	return Plant:GetParent():GetWater() >= (Amount or 0)
end

/*
	Returns the grow time
*/
function zgo2.Plant.GetGrowTime(UniqueID,Plant)
    local dat = zgo2.Plant.GetData(UniqueID)
	if not dat then return 60 end
	local time = dat.grow.time or 60

	if IsValid(Plant) then
		local Pot = Plant:GetParent()
		if IsValid(Pot) and Pot:GetClass() == "zgo2_pot" then
			local PotData = zgo2.Pot.GetData(Pot:GetPotID())
			if PotData then
				time = time / PotData.boost_time
			end
		end
	end

	return math.Round(time)
end

/*
	Returns the grow time
*/
function zgo2.Plant.GetWeedAmount(UniqueID)
	local PlantData = zgo2.Plant.GetData(UniqueID)

	return PlantData.weed.amount
end

/*
	Returns the requiered water amount
*/
function zgo2.Plant.GetWaterNeed(UniqueID)
    local dat = zgo2.Plant.GetData(UniqueID)
	return dat.grow.water or 60
end

/*
	Returns if the plant is harvest ready
*/
function zgo2.Plant.HarvestReady(Plant)
	return Plant:GetGrowProgress() >= zgo2.Plant.GetGrowTime(Plant:GetPlantID(),Plant)
end

/*
	Returns the plant name
*/
function zgo2.Plant.GetName(UniqueID)
    local dat = zgo2.Plant.GetData(UniqueID)
	if not dat then return "Unknown" end
	return dat.name or "Unknown"
end

/*
	Returns the plants main color
*/
function zgo2.Plant.GetColor(UniqueID)
    local dat = zgo2.Plant.GetData(UniqueID)
	if not dat then return color_white end
	return dat.style.bud.color01 or color_white
end

/*
	Returns the plant weed sell value
*/
function zgo2.Plant.GetSellValue(UniqueID)
    local dat = zgo2.Plant.GetData(UniqueID)

	return (dat.sell.value or 0) * zgo2.config.WeedPriceMultiplicator
end

/*
	Returns the money value of the plant if grown perfectly
*/
function zgo2.Plant.GetTotalMoney(UniqueID)
	local money = 0
    local dat = zgo2.Plant.GetData(UniqueID)

	if dat and dat.weed and dat.weed.amount then
		money = dat.weed.amount * zgo2.Plant.GetSellValue(UniqueID)
	end

	return money
end

/*
	Returns the time a spliced plant config is allowed to be inactive
*/
function zgo2.Plant.GetLifeTime(UniqueID)
	local dat = zgo2.Plant.GetData(UniqueID)
	if not dat then return 0 end
	if not dat.creator_rank then return 0 end
	local lifetime = zgo2.config.Splicer.LifeTime[dat.creator_rank] or zgo2.config.Splicer.LifeTime["default"]
	if not lifetime then lifetime = 86400 end
	return lifetime
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/plant/sh_plant_activity.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

/*

	Updates the players about activity change

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

if SERVER then
	util.AddNetworkString("zgo2.Plant.UpdateActivity")

	function zgo2.Plant.SendActivityList(ply)
		net.Start("zgo2.Plant.UpdateActivity")
		net.WriteUInt(table.Count(zgo2.config.Plants), 32)

		for k, v in pairs(zgo2.config.Plants) do
			net.WriteUInt(k, 10)
			net.WriteUInt(v.Activity or 0, 32)
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

		net.Send(ply)
	end

	net.Receive("zgo2.Plant.UpdateActivity", function(len,ply)
		zclib.Debug_Net("zgo2.Plant.UpdateActivity", len)
	    if zclib.Player.Timeout(nil,ply) == true then return end
		if not zclib.Player.IsAdmin(ply) then return end
		zgo2.Plant.SendActivityList(ply)
	end)
else
	function zgo2.Plant.RequestActivityList()
		net.Start("zgo2.Plant.UpdateActivity")
		net.SendToServer()
	end

	net.Receive("zgo2.Plant.UpdateActivity", function(len, ply)
		zclib.Debug_Net("zgo2.Plant.UpdateActivity", len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		for i = 1, net.ReadUInt(32) do
			zgo2.config.Plants[ net.ReadUInt(10) ].Activity = net.ReadUInt(32) or 0
		end
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/plant/sh_plant_material.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}

zgo2.Plant.Patterns = {}
local function AddPattern(data) table.insert(zgo2.Plant.Patterns,data) end

AddPattern({name = zgo2.language[ "Gradient" ],top = Material("zerochain/zgo2/pattern/gradient.png","ignorez smooth"),bottom = Material("zerochain/zgo2/pattern/gradient_inverted.png","ignorez smooth noclamp")})
AddPattern({name = zgo2.language[ "Dots" ],top = Material("zerochain/zgo2/pattern/dots.png","ignorez smooth"),bottom = Material("zerochain/zgo2/pattern/dots_inverted.png","ignorez smooth noclamp"),})
AddPattern({name = zgo2.language[ "ZickZack" ],top =  Material("zerochain/zgo2/pattern/zickzack.png","ignorez smooth"),bottom = Material("zerochain/zgo2/pattern/zickzack_inverted.png","ignorez smooth noclamp"),})
AddPattern({name = zgo2.language[ "Sphere" ],top = Material("zerochain/zgo2/pattern/sphere.png","ignorez smooth"),bottom = Material("zerochain/zgo2/pattern/sphere_inverted.png","ignorez smooth noclamp"),})
AddPattern({name = zgo2.language[ "Polygon" ],top = Material("zerochain/zgo2/pattern/polygon.png","ignorez smooth"),bottom = Material("zerochain/zgo2/pattern/polygon_inverted.png","ignorez smooth noclamp"),})
AddPattern({name = zgo2.language[ "Pyramid" ],top = Material("zerochain/zgo2/pattern/pyramid.png","ignorez smooth"),bottom = Material("zerochain/zgo2/pattern/pyramid_inverted.png","ignorez smooth noclamp"),})
AddPattern({name = zgo2.language[ "Star" ],top = Material("zerochain/zgo2/pattern/star.png","ignorez smooth"),bottom = Material("zerochain/zgo2/pattern/star_inverted.png","ignorez smooth noclamp"),})
AddPattern({name = zgo2.language[ "Stripes" ],top = Material("zerochain/zgo2/pattern/stripes.png","ignorez smooth"),bottom = Material("zerochain/zgo2/pattern/stripes_inverted.png","ignorez smooth noclamp"),})
AddPattern({name = zgo2.language[ "Weave" ],top = Material("zerochain/zgo2/pattern/weave.png","ignorez smooth"),bottom = Material("zerochain/zgo2/pattern/weave_inverted.png","ignorez smooth noclamp"),})
AddPattern({name = "Random",top = Material("zerochain/zgo2/pattern/bud.png","ignorez smooth"),bottom = Material("zerochain/zgo2/pattern/bud_inverted.png","ignorez smooth noclamp"),})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd

zgo2.Plant.Stems = {}
local function AddStem(texture) table.insert(zgo2.Plant.Stems,texture) end
AddStem("zerochain/zgo2/plant/stem/zgo2_stem01")
AddStem("zerochain/zgo2/plant/stem/zgo2_stem02")
AddStem("zerochain/zgo2/plant/stem/zgo2_stem03")
AddStem("zerochain/zgo2/plant/stem/zgo2_stem04")

zgo2.Plant.Leafs = {}
local function AddLeaf(texture) table.insert(zgo2.Plant.Leafs,texture) end
AddLeaf("zerochain/zgo2/plant/leaf/zgo2_leaf01")
AddLeaf("zerochain/zgo2/plant/leaf/zgo2_leaf02")
AddLeaf("zerochain/zgo2/plant/leaf/zgo2_leaf03")
AddLeaf("zerochain/zgo2/plant/leaf/zgo2_leaf04")
AddLeaf("zerochain/zgo2/plant/leaf/zgo2_leaf05")
AddLeaf("zerochain/zgo2/plant/leaf/zgo2_leaf06")
AddLeaf("zerochain/zgo2/plant/leaf/zgo2_leaf07")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

zgo2.Plant.Buds = {}
local function AddBud(texture) table.insert(zgo2.Plant.Buds,texture) end
AddBud("zerochain/zgo2/plant/bud/zgo2_bud01")
AddBud("zerochain/zgo2/plant/bud/zgo2_bud02")
AddBud("zerochain/zgo2/plant/bud/zgo2_bud03")

zgo2.Plant.BudHair = {}
local function AddBudHair(texture) table.insert(zgo2.Plant.BudHair,texture) end
AddBudHair("zerochain/zgo2/plant/hair/zgo2_hair")
AddBudHair("zerochain/zgo2/plant/hair/zgo2_hair01")
AddBudHair("zerochain/zgo2/plant/hair/zgo2_hair02")
AddBudHair("zerochain/zgo2/plant/hair/zgo2_hair03")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b


/*

	Small system to force update the plants material if requested by the SERVER

*/
if SERVER then
	util.AddNetworkString("zgo2.Plant.UpdateMaterial")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	function zgo2.Plant.UpdateMaterial(Plant)
		net.Start("zgo2.Plant.UpdateMaterial", true)
		net.WriteEntity(Plant)
		net.Broadcast()
	end
else
	net.Receive("zgo2.Plant.UpdateMaterial", function(len)
		zclib.Debug_Net("zgo2.Plant.UpdateMaterial", len)
		local Plant = net.ReadEntity()
		if not IsValid(Plant) then return end
		if not Plant:IsValid() then return end
		Plant.UpdatedPlant_material = nil
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/plant/sh_plant_model.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}

/*

	Setsup all the diffrent plant shapes
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

*/
zgo2.Plant.Shapes = {}
local function AddPlantShape(data) return table.insert(zgo2.Plant.Shapes,data) end
AddPlantShape("models/zerochain/props_growop2/zgo2_plant01.mdl")
AddPlantShape("models/zerochain/props_growop2/zgo2_plant02.mdl")
AddPlantShape("models/zerochain/props_growop2/zgo2_plant03.mdl")
AddPlantShape("models/zerochain/props_growop2/zgo2_plant04.mdl")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

	Small system to force update the plants model if requested by the SERVER

*/
if SERVER then
	util.AddNetworkString("zgo2.Plant.UpdateModel")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	function zgo2.Plant.UpdateModel(Plant)
		net.Start("zgo2.Plant.UpdateModel", true)
		net.WriteEntity(Plant)
		net.Broadcast()
	end
else
	net.Receive("zgo2.Plant.UpdateModel", function(len)
		zclib.Debug_Net("zgo2.Plant.UpdateModel", len)
		local Plant = net.ReadEntity()
		if not IsValid(Plant) then return end
		if not Plant:IsValid() then return end
		zgo2.Plant.UpdateModel(Plant)
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/pot/cl_pot.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Pot = zgo2.Pot or {}
zgo2.Pot.List = zgo2.Pot.List or {}

/*
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	The player can grow plants in pots if the bot has soil in it

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

function zgo2.Pot.Initialize(Pot)
	timer.Simple(0.5,function()
		if not IsValid(Pot) then return end
		Pot.m_Initialized = true
		Pot.UpdateMaterials = nil
	end)
end

local ang = Angle(180, 90, -90)
local function DrawWarning(icon,color,txt)
	draw.RoundedBox(15, -150,65, 300, 300, zclib.colors["black_a200"])

	surface.SetDrawColor(color)
	surface.SetMaterial(zclib.Materials.Get(icon))
	surface.DrawTexturedRectRotated(0, 190, 250, 250, 0)

	draw.RoundedBox(15, -150,305, 300, 60, zclib.colors["black_a200"])
	draw.SimpleText(txt, zclib.GetFont("zclib_world_font_mediumsmall"), 0,  335,  zclib.colors["red01"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function zgo2.Pot.DrawStatus(Pot,plant)
	local plant_id = plant:GetPlantID()
	local PlantData = zgo2.Plant.GetData(plant_id)
	if PlantData then
		draw.RoundedBox(10, -150,0, 300, 60, zclib.colors["ui00"])
		draw.SimpleText(PlantData.name, zclib.GetFont("zclib_world_font_mediumsmall"), 0,  30,  zclib.colors["text01"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		if zgo2.Plant.HarvestReady(plant) then

			draw.RoundedBox(15, -150,140, 300, 60, zclib.colors["green01"])
			draw.RoundedBox(15, -150,140, 300, 60, zclib.colors["black_a100"])
			draw.SimpleText(zgo2.language[ "Harvest Ready" ], zclib.GetFont("zclib_world_font_mediumsmall"), 0,  170,  color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)


			// This is the time our plant stayed in the HarvestReady State
			local ExtraTime = CurTime() - plant:GetGrowCompletedTime()

			// Calculate how much more thc the weed will get because of longer grow time
			local thc_boost = zgo2.config.Plant.thc_bonus_boost or 10
			local thc_time = zgo2.config.Plant.thc_bonus_time or 300
			local ExtraTHC = math.Clamp((thc_boost / thc_time) * ExtraTime, 0, thc_boost)

			draw.RoundedBox(15, -150,70, 300, 60, zclib.colors["yellow01"])
			draw.RoundedBox(15, -150,70, 300, 60, zclib.colors["black_a100"])
			draw.SimpleText("THC: " .. PlantData.weed.thc + math.Round(ExtraTHC) .. "%", zclib.GetFont("zclib_world_font_medium"), 0, 100, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			local water_limit = zgo2.Pot.GetWaterLimit(Pot)
			local water_stored = Pot:GetWater()
			zgo2.util.DrawBar(300, 60, zclib.Materials.Get("zgo2_icon_water"), zclib.colors[ "blue02" ], 0, 210, (1 / water_limit) * water_stored)
			draw.SimpleText(water_limit .. "/" .. water_stored, zclib.GetFont("zclib_world_font_medium"), 0, 240, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else

			// Does the plant have enough light?
			if plant:GetLightLevel() == 0 then
				DrawWarning("zgo2_icon_light",zclib.colors["red01"],zgo2.language[ "Missing Light!" ])
				return
			end

			// Does the plant have the correct light color?
			if plant:GetLightLevel() == 3 then
				DrawWarning("zgo2_icon_light",PlantData.grow.pref_lightcolor_color,zgo2.language[ "Wrong Color!" ])
				return
			end

			// Is the plant overheated?
			if plant:GetLightLevel() == 2 then
				DrawWarning("icon_hot",zclib.colors["red01"],zgo2.language[ "Overheat!" ])
				return
			end

			// Is the plant to close to other plants?
			if Pot:GetIsCramped() then
				DrawWarning("zgo2_pot_proximity",zclib.colors["red01"],zgo2.language[ "Is cramped!" ])
				return
			end

			// Does the plant have enough water?
			local needWater = zgo2.Plant.GetWaterNeed(plant_id)
			needWater = needWater / zgo2.Plant.GetGrowTime(plant_id,plant)
			if Pot:GetWater() < needWater then
				DrawWarning("zgo2_icon_water",zclib.colors["red01"],zgo2.language[ "Missing Water!" ])
				return
			end

			zgo2.util.DrawBar(300,60,zclib.Materials.Get("zgo2_icon_weed"), zclib.colors[ "green01" ],0, 70, (1 / zgo2.Plant.GetGrowTime(plant_id,plant)) * plant:GetGrowProgress())
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

			local water_limit = zgo2.Pot.GetWaterLimit(Pot)
			local water_stored = Pot:GetWater()
			zgo2.util.DrawBar(300, 60, zclib.Materials.Get("zgo2_icon_water"), zclib.colors[ "blue02" ], 0, 140, (1 / water_limit) * water_stored)
			draw.SimpleText(water_limit .. "/" .. water_stored, zclib.GetFont("zclib_world_font_medium"), 0, 170, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

function zgo2.Pot.OnDraw(Pot)

	//if not Pot.m_Initialized then return end
	Pot:DrawModel()

	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Pot:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end
	if not Pot.m_Initialized then return end
	if not LocalPlayer().zgo2_Initialized then return end

	local scale = Pot:GetModelScale()
	local min,max = Pot:GetRenderBounds()

	// SUNSET PERF 22/12/2026 : un panneau 3D2D est invisible de dos, inutile de le dessiner
	local vPos, aPan = Pot:LocalToWorld(Vector(-max.y, 0, 15.5 * scale)), Pot:LocalToWorldAngles(ang)
	if (EyePos() - vPos):Dot(aPan:Up()) <= 0 then return end

	cam.Start3D2D(vPos, aPan, 0.03)
		local plant = Pot:GetPlant()
		if IsValid(plant) then
			zgo2.Pot.DrawStatus(Pot,plant)
		else
			local water_limit = zgo2.Pot.GetWaterLimit(Pot)
			local water_stored = Pot:GetWater()
			zgo2.util.DrawBar(300, 60, zclib.Materials.Get("zgo2_icon_water"), zclib.colors[ "blue02" ], 0, 140, (1 / water_limit) * water_stored)
			draw.SimpleText(water_limit .. "/" .. water_stored, zclib.GetFont("zclib_world_font_medium"), 0, 170, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	cam.End3D2D()
end

function zgo2.Pot.Think(Pot)
	if not Pot.m_Initialized then return end
	if not LocalPlayer().zgo2_Initialized then return end

	if not zgo2.Pot.List[Pot] then
		zgo2.Pot.List[Pot] = true
	end

	// If the weed inside the bong changes then we need to update the weed material again
	if Pot:GetPotID() ~= Pot.LastPotID then
		Pot.LastPotID = Pot:GetPotID()
		Pot.UpdateMaterials = nil
	end
end

-- SUNSET PERF 29/10/2026 : capture du 28/10 (~90 joueurs) : zgo2_pot_draw 218 Ko/s.
-- zclib.util.IsInsideViewCone cree 5 Vector par appel, plus EyePos/EyeAngles a chaque pot.
-- Meme calcul ici avec les memes operations du moteur (Set/Sub/Dot/Mul/Length, en float) sur des
-- Vector reutilises, et l'oeil lu une fois par image (il ne bouge pas pendant la boucle).
local vConeA, vConeB = Vector(), Vector()
local function InsideViewCone(pos, eyepos, dir, view_distance, cone_rad)
	vConeA:Set(pos)
	vConeA:Sub(eyepos)
	local cone_dist = vConeA:Dot(dir)
	local cone_radius = (cone_dist / view_distance) * cone_rad
	vConeB:Set(dir)
	vConeB:Mul(cone_dist)
	vConeA:Sub(vConeB)
	return vConeA:Length() < cone_radius
end

-- SUNSET PERF 22/12/2026 : 10 passages par seconde au lieu d'un par image (ne fait que poser une texture)
local fNextScan = 0
function zgo2.Pot.PreDraw()
	local fNow = RealTime()
	if fNow < fNextScan then return end
	if not LocalPlayer().zgo2_Initialized then return end
	fNextScan = fNow + 0.1
	local vEye, vDir
    for ent,_ in pairs(zgo2.Pot.List) do
        if not IsValid(ent) then
			-- SUNSET PERF 24/09/2026 : retire les pots supprimes (la liste n'etait jamais videe)
			zgo2.Pot.List[ent] = nil
			continue
		end

		-- SUNSET PERF 22/12/2026 : pot hors PVS garde dans la liste. Retire puis relance (24/09 et 29/10), son Think le
		-- remettait dans la liste dans la meme image : ~12 Think par image pour rien.
		if ent:IsDormant() then
			ent.UpdateMaterials = nil
			continue
		end

		if not ent.m_Initialized then continue end

		-- SUNSET PERF 29/10/2026 : suivi du PotID fait ici a chaque image (avant : zgo2.Pot.Think, juste avant dans la meme image)
		if ent:GetPotID() ~= ent.LastPotID then
			ent.LastPotID = ent:GetPotID()
			ent.UpdateMaterials = nil
		end

        // If we cant see the Plant then skip
		if not vEye then vEye, vDir = EyePos(), EyeAngles():Forward() end
        if InsideViewCone(ent:GetPos(),vEye,vDir,1000,2000) == false then
			ent.UpdateMaterials = nil
            continue
        end

		if ent.UpdateMaterials then continue end
		ent.UpdateMaterials = true

		local PotData = zgo2.Pot.GetData(ent:GetPotID())
		if not PotData then continue end

		// Rebuild material to be save
		-- SUNSET PERF 22/12/2026 : une regeneration par type de pot et par 30 s au plus (zgo2/util/sh_util.lua)
		if zgo2.util.NeedMaterialBuild(PotData) then
			zgo2.util.MaterialBuilt(PotData, PotData.style.url)
			zgo2.Pot.RebuildMaterial(PotData)
		end

		// Update world model texture
		zgo2.Pot.ApplyMaterial(ent,PotData)
    end
end
zclib.Hook.Remove("PreDrawHUD", "zgo2_pot_draw")
zclib.Hook.Add("PreDrawHUD", "zgo2_pot_draw", function() zgo2.Pot.PreDraw() end)
]=])
A("addons/gms_zero_weed/lua/","zgo2/pot/cl_pot_editor_vgui.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

if SERVER then return end
zgo2 = zgo2 or {}
zgo2.Pot = zgo2.Pot or {}
zgo2.Pot.Editor = zgo2.Pot.Editor or {}

concommand.Add("zgo2_pot_editor", function(ply, cmd, args)
    if zclib.Player.IsAdmin(ply) then
		zgo2.Pot.Editor.MainMenu()
	end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

// Stores the pot data we are currently working on
local PotData

// If we edit a existing config then this is the id we overwrite after saving
local OverwriteID

// The model of the pot
local PotEntity

local function UpdateMaterial()
	zclib.Timer.Remove("zgo2_editor_preview_update")
	zclib.Timer.Create("zgo2_editor_preview_update", 0.3, 1, function()

		zgo2.Pot.RebuildMaterial(PotData,true)

		if not IsValid(PotEntity) then return end

		zgo2.Pot.ApplyMaterial(PotEntity,PotData,true)
	end)
end

/*
    Opens the Pot selection menu
*/
function zgo2.Pot.Editor.MainMenu()

    zclib.vgui.Page(zgo2.language[ "Pot Selection" ], function(main, top)
        main:SetSize(1200 * zclib.wM, 1000 * zclib.hM)

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
            main:Close()
        end,function() return false end,zgo2.language[ "Close" ])

        local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

        local SelectedID = -1
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

        local function InvalidPot() return not zgo2.Pot.GetData(SelectedID) end

        // Only admins can edit the skins
        if zclib.Player.IsAdmin(LocalPlayer()) then

            zgo2.vgui.ImageButton(top, zclib.Materials.Get("delete"), zclib.colors["red01"], function()
                if SelectedID and zgo2.Pot.GetData(SelectedID) then

                    zgo2.vgui.ConfirmationWindow(zgo2.language[ "confirm_delete" ],function()
                        zgo2.config.Pots[SelectedID] = nil
                        SelectedID = nil

						// Update the config on the SERVER
					    zclib.Data.UpdateConfig("zgo2_pot_config")

                        zgo2.vgui.Wait(zgo2.language[ "Pot Editor" ],function()
							zgo2.Pot.Editor.MainMenu()
						end)
                    end)
                end
            end, function() return InvalidPot() end, zgo2.language[ "Delete" ])

            zgo2.vgui.ImageButton(top, zclib.Materials.Get("edit"), zclib.colors["orange01"], function()
                if SelectedID and zgo2.Pot.GetData(SelectedID) then

					local FoundPotData = zgo2.Pot.GetData(SelectedID)
					PotData = table.Copy(FoundPotData)
					PotData = zgo2.Pot.VerifyData(PotData)

					zgo2.Pot.RebuildMaterial(PotData,true)

					OverwriteID = SelectedID

                    zgo2.Pot.Editor.Start()
                end
            end,function() return InvalidPot() end,zgo2.language[ "Edit" ])

            zgo2.vgui.ImageButton(top, zclib.Materials.Get("duplicate"), zclib.colors["blue02"], function()
                if SelectedID and zgo2.Pot.GetData(SelectedID) then

                    zgo2.vgui.ConfirmationWindow(zgo2.language[ "confirm_duplicate" ],function()
						// Copy data
                        local m_PotData = table.Copy(zgo2.Pot.GetData(SelectedID))

						// Generate new id
                        m_PotData.uniqueid = zclib.util.GenerateUniqueID("xxxxxxxxxx")

						m_PotData.name = m_PotData.name .. " Copy"

						zgo2.config.Pots_ListID[m_PotData.uniqueid] = table.insert(zgo2.config.Pots,m_PotData)

						// Update the config on the SERVER
					    zclib.Data.UpdateConfig("zgo2_pot_config")

                        // NOTE We need to build the material before the snapshoter is gonna use it in the next frame to render the thumbnail
                        // Its something about the Imgur material not being present in the current frame

						// Build every single part of the pots material
						zgo2.Pot.RebuildMaterial(m_PotData,true)

						zgo2.vgui.Wait(zgo2.language[ "Pot Editor" ],function()
							zgo2.Pot.Editor.MainMenu()
						end)
                    end)
                end
            end,function() return InvalidPot() end,zgo2.language[ "Duplicate" ])

			zgo2.vgui.ImageButton(top, zclib.Materials.Get("clipboard"), zclib.colors[ "blue02" ], function()
				if SelectedID and zgo2.Pot.GetData(SelectedID) then
					// Copys/Formats the select pots data to the clipboard
					local dat = zgo2.Pot.GetData(SelectedID)
					if dat == nil then return end

					// Convert any job ids to job commands
					dat = zgo2.util.ConvertJobIDToCommand(dat)

					SetClipboardText(zgo2.Editor.BuildClipboard(dat,"AddPot"))

					zclib.vgui.Notify(zgo2.language[ "ClipboardNotify" ], NOTIFY_GENERIC)
				end
			end, function() return InvalidPot() end,  zgo2.language[ "ClipboardTooltip" ] )


            zgo2.vgui.ImageButton(top, zclib.Materials.Get("plus"), zclib.colors["green01"], function()

				PotData = {}
				PotData.uniqueid = zclib.util.GenerateUniqueID("xxxxxxxxxx")
		        PotData = zgo2.Pot.VerifyData(PotData)
				OverwriteID = nil

				zgo2.Pot.RebuildMaterial(PotData,true)

				zgo2.vgui.Wait(zgo2.language[ "Pot Editor" ],function()
					zgo2.Pot.Editor.Start()
				end)
            end,function() return false end,zgo2.language[ "Create" ])

            local seperator = zclib.vgui.AddSeperator(top)
            seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
            seperator:Dock(RIGHT)
            seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
        end

        local Machines_content = vgui.Create("DPanel", main)
        Machines_content:SetSize(1000 * zclib.wM, 1000 * zclib.hM)
        Machines_content:Dock(FILL)
        Machines_content:DockMargin(50 * zclib.wM, 5 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
        Machines_content.Paint = function(s, w, h)
            draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"])
            draw.RoundedBox(5, w - 15 * zclib.wM, 0, 15 * zclib.wM, h, zclib.colors["black_a50"])
        end

        local list,scroll = zclib.vgui.List(Machines_content)
        scroll:DockMargin(10 * zclib.wM,0 * zclib.hM,0 * zclib.wM,0 * zclib.hM)
        list:DockMargin(0 * zclib.wM,10 * zclib.hM,0 * zclib.wM,0 * zclib.hM)
        list:SetSpaceY( 10 * zclib.hM)
        list:SetSpaceX( 10 * zclib.wM)

		for k, v in pairs(zgo2.config.Pots) do
			zgo2.vgui.PotPanel(list, 205, k, v, function() return SelectedID == k end, function(id)
				SelectedID = id
			end,false)
		end
    end)
end

/*
    Opens the Pot editor
*/
local WindowMode = true
function zgo2.Pot.Editor.Start()
    zclib.vgui.Page(zgo2.language[ "Pot Editor" ], function(main, top)

		if WindowMode then
			main:SetSize(1200 * zclib.wM, 1000 * zclib.hM)
			main:SetDraggable(true)
		else
			main:SetSize(ScrW(), ScrH())
			main:SetDraggable(false)
		end
		main:Center()

		local Randomizing = false

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("close"), zclib.colors["red01"], function()
            main:Close()
        end,function() return false end,zgo2.language["Close"])


		local windowButton = zgo2.vgui.ImageButton(top, zclib.Materials.Get("fullscreen"), zclib.colors[ "orange01" ], function(s)
			WindowMode = not WindowMode

			if WindowMode then
				main:SetSize(1200 * zclib.wM, 1000 * zclib.hM)
				main:SetDraggable(true)
			else
				main:SetSize(ScrW(), ScrH())
				main:SetDraggable(false)
			end

			main:Center()
			s.IconImage = WindowMode and zclib.Materials.Get("fullscreen") or zclib.Materials.Get("minimize")
		end, function() return false end)
		windowButton.IconImage = WindowMode and zclib.Materials.Get("fullscreen") or zclib.Materials.Get("minimize")

        local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

        zgo2.vgui.ImageButton(top, zclib.Materials.Get("save"), zclib.colors["green01"], function()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

            if OverwriteID then
                // Overwrite existing one
                zgo2.config.Pots[OverwriteID] = table.Copy(PotData)

				// Send out net Message to all Clients to remove this file so it gets rebuild
				zclib.Snapshoter.Delete("zgo2/pot_" .. PotData.uniqueid,true)
            else
                // Create new
				zgo2.config.Pots_ListID[PotData.uniqueid] = table.insert(zgo2.config.Pots,PotData)
            end

			// Update the config on the SERVER
			zclib.Data.UpdateConfig("zgo2_pot_config")

            // NOTE We need to build the material before the snapshoter is gonna use it in the next frame to render the thumbnail
            // Its something about the Imgur material not being present in the current frame

			// Rebuild material
			zgo2.Pot.RebuildMaterial(PotData)

			// Back to the main menu
			zgo2.vgui.Wait(zgo2.language[ "Pot Editor" ],function()
				//main:Close()
				zgo2.Pot.Editor.MainMenu()
			end)
        end,function() return false end, zgo2.language["Save"])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

		local seperator = zclib.vgui.AddSeperator(top)
        seperator:SetSize(5 * zclib.wM, 50 * zclib.hM)
        seperator:Dock(RIGHT)
        seperator:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)

		///////////////////////////////////////////////
		local RandomizeStart
		local RandomizeDur = 0
		zgo2.vgui.ImageButton(top, zclib.Materials.Get("random_style"), zclib.colors["orange01"], function()

			// Randomize data
			PotData = zgo2.Pot.RandomizeData(PotData)

			// Update model
			UpdateMaterial()

			zgo2.Editor.UpdateControlls()
		end,function() return false end, zgo2.language[ "Randomize Style" ])
		///////////////////////////////////////////////

        local PageContent = vgui.Create("DPanel", main)
        PageContent:SetSize(1000 * zclib.wM, 800 * zclib.hM)
        PageContent:Dock(FILL)
        PageContent:DockMargin(50 * zclib.wM, 5 * zclib.hM, 50 * zclib.wM, 0 * zclib.hM)
        PageContent.Paint = function(s, w, h)
            draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"])
        end

		local PreviewContent = vgui.Create("DPanel", PageContent)
		PreviewContent:Dock(FILL)
		PreviewContent:DockMargin(10 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		PreviewContent.Paint = function(s, w, h)
			draw.RoundedBox(5, 0, 0, w, h, zclib.colors["white_a15"])
		end

		///////////////////////////////////////////////
		local OptionsPnl = vgui.Create("DPanel", PageContent)
        OptionsPnl:SetSize(410 * zclib.wM, 800 * zclib.hM)
        OptionsPnl:Dock(LEFT)
        OptionsPnl:DockPadding(10 * zclib.wM, 10 * zclib.hM, 10 * zclib.wM, 10 * zclib.hM)
        OptionsPnl:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
        OptionsPnl.Paint = function(s, w, h) draw.RoundedBox(5, 0, 0, w, h, zclib.colors["black_a50"]) end

		local OptionsContainer = vgui.Create("DPanel", OptionsPnl)
		OptionsContainer:DockMargin(0 * zclib.wM, 0 * zclib.hM, 0 * zclib.wM, 0 * zclib.hM)
		OptionsContainer:SetSize(410 * zclib.wM, 800 * zclib.hM)
		OptionsContainer:Dock(FILL)
		OptionsContainer.Paint = function(s, w, h) end

		local Options
		local function RebuildOptions(content)
			if IsValid(Options) then Options:Remove() end

	        Options = vgui.Create("DCategoryList", OptionsContainer)
	        Options:SetSize(300 * zclib.wM, 200 * zclib.hM)
	        Options:DockPadding(0, 0 * zclib.hM, 0, 0 * zclib.hM)
	        Options:Dock(FILL)
	        Options.Paint = function(s, w, h) end
	        local sbar = Options:GetVBar()
	    	sbar:SetHideButtons(true)
	    	function sbar:Paint(w, h) draw.RoundedBox(5, w * 0.1, 0, w * 0.8, h, zclib.colors["black_a50"]) end
	    	function sbar.btnUp:Paint(w, h) end
	    	function sbar.btnDown:Paint(w, h) end
	        function sbar.btnGrip:Paint(w, h) draw.RoundedBox(5, w * 0.1, 0, w * 0.8, h, zclib.colors["text01"]) end

			pcall(content,Options)
		end
		///////////////////////////////////////////////
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		local PotType = zgo2.Pot.Types[PotData.type]

		// Creates either a 3d or 2d preview
		local preview
		local function BuildPreview()
			if IsValid(preview) then preview:Remove() end

			preview = zclib.vgui.DAdjustableModelPanel({model = PotType.mdl})
			preview:OnMouseWheeled( 0 )
			preview:SetParent(PreviewContent)
			preview:Dock(FILL)

			preview:SetDirectionalLight(BOX_TOP, color_white)
			preview:SetDirectionalLight(BOX_FRONT, color_white)
			preview:SetDirectionalLight(BOX_BACK, color_white)
			preview:SetDirectionalLight(BOX_LEFT, color_black)
			preview:SetDirectionalLight(BOX_RIGHT, color_white)

			preview:OnMousePressed( MOUSE_LEFT )
			timer.Simple(0.15,function() if IsValid(preview) then preview:OnMouseReleased( MOUSE_LEFT ) end end)

			PotEntity = preview.Entity
			PotEntity.IsEditor = true

			local function SimpleTextBox(txt, color, font, x, y)
				local txtWidth, txtHeight = zclib.util.GetTextSize(txt, font)
				txtWidth = txtWidth + 20 * zclib.wM
				txtHeight = txtHeight + 5 * zclib.hM
				draw.RoundedBox(5, x - 10 * zclib.wM, y, txtWidth, txtHeight, zclib.colors["black_a100"])
				draw.SimpleText(txt, font, x, y + 3 * zclib.hM, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			end

			function preview:PreDrawModel(ent)
				cam.Start2D()
					surface.SetDrawColor(zclib.colors["text01"])
					surface.SetMaterial(zclib.Materials.Get("zgo2_editor_bg"))
					surface.DrawTexturedRect(0, 0, preview:GetWide(), preview:GetTall())
				cam.End2D()

				// Draw background wall
				if not IsValid(self.Photowall) then
					self.Photowall = zclib.ClientModel.Add("models/zerochain/props_growop2/zgo2_photowall.mdl", RENDERGROUP_OTHER)
					self.Photowall:SetLOD( 0 )
					self.Photowall:SetModelScale(0.5)
				else
					render.Model({
						model = self.Photowall:GetModel(),
						pos = vector_origin,
						angle = Angle(0,90,0)
					}, self.Photowall)
				end
			end

			function preview:OnRemove()
				if IsValid(self.Photowall) then
					self.Photowall:Remove()
				end
			end

			function preview:PostDrawModel(ent)
				cam.Start2D()
					local w,h = preview:GetWide(), preview:GetTall()
					if Randomizing then
						surface.SetDrawColor(zclib.colors[ "text01" ])
						surface.SetMaterial(zclib.Materials.Get("zgo2_editor_bg"))
						surface.DrawTexturedRect(0, 0, w, h)

						draw.RoundedBox(5, 0, 0, w, h, zclib.colors[ "black_a100" ])

						draw.SimpleText(zgo2.language[ "Randomizing" ], zclib.GetFont("zclib_font_big"), w / 2, h / 2 + 200 * zclib.hM, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

						if RandomizeStart then
							draw.RoundedBox(5, (w / 2) - w * 0.4, h / 2 + 300 * zclib.hM, w * 0.8, 16 * zclib.hM, zclib.colors[ "black_a100" ])
							local barW = ((w * 0.8) / RandomizeDur) * (CurTime() - RandomizeStart)
							barW = math.Clamp(barW, 0, w * 0.8)
							draw.RoundedBox(5, w / 2 - w * 0.4, h / 2 + 300 * zclib.hM, barW, 16 * zclib.hM, color_white)
						end
					else
						local name = PotData.name
						if name then
							SimpleTextBox(name, zclib.colors["orange01"], zclib.GetFont("zclib_font_big"), 7 * zclib.wM, 10 * zclib.hM)
						end
						draw.RoundedBox(5, 0, h - 80 * zclib.hM, w, 80 * zclib.hM, zclib.colors["black_a200"])
					end
				cam.End2D()
			end

			// Display the restrictions
			zgo2.vgui.Restriction(preview,PotData)

			PotEntity:SetBodygroup(2,PotData.hose and 1 or 0)
			PotEntity:SetAngles(Angle(0,0,0))
			PotEntity:SetModelScale(PotData.scale or 1,0)

			UpdateMaterial()
		end

		timer.Simple(0,BuildPreview)

		RebuildOptions(function(cat_list)
			zgo2.Editor.CategoryBox(cat_list,zgo2.language["Basic"],function(parent)

				zgo2.Editor.TextEntry(parent, zgo2.language["Name"] .. ":", PotData.name, function(val)
					PotData.name = val
				end)

				zgo2.Editor.Numslider(parent,PotData.price,zgo2.language[ "Price" ],function(val)
					PotData.price = val
				end,0,1000000000,0,function(s)
					s:SetValue(PotData.price)
				end)

				zgo2.Editor.Numslider(parent,PotData.water_capacity,zgo2.language[ "Capacity" ],function(val)
					PotData.water_capacity = val
				end,100,5000,0,function(s)
					s:SetValue(PotData.water_capacity)
				end)

				zgo2.Editor.Numslider(parent,PotData.boost_time,zgo2.language[ "Grow Boost" ],function(val)
					PotData.boost_time = val
				end,1,10,2,function(s)
					s:SetValue(PotData.boost_time)
				end)

				zgo2.Editor.Numslider(parent,PotData.boost_amount,zgo2.language[ "Harvest Boost" ],function(val)
					PotData.boost_amount = val
				end,1,10,2,function(s)
					s:SetValue(PotData.boost_amount)
				end)

				zgo2.Editor.CheckBox(parent,PotData.hose,zgo2.language[ "Hose Connection" ],function()
					PotData.hose = not PotData.hose
					PotEntity:SetBodygroup(2,PotData.hose and 1 or 0)
				end,function(s)
					s:SetValue(PotData.hose == 1)
				end)

				zgo2.vgui.Button(parent,zgo2.language["Rank Restriction"],zclib.GetFont("zclib_font_mediumsmall"), zclib.colors["orange01"], function()
					zgo2.vgui.ListEditor(PotData,zgo2.language["Rank Restriction"],"ranks",zclib.colors["orange01"],function()
						zgo2.Pot.Editor.Start()
					end,function(data)
						PotData = data
					end)
				end)

				zgo2.vgui.Button(parent,zgo2.language["Job Restriction"],zclib.GetFont("zclib_font_mediumsmall"), zclib.colors["blue02"], function()
					zgo2.vgui.ListEditor(PotData,zgo2.language["Job Restriction"],"jobs",zclib.colors["blue02"],function()
						zgo2.Pot.Editor.Start()
					end,function(data)
						PotData = data
					end)
				end)
			end)

			local ImgurMat
			local LastFrame = CurTime()

			zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Main" ],function(parent)

				// Select which model
				local PotMesh_DComboBox = zgo2.Editor.ComboBox(parent, zgo2.language[ "Mesh" ] .. " - " .. PotData.type, function(index, value, pnl)
					PotData.type = pnl:GetOptionData(index)

					PotType = zgo2.Pot.Types[PotData.type]

					local mdl = zgo2.Pot.Types[PotData.type].mdl
					zclib.CacheModel(mdl)
					PotEntity:SetModel(mdl)
					UpdateMaterial()
				end, function(s)
					s:SetValue(PotData.type)
				end)
				for k, v in ipairs(zgo2.Pot.Types) do PotMesh_DComboBox:AddChoice(zgo2.language[ "Mesh" ] .. " - " .. k, k) end

				zgo2.Editor.Numslider(parent,PotData.scale,zgo2.language[ "Scale" ],function(val)
					PotEntity:SetModelScale(val,0)
					PotData.scale = val
					UpdateMaterial()
				end,0.5,1.25,2,function(s)
					s:SetValue(PotData.scale)
				end)

				zgo2.Editor.ColorMixer(parent, PotData.style.color,zgo2.language[ "Color" ], true, function(col)
					PotData.style.color = Color(col.r, col.g, col.b, col.a)
					UpdateMaterial()
				end,function(s)
					s:SetColor(PotData.style.color)
				end)
			end)

			zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Image" ],function(parent)

				zgo2.Editor.ColorMixer(parent, PotData.style.img_color,zgo2.language[ "Color" ], true, function(col)
					PotData.style.img_color = Color(col.r, col.g, col.b, col.a)
					UpdateMaterial()
				end,function(s)
					s:SetColor(PotData.style.img_color)
				end)

				zgo2.Editor.BlendMode(parent,PotData.style.blendmode or 0,function(index, value, pnl)
					local val = pnl:GetOptionData(index)
					PotData.style.blendmode = val
					UpdateMaterial()
				end)

				zgo2.Editor.ImageGallery(parent,PotData.style.url,function(val,txt)
					PotData.style.url = val
					ImgurMat = nil
					zclib.Imgur.GetMaterial(tostring(PotData.style.url), function(result)
						if result then
							ImgurMat = result
						else
							PotData.style.url = nil
						end

						UpdateMaterial()
					end)

					if LastFrame ~= CurTime() then
						txt:SetValue(PotData.style.url)
						LastFrame = CurTime()
					end
				end,function(s)
					s:SetValue(PotData.style.url)
				end)


				zgo2.Editor.Numslider(parent,PotData.style.pos_x,zgo2.language["PositionX"],function(val)
					PotData.style.pos_x = val
					UpdateMaterial()
				end,0,1,2,function(s)
					s:SetValue(PotData.style.pos_x)
				end)

				zgo2.Editor.Numslider(parent,PotData.style.pos_y,zgo2.language["PositionY"],function(val)
					PotData.style.pos_y = val
					UpdateMaterial()
				end,0,1,2,function(s)
					s:SetValue(PotData.style.pos_y)
				end)

				zgo2.Editor.Numslider(parent,PotData.style.scale,zgo2.language["Scale"],function(val)
					PotData.style.scale = val
					UpdateMaterial()
				end,0.1,15,2,function(s)
					s:SetValue(PotData.style.scale)
				end)

				if PotData and PotData.style.url then
					zclib.Imgur.GetMaterial(tostring(PotData.style.url), function(result)
						if result then
							ImgurMat = result
							UpdateMaterial()
						end
					end)
				end
			end)

			zgo2.Editor.CategoryBox(cat_list,zgo2.language[ "Shine" ],function(parent)

				zgo2.Editor.Numslider(parent,PotData.style.phongexponent,zgo2.language[ "Exponent" ],function(val)
					PotData.style.phongexponent = val
					UpdateMaterial()
				end,1,25,2,function(s)
					s:SetValue(PotData.style.phongexponent)
				end)

				zgo2.Editor.Numslider(parent,PotData.style.phongboost,zgo2.language[ "Boost" ],function(val)
					PotData.style.phongboost = val
					UpdateMaterial()
				end,0,25,2,function(s)
					s:SetValue(PotData.style.phongboost)
				end)

				zgo2.Editor.ColorMixer(parent, PotData.style.phongtint,zgo2.language[ "Tint" ], false, function(col)
					PotData.style.phongtint = col
					UpdateMaterial()
				end,function(s)
					s:SetColor(PotData.style.phongtint)
				end)

				zgo2.Editor.Numslider(parent,PotData.style.fresnel,zgo2.language[ "Fresnel" ],function(val)
					PotData.style.fresnel = val
					UpdateMaterial()
				end,0,3,2,function(s)
					s:SetColor(PotData.style.fresnel)
				end)
			end)

			local _2dpreview = vgui.Create("DButton", cat_list)
			_2dpreview:SetText("")
			_2dpreview:SetSize(350 * zclib.wM, 350 * zclib.hM)
			_2dpreview:Dock(TOP)
			_2dpreview:DockMargin(0 * zclib.wM,10 * zclib.hM,0 * zclib.wM,0 * zclib.hM)
			_2dpreview.DrawUV = false
			_2dpreview.Paint = function(s, w, h)

				zgo2.Pot.DrawTexture(w, h,PotData,ImgurMat,true)

				if s.DrawUV then
					surface.SetDrawColor(zclib.colors["white_a100"])
					surface.SetMaterial(PotType.uv)
					surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)
				end
			end
			_2dpreview.DoClick = function(s)
				zclib.vgui.PlaySound("UI/buttonclick.wav")
				s.DrawUV = not s.DrawUV
			end
		end)
    end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/pot/cl_pot_material.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Pot = zgo2.Pot or {}

local function GetMaterialName(PotData,IsEditor)
	return IsEditor and "zgo2_pot_editor" or "zgo2_pot_" .. PotData.uniqueid
end

local function FindMaterialIDByName(ent,name)
	local id
	for k,v in pairs(ent:GetMaterials()) do
		local _,ePos = string.find(v,name)
		if ePos then
			id = k - 1
			break
		end
	end
	return id
end

/*
	Rebuilds / Updates all materials which are used for this plant
*/
function zgo2.Pot.RebuildMaterial(PotData,IsEditor)
	zgo2.Pot.GetMaterial(PotData,GetMaterialName(PotData,IsEditor))
end

/*
	Update the plants material
*/
function zgo2.Pot.ApplyMaterial(Pot,PotData,IsEditor)
	if not IsValid(Pot) then return end

	Pot:SetSubMaterial(FindMaterialIDByName(Pot, "pots/zgo2_pot0"), "!" .. GetMaterialName(PotData, IsEditor))
end

/*
	Creates / Caches / Updates the final lua material
*/
zgo2.Pot.CachedMaterials = {}
function zgo2.Pot.GetMaterial(PotData,MatID)
	local m_material

	local PotMeshData = zgo2.Pot.Types[PotData.type]

	// Create / Cache the material
	if zgo2.Pot.CachedMaterials[MatID] == nil then
		zgo2.Print("Cached "..tostring(MatID))
		zgo2.Pot.CachedMaterials[MatID] = CreateMaterial(MatID, "VertexLitGeneric", {
			["$basetexture"] = "zerochain/props_growop2/pot/zgo2_pot",

			["$color2"] = "[1 1 1]",

			["$halflambert"] = 1,
			["$model"] = 1,
			["$nodecal"] = 1,
			["$surfaceprop"] = "glass",

			["$bumpmap"] = "null-bumpmap",
			["$normalmapalphaenvmapmask"] = 1,

			["$envmap"] = "env_cubemap",
			["$envmaptint"] = "[1 1 1]",
			["$envmapfresnel"] = 1,

			["$phong"] = 1,
			["$phongexponent"] = 15,
			["$phongboost"] = 0.5,
			["$phongfresnelranges"] = "[1 1 1]",
			["$phongtint"] = "[1 1 1]",
		})
	end
	m_material = zgo2.Pot.CachedMaterials[MatID]

	// Load imgur image
	if PotData.style.url then
		zclib.Imgur.GetMaterial(tostring(PotData.style.url), function(ImgurMat)
			local base_target = zgo2.util.PushTexture(0,0,0,255,MatID,function()
				local w,h = ScrW(), ScrH()
				zgo2.Pot.DrawTexture(w,h, PotData, ImgurMat)
			end)
			m_material:SetTexture("$basetexture", base_target)
		end)
	else
		local base_target = zgo2.util.PushTexture(0,0,0,255,MatID,function()
			local w,h = ScrW(), ScrH()
			zgo2.Pot.DrawTexture(w,h, PotData, nil)
		end)
		m_material:SetTexture("$basetexture", base_target)
	end


	m_material:SetVector("$color2", zclib.util.ColorToVector(PotData.style.color))

	m_material:SetInt("$halflambert", 1)
	m_material:SetInt("$model", 1)

	local v_spec_color = zclib.util.ColorToVector(PotData.style.phongtint)
	v_spec_color = Vector(v_spec_color.x * PotData.style.fresnel,v_spec_color.y * PotData.style.fresnel,v_spec_color.z * PotData.style.fresnel)

	m_material:SetInt("$phong", 1)
	m_material:SetFloat("$phongexponent", PotData.style.phongexponent)
	m_material:SetFloat("$phongboost", PotData.style.phongboost)
	m_material:SetVector("$phongfresnelranges", Vector(1, 4, 6))
	m_material:SetVector("$phongtint", v_spec_color)

	// $model + $normalmapalphaenvmapmask + $opaquetexture
	m_material:SetInt("$flags", 2048 + 4194304 + 16777216)


	m_material:SetVector("$envmaptint", v_spec_color)
	m_material:SetFloat("$envmapfresnel", PotData.style.fresnel)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ebe26c2759cfed48962e658207982d30ce76443b4526742c857637443a8686dd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	m_material:SetTexture("$bumpmap", PotMeshData.nrm)
	m_material:SetInt("$normalmapalphaenvmapmask", 1)

	m_material:SetInt("$rimlight", 1)
	m_material:SetFloat("$rimlightexponent", PotData.style.phongexponent)
	m_material:SetFloat("$rimlightboost", PotData.style.fresnel)

	// Refresh the material
	m_material:Recompute()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

	return m_material
end

/*
	Draws the final texture using multiply blend modes and gradients
*/
function zgo2.Pot.DrawTexture(w, h, PotData,ImgurMat,IsPreview)

	local col = PotData.style.color
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	local PotMeshData = zgo2.Pot.Types[PotData.type]

	surface.SetDrawColor(col.r,col.g,col.b,255)
	surface.SetMaterial(PotMeshData.diff)
	surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, 0)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	if ImgurMat then

		local imgCol = PotData.style.img_color

		local x, y = PotData.style.pos_x or 0, PotData.style.pos_y or 0
		local u0, v0 = 0 + x, 0 + y
		local u1, v1 = 1 + x, 1 + y

		if PotData.style.blendmode == 0 then
			// Dont blend
			surface.SetDrawColor(imgCol.r,imgCol.g,imgCol.b,imgCol.a)
			surface.SetMaterial(ImgurMat)
			surface.DrawTexturedRectUV(0, 0, w, h, u0 * PotData.style.scale, v0 * PotData.style.scale, u1 * PotData.style.scale, v1 * PotData.style.scale)
		else

			// Blend according to mode
			local bm = zclib.Blendmodes.List[PotData.style.blendmode]
			render.OverrideBlend(true, bm.srcBlend, bm.destBlend, bm.blendFunc, bm.srcBlendAlpha, bm.destBlendAlpha, bm.blendFuncAlpha)
				surface.SetDrawColor(imgCol.r,imgCol.g,imgCol.b,imgCol.a)
				surface.SetMaterial(ImgurMat)
				surface.DrawTexturedRectUV(0, 0, w, h, u0 * PotData.style.scale, v0 * PotData.style.scale, u1 * PotData.style.scale, v1 * PotData.style.scale)
			render.OverrideBlend( false )
		end
	end
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/pot/sh_pot.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Pot = zgo2.Pot or {}

/*

	Pots are the base to grow the plants in

*/

zgo2.Pot.Types = {}
local function AddPotType(data) table.insert(zgo2.Pot.Types,data) end
AddPotType({
	mdl = "models/zerochain/props_growop2/zgo2_pot01.mdl",
	uv = Material("materials/zerochain/zgo2/pot/pot01_uv.png", "noclamp smooth"),
	diff = Material("zerochain/props_growop2/pots/zgo2_pot01_diff.png", "ignorez smooth"),
	nrm = "zerochain/props_growop2/pots/zgo2_pot01_nrm"
})

AddPotType({
	mdl = "models/zerochain/props_growop2/zgo2_pot02.mdl",
	uv = Material("materials/zerochain/zgo2/pot/pot02_uv.png", "noclamp smooth"),
	diff = Material("zerochain/props_growop2/pots/zgo2_pot02_diff.png", "ignorez smooth"),
	nrm = "zerochain/props_growop2/pots/zgo2_pot02_nrm"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

AddPotType({
	mdl = "models/zerochain/props_growop2/zgo2_pot03.mdl",
	uv = Material("materials/zerochain/zgo2/pot/pot03_uv.png", "noclamp smooth"),
	diff = Material("zerochain/props_growop2/pots/zgo2_pot03_diff.png", "ignorez smooth"),
	nrm = "zerochain/props_growop2/pots/zgo2_pot03_nrm"
})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

AddPotType({
	mdl = "models/zerochain/props_growop2/zgo2_pot04.mdl",
	uv = Material("materials/zerochain/zgo2/pot/pot04_uv.png", "noclamp smooth"),
	diff = Material("zerochain/props_growop2/pots/zgo2_pot04_diff.png", "ignorez smooth"),
	nrm = "zerochain/props_growop2/pots/zgo2_pot04_nrm"
})

AddPotType({
	mdl = "models/zerochain/props_growop2/zgo2_pot05.mdl",
	uv = Material("materials/zerochain/zgo2/pot/pot05_uv.png", "noclamp smooth"),
	diff = Material("zerochain/props_growop2/pots/zgo2_pot05_diff.png", "ignorez smooth"),
	nrm = "zerochain/props_growop2/pots/zgo2_pot05_nrm"
})

AddPotType({
	mdl = "models/zerochain/props_growop2/zgo2_pot06.mdl",
	uv = Material("materials/zerochain/zgo2/pot/pot06_uv.png", "noclamp smooth"),
	diff = Material("zerochain/props_growop2/pots/zgo2_pot06_diff.png", "ignorez smooth"),
	nrm = "zerochain/props_growop2/pots/zgo2_pot06_nrm"
})
/*
	Get the UniqueID
*/
function zgo2.Pot.GetID(ListID)
    return zgo2.Pot.GetData(ListID).uniqueid
end

/*
	Get the list id
*/
function zgo2.Pot.GetListID(UniqueID)
    return zgo2.config.Pots_ListID[UniqueID] or 0
end

/*
	Get the Pot config data
*/
function zgo2.Pot.GetData(UniqueID)
    if UniqueID == nil then return end

    // If its a list id then lets return its data
    if zgo2.config.Pots[UniqueID] then return zgo2.config.Pots[UniqueID] end

    // If its a uniqueid then lets get its list id and return the data
    local id = zgo2.Pot.GetListID(UniqueID)
    if UniqueID and id and zgo2.config.Pots[id] then
        return zgo2.config.Pots[id]
    end
end

/*
	Gets the pots model
*/
function zgo2.Pot.GetModel(UniqueID)
	local dat = zgo2.Pot.GetData(UniqueID)
	if not dat then return "models/zerochain/props_growop2/zgo2_pot01.mdl" end
	return zgo2.Pot.Types[dat.type].mdl
end

/*
	How much water can this pot hold
*/
function zgo2.Pot.GetWaterLimit(Pot)
	local dat = zgo2.Pot.GetData(Pot:GetPotID())
	if not dat then return 1000 end
	return dat.water_capacity
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

/*
	Returns the scale of the pot
*/
function zgo2.Pot.GetScale(Pot)
	local dat = zgo2.Pot.GetData(Pot:GetPotID())
	if not dat then return 1 end
	return dat.scale or 1
end

/*
	Returns the name
*/
function zgo2.Pot.GetName(UniqueID)
	local dat = zgo2.Pot.GetData(UniqueID)
	if not dat then return "Unkown" end
	return dat.name
end

/*
	Returns the scale of the pot
*/
function zgo2.Pot.HasHoseConnection(Pot)
	local dat = zgo2.Pot.GetData(Pot:GetPotID())
	if not dat then return false end
	return dat.hose == true
end

/*
	Returns if the pot got placed
*/
function zgo2.Pot.GotPlaced(Pot)
	if not zgo2.config.Pot.RequiereRack then return true end
	if not IsValid(Pot) then return false end
	local par = Pot:GetParent()
	if not IsValid(par) then return false end
	if par:GetClass() ~= "zgo2_tent" and par:GetClass() ~= "zgo2_rack" then return false end
	return true
end

/*
	Modify the provided Pot data so its not missing any config value
*/
function zgo2.Pot.VerifyData(Data)
	local PotData = table.Copy(Data)

	PotData.class = "zgo2_pot"

	PotData.type = PotData.type or 1
	PotData.name = PotData.name or "Pot"
	PotData.price = PotData.price or 1000

	PotData.water_capacity = PotData.water_capacity or 500

	PotData.scale = PotData.scale or 1

	PotData.boost_time = PotData.boost_time or 1
	PotData.boost_amount = PotData.boost_amount or 1

	PotData.ranks = PotData.ranks or {}
	PotData.jobs = PotData.jobs or {}

	PotData.style = PotData.style or {}
	PotData.style.color = PotData.style.color or color_white
	PotData.style.blendmode = PotData.style.blendmode or 0
	PotData.style.url = PotData.style.url or ""
	PotData.style.scale = PotData.style.scale or 1
	PotData.style.img_color = PotData.style.img_color or color_white
	PotData.style.pos_x = PotData.style.pos_x or 0
	PotData.style.pos_y = PotData.style.pos_y or 0

	PotData.style.phongexponent = PotData.style.phongexponent or 15
	PotData.style.phongboost = PotData.style.phongboost or 0.5
	PotData.style.phongtint = PotData.style.phongtint or color_white
	PotData.style.fresnel = PotData.style.fresnel or 1

	return PotData
end

function zgo2.Pot.GetNiceAmountBoost(UniqueID)
	local dat = zgo2.Pot.GetData(UniqueID)

	local val = dat.boost_amount or 1
	local txt = (100 * val) - 100

	if val < 1 then
		txt = "-" .. txt .. "%"
	elseif val > 1 then
		txt = "+" .. txt .. "%"
	elseif val == 1 then
		txt = "--%"
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987

	return txt
end

function zgo2.Pot.GetNiceTimeBoost(UniqueID)
	local dat = zgo2.Pot.GetData(UniqueID)
	local val = dat.boost_time or 1
	local txt = (100 * val) - 100

	if val < 1 then
		txt = "-" .. txt .. "%"
	elseif val > 1 then
		txt = "+" .. txt .. "%"
	elseif val == 1 then
		txt = "--%"
	end

	return txt
end

/*
	Randomizes the Pot values of the provided data
*/
function zgo2.Pot.RandomizeData(PotData)

	PotData.style.url = imgid
	PotData.style.scale = math.Rand(0.1,1.5)
	PotData.style.color = ColorRand(false)

	return PotData
end


//////////////////////////////////////////

file.CreateDir( "zgo2" )
local function LoadPotData(data)

	// Convert any job command to job ids before loading
	data = zgo2.util.ConvertJobCommandToJobID(data)

	zgo2.config.Pots = table.Copy(data)

	// Verify the data
	for k,v in pairs(zgo2.config.Pots) do zgo2.config.Pots[k] = zgo2.Pot.VerifyData(v) end

	// Rebuild its materials
	if CLIENT then
		zgo2.Print("Loading Imgur images!")

		// NOTE This is so important, we need to delay the rebuild action
		timer.Simple(1,function()
			for k, v in pairs(zgo2.config.Pots) do
				// Predownload the imgur images
				zclib.Imgur.GetMaterial(tostring(v.style.url), function(result)
					zgo2.Pot.RebuildMaterial(v)
				end)
			end
		end)
	end
	hook.Run("zgo2_OnPotConfigLoaded")
end

timer.Simple(0, function()
	zclib.Data.Setup("zgo2_pot_config", "[Zero´s GrowOP - 2]", "zgo2/config_pot.txt", function() return zgo2.config.Pots end, function(data)
		// OnLoaded
		LoadPotData(data)
	end, function()
		// OnSend
	end, function(data)
		// OnReceived
		LoadPotData(data)
	end, function(list)
		//OnIDListRebuild
		zgo2.config.Pots_ListID = table.Copy(list)
	end,function(data)
		// OnPreSave

		// Convert any job id to its job command before saving
		data = zgo2.util.ConvertJobIDToCommand(data)

		return data
	end)
end)

if SERVER then
	concommand.Add("zgo2_pot_factory_reset", function(ply, cmd, args)
		if zclib.Player.IsAdmin(ply) then

			zgo2.util.ConfirmAction(ply,function()
				zclib.Data.Remove(ply,"zgo2_pot_config")

				include("sh_zgo2_config_pot.lua")

				zclib.Data.UpdateConfig("zgo2_pot_config")

				zclib.Notify(ply, "Pot config reset, restart server to have full effect.", 0)

				// Tell all clients to remove their thumbnails
				zclib.Snapshoter.Delete("zgo2")
			end)
		end
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/pump/cl_pump.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Pump = zgo2.Pump or {}
zgo2.Pump.List = zgo2.Pump.List or {}

/*

	Pumps move water from watertanks to pots

*/
function zgo2.Pump.Initialize(Pump)
	Pump:DrawShadow(false)
	Pump:DestroyShadow()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	timer.Simple(0.2, function()
		if IsValid(Pump) then
			Pump.m_Initialized = true
		end
	end)
end

/*
	Draw ui and light stuff
*/
local ui_ang = Angle(0, 0, 90)
local ui_ang01 = Angle(180, 270, -90)
local ui_ang02 = Angle(0, 180, 90)
local power_vec , power_ang = Vector(12.4, -3.8, 19.8) , Angle(0, 90, 90)
local ui_vec = Vector(0,  13.8, 10)
function zgo2.Pump.OnDraw(Pump)

	if zgo2.config.Cable.AlwaysRender then
		zgo2.Waterlines.PreDraw()
	end

	if not zclib.Convar.GetBool("zclib_cl_drawui") then return end
	if zclib.util.InDistance(Pump:GetPos(), LocalPlayer():GetPos(), zgo2.util.RenderDistance_UI) == false then return end

	cam.Start3D2D(Pump:LocalToWorld(Pump.SwitchPos), Pump:LocalToWorldAngles(ui_ang01), 0.05)
		zgo2.util.DrawButton(0, 0, 100, 100, zclib.Materials.Get("switch"),Pump:GetTurnedOn() and zclib.colors[ "orange01" ] or zclib.colors[ "blue02" ], Pump:OnSwitch(LocalPlayer()))
	cam.End3D2D()

	cam.Start3D2D(Pump:LocalToWorld(Pump.InputPos), Pump:LocalToWorldAngles(ui_ang), 0.05)
		zgo2.util.DrawButton(0, 0, 100, 100, zclib.Materials.Get("plus"), zclib.colors[ "green01" ], Pump:OnConnect_Input(LocalPlayer()))
	cam.End3D2D()

	cam.Start3D2D(Pump:LocalToWorld(Pump.OutputPos), Pump:LocalToWorldAngles(ui_ang02), 0.05)
		zgo2.util.DrawButton(0, 0, 100, 100, zclib.Materials.Get("plus"), zclib.colors[ "green01" ], Pump:OnConnect_Output(LocalPlayer()))
	cam.End3D2D()

	cam.Start3D2D(Pump:LocalToWorld(ui_vec), Pump:LocalToWorldAngles(ui_ang02), 0.05)
		draw.RoundedBox(10, -200,-50, 400,100, zclib.colors[ "black_a150" ])

		surface.SetDrawColor(zclib.colors[ "white_a100" ])
		surface.SetMaterial(zclib.Materials.Get("zgo2_icon_water"))
		surface.DrawTexturedRectRotated(-150,0, 100, 100, 0)

		draw.SimpleText(Pump:GetWaterTransferRate() .. " / s", zclib.GetFont("zclib_world_font_giant"), 50, 0, zclib.colors[ "blue02" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()

	// Draw some power indicator
	if Pump:GetPower() > 0 then
		cam.Start3D2D(Pump:LocalToWorld(power_vec), Pump:LocalToWorldAngles(power_ang), 0.05)
			zgo2.util.DrawBar(100,30,zclib.Materials.Get("zgo2_icon_power"), zclib.colors[ "orange01" ],0, 0, (1 / zgo2.config.Battery.Power) * Pump:GetPower())
		cam.End3D2D()
	end
end

function zgo2.Pump.OnThink(Pump)

	zclib.util.LoopedSound(Pump, "zgo2_pump_loop",Pump:GetTurnedOn() and Pump:GetPower() > 0)

	zgo2.Pump.List[Pump] = true

	if zclib.util.InDistance(Pump:GetPos(), LocalPlayer():GetPos(), 1000) == false then
		Pump.ReceiveGeneratorData = nil
		return
	end

	// Ask the server about the current connected entities from this Pump
	if (Pump.NextDataRequest == nil or CurTime() > Pump.NextDataRequest) and not Pump.ReceivePumpData then
		net.Start("zgo2.Pump.UpdateAll")
		net.WriteEntity(Pump)
		net.SendToServer()
		Pump.NextDataRequest = CurTime() + 3
	end
end

/*
	Called from server to open the powerline connection selector for the player
*/
net.Receive("zgo2.Pump.Connect.Input", function(len)
    zclib.Debug_Net("zgo2.Pump.Connect.Input", len)

    local Pump = net.ReadEntity()

	if not IsValid(Pump) then return end
	if Pump:GetClass() ~= "zgo2_pump" then return end

	zgo2.Pump.ConnectSelector(Pump,true)
end)

net.Receive("zgo2.Pump.Connect.Output", function(len)
    zclib.Debug_Net("zgo2.Pump.Connect.Output", len)

    local Pump = net.ReadEntity()

	if not IsValid(Pump) then return end
	if Pump:GetClass() ~= "zgo2_pump" then return end

	zgo2.Pump.ConnectSelector(Pump,false)
end)

/*
	Gets called when the server updates the player about a lamp getting connected / disconnected to / from the Pump
*/
net.Receive("zgo2.Pump.Update", function(len)
	zclib.Debug_Net("zgo2.Pump.Update", len)

	local Pump = net.ReadEntity()
	local ent = net.ReadEntity()
	local connected = net.ReadBool()
	local IsInput = net.ReadBool()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2

	if not IsValid(Pump) then return end
	if not IsValid(ent) then return end

	if IsInput then

		if connected then

			Pump.InputEntity = ent
		else

			Pump.InputEntity = nil
		end
	else
		if Pump.OutputEntities == nil then Pump.OutputEntities = {} end

		if connected then
			Pump.OutputEntities[ent] = true
		else
			Pump.OutputEntities[ent] = nil
		end
	end
end)

/*
	Gets called when the server updates the player about every single lamp connected to this Pump
*/
net.Receive("zgo2.Pump.UpdateAll", function(len)
	zclib.Debug_Net("zgo2.Pump.UpdateAll", len)

	local Pump = net.ReadEntity()
	local count = net.ReadUInt(10)

	local list = {}
	for i = 1,count do list[i] = net.ReadEntity() end
	local InputTank = net.ReadEntity()

	if not IsValid(Pump) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

	Pump.InputEntity = InputTank

	Pump.OutputEntities = {}
	for k,v in pairs(list) do
		Pump.OutputEntities[v] = true
	end

	Pump.ReceivePumpData = true
end)

local function CanConnect(ply,Pump,ent,IsInput)
	if not zclib.util.InDistance((Pump:GetPos() + ent:GetPos()) / 2,ply:GetPos(), zgo2.config.Cable.Distance) then return false end
	if IsInput then
		return zgo2.Pump.IsInput(Pump,ent)
	else
		return zgo2.Pump.IsOutput(Pump,ent)
	end
end

function zgo2.Pump.ConnectSelector(Pump,IsInput)

	local ply = LocalPlayer()

	zclib.PointerSystem.Start(Pump, function()
		-- OnInit
		zclib.PointerSystem.Data.MainColor = zclib.colors[ "blue02" ]
		zclib.PointerSystem.Data.ActionName =  zgo2.language[ "Connect" ] .. " / " .. zgo2.language[ "Disconnect" ]
		zclib.PointerSystem.Data.CancelName = zgo2.language["Cancel"]
		zclib.PointerSystem.Data.RopeStart = IsInput and Pump:LocalToWorld(Pump.InputPos) or Pump:LocalToWorld(Pump.OutputPos)
	end, function()

		-- OnLeftClick
		local ent = zclib.PointerSystem.Data.HitEntity
		if CanConnect(ply,Pump,ent,IsInput) then
			net.Start(IsInput and "zgo2.Pump.Connect.Input" or "zgo2.Pump.Connect.Output")
			net.WriteEntity(Pump)
			net.WriteEntity(ent)
			net.SendToServer()
		end

	end, function()

		-- Update PreviewModel
		if IsValid(zclib.PointerSystem.Data.PreviewModel) then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b

			local ent = zclib.PointerSystem.Data.HitEntity
			if CanConnect(ply,Pump,ent,IsInput) then
				zclib.PointerSystem.Data.MainColor = zclib.colors[ "blue02" ]
				zclib.PointerSystem.Data.PreviewModel:SetModel(ent:GetModel())
				zclib.PointerSystem.Data.PreviewModel:SetColor(zclib.PointerSystem.Data.MainColor)
				zclib.PointerSystem.Data.PreviewModel:SetPos(ent:GetPos())
				zclib.PointerSystem.Data.PreviewModel:SetAngles(ent:GetAngles())
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(false)
				zclib.PointerSystem.Data.PreviewModel:SetModelScale(ent:GetModelScale(),0)
			else
				zclib.PointerSystem.Data.PreviewModel:SetNoDraw(true)
				zclib.PointerSystem.Data.PreviewModel:SetPos(zclib.PointerSystem.Data.Pos)
				zclib.PointerSystem.Data.MainColor = zclib.colors[ "red01" ]
			end
		end
	end,nil,nil,function()

		if not zgo2.config.Cable.AlwaysRender then
			zgo2.Waterlines.PreDraw()
		end

		for k,v in ipairs(ents.FindInSphere(LocalPlayer():GetPos(),zgo2.config.Cable.Distance)) do
			if not IsValid(v) then continue end
			if not CanConnect(ply,Pump,v,IsInput) then continue end
			zgo2.HUD.Draw(v,function()
				draw.SimpleText("▼", zclib.GetFont("zclib_world_font_giant"), 0, 0, zclib.colors[ "blue02" ], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end)
		end
	end)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/pump/cl_waterlines.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Waterlines = zgo2.Waterlines or {}
zgo2.Waterlines.List = zgo2.Waterlines.List or {}

/*

	Waterlines just visually show hoses between connected ents (Watertank > Pump) (Pump > pots)

*/
local gravity = Vector(0, 0, -0.2)
local damping = 0.5
local Length = 12
function zgo2.Waterlines.PreDraw()
	for ent,_ in pairs(zgo2.Pump.List) do
        if not IsValid(ent) then
			continue
		end

		if not ent.m_Initialized then continue end

		if zclib.util.InDistance(ent:GetPos(), LocalPlayer():GetPos(), 1000) == false then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428987
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

		if not ent.OutputEntities then continue end

		// Draw the output entities of the pump
		for k,v in pairs(ent.OutputEntities) do zgo2.Waterlines.Draw(ent,k,false) end

		// Draw the watertank cable of the pump
		if IsValid(ent.InputEntity) then
			zgo2.Waterlines.Draw(ent,ent.InputEntity,true)
		end
    end
end


local rope_beam = Material("zerochain/zgo2/cable/cable_hose")
local HosePos = {
	["models/zerochain/props_growop2/zgo2_pump.mdl"] = Vector(0,0,0),
	["models/zerochain/props_growop2/zgo2_pot01.mdl"] = Vector(-10,0,2.5),
	["models/zerochain/props_growop2/zgo2_pot02.mdl"] = Vector(-10,0,2.5),
	["models/zerochain/props_growop2/zgo2_pot03.mdl"] = Vector(-10,0,2.5),
	["models/zerochain/props_growop2/zgo2_pot04.mdl"] = Vector(-10,0,2.5),
	["models/zerochain/props_growop2/zgo2_pot05.mdl"] = Vector(-10,0,2.5),
	["models/zerochain/props_growop2/zgo2_watertank.mdl"] = Vector(0,53,6),
	["models/zerochain/props_growop2/zgo2_watertank_small.mdl"] = Vector(0,0,0),
}
function zgo2.Waterlines.GetHosePos(ent)
	return HosePos[ent:GetModel()] or vector_origin
end

function zgo2.Waterlines.Draw(pump,ent,IsInput)
	if not IsValid(pump) or not IsValid(ent) then
		if IsValid(ent) then
			ent.LinePoints = nil
		end
		return
	end

	local from = IsInput and pump:LocalToWorld(pump.InputPos) or pump:LocalToWorld(pump.OutputPos)
	local to = ent:LocalToWorld(zgo2.Waterlines.GetHosePos(ent))

	if not to then ent.LinePoints = nil
		return
	end

	// Render the rope
	local r_start = from
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ad92d0ba191c7a93008af571dd338501bc0651cd9a48aa74d8855dfaa00e31f2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

	// Create rope points
	if ent.LinePoints == nil then
		ent.LinePoints = zclib.Rope.Setup(Length, r_start)
	end

	// Updates the Rope points to move physicly
	if ent.LinePoints and table.Count(ent.LinePoints) > 0 then
		zclib.Rope.Update(ent.LinePoints, r_start, to, Length, gravity, damping)
	end

	// If the pot is on a rack then drop the waterline to the ground aka the same height as the pump
	if IsValid(ent) and ent:GetClass() == "zgo2_pot" and IsValid(ent:GetParent()) and ent:GetParent():GetClass() == "zgo2_rack" then
		local FromPos = pump:GetPos()
		ent.LinePoints[#ent.LinePoints-1].position = Vector(to.x,to.y,FromPos.z)

		ent.LinePoints[2].position = Vector(from.x,from.y,FromPos.z) + pump:GetRight() * -3
	end

	// Draw the rope
	zclib.Rope.Draw(ent.LinePoints, r_start, to, Length, rope_beam, nil, color_white,2)
end
]=])
A("addons/gms_zero_weed/lua/","zgo2/pump/sh_pump.lua",[=[
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.3 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Pump = zgo2.Pump or {}
zgo2.Pump.List = zgo2.Pump.List or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e7148e0f569f41a3e44fa5dffd6571349cb1592050df7a9ae768fc87507787c3

/*

	Pumps move water from watertanks to pots
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 67a13298a380dccf89b2305eda39ad91b03404cce2accb5d803e4c693050017b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

*/
function zgo2.Pump.IsInput(Pump,ent)
	if not IsValid(ent) then return false end
	if string.sub(ent:GetClass(),1,14) == "zgo2_watertank" then return true end
	return false
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 82a70acdcd1f5c02d4951d8d69e934190d7caf800ef8dc97bd50990a84035571

function zgo2.Pump.IsOutput(Pump,ent)
	if not IsValid(ent) then return false end
	if ent:GetClass() == "zgo2_pot" and zgo2.Pot.HasHoseConnection(ent) then return true end
	return false
end
]=])

