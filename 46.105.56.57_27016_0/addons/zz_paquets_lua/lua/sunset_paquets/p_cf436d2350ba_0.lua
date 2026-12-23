-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_cf436d2350ba.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/sunseteasy_svmod/lua/","svmod/gui/editor/cl_general.lua",[=[
function SVMOD:EDITOR_General(panel, veh)
	panel:Clear()

	local bottomPanel = vgui.Create("DPanel", panel)
	bottomPanel:Dock(BOTTOM)
	bottomPanel:SetSize(0, 30)
	bottomPanel:SetPaintBackground(false)

	local authorTextBox
	local workshopTextBox

	local addButton = SVMOD:CreateButton(bottomPanel, "SAVE", function()
		local tab = table.Copy(veh.SV_Data)

		tab.Timestamp = nil
		tab.Author.Name = authorTextBox:GetValue()
		tab.Author.SteamID64 = LocalPlayer():SteamID64()
		tab.WorkshopID = workshopTextBox:GetValue()

		for _, v in ipairs(tab.FlashingLights) do
			if v.Sprite then
				v.Sprite.CurrentAngle = nil
			end

			if v.SpriteCircle then
				v.SpriteCircle.CurrentAngle = nil
			end
		end

		local name = "Unknown"
		for _, vehData in ipairs(SVMOD:GetVehicleList()) do
			if vehData.Model == veh:GetModel() then
				name = vehData.Name .. " (" .. vehData.Category .. ")"
				break
			end
		end

		HTTP({
			url = "https://api.svmod.com/add_vehicle.php",
			method = "POST",
			body = util.TableToJSON({
				name = name,
				model = veh:GetModel(),
				json = util.TableToJSON(tab),
				version = tostring(SVMOD.FCFG.DataVersion),
				serial = SVMOD.CFG.Contributor.Key,
				enterpriseID = SVMOD.CFG.Contributor.EnterpriseID
			}),
			success = function(code, body)
				if code == 200 then
					notification.AddLegacy("Data was sent successfully.", NOTIFY_GENERIC, 5)

					SVMOD:SetAddonState(false)
					timer.Simple(1, function()
						SVMOD:SetAddonState(true)
					end)
				else
					notification.AddLegacy("Invalid API key.", NOTIFY_ERROR, 5)
				end

				if IsValid(panel:GetParent()) then
					panel:GetParent():ManualClose()
				end
			end,
			failed = function()
				notification.AddLegacy("Server does not respond.", NOTIFY_ERROR, 5)
			end
		})
	end)
	addButton:Dock(RIGHT)

	local focusButton = SVMOD:CreateButton(bottomPanel, "FOCUS", function(btn)
		local frame = panel:GetParent()

		if btn:GetText() == "UNFOCUS" then
			frame:DisableFocus()
			btn:SetText("FOCUS")
		else
			frame:EnableFocus()
			btn:SetText("UNFOCUS")
		end
	end)
	focusButton:Dock(RIGHT)
	focusButton:DockMargin(0, 0, 10, 0)

	SVMOD:CreateTitle(panel, "INFORMATIONS")

	local function createField(name, value)
		local authorPanel = vgui.Create("DPanel", panel)
		authorPanel:Dock(TOP)
		authorPanel:DockMargin(0, 4, 0, 4)
		authorPanel:SetSize(0, 30)
		authorPanel:SetPaintBackground(false)

		local label = vgui.Create("DLabel", authorPanel)
		label:SetPos(2, 4)
		label:SetFont("SV_Calibri18")
		label:SetText(name)
		label:SizeToContents()

		textBox = SVMOD:CreateTextboxPanel(authorPanel, name)
		textBox:SetValue(value or "")

		return textBox
	end

	authorTextBox = createField(language.GetPhrase("svmod.vehicles.author"), veh.SV_Data.Author.Name or "")
	workshopTextBox = createField(language.GetPhrase("svmod.editor.workshop"), veh.SV_Data.WorkshopID or "")

	local label = vgui.Create("DLabel", panel)
	label:Dock(TOP)
	label:DockMargin(0, 5, 0, 0)
	label:SetFont("SV_Calibri18")
	if SVMOD.CFG.Contributor.EnterpriseID == 0 then
		label:SetText(language.GetPhrase("svmod.editor.dbpublic"))
	else
		label:SetText(language.GetPhrase("svmod.editor.dbprivate") .. SVMOD.CFG.Contributor.EnterpriseID .. ").")
	end
	label:SizeToContents()

	local title = SVMOD:CreateTitle(panel, "TOOLS")
	title:DockMargin(0, 30, 0, 0)

	local blinkerPanel = vgui.Create("DPanel", panel)
	blinkerPanel:Dock(TOP)
	blinkerPanel:SetSize(0, 35)
	blinkerPanel:SetPaintBackground(false)

	local function symmetric(tab)
		for k, v in pairs(tab) do
			if istable(v) then
				symmetric(v)
			elseif isvector(v) then
				tab[k].x = -v.x
			end
		end
	end

	local blinkerButton = SVMOD:CreateButton(blinkerPanel, "COPY LEFT BLINKERS TO RIGHT", function()
		for _, l in ipairs(veh.SV_Data.Blinkers.LeftLights) do
			local tab = SVMOD:DeepCopy(l)
			symmetric(tab)
			table.insert(veh.SV_Data.Blinkers.RightLights, tab)
		end
	end)
	blinkerButton:SetSize(340, 0)
	blinkerButton:Dock(LEFT)

	local blinkerButton = SVMOD:CreateButton(blinkerPanel, "COPY RIGHT BLINKERS TO LEFT", function()
		for _, l in ipairs(veh.SV_Data.Blinkers.RightLights) do
			local tab = SVMOD:DeepCopy(l)
			symmetric(tab)
			table.insert(veh.SV_Data.Blinkers.LeftLights, tab)
		end
	end)
	blinkerButton:SetSize(340, 0)
	blinkerButton:Dock(RIGHT)

	local blinkerButton = SVMOD:CreateButton(panel, "COPY BRAKE TO HEADLIGHTS", function()
		for _, l in ipairs(veh.SV_Data.Back.BrakeLights) do
			local tab = SVMOD:DeepCopy(l)
			table.insert(veh.SV_Data.Headlights, tab)
		end
		surface.PlaySound("buttons/button14.wav")
		notification.AddLegacy("Brake lights copied to headlights.", NOTIFY_GENERIC, 3)
	end)
	blinkerButton:SetSize(0, 35)
	blinkerButton:Dock(TOP)
	blinkerButton:DockMargin(0, 10, 0, 0)

	local blinkerButton = SVMOD:CreateButton(panel, "COPY BRAKE TO REVERSING", function()
		for _, l in ipairs(veh.SV_Data.Back.BrakeLights) do
			local tab = SVMOD:DeepCopy(l)
			table.insert(veh.SV_Data.Back.ReversingLights, tab)
		end
		surface.PlaySound("buttons/button14.wav")
		notification.AddLegacy("Brake lights copied to reversing lights.", NOTIFY_GENERIC, 3)
	end)
	blinkerButton:SetSize(0, 35)
	blinkerButton:Dock(TOP)
	blinkerButton:DockMargin(0, 10, 0, 0)
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/editor/cl_lights.lua",[=[
local function createNumSlidePanel(panel, name, defaultValue, minValue, maxValue)
	local numSlider = SVMOD:CreateNumSlidePanel(panel, name, function() end)
	numSlider:SetSize(400, 30)
	numSlider:SetValue(defaultValue)
	numSlider:SetMinValue(minValue)
	numSlider:SetMaxValue(maxValue)
	numSlider:SetUnit(" ")
	numSlider:SetRealTime(true)

	return numSlider
end

local function projectedTexturePanel(panel, data)
	local title = SVMOD:CreateTitle(panel, "LOCAL POSITIONS")
	local button = SVMOD:CreateButton(title, "EyePos", function()
		local trace = LocalPlayer():GetEyeTrace()

		if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
			data.Position = trace.Entity:WorldToLocal(trace.HitPos)
		end
	end)
	button:Dock(RIGHT)

	local xPositionNumSlider = createNumSlidePanel(panel, "X Position", data.Position.x, -200, 200)
	xPositionNumSlider:SetFunction(function(val)
		data.Position.x = val
	end)

	local yPositionNumSlider = createNumSlidePanel(panel, "Y Position", data.Position.y, -200, 200)
	yPositionNumSlider:SetFunction(function(val)
		data.Position.y = val
	end)

	local zPositionNumSlider = createNumSlidePanel(panel, "Z Position", data.Position.z, -200, 200)
	zPositionNumSlider:SetFunction(function(val)
		data.Position.z = val
	end)

	local title = SVMOD:CreateTitle(panel, "ANGLES")
	title:DockMargin(0, 30, 0, 0)

	local xAngleNumSlider = createNumSlidePanel(panel, "Y Angle", data.Angles.x, -180, 180)
	xAngleNumSlider:SetFunction(function(val)
		data.Angles.x = val
	end)

	local yAngleNumSlider = createNumSlidePanel(panel, "P Angle", data.Angles.y, -180, 180)
	yAngleNumSlider:SetFunction(function(val)
		data.Angles.y = val
	end)

	local zAngleNumSlider = createNumSlidePanel(panel, "R Angle", data.Angles.z, -180, 180)
	zAngleNumSlider:SetFunction(function(val)
		data.Angles.z = val
	end)

	local title = SVMOD:CreateTitle(panel, "OTHERS")
	title:DockMargin(0, 30, 0, 0)

	local colorMixer = vgui.Create("DColorMixer", panel)
	colorMixer:Dock(TOP)
	colorMixer:DockMargin(0, 0, 0, 10)
	colorMixer:SetSize(0, 69)
	colorMixer:SetPalette(false)
	colorMixer:SetAlphaBar(false)
	colorMixer:SetWangs(true)
	colorMixer:SetColor(data.Color)
	colorMixer.ValueChanged = function(self, color)
		-- for _, l in ipairs(LightList:GetSelected()) do
			data.Color = color
		-- end
	end

	local sizeNumSlider = createNumSlidePanel(panel, "Size", data.Size, 0, 2000)
	sizeNumSlider:SetFunction(function(val)
		data.Size = val
	end)

	local fovNumSlider = createNumSlidePanel(panel, "FOV", data.FOV, 0, 360)
	fovNumSlider:SetFunction(function(val)
		data.FOV = val
	end)
end

local function spritePanel(panel, data, hasAnim)
	local xPositionNumSlider, yPositionNumSlider, zPositionNumSlider

	local title = SVMOD:CreateTitle(panel, "LOCAL POSITIONS")
	local button = SVMOD:CreateButton(title, "EyePos", function()
		local trace = LocalPlayer():GetEyeTrace()

		if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
			data.Position = trace.Entity:WorldToLocal(trace.HitPos)

			xPositionNumSlider:SetValue(data.Position.x)
			yPositionNumSlider:SetValue(data.Position.y)
			zPositionNumSlider:SetValue(data.Position.z)
		end
	end)
	button:Dock(RIGHT)

	xPositionNumSlider = createNumSlidePanel(panel, "X Position", data.Position.x, -200, 200)
	xPositionNumSlider:SetFunction(function(val)
		data.Position.x = val
	end)

	yPositionNumSlider = createNumSlidePanel(panel, "Y Position", data.Position.y, -200, 200)
	yPositionNumSlider:SetFunction(function(val)
		data.Position.y = val
	end)

	zPositionNumSlider = createNumSlidePanel(panel, "Z Position", data.Position.z, -200, 200)
	zPositionNumSlider:SetFunction(function(val)
		data.Position.z = val
	end)

	local title = SVMOD:CreateTitle(panel, "OTHERS")
	title:DockMargin(0, 30, 0, 0)

	local colorMixer = vgui.Create("DColorMixer", panel)
	colorMixer:Dock(TOP)
	colorMixer:DockMargin(0, 0, 0, 10)
	colorMixer:SetSize(0, 69)
	colorMixer:SetPalette(false)
	colorMixer:SetAlphaBar(false)
	colorMixer:SetWangs(true)
	colorMixer:SetColor(data.Color)
	colorMixer.ValueChanged = function(self, color)
		-- for _, l in ipairs(LightList:GetSelected()) do
			data.Color = color
		-- end
	end

	local widthNumSlider = createNumSlidePanel(panel, "Width", data.Width or 20, 0, 100)
	widthNumSlider:SetFunction(function(val)
		data.Width = val
	end)

	local heightNumSlider = createNumSlidePanel(panel, "Height", data.Height or 20, 0, 100)
	heightNumSlider:SetFunction(function(val)
		data.Height = val
	end)

	if hasAnim then
		local title = SVMOD:CreateTitle(panel, "ANIMATIONS")
		title:DockMargin(0, 30, 0, 0)

		local activeTimeNumSlider = createNumSlidePanel(panel, "Active time", data.ActiveTime or 0, 0, 5)
		activeTimeNumSlider:SetFunction(function(val)
			data.ActiveTime = val
		end)

		local hiddenTimeNumSlider = createNumSlidePanel(panel, "Hidden time", data.HiddenTime or 0, 0, 5)
		hiddenTimeNumSlider:SetFunction(function(val)
			data.HiddenTime = val
		end)

		local offsetTimeNumSlider = createNumSlidePanel(panel, "Offset time", data.OffsetTime or 0, 0, 5)
		offsetTimeNumSlider:SetFunction(function(val)
			data.OffsetTime = val
		end)
	end
end

local function spriteLinePanel(panel, data)
	local xPositionNumSlider1, yPositionNumSlider1, zPositionNumSlider1
	local xPositionNumSlider2, yPositionNumSlider2, zPositionNumSlider2
	local xPositionNumSlider3, yPositionNumSlider3, zPositionNumSlider3

	local title = SVMOD:CreateTitle(panel, "LOCAL POSITIONS 1")
	local button = SVMOD:CreateButton(title, "EyePos", function()
		local trace = LocalPlayer():GetEyeTrace()

		if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
			data.Position1 = trace.Entity:WorldToLocal(trace.HitPos)

			xPositionNumSlider1:SetValue(data.Position1.x)
			yPositionNumSlider1:SetValue(data.Position1.y)
			zPositionNumSlider1:SetValue(data.Position1.z)
		end
	end)
	button:Dock(RIGHT)

	xPositionNumSlider1 = createNumSlidePanel(panel, "X Position", data.Position1.x, -200, 200)
	xPositionNumSlider1:SetFunction(function(val)
		data.Position1.x = val
	end)

	yPositionNumSlider1 = createNumSlidePanel(panel, "Y Position", data.Position1.y, -200, 200)
	yPositionNumSlider1:SetFunction(function(val)
		data.Position1.y = val
	end)

	zPositionNumSlider1 = createNumSlidePanel(panel, "Z Position", data.Position1.z, -200, 200)
	zPositionNumSlider1:SetFunction(function(val)
		data.Position1.z = val
	end)

	local title = SVMOD:CreateTitle(panel, "LOCAL POSITIONS 2")
	title:DockMargin(0, 30, 0, 0)
	SVMOD:CreateButton(title, "EyePos", function()
		local trace = LocalPlayer():GetEyeTrace()

		if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
			data.Position2 = trace.Entity:WorldToLocal(trace.HitPos)

			xPositionNumSlider2:SetValue(data.Position2.x)
			yPositionNumSlider2:SetValue(data.Position2.y)
			zPositionNumSlider2:SetValue(data.Position2.z)
		end
	end):Dock(RIGHT)
	SVMOD:CreateButton(title, "Align", function()
		local trace = LocalPlayer():GetEyeTrace()

		if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
			local vect = data.Position3 - data.Position1
			data.Position2.x = data.Position1.x + (vect.x / 2)
			data.Position2.y = data.Position1.y + (vect.y / 2)
			data.Position2.z = data.Position1.z + (vect.z / 2)

			xPositionNumSlider2:SetValue(data.Position2.x)
			yPositionNumSlider2:SetValue(data.Position2.y)
			zPositionNumSlider2:SetValue(data.Position2.z)
		end
	end):Dock(RIGHT)

	xPositionNumSlider2 = createNumSlidePanel(panel, "X Position", data.Position2.x, -200, 200)
	xPositionNumSlider2:SetFunction(function(val)
		data.Position2.x = val
	end)

	yPositionNumSlider2 = createNumSlidePanel(panel, "Y Position", data.Position2.y, -200, 200)
	yPositionNumSlider2:SetFunction(function(val)
		data.Position2.y = val
	end)

	zPositionNumSlider2 = createNumSlidePanel(panel, "Z Position", data.Position2.z, -200, 200)
	zPositionNumSlider2:SetFunction(function(val)
		data.Position2.z = val
	end)

	local title = SVMOD:CreateTitle(panel, "LOCAL POSITIONS 3")
	title:DockMargin(0, 30, 0, 0)
	local button = SVMOD:CreateButton(title, "EyePos", function()
		local trace = LocalPlayer():GetEyeTrace()

		if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
			data.Position3 = trace.Entity:WorldToLocal(trace.HitPos)

			xPositionNumSlider3:SetValue(data.Position3.x)
			yPositionNumSlider3:SetValue(data.Position3.y)
			zPositionNumSlider3:SetValue(data.Position3.z)
		end
	end)
	button:Dock(RIGHT)

	xPositionNumSlider3 = createNumSlidePanel(panel, "X Position", data.Position3.x, -200, 200)
	xPositionNumSlider3:SetFunction(function(val)
		data.Position3.x = val
	end)

	yPositionNumSlider3 = createNumSlidePanel(panel, "Y Position", data.Position3.y, -200, 200)
	yPositionNumSlider3:SetFunction(function(val)
		data.Position3.y = val
	end)

	zPositionNumSlider3 = createNumSlidePanel(panel, "Z Position", data.Position3.z, -200, 200)
	zPositionNumSlider3:SetFunction(function(val)
		data.Position3.z = val
	end)

	local title = SVMOD:CreateTitle(panel, "OTHERS")
	title:DockMargin(0, 30, 0, 0)

	local colorMixer = vgui.Create("DColorMixer", panel)
	colorMixer:Dock(TOP)
	colorMixer:DockMargin(0, 0, 0, 10)
	colorMixer:SetSize(0, 69)
	colorMixer:SetPalette(false)
	colorMixer:SetAlphaBar(false)
	colorMixer:SetWangs(true)
	colorMixer:SetColor(data.Color)
	colorMixer.ValueChanged = function(self, color)
		data.Color = color
	end

	local widthNumSlider = createNumSlidePanel(panel, "Width", data.Width or 20, 0, 100)
	widthNumSlider:SetFunction(function(val)
		data.Width = val
	end)

	local heightNumSlider = createNumSlidePanel(panel, "Height", data.Height or 20, 0, 100)
	heightNumSlider:SetFunction(function(val)
		data.Height = val
	end)

	local countNumSlider = createNumSlidePanel(panel, "Count", data.Count, 1, 100)
	countNumSlider:SetFunction(function(val)
		data.Count = val
	end)
