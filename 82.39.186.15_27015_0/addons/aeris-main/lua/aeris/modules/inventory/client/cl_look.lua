-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/inventory/client/cl_look.lua
local Draw = Aeris.Inventory.Draw
local COLUMNS = 6
local CELL_SIZE = 120
local ICON_SIZE = 64
local CELL_GAP = 10
local PADDING = 30
local HEADER_HEIGHT = 100
local SCROLLBAR_WIDTH = 6
local FRAME_HEIGHT = 720
local NAME_MAX_LENGTH = 16

local vLook

local function shorten(sName)
	if utf8.len(sName) <= NAME_MAX_LENGTH then return sName end

	return utf8.sub(sName, 1, NAME_MAX_LENGTH - 1) .. "…"
end

local function createCell(vLayout, tItem)
	local tData = Aeris.Items[tItem.classname]
	local bModel = Draw.ShouldUseModel(tData)
	local sName = shorten(tItem.name)
	local iIcon = RY(ICON_SIZE)

	local vCell = vLayout:Add("DPanel")
	vCell:SetSize(RY(CELL_SIZE), RY(CELL_SIZE))
	vCell:SetTooltip(tItem.name .. " (" .. tItem.classname .. ")")
	vCell.Paint = function(_, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		RNDX.Draw(RY(10), 0, 0, w, h, Draw.Colors.soft)
		if not bModel then Draw.ItemIcon(RNDX, tData, w / 2 - iIcon / 2, RY(12), iIcon) end
		draw.SimpleText(sName, Draw.Font(11), w / 2, h - RY(26), Draw.Colors.navy, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("x" .. tItem.count, Draw.Font(12), w / 2, h - RY(10), Draw.Colors.accentText,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	if not bModel then return end

	local vIcon = vCell:Add("SpawnIcon")
	vIcon:SetSize(iIcon, iIcon)
	vIcon:SetPos(RY(CELL_SIZE) / 2 - iIcon / 2, RY(12))
	vIcon:SetModel(tData.model)
	vIcon:SetMouseInputEnabled(false)
end

local function openLook(sOwner, iUsed, iMax, tItems)
	if IsValid(vLook) then vLook:Remove() end

	local iGridW = COLUMNS * RY(CELL_SIZE) + (COLUMNS - 1) * RY(CELL_GAP)
	local sSubtitle = string.format("Lecture seule, %d/%d emplacements", iUsed, iMax)

	vLook = vgui.Create("Aeris:Frame")
	vLook:SetSize(iGridW + RY(PADDING) * 2 + RY(SCROLLBAR_WIDTH) * 2, RY(FRAME_HEIGHT))
	vLook:Center()
	vLook:MakePopup()
	vLook.Paint = function(_, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		RNDX.Draw(RY(15), 0, 0, w, h, color_white)
		Draw.SectionHeader(RNDX, RY(PADDING), RY(PADDING), "Inventaire de " .. sOwner, sSubtitle)
		if #tItems > 0 then return end

		draw.SimpleText("Inventaire vide", Draw.Font(20), w / 2, h / 2, Draw.Colors.muted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local vClose = vLook:Add("Aeris:Button")
	vClose:SetSize(RY(40), RY(40))
	vClose:SetPos(vLook:GetWide() - RY(PADDING) - RY(40), RY(PADDING))
	vClose:SetText("")
	vClose.Paint = function(_, w, h)
		local RNDX = Argon.RNDX
		if not RNDX then return end

		RNDX.Draw(RY(7), 0, 0, w, h, Draw.Colors.navy)
		RNDX.DrawMaterial(0, w / 2 - RY(7), h / 2 - RY(7), RY(14), RY(14), color_white,
			Argon:Material("aeris/close_icon.png"))
	end
	vClose.DoClick = function() vLook:Remove() end

	local vScroll = vLook:Add("DScrollPanel")
	vScroll:Dock(FILL)
	vScroll:DockMargin(RY(PADDING), RY(HEADER_HEIGHT), RY(PADDING) - RY(SCROLLBAR_WIDTH), RY(PADDING))
	vScroll:GetVBar():SetWide(RY(SCROLLBAR_WIDTH))
	vScroll:GetVBar():SetHideButtons(true)

	local vLayout = vScroll:Add("DIconLayout")
	vLayout:Dock(TOP)
	vLayout:SetSpaceX(RY(CELL_GAP))
	vLayout:SetSpaceY(RY(CELL_GAP))
	for _, tItem in ipairs(tItems) do createCell(vLayout, tItem) end
end

net.Receive("Aeris:Inventory:Look", function()
	local sOwner = net.ReadString()
	local iUsed, iMax = net.ReadUInt(16), net.ReadUInt(16)
	local tItems = {}

	for i = 1, net.ReadUInt(16) do
		local sClass = net.ReadString()
		local tData = Aeris.Items[sClass]
		tItems[i] = {classname = sClass, count = net.ReadUInt(32), name = tData and tData.name or sClass}
	end
	table.SortByMember(tItems, "name", true)

	openLook(sOwner, iUsed, iMax, tItems)
end)

