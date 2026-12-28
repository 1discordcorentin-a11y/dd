-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/inventory/client/cl_quickbar.lua
local SLOT_COUNT = 4
local USE_POTION = "pokemon-equipable-by-trainer"
local ITEM_CONVAR = "aeris_quick_item_"
local BIND_CONVAR = "aeris_quick_slot_"
local EMPTY_ALPHA = 0.6

local COLOR_EMPTY = Color(11, 34, 82)
local COLOR_DARKEN = Color(0, 0, 0, 255 * 0.28)
local COLOR_WHITE_22 = Color(255, 255, 255, 255 * 0.22)
local COLOR_WHITE_35 = Color(255, 255, 255, 255 * 0.35)

local mGradient = Material("vgui/gradient-r", "smooth noclamp")

for iSlot = 1, SLOT_COUNT do
	CreateClientConVar(ITEM_CONVAR .. iSlot, "", true, false)
end

local function IsQuickbarActive()
	if not Aeris.PokemonCatch.ShouldDrawTrainerHUD() then return false end

	local eWeapon = LocalPlayer():GetActiveWeapon()

	return not IsValid(eWeapon) or eWeapon:GetClass() ~= "aeris_fishingrod"
end

local function GetQuickItem(iSlot)
	local sClass = GetConVar(ITEM_CONVAR .. iSlot):GetString()

	return sClass, Aeris.Items[sClass]
end

local function GetItemCount(sClass)
	return Aeris.Inventory.Client.items[sClass] or 0
end

local function NotifyError(sText)
	notification.AddLegacy(sText, NOTIFY_ERROR, 4)
end

local function ApplyToSelectedPokemon(sClass)
	local PokemonCatch = Aeris.PokemonCatch
	local tEntry = PokemonCatch:GetLocalTrainerTeamEntry(PokemonCatch:GetSelectedTrainerTeamSlot())
	local tLive = tEntry and PokemonCatch:GetTeamPokemonLiveStats(tEntry)
	if not tLive then return NotifyError("Le Pokémon sélectionné n'est pas disponible.") end

	local pPokemon = tLive.player
	if PokemonCatch:IsPokemonFainted(pPokemon) or PokemonCatch:IsPokemonFainting(pPokemon) then
		return NotifyError("Le Pokémon sélectionné est K.O.")
	end

	if tLive.health >= tLive.maxHealth then
		return NotifyError("Le Pokémon sélectionné est déjà en pleine santé.")
	end

	net.Start("Aeris.PokemonCatch:ApplyItem")
	net.WritePlayer(pPokemon)
	net.WriteString(sClass)
	net.SendToServer()
end

local function UseQuickSlot(iSlot)
	if not IsQuickbarActive() then return end

	local sClass, tItemData = GetQuickItem(iSlot)
	if not tItemData then return end
	if GetItemCount(sClass) <= 0 then return NotifyError("Vous n'avez plus de " .. tItemData.name .. ".") end
	if tItemData.useType == USE_POTION then return ApplyToSelectedPokemon(sClass) end

	net.Start("Aeris:Inventory:Use")
	net.WriteString(sClass)
	net.WriteUInt(1, 16)
	net.SendToServer()
end

for iSlot = 1, SLOT_COUNT do
	Aeris.Bind:RegisterAction(BIND_CONVAR .. iSlot, function()
		UseQuickSlot(iSlot)
	end)
end

function Aeris.Inventory:BuildQuickSlotOptions(sClass)
	local tOptions = {}

	for iSlot = 1, SLOT_COUNT do
		local sCurrent, tCurrent = GetQuickItem(iSlot)
		local bAssigned = sCurrent == sClass
		local sLabel = bAssigned and "Retirer" or tCurrent and tCurrent.name or "Vide"

		tOptions[iSlot] = {
			name = Aeris.Bind:GetBindValue(BIND_CONVAR .. iSlot) .. " : " .. sLabel,
			danger = bAssigned,
			callback = function()
				GetConVar(ITEM_CONVAR .. iSlot):SetString(bAssigned and "" or sClass)
			end
		}
	end

	return tOptions
end

local function PaintQuickSlot(RNDX, iSlot, x, y, w, h)
	local Draw = Aeris.Inventory.Draw
	local sClass, tItemData = GetQuickItem(iSlot)
	local iCount = GetItemCount(sClass)
	local iRadius, iCenterY = h / 2, y + h / 2
	local iKeySize, iIconSize = RY(32), RY(44)
	local sFont = Aeris.HUD.Font(18, "Bold")

	surface.SetAlphaMultiplier(iCount > 0 and 1 or EMPTY_ALPHA)

	RNDX.Draw(iRadius, x, y, w, h, tItemData and Draw.GetRarity(tItemData.rarity).color or COLOR_EMPTY)
	RNDX.DrawMaterial(iRadius, x, y, w, h, COLOR_DARKEN, mGradient)
	RNDX.DrawOutlined(iRadius, x, y, w, h, COLOR_WHITE_35, RY(1.5))

	local iKeyX = x + RY(8)
	RNDX.Draw(RY(10), iKeyX, iCenterY - iKeySize / 2, iKeySize, iKeySize, COLOR_WHITE_22)
	draw.SimpleText(Aeris.Bind:GetBindValue(BIND_CONVAR .. iSlot), sFont, iKeyX + iKeySize / 2, iCenterY,
		color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local iNameX = iKeyX + iKeySize + RY(12)
	local iIconX = x + w - RY(10) - iIconSize
	local sName = tItemData and Argon:TruncateText(tItemData.name, sFont, iIconX - RY(8) - iNameX) or "Vide"
	draw.SimpleText(sName, sFont, iNameX, iCenterY, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if tItemData then
		Draw.ItemIcon(RNDX, tItemData, iIconX, iCenterY - iIconSize / 2, iIconSize)
		draw.SimpleTextOutlined("×" .. iCount, Aeris.HUD.Font(13, "Bold"), x + w - RY(10), y + h - RY(4),
			color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM, 1, COLOR_EMPTY)
	end

	surface.SetAlphaMultiplier(1)
end

hook.Add("HUDPaint", "Aeris.Inventory:Quickbar", function()
	if not IsQuickbarActive() then return end

	local RNDX = Argon.RNDX
	if not RNDX then return end

	local iW, iH, iMargin = RY(280), RY(60), RY(40)
	local iX, iBottom = ScrW() - iMargin - iW, ScrH() - iMargin

	for iSlot = 1, SLOT_COUNT do
		local iRow = SLOT_COUNT - iSlot
		PaintQuickSlot(RNDX, iSlot, iX, iBottom - iH - iRow * (iH + RY(10)), iW, iH)
	end
end)