end

local function spriteCirclePanel(panel, data, hasAnim)
	local title = SVMOD:CreateTitle(panel, "LOCAL POSITIONS")
	local button = SVMOD:CreateButton(title, "EyePos", function()
		local trace = LocalPlayer():GetEyeTrace()

		if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
			data.Position = trace.Entity:WorldToLocal(trace.HitPos)
		end
	end)
	button:Dock(RIGHT)

	local xPositionNumSlider = createNumSlidePanel(panel, "X Position", data.Position.x, -200, 200)
	xPositionNumSlider:SetFunction(function(val)
		data.Position.x = val
	end)

	local yPositionNumSlider = createNumSlidePanel(panel, "Y Position", data.Position.y, -200, 200)
	yPositionNumSlider:SetFunction(function(val)
		data.Position.y = val
	end)

	local zPositionNumSlider = createNumSlidePanel(panel, "Z Position", data.Position.z, -200, 200)
	zPositionNumSlider:SetFunction(function(val)
		data.Position.z = val
	end)

	local title = SVMOD:CreateTitle(panel, "OTHERS")
	title:DockMargin(0, 30, 0, 0)

	local colorMixer = vgui.Create("DColorMixer", panel)
	colorMixer:Dock(TOP)
	colorMixer:DockMargin(0, 0, 0, 10)
	colorMixer:SetSize(0, 69)
	colorMixer:SetPalette(false)
	colorMixer:SetAlphaBar(false)
	colorMixer:SetWangs(true)
	colorMixer:SetColor(data.Color)
	colorMixer.ValueChanged = function(self, color)
		-- for _, l in ipairs(LightList:GetSelected()) do
			data.Color = color
		-- end
	end

	local widthNumSlider = createNumSlidePanel(panel, "Width", data.Width or 20, 0, 100)
	widthNumSlider:SetFunction(function(val)
		data.Width = val
	end)

	local heightNumSlider = createNumSlidePanel(panel, "Height", data.Height or 20, 0, 100)
	heightNumSlider:SetFunction(function(val)
		data.Height = val
	end)

	local radiusNumSlider = createNumSlidePanel(panel, "Radius", data.Radius, 1, 100)
	radiusNumSlider:SetFunction(function(val)
		data.Radius = val
	end)

	local speedNumSlider = createNumSlidePanel(panel, "Speed", data.Speed, 0, 4)
	speedNumSlider:SetFunction(function(val)
		data.Speed = val
	end)

	if hasAnim then
		local title = SVMOD:CreateTitle(panel, "ANIMATIONS")
		title:DockMargin(0, 30, 0, 0)

		local activeTimeNumSlider = createNumSlidePanel(panel, "Active time", data.ActiveTime or 0, 0, 5)
		activeTimeNumSlider:SetFunction(function(val)
			data.ActiveTime = val
		end)

		local hiddenTimeNumSlider = createNumSlidePanel(panel, "Hidden time", data.HiddenTime or 0, 0, 5)
		hiddenTimeNumSlider:SetFunction(function(val)
			data.HiddenTime = val
		end)

		local offsetTimeNumSlider = createNumSlidePanel(panel, "Offset time", data.OffsetTime or 0, 0, 5)
		offsetTimeNumSlider:SetFunction(function(val)
			data.OffsetTime = val
		end)
	end
end

