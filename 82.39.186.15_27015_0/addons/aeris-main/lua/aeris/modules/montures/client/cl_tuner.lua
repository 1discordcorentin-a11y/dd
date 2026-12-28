-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/montures/client/cl_tuner.lua
local tConfig = Aeris.Montures.Config

local PANEL_W = 420
local PANEL_H = 640
local DECIMALS = 1

local FIELDS = {
	{key = "scale", label = "Taille", min = 0.5, max = 3},
	{key = "lean", label = "Buste penché", min = -45, max = 60},
	{key = "seat", label = "Assise", min = -80, max = 80, axes = {"avant (os)", "côté (os)", "haut (os)"}},
	{key = "knee", label = "Genou", min = -40, max = 40, axes = {"avant", "écart", "haut"}},
	{key = "foot", label = "Pied", min = -50, max = 50, axes = {"avant", "écart", "haut"}}
}

local AXES = {"x", "y", "z"}

local vPanel

local function FormatValue(value)
	if isvector(value) then
		return string.format(
			"Vector(%s, %s, %s)",
			math.Round(value.x, DECIMALS),
			math.Round(value.y, DECIMALS),
			math.Round(value.z, DECIMALS)
		)
	end

	return tostring(math.Round(value, 2))
end

local function Export(sId, tMount)
	local tLines = {sId .. " :"}
	for _, tField in ipairs(FIELDS) do
		tLines[#tLines + 1] = tField.key .. " = " .. FormatValue(tMount[tField.key]) .. ","
	end

	local sText = table.concat(tLines, "\n")
	SetClipboardText(sText)
	print(sText)
	notification.AddLegacy("Réglages copiés dans le presse-papiers.", NOTIFY_HINT, 4)
end

local function AddSlider(vScroll, sLabel, tField, flValue, fnChanged)
	local vSlider = vScroll:Add("DNumSlider")
	vSlider:Dock(TOP)
	vSlider:SetText(sLabel)
	vSlider:SetMinMax(tField.min, tField.max)
	vSlider:SetDecimals(2)
	vSlider:SetValue(flValue)
	vSlider.OnValueChanged = function(_, flNew)
		fnChanged(flNew)
	end
end

local function AddField(vScroll, tMount, tField)
	if not tField.axes then
		AddSlider(vScroll, tField.label, tField, tMount[tField.key], function(flNew)
			tMount[tField.key] = flNew
			if tField.key == "scale" then Aeris.Montures:GetModel(LocalPlayer()):SetModelScale(flNew, 0) end
		end)
		return
	end

	for iAxis, sAxis in ipairs(AXES) do
		AddSlider(
			vScroll,
			tField.label .. " " .. tField.axes[iAxis],
			tField,
			tMount[tField.key][sAxis],
			function(flNew)
				tMount[tField.key][sAxis] = flNew
			end
		)
	end
end

concommand.Add("aeris_monture_reglage", function(ply)
	if not Aeris:IsAdmin(ply) then return end
	if IsValid(vPanel) then vPanel:Remove() end

	local sId = Aeris.Montures:GetMountId(ply)
	local tMount = tConfig.Mounts[sId]
	if not tMount then
		notification.AddLegacy("Montez d'abord sur la monture à régler.", NOTIFY_ERROR, 4)
		return
	end

	vPanel = vgui.Create("DFrame")
	vPanel:SetTitle("Réglage de la monture : " .. sId)
	vPanel:SetSize(PANEL_W, PANEL_H)
	vPanel:SetPos(ScrW() - PANEL_W, (ScrH() - PANEL_H) / 2)
	vPanel:MakePopup()
	vPanel:SetKeyboardInputEnabled(false)

	local vExport = vPanel:Add("DButton")
	vExport:Dock(BOTTOM)
	vExport:SetText("Copier les réglages")
	vExport.DoClick = function()
		Export(sId, tMount)
	end

	local vScroll = vPanel:Add("DScrollPanel")
	vScroll:Dock(FILL)
	for _, tField in ipairs(FIELDS) do
		AddField(vScroll, tMount, tField)
	end
end)

