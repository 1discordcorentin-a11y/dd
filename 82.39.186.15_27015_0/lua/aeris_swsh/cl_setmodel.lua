-- oink.industries
-- lua source: lua/aeris_swsh/cl_setmodel.lua
local NET_SET_MODEL = "aeris/swsh-pokemon/set-model"
local COMMAND = "aeris_swsh_model"
local MODELS_GLOB = "models/aeris/swsh/*.mdl"
local SKIN_BITS = 4
local MAX_SUGGESTIONS = 40
local MENU_COMMAND = "aeris_swsh_menu"
local MODEL_FORMAT = "models/aeris/swsh/%s.mdl"
local MENU_WIDTH_RATIO = 0.45
local MENU_HEIGHT_RATIO = 0.6
local LIST_WIDTH_RATIO = 0.35
local PREVIEW_FOV = 30
local CAM_DISTANCE = 1.6
local CAM_HEIGHT = 0.3

local modelNames

local function GetModelNames()
	if modelNames then return modelNames end

	modelNames = {}
	for _, fileName in ipairs(file.Find(MODELS_GLOB, "GAME")) do
		modelNames[#modelNames + 1] = string.StripExtension(fileName)
	end
	table.sort(modelNames)

	return modelNames
end

local function AutoComplete(cmd, argStr)
	local search = string.lower(string.Trim(argStr))
	local suggestions = {}

	for _, name in ipairs(GetModelNames()) do
		if #suggestions >= MAX_SUGGESTIONS then break end
		if string.find(name, search, 1, true) then
			suggestions[#suggestions + 1] = cmd .. " " .. name
		end
	end

	return suggestions
end

local function SendModel(name, shiny)
	net.Start(NET_SET_MODEL)
	net.WriteString(name)
	net.WriteUInt(shiny and 1 or 0, SKIN_BITS)
	net.SendToServer()
end

concommand.Add(COMMAND, function(_, _, args)
	local name = args[1]
	if not name then
		print(COMMAND, "<nom> [1 = shiny] —", #GetModelNames(), "modèles disponibles")

		return
	end

	SendModel(string.lower(name), tonumber(args[2]) == 1)
end, AutoComplete, "Applique un modèle Pokémon SwSh : aeris_swsh_model <nom> [1 = shiny]")

local function FillList(list, search)
	list:Clear()

	for _, name in ipairs(GetModelNames()) do
		if string.find(name, search, 1, true) then
			list:AddLine(name)
		end
	end
end

local function FramePreview(preview, path, shiny)
	preview:SetModel(path)

	local ent = preview:GetEntity()
	ent:SetSkin(shiny and 1 or 0)
	ent:ResetSequence(ent:LookupSequence("Idle"))

	local mins, maxs = ent:GetRenderBounds()
	local size = (maxs - mins):Length()
	local center = LerpVector(0.5, mins, maxs)
	preview:SetLookAt(center)
	preview:SetCamPos(center + Vector(0, -size * CAM_DISTANCE, size * CAM_HEIGHT))
end

local function OpenMenu()
	local frame = vgui.Create("DFrame")
	frame:SetSize(ScrW() * MENU_WIDTH_RATIO, ScrH() * MENU_HEIGHT_RATIO)
	frame:SetTitle("Pokémon SwSh — " .. #GetModelNames() .. " modèles")
	frame:Center()
	frame:MakePopup()

	local left = vgui.Create("DPanel", frame)
	left:Dock(LEFT)
	left:SetWide(frame:GetWide() * LIST_WIDTH_RATIO)
	left:SetPaintBackground(false)

	local search = vgui.Create("DTextEntry", left)
	search:Dock(TOP)
	search:SetPlaceholderText("Rechercher…")

	local list = vgui.Create("DListView", left)
	list:Dock(FILL)
	list:SetMultiSelect(false)
	list:AddColumn("Nom")
	FillList(list, "")

	search.OnChange = function(entry)
		FillList(list, string.lower(entry:GetValue()))
	end

	local bottom = vgui.Create("DPanel", frame)
	bottom:Dock(BOTTOM)
	bottom:SetPaintBackground(false)

	local shiny = vgui.Create("DCheckBoxLabel", bottom)
	shiny:Dock(LEFT)
	shiny:SetText("Shiny")

	local apply = vgui.Create("DButton", bottom)
	apply:Dock(RIGHT)
	apply:SetText("Appliquer")
	apply:SetEnabled(false)

	local preview = vgui.Create("DModelPanel", frame)
	preview:Dock(FILL)
	preview:SetFOV(PREVIEW_FOV)

	local selected
	local function Refresh()
		if not selected then return end

		FramePreview(preview, string.format(MODEL_FORMAT, selected), shiny:GetChecked())
	end

	list.OnRowSelected = function(_, _, line)
		selected = line:GetColumnText(1)
		apply:SetEnabled(true)
		Refresh()
	end
	list.DoDoubleClick = function()
		SendModel(selected, shiny:GetChecked())
	end
	shiny.OnChange = Refresh
	apply.DoClick = function()
		SendModel(selected, shiny:GetChecked())
	end
end

concommand.Add(MENU_COMMAND, OpenMenu, nil, "Ouvre le menu de choix des modèles Pokémon SwSh")