function SVMOD:EDITOR_Lights(panel, data, veh, hasAnim)
	panel:Clear()

	local listView = SVMOD:CreateListView(panel)
	listView:SetWidth(100, 0)
	listView:SetHideHeaders(true)
	listView:Dock(LEFT)
	listView:DockMargin(0, 0, 20, 0)
	listView:AddColumn("ID")
	listView:SetMultiSelect(false)

	local bottomPanel = vgui.Create("DPanel", panel)
	bottomPanel:Dock(BOTTOM)
	bottomPanel:SetSize(0, 30)
	bottomPanel:SetPaintBackground(false)

	local centerPanel = vgui.Create("DPanel", panel)
	centerPanel:Dock(FILL)
	centerPanel:SetPaintBackground(false)

	-- -------------------
	--  HOOKS
	-- -------------------

	-- -------------------
	--  FUNCTIONS
	-- -------------------

	local function getType(data)
		if data.ProjectedTexture then
			return " (projected)"
		elseif data.SpriteLine then
			return " (line)"
		elseif data.SpriteCircle then
			return " (circle)"
		end

		return ""
	end

	local function addLight(data)
		local max = 0
		for _, line in pairs(listView:GetLines()) do
			local index = line:GetIndex()
			if index > max then
				max = index
			end
		end

		local line = listView:AddLine(max + 1 .. getType(data))
		line.Data = data

		return line
	end

	local function removeLight(lineID, line)
		local index = line:GetIndex()

		if data[index].ProjectedTexture and IsValid(data[index].ProjectedTexture.Entity) then
			data[index].ProjectedTexture.Entity:Remove()
		end

		table.remove(data, index)

		for _, v in pairs(listView:GetLines()) do
			local i = v:GetIndex()
			if i > index then
				v:SetColumnText(1, i - 1 .. getType(v.Data))
			end
		end

		listView:RemoveLine(lineID)
	end

	local function upLight(index)
		local line = listView:GetLine(index)
		lineIndex = line:GetIndex()

		for _, v in pairs(listView:GetLines()) do
			local tempIndex = v:GetIndex()
			if tempIndex == lineIndex - 1 then
				data[lineIndex], data[tempIndex] = data[tempIndex], data[lineIndex]
				line.Data, v.Data = v.Data, line.Data
				listView:GetLine(tempIndex):SetColumnText(1, tempIndex .. getType(v.Data))
				listView:GetLine(lineIndex):SetColumnText(1, lineIndex .. getType(line.Data))
				break
			end
		end
	end

	local function downLight(index)
		local line = listView:GetLine(index)
		lineIndex = line:GetIndex()

		for _, v in pairs(listView:GetLines()) do
			local tempIndex = v:GetIndex()
			if tempIndex == lineIndex + 1 then
				data[lineIndex], data[tempIndex] = data[tempIndex], data[lineIndex]
				line.Data, v.Data = v.Data, line.Data
				listView:GetLine(tempIndex):SetColumnText(1, tempIndex .. getType(v.Data))
				listView:GetLine(lineIndex):SetColumnText(1, lineIndex .. getType(line.Data))
				break
			end
		end
	end

	-- -------------------
	--  PANELS
	-- -------------------

	listView.OnRowRightClick = function(_, lineID, line)
		local menu = DermaMenu()

		menu:AddOption("Up", function()
			upLight(lineID)
		end):SetIcon("icon16/arrow_up.png")

		menu:AddOption("Down", function()
			downLight(lineID)
		end):SetIcon("icon16/arrow_down.png")

		menu:AddOption("Dupplicate", function()
			if line.Data.ProjectedTexture then
				local index = table.insert(data, {
					ProjectedTexture = SVMOD:DeepCopy(line.Data.ProjectedTexture)
				})
				addLight(data[index])
			end

			if line.Data.Sprite then
				local index = table.insert(data, {
					Sprite = SVMOD:DeepCopy(line.Data.Sprite)
				})
				addLight(data[index])
			end

			if line.Data.SpriteLine then
				local index = table.insert(data, {
					SpriteLine = SVMOD:DeepCopy(line.Data.SpriteLine)
				})
				addLight(data[index])
			end

			if line.Data.SpriteCircle then
				local index = table.insert(data, {
					SpriteCircle = SVMOD:DeepCopy(line.Data.SpriteCircle)
				})
				addLight(data[index])
			end
		end):SetIcon("icon16/page_copy.png")

		menu:AddOption("Symmetric", function()
			if line.Data.ProjectedTexture then
				local index = table.insert(data, {
					ProjectedTexture = SVMOD:DeepCopy(line.Data.ProjectedTexture)
				})
				local tab = addLight(data[index])
				tab.Data.ProjectedTexture.Position.x = -line.Data.ProjectedTexture.Position.x
			end

			if line.Data.Sprite then
				local index = table.insert(data, {
					Sprite = SVMOD:DeepCopy(line.Data.Sprite)
				})
				local tab = addLight(data[index])
				tab.Data.Sprite.Position.x = -line.Data.Sprite.Position.x
			end

			if line.Data.SpriteLine then
				local index = table.insert(data, {
					SpriteLine = SVMOD:DeepCopy(line.Data.SpriteLine)
				})
				local tab = addLight(data[index])
				tab.Data.SpriteLine.Position1.x = -line.Data.SpriteLine.Position1.x
				tab.Data.SpriteLine.Position2.x = -line.Data.SpriteLine.Position2.x
				tab.Data.SpriteLine.Position3.x = -line.Data.SpriteLine.Position3.x
			end

			if line.Data.SpriteCircle then
				local index = table.insert(data, {
					SpriteCircle = SVMOD:DeepCopy(line.Data.SpriteCircle)
				})
				local tab = addLight(data[index])
				tab.Data.SpriteCircle.Position.x = -line.Data.SpriteCircle.Position.x
			end
		end):SetIcon("icon16/arrow_refresh.png")

		if line.Data.Sprite then
			menu:AddOption("Create Projected texture from Sprite", function()
				local pos = line.Data.Sprite.Position
				local index = table.insert(data, {
					ProjectedTexture = {
						Position = Vector(pos.x, pos.y, pos.z),
						Angles = Angle(0, 90, 0),
						Color = Color(255, 255, 255),
						Size = 1000,
						FOV = 110
					}
				})
				addLight(data[index])
			end):SetIcon("icon16/lightbulb_add.png")
		end

		menu:AddOption("Delete", function()
			removeLight(lineID, line)
		end):SetIcon("icon16/cross.png")

		menu:Open()
	end

	local addButton = SVMOD:CreateButton(bottomPanel, "ADD", function()
		local menu = DermaMenu()

		menu:AddOption("Projected texture", function()
			local index = table.insert(data, {
				ProjectedTexture = {
					Position = Vector(0, 0, 0),
					Angles = Angle(0, 90, 0),
					Color = Color(255, 255, 255),
					Size = 1000,
					FOV = 110
				}
			})
			addLight(data[index])
		end):SetIcon("icon16/lightbulb.png")

		menu:AddOption("Sprite", function()
			local index = table.insert(data, {
				Sprite = {
					Position = Vector(0, 0, 0),
					Color = Color(255, 255, 255),
					Width = 25,
					Height = 25,
					ActiveTime = 0,
					HiddenTime = 0,
					OffsetTime = 0
				}
			})
			addLight(data[index])
		end):SetIcon("icon16/lightbulb.png")

		menu:AddOption("Sprite line", function()
			local index = table.insert(data, {
				SpriteLine = {
					Position1 = Vector(0, 0, 0),
					Position2 = Vector(0, 0, 0),
					Position3 = Vector(0, 0, 0),
					Color = Color(255, 255, 255),
					Count = 10,
					Width = 10,
					Height = 10
				}
			})
			addLight(data[index])
		end):SetIcon("icon16/lightbulb.png")

		menu:AddOption("Sprite circle", function()
			local index = table.insert(data, {
				SpriteCircle = {
					Position = Vector(0, 0, 0),
					Color = Color(255, 255, 255),
					Width = 25,
					Height = 25,
					Radius = 15,
					Speed = 0.1,
					ActiveTime = 0,
					HiddenTime = 0,
					OffsetTime = 0
				}
			})
			addLight(data[index])
		end):SetIcon("icon16/lightbulb.png")

		menu:Open()
	end)
	addButton:Dock(RIGHT)

	local reloadButton = SVMOD:CreateButton(bottomPanel, "RELOAD ANIMATIONS", function()
		veh:SV_StopAlphaTimer()
		veh:SV_StartAlphaTimer()
	end)
	reloadButton:Dock(RIGHT)
	reloadButton:SetSize(180, 30)

	for _, light in ipairs(data) do
		if table.Count(light) > 1 then
			SVMOD:PrintConsole(SVMOD.LOG.Warning, "Light with multiple types, please report it!")
		end

		addLight(light)
	end

	listView.OnRowSelected = function(_, _, e)
		centerPanel:Clear()

		if e.Data.ProjectedTexture then
			projectedTexturePanel(centerPanel, e.Data.ProjectedTexture)
		elseif e.Data.Sprite then
			spritePanel(centerPanel, e.Data.Sprite, hasAnim)
		elseif e.Data.SpriteLine then
			if not e.Data.SpriteLine.Position3 then
				e.Data.SpriteLine.Position3 = Vector(0, 0, 0)
				e.Data.SpriteLine.Position3.x = e.Data.SpriteLine.Position2.x
				e.Data.SpriteLine.Position3.y = e.Data.SpriteLine.Position2.y
				e.Data.SpriteLine.Position3.z = e.Data.SpriteLine.Position2.z
			end
			spriteLinePanel(centerPanel, e.Data.SpriteLine)
		elseif e.Data.SpriteCircle then
			spriteCirclePanel(centerPanel, e.Data.SpriteCircle, hasAnim)
		end
	end
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/editor/cl_parts.lua",[=[
function SVMOD:EDITOR_Parts(panel, veh, data)
	panel:Clear()

	local leftPanel = vgui.Create("DPanel", panel)
	leftPanel:Dock(LEFT)
	leftPanel:DockPadding(0, 0, 10, 0)
	leftPanel:SetSize(100, 0)
	leftPanel:SetPaintBackground(false)

	local listView = SVMOD:CreateListView(leftPanel)
	listView:SetHideHeaders(true)
	listView:Dock(FILL)
	listView:AddColumn("ID")
	listView:SetMultiSelect(false)

	local addPart

	local addButton = SVMOD:CreateButton(leftPanel, "ADD", function()
		local index = table.insert(data, {
			Position = Vector(0, 0, 0),
			Angles = Angle(0, 0, 0),
			Type = "engine"
		})
		addPart(data[index])
	end)
	addButton:SetSize(0, 30)
	addButton:Dock(BOTTOM)

	local centerPanel = vgui.Create("DPanel", panel)
	centerPanel:Dock(FILL)
	centerPanel:SetPaintBackground(false)

	local function createNumSlidePanel(name, defaultValue, minValue, maxValue)
		local numSlider = SVMOD:CreateNumSlidePanel(centerPanel, name, function() end)
		numSlider:SetSize(400, 30)
		numSlider:SetValue(defaultValue)
		numSlider:SetMinValue(minValue)
		numSlider:SetMaxValue(maxValue)
		numSlider:SetUnit(" ")
		numSlider:SetRealTime(true)

		return numSlider
	end

	-- -------------------
	--  FUNCTIONS
	-- -------------------

	addPart = function(data)
		local max = 0
		for _, line in pairs(listView:GetLines()) do
			local index = line:GetIndex()
			if index > max then
				max = index
			end
		end

		local line = listView:AddLine(max + 1)
		line.Data = data

		return line
	end

	local function removePart(lineID, line)
		local index = line:GetIndex()

		table.remove(data, index)

		for _, v in pairs(listView:GetLines()) do
			local i = v:GetIndex()
			if i > index then
				v:SetColumnText(1, i - 1)
			end
		end

		listView:RemoveLine(lineID)
	end

	local function upPart(index)
		local line = listView:GetLine(index)
		lineIndex = line:GetIndex()

		for _, v in pairs(listView:GetLines()) do
			local tempIndex = v:GetIndex()
			if tempIndex == lineIndex - 1 then
				data[lineIndex], data[tempIndex] = data[tempIndex], data[lineIndex]
				line.Data, v.Data = v.Data, line.Data
				listView:GetLine(tempIndex):SetColumnText(1, tempIndex)
				listView:GetLine(lineIndex):SetColumnText(1, lineIndex)
				break
			end
		end
	end

	local function downPart(index)
		local line = listView:GetLine(index)
		lineIndex = line:GetIndex()

		for _, v in pairs(listView:GetLines()) do
			local tempIndex = v:GetIndex()
			if tempIndex == lineIndex + 1 then
				data[lineIndex], data[tempIndex] = data[tempIndex], data[lineIndex]
				line.Data, v.Data = v.Data, line.Data
				listView:GetLine(tempIndex):SetColumnText(1, tempIndex)
				listView:GetLine(lineIndex):SetColumnText(1, lineIndex)
				break
			end
		end
	end

	for _, v in ipairs(data) do
		addPart(v)
	end

	listView.OnRowRightClick = function(_, lineID, line)
		local menu = DermaMenu()

		menu:AddOption("Up", function()
			upPart(lineID)
		end):SetIcon("icon16/arrow_up.png")

		menu:AddOption("Down", function()
			downPart(lineID)
		end):SetIcon("icon16/arrow_down.png")

		menu:AddOption("Symmetric", function()
			local index = table.insert(data, {
				Position = Vector(-line.Data.Position.x, line.Data.Position.y, line.Data.Position.z),
				Angles = Angle(line.Data.Angles.x, line.Data.Angles.y, line.Data.Angles.z),
				Type = "engine"
			})

			addPart(data[index])

			newPart = data[index]

			newPart.Angles.z = line.Data.Angles.z - 180
			if newPart.Angles.z < -180 then
				newPart.Angles.z = 180 - (newPart.Angles.z + 180)
			end
		end):SetIcon("icon16/arrow_refresh.png")

		menu:AddOption("Delete", function()
			removePart(lineID, line)
		end):SetIcon("icon16/cross.png")

		menu:Open()
	end

	local lastRowSelected

	listView.OnRowSelected = function(_, _, e)
		centerPanel:Clear()

		e.Data.Health = 100
		if lastRowSelected and lastRowSelected.Data then
			lastRowSelected.Data.Health = 50
		end
		lastRowSelected = e

		local title = SVMOD:CreateTitle(centerPanel, "SETTINGS")
		title:DockMargin(0, 5, 0, 0)

		local wheelType

		SVMOD:CreateSettingPanel(centerPanel, "Part type", {
			{
				Name = "Engine",
				Color = Color(59, 217, 85),
				HoverColor = Color(156, 255, 161),
				IsSelected = (e.Data.Type == "engine"),
				DoClick = function()
					wheelType:Hide()
					e.Data.Type = "engine"
				end
			},
			{
				Name = "Wheel",
				Color = Color(59, 217, 85),
				HoverColor = Color(156, 255, 161),
				IsSelected = string.StartWith(e.Data.Type, "wheel"),
				DoClick = function()
					e.Data.Type = "wheel_fl"
					wheelType:Show()
				end
			}
		})

		wheelType = SVMOD:CreateSettingPanel(centerPanel, "Wheel type", {
			{
				Name = "Front Left",
				Color = Color(59, 217, 85),
				HoverColor = Color(156, 255, 161),
				IsSelected = (not string.StartWith(e.Data.Type, "wheel")) or (e.Data.Type == "wheel_fl"),
				DoClick = function()
					e.Data.Type = "wheel_fl"
				end
			},
			{
				Name = "Front Right",
				Color = Color(59, 217, 85),
				HoverColor = Color(156, 255, 161),
				IsSelected = (e.Data.Type == "wheel_fr"),
				DoClick = function()
					e.Data.Type = "wheel_fr"
				end
			},
			{
				Name = "Rear Left",
				Color = Color(59, 217, 85),
				HoverColor = Color(156, 255, 161),
				IsSelected = (e.Data.Type == "wheel_rl"),
				DoClick = function()
					e.Data.Type = "wheel_rl"
				end
			},
			{
				Name = "Rear Right",
				Color = Color(59, 217, 85),
				HoverColor = Color(156, 255, 161),
				IsSelected = (e.Data.Type == "wheel_rr"),
				DoClick = function()
					e.Data.Type = "wheel_rr"
				end
			}
		})
		if not string.StartWith(e.Data.Type, "wheel") then
			wheelType:Hide()
		end

		title = SVMOD:CreateTitle(centerPanel, "LOCAL POSITIONS")
		title:DockMargin(0, 30, 0, 0)

		local button = SVMOD:CreateButton(title, "EyePos", function()
			local trace = LocalPlayer():GetEyeTrace()

			if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
				e.Data.Position = trace.Entity:WorldToLocal(trace.HitPos)

				xPositionNumSlider:SetValue(e.Data.Position.x)
				yPositionNumSlider:SetValue(e.Data.Position.y)
				zPositionNumSlider:SetValue(e.Data.Position.z)
			end
		end)
		button:Dock(RIGHT)

		xPositionNumSlider = createNumSlidePanel("X Position", e.Data.Position.x, -200, 200)
		xPositionNumSlider:SetFunction(function(val)
			e.Data.Position.x = val
		end)

		yPositionNumSlider = createNumSlidePanel("Y Position", e.Data.Position.y, -200, 200)
		yPositionNumSlider:SetFunction(function(val)
			e.Data.Position.y = val
		end)

		zPositionNumSlider = createNumSlidePanel("Z Position", e.Data.Position.z, -200, 200)
		zPositionNumSlider:SetFunction(function(val)
			e.Data.Position.z = val
		end)

		title = SVMOD:CreateTitle(centerPanel, "ANGLES")
		title:DockMargin(0, 30, 0, 0)

		local xAngleNumSlider = createNumSlidePanel("Y Angle", e.Data.Angles.x, -180, 180)
		xAngleNumSlider:SetFunction(function(val)
			e.Data.Angles.x = val
		end)

		local yAngleNumSlider = createNumSlidePanel("P Angle", e.Data.Angles.y, -180, 180)
		yAngleNumSlider:SetFunction(function(val)
			e.Data.Angles.y = val
		end)

		local zAngleNumSlider = createNumSlidePanel("R Angle", e.Data.Angles.z, -180, 180)
		zAngleNumSlider:SetFunction(function(val)
			e.Data.Angles.z = val
		end)
	end

	SVMOD.VehicleRenderedParts = veh

	centerPanel.OnRemove = function()
		SVMOD.VehicleRenderedParts = nil
	end

	for _, v in ipairs(data) do
		v.Health = 50
	end
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/editor/cl_seats.lua",[=[
function SVMOD:EDITOR_Seats(panel, veh)
	panel:Clear()

	local listView = SVMOD:CreateListView(panel)
	listView:SetWidth(100, 0)
	listView:SetHideHeaders(true)
	listView:Dock(LEFT)
	listView:DockMargin(0, 0, 20, 0)
	listView:AddColumn("ID")
	listView:SetMultiSelect(false)

	local bottomPanel = vgui.Create("DPanel", panel)
	bottomPanel:Dock(BOTTOM)
	bottomPanel:SetSize(0, 30)
	bottomPanel:SetPaintBackground(false)

	local centerPanel = vgui.Create("DPanel", panel)
	centerPanel:Dock(FILL)
	centerPanel:SetPaintBackground(false)

	local addSeat

	local addButton = SVMOD:CreateButton(bottomPanel, "Add", function()
		addSeat(Vector(0, 0, 0), Angle(0, 0, 0))
	end)
	addButton:Dock(RIGHT)

	-- -------------------
	--  FUNCTIONS
	-- -------------------

	addSeat = function(position, angles)
		local max = 0
		for _, line in pairs(listView:GetLines()) do
			local index = tonumber(line:GetColumnText(1))
			if index > max then
				max = index
			end
		end

		local line = listView:AddLine(max + 1)
		line.Seat = SVMOD:CreateCSSeat(veh)
		line.Seat:SetParent(veh)
		line.Seat:SetLocalPos(position)
		line.Seat:SetLocalAngles(angles)
		line.Seat:SetColor(Color(255, 255, 255, 150))
		line.Seat:SetRenderMode(RENDERMODE_TRANSCOLOR)
	end

	local function removeSeat(index)
		local line = listView:GetLine(index)
		columnText = tonumber(line:GetColumnText(1))
		if IsValid(line.Seat) then
			line.Seat:Remove()
		end

		for _, v in pairs(listView:GetLines()) do
			local index = tonumber(v:GetColumnText(1))
			if index > columnText then
				v:SetColumnText(1, index - 1)
			end
		end

		listView:RemoveLine(index)
	end

	local function upSeat(index)
		local line = listView:GetLine(index)
		lineIndex = tonumber(line:GetColumnText(1))

		for _, v in pairs(listView:GetLines()) do
			local tempIndex = tonumber(v:GetColumnText(1))
			if IsValid(v.Seat) and tempIndex == lineIndex - 1 then
				line.Seat, v.Seat = v.Seat, line.Seat
				break
			end
		end
	end

	local function downSeat(index)
		local line = listView:GetLine(index)
		lineIndex = tonumber(line:GetColumnText(1))

		for _, v in pairs(listView:GetLines()) do
			local tempIndex = tonumber(v:GetColumnText(1))
			if IsValid(v.Seat) and tempIndex == lineIndex + 1 then
				line.Seat, v.Seat = v.Seat, line.Seat
				break
			end
		end
	end

	local function createNumSlidePanel(panel, name, defaultValue, minValue, maxValue)
		local numSlider = SVMOD:CreateNumSlidePanel(panel, name, function() end)
		numSlider:SetSize(400, 30)
		numSlider:SetValue(defaultValue)
		numSlider:SetMinValue(minValue)
		numSlider:SetMaxValue(maxValue)
		numSlider:SetUnit(" ")
		numSlider:SetRealTime(true)

		return numSlider
	end

	-- -------------------
	--  HOOKS
	-- -------------------

	hook.Add("PreDrawHalos", "SV_Editor_Halo", function()
		local seats = {}

		local _, line = listView:GetSelectedLine()
		if line and IsValid(line.Seat) then
			table.insert(seats, line.Seat)
		end

		halo.Add(seats, Color(255, 0, 0), 2, 2, 1, true, true)
	end)

	listView.OnRemove = function()
		for _, line in pairs(listView:GetLines()) do
			local index = tonumber(line:GetColumnText(1))
			if IsValid(line.Seat) then
				veh.SV_Data.Seats[index] = {
					Position = line.Seat:GetLocalPos(),
					Angles = line.Seat:GetLocalAngles()
				}
				line.Seat:Remove()
			end
		end

		hook.Remove("PreDrawHalos", "SV_Editor_Halo")
	end

	listView.OnRowRightClick = function(_, index, e)
		local menu = DermaMenu()

		menu:AddOption("Up", function()
			upSeat(index)
		end):SetIcon("icon16/arrow_up.png")

		menu:AddOption("Down", function()
			downSeat(index)
		end):SetIcon("icon16/arrow_down.png")

		menu:AddOption("Symmetric", function()
			for _, line in pairs(listView:GetSelected()) do
				local pos = line.Seat:GetLocalPos()
				pos.x = -pos.x
				addSeat(pos, line.Seat:GetLocalAngles())
			end
		end):SetIcon("icon16/arrow_refresh.png")

		menu:AddOption("Delete", function()
			removeSeat(index)
		end):SetIcon("icon16/cross.png")

		menu:Open()
	end

	-- -------------------
	--  PANELS
	-- -------------------

	for _, seat in ipairs(veh.SV_Data.Seats) do
		addSeat(seat.Position, seat.Angles)
	end

	listView.OnRowSelected = function(_, _, e)
		centerPanel:Clear()

		local xPositionNumSlider, yPositionNumSlider, zPositionNumSlider

		local title = SVMOD:CreateTitle(centerPanel, "LOCAL POSITIONS")
		local button = SVMOD:CreateButton(title, "EyePos", function()
			local trace = LocalPlayer():GetEyeTrace()

			if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
				local position = trace.Entity:WorldToLocal(trace.HitPos)
				e.Seat:SetLocalPos(position)

				xPositionNumSlider:SetValue(position.x)
				yPositionNumSlider:SetValue(position.y)
				zPositionNumSlider:SetValue(position.z)
			end
		end)
		button:Dock(RIGHT)

		local currentPos = e.Seat:GetLocalPos()

		xPositionNumSlider = createNumSlidePanel(centerPanel, "X Position", math.Round(currentPos.x), -200, 200)
		xPositionNumSlider:SetFunction(function(val)
			local pos = e.Seat:GetLocalPos()
			e.Seat:SetLocalPos(Vector(val, pos.y, pos.z))
		end)

		yPositionNumSlider = createNumSlidePanel(centerPanel, "Y Position", math.Round(currentPos.y), -200, 200)
		yPositionNumSlider:SetFunction(function(val)
			local pos = e.Seat:GetLocalPos()
			e.Seat:SetLocalPos(Vector(pos.x, val, pos.z))
		end)

		zPositionNumSlider = createNumSlidePanel(centerPanel, "Z Position", math.Round(currentPos.z), -200, 200)
		zPositionNumSlider:SetFunction(function(val)
			local pos = e.Seat:GetLocalPos()
			e.Seat:SetLocalPos(Vector(pos.x, pos.y, val))
		end)

		local title = SVMOD:CreateTitle(centerPanel, "ANGLES")
		title:DockMargin(0, 30, 0, 0)

		local currentAng = e.Seat:GetLocalAngles()

		local xAngleNumSlider = createNumSlidePanel(centerPanel, "Y Angle", math.Round(currentAng.x), -180, 180)
		xAngleNumSlider:SetFunction(function(val)
			local ang = e.Seat:GetLocalAngles()
			e.Seat:SetLocalAngles(Angle(math.floor(val), ang.y, ang.z))
		end)

		local yAngleNumSlider = createNumSlidePanel(centerPanel, "P Angle", math.Round(currentAng.y), -180, 180)
		yAngleNumSlider:SetFunction(function(val)
			local ang = e.Seat:GetLocalAngles()
			e.Seat:SetLocalAngles(Angle(ang.x, math.floor(val), ang.z))
		end)

		local zAngleNumSlider = createNumSlidePanel(centerPanel, "R Angle", math.Round(currentAng.z), -180, 180)
		zAngleNumSlider:SetFunction(function(val)
			local ang = e.Seat:GetLocalAngles()
			e.Seat:SetLocalAngles(Angle(ang.x, ang.y, math.floor(val)))
		end)
	end

	listView:SelectFirstItem()
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/editor/cl_sounds.lua",[=[
function SVMOD:EDITOR_Sounds(panel, data)
	panel:Clear()

	local bottomPanel = vgui.Create("DPanel", panel)
	bottomPanel:Dock(BOTTOM)
	bottomPanel:SetSize(0, 30)
	bottomPanel:SetPaintBackground(false)

	local function createComboBoxPanel(text, choices, fun)
		local comboBoxPanel = vgui.Create("DPanel", panel)
		comboBoxPanel:Dock(TOP)
		comboBoxPanel:DockMargin(0, 4, 0, 4)
		comboBoxPanel:SetSize(0, 30)
		comboBoxPanel:SetPaintBackground(false)

		local label = vgui.Create("DLabel", comboBoxPanel)
		label:SetPos(2, 4)
		label:SetFont("SV_Calibri18")
		label:SetText(text)
		label:SizeToContents()

		local comboBox = vgui.Create("DComboBox", comboBoxPanel)
		comboBox:Dock(RIGHT)
		comboBox:DockMargin(8, 0, 0, 0)
		comboBox:SetSize(300, 0)
		comboBox:SetText("")
		comboBox.OnSelect = function(self, _, val)
			fun(val)
		end

		for _, c in ipairs(choices) do
			comboBox:AddChoice(c)
		end

		return comboBox
	end

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.sounds.sounds"))

	local blinkersComboBox = createComboBoxPanel("Blinkers", { "light", "normal" }, function(val)
		data.Blinkers = val
	end)
	blinkersComboBox:SetValue(data.Blinkers or "normal")

	local hornComboBox = createComboBoxPanel("Horn", { "light", "normal", "heavy" }, function(val)
		data.Horn = val
	end)
	hornComboBox:SetValue(data.Horn or "normal")

	local reversingComboBox = createComboBoxPanel("Reversing", { "" }, function(val)
		data.Reversing = val
	end)
	reversingComboBox:SetValue(data.Reversing or "")

	local sirenComboBox = createComboBoxPanel("Siren", {
		"",
		"american_police", "american_firetruck", "american_ambulance",
		"french_police", "french_gendarmerie", "french_firetruck", "french_ambulance"
	}, function(val)
		data.Siren = val
	end)
	sirenComboBox:SetValue(data.Siren or "")
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/notification/cl_notification.lua",[=[
net.Receive("SV_Notification", function()
	notification.AddLegacy(net.ReadString(), net.ReadInt(4), net.ReadInt(4))
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_contributor.lua",[=[
function SVMOD:GUI_Contributor(panel, data)
	panel:Clear()

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.contributor.contributor"))

	local keyPanel = vgui.Create("DPanel", panel)
	keyPanel:Dock(TOP)
	keyPanel:DockMargin(0, 4, 0, 4)
	keyPanel:SetSize(0, 30)
	keyPanel:SetPaintBackground(false)

	if not game.IsDedicated() then
		local label = vgui.Create("DLabel", keyPanel)
		label:SetPos(2, 4)
		label:SetFont("SV_Calibri18")
		label:SetText(language.GetPhrase("svmod.contributor.api_key"))
		label:SizeToContents()

		local keyTextEntry = vgui.Create("DTextEntry", keyPanel)
		keyTextEntry:Dock(RIGHT)
		keyTextEntry:DockMargin(8, 0, 0, 0)
		keyTextEntry:SetSize(300, 0)
		keyTextEntry.Paint = function(self, w, h)
			surface.SetDrawColor(18, 25, 31)
			surface.DrawRect(0, 0, w, h)

			surface.SetDrawColor(41, 56, 63)
			surface.DrawOutlinedRect(0, 0, w, h)

			draw.SimpleText(self:GetValue(), "SV_Calibri18", 8, h / 2, Color(200, 200, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		keyTextEntry:SetValue(SVMOD.CFG.Contributor.Key or "")

		local subKeyPanel = vgui.Create("DPanel", panel)
		subKeyPanel:Dock(TOP)
		subKeyPanel:DockMargin(0, 4, 0, 4)
		subKeyPanel:SetSize(0, 30)
		subKeyPanel:SetPaintBackground(false)

		local checkedPanel = vgui.Create("DImage", subKeyPanel)
		checkedPanel:SetPos(5, 5)
		checkedPanel:SetSize(24, 24)

		local label = vgui.Create("DLabel", subKeyPanel)
		label:SetPos(39, 8)
		label:SetFont("SV_Calibri18")

		if SVMOD.CFG.Contributor.IsEnabled then
			checkedPanel:SetImageColor(Color(112, 255, 117))
			checkedPanel:SetImage("vgui/svmod/checked.png")

			label:SetColor(Color(112, 255, 117))
			label:SetText(language.GetPhrase("svmod.contributor.contributor_enabled"))
			label:SizeToContents()
		else
			checkedPanel:SetImageColor(Color(255, 112, 112))
			checkedPanel:SetImage("vgui/svmod/invalid.png")

			label:SetColor(Color(255, 112, 112))
			label:SetText(language.GetPhrase("svmod.contributor.contributor_disabled"))
			label:SizeToContents()
		end

		local validButton = SVMOD:CreateButton(subKeyPanel, language.GetPhrase("svmod.update"), function()
			SVMOD.CFG.Contributor.Key = keyTextEntry:GetValue()

			http.Fetch("https://api.svmod.com/check_serial.php?serial=" .. keyTextEntry:GetValue(), function(_, _, _, code)
				if code == 200 then
					SVMOD.CFG.Contributor.IsEnabled = true

					SVMOD:Save()

					if IsValid(panel) then
						SVMOD:GUI_Contributor(panel, data)
					end
				else
					notification.AddLegacy(language.GetPhrase("svmod.contributor.invalid_key"), NOTIFY_ERROR, 5)
				end
			end, function()
				notification.AddLegacy(language.GetPhrase("svmod.server_not_respond"), NOTIFY_ERROR, 5)
			end)
		end)
		validButton:Dock(RIGHT)
	else
		local label = vgui.Create("DLabel", keyPanel)
		label:SetPos(0, 8)
		label:SetFont("SV_Calibri18")
		label:SetColor(Color(255, 112, 112))
		label:SetText(language.GetPhrase("svmod.contributor.single_player_only"))
		label:SizeToContents()
	end

	local title = SVMOD:CreateTitle(panel, "ENTERPRISE")
	title:DockMargin(0, 30, 0, 0)

	local enterprisePanel = vgui.Create("DPanel", panel)
	enterprisePanel:Dock(TOP)
	enterprisePanel:DockMargin(0, 4, 0, 4)
	enterprisePanel:SetSize(0, 30)
	enterprisePanel:SetPaintBackground(false)

	local label = vgui.Create("DLabel", enterprisePanel)
	label:SetPos(2, 4)
	label:SetFont("SV_Calibri18")
	label:SetText("Enterprise ID")
	label:SizeToContents()

	local keyTextEntry = vgui.Create("DTextEntry", enterprisePanel)
	keyTextEntry:Dock(RIGHT)
	keyTextEntry:DockMargin(8, 0, 0, 0)
	keyTextEntry:SetSize(150, 0)
	keyTextEntry.Paint = function(self, w, h)
		surface.SetDrawColor(18, 25, 31)
		surface.DrawRect(0, 0, w, h)

		surface.SetDrawColor(41, 56, 63)
		surface.DrawOutlinedRect(0, 0, w, h)

		draw.SimpleText(self:GetValue(), "SV_Calibri18", 8, h / 2, Color(200, 200, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	keyTextEntry:SetValue(data.EnterpriseID or 0)

	local subKeyPanel = vgui.Create("DPanel", panel)
	subKeyPanel:Dock(TOP)
	subKeyPanel:DockMargin(0, 4, 0, 4)
	subKeyPanel:SetSize(0, 30)
	subKeyPanel:SetPaintBackground(false)

	local validButton = SVMOD:CreateButton(subKeyPanel, language.GetPhrase("svmod.update"), function()
		net.Start("SV_Settings")
		net.WriteString("Contributor")
		net.WriteString("EnterpriseID")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(math.Clamp(keyTextEntry:GetValue(), 0, 65535))
		net.SendToServer()

		SVMOD:SetAddonState(false)
		panel:GetParent():Remove()
		SVMOD:SetAddonState(true)

		panel:GetParent():Remove()
	end)
	validButton:Dock(RIGHT)
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_credits.lua",[=[
function SVMOD:GUI_Credits(panel, data)
	panel:Clear()

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.credits"))

	local function addLabel(authors, text)
		local creditPanel = vgui.Create("DPanel", panel)
		creditPanel:Dock(TOP)
		creditPanel:DockMargin(0, 4, 0, 4)
		creditPanel:SetSize(0, 30)
		creditPanel:SetPaintBackground(false)

		for i, author in ipairs(authors) do
			local authorPanel = vgui.Create("DPanel", creditPanel)
			authorPanel:Dock(LEFT)
			authorPanel:SetPaintBackground(false)

			local name = author.Name
			if i > 1 then
				name = ", " .. author.Name
			end

			local leftLabel = vgui.Create("DLabel", authorPanel)
			leftLabel:SetPos(2, 4)
			leftLabel:SetFont("SV_Calibri18")
			leftLabel:SetText(name)
			leftLabel:SizeToContents()

			surface.SetFont("SV_Calibri18")
			local width = surface.GetTextSize(name)

			if author.SteamID64 then
				local steamButton = vgui.Create("DImageButton", authorPanel)
				steamButton:SetPos(2 + width + 5, 5)
				if author.IsFemale then
					steamButton:SetMaterial("materials/icon16/user_female.png")
				else
					steamButton:SetMaterial("materials/icon16/user.png")
				end
				steamButton:SetSize(16, 16)
				steamButton.DoClick = function()
					gui.OpenURL("http://steamcommunity.com/profiles/" .. author.SteamID64)
				end

				authorPanel:SetSize(width + 16 + 5, 0)
			else
				authorPanel:SetSize(width + 5, 0)
			end
		end

		surface.SetFont("SV_Calibri18")
		local width = surface.GetTextSize(text)

		local rightLabel = vgui.Create("DLabel", creditPanel)
		rightLabel:SetPos(2, 4)
		rightLabel:SetFont("SV_Calibri18")
		rightLabel:SetText(text)
		rightLabel:SizeToContents()

		timer.Simple(FrameTime(), function()
			rightLabel:SetPos(creditPanel:GetSize() - width - 5, 4)
		end)
	end

	addLabel({
		{
			Name = "TomLaVachette",
			SteamID64 = "76561198061601582",
			IsFemale = false,
		}
	}, "Lua Developer")

	addLabel({
		{
			Name = "wow",
			SteamID64 = "76561198084178846",
			IsFemale = false,
		}
	}, "Web Developer")

	addLabel({
		{
			Name = "Hertinox",
			SteamID64 = "76561198250792770",
			IsFemale = false,
		}
	}, "Vehicle Editor Tester")

	addLabel({
		{
			Name = "Nelna",
			SteamID64 = "76561198195818413",
			IsFemale = true,
		}
	}, "Vehicle Editor Tester")

	addLabel({
		{
			Name = "Kaesar",
			SteamID64 = "76561197995988196",
			IsFemale = false,
		}
	}, "Gasoline pistol modeller")

	addLabel({
		{
			Name = "jycxed",
			SteamID64 = "76561198119106746",
			IsFemale = false,
		}
	}, "UI Helper")

	addLabel({
		{
			Name = "SmOkEwOw",
			SteamID64 = "76561198080832770",
			IsFemale = false,
		},
		{
			Name = "Azzen",
			SteamID64 = "76561198065129936",
			IsFemale = false,
		}
	}, "Documentation tool (gdocs)")
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_damage.lua",[=[
function SVMOD:GUI_Damage(panel, data)
	panel:Clear()

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.damage.vehicle_damage"))

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.damage.physics_multiplier"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Damage")
		net.WriteString("PhysicsMultiplier")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.PhysicsMultiplier * 100)
	slide:SetMaxValue(200)
	slide:SetUnit("%")

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.damage.physics_damage"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Damage")
		net.WriteString("BulletMultiplier")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.BulletMultiplier * 100)
	slide:SetMaxValue(200)
	slide:SetUnit("%")

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.damage.chance_carbonise"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Damage")
		net.WriteString("CarbonisedChance")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.CarbonisedChance * 100)
	slide:SetMaxValue(100)
	slide:SetUnit("%")

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.damage.percent_life"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Damage")
		net.WriteString("SmokePercent")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.SmokePercent * 100)
	slide:SetMaxValue(100)
	slide:SetUnit("%")

	local title = SVMOD:CreateTitle(panel, language.GetPhrase("svmod.damage.wheels"))
	title:DockMargin(0, 30, 0, 0)

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.damage.wheel_shot_multiplier"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Damage")
		net.WriteString("WheelShotMultiplier")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.WheelShotMultiplier * 100)
	slide:SetMaxValue(200)
	slide:SetUnit("%")

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.damage.wheel_collision_multiplier"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Damage")
		net.WriteString("WheelCollisionMultiplier")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.WheelCollisionMultiplier * 100)
	slide:SetMaxValue(200)
	slide:SetUnit("%")

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.damage.wheel_time_punctured"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Damage")
		net.WriteString("TimeBeforeWheelIsPunctured")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val)
		net.SendToServer()
	end)
	slide:SetValue(data.TimeBeforeWheelIsPunctured)
	slide:SetMaxValue(300)
	slide:SetUnit(language.GetPhrase("svmod.seconds"))

	local title = SVMOD:CreateTitle(panel, language.GetPhrase("svmod.damage.player_damage"))
	title:DockMargin(0, 30, 0, 0)

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.damage.driver_multiplier"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Damage")
		net.WriteString("DriverMultiplier")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.DriverMultiplier * 100)
	slide:SetMaxValue(200)
	slide:SetUnit("%")

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.damage.passenger_multiplier"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Damage")
		net.WriteString("PassengerMultiplier")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.PassengerMultiplier * 100)
	slide:SetMaxValue(200)
	slide:SetUnit("%")

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.damage.exit_multiplier"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Damage")
		net.WriteString("PlayerExitMultiplier")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.PlayerExitMultiplier * 100)
	slide:SetMaxValue(200)
	slide:SetUnit("%")
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_els.lua",[=[
function SVMOD:GUI_ELS(panel, data)
	panel:Clear()

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.els.flashing"))

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.els.enable_flashing"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.AreFlashingLightsEnabled == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("ELS")
				net.WriteString("AreFlashingLightsEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.AreFlashingLightsEnabled == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("ELS")
				net.WriteString("AreFlashingLightsEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.els.disable_flashing"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.TurnOffFlashingLightsOnExit == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("ELS")
				net.WriteString("TurnOffFlashingLightsOnExit")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.TurnOffFlashingLightsOnExit == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("ELS")
				net.WriteString("TurnOffFlashingLightsOnExit")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.els.time_flashing"), function(val)
		net.Start("SV_Settings")
		net.WriteString("ELS")
		net.WriteString("TimeTurnOffFlashingLights")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val)
		net.SendToServer()
	end)
	slide:SetValue(data.TimeTurnOffFlashingLights)
	slide:SetMaxValue(300)
	slide:SetUnit(language.GetPhrase("svmod.seconds"))

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.els.time_sound"), function(val)
		net.Start("SV_Settings")
		net.WriteString("ELS")
		net.WriteString("TimeTurnOffSound")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val)
		net.SendToServer()
	end)
	slide:SetValue(data.TimeTurnOffSound)
	slide:SetMaxValue(300)
	slide:SetUnit(language.GetPhrase("svmod.seconds"))
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_fuel.lua",[=[
function SVMOD:GUI_Fuel(panel, data)
	panel:Clear()

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.fuel.fuel"))

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.fuel.enable_fuel"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.FuelIsEnabled == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Fuel")
				net.WriteString("IsEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.FuelIsEnabled == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Fuel")
				net.WriteString("IsEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.fuel.consumption_multiplier"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Fuel")
		net.WriteString("Multiplier")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.FuelMultiplier * 100)
	slide:SetMaxValue(200)
	slide:SetUnit("%")

	local title = SVMOD:CreateTitle(panel, language.GetPhrase("svmod.fuel.gas_pump"))
	title:DockMargin(0, 30, 0, 0)

	local pumpList = SVMOD:CreateListView(panel)
	pumpList:AddColumn("ID"):SetWidth(10)
	pumpList:AddColumn(language.GetPhrase("svmod.fuel.model"))
	pumpList:AddColumn("MapCreationID")
	pumpList:AddColumn(language.GetPhrase("svmod.fuel.position"))
	pumpList:AddColumn(language.GetPhrase("svmod.fuel.angles")):SetWidth(20)
	pumpList:AddColumn(language.GetPhrase("svmod.fuel.price")):SetWidth(10)

	pumpList.OnRowRightClick = function(self, _, line)
		local menu = DermaMenu()

		menu:AddOption(language.GetPhrase("svmod.fuel.goto"), function()
			net.Start("SV_Settings_GoToFuelPump")
			net.WriteUInt(tonumber(line:GetColumnText(1)), 5) -- max: 31
			net.SendToServer()
		end):SetIcon("icon16/arrow_in.png")

		menu:Open()
	end

	net.Start("SV_Settings_GetFuelPump")
	net.SendToServer()

	net.Receive("SV_Settings_GetFuelPump", function()
		local count = net.ReadUInt(5) -- max: 31
		for i = 1, count do
			local model = net.ReadString()
			local isCompiled = net.ReadBool()
			local mapCreationID = net.ReadUInt(16) -- max: 65535
			local position = net.ReadVector()
			local angle = net.ReadAngle()
			local price = net.ReadUInt(16) -- max: 65535

			if not isCompiled then
				mapCreationID = -1
			end

			pumpList:AddLine(
				table.Count(pumpList:GetLines()) + 1,
				model,
				mapCreationID,
				position.x .. ", " .. position.y .. ", " .. position.z,
				angle.x .. ", " .. angle.y .. ", " .. angle.z,
				price
			)
		end
	end)

	local bottomPanel = vgui.Create("DPanel", panel)
	bottomPanel:Dock(BOTTOM)
	bottomPanel:DockMargin(0, 4, 0, 4)
	bottomPanel:SetSize(0, 30)
	bottomPanel:SetPaintBackground(false)

	SVMOD:CreateHorizontalLine(panel, BOTTOM)

	local button = SVMOD:CreateButton(bottomPanel, language.GetPhrase("svmod.fuel.get_pistol"), function()
		net.Start("SV_Settings_GetFuelPumpCreatorPistol")
		net.SendToServer()
		panel:GetParent():Remove()
	end)
	button:Dock(RIGHT)
	button:SetSize(280, 0)
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_home.lua",[=[
function SVMOD:GUI_Home(panel, data)
	panel:Clear()

	local function createStatus(status, text)
		if not status then
			status = false
		end

		local statusPanel = vgui.Create("DPanel", panel)
		statusPanel:Dock(TOP)
		statusPanel:DockMargin(0, 2, 0, 0)
		statusPanel:SetSize(0, 30)
		statusPanel:SetPaintBackground(false)

		local checkedPanel = vgui.Create("DImage", statusPanel)
		checkedPanel:SetPos(0, 0)
		checkedPanel:SetSize(24, 24)
		if status then
			checkedPanel:SetImageColor(Color(112, 255, 117))
			checkedPanel:SetImage("vgui/svmod/checked.png")
		else
			checkedPanel:SetImageColor(Color(255, 112, 112))
			checkedPanel:SetImage("vgui/svmod/invalid.png")
		end

		local statusLabel = vgui.Create("DLabel", statusPanel)
		statusLabel:SetPos(35, 2)
		statusLabel:SetFont("SV_Calibri18")
		if status then
			statusLabel:SetColor(Color(112, 255, 117))
		else
			statusLabel:SetColor(Color(255, 112, 112))
		end
		statusLabel:SetText(text)
		statusLabel:SizeToContents()
	end

	local headerPanel = vgui.Create("DPanel", panel)
	headerPanel:Dock(TOP)
	headerPanel:SetSize(0, 20)
	headerPanel:SetPaintBackground(false)

	local titleLabel = vgui.Create("DLabel", headerPanel)
	titleLabel:SetPos(0, 0)
	titleLabel:SetFont("SV_CalibriLight22")
	titleLabel:SetColor(Color(178, 95, 245))
	titleLabel:SetText(language.GetPhrase("svmod.home.home"))
	titleLabel:SizeToContents()

	SVMOD:CreateHorizontalLine(panel)

	if data.Status then
		createStatus(true, language.GetPhrase("svmod.enabled"))
	else
		createStatus(false, language.GetPhrase("svmod.disabled"))
	end

	if SVMOD.FCFG.Version == SVMOD.FCFG.LastVersion then
		createStatus(true, language.GetPhrase("svmod.home.addon_up_to_date"))
	else
		createStatus(false, language.GetPhrase("svmod.home.addon_not_up_to_date") .. " (" .. SVMOD.FCFG.Version .. " - " .. SVMOD.FCFG.LastVersion .. ")")
	end

	if SVMOD.Data and #data.LastVehicleUpdate > 0 then
		createStatus(true, language.GetPhrase("svmod.home.vehicle_up_to_date"))
	else
		createStatus(false, language.GetPhrase("svmod.home.vehicle_not_up_to_date"))
	end

	if #data.ConflictList == 0 then
		createStatus(true, language.GetPhrase("svmod.home.no_conflict"))
	else
		createStatus(false, language.GetPhrase("svmod.home.conflict_detected") .. " : " .. data.ConflictList)
	end

	local vehicleLoadedCount = 0
	if SVMOD.Data then
		vehicleLoadedCount = table.Count(SVMOD.Data)
	end
	local vehicleIncompatibleCount = table.Count(SVMOD:GetVehicleList()) - vehicleLoadedCount

	local loadedText
	if vehicleLoadedCount > 1 then
		loadedText = string.format(language.GetPhrase("svmod.home.vehicle_plurial_loaded"), vehicleLoadedCount)
	else
		loadedText = string.format(language.GetPhrase("svmod.home.vehicle_loaded"), vehicleLoadedCount)
	end

	local incompatibleText
	if vehicleIncompatibleCount > 1 then
		incompatibleText = string.format(language.GetPhrase("svmod.home.vehicle_plurial_incompatible"), vehicleIncompatibleCount)
	else
		incompatibleText = string.format(language.GetPhrase("svmod.home.vehicle_incompatible"), vehicleIncompatibleCount)
	end

	if vehicleIncompatibleCount == 0 then
		createStatus(true, loadedText .. ", " .. incompatibleText)
	else
		createStatus(false, loadedText .. ", " .. incompatibleText)
	end

	SVMOD:CreateHorizontalLine(panel)

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.home.enable_svmod"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.Status == true),
			DoClick = function()
				SVMOD:SetAddonState(true)
				panel:GetParent():Remove()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.Status == false),
			DoClick = function()
				SVMOD:SetAddonState(false)
				panel:GetParent():Remove()
			end
		}
	})

	local perfMode = 0
	if SVMOD.CFG.Lights.DrawProjectedLights then
		if not SVMOD.CFG.Lights.DrawShadows then
			perfMode = 1
		else
			perfMode = 2
		end
	end

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.home.performance"), {
		{
			Name = language.GetPhrase("svmod.home.high"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (perfMode == 2),
			DoClick = function()
				SVMOD.CFG.Lights.DrawProjectedLights = true
				SVMOD.CFG.Lights.DrawShadows = true
				SVMOD.CFG.Damage.DrawSmoke = true

				SVMOD:Save()
			end
		},
		{
			Name = language.GetPhrase("svmod.home.normal"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (perfMode == 1),
			DoClick = function()
				SVMOD.CFG.Lights.DrawProjectedLights = true
				SVMOD.CFG.Lights.DrawShadows = false
				SVMOD.CFG.Damage.DrawSmoke = true

				SVMOD:Save()
			end
		},
		{
			Name = language.GetPhrase("svmod.home.low"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (perfMode == 0),
			DoClick = function()
				SVMOD.CFG.Lights.DrawProjectedLights = false
				SVMOD.CFG.Lights.DrawShadows = false
				SVMOD.CFG.Damage.DrawSmoke = false

				SVMOD:Save()
			end
		}
	})

	SVMOD:CreateHorizontalLine(panel)

	local bottomPanel = vgui.Create("DPanel", panel)
	bottomPanel:Dock(TOP)
	bottomPanel:DockMargin(0, 4, 0, 4)
	bottomPanel:SetSize(0, 30)
	bottomPanel:SetPaintBackground(false)

	SVMOD:CreateButton(bottomPanel, language.GetPhrase("svmod.home.support"), function()
		gui.OpenURL("https://discord.svmod.com")
	end)

	local resetButton = SVMOD:CreateButton(bottomPanel, language.GetPhrase("svmod.reset"), function(self)
		if self:GetText() == language.GetPhrase("svmod.home.confirm") then
			net.Start("SV_Settings_HardReset")
			net.WriteBool(true) -- anti netscan
			net.SendToServer()

			panel:GetParent():Remove()
		else
			self:SetText(language.GetPhrase("svmod.home.confirm"))
		end
	end)
	resetButton:DockMargin(6, 0, 0, 0)

	surface.SetFont("SV_Calibri18")
	local firstWidth = surface.GetTextSize(language.GetPhrase("svmod.home.developped_with"))
	local secondWidth = surface.GetTextSize(language.GetPhrase("svmod.home.by"))

	local firstLabel = vgui.Create("DLabel", bottomPanel)
	firstLabel:SetFont("SV_Calibri18")
	firstLabel:SetText(language.GetPhrase("svmod.home.developped_with"))
	firstLabel:SizeToContents()

	local secondLabel = vgui.Create("DLabel", bottomPanel)
	secondLabel:SetFont("SV_Calibri18")
	secondLabel:SetColor(Color(173, 48, 43))
	secondLabel:SetText("♥")
	secondLabel:SizeToContents()

	local thirdLabel = vgui.Create("DLabel", bottomPanel)
	thirdLabel:SetFont("SV_Calibri18")
	thirdLabel:SetText(language.GetPhrase("svmod.home.by"))
	thirdLabel:SizeToContents()

	timer.Simple(FrameTime(), function()
		if IsValid(firstLabel) and IsValid(secondLabel) and IsValid(thirdLabel) and IsValid(bottomPanel) then
			firstLabel:SetPos(bottomPanel:GetSize() - firstWidth - 20 - secondWidth - 5, 4)
			secondLabel:SetPos(bottomPanel:GetSize() - 14 - secondWidth - 5, 4)
			thirdLabel:SetPos(bottomPanel:GetSize() - secondWidth - 5, 4)
		end
	end)
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_lights.lua",[=[
function SVMOD:GUI_Lights(panel, data)
	panel:Clear()

	-- Headlights feature removed.

	local title = SVMOD:CreateTitle(panel, language.GetPhrase("svmod.lights.blinkers"))

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.lights.enable_blinkers"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.AreHazardLightsEnabled == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Lights")
				net.WriteString("AreHazardLightsEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.AreHazardLightsEnabled == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Lights")
				net.WriteString("AreHazardLightsEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.lights.disable_blinkers"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.TurnOffHazardOnExit == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Lights")
				net.WriteString("TurnOffHazardOnExit")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.TurnOffHazardOnExit == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Lights")
				net.WriteString("TurnOffHazardOnExit")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.lights.time_blinkers"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Lights")
		net.WriteString("TimeTurnOffHazard")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val)
		net.SendToServer()
	end)
	slide:SetValue(data.TimeTurnOffHazard)
	slide:SetMaxValue(300)
	slide:SetUnit(language.GetPhrase("svmod.seconds"))

	local title = SVMOD:CreateTitle(panel, language.GetPhrase("svmod.lights.reverse"))
	title:DockMargin(0, 30, 0, 0)

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.lights.enable_reverse"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.AreReverseLightsEnabled == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Lights")
				net.WriteString("AreReverseLightsEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.AreReverseLightsEnabled == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Lights")
				net.WriteString("AreReverseLightsEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_options.lua",[=[
function SVMOD:GUI_Options(panel, data)
	panel:Clear()

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.options.performance"))

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.options.projected"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (SVMOD.CFG.Lights.DrawProjectedLights == true),
			DoClick = function()
				SVMOD.CFG.Lights.DrawProjectedLights = true
				SVMOD:Save()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (SVMOD.CFG.Lights.DrawProjectedLights == false),
			DoClick = function()
				SVMOD.CFG.Lights.DrawProjectedLights = false
				SVMOD:Save()
			end
		}
	})

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.options.shadow"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (SVMOD.CFG.Lights.DrawShadows == true),
			DoClick = function()
				SVMOD.CFG.Lights.DrawShadows = true
				SVMOD:Save()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (SVMOD.CFG.Lights.DrawShadows == false),
			DoClick = function()
				SVMOD.CFG.Lights.DrawShadows = false
				SVMOD:Save()
			end
		}
	})

	local settingPanel = SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.options.smoke"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (SVMOD.CFG.Damage.DrawSmoke == true),
			DoClick = function()
				SVMOD.CFG.Damage.DrawSmoke = true
				SVMOD:Save()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (SVMOD.CFG.Damage.DrawSmoke == false),
			DoClick = function()
				SVMOD.CFG.Damage.DrawSmoke = false
				SVMOD:Save()
			end
		}
	})
	settingPanel:DockMargin(0, 4, 0, 30)

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.options.gameplay"))

	local gameplayPanel = SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.options.disable_blinkers"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (SVMOD.CFG.Lights.DisableBlinkersOnTurn == true),
			DoClick = function()
			   SVMOD.CFG.Lights.DisableBlinkersOnTurn = true
			   SVMOD:Save()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (SVMOD.CFG.Lights.DisableBlinkersOnTurn == false),
			DoClick = function()
				SVMOD.CFG.Lights.DisableBlinkersOnTurn = false
				SVMOD:Save()
			end
		}
	})
	gameplayPanel:DockMargin(0, 4, 0, 30)

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.options.sounds"))

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.options.horn"), function(val)
		SVMOD.CFG.Sounds.Horn = val / 100
		SVMOD:Save()
	end)
	slide:SetValue(SVMOD.CFG.Sounds.Horn * 100)
	slide:SetMaxValue(100)

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.options.siren"), function(val)
		SVMOD.CFG.Sounds.Siren = val / 100
		SVMOD:Save()
	end)
	slide:SetValue(SVMOD.CFG.Sounds.Siren * 100)
	slide:SetMaxValue(100)
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_others.lua",[=[
function SVMOD:GUI_Others(panel, data)
	panel:Clear()

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.others.hud"))

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.others.enable_hud"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.IsHUDEnabled == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Others")
				net.WriteString("IsHUDEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.IsHUDEnabled == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Others")
				net.WriteString("IsHUDEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.others.hud_position_x"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Others")
		net.WriteString("HUDPositionX")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.HUDPositionX * 100)
	slide:SetMinValue(0)
	slide:SetMaxValue(100)
	slide:SetUnit("")

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.others.hud_position_y"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Others")
		net.WriteString("HUDPositionY")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val / 100)
		net.SendToServer()
	end)
	slide:SetValue(data.HUDPositionY * 100)
	slide:SetMinValue(0)
	slide:SetMaxValue(100)
	slide:SetUnit("")

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.others.hud_size"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Others")
		net.WriteString("HUDSize")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val)
		net.SendToServer()
	end)
	slide:SetValue(data.HUDSize)
	slide:SetMinValue(50)
	slide:SetMaxValue(200)
	slide:SetUnit("")

	local colorPanel = vgui.Create("DPanel", panel)
	colorPanel:Dock(TOP)
	colorPanel:DockMargin(0, 4, 0, 4)
	colorPanel:SetSize(0, 68)
	colorPanel:SetPaintBackground(false)

	local label = vgui.Create("DLabel", colorPanel)
	label:SetPos(2, 4)
	label:SetFont("SV_Calibri18")
	label:SetText(language.GetPhrase("svmod.others.hud_color"))
	label:SizeToContents()

	local colorMixer = vgui.Create("DColorMixer", colorPanel)
	colorMixer:Dock(RIGHT)
	colorMixer:SetSize(205, 0)
	colorMixer:SetColor(data.HUDColor)
	colorMixer:SetPalette(false)
	colorMixer:SetAlphaBar(false)
	colorMixer.ValueChanged = function(_, colorTable)
		net.Start("SV_Settings")
		net.WriteString("Others")
		net.WriteString("HUDColor")
		net.WriteUInt(3, 2) -- float
		net.WriteColor(Color(colorTable.r, colorTable.g, colorTable.b))
		net.SendToServer()
	end

	local title = SVMOD:CreateTitle(panel, language.GetPhrase("svmod.others.wheels"))
	title:DockMargin(0, 10, 0, 0)

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.others.custom_suspension"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Others")
		net.WriteString("CustomSuspension")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val)
		net.SendToServer()
	end)
	slide:SetValue(data.CustomSuspension)
	slide:SetMinValue(-10)
	slide:SetMaxValue(10)
	slide:SetUnit("")

	local slide = SVMOD:CreateNumSlidePanel(panel, language.GetPhrase("svmod.others.time_deploy_spike_strips"), function(val)
		net.Start("SV_Settings")
		net.WriteString("Others")
		net.WriteString("TimeDeploySpikeStrips")
		net.WriteUInt(1, 2) -- float
		net.WriteFloat(val)
		net.SendToServer()
	end)
	slide:SetValue(data.TimeDeploySpikeStrips)
	slide:SetMinValue(0)
	slide:SetMaxValue(10)
	slide:SetUnit("")
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_seats.lua",[=[
function SVMOD:GUI_Seats(panel, data)
	panel:Clear()

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.seats.seats"))

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.seats.move"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.IsSwitchEnabled == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Seats")
				net.WriteString("IsSwitchEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.IsSwitchEnabled == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Seats")
				net.WriteString("IsSwitchEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.seats.kick"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.IsKickEnabled == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Seats")
				net.WriteString("IsKickEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.IsKickEnabled == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Seats")
				net.WriteString("IsKickEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.seats.lock"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.IsLockEnabled == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Seats")
				net.WriteString("IsLockEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.IsLockEnabled == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Seats")
				net.WriteString("IsLockEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.seats.allow_weapons_in_vehicle"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.AllowWeaponsInVehicle == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Seats")
				net.WriteString("AllowWeaponsInVehicle")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.AllowWeaponsInVehicle == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Seats")
				net.WriteString("AllowWeaponsInVehicle")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_settings.lua",[=[
-- @class SVMOD
-- @clientside
-- =====================================================================
--  Menu de configuration (concommand "vcmod") — refonte DHTML.
--  Joueur : page unique (Général/Performance, Raccourcis, Options).
--  Superadmin uniquement : menu complet (onglets admin).
--  Style global Sunset (navy + dégradé orange->corail, Plus Jakarta Sans).
--
--  Le protocole réseau d'origine est CONSERVÉ :
--    - le serveur (sv_settings.lua) envoie SV_Settings (bloc lu ci-dessous
--      dans le MÊME ordre) ;
--    - chaque changement renvoie SV_Settings (catégorie/nom/type/valeur),
--      exactement comme l'ancien menu VGUI.
--  Seule l'UI change : un payload JSON décrit tout le menu, un rendu JS
--  générique l'affiche, et un bridge gmod.* renvoie les actions au Lua.
-- =====================================================================

local function L(k) return language.GetPhrase(k) end

-- input.GetKeyName renvoie souvent nil pour les boutons souris : table de secours.
local MOUSE_NAMES = {
	[MOUSE_LEFT] = "MOUSE1", [MOUSE_RIGHT] = "MOUSE2", [MOUSE_MIDDLE] = "MOUSE3",
	[MOUSE_4] = "MOUSE4", [MOUSE_5] = "MOUSE5",
}
local function keyName(k)
	local n = MOUSE_NAMES[k] or input.GetKeyName(k)
	return n and string.upper(n) or "NONE"
end

-- Libellés FR des raccourcis (garantis, indépendants de la langue du client).
local SHORTCUT_FR = {
	["svmod.shortcuts.honking"] = "Klaxon",
	["svmod.shortcuts.lock"] = "Verrouillage",
	["svmod.shortcuts.left_blinkers"] = "Clignotant gauche / Gyrophares",
	["svmod.shortcuts.right_blinkers"] = "Clignotant droit / Sirène",
	["svmod.shortcuts.hazard"] = "Warnings",
}
local function shortcutLabel(name) return SHORTCUT_FR[name] or name end

-- ---------------------------------------------------------------------
--  Constructeurs d'items du payload
-- ---------------------------------------------------------------------
local function svToggle(label, value, category, name)
	return { kind = "toggle", label = label, value = value and true or false,
		set = { scope = "server", category = category, name = name } }
end

local function svSlider(label, value, min, max, unit, category, name, scale)
	return { kind = "slider", label = label, value = value, min = min or 0, max = max,
		unit = unit or "", set = { scope = "server", category = category, name = name, scale = scale or 1 } }
end

local function clToggle(label, value, path)
	return { kind = "toggle", label = label, value = value and true or false,
		set = { scope = "client", path = path } }
end

local function clSlider(label, value, min, max, unit, path, scale)
	return { kind = "slider", label = label, value = value, min = min or 0, max = max,
		unit = unit or "", set = { scope = "client", path = path, scale = scale or 1 } }
end

-- ---------------------------------------------------------------------
--  Construction du payload complet à partir des données réseau
-- ---------------------------------------------------------------------
local function buildPayload(data)
	local isSuper = data.HasAccess and true or false
	local SEC = L("svmod.seconds")

	local perfMode = 0
	if SVMOD.CFG.Lights.DrawProjectedLights then
		perfMode = SVMOD.CFG.Lights.DrawShadows and 2 or 1
	end

	-- Sections client (français) — communes joueur + superadmin
	local perfItem = { kind = "segment", label = "Performance", value = perfMode,
		options = { { label = "Élevée", value = 2 }, { label = "Normale", value = 1 }, { label = "Basse", value = 0 } },
		action = "perf" }

	local kbItems = {}
	for i, s in ipairs(SVMOD.Shortcuts) do
		kbItems[#kbItems + 1] = { kind = "keybind", label = shortcutLabel(s.Name), key = keyName(s.Key), index = i }
	end

	local optSections = {
		{ title = "Performance", items = {
			clToggle("Lumières projetées", SVMOD.CFG.Lights.DrawProjectedLights, "Lights.DrawProjectedLights"),
			clToggle("Ombres", SVMOD.CFG.Lights.DrawShadows, "Lights.DrawShadows"),
			clToggle("Fumée", SVMOD.CFG.Damage.DrawSmoke, "Damage.DrawSmoke"),
		} },
		{ title = "Gameplay", items = {
			clToggle("Couper les clignotants au virage", SVMOD.CFG.Lights.DisableBlinkersOnTurn, "Lights.DisableBlinkersOnTurn"),
		} },
		{ title = "Sons", items = {
			clSlider("Klaxon", SVMOD.CFG.Sounds.Horn * 100, 0, 100, "%", "Sounds.Horn", 0.01),
			clSlider("Sirène", SVMOD.CFG.Sounds.Siren * 100, 0, 100, "%", "Sounds.Siren", 0.01),
		} },
	}

	-- ============= MENU JOUEUR : page unique, en français =============
	if not isSuper then
		return {
			version = SVMOD.FCFG.Version,
			hasAccess = false,
			singlePage = true,
			tabs = { { id = "main", label = "Réglages", sections = {
				{ title = "Général", items = { perfItem } },
				{ title = "Raccourcis", items = kbItems },
				optSections[1], optSections[2], optSections[3],
			} } },
		}
	end

	-- ============= MENU SUPERADMIN : complet (onglets) =============
	local tabs = {}
	local function tab(id, label, sections) tabs[#tabs + 1] = { id = id, label = label, sections = sections } end
	local function sep() tabs[#tabs + 1] = { sep = true } end

	local statuses = {}
	local function status(ok, text) statuses[#statuses + 1] = { kind = "status", ok = ok and true or false, text = text } end
	status(data.Status, data.Status and "Activé" or "Désactivé")
	local noConf = #data.ConflictList == 0
	status(noConf, noConf and "Aucun conflit détecté" or ("Conflit détecté : " .. data.ConflictList))
	local loaded = SVMOD.Data and table.Count(SVMOD.Data) or 0
	local incompat = table.Count(SVMOD:GetVehicleList()) - loaded
	status(incompat == 0, loaded .. " véhicule(s) chargé(s), " .. incompat .. " incompatible(s)")

	tab("home", "Accueil", {
		{ title = "STATUT", items = statuses },
		{ title = "GÉNÉRAL", items = {
			{ kind = "segment", label = "État de l'addon", value = data.Status and 1 or 0,
				options = { { label = "Activé", value = 1 }, { label = "Désactivé", value = 0 } }, action = "addonstate" },
			perfItem,
		} },
		{ title = "", items = { { kind = "buttons", buttons = {
			{ label = "Réinitialiser", action = "hardreset", style = "danger", confirm = "Confirmer ?" },
		} } } },
	})

	tab("shortcuts", "Raccourcis", { { title = "Raccourcis", items = kbItems } })
	tab("options", "Options", optSections)

	do
		sep()

		-- SIÈGES
		tab("seats", L("svmod.seats.seats"), {
			{ title = L("svmod.seats.seats"), items = {
				svToggle(L("svmod.seats.move"), data.IsSwitchEnabled, "Seats", "IsSwitchEnabled"),
				svToggle(L("svmod.seats.kick"), data.IsKickEnabled, "Seats", "IsKickEnabled"),
				svToggle(L("svmod.seats.lock"), data.IsLockEnabled, "Seats", "IsLockEnabled"),
				svToggle(L("svmod.seats.allow_weapons_in_vehicle"), data.AllowWeaponsInVehicle, "Seats", "AllowWeaponsInVehicle"),
			} },
		})

		-- LUMIÈRES (phares retirés)
		tab("lights", L("svmod.lights.lights"), {
			{ title = L("svmod.lights.blinkers"), items = {
				svToggle(L("svmod.lights.enable_blinkers"), data.AreHazardLightsEnabled, "Lights", "AreHazardLightsEnabled"),
				svToggle(L("svmod.lights.disable_blinkers"), data.TurnOffHazardOnExit, "Lights", "TurnOffHazardOnExit"),
				svSlider(L("svmod.lights.time_blinkers"), data.TimeTurnOffHazard, 0, 300, SEC, "Lights", "TimeTurnOffHazard", 1),
			} },
			{ title = L("svmod.lights.reverse"), items = {
				svToggle(L("svmod.lights.enable_reverse"), data.AreReverseLightsEnabled, "Lights", "AreReverseLightsEnabled"),
			} },
		})

		-- ELS
		tab("els", L("svmod.els.els"), {
			{ title = L("svmod.els.flashing"), items = {
				svToggle(L("svmod.els.enable_flashing"), data.AreFlashingLightsEnabled, "ELS", "AreFlashingLightsEnabled"),
				svToggle(L("svmod.els.disable_flashing"), data.TurnOffFlashingLightsOnExit, "ELS", "TurnOffFlashingLightsOnExit"),
				svSlider(L("svmod.els.time_flashing"), data.TimeTurnOffFlashingLights, 0, 300, SEC, "ELS", "TimeTurnOffFlashingLights", 1),
				svSlider(L("svmod.els.time_sound"), data.TimeTurnOffSound, 0, 300, SEC, "ELS", "TimeTurnOffSound", 1),
			} },
		})

		-- SONS
		tab("sounds", L("svmod.sounds.sounds"), {
			{ title = L("svmod.sounds.horn"), items = {
				svToggle(L("svmod.sounds.enable_horn"), data.HornIsEnabled, "Horn", "IsEnabled"),
			} },
		})

		-- DÉGÂTS
		tab("damage", L("svmod.damage.damage"), {
			{ title = L("svmod.damage.vehicle_damage"), items = {
				svSlider(L("svmod.damage.physics_multiplier"), data.PhysicsMultiplier * 100, 0, 200, "%", "Damage", "PhysicsMultiplier", 0.01),
				svSlider(L("svmod.damage.physics_damage"), data.BulletMultiplier * 100, 0, 200, "%", "Damage", "BulletMultiplier", 0.01),
				svSlider(L("svmod.damage.chance_carbonise"), data.CarbonisedChance * 100, 0, 100, "%", "Damage", "CarbonisedChance", 0.01),
				svSlider(L("svmod.damage.percent_life"), data.SmokePercent * 100, 0, 100, "%", "Damage", "SmokePercent", 0.01),
			} },
		})

		-- CARBURANT
		tab("fuel", L("svmod.fuel.fuel"), {
			{ title = L("svmod.fuel.fuel"), items = {
				svToggle(L("svmod.fuel.enable_fuel"), data.FuelIsEnabled, "Fuel", "IsEnabled"),
				svSlider(L("svmod.fuel.consumption_multiplier"), data.FuelMultiplier * 100, 0, 200, "%", "Fuel", "Multiplier", 0.01),
			} },
			{ title = L("svmod.fuel.gas_pump"), items = {
				{ kind = "pumps", columns = { "ID", L("svmod.fuel.model"), "MapCreationID", L("svmod.fuel.position"), L("svmod.fuel.price") },
					empty = "..." },
				{ kind = "buttons", buttons = { { label = L("svmod.fuel.get_pistol"), action = "getpistol", style = "grad" } } },
			} },
		})

		-- AUTRES (réglages HUD retirés : HUD remplacé par le speedometer)
		tab("others", L("svmod.others.others"), {
			{ title = L("svmod.others.wheels"), items = {
				svSlider(L("svmod.others.custom_suspension"), data.CustomSuspension, -10, 10, "", "Others", "CustomSuspension", 1),
			} },
		})

		-- VÉHICULES : liste + accès à l'éditeur.
		-- L'éditeur est refusé par le serveur quand il est dédié (voir sv_editor.lua),
		-- il ne sert qu'en partie locale ; sur le serveur de prod on n'utilise que
		-- « Mettre à jour » pour récupérer les configs publiées.
		local isLocalGame = game.SinglePlayer() or LocalPlayer():IsListenServerHost()
		local canEdit = isLocalGame and SVMOD.CFG.Contributor.IsEnabled and true or false

		local hint
		if not isLocalGame then
			hint = "L'éditeur de véhicules ne fonctionne qu'en partie locale : le serveur dédié refuse de faire apparaître le véhicule d'édition. Configurez le véhicule en solo (avec la clé contributeur), envoyez-le, puis revenez ici cliquer sur « Mettre à jour »."
		elseif not SVMOD.CFG.Contributor.IsEnabled then
			hint = "Renseignez votre clé contributeur ci-dessous pour débloquer l'édition. Elle n'est jamais sauvegardée : à ressaisir à chaque session."
		else
			hint = "Cliquez sur un véhicule pour l'ouvrir dans l'éditeur. Les lignes marquées en rouge ne sont pas encore configurées."
		end

		local vehRows = {}
		for _, v in ipairs(SVMOD:GetVehicleList()) do
			local d = SVMOD:GetData(v.Model)
			vehRows[#vehRows + 1] = {
				model = v.Model,
				name = tostring(v.Name or "?"),
				category = tostring(v.Category or "-"),
				author = d and d.Author and tostring(d.Author.Name or "-") or "-",
				date = (d and d.Timestamp) and os.date("%d/%m/%Y - %H:%M", d.Timestamp) or "-",
				ok = d and true or false,
			}
		end
		-- Les véhicules non configurés d'abord : c'est ce qu'on vient chercher ici.
		table.sort(vehRows, function(a, b)
			if a.ok ~= b.ok then return b.ok end
			return a.name < b.name
		end)

		local vehSections = {
			{ title = "VÉHICULES", items = {
				{ kind = "vehicles", rows = vehRows, canEdit = canEdit, hint = hint,
					columns = { "Nom", "Catégorie", "Auteur", "Dernière édition" },
					search = "Rechercher un véhicule...", empty = "Aucun véhicule." },
			} },
			{ title = "", items = { { kind = "buttons", buttons = {
				{ label = "Mettre à jour", action = "updatevehicles", style = "grad" },
			} } } },
		}

		-- La clé contributeur n'est volontairement jamais sauvegardée (sh_config.lua),
		-- il faut donc pouvoir la ressaisir. Inutile de l'afficher sur un dédié.
		if isLocalGame then
			vehSections[#vehSections + 1] = { title = "CONTRIBUTEUR", items = {
				{ kind = "textnum", label = "Clé contributeur", wide = true,
					value = SVMOD.CFG.Contributor.Key or "", action = "contribkey" },
				{ kind = "textnum", label = "Enterprise ID",
					value = tostring(data.EnterpriseID or 0), action = "enterprise" },
			} }
		end

		tab("vehicles", "Véhicules", vehSections)
	end

	return {
		version = SVMOD.FCFG.Version,
		hasAccess = data.HasAccess and true or false,
		tabs = tabs,
	}
end

-- ---------------------------------------------------------------------
--  Gabarit HTML/CSS/JS (style global Sunset)
-- ---------------------------------------------------------------------
local HTML = [==[
<!DOCTYPE html><html><head><meta charset="utf-8"><style>
:root{
	--bg0:#0a0d1c;--bg1:#0f1326;--card:#151a33;
	--tx:#eef0ff;--tx2:#9aa0c3;--tx3:#6e7494;
	--line:rgba(255,255,255,.08);--line2:rgba(255,255,255,.16);
	--surf:rgba(255,255,255,.035);--surf2:rgba(255,255,255,.07);
	--g1:#ffb155;--g2:#ff7a48;--g3:#ff4d6d;--green:#2ee6a8;--red:#ff5d6c;
}
*{margin:0;padding:0;box-sizing:border-box;}
html,body{width:100%;height:100%;overflow:hidden;background:transparent;
	font-family:'Plus Jakarta Sans','Segoe UI',Arial,sans-serif;color:var(--tx);
	-webkit-font-smoothing:antialiased;}
#dim{position:absolute;left:0;top:0;right:0;bottom:0;background:rgba(4,6,14,.72);
	display:flex;align-items:center;justify-content:center;opacity:0;transition:opacity .18s ease;}
#app{width:960px;height:620px;max-width:96%;max-height:94%;display:flex;
	background:radial-gradient(130% 110% at 0% 0%,#141b39 0%,#0a0d1c 62%);
	border:1px solid var(--line2);border-radius:18px;overflow:hidden;
	box-shadow:0 16px 32px rgba(0,0,0,.5);opacity:0;transform:scale(.98);
	transition:opacity .18s ease,transform .18s ease;}
body.show #dim{opacity:1;}
body.show #app{opacity:1;transform:scale(1);}

/* ---- Sidebar ---- */
#side{width:216px;flex:0 0 216px;background:rgba(9,12,26,.55);
	border-right:1px solid var(--line);display:flex;flex-direction:column;padding:16px 12px;}
#brand{padding:6px 12px 4px;}
#brand b{font-size:17px;font-weight:800;letter-spacing:.5px;color:var(--g1);}
#brand span{display:block;font-size:9px;color:var(--tx3);margin-top:3px;letter-spacing:3px;}
.navsep{height:1px;background:var(--line);margin:12px 8px;}
#nav{overflow-y:auto;flex:1;}
.nav{display:flex;align-items:center;gap:10px;padding:10px 12px;border-radius:10px;
	color:var(--tx2);font-size:13px;font-weight:600;cursor:pointer;user-select:none;
	transition:background .12s,color .12s;margin-bottom:2px;}
.nav:hover{background:var(--surf);color:var(--tx);}
.nav.act{color:#fff;background:linear-gradient(90deg,rgba(255,122,72,.22),rgba(255,77,109,.10));
	box-shadow:inset 0 0 0 1px rgba(255,255,255,.06);}
.nav .dot{width:6px;height:6px;border-radius:50%;flex:0 0 auto;
	background:linear-gradient(180deg,var(--g1),var(--g3));opacity:0;transition:opacity .12s;}
.nav.act .dot{opacity:1;}

/* ---- Main ---- */
#main{flex:1;display:flex;flex-direction:column;min-width:0;}
#head{display:flex;align-items:center;justify-content:space-between;
	padding:18px 24px;border-bottom:1px solid var(--line);}
#head h1{font-size:19px;font-weight:800;}
#head .sub{font-size:11px;color:var(--tx3);margin-top:3px;letter-spacing:.5px;}
#close{width:34px;height:34px;border-radius:9px;background:var(--surf);flex:0 0 auto;
	display:flex;align-items:center;justify-content:center;cursor:pointer;color:var(--tx2);
	font-size:15px;transition:.12s;}
#close:hover{background:var(--red);color:#fff;}
#content{flex:1;overflow-y:auto;padding:20px 24px;}
#content::-webkit-scrollbar,#nav::-webkit-scrollbar{width:8px;}
#content::-webkit-scrollbar-thumb,#nav::-webkit-scrollbar-thumb{background:rgba(255,255,255,.12);border-radius:4px;}

/* ---- Sections & rows ---- */
.sect{margin-bottom:26px;}
.secttl{font-size:11px;font-weight:700;letter-spacing:1.6px;text-transform:uppercase;
	color:var(--g2);margin:2px 2px 12px;}
.row{display:flex;align-items:center;justify-content:space-between;gap:18px;
	background:var(--surf);border:1px solid var(--line);border-radius:12px;
	padding:13px 16px;margin-bottom:9px;}
.row .lab{font-size:13.5px;font-weight:600;color:var(--tx);}

/* ---- Toggle switch ---- */
.sw{width:46px;height:26px;border-radius:14px;background:rgba(255,255,255,.13);
	position:relative;cursor:pointer;flex:0 0 auto;transition:background .15s;}
.sw.on{background:linear-gradient(90deg,var(--g2),var(--g3));}
.sw .kn{position:absolute;top:3px;left:3px;width:20px;height:20px;border-radius:50%;
	background:#fff;transition:left .15s;box-shadow:0 1px 3px rgba(0,0,0,.4);}
.sw.on .kn{left:23px;}

/* ---- Slider ---- */
.sld{display:flex;align-items:center;gap:12px;flex:0 0 auto;width:260px;}
.sld input[type=range]{-webkit-appearance:none;flex:1;height:5px;border-radius:3px;
	background:rgba(255,255,255,.14);outline:none;}
.sld input[type=range]::-webkit-slider-thumb{-webkit-appearance:none;width:15px;height:15px;
	border-radius:50%;background:#fff;cursor:pointer;box-shadow:0 0 0 3px rgba(255,122,72,.55);}
.sld .val{min-width:58px;text-align:right;font-size:13px;font-weight:700;color:var(--g1);}

/* ---- Segment ---- */
.seg{display:flex;gap:6px;background:rgba(0,0,0,.25);border-radius:10px;padding:4px;flex:0 0 auto;}
.seg .opt{padding:7px 16px;border-radius:7px;font-size:12.5px;font-weight:600;color:var(--tx2);
	cursor:pointer;transition:.12s;}
.seg .opt:hover{color:var(--tx);}
.seg .opt.on{color:#fff;background:linear-gradient(90deg,var(--g2),var(--g3));
	box-shadow:0 2px 8px rgba(255,77,109,.25);}

/* ---- Status ---- */
.st{display:flex;align-items:center;gap:11px;padding:7px 2px;font-size:13px;}
.st .ic{width:20px;height:20px;border-radius:50%;flex:0 0 auto;display:flex;align-items:center;
	justify-content:center;font-size:12px;font-weight:800;}
.st.ok .ic{background:rgba(46,230,168,.15);color:var(--green);}
.st.no .ic{background:rgba(255,93,108,.15);color:var(--red);}
.st.ok{color:#c7f4e2;}.st.no{color:#f6c7cd;}

/* ---- Buttons ---- */
.btnrow{display:flex;gap:10px;flex-wrap:wrap;}
.btn{padding:11px 20px;border-radius:10px;font-size:13px;font-weight:700;cursor:pointer;
	border:1px solid var(--line2);color:var(--tx);background:var(--surf);transition:.12s;}
.btn:hover{background:var(--surf2);}
.btn.grad{border:none;background:linear-gradient(90deg,var(--g1),var(--g2),var(--g3));color:#20121a;}
.btn.danger:hover{background:var(--red);border-color:var(--red);color:#fff;}

/* ---- Keybind ---- */
.kb{min-width:118px;text-align:center;padding:9px 14px;border-radius:9px;flex:0 0 auto;
	border:1px dashed var(--line2);color:var(--tx);font-size:12.5px;font-weight:700;
	cursor:pointer;background:rgba(0,0,0,.22);text-transform:uppercase;letter-spacing:1px;transition:.12s;}
.kb:hover{border-color:var(--g2);color:var(--g1);}
.kb.listen{border-style:solid;border-color:var(--g2);color:var(--g1);animation:pulse 1s infinite;}
@keyframes pulse{50%{opacity:.45;}}

/* ---- Table ---- */
.tblwrap{border:1px solid var(--line);border-radius:12px;overflow:hidden;margin-bottom:10px;}
.tbl{width:100%;border-collapse:collapse;font-size:12.5px;}
.tbl th{text-align:left;color:var(--tx3);font-weight:700;font-size:10px;letter-spacing:1px;
	text-transform:uppercase;padding:9px 12px;background:rgba(0,0,0,.2);}
.tbl td{padding:9px 12px;border-top:1px solid rgba(255,255,255,.05);color:var(--tx);white-space:nowrap;
	overflow:hidden;text-overflow:ellipsis;max-width:180px;}
.tbl tr:hover td{background:var(--surf);}
.tbl .go{cursor:pointer;color:var(--g1);}
.empty{color:var(--tx3);font-size:12.5px;padding:16px 4px;text-align:center;}

/* ---- Color ---- */
.col{display:flex;align-items:center;gap:12px;flex:0 0 auto;}
.col .sw2{width:36px;height:28px;border-radius:8px;border:1px solid var(--line2);flex:0 0 auto;}
.col .rgb{display:flex;flex-direction:column;gap:5px;width:170px;}
.col .rgb input{-webkit-appearance:none;height:4px;border-radius:2px;background:rgba(255,255,255,.14);outline:none;}
.col .rgb input::-webkit-slider-thumb{-webkit-appearance:none;width:12px;height:12px;border-radius:50%;background:#fff;}

/* ---- Search ---- */
.srch{margin-bottom:10px;}
.srch input{width:100%;background:rgba(0,0,0,.3);border:1px solid var(--line2);border-radius:10px;
	color:var(--tx);padding:10px 13px;font-size:13px;outline:none;}
.srch input::placeholder{color:var(--tx3);}
.srch input::-webkit-input-placeholder{color:var(--tx3);}
.srch input:focus{border-color:var(--g2);}
.tbl tr.todo td{color:var(--tx2);}
.tbl tr.todo td:first-child{box-shadow:inset 3px 0 0 var(--red);}
.tbl tr.edit{cursor:pointer;}

/* ---- Text input ---- */
.txt{display:flex;gap:8px;flex:0 0 auto;}
.txt input{width:130px;background:rgba(0,0,0,.3);border:1px solid var(--line2);border-radius:8px;
	color:var(--tx);padding:9px 11px;font-size:13px;outline:none;}
.txt input.w{width:300px;}
.txt input:focus{border-color:var(--g2);}

/* ---- Credit ---- */
.cr{display:flex;align-items:center;justify-content:space-between;padding:11px 16px;
	background:var(--surf);border:1px solid var(--line);border-radius:12px;margin-bottom:8px;}
.cr .who{font-size:13.5px;font-weight:700;}
.cr .who a{color:var(--g1);text-decoration:none;cursor:pointer;}
.cr .role{font-size:12px;color:var(--tx3);}
.note{font-size:12px;color:var(--tx3);padding:6px 2px;line-height:1.5;}
</style></head>
<body>
<div id="dim">
	<div id="app">
		<div id="side">
			<div id="brand"><b>VCMOD</b><span>VEHICLE CONTROL MOD</span></div>
			<div class="navsep"></div>
			<div id="nav"></div>
		</div>
		<div id="main">
			<div id="head">
				<div><h1 id="ttl">—</h1><div class="sub" id="sub"></div></div>
				<div id="close">✕</div>
			</div>
			<div id="content"></div>
		</div>
	</div>
</div>
<script>
var P = __PAYLOAD__;
var TABS = P.tabs.filter(function(t){return !t.sep;});
var active = TABS.length ? TABS[0].id : null;
var pumpRows = null;

function esc(s){return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}
function el(tag,cls,html){var d=document.createElement(tag);if(cls)d.className=cls;if(html!=null)d.innerHTML=html;return d;}

/* -------- Sidebar -------- */
function buildNav(){
	var nav=document.getElementById('nav');nav.innerHTML='';
	P.tabs.forEach(function(t){
		if(t.sep){nav.appendChild(el('div','navsep'));return;}
		var n=el('div','nav'+(t.id===active?' act':''));
		n.innerHTML='<span class="dot"></span><span>'+esc(t.label)+'</span>';
		n.onclick=function(){active=t.id;buildNav();render();};
		nav.appendChild(n);
	});
}

/* -------- Controls -------- */
function apply(kind,set,extra){
	var o={kind:kind,set:set};
	if(extra)for(var k in extra)o[k]=extra[k];
	gmod.apply(JSON.stringify(o));
}

function makeToggle(it){
	var sw=el('div','sw'+(it.value?' on':''));
	sw.innerHTML='<div class="kn"></div>';
	sw.onclick=function(){it.value=!it.value;sw.className='sw'+(it.value?' on':'');
		apply('toggle',it.set,{value:it.value});};
	return sw;
}

function fillTrack(inp){
	var mn=parseFloat(inp.min),mx=parseFloat(inp.max),v=parseFloat(inp.value);
	var p=mx>mn?((v-mn)/(mx-mn)*100):0;
	inp.style.background='linear-gradient(90deg,#ff7a48 '+p+'%,rgba(255,255,255,.14) '+p+'%)';
}
function makeSlider(it){
	var wrap=el('div','sld');
	var inp=document.createElement('input');inp.type='range';
	inp.min=it.min;inp.max=it.max;inp.step=(it.max-it.min>50)?1:0.1;inp.value=it.value;
	var val=el('div','val',Math.round(it.value)+(it.unit||''));
	inp.oninput=function(){val.textContent=Math.round(inp.value)+(it.unit||'');fillTrack(inp);};
	inp.onchange=function(){apply('slider',it.set,{value:parseFloat(inp.value)});};
	wrap.appendChild(inp);wrap.appendChild(val);fillTrack(inp);
	return wrap;
}

function makeSegment(it){
	var seg=el('div','seg');
	it.options.forEach(function(op){
		var o=el('div','opt'+(op.value===it.value?' on':''),esc(op.label));
		o.onclick=function(){it.value=op.value;
			[].forEach.call(seg.children,function(c,i){c.className='opt'+(it.options[i].value===it.value?' on':'');});
			gmod.action(it.action,String(op.value));};
		seg.appendChild(o);
	});
	return seg;
}

function makeColor(it){
	var wrap=el('div','col');
	var sw=el('div','sw2');
	var box=el('div','rgb');
	var cur={r:it.r,g:it.g,b:it.b};
	function paint(){sw.style.background='rgb('+cur.r+','+cur.g+','+cur.b+')';}
	['r','g','b'].forEach(function(ch){
		var inp=document.createElement('input');inp.type='range';inp.min=0;inp.max=255;inp.value=cur[ch];
		inp.oninput=function(){cur[ch]=parseInt(inp.value);paint();};
		inp.onchange=function(){apply('color',it.set,{r:cur.r,g:cur.g,b:cur.b});};
		box.appendChild(inp);
	});
	paint();wrap.appendChild(box);wrap.appendChild(sw);
	return wrap;
}

function makeKeybind(it){
	var kb=el('div','kb',esc(it.key||'NONE'));
	kb.onclick=function(){if(kb.classList.contains('listen'))return;
		kb.classList.add('listen');kb.textContent='...';gmod.rebind(it.index);};
	kb.setAttribute('data-kb',it.index);
	return kb;
}

function makeButtons(it){
	var row=el('div','btnrow');
	it.buttons.forEach(function(b){
		var btn=el('div','btn'+(b.style?' '+b.style:''),esc(b.label));
		btn.onclick=function(){
			if(b.confirm && btn.textContent!==b.confirm){btn.textContent=b.confirm;return;}
			gmod.action(b.action,b.arg||'');
		};
		row.appendChild(btn);
	});
	return row;
}

function makeTable(cols,rows,empty,goCol){
	var wrap=el('div','tblwrap');
	if(!rows||!rows.length){wrap.appendChild(el('div','empty',esc(empty||'...')));return wrap;}
	var t=el('table','tbl');
	var thead='<tr>';cols.forEach(function(c){thead+='<th>'+esc(c)+'</th>';});thead+='</tr>';
	var body='';
	rows.forEach(function(r,ri){
		body+='<tr>';
		r.forEach(function(c){body+='<td>'+esc(c)+'</td>';});
		body+='</tr>';
	});
	t.innerHTML=thead+body;
	wrap.appendChild(t);
	if(goCol!==undefined){
		[].forEach.call(t.querySelectorAll('tr'),function(tr,i){
			if(i===0)return;
			tr.style.cursor='pointer';
			tr.onclick=function(){gmod.action('gotopump',String(rows[i-1][0]));};
		});
	}
	return wrap;
}

function makeVehicles(it){
	var wrap=el('div');
	if(it.hint)wrap.appendChild(el('div','note',esc(it.hint)));
	var sb=el('div','srch');
	var inp=document.createElement('input');inp.placeholder=it.search||'';
	sb.appendChild(inp);wrap.appendChild(sb);
	var host=el('div');wrap.appendChild(host);
	var all=(it.rows&&it.rows.length)?it.rows:[];
	function draw(){
		var q=inp.value.toLowerCase();
		var rows=all.filter(function(r){
			return !q||r.name.toLowerCase().indexOf(q)>=0||r.category.toLowerCase().indexOf(q)>=0;
		});
		host.innerHTML='';
		if(!rows.length){host.appendChild(el('div','empty',esc(it.empty||'...')));return;}
		var w=el('div','tblwrap'),t=el('table','tbl');
		var h='<tr>';it.columns.forEach(function(c){h+='<th>'+esc(c)+'</th>';});h+='</tr>';
		var b='';
		rows.forEach(function(r){
			var cls=(r.ok?'':'todo')+(it.canEdit?' edit':'');
			b+='<tr class="'+cls+'"><td>'+esc(r.name)+'</td><td>'+esc(r.category)+'</td><td>'+esc(r.author)+'</td><td>'+esc(r.date)+'</td></tr>';
		});
		t.innerHTML=h+b;w.appendChild(t);host.appendChild(w);
		if(it.canEdit){
			[].forEach.call(t.querySelectorAll('tr'),function(tr,i){
				if(i===0)return;
				tr.onclick=function(){gmod.action('editvehicle',rows[i-1].model);};
			});
		}
	}
	inp.oninput=draw;draw();
	return wrap;
}

function makeCredit(it){
	var cr=el('div','cr');
	var names=it.names.map(function(n){
		return n.steamid?'<a onclick="gmod.action(\'openurl\',\'http://steamcommunity.com/profiles/'+n.steamid+'\')">'+esc(n.name)+'</a>':esc(n.name);
	}).join(', ');
	cr.innerHTML='<div class="who">'+names+'</div><div class="role">'+esc(it.role)+'</div>';
	return cr;
}

function makeText(it){
	var wrap=el('div','txt');
	var inp=document.createElement('input');inp.value=it.value;
	if(it.wide)inp.className='w';
	var btn=el('div','btn grad','OK');
	btn.onclick=function(){gmod.action(it.action,inp.value);};
	wrap.appendChild(inp);wrap.appendChild(btn);
	return wrap;
}

function makeRow(it){
	if(it.kind==='status'){
		var s=el('div','st '+(it.ok?'ok':'no'));
		s.innerHTML='<div class="ic">'+(it.ok?'✓':'✕')+'</div><div>'+esc(it.text)+'</div>';
		return s;
	}
	if(it.kind==='buttons')return makeButtons(it);
	if(it.kind==='credit')return makeCredit(it);
	if(it.kind==='note')return el('div','note',esc(it.text));
	if(it.kind==='list')return makeTable(it.columns,it.rows,it.empty);
	if(it.kind==='pumps')return makeTable(it.columns,pumpRows,pumpRows?it.empty:'...',0);
	if(it.kind==='vehicles')return makeVehicles(it);

	var row=el('div','row');
	row.appendChild(el('div','lab',esc(it.label)));
	var ctrl;
	if(it.kind==='toggle')ctrl=makeToggle(it);
	else if(it.kind==='slider')ctrl=makeSlider(it);
	else if(it.kind==='segment')ctrl=makeSegment(it);
	else if(it.kind==='color')ctrl=makeColor(it);
	else if(it.kind==='keybind')ctrl=makeKeybind(it);
	else if(it.kind==='textnum')ctrl=makeText(it);
	if(ctrl)row.appendChild(ctrl);
	return row;
}

/* -------- Render active tab -------- */
function render(){
	var tab=null;for(var i=0;i<TABS.length;i++)if(TABS[i].id===active)tab=TABS[i];
	if(!tab)return;
	document.getElementById('ttl').textContent=tab.label;
	document.getElementById('sub').textContent='VCMod '+P.version;
	var c=document.getElementById('content');c.innerHTML='';c.scrollTop=0;
	tab.sections.forEach(function(sec){
		var box=el('div','sect');
		if(sec.title)box.appendChild(el('div','secttl',esc(sec.title)));
		sec.items.forEach(function(it){box.appendChild(makeRow(it));});
		c.appendChild(box);
	});
}

/* -------- Bridge callbacks (Lua -> JS) -------- */
window.setPumps=function(rows){pumpRows=rows;if(active==='fuel')render();};
window.setKeybind=function(index,key){
	var kb=document.querySelector('.kb[data-kb="'+index+'"]');
	if(kb){kb.classList.remove('listen');kb.textContent=key;}
	// met aussi à jour le payload en mémoire
	TABS.forEach(function(t){t.sections&&t.sections.forEach(function(s){s.items.forEach(function(it){
		if(it.kind==='keybind'&&it.index===index)it.key=key;});});});
};
window.closeUI=function(){document.body.classList.remove('show');};

document.getElementById('close').onclick=function(){gmod.action('close','');};
document.getElementById('dim').onclick=function(e){if(e.target===this)gmod.action('close','');};
document.addEventListener('keydown',function(e){if(e.key==='Escape')gmod.action('close','');});

// Mode page unique (menu joueur) : on masque la barre latérale d'onglets.
if(P.singlePage){
	document.getElementById('side').style.display='none';
}else{
	buildNav();
}
render();
setTimeout(function(){document.body.classList.add('show');},15);
</script>
</body></html>
]==]

-- ---------------------------------------------------------------------
--  Ouverture du menu
-- ---------------------------------------------------------------------
local function setClientCFG(path, value)
	local a, b = string.match(path, "^(%w+)%.(%w+)$")
	if a and b and istable(SVMOD.CFG[a]) then
		SVMOD.CFG[a][b] = value
		SVMOD:Save()
	end
end

-- ---------------------------------------------------------------------
--  Client 32 bits (SunsetUI) : menu VGUI d'origine de SVMod (pages
--  SVMOD:GUI_* toujours présentes), sans DHTML (mémoire -> crash).
--  Joueur : Raccourcis + Options. Superadmin : toutes les pages.
-- ---------------------------------------------------------------------
local function openMenuOld(data)
	local frame = SVMOD:CreateFrame("SVMod")
	local center = frame:GetCenterPanel()
	SVMOD._SettingsPanel = frame

	local function page(sLabel, fn)
		frame:CreateMenuButton(sLabel, TOP, function()
			if IsValid(center) then fn(center) end
		end)
	end

	if data.HasAccess then
		page("Accueil", function(p) SVMOD:GUI_Home(p, data) end)
	end
	page("Raccourcis", function(p) SVMOD:GUI_Shortcuts(p) end)
	page("Options", function(p) SVMOD:GUI_Options(p, data) end)
	if data.HasAccess then
		page("Sièges", function(p) SVMOD:GUI_Seats(p, data) end)
		page("Lumières", function(p) SVMOD:GUI_Lights(p, data) end)
		page("ELS", function(p) SVMOD:GUI_ELS(p, data) end)
		page("Sons", function(p) SVMOD:GUI_Sounds(p, data) end)
		page("Dégâts", function(p) SVMOD:GUI_Damage(p, data) end)
		page("Carburant", function(p) SVMOD:GUI_Fuel(p, data) end)
		page("Autres", function(p) SVMOD:GUI_Others(p, data) end)
		page("Véhicules", function(p) SVMOD:GUI_Vehicles(p, data) end)
	end
	frame:CreateMenuButton("Fermer", BOTTOM, function() frame:Remove() end)

	if data.HasAccess then
		SVMOD:GUI_Home(center, data)
	else
		SVMOD:GUI_Options(center, data)
	end

	frame:MakePopup()
	-- Avertissement "menu 32 bits" (kit SunsetUI)
	if SunsetUI and SunsetUI.Notice32 then SunsetUI.Notice32(frame) end
end

local function openMenu(data)
	if IsValid(SVMOD._SettingsPanel) then SVMOD._SettingsPanel:Remove() end

	if SunsetUI and SunsetUI.UseLua() then
		return openMenuOld(data)
	end

	local payload = buildPayload(data)
	local json = util.TableToJSON(payload)
	json = string.gsub(json, "</", "<\\/")

	local pnl = vgui.Create("DHTML")
	pnl:SetSize(ScrW(), ScrH())
	pnl:SetPos(0, 0)
	pnl:SetHTML((string.gsub(HTML, "__PAYLOAD__", function() return json end)))
	pnl:MakePopup()
	SVMOD._SettingsPanel = pnl

	local function closeMenu()
		if not IsValid(pnl) then return end
		pnl:QueueJavascript("if(window.closeUI)closeUI()")
		timer.Simple(0.22, function() if IsValid(pnl) then pnl:Remove() end end)
	end

	-- Changement d'un réglage (toggle / slider / color)
	pnl:AddFunction("gmod", "apply", function(js)
		local a = util.JSONToTable(js)
		if not a or not a.set then return end
		local set = a.set

		if a.kind == "color" then
			net.Start("SV_Settings")
			net.WriteString(set.category)
			net.WriteString(set.name)
			net.WriteUInt(3, 2)
			net.WriteColor(Color(math.Clamp(a.r or 0, 0, 255), math.Clamp(a.g or 0, 0, 255), math.Clamp(a.b or 0, 0, 255)))
			net.SendToServer()
			return
		end

		if a.kind == "toggle" then
			local value = a.value and true or false
			if set.scope == "server" then
				net.Start("SV_Settings")
				net.WriteString(set.category)
				net.WriteString(set.name)
				net.WriteUInt(0, 2)
				net.WriteBool(value)
				net.SendToServer()
			else
				setClientCFG(set.path, value)
			end
		elseif a.kind == "slider" then
			local actual = (tonumber(a.value) or 0) * (set.scale or 1)
			if set.scope == "server" then
				net.Start("SV_Settings")
				net.WriteString(set.category)
				net.WriteString(set.name)
				net.WriteUInt(1, 2)
				net.WriteFloat(actual)
				net.SendToServer()
			else
				setClientCFG(set.path, actual)
			end
		end
	end)

	-- Actions diverses
	pnl:AddFunction("gmod", "action", function(name, arg)
		if name == "close" then
			closeMenu()
		elseif name == "openurl" then
			if isstring(arg) and #arg > 0 then gui.OpenURL(arg) end
		elseif name == "addonstate" then
			SVMOD:SetAddonState(tonumber(arg) == 1)
			closeMenu()
		elseif name == "perf" then
			local m = tonumber(arg) or 0
			SVMOD.CFG.Lights.DrawProjectedLights = (m >= 1)
			SVMOD.CFG.Lights.DrawShadows = (m >= 2)
			SVMOD.CFG.Damage.DrawSmoke = (m >= 1)
			SVMOD:Save()
		elseif name == "hardreset" then
			net.Start("SV_Settings_HardReset")
			net.WriteBool(true) -- anti netscan
			net.SendToServer()
			closeMenu()
		elseif name == "enterprise" then
			net.Start("SV_Settings")
			net.WriteString("Contributor")
			net.WriteString("EnterpriseID")
			net.WriteUInt(1, 2)
			net.WriteFloat(math.Clamp(tonumber(arg) or 0, 0, 65535))
			net.SendToServer()
			SVMOD:SetAddonState(false)
			SVMOD:SetAddonState(true)
			closeMenu()
		elseif name == "gotopump" then
			net.Start("SV_Settings_GoToFuelPump")
			net.WriteUInt(tonumber(arg) or 0, 5)
			net.SendToServer()
			closeMenu()
		elseif name == "getpistol" then
			net.Start("SV_Settings_GetFuelPumpCreatorPistol")
			net.SendToServer()
			closeMenu()
		elseif name == "updatevehicles" then
			SVMOD:Data_Update()
			closeMenu()
		elseif name == "editvehicle" then
			if isstring(arg) and #arg > 0 then
				net.Start("SV_Editor_Open")
				net.WriteString(arg)
				net.SendToServer()
				closeMenu()
			end
		elseif name == "contribkey" then
			local key = string.Trim(isstring(arg) and arg or "")
			SVMOD.CFG.Contributor.Key = key

			http.Fetch("https://api.svmod.com/check_serial.php?serial=" .. key, function(_, _, _, code)
				if code == 200 then
					SVMOD.CFG.Contributor.IsEnabled = true
					SVMOD:Save()
					notification.AddLegacy("Clé contributeur validée.", NOTIFY_GENERIC, 5)
					-- Le payload est construit à l'ouverture du menu : il faut le
					-- rouvrir pour que les lignes deviennent cliquables.
					closeMenu()
				else
					notification.AddLegacy("Clé contributeur invalide.", NOTIFY_ERROR, 5)
				end
			end, function()
				notification.AddLegacy("Le serveur svmod.com ne répond pas.", NOTIFY_ERROR, 5)
			end)
		end
	end)

	-- Réassignation d'un raccourci clavier (capture Lua : clavier + souris)
	pnl:AddFunction("gmod", "rebind", function(index)
		index = tonumber(index)
		local sc = SVMOD.Shortcuts[index]
		if not sc then return end

		hook.Remove("Think", "SV_SettingsRebind")

		-- petit délai pour ignorer le clic qui a lancé la capture
		timer.Simple(0.25, function()
			if not IsValid(pnl) then return end

			hook.Add("Think", "SV_SettingsRebind", function()
				if not IsValid(pnl) then
					hook.Remove("Think", "SV_SettingsRebind")
					return
				end

				local function finish(key)
					sc.Key = key
					SVMOD:Save()
					hook.Remove("Think", "SV_SettingsRebind")
					if IsValid(pnl) then
						pnl:QueueJavascript(string.format("if(window.setKeybind)setKeybind(%d,%q)",
							index, keyName(key)))
					end
				end

				-- ESC annule (garde la touche actuelle)
				if input.IsKeyDown(KEY_ESCAPE) then finish(sc.Key) return end

				for k = KEY_FIRST, KEY_LAST do
					if k ~= KEY_ESCAPE and input.IsKeyDown(k) then finish(k) return end
				end
				for m = MOUSE_FIRST, MOUSE_LAST do
					if input.IsMouseDown(m) then finish(m) return end
				end
			end)
		end)
	end)

	pnl.OnRemove = function()
		hook.Remove("Think", "SV_SettingsRebind")
		if SVMOD._SettingsPanel == pnl then SVMOD._SettingsPanel = nil end
	end

	-- Demande la liste des pompes (rempli l'onglet Carburant en async)
	if data.HasAccess then
		net.Start("SV_Settings_GetFuelPump")
		net.SendToServer()
	end
end

-- ---------------------------------------------------------------------
--  Réception de la configuration (protocole d'origine, ordre INCHANGÉ)
-- ---------------------------------------------------------------------
net.Receive("SV_Settings", function()
	local data = {}

	data.HasAccess = net.ReadBool()

	data.Status = net.ReadBool()
	data.LastVehicleUpdate = net.ReadString()
	data.ConflictList = net.ReadString()

	if data.HasAccess then
		data.IsSwitchEnabled = net.ReadBool()
		data.IsKickEnabled = net.ReadBool()
		data.IsLockEnabled = net.ReadBool()
		data.AllowWeaponsInVehicle = net.ReadBool()

		data.AreHeadlightsEnabled = net.ReadBool()
		data.TurnOffHeadlightsOnExit = net.ReadBool()
		data.TimeTurnOffHeadlights = net.ReadFloat()
		data.AreHazardLightsEnabled = net.ReadBool()
		data.TurnOffHazardOnExit = net.ReadBool()
		data.TimeTurnOffHazard = net.ReadFloat()
		data.AreReverseLightsEnabled = net.ReadBool()

		data.AreFlashingLightsEnabled = net.ReadBool()
		data.TurnOffFlashingLightsOnExit = net.ReadBool()
		data.TimeTurnOffFlashingLights = net.ReadFloat()
		data.TimeTurnOffSound = net.ReadFloat()

		data.HornIsEnabled = net.ReadBool()

		data.PhysicsMultiplier = math.Round(net.ReadFloat(), 2)
		data.BulletMultiplier = math.Round(net.ReadFloat(), 2)
		data.CarbonisedChance = math.Round(net.ReadFloat(), 2)
		data.SmokePercent = math.Round(net.ReadFloat(), 2)
		data.WheelShotMultiplier = math.Round(net.ReadFloat(), 2)
		data.WheelCollisionMultiplier = math.Round(net.ReadFloat(), 2)
		data.TimeBeforeWheelIsPunctured = math.Round(net.ReadFloat(), 2)
		data.DriverMultiplier = math.Round(net.ReadFloat(), 2)
		data.PassengerMultiplier = math.Round(net.ReadFloat(), 2)
		data.PlayerExitMultiplier = math.Round(net.ReadFloat(), 2)

		data.FuelIsEnabled = net.ReadBool()
		data.FuelMultiplier = math.Round(net.ReadFloat(), 2)

		data.IsHUDEnabled = net.ReadBool()
		data.HUDPositionX = net.ReadFloat()
		data.HUDPositionY = net.ReadFloat()
		data.HUDSize = net.ReadUInt(9) -- max: 511
		data.HUDColor = net.ReadColor()
		data.CustomSuspension = math.Round(net.ReadFloat(), 2)
		data.TimeDeploySpikeStrips = math.Round(net.ReadFloat(), 2)

		data.EnterpriseID = net.ReadFloat()
	end

	openMenu(data)
end)

-- ---------------------------------------------------------------------
--  Liste des pompes à essence (async) -> poussée vers le menu DHTML
-- ---------------------------------------------------------------------
net.Receive("SV_Settings_GetFuelPump", function()
	local count = net.ReadUInt(5) -- max: 31
	local rows = {}
	for i = 1, count do
		local model = net.ReadString()
		local isCompiled = net.ReadBool()
		local mapCreationID = net.ReadUInt(16) -- max: 65535
		local position = net.ReadVector()
		local angle = net.ReadAngle()
		local price = net.ReadUInt(16) -- max: 65535

		if not isCompiled then mapCreationID = -1 end

		rows[#rows + 1] = {
			i,
			model,
			mapCreationID,
			math.Round(position.x) .. ", " .. math.Round(position.y) .. ", " .. math.Round(position.z),
			price,
		}
	end

	local pnl = SVMOD._SettingsPanel
	if IsValid(pnl) then
		local js = string.gsub(util.TableToJSON(rows), "</", "<\\/")
		pnl:QueueJavascript("if(window.setPumps)setPumps(" .. js .. ")")
	end
end)
]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_shortcut.lua",[=[
function SVMOD:GUI_Shortcuts(panel)
	panel:Clear()

	local headerPanel = vgui.Create("DPanel", panel)
	headerPanel:Dock(TOP)
	headerPanel:SetSize(0, 20)
	headerPanel:SetPaintBackground(false)

	local titleLabel = vgui.Create("DLabel", headerPanel)
	titleLabel:SetPos(0, 0)
	titleLabel:SetFont("SV_CalibriLight22")
	titleLabel:SetColor(Color(178, 95, 245))
	titleLabel:SetText(language.GetPhrase("svmod.shortcuts.shortcuts"))
	titleLabel:SizeToContents()

	SVMOD:CreateHorizontalLine(panel)

	local function createSetting(text, data)
		local settingPanel = vgui.Create("DPanel", panel)
		settingPanel:Dock(TOP)
		settingPanel:DockMargin(0, 4, 0, 4)
		settingPanel:SetSize(0, 30)
		settingPanel:SetPaintBackground(false)

		local label = vgui.Create("DLabel", settingPanel)
		label:SetPos(2, 4)
		label:SetFont("SV_Calibri18")
		label:SetText(text)
		label:SizeToContents()

		local button = vgui.Create("DBinder", settingPanel)
		button:Dock(RIGHT)
		button:DockMargin(8, 0, 0, 0)
		button:SetSize(100, 0)
		button.OnChange = function(self, value)
			self:SetText(string.upper(input.GetKeyName(value) or "NONE"))

			data.Key = self:GetValue() or "NONE"

			SVMOD:Save()
		end
		button.Paint = function(self, w, h)
			surface.SetDrawColor(12, 22, 24)
			surface.DrawRect(0, 0, w, h)

			local color

			if self:IsHovered() then
				if not self.soundPlayed then
					surface.PlaySound("garrysmod/ui_hover.wav")
					self.soundPlayed = true
				end

				color = Color(237, 197, 255)
			else
				self.soundPlayed = false

				color = Color(154, 128, 166)
			end

			surface.SetDrawColor(color.r, color.g, color.b)

			surface.DrawRect(3, 3, 7, 1)
			surface.DrawRect(3, 3, 1, 7)

			surface.DrawRect(w - 3 - 7, 3, 7, 1)
			surface.DrawRect(w - 3, 3, 1, 7)

			surface.DrawRect(3, h - 3, 7, 1)
			surface.DrawRect(3, h - 3 - 7, 1, 7)

			surface.DrawRect(w - 3 - 7, h - 3, 7, 1)
			surface.DrawRect(w - 3, h - 3 - 7, 1, 7)

			draw.SimpleText(self:GetText(), "SV_CalibriLight18", w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			return true
		end

		return button
	end

	for i, s in ipairs(SVMOD.Shortcuts) do
		local button = createSetting(language.GetPhrase(s.Name), s)
		button:SetValue(s.Key)
	end

	SVMOD:CreateHorizontalLine(panel)

	local bottomPanel = vgui.Create("DPanel", panel)
	bottomPanel:Dock(TOP)
	bottomPanel:DockMargin(0, 4, 0, 4)
	bottomPanel:SetSize(0, 30)
	bottomPanel:SetPaintBackground(false)

	local buttonText = language.GetPhrase("svmod.reset")

	local button = vgui.Create("DButton", bottomPanel)
	button:Dock(RIGHT)
	button:DockMargin(8, 0, 0, 0)
	button:SetSize(100, 0)
	button:SetText("")
	button.DoClick = function(self)
		for i, _ in ipairs(SVMOD.Shortcuts) do
			SVMOD.Shortcuts[i].Key = SVMOD.Shortcuts[i].DefaultKey
		end
		panel:GetParent():Remove()
		LocalPlayer():ConCommand("vcmod")
	end
	button.Paint = function(self, w, h)
		surface.SetDrawColor(12, 22, 24)
		surface.DrawRect(0, 0, w, h)

		local color

		if self:IsHovered() then
			if not self.soundPlayed then
				surface.PlaySound("garrysmod/ui_hover.wav")
				self.soundPlayed = true
			end

			color = Color(237, 197, 255)
		else
			self.soundPlayed = false

			color = Color(154, 128, 166)
		end

		surface.SetDrawColor(color.r, color.g, color.b)

		surface.DrawRect(3, 3, 7, 1)
		surface.DrawRect(3, 3, 1, 7)

		surface.DrawRect(w - 3 - 7, 3, 7, 1)
		surface.DrawRect(w - 3, 3, 1, 7)

		surface.DrawRect(3, h - 3, 7, 1)
		surface.DrawRect(3, h - 3 - 7, 1, 7)

		surface.DrawRect(w - 3 - 7, h - 3, 7, 1)
		surface.DrawRect(w - 3, h - 3 - 7, 1, 7)

		draw.SimpleText(buttonText, "SV_CalibriLight18", w / 2, h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_sounds.lua",[=[
function SVMOD:GUI_Sounds(panel, data)
	panel:Clear()

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.sounds.horn"))

	SVMOD:CreateSettingPanel(panel, language.GetPhrase("svmod.sounds.enable_horn"), {
		{
			Name = language.GetPhrase("svmod.enable"),
			Color = Color(59, 217, 85),
			HoverColor = Color(156, 255, 161),
			IsSelected = (data.HornIsEnabled == true),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Horn")
				net.WriteString("IsEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(true)
				net.SendToServer()
			end
		},
		{
			Name = language.GetPhrase("svmod.disable"),
			Color = Color(173, 48, 43),
			HoverColor = Color(224, 62, 56),
			IsSelected = (data.HornIsEnabled == false),
			DoClick = function()
				net.Start("SV_Settings")
				net.WriteString("Horn")
				net.WriteString("IsEnabled")
				net.WriteUInt(0, 2) -- bool
				net.WriteBool(false)
				net.SendToServer()
			end
		}
	})
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/gui/settings/cl_vehicles.lua",[=[
function SVMOD:GUI_Vehicles(panel, data)
	panel:Clear()

	SVMOD:CreateTitle(panel, language.GetPhrase("svmod.vehicles.vehicles"))

	local listView =  SVMOD:CreateListView(panel)
	listView:AddColumn(language.GetPhrase("svmod.vehicles.name"))
	listView:AddColumn(language.GetPhrase("svmod.vehicles.category"))
	listView:AddColumn(language.GetPhrase("svmod.vehicles.author"))
	listView:AddColumn(language.GetPhrase("svmod.vehicles.last_edition"))

	listView.OnRowRightClick = function(_, _, panel)
		if panel:GetColumnText(3) == "-" then
			if SVMOD.CFG.Contributor.IsEnabled then
				local Menu = DermaMenu()

				Menu:AddOption(language.GetPhrase("svmod.vehicles.create"), function()
					net.Start("SV_Editor_Open")
					net.WriteString(panel.Model)
					net.SendToServer()
					panel:GetParent():GetParent():GetParent():GetParent():Remove()
				end):SetIcon("icon16/pencil.png")

				Menu:Open()
			end
		else
			local Menu = DermaMenu()

			if SVMOD.CFG.Contributor.IsEnabled then
				Menu:AddOption(language.GetPhrase("svmod.vehicles.edit"), function()
					net.Start("SV_Editor_Open")
					net.WriteString(panel.Model)
					net.SendToServer()
					panel:GetParent():GetParent():GetParent():GetParent():Remove()
				end):SetIcon("icon16/pencil.png")
			end

			Menu:AddOption(language.GetPhrase("svmod.vehicles.author_profile"), function()
				gui.OpenURL("http://steamcommunity.com/profiles/" .. panel.Data.Author.SteamID64)
			end):SetIcon("icon16/user.png")

			-- Menu:AddOption(language.GetPhrase("Report"), function()
			-- 	SVMOD:OpenReportMenu(panel.Model, panel.Data.Timestamp)
			-- end):SetIcon("icon16/exclamation.png")

			Menu:Open()
		end
	end

	local function updateVehicleList()
		if not IsValid(listView) then return end

		listView:Clear()

		if not SVMOD.Data then return end

		for _, veh in ipairs(SVMOD:GetVehicleList()) do
			local vehicleData = SVMOD:GetData(veh.Model)
			local line
			if vehicleData then
				line = listView:AddLine(veh.Name, veh.Category, vehicleData.Author.Name, os.date("%Y/%m/%d - %H:%M", vehicleData.Timestamp))
				line.Data = vehicleData
			else
				line = listView:AddLine(veh.Name, veh.Category, "-", "-")
			end
			line.Model = veh.Model
		end
	end
	updateVehicleList()

	local bottomPanel = vgui.Create("DPanel", panel)
	bottomPanel:Dock(BOTTOM)
	bottomPanel:DockMargin(0, 4, 0, 4)
	bottomPanel:SetSize(0, 30)
	bottomPanel:SetPaintBackground(false)

	SVMOD:CreateHorizontalLine(panel, BOTTOM)

	local button = SVMOD:CreateButton(bottomPanel, language.GetPhrase("svmod.update"), function()
		SVMOD:Data_Update()

		panel:GetParent():Remove()
	end)
	button:Dock(RIGHT)
	button:SetSize(125, 0)
end]=])
A("addons/sunseteasy_svmod/lua/","svmod/health/cl_parts.lua",[=[
surface.CreateFont("SVModFont", {
	font = "Arial",
	size = 30
})

hook.Add("PostDrawTranslucentRenderables", "SV_WrenchHUD", function(bDepth, bSky)
	local veh = SVMOD.VehicleRenderedParts
	if not veh or bDepth or bSky then return end -- SUNSET PERF 22/12/2026
	if not SVMOD:IsVehicle(veh) then return end

	if not veh.SV_Data.Parts then return end

	for _, p in ipairs(veh.SV_Data.Parts) do
		local health = 0
		if p.GetHealth then
			health = p:GetHealth()
		end

		if not p.StartLerp or not p.LastLerp then
			p.LastLerp = health
			p.StartLerp = SysTime()
		end

		if SysTime() < p.StartLerp or SysTime() - p.StartLerp > 0.05 then
			p.StartLerp = SysTime()
		end

		p.LastLerp = Lerp(SysTime() - p.StartLerp, p.LastLerp, health)

		local Colour = Color(255, 255, 0)
		if p.LastLerp > 50 then
			Colour.r = math.floor(255 - (p.LastLerp * 2 - 100) * 255 / 100)
		else
			Colour.g = math.floor((p.LastLerp * 2) * 255 / 100)
		end

		cam.Start3D2D(veh:LocalToWorld(p.Position), SVMOD:RotateAroundAxis(veh:GetAngles(), p.Angles), 0.05)
			draw.RoundedBox(20, 0, 0, 350, 40, ColorAlpha(Colour, 100))
			if p.LastLerp > 0 then
				draw.RoundedBox(20, 0, 0, 350 * p.LastLerp / 100, 40, Colour)
			end
			draw.DrawText(math.Round(p.LastLerp) .. "%", "SVModFont", math.Clamp(350 * p.LastLerp / 100 - 5, 60, 350), 5, Color(0, 0, 0), TEXT_ALIGN_RIGHT)
		cam.End3D2D()
	end
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/health/cl_repair.lua",[=[
-- A player starts a car repair
net.Receive("SV_StartRepair", function()
	local veh = net.ReadEntity()
	if not IsValid(veh) then return end

	local ply = net.ReadEntity()
	if not IsValid(ply) then return end

	ply:EmitSound("svmod/repair/wrench" .. math.random(1, 4) .. ".wav", 60)

	timer.Create("SV_RepairVehicle_" .. ply:UserID(), 1, 0, function()
		if IsValid(ply) then
			ply:EmitSound("svmod/repair/wrench" .. math.random(1, 4) .. ".wav", 60)
		end
	end)
end)

net.Receive("SV_StopRepair", function()
	local ply = net.ReadEntity()
	if not IsValid(ply) then return end

	timer.Remove("SV_RepairVehicle_" .. ply:UserID())
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/health/cl_wheel.lua",[=[
function SVMOD.Metatable:SV_SetWheelBlowout(wheelID, state)
	if not self.SV_IsTireBlowout then
		self.SV_IsTireBlowout = {}
	end

	if state then
		if self.SV_IsTireBlowout[wheelID] then
			return
		end

		self.SV_IsTireBlowout[wheelID] = true

		if not self.SV_TireBlowoutSound then
			self.SV_TireBlowoutSound = CreateSound(self, "svmod/tire/blowout_a.wav")
			self.SV_TireBlowoutSound:SetSoundLevel(75)
			self.SV_TireBlowoutSound:ChangePitch(100, 0)
			timer.Simple(0.1, function()
				if self.SV_TireBlowoutSound then
					self.SV_TireBlowoutSound:ChangeVolume(SVMOD.CFG.Sounds.Horn * 0.15, 0)
				end
			end)
		end

		self.SV_TireBlowoutSound:Play()

		local veh = self
		-- SUNSET PERF 22/12/2026 : nom garde, sinon le minuteur n'etait jamais retire (EntIndex d'une voiture supprimee)
		local sNom = "SV_WheelBlowout_" .. veh:EntIndex() .. "_" .. wheelID
		timer.Create(sNom, 0.1, 0, function()
			if not SVMOD:IsVehicle(veh) then
				timer.Remove(sNom)
				return
			end

			local pos = veh:GetAttachment(wheelID).Pos
			--local ang = veh:GetAttachment(i).Ang
			local height = 28.79
			local effectData = EffectData()
			effectData:SetOrigin(pos - Vector(0, 0, height / 2))
			effectData:SetNormal(veh:GetAngles():Right() * 0.3)
			util.Effect("manhacksparks", effectData)
		end)
	else
		if not self.SV_IsTireBlowout[wheelID] then
			return
		end

		self.SV_IsTireBlowout[wheelID] = false
		self.SV_TireBlowoutSound:Stop()
		timer.Remove("SV_WheelBlowout_" .. self:EntIndex() .. "_" .. wheelID)
	end
end

hook.Add("EntityNetworkedVarChanged", "SV_Wheel", function(veh, name, oldVal, newVal)
	if not SVMOD:IsVehicle(veh) or not oldVal then
		return
	end

	local wheelID
	if name == "SV_WheelFLHealth" then
		wheelID = veh.SV_WheelFrontLeftID
	elseif name == "SV_WheelFRHealth" then
		wheelID = veh.SV_WheelFrontRightID
	elseif name == "SV_WheelRLHealth" then
		wheelID = veh.SV_WheelRearLeftID
	elseif name == "SV_WheelRRHealth" then
		wheelID = veh.SV_WheelRearRightID
	end

	if not wheelID then
		return
	end

	if math.abs(newVal - oldVal) >= 6 then
		if newVal < oldVal then
			veh:StopSound("svmod/tire/composite.wav")
			veh:EmitSound("svmod/tire/composite.wav", 75, 100, 0.5)
		else
			veh:StopSound("svmod/tire/composite_reversed.wav")
			veh:EmitSound("svmod/tire/composite_reversed.wav", 75, 100, 0.5)
		end
	end

	if newVal > 10 then
		timer.Remove("SV_WheelStartBlowout_" .. veh:EntIndex() .. "_" .. wheelID)
		veh:SV_SetWheelBlowout(wheelID, false)
	else
		local sNom = "SV_WheelStartBlowout_" .. veh:EntIndex() .. "_" .. wheelID -- SUNSET PERF 22/12/2026 : nom garde
		timer.Create(sNom, 0.5, 0, function()
			if not SVMOD:IsVehicle(veh) then
				timer.Remove(sNom)
				return
			end

			if veh:GetVelocity():Length() > 50 then
				veh:SV_SetWheelBlowout(wheelID, true)
			else
				veh:SV_SetWheelBlowout(wheelID, false)
			end
		end)
	end
end)]=])
A("addons/sunseteasy_svmod/lua/","svmod/health/sh_health.lua",[=[
-- @class SV_Vehicle
-- @shared

-- Gets the vehicle health.
-- @treturn number Vehicle health
function SVMOD.Metatable:SV_GetHealth()
	return self:GetNW2Int("SV_Health", 0)
end

-- Gets the vehicle max health.
-- @treturn number Vehicle max health
function SVMOD.Metatable:SV_GetMaxHealth()
	return self:GetNW2Int("SV_MaxHealth", 0)
end

-- Gets the vehicle health as a percentage.
-- @treturn number Vehicle health percentage
function SVMOD.Metatable:SV_GetPercentHealth()
	return self:SV_GetHealth() / self:SV_GetMaxHealth() * 100
end]=])

