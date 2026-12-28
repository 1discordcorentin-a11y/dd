-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/inventory/client/cl_interface.lua
Aeris.Inventory = Aeris.Inventory or {}
Aeris.Inventory.Client = Aeris.Inventory.Client or {
	loaded = false,
	items = {},
	listeners = {}
}

local USE_HELD = "pokemon-inventory-equipable-by-trainer"
local USE_POTION = "pokemon-equipable-by-trainer"
local CATEGORY_ALL = "!all"
local CATEGORY_ORDER = {"medical", "food", "equipables", "evolution", "farming", "keys", "sellables", "accessories"}
local MIN_GRID_CELLS = 24
local GRID_COLUMNS_HINT = 6
local DRAG_THRESHOLD = 8
local TOAST_DURATION = 3
local ANIM_SPEED = 12
local RELEASE_CROSS_SIZE = 26
local HP_LOW = 0.3
local HP_MID = 0.5
local FAVORITES_FILE = "aeris/inventory_favorites.json"

Aeris.Inventory.Favorites = Aeris.Inventory.Favorites or util.JSONToTable(file.Read(FAVORITES_FILE, "DATA") or "") or {}

function Aeris.Inventory:IsFavorite(sClass)
	return self.Favorites[sClass] == true
end

function Aeris.Inventory:ToggleFavorite(sClass)
	self.Favorites[sClass] = not self.Favorites[sClass] or nil

	file.CreateDir("aeris")
	file.Write(FAVORITES_FILE, util.TableToJSON(self.Favorites))

	for _, fn in ipairs(self.Client.listeners) do
		pcall(fn)
	end
end

local function BuildInventoryListFromMap(tMap)
	local tList = {}
	for sClass, iCount in pairs(tMap or {}) do
		if isstring(sClass) and sClass ~= "" and isnumber(iCount) and iCount > 0 then
			tList[#tList + 1] = {classname = sClass, count = iCount}
		end
	end

	table.sort(tList, function(a, b)
		local tDataA = Aeris.Items and Aeris.Items[a.classname]
		local tDataB = Aeris.Items and Aeris.Items[b.classname]
		local bFavA, bFavB = Aeris.Inventory:IsFavorite(a.classname), Aeris.Inventory:IsFavorite(b.classname)
		if bFavA ~= bFavB then return bFavA end

		local sCatA = tDataA and tDataA.category or ""
		local sCatB = tDataB and tDataB.category or ""
		if sCatA ~= sCatB then return sCatA < sCatB end

		return (tDataA and tDataA.name or a.classname) < (tDataB and tDataB.name or b.classname)
	end)

	return tList
end

function Aeris.Inventory:GetClientInventory()
	return BuildInventoryListFromMap(self.Client.items)
end

function Aeris.Inventory:GetClientFreeSlots()
	return math.max(0, self:GetMaxSlots() - self:CountUsedSlots(self.Client.items))
end

local function BuildCategoriesLayout(tInventory)
	local tCategories = {[CATEGORY_ALL] = tInventory}
	for sCategory in pairs(Aeris.Inventory.Config.Categories or {}) do
		tCategories[sCategory] = {}
	end

	for _, tItem in ipairs(tInventory) do
		local tItemData = Aeris.Items[tItem.classname]
		local tList = tItemData and tCategories[tItemData.category]
		if tList then
			tList[#tList + 1] = tItem
		end
	end

	return tCategories
end
Aeris.Inventory.BuildCategoriesLayout = BuildCategoriesLayout

function Aeris.Inventory:RequestSync()
	net.Start("Aeris:Inventory:Request")
	net.SendToServer()
end

function Aeris.Inventory:OnClientInventoryUpdated(fn)
	if not isfunction(fn) then return end

	table.insert(self.Client.listeners, fn)
end

net.Receive("Aeris:Inventory:Sync", function()
	local iCount = net.ReadUInt(16)
	local tMap = {}
	for _ = 1, iCount do
		local sClass = net.ReadString()
		local iAmount = net.ReadUInt(32)
		if sClass ~= "" and iAmount > 0 then
			tMap[sClass] = iAmount
		end
	end

	Aeris.Inventory.Client.items = tMap
	Aeris.Inventory.Client.loaded = true

	for _, fn in ipairs(Aeris.Inventory.Client.listeners) do
		pcall(fn)
	end
end)


local function GetPokemonTypes(tConfig)
	local tTypes = istable(tConfig.type) and tConfig.type or {tConfig.type}
	local tResult = {}
	for _, sType in ipairs(tTypes) do
		local tType = Aeris.Config.PokemonTypes and Aeris.Config.PokemonTypes[sType]
		if tType then
			tResult[#tResult + 1] = tType
		end
	end

	return tResult
end

local function BuildTeamSlot(pLocal, iSlot)
	local PokemonCatch = Aeris.PokemonCatch
	local tEntry = PokemonCatch:GetLocalTrainerTeamEntry(iSlot)
	local sLabel = PokemonCatch:GetTeamSlotLabel(pLocal, iSlot, tEntry)
	local tConfig = Aeris.Config.Pokemons[sLabel]
	local tSlot = {index = iSlot, entry = tEntry}

	if tEntry and tConfig then
		tSlot.state = "pokemon"
		tSlot.pokemonId = sLabel
		tSlot.config = tConfig
		tSlot.name = Aeris.Surnom:Format(tEntry.surnom, tConfig.name)
		tSlot.types = GetPokemonTypes(tConfig)
		tSlot.live = PokemonCatch:GetTeamPokemonLiveStats(tEntry)
		tSlot.heldItem = PokemonCatch.GetHeldItem and PokemonCatch:GetHeldItem(tEntry) or tEntry.held_item

		return tSlot
	end

	tSlot.lockKind = PokemonCatch:GetTeamSlotLockKind(pLocal, iSlot)
	tSlot.state = tSlot.lockKind and "locked" or "empty"

	return tSlot
end

local tTeamCache, iTeamCacheFrame = {}, -1

local function GetTeamSlots()
	if iTeamCacheFrame == FrameNumber() then return tTeamCache end
	iTeamCacheFrame = FrameNumber()
	tTeamCache = {}

	local pLocal = LocalPlayer()
	if not Aeris.PokemonCatch or pLocal:GetCharacterType() ~= "trainer" then return tTeamCache end

	for iSlot = 1, Aeris.PokemonCatch:GetTeamMaxSlots() do
		tTeamCache[iSlot] = BuildTeamSlot(pLocal, iSlot)
	end

	return tTeamCache
end

local function IsTeamTargetItem(tItemData)
	return tItemData and (tItemData.useType == USE_HELD or tItemData.useType == USE_POTION)
end

local function GetSlotAction(sClass, tItemData, tSlot)
	if not tSlot or tSlot.state ~= "pokemon" then return nil, "Emplacement vide" end

	if tItemData.useType == USE_HELD then
		if tSlot.heldItem == sClass then return "unequip", "Clic pour retirer" end

		return "equip"
	end

	if tItemData.useType ~= USE_POTION then return end
	if not tSlot.live then return nil, "Pokémon hors ligne" end
	if tSlot.live.health >= tSlot.live.maxHealth then return nil, "Pleine santé" end

	return "heal"
end

local function SendUnequip(iSlot)
	net.Start("Aeris.PokemonCatch:UnequipHeldItem")
	net.WriteUInt(iSlot, 3)
	net.SendToServer()
end

local function RunSlotAction(tUI, sClass, tItemData, tSlot, sAction)
	if sAction == "equip" then
		net.Start("Aeris.PokemonCatch:EquipHeldItem")
		net.WriteUInt(tSlot.index, 3)
		net.WriteString(sClass)
		net.SendToServer()

		return
	end

	if sAction == "unequip" then
		SendUnequip(tSlot.index)

		return
	end

	if sAction ~= "heal" then return end

	local pPokemon = tSlot.live.player
	Aeris.Modals:CreateModal({
		title = "Confirmation",
		content = "Voulez-vous vraiment utiliser « " .. tItemData.name .. " » sur " .. tSlot.name .. " ?",
		confirm = "Confirmer",
		type = "two-choices",
		second_choice_text = "Annuler",
		second_choice_callback = function() end,
		callback = function()
			if not IsValid(pPokemon) then return end

			net.Start("Aeris.PokemonCatch:ApplyItem")
			net.WritePlayer(pPokemon)
			net.WriteString(sClass)
			net.SendToServer()

			tUI.ShowToast(tItemData, tItemData.name .. " utilisé sur " .. tSlot.name)
		end
	})
end

local function IsBatchItem(tItemData)
	return Aeris.Inventory.Config.BatchUses[tItemData.useType] ~= nil
end

local function SendInventoryAction(sMessage, sClass, iCount, pTarget)
	net.Start(sMessage)
	net.WriteString(sClass)
	net.WriteUInt(iCount or 1, 16)
	if pTarget then
		net.WriteEntity(pTarget)
	end
	net.SendToServer()
end

local function AskQuantity(sClass, sAction, fnSend)
	local iMax = math.min(Aeris.Inventory.Client.items[sClass] or 0, 65535)
	if iMax <= 1 then return fnSend(1) end

	Aeris.Modals:CreateModal({
		title = sAction,
		content = "Quantité (1 - " .. iMax .. ")",
		type = "textentry",
		placeholder = "1",
		confirm = sAction,
		callback = function(_, tData)
			local iCount = math.floor(tonumber(tData.entry_value) or 1)
			fnSend(math.Clamp(iCount, 1, iMax))
		end
	})
end

local function AskDrop(sClass)
	AskQuantity(sClass, "Jeter", function(iCount)
		SendInventoryAction("Aeris:Inventory:Drop", sClass, iCount)
	end)
end

local function BuildGiveOptions(sClass)
	local pLocal = LocalPlayer()
	local iMaxSqr = Aeris.Inventory.Config.GiveMaxDistance ^ 2
	local tOptions = {}

	for _, ply in player.Iterator() do
		if ply == pLocal or ply:GetPos():DistToSqr(pLocal:GetPos()) > iMaxSqr then continue end

		tOptions[#tOptions + 1] = {
			name = ply:Nick(),
			callback = function()
				AskQuantity(sClass, "Donner", function(iCount)
					if IsValid(ply) then
						SendInventoryAction("Aeris:Inventory:Give", sClass, iCount, ply)
					end
				end)
			end
		}
	end

	if #tOptions == 0 then
		tOptions[1] = {name = "Personne à proximité"}
	end

	return tOptions
end

local function IsSelfHealItem(tItemData)
	if tItemData.useType ~= USE_POTION or LocalPlayer():GetCharacterType() ~= "pokemon" then return false end

	return tItemData.useData ~= nil and tItemData.useData.giveHealth ~= nil
end

local function GetPrimaryAction(sClass, tItemData)
	local sUseType = tItemData.useType
	if not sUseType then return end
	if IsTeamTargetItem(tItemData) and not IsSelfHealItem(tItemData) then return end

	local tUseTypes = Aeris.Inventory.Config.UseTypes
	if not tUseTypes or not tUseTypes[sUseType] then return end
	if not Aeris.Inventory:CanPlayerUseType(LocalPlayer(), sUseType) then return end

	if sUseType == "rollers" and Aeris.Rollers then
		return Aeris.Rollers:IsEquipped(LocalPlayer()) and "Déséquiper" or "Équiper"
	end

	if sUseType == "handcuffs" then
		return LocalPlayer():HasWeapon(Aeris.Interaction.Config.Cuffs.Weapon) and "Ranger" or "Utiliser"
	end

	if sUseType == "bag" then
		return LocalPlayer():GetNWBool("Aeris:ACC:Bag", false) and "Déséquiper" or "Équiper"
	end

	if sUseType ~= "accessory" then return "Utiliser" end

	local bEquipped = Aeris.ACC and Aeris.ACC.HasAccessory and Aeris.ACC:HasAccessory(LocalPlayer(), sClass)

	return bEquipped and "Déséquiper" or "Équiper"
end

local function GetItemFact(tItemData)
	local tUseData = tItemData.useData or {}

	if tUseData.boostType then
		local tConfig = Aeris.PokemonCatch and Aeris.PokemonCatch.Config or {}
		local sType = (tConfig.HeldItemTypeAliases or {})[tUseData.boostType] or tUseData.boostType
		local tType = Aeris.Config.PokemonTypes and Aeris.Config.PokemonTypes[sType]

		return "Effet", "Attaques " .. (tType and tType.name or sType)
	end

	if tUseData.giveHealth then
		return "Effet", "+" .. tUseData.giveHealth .. " % PV"
	end

	local tCategory = Aeris.Inventory.Config.Categories[tItemData.category]

	return "Catégorie", tCategory and tCategory.name or "Divers"
end


local function OpenItemContextMenu(vRoot, tOptions, x, y)
	local RNDX = Argon.RNDX
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local iPad = RY(6)
	local iOptionH = RY(40)

	local vPopup = vgui.Create("DPanel")
	vPopup:SetSize(RY(190), iPad * 2 + #tOptions * iOptionH)
	if x then
		vPopup:SetPos(x, y)
	else
		vPopup:SetPos(input.GetCursorPos())
	end
	vPopup:MakePopup()
	vPopup:SetAlpha(0)
	vPopup:AlphaTo(255, 0.12)
	vPopup.OpenTime = RealTime()

	vPopup.Paint = function(_, w, h)
		Draw.Shadow(RNDX, RY(14), 0, 0, w, h, C.shadowPanel, RY(8), RY(24))
		RNDX.Draw(RY(14), 0, 0, w, h, color_white)
	end

	vPopup.Think = function(self)
		if not IsValid(vRoot) then
			self:Remove()

			return
		end

		local bClickedOutside = (input.IsMouseDown(MOUSE_LEFT) or input.IsMouseDown(MOUSE_RIGHT))
			and not self:IsHovered() and not self:IsChildHovered()
			and RealTime() - self.OpenTime > 0.1
		if bClickedOutside then
			self:Remove()
		end
	end

	for i, tOption in ipairs(tOptions) do
		local vOption = vPopup:Add("Aeris:Button")
		vOption:SetPos(iPad, iPad + (i - 1) * iOptionH)
		vOption:SetSize(vPopup:GetWide() - iPad * 2, iOptionH)
		vOption:SetText("")
		vOption:SetEnabled(not tOption.disabled)
		vOption:SetCursor(tOption.disabled and "no" or "hand")
		vOption.Hover = 0

		local cHover = tOption.danger and C.red or C.accent
		vOption.Paint = function(self, w, h)
			self.Hover = Draw.Approach(self.Hover, self:IsHovered() and not tOption.disabled and 1 or 0, ANIM_SPEED)

			RNDX.Draw(RY(10), 0, 0, w, h, ColorAlpha(cHover, 255 * self.Hover))
			draw.SimpleText(tOption.name, Draw.Font(16), RY(14) + RY(4) * self.Hover, h / 2,
				(tOption.disabled and C.disabled or C.ink):Lerp(color_white, self.Hover), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if tOption.submenu then
				draw.SimpleText("›", Draw.Font(20), w - RY(14), h / 2,
					C.ink:Lerp(color_white, self.Hover), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end

		vOption.DoClick = function(self)
			local iX, iY = self:LocalToScreen(self:GetWide() + iPad * 2, -iPad)
			vPopup:Remove()
			if tOption.submenu then
				OpenItemContextMenu(vRoot, tOption.submenu(), iX, iY)
			elseif tOption.callback then
				tOption.callback()
			end
		end
	end

	return vPopup
end

local function BuildQuantityOptions(sClass)
	local iOwned = Aeris.Inventory.Client.items[sClass] or 0
	local tOptions = {}

	for _, iQuantity in ipairs(Aeris.Inventory.Config.UseQuantities) do
		if iQuantity == 1 then continue end

		tOptions[#tOptions + 1] = {
			name = "×" .. iQuantity,
			disabled = iQuantity > iOwned,
			callback = function()
				SendInventoryAction("Aeris:Inventory:Use", sClass, iQuantity)
			end
		}
	end

	return tOptions
end

local function BuildItemOptions(sClass, tItemData)
	local tOptions = {}
	local sPrimary = GetPrimaryAction(sClass, tItemData)
	if sPrimary then
		tOptions[#tOptions + 1] = {
			name = sPrimary,
			callback = function()
				SendInventoryAction("Aeris:Inventory:Use", sClass)
			end
		}

		if IsBatchItem(tItemData) then
			tOptions[#tOptions + 1] = {
				name = "Utiliser plusieurs",
				submenu = function()
					return BuildQuantityOptions(sClass)
				end
			}
		end
	end

	local bUsable = sPrimary or tItemData.useType == USE_POTION
	if bUsable and LocalPlayer():GetCharacterType() == "trainer" then
		tOptions[#tOptions + 1] = {
			name = "Raccourci",
			submenu = function()
				return Aeris.Inventory:BuildQuickSlotOptions(sClass)
			end
		}
	end

	if Aeris.Inventory:CanLeaveInventory(sClass) and Aeris.Inventory:CanTransfer(LocalPlayer()) then
		tOptions[#tOptions + 1] = {
			name = "Jeter",
			danger = true,
			callback = function()
				AskDrop(sClass)
			end
		}

		tOptions[#tOptions + 1] = {
			name = "Donner",
			submenu = function()
				return BuildGiveOptions(sClass)
			end
		}
	end

	tOptions[#tOptions + 1] = {
		name = Aeris.Inventory:IsFavorite(sClass) and "Retirer des favoris" or "Ajouter aux favoris",
		callback = function()
			Aeris.Inventory:ToggleFavorite(sClass)
		end
	}

	tOptions[#tOptions + 1] = {name = "Annuler"}

	return tOptions
end


local function PaintHeldSlot(RNDX, tUI, vCard, tSlot, x, y, iSize, bTarget)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local tHeld = tSlot.heldItem and Aeris.Items[tSlot.heldItem]
	local cx, cy = x + iSize / 2, y + iSize / 2

	vCard.TargetFx = Draw.Approach(vCard.TargetFx or 0, bTarget and 1 or 0, ANIM_SPEED)
	local flTarget = vCard.TargetFx

	if tHeld and flTarget < 0.5 then
		RNDX.DrawCircle(cx, cy, iSize + RY(10), ColorAlpha(C.accent, 255 * 0.14))
		RNDX.DrawCircle(cx, cy, iSize, color_white)
		RNDX.DrawCircleOutlined(cx, cy, iSize, vCard.HeldHover and C.red or C.accent, RY(3))
		Draw.ItemIcon(RNDX, tHeld, cx - RY(26), cy - RY(26), RY(52))
	else
		local iPulse = bTarget and RY(4) * math.sin(RealTime() * 8) or 0
		RNDX.DrawCircle(cx, cy, iSize + iPulse * flTarget, C.soft:Lerp(C.accent, flTarget))
		if flTarget < 0.99 then
			Draw.Dashed(x, y, iSize, iSize, iSize / 2, RY(3), ColorAlpha(C.lightBlue, 255 * (1 - flTarget)))
		end

		draw.SimpleText("+", Draw.Font(30), cx, cy - RY(2), C.accentText:Lerp(color_white, flTarget), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local sLabel = tHeld and string.upper(tHeld.name) or "OBJET TENU"
	draw.SimpleText(sLabel, Draw.Font(11), cx, y + iSize + RY(6), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

local function PaintCardBubble(RNDX, vCard, sText, w, cBg)
	local Draw = Aeris.Inventory.Draw
	local old = DisableClipping(true)
	local sFont = Draw.Font(12)
	local iBubbleW = Argon:GetTextWidth(sText, sFont) + RY(20)
	local iBubbleH = draw.GetFontHeight(sFont) + RY(10)
	local flPop = Draw.EaseOutBack(vCard.BubbleFx)
	local iY = -RY(15) + (1 - flPop) * RY(10)

	surface.SetAlphaMultiplier(vCard.BubbleFx)
	RNDX.Draw(RY(12), w - RY(20) - iBubbleW, iY, iBubbleW, iBubbleH, cBg)
	draw.SimpleText(sText, sFont, w - RY(20) - iBubbleW / 2, iY + iBubbleH / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
	DisableClipping(old)
end

local function PaintPokemonInfos(RNDX, vCard, tSlot, x, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local iMaxW = vCard.HeldX - RY(16) - x
	local iNameY = h / 2 - RY(22)

	local sNameFont = Draw.Font(22)
	local sSurnom = tSlot.entry.surnom
	local bSurnom = sSurnom ~= ""
	local sName = bSurnom and sSurnom or tSlot.config.name
	local iNameW = draw.SimpleText(sName, sNameFont, x, iNameY, C.navy, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	local tDetails = {}
	if bSurnom then tDetails[1] = tSlot.config.name end
	if tSlot.live then tDetails[#tDetails + 1] = "Nv. " .. tSlot.live.level end
	if #tDetails > 0 then
		draw.SimpleText(table.concat(tDetails, " · "), Draw.Font(14), x + iNameW + RY(10), iNameY - RY(3), C.accentText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	local iTypeX = x
	for _, tType in ipairs(tSlot.types) do
		local iW = Draw.Pill(RNDX, tType.name, Draw.Font(12), iTypeX, iNameY + RY(6), RY(10), RY(4), tType.color2, color_white)
		iTypeX = iTypeX + iW + RY(6)
	end

	local iRowY = h / 2 + RY(36)
	if not tSlot.live then
		RNDX.DrawCircle(x + RY(5), iRowY, RY(10), C.muted)
		draw.SimpleText("Hors ligne", Draw.Font(13), x + RY(16), iRowY, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		return
	end

	local tLive = tSlot.live
	local flRatio = math.Clamp(tLive.health / math.max(tLive.maxHealth, 1), 0, 1)
	vCard.HP = Draw.Approach(vCard.HP or 0, flRatio, 6)

	local sHP = "PV " .. tLive.health .. "/" .. tLive.maxHealth
	local iTextW = Argon:GetTextWidth(sHP, Draw.Font(13))
	local iBarW = iMaxW - iTextW - RY(10)
	local cFill = flRatio < HP_LOW and C.red or (flRatio < HP_MID and C.orange or C.green)

	RNDX.Draw(RY(5), x, iRowY - RY(5), iBarW, RY(10), C.track)
	if vCard.HP > 0.01 then
		RNDX.Draw(RY(5), x, iRowY - RY(5), math.max(iBarW * vCard.HP, RY(10)), RY(10), cFill)
	end
	draw.SimpleText(sHP, Draw.Font(13), x + iMaxW, iRowY, C.ink, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local tWrapCache = {}

local function WrapText(sText, sFont, iWidth)
	local sKey = sText .. sFont .. iWidth
	if not tWrapCache[sKey] then
		tWrapCache[sKey] = DarkRP.textWrap(sText, sFont, iWidth)
	end

	return tWrapCache[sKey]
end

local function PaintEmptyCard(RNDX, tSlot, w, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local iSprite = RY(104)
	local iSpriteY = h / 2 - iSprite / 2

	RNDX.Draw(RY(16), 0, 0, w, h, C.white45)
	Draw.Dashed(0, 0, w, h, RY(16), RY(2), C.dashCard)
	Draw.Dashed(RY(14), iSpriteY, iSprite, iSprite, iSprite / 2, RY(3), C.dashCard)
	RNDX.DrawMaterial(0, RY(14) + iSprite / 2 - RY(20), h / 2 - RY(20), RY(40), RY(40), C.pokeball, Draw.Material("pokeball"))

	local sTitle, sHint = "Emplacement libre", "Capturez un Pokémon pour remplir ce slot."
	if tSlot.lockKind == "vip" then
		sTitle, sHint = "Emplacement verrouillé", "Obtenez ce slot en achetant le VIP."
	elseif tSlot.lockKind == "rank" then
		local tRank = Aeris.PokemonCatch:GetRankForTeamSlot(tSlot.index)
		sTitle, sHint = "Emplacement verrouillé", "Se débloque au niveau " .. tRank.minLevel .. "."
	elseif tSlot.lockKind == "diploma" then
		sTitle, sHint = "Emplacement verrouillé", "Demandez le diplôme de dresseur à un professeur."
	end

	local x = RY(14) + iSprite + RY(16)
	local sHintFont = Draw.Font(14, "Medium")
	local sWrapped = WrapText(sHint, sHintFont, w - x - RY(18))
	local iTitleH = draw.GetFontHeight(Draw.Font(18))
	surface.SetFont(sHintFont)
	local _, iHintH = surface.GetTextSize(sWrapped)
	local iY = h / 2 - (iTitleH + RY(2) + iHintH) / 2

	draw.SimpleText(sTitle, Draw.Font(18), x, iY, C.muted)
	draw.DrawText(sWrapped, sHintFont, x, iY + iTitleH + RY(2), C.muted)
end

local function PaintPokemonCard(RNDX, tUI, vCard, tSlot, w, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local bTarget = vCard.IsDropTarget
	local iSprite = RY(104)

	Draw.Shadow(RNDX, RY(16), 0, 0, w, h, bTarget and C.shadowDark or C.cardBorder, RY(4), RY(8))
	RNDX.Draw(RY(16), 0, 0, w, h, color_white)
	if vCard.TargetFx and vCard.TargetFx > 0.01 then
		local old = DisableClipping(true)
		RNDX.DrawOutlined(RY(20), -RY(4), -RY(4), w + RY(8), h + RY(8), ColorAlpha(C.accent, 255 * 0.2 * vCard.TargetFx), RY(4))
		DisableClipping(old)
	end
	RNDX.DrawOutlined(RY(16), 0, 0, w, h, C.cardBorder:Lerp(C.accent, vCard.TargetFx or 0), RY(2))

	local iSpriteY = h / 2 - iSprite / 2
	RNDX.DrawCircle(RY(14) + iSprite / 2, h / 2, iSprite, C.soft)
	Aeris.PokemonIcon:Draw(RNDX, tSlot.pokemonId, RY(18), iSpriteY + RY(4), RY(96), RY(96))

	PaintPokemonInfos(RNDX, vCard, tSlot, RY(14) + iSprite + RY(16), h)
	PaintHeldSlot(RNDX, tUI, vCard, tSlot, vCard.HeldX, vCard.HeldY, RY(76), bTarget)
end

local function PaintReleaseCross(RNDX, vCard)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors

	vCard.CrossFx = Draw.Approach(vCard.CrossFx or 0, vCard.CrossVisible and 1 or 0, ANIM_SPEED)
	if vCard.CrossFx < 0.01 then return end

	local iX, iY = vCard.CrossX, vCard.CrossY
	surface.SetAlphaMultiplier(vCard.CrossFx)
	RNDX.DrawCircle(iX, iY, RY(RELEASE_CROSS_SIZE), C.red)
	draw.SimpleText("×", Draw.Font(18), iX, iY - RY(1), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

local function AskDismiss(tSlot)
	Aeris.Modals:CreateModal({
		title = "Renvoyer " .. tSlot.name,
		content = "Il quittera votre équipe et pourra être recapturé.",
		confirm = "Renvoyer",
		type = "two-choices",
		callback = function()
			Aeris.PokemonCatch:RequestDismissPokemon(tSlot.index, tSlot.entry)
		end
	})
end

local function CreateTeamCard(vParent, RNDX, tUI, iSlot, iIndex)
	local Draw = Aeris.Inventory.Draw

	local vCard = vParent:Add("Aeris:Button")
	vCard:SetText("")
	vCard.Slot = iSlot
	vCard.BubbleFx = 0
	vCard.SpawnTime = RealTime() + 0.15 + iIndex * 0.06

	vCard.PerformLayout = function(self, w, h)
		self.HeldX = w - RY(18) - RY(76)
		self.HeldY = h / 2 - RY(48)
		self.CrossX = w - RY(18)
		self.CrossY = RY(18)
	end

	function vCard:IsOverCross()
		if not self.CrossX then return false end

		local x, y = self:LocalCursorPos()

		return math.Distance(x, y, self.CrossX, self.CrossY) <= RY(RELEASE_CROSS_SIZE) / 2
	end

	function vCard:ContainsCursor()
		local x, y = self:LocalCursorPos()

		return x >= 0 and y >= 0 and x <= self:GetWide() and y <= self:GetTall()
	end

	function vCard:IsOverHeldSlot()
		if not self.HeldX then return false end

		local x, y = self:LocalCursorPos()
		local iSize = RY(76)

		return math.Distance(x, y, self.HeldX + iSize / 2, self.HeldY + iSize / 2) <= iSize / 2
	end

	vCard.Think = function(self)
		local tSlot = GetTeamSlots()[iSlot]
		local tDrag = tUI.drag
		local sAction

		if tDrag then
			sAction = GetSlotAction(tDrag.class, tDrag.data, tSlot)
		end

		self.IsDropTarget = tDrag and sAction and sAction ~= "unequip" and self:ContainsCursor()
		self.CrossVisible = not tDrag and tSlot and tSlot.state == "pokemon" and self:IsHovered()
		self.CrossHover = self.CrossVisible and self:IsOverCross()
		self.HeldHover = self.CrossVisible and tSlot.heldItem and not self.CrossHover and self:IsOverHeldSlot()

		local flAlpha = 1
		if tDrag and not self.IsDropTarget then
			flAlpha = (sAction and sAction ~= "unequip") and 0.6 or 0.3
		end

		local flSpawn = Draw.EaseOut(Draw.Progress(self.SpawnTime, 0.4))
		self.Fade = Draw.Approach(self.Fade or 1, flAlpha, ANIM_SPEED)
		self:SetAlpha(255 * self.Fade * flSpawn)

		local bBubble = self.IsDropTarget or self.HeldHover or self.CrossHover
		self.BubbleFx = Draw.Approach(self.BubbleFx, bBubble and 1 or 0, ANIM_SPEED + 4)
		self.BubbleText = self.HeldHover and "Retirer" or (sAction == "heal" and "Soigner" or "Équiper")
		if self.CrossHover then self.BubbleText = "Renvoyer" end
		self:SetCursor((self.HeldHover or self.CrossHover) and "hand" or "arrow")
	end

	vCard.Paint = function(self, w, h)
		local tSlot = GetTeamSlots()[iSlot]
		if not tSlot then return end

		if tSlot.state == "pokemon" then
			PaintPokemonCard(RNDX, tUI, self, tSlot, w, h)
		else
			PaintEmptyCard(RNDX, tSlot, w, h)
		end
	end

	vCard.PaintOver = function(self, w)
		PaintReleaseCross(RNDX, self)
		if self.BubbleFx < 0.01 then return end

		local C = Draw.Colors
		PaintCardBubble(RNDX, self, self.BubbleText, w - RY(16), (self.HeldHover or self.CrossHover) and C.red or C.accent)
	end

	vCard.DoClick = function(self)
		local tSlot = GetTeamSlots()[iSlot]
		if not tSlot then return end
		if tSlot.state == "pokemon" and self:IsOverCross() then return AskDismiss(tSlot) end
		if not tSlot.heldItem or not self:IsOverHeldSlot() then return end

		SendUnequip(iSlot)
	end

	tUI.cards[#tUI.cards + 1] = vCard

	return vCard
end

local function CreateTeamPanel(vRoot, RNDX, tUI, x, y, w, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local iInset = RY(32)

	local vPanel = vRoot:Add("DPanel")
	vPanel:SetPos(x, y)
	vPanel:SetSize(w, h)

	vPanel.Paint = function(_, pw, ph)
		RNDX.Draw(RY(35), 0, 0, pw, ph, C.soft)
		RNDX.DrawOutlined(RY(35), 0, 0, pw, ph, C.white70, RY(6))
		Draw.SectionHeader(RNDX, iInset, iInset, "ÉQUIPE", "Glissez un objet sur un Pokémon")

		local tSlots = GetTeamSlots()
		if #tSlots == 0 then
			draw.SimpleText("Seuls les dresseurs possèdent une équipe.", Draw.Font(16, "Medium"), pw / 2, ph / 2, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			return
		end

		local iFilled = 0
		for _, tSlot in ipairs(tSlots) do
			if tSlot.state == "pokemon" then
				iFilled = iFilled + 1
			end
		end

		local sMax = "/ " .. #tSlots
		local iMaxW = Argon:GetTextWidth(sMax, Draw.Font(15))
		local iCounterY = iInset + Draw.HeaderCenter()
		draw.SimpleText(sMax, Draw.Font(15), pw - iInset, iCounterY, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.SimpleText(iFilled, Draw.Font(15), pw - iInset - iMaxW - RY(4), iCounterY, C.navy, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local iMaxSlots = Aeris.PokemonCatch and Aeris.PokemonCatch:GetTeamMaxSlots() or 5
	local iCardsY = iInset + RY(56) + RY(12)
	local iGap = RY(12)
	local iCardH = math.min(RY(140), (h - iInset - iCardsY - iGap * (iMaxSlots - 1)) / iMaxSlots)

	for iSlot = 1, iMaxSlots do
		local vCard = CreateTeamCard(vPanel, RNDX, tUI, iSlot, iSlot)
		local iCardY = iCardsY + (iSlot - 1) * (iCardH + iGap)
		vCard:SetPos(iInset - RY(40), iCardY)
		vCard:SetSize(w - iInset * 2, iCardH)
		vCard:MoveTo(iInset, iCardY, 0.45, vCard.SpawnTime - RealTime(), 0.3)
	end

	return vPanel
end


local function PaintItemCell(RNDX, tUI, vCell, w, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local tItemData = vCell.ItemData
	local bSelected = tUI.selected == vCell.Class
	local bDragged = tUI.drag and tUI.drag.class == vCell.Class

	vCell.Hover = Draw.Approach(vCell.Hover, vCell:IsHovered() and not tUI.drag and 1 or 0, ANIM_SPEED)
	vCell.Select = Draw.Approach(vCell.Select, bSelected and 1 or 0, ANIM_SPEED)
	vCell.Drag = Draw.Approach(vCell.Drag, bDragged and 1 or 0, ANIM_SPEED)

	local flSpawn = Draw.Progress(vCell.SpawnTime, 0.35)
	local flScale = 0.6 + 0.4 * Draw.EaseOutBack(flSpawn) + 0.04 * vCell.Hover
	local iSize = w * flScale
	local x, y = (w - iSize) / 2, (h - iSize) / 2 - RY(3) * vCell.Hover
	local iRadius = RY(16) * flScale

	local old = DisableClipping(true)
	surface.SetAlphaMultiplier(math.min(flSpawn * 2, 1) * (1 - 0.65 * vCell.Drag))

	if vCell.Hover > 0.01 then
		Draw.Shadow(RNDX, iRadius, x, y, iSize, iSize, ColorAlpha(C.shadowPanel, 255 * 0.3 * vCell.Hover), RY(6), RY(16))
	end

	if vCell.Select > 0.01 then
		local iRing = RY(4)
		local flPulse = 0.18 + 0.08 * math.sin(RealTime() * 4)
		RNDX.DrawOutlined(iRadius + iRing, x - iRing, y - iRing, iSize + iRing * 2, iSize + iRing * 2,
			ColorAlpha(C.accent, 255 * flPulse * vCell.Select), iRing)
	end

	local tRarity = Draw.GetRarity(tItemData.rarity)
	RNDX.Draw(iRadius, x, y, iSize, iSize, tRarity.color)
	RNDX.Draw(iRadius, x, y, iSize, iSize - RY(5) * flScale, C.soft:Lerp(color_white, vCell.Select))
	if vCell.Select > 0.01 then
		RNDX.DrawOutlined(iRadius, x, y, iSize, iSize, ColorAlpha(C.accent, 255 * vCell.Select), RY(2))
	end

	local iIcon = RY(66) * flScale
	if IsValid(vCell.Model) then
		vCell.Model:SetPos(x + (iSize - iIcon) / 2, y + (iSize - iIcon) / 2)
		vCell.Model:SetSize(iIcon, iIcon)
		vCell.Model:PaintManual()
	else
		Draw.ItemIcon(RNDX, tItemData, x + (iSize - iIcon) / 2, y + (iSize - iIcon) / 2, iIcon)
	end

	if vCell.Count > 1 then
		local iPillH = draw.GetFontHeight(Draw.Font(12)) + RY(8)
		Draw.Pill(RNDX, "×" .. vCell.Count, Draw.Font(12), x + iSize - RY(8), y + iSize - RY(11) - iPillH,
			RY(7), RY(4), C.navy, color_white, TEXT_ALIGN_RIGHT)
	end

	if Aeris.Inventory:IsFavorite(vCell.Class) then
		local iStar = RY(20) * flScale
		RNDX.DrawMaterial(0, x + RY(8) * flScale, y + RY(8) * flScale, iStar, iStar, C.orange, Draw.Material("star"))
	end

	surface.SetAlphaMultiplier(1)
	DisableClipping(old)
end

local function CreateItemCell(vLayout, RNDX, tUI, tItem, iIndex, bInstant)
	local Draw = Aeris.Inventory.Draw
	local sClass = tItem.classname
	local tItemData = Aeris.Items[sClass]

	local vCell = vLayout:Add("DPanel")
	vCell:SetSize(RY(110), RY(110))
	vCell:SetCursor("hand")
	vCell.Class = sClass
	vCell.ItemData = tItemData
	vCell.Count = tItem.count
	vCell.Hover, vCell.Select, vCell.Drag = 0, 0, 0
	vCell.SpawnTime = bInstant and 0 or RealTime() + iIndex * 0.015

	if Draw.ShouldUseModel(tItemData) then
		vCell.Model = Draw.CreateModelPanel(vCell, RY(66))
		Draw.SetupModel(vCell.Model, tItemData.model)
	end

	vCell.Paint = function(self, w, h)
		PaintItemCell(RNDX, tUI, self, w, h)
	end

	vCell.OnCursorEntered = function()
		if tUI.drag then return end

		Aeris:PlaySound("common_select", 0.4)
	end

	vCell.OnMousePressed = function(self, iCode)
		if iCode == MOUSE_RIGHT then
			tUI.Select(sClass)
			if IsValid(tUI.popup) then
				tUI.popup:Remove()
			end
			tUI.popup = OpenItemContextMenu(tUI.root, BuildItemOptions(sClass, tItemData))

			return
		end

		if iCode ~= MOUSE_LEFT then return end

		self:MouseCapture(true)
		self.PressX, self.PressY = input.GetCursorPos()
		tUI.Select(sClass)
		Aeris:PlaySound("common_decide", 0.4)
	end

	vCell.Think = function(self)
		if not self.PressX or tUI.drag then return end
		if not IsTeamTargetItem(tItemData) then return end

		local iX, iY = input.GetCursorPos()
		if math.Distance(iX, iY, self.PressX, self.PressY) < RY(DRAG_THRESHOLD) then return end

		tUI.drag = {class = sClass, data = tItemData, start = RealTime()}
	end

	vCell.OnMouseReleased = function(self, iCode)
		if iCode ~= MOUSE_LEFT then return end

		self:MouseCapture(false)
		self.PressX, self.PressY = nil, nil
		if tUI.drag then
			tUI.EndDrag()
		end
	end

	return vCell
end

local function CreateEmptyCell(vLayout, RNDX, iIndex, bInstant)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors

	local vCell = vLayout:Add("DPanel")
	vCell:SetSize(RY(110), RY(110))
	vCell.SpawnTime = bInstant and 0 or RealTime() + iIndex * 0.015

	vCell.Paint = function(self, w, h)
		local flSpawn = Draw.Progress(self.SpawnTime, 0.35)
		Draw.Dashed(0, 0, w, h, RY(16), RY(2), ColorAlpha(C.dashEmpty, C.dashEmpty.a * flSpawn))
	end
end

local function GetCategoryKeys()
	local tCategories = Aeris.Inventory.Config.Categories or {}
	local tKeys, tSeen = {CATEGORY_ALL}, {}

	for _, sKey in ipairs(CATEGORY_ORDER) do
		if tCategories[sKey] then
			tKeys[#tKeys + 1] = sKey
			tSeen[sKey] = true
		end
	end

	for sKey in SortedPairs(tCategories) do
		if not tSeen[sKey] then
			tKeys[#tKeys + 1] = sKey
		end
	end

	return tKeys
end

local function GetCategoryInfo(sKey)
	if sKey == CATEGORY_ALL then
		return {name = "Tout"}
	end

	return Aeris.Inventory.Config.Categories[sKey]
end

local function PaintCategoryIcon(RNDX, sKey, tInfo, x, cy, iSize, flActive)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors

	if sKey == CATEGORY_ALL then
		local iIcon = RY(26) * iSize / RY(32) * (1 - 0.15 * flActive)
		RNDX.DrawMaterial(0, x + (iSize - iIcon) / 2, cy - iIcon / 2, iIcon, iIcon, C.navyText:Lerp(C.accent, flActive), Draw.Material("all"))

		return
	end

	local iIcon = iSize * (1 - 0.21 * flActive)
	RNDX.DrawMaterial(0, x + (iSize - iIcon) / 2, cy - iIcon / 2, iIcon, iIcon, color_white, Argon:Material(tInfo.icon))
end

local function CreateCategoryButton(vBar, RNDX, tUI, sKey)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local tInfo = GetCategoryInfo(sKey)

	local vButton = vBar:Add("Aeris:Button")
	vButton:SetText("")
	vButton.Key = sKey
	vButton.Active = tUI.category == sKey and 1 or 0
	vButton.Hover = 0
	vButton.CurrentW = RY(54)

	function vButton:GetTargetWidth()
		if tUI.category ~= sKey then return RY(54) end

		local iCount = #(tUI.byCategory[sKey] or {})
		local iLabelW = Argon:GetTextWidth(tInfo.name, Draw.Font(15))
		local iCountW = Argon:GetTextWidth(iCount, Draw.Font(12)) + RY(14)

		return RY(11) + RY(38) + RY(8) + iLabelW + RY(8) + iCountW + RY(14)
	end

	vButton.Paint = function(self, w, h)
		self.Active = Draw.Approach(self.Active, tUI.category == sKey and 1 or 0, ANIM_SPEED)
		self.Hover = Draw.Approach(self.Hover, self:IsHovered() and 1 or 0, ANIM_SPEED)
		local flActive = self.Active

		if flActive > 0.01 then
			Draw.Shadow(RNDX, h / 2, 0, 0, w, h, ColorAlpha(C.shadowDark, 255 * 0.25 * flActive), RY(4), RY(4))
		end
		RNDX.Draw(h / 2, 0, 0, w, h, ColorAlpha(C.accent, 255 * math.max(flActive, 0.1 * self.Hover)))

		local iIconSize = RY(32) + RY(6) * flActive
		local iIconX = RY(11) - RY(3) * flActive
		if flActive > 0.01 then
			RNDX.DrawCircle(iIconX + iIconSize / 2, h / 2, iIconSize, ColorAlpha(color_white, 255 * flActive))
		end

		local flBounce = 1 + 0.12 * self.Hover * (1 - flActive)
		local iDrawSize = iIconSize * flBounce
		PaintCategoryIcon(RNDX, sKey, tInfo, iIconX - (iDrawSize - iIconSize) / 2, h / 2, iDrawSize, flActive)

		if flActive < 0.05 then return end

		surface.SetAlphaMultiplier(flActive)
		local iTextX = iIconX + iIconSize + RY(8)
		local iLabelW = draw.SimpleText(tInfo.name, Draw.Font(15), iTextX, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local sCount = tostring(#(tUI.byCategory[sKey] or {}))
		Draw.Pill(RNDX, sCount, Draw.Font(12), iTextX + iLabelW + RY(8), h / 2 - RY(12), RY(7), RY(4), C.white25, color_white)
		surface.SetAlphaMultiplier(1)
	end

	vButton.PaintOver = function(self, w)
		if self.Hover < 0.01 or tUI.category == sKey then return end

		local old = DisableClipping(true)
		surface.SetAlphaMultiplier(self.Hover)
		Draw.Pill(RNDX, tInfo.name, Draw.Font(12), w / 2, -RY(34) + RY(4) * (1 - self.Hover), RY(10), RY(5), C.navy, color_white, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
		DisableClipping(old)
	end

	vButton.ClickSound = "common_tab"
	vButton.DoClick = function()
		if tUI.category == sKey then return end

		tUI.category = sKey
		tUI.FillGrid()
	end

	return vButton
end

local function CreateCategoryBar(vParent, RNDX, tUI, x, y, w)
	local C = Aeris.Inventory.Draw.Colors
	local iPad = RY(6)

	local vBar = vParent:Add("DPanel")
	vBar:SetPos(x, y)
	vBar:SetSize(w, RY(54) + iPad * 2)
	vBar.Buttons = {}

	for _, sKey in ipairs(GetCategoryKeys()) do
		vBar.Buttons[#vBar.Buttons + 1] = CreateCategoryButton(vBar, RNDX, tUI, sKey)
	end

	vBar.Paint = function(_, bw, bh)
		RNDX.Draw(bh / 2, 0, 0, bw, bh, C.soft)
	end

	vBar.Think = function(self)
		local iTotal = 0
		for _, vButton in ipairs(self.Buttons) do
			vButton.CurrentW = Aeris.Inventory.Draw.Approach(vButton.CurrentW, vButton:GetTargetWidth(), ANIM_SPEED)
			iTotal = iTotal + vButton.CurrentW
		end

		local iGap = (self:GetWide() - iPad * 2 - iTotal) / math.max(#self.Buttons - 1, 1)
		local iX = iPad
		for _, vButton in ipairs(self.Buttons) do
			vButton:SetPos(iX, iPad)
			vButton:SetSize(vButton.CurrentW, RY(54))
			iX = iX + vButton.CurrentW + iGap
		end
	end

	return vBar
end

local function CreateSearchBox(vParent, RNDX, tUI, x, y)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local iIconX = RY(24)
	local iTextX = iIconX + RY(20) + RY(14)

	local vBox = vParent:Add("DPanel")
	vBox:SetPos(x, y)
	vBox:SetSize(RY(300), RY(52))
	vBox.Focus = 0

	local vEntry = vBox:Add("DTextEntry")
	vEntry:SetPos(iTextX - RY(3), 0)
	vEntry:SetSize(vBox:GetWide() - iTextX - RY(16), vBox:GetTall())
	vEntry:SetFont(Draw.Font(16, "Medium"))
	vEntry:SetPaintBackground(false)
	vEntry:SetUpdateOnType(true)

	vEntry.Paint = function(self)
		self:DrawTextEntryText(C.ink, C.accentRing, C.ink)
	end

	vEntry.OnValueChange = function(_, sValue)
		tUI.search = string.Trim(sValue):lower()
		tUI.FillGrid()
	end

	vBox.Paint = function(self, w, h)
		self.Focus = Draw.Approach(self.Focus, vEntry:HasFocus() and 1 or 0, ANIM_SPEED)

		RNDX.Draw(h / 2, 0, 0, w, h, C.soft:Lerp(color_white, self.Focus))
		if self.Focus > 0.01 then
			RNDX.DrawOutlined(h / 2, 0, 0, w, h, ColorAlpha(C.accent, 255 * self.Focus), RY(2))
		end

		RNDX.DrawMaterial(0, iIconX, h / 2 - RY(10), RY(20), RY(20), C.accentText, Draw.Material("search"))
		if vEntry:GetValue() == "" then
			draw.SimpleText("Rechercher un objet...", Draw.Font(16, "Medium"), iTextX, h / 2, C.placeholder, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	vBox.OnMousePressed = function()
		vEntry:RequestFocus()
	end

	return vBox
end

local function PaintBagFooter(RNDX, tUI, vPanel, x, y, w)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local cy = y + RY(18) + RY(15)

	RNDX.Draw(0, x, y, w, RY(2), C.soft)

	local iUsed = Aeris.Inventory:CountUsedSlots(Aeris.Inventory.Client.items)
	local iMax = Aeris.Inventory:GetMaxSlots()
	local iTextW = draw.SimpleText(iUsed .. " / " .. iMax, Draw.Font(14), x, cy, C.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	vPanel.Capacity = Draw.Approach(vPanel.Capacity or 0, iUsed / math.max(iMax, 1), 6)
	local iBarX, iBarW = x + iTextW + RY(10), RY(140)
	RNDX.Draw(RY(4), iBarX, cy - RY(4), iBarW, RY(8), C.track)
	RNDX.Draw(RY(4), iBarX, cy - RY(4), math.max(iBarW * vPanel.Capacity, RY(8)), RY(8), C.accent)

	local tHints = {
		{"Clic droit", "Actions"},
		{"Glisser", "Équiper / Soigner"},
		{"Clic", "Détails"}
	}

	local iX = x + w
	local sFont = Draw.Font(13, "SemiBold")
	for _, tHint in ipairs(tHints) do
		iX = iX - Argon:GetTextWidth(tHint[2], sFont)
		draw.SimpleText(tHint[2], sFont, iX, cy, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local iCapW = Argon:GetTextWidth(tHint[1], Draw.Font(12)) + RY(18)
		iX = iX - RY(6) - iCapW
		Draw.KeyCap(RNDX, tHint[1], iX, cy)
		iX = iX - RY(22)
	end
end

local function GetFilteredItems(tUI)
	local tItems = tUI.byCategory[tUI.category] or {}
	if not tUI.search or tUI.search == "" then return tItems end

	local tFiltered = {}
	for _, tItem in ipairs(tItems) do
		local tItemData = Aeris.Items[tItem.classname]
		if tItemData and string.find(tItemData.name:lower(), tUI.search, 1, true) then
			tFiltered[#tFiltered + 1] = tItem
		end
	end

	return tFiltered
end

local function CreateBagPanel(vRoot, RNDX, tUI, x, y, w, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local iInset = RY(32)
	local iContentW = w - iInset * 2
	local iFooterH = RY(50)
	local iFooterY = h - iInset - iFooterH

	local vPanel = vRoot:Add("DPanel")
	vPanel:SetPos(x, y)
	vPanel:SetSize(w, h)

	vPanel.Paint = function(self, pw, ph)
		RNDX.Draw(RY(35), 0, 0, pw, ph, color_white)
		RNDX.DrawOutlined(RY(35), 0, 0, pw, ph, C.white70, RY(6))
		Draw.SectionHeader(RNDX, iInset, iInset, "SAC", "Vos objets, triés par catégorie")
		PaintBagFooter(RNDX, tUI, self, iInset, iFooterY, iContentW)
	end

	CreateSearchBox(vPanel, RNDX, tUI, w - iInset - RY(300), iInset + Draw.HeaderCenter() - RY(26))

	local iCategoriesY = iInset + RY(56) + RY(18)
	local vCategories = CreateCategoryBar(vPanel, RNDX, tUI, iInset, iCategoriesY, iContentW)

	local iGridY = iCategoriesY + vCategories:GetTall() + RY(18)
	local iBorder = RY(4)
	local iBarW = RY(14)

	local vScroll = vPanel:Add("DScrollPanel")
	vScroll:SetPos(iInset - iBorder, iGridY - iBorder)
	vScroll:SetSize(iContentW + iBorder * 2 + iBarW, iFooterY - RY(18) - iGridY + iBorder * 2)

	local vBar = vScroll:GetVBar()
	vBar:SetWide(iBarW)
	vBar:SetHideButtons(true)
	vBar.Paint = function(_, bw, bh)
		RNDX.Draw(RY(3), bw - RY(6), 0, RY(6), bh, C.track)
	end
	vBar.btnGrip.Paint = function(self, bw, bh)
		local cGrip = (self:IsHovered() or self.Depressed) and C.accent or C.lightBlue
		RNDX.Draw(RY(3), bw - RY(6), 0, RY(6), bh, cGrip)
	end
	Aeris.SetupSmoothScroll(vScroll, vBar)

	local vLayout = vScroll:Add("DIconLayout")
	vLayout:Dock(TOP)
	vLayout:SetBorder(iBorder)
	vLayout:SetSpaceX(RY(14))
	vLayout:SetSpaceY(RY(14))

	function tUI.FillGrid(bInstant)
		vLayout:Clear()

		local tItems = GetFilteredItems(tUI)
		local iIndex = 0
		for _, tItem in ipairs(tItems) do
			if Aeris.Items[tItem.classname] then
				iIndex = iIndex + 1
				CreateItemCell(vLayout, RNDX, tUI, tItem, iIndex, bInstant)
			end
		end

		local bShowAll = tUI.category == CATEGORY_ALL and (tUI.search or "") == ""
		local iEmpty = bShowAll and Aeris.Inventory:GetClientFreeSlots()
			or math.max(MIN_GRID_CELLS - iIndex, (GRID_COLUMNS_HINT - iIndex % GRID_COLUMNS_HINT) % GRID_COLUMNS_HINT)

		for _ = 1, iEmpty do
			iIndex = iIndex + 1
			CreateEmptyCell(vLayout, RNDX, iIndex, bInstant)
		end

		vLayout:InvalidateLayout(true)
		vLayout:SizeToChildren(false, true)
		vScroll:InvalidateLayout(true)
	end

	return vPanel
end


local function PaintScene(RNDX, tUI, vPanel, tItemData, x, y, w, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local iRadius = RY(29)

	Draw.VerticalGradient(RNDX, iRadius, x, y, w, h, C.sceneTop, C.sceneBottom, RNDX.NO_BL + RNDX.NO_BR)

	local iSX, iSY = vPanel:LocalToScreen(x, y)
	render.SetScissorRect(iSX, iSY, iSX + w, iSY + h, true)
	local flSpin = RealTime() * 0.3
	RNDX.DrawCircleOutlined(x + RY(220), y + RY(164), RY(360), C.white20, RY(22))
	RNDX.DrawCircleOutlined(x + RY(220) + math.cos(flSpin) * RY(6), y + RY(164) + math.sin(flSpin) * RY(6), RY(250), ColorAlpha(color_white, 20), RY(4))
	render.SetScissorRect(0, 0, 0, 0, false)

	RNDX.Draw(0, x, y + RY(153), w, RY(22), C.white20)

	if not tItemData then
		draw.SimpleText("?", Draw.Font(90), x + w / 2, y + h / 2 - RY(10), C.white70, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	local flAppear = Draw.EaseOutBack(Draw.Progress(tUI.selectTime, 0.45))
	local flFloat = math.sin(RealTime() * 2) * RY(6)
	local iItemSize = RY(168) * (0.6 + 0.4 * flAppear)
	local flShadowScale = 1 - flFloat / RY(40)

	local iShadowW, iShadowH = RY(120) * flShadowScale, RY(18) * flShadowScale
	RNDX.DrawMaterial(0, x + RY(220) - iShadowW / 2, y + RY(245) - iShadowH / 2, iShadowW, iShadowH, C.shadowGround, Draw.Material("shadow"))

	local iItemX = x + RY(220) - iItemSize / 2
	local iItemY = y + RY(146) - iItemSize / 2 + flFloat + (1 - flAppear) * RY(20)
	surface.SetAlphaMultiplier(math.Clamp(flAppear, 0, 1))
	if IsValid(tUI.detailModel) and Draw.ShouldUseModel(tItemData) then
		tUI.detailModel:SetPos(iItemX, iItemY)
		tUI.detailModel:SetSize(iItemSize, iItemSize)
		tUI.detailModel:PaintManual()
	else
		Draw.ItemIcon(RNDX, tItemData, iItemX, iItemY, iItemSize)
	end
	surface.SetAlphaMultiplier(1)

	local tRarity, iStars = Draw.GetRarity(tItemData.rarity)
	local sRarityFont = Draw.Font(13)
	local iChipH = RY(34)
	local iChipW = RY(6) + RY(22) + RY(8) + Argon:GetTextWidth(tRarity.name, sRarityFont) + (RY(8) + RY(13)) * iStars + RY(14)
	local iChipX, iChipY = x + RY(20), y + RY(20)

	Draw.Shadow(RNDX, iChipH / 2, iChipX, iChipY, iChipW, iChipH, C.shadowDark, RY(4), RY(8))
	RNDX.Draw(iChipH / 2, iChipX, iChipY, iChipW, iChipH, color_white)
	RNDX.DrawCircle(iChipX + RY(6) + RY(11), iChipY + iChipH / 2, RY(22), tRarity.color)

	local iTextX = iChipX + RY(6) + RY(22) + RY(8)
	local iStarX = iTextX + draw.SimpleText(tRarity.name, sRarityFont, iTextX, iChipY + iChipH / 2, C.navy, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	for i = 1, iStars do
		local flStarPop = Draw.EaseOutBack(Draw.Progress(tUI.selectTime + 0.15 + i * 0.06, 0.3))
		local iStar = RY(13) * flStarPop
		local iStarCX = iStarX + RY(8) + RY(13) / 2 + (i - 1) * (RY(8) + RY(13))
		RNDX.DrawMaterial(0, iStarCX - iStar / 2, iChipY + iChipH / 2 - iStar / 2, iStar, iStar, tRarity.color, Draw.Material("star"))
	end

	local tCategory = Aeris.Inventory.Config.Categories[tItemData.category]
	if tCategory then
		Draw.Pill(RNDX, tCategory.name, Draw.Font(13), x + w - RY(20), iChipY, RY(14), (iChipH - draw.GetFontHeight(Draw.Font(13))) / 2,
			C.navy, color_white, TEXT_ALIGN_RIGHT)
	end
end

local function PaintFacts(RNDX, tUI, tItemData, x, y, w)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local iGap = RY(10)
	local iCardW = (w - iGap) / 2
	local iCardH = RY(12) + draw.GetFontHeight(Draw.Font(12, "SemiBold")) + RY(6) + draw.GetFontHeight(Draw.Font(16)) + RY(12)
	local iCount = Aeris.Inventory.Client.items[tUI.selected] or 0
	local sFactLabel, sFactValue = GetItemFact(tItemData)

	local tFacts = {
		{"Possédés", "×" .. iCount},
		{sFactLabel, sFactValue}
	}

	for i, tFact in ipairs(tFacts) do
		local iX = x + (i - 1) * (iCardW + iGap)
		RNDX.Draw(RY(12), iX, y, iCardW, iCardH, color_white)
		draw.SimpleText(tFact[1], Draw.Font(12, "SemiBold"), iX + RY(14), y + RY(12), C.muted)
		draw.SimpleText(tFact[2], Draw.Font(16), iX + RY(14), y + iCardH - RY(12), C.navy, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	return iCardH
end

local function GetHelpTexts(tItemData)
	if tItemData.useType == USE_HELD then
		return "Glissez l'objet sur un Pokémon", "Un seul objet tenu par Pokémon : l'ancien revient dans le sac."
	end

	if IsSelfHealItem(tItemData) then
		return "Soignez-vous avec cette potion", "Impossible si votre dresseur est connecté."
	end

	return "Glissez la potion sur un Pokémon", "Soigne un Pokémon connecté et blessé. Clic droit pour l'ajouter en raccourci."
end

local function PaintHelpBox(RNDX, tItemData, x, y, w, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors

	Draw.Dashed(x, y, w, h, RY(16), RY(3), C.lightBlue)

	local iIconCX = x + RY(16) + RY(26)
	Draw.Shadow(RNDX, RY(26), iIconCX - RY(26), y + h / 2 - RY(26), RY(52), RY(52), C.shadowDark, RY(4), RY(8))
	RNDX.DrawCircle(iIconCX, y + h / 2, RY(52), color_white)
	Draw.ItemIconRotated(tItemData, iIconCX, y + h / 2, RY(36), math.sin(RealTime() * 3) * 8)

	local iTextX = iIconCX + RY(26) + RY(14)
	local sTitle, sText = GetHelpTexts(tItemData)

	draw.SimpleText(sTitle, Draw.Font(16), iTextX, y + RY(14), C.navy)
	local sWrapped = DarkRP.textWrap(sText, Draw.Font(14, "Medium"), x + w - RY(16) - iTextX)
	draw.DrawText(sWrapped, Draw.Font(14, "Medium"), iTextX, y + RY(14) + draw.GetFontHeight(Draw.Font(16)) + RY(2), C.muted)
end

local function GetHelpBoxHeight(tItemData, iWidth)
	local Draw = Aeris.Inventory.Draw
	local iTextW = iWidth - RY(16) * 2 - RY(52) - RY(14)
	local _, sText = GetHelpTexts(tItemData)
	surface.SetFont(Draw.Font(14, "Medium"))
	local _, iTextH = surface.GetTextSize(DarkRP.textWrap(sText, Draw.Font(14, "Medium"), iTextW))

	return math.max(RY(52), draw.GetFontHeight(Draw.Font(16)) + RY(2) + iTextH) + RY(14) * 2
end

local function PaintAvatar(RNDX, tUI, vAvatar, w, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local tSlot = GetTeamSlots()[vAvatar.Slot]
	local tItemData = Aeris.Items[tUI.selected or ""]
	if not tItemData then return end

	local sAction, sReason = GetSlotAction(tUI.selected, tItemData, tSlot)
	vAvatar.Action, vAvatar.Reason = sAction, sReason
	vAvatar.Hover = Draw.Approach(vAvatar.Hover, vAvatar:IsHovered() and sAction and 1 or 0, ANIM_SPEED)

	local flPop = Draw.EaseOutBack(Draw.Progress(tUI.selectTime + 0.1 + vAvatar.Slot * 0.05, 0.35))
	local iSize = w * (0.5 + 0.5 * flPop)
	local cx, cy = w / 2, h / 2 - RY(3) * vAvatar.Hover

	if not tSlot or tSlot.state ~= "pokemon" then
		Draw.Dashed((w - iSize) / 2, (h - iSize) / 2, iSize, iSize, iSize / 2, RY(3), C.dashCard)

		return
	end

	local old = DisableClipping(true)
	surface.SetAlphaMultiplier(sAction and 1 or 0.4)
	Draw.Shadow(RNDX, iSize / 2, cx - iSize / 2, cy - iSize / 2, iSize, iSize, C.shadowDark, RY(4), RY(4))
	RNDX.DrawCircle(cx, cy, iSize, color_white)
	Aeris.PokemonIcon:Draw(RNDX, tSlot.pokemonId, cx - iSize * 0.44, cy - iSize * 0.44, iSize * 0.88, iSize * 0.88)

	local bHolder = sAction == "unequip"
	if bHolder or vAvatar.Hover > 0.01 then
		local cRing = bHolder and C.accent or ColorAlpha(C.accent, 255 * vAvatar.Hover)
		RNDX.DrawCircleOutlined(cx, cy, iSize + RY(6), cRing, RY(3))
	end
	surface.SetAlphaMultiplier(1)
	DisableClipping(old)
end

local function PaintAvatarTooltip(RNDX, tUI, vAvatar, w)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local tSlot = GetTeamSlots()[vAvatar.Slot]
	if not vAvatar:IsHovered() or not tSlot or tSlot.state ~= "pokemon" then return end

	local sText = tSlot.name
	if vAvatar.Reason then
		sText = sText .. " · " .. vAvatar.Reason
	end

	local old = DisableClipping(true)
	Draw.Pill(RNDX, sText, Draw.Font(12), w / 2, -RY(32), RY(10), RY(5), C.navy, color_white, TEXT_ALIGN_CENTER)
	DisableClipping(old)
end

local function CreateActionButton(vParent, RNDX, sText, bDanger, fnClick)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors

	local vButton = vParent:Add("Aeris:Button")
	vButton:SetText("")
	vButton:SetTall(RY(58))
	vButton.Hover = 0
	vButton.Label = sText

	local cHover = bDanger and C.red or C.accent
	vButton.Paint = function(self, w, h)
		self.Hover = Draw.Approach(self.Hover, self:IsHovered() and 1 or 0, ANIM_SPEED)
		local iLift = RY(2) * self.Hover

		Draw.Shadow(RNDX, RY(12), 0, -iLift, w, h, C.shadowDark, RY(4), RY(8))
		RNDX.Draw(RY(12), 0, -iLift, w, h, color_white:Lerp(cHover, self.Hover))
		RNDX.DrawOutlined(RY(12), 0, -iLift, w, h, C.cardBorder, RY(1))
		draw.SimpleText(self.Label, Draw.Font(20), w / 2, h / 2 - iLift, C.ink:Lerp(color_white, self.Hover), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	vButton.DoClick = fnClick

	return vButton
end

local function AskLeaveTrainer()
	Aeris.Modals:CreateModal({
		title = "QUITTER L'ÉQUIPE",
		content = "Vous n'aurez plus de dresseur et pourrez être capturé.",
		confirm = "Quitter",
		type = "two-choices",
		callback = function()
			Aeris.PokemonCatch:RequestLeaveTrainer()
		end
	})
end

local function PaintTrainerCard(RNDX, tTrainer, x, y, w, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local iIcon = RY(84)
	local iTextX = x + RY(18) + iIcon + RY(18)
	local cState = tTrainer.online and C.green or C.muted

	Draw.Shadow(RNDX, RY(16), x, y, w, h, C.cardBorder, RY(4), RY(8))
	RNDX.Draw(RY(16), x, y, w, h, color_white)
	RNDX.DrawOutlined(RY(16), x, y, w, h, C.cardBorder, RY(2))
	RNDX.DrawCircle(x + RY(18) + iIcon / 2, y + h / 2, iIcon, C.soft)
	RNDX.DrawMaterial(0, x + RY(18) + RY(20), y + h / 2 - RY(22), RY(44), RY(44), C.accent, Argon:Material("aeris/scoreboard/trainer.png"))

	draw.SimpleText(tTrainer.name, Draw.Font(22), iTextX, y + h / 2, C.navy, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	RNDX.DrawCircle(iTextX + RY(5), y + h / 2 + RY(18), RY(10), cState)
	draw.SimpleText(tTrainer.online and "En ligne" or "Hors ligne", Draw.Font(13), iTextX + RY(16), y + h / 2 + RY(18), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function CreateTrainerPanel(vRoot, RNDX, x, y, w, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local iInset = RY(32)
	local iCardY, iCardH = iInset + RY(68), RY(120)

	local vPanel = vRoot:Add("DPanel")
	vPanel:SetPos(x, y)
	vPanel:SetSize(w, h)

	local vLeave = CreateActionButton(vPanel, RNDX, "Quitter l'équipe", true, AskLeaveTrainer)
	vLeave:SetPos(iInset, iCardY + iCardH + RY(16))
	vLeave:SetWide(w - iInset * 2)
	vLeave:SetVisible(false)

	vPanel.Think = function()
		vLeave:SetVisible(istable(Aeris.PokemonCatch.MyTrainer))
	end

	vPanel.Paint = function(_, pw, ph)
		local tTrainer = Aeris.PokemonCatch.MyTrainer
		local sSubtitle = tTrainer and "Vous faites partie de son équipe" or "Aucun dresseur pour le moment"
		if tTrainer == nil then sSubtitle = "Chargement..." end

		RNDX.Draw(RY(35), 0, 0, pw, ph, C.soft)
		RNDX.DrawOutlined(RY(35), 0, 0, pw, ph, C.white70, RY(6))
		Draw.SectionHeader(RNDX, iInset, iInset, "MON DRESSEUR", sSubtitle)

		if tTrainer then
			PaintTrainerCard(RNDX, tTrainer, iInset, iCardY, pw - iInset * 2, iCardH)
		elseif tTrainer == false then
			draw.SimpleText("Vous n'avez pas de dresseur.", Draw.Font(16, "Medium"), pw / 2, ph / 2, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	Aeris.PokemonCatch:RequestMyTrainer()

	return vPanel
end

local function CreateQuantityChoice(vPicker, RNDX, tUI, iQuantity, bEnough)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors

	local vChoice = vPicker:Add("Aeris:Button")
	vChoice:SetText("")
	vChoice:SetEnabled(bEnough)
	vChoice:SetCursor(bEnough and "hand" or "no")
	vChoice.Hover = 0
	vChoice.Active = tUI.useCount == iQuantity and 1 or 0

	vChoice.Paint = function(self, w, h)
		self.Hover = Draw.Approach(self.Hover, bEnough and self:IsHovered() and 1 or 0, ANIM_SPEED)
		self.Active = Draw.Approach(self.Active, tUI.useCount == iQuantity and 1 or 0, ANIM_SPEED)

		RNDX.Draw(RY(12), 0, 0, w, h, (bEnough and color_white or C.track):Lerp(C.accent, self.Active))
		RNDX.DrawOutlined(RY(12), 0, 0, w, h, C.cardBorder:Lerp(C.accent, math.max(self.Hover, self.Active)), RY(2))
		draw.SimpleText("×" .. iQuantity, Draw.Font(16), w / 2, h / 2,
			(bEnough and C.ink or C.disabled):Lerp(color_white, self.Active), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	vChoice.DoClick = function()
		tUI.useCount = iQuantity
	end

	return vChoice
end

local function CreateQuantityPicker(vPanel, RNDX, tUI, x, iBottom, w)
	local Draw = Aeris.Inventory.Draw
	local iOwned = Aeris.Inventory.Client.items[tUI.selected] or 0
	local tQuantities = Aeris.Inventory.Config.UseQuantities
	local iGap, iChoiceH = RY(10), RY(46)
	local iChoiceY = draw.GetFontHeight(Draw.Font(13)) + RY(8)
	local iChoiceW = (w - iGap * (#tQuantities - 1)) / #tQuantities

	if tUI.useCount > iOwned then tUI.useCount = 1 end

	local vPicker = vPanel:Add("DPanel")
	vPicker:SetSize(w, iChoiceY + iChoiceH)
	vPicker:SetPos(x, iBottom - vPicker:GetTall())
	vPicker.Paint = function()
		draw.SimpleText("QUANTITÉ", Draw.Font(13), 0, 0, Draw.Colors.accentText)
	end

	for i, iQuantity in ipairs(tQuantities) do
		local vChoice = CreateQuantityChoice(vPicker, RNDX, tUI, iQuantity, iQuantity <= iOwned)
		vChoice:SetPos((i - 1) * (iChoiceW + iGap), iChoiceY)
		vChoice:SetSize(iChoiceW, iChoiceH)
	end

	return vPicker
end

local function LayoutDetailActions(tUI, vPanel, RNDX, x, y, w)
	for _, vButton in ipairs(tUI.actionButtons or {}) do
		vButton:Remove()
	end
	tUI.actionButtons = {}

	local sClass = tUI.selected
	local tItemData = Aeris.Items[sClass or ""]
	if not tItemData then return end

	local sPrimary = GetPrimaryAction(sClass, tItemData)
	local bCanDrop = Aeris.Inventory:CanLeaveInventory(sClass) and Aeris.Inventory:CanTransfer(LocalPlayer())
	local iGap = RY(12)

	local vPrimary, vDrop
	if sPrimary then
		vPrimary = CreateActionButton(vPanel, RNDX, sPrimary, false, function()
			SendInventoryAction("Aeris:Inventory:Use", sClass, tUI.useCount)
		end)
		vPrimary.Think = function(self)
			self.Label = tUI.useCount > 1 and sPrimary .. " ×" .. tUI.useCount or sPrimary
			if GetPrimaryAction(sClass, tItemData) ~= sPrimary then tUI.RefreshDetail() end
		end
		tUI.actionButtons[#tUI.actionButtons + 1] = vPrimary
	end

	if bCanDrop then
		vDrop = CreateActionButton(vPanel, RNDX, "Jeter", true, function()
			AskDrop(sClass)
		end)
		tUI.actionButtons[#tUI.actionButtons + 1] = vDrop
	end

	local iDropW = vDrop and Argon:GetTextWidth("Jeter", Aeris.Inventory.Draw.Font(20)) + RY(48) or 0
	if vPrimary then
		vPrimary:SetPos(x, y)
		vPrimary:SetWide(vDrop and w - iDropW - iGap or w)
	end

	if vDrop then
		vDrop:SetPos(vPrimary and x + w - iDropW or x, y)
		vDrop:SetWide(vPrimary and iDropW or w)
	end

	if vPrimary and IsBatchItem(tItemData) then
		tUI.actionButtons[#tUI.actionButtons + 1] = CreateQuantityPicker(vPanel, RNDX, tUI, x, y - RY(14), w)
	end

	for i, vButton in ipairs(tUI.actionButtons) do
		vButton:SetAlpha(0)
		vButton:AlphaTo(255, 0.25, 0.1 + i * 0.05)
	end
end

local function PaintDetailContent(RNDX, tUI, vPanel, tItemData, x, y, w)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local flAppear = Draw.EaseOut(Draw.Progress(tUI.selectTime, 0.35))
	local iSlide = (1 - flAppear) * RY(16)

	surface.SetAlphaMultiplier(flAppear)
	if not tItemData then
		draw.SimpleText("Aucun objet sélectionné", Draw.Font(24), x, y, C.navy)
		draw.SimpleText("Cliquez sur un objet du sac pour l'inspecter.", Draw.Font(16, "Medium"), x, y + RY(40), C.muted)
		surface.SetAlphaMultiplier(1)

		return
	end

	local iY = y
	draw.SimpleText(tItemData.name, Draw.Font(32), x + iSlide, iY, C.navy)
	iY = iY + draw.GetFontHeight(Draw.Font(32)) + RY(4)

	local sFont = Draw.Font(16, "Medium")
	local sDesc = DarkRP.textWrap(tItemData.description or "", sFont, w)
	surface.SetFont(sFont)
	local _, iDescH = surface.GetTextSize(sDesc)
	draw.DrawText(sDesc, sFont, x + iSlide, iY, C.muted)
	iY = iY + iDescH + RY(14)

	iY = iY + PaintFacts(RNDX, tUI, tItemData, x, iY, w) + RY(14)

	if IsTeamTargetItem(tItemData) and #GetTeamSlots() > 0 then
		local sLabel = tItemData.useType == USE_HELD and "ÉQUIPER SUR" or "SOIGNER"
		draw.SimpleText(sLabel, Draw.Font(13), x, iY + RY(8), C.accentText)
		tUI.avatarsY = iY + RY(8) + draw.GetFontHeight(Draw.Font(13)) + RY(10)
	else
		tUI.avatarsY = nil
	end

	surface.SetAlphaMultiplier(1)
end

local function CreateDetailPanel(vRoot, RNDX, tUI, x, y, w, h)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local iBorder = RY(6)
	local iSceneH = RY(300)
	local iPadX = RY(28)
	local iContentX = iBorder + iPadX
	local iContentW = w - iContentX * 2
	local iBottom = h - iBorder - RY(28)
	local iActionsY = iBottom - RY(58)

	local vPanel = vRoot:Add("DPanel")
	vPanel:SetPos(x, y)
	vPanel:SetSize(w, h)

	tUI.detailModel = Draw.CreateModelPanel(vPanel, RY(168))

	local tAvatars = {}
	local iAvatarSize = RY(66)
	local iMaxSlots = Aeris.PokemonCatch and Aeris.PokemonCatch:GetTeamMaxSlots() or 5
	for iSlot = 1, iMaxSlots do
		local vAvatar = vPanel:Add("Aeris:Button")
		vAvatar:SetText("")
		vAvatar:SetSize(iAvatarSize, iAvatarSize)
		vAvatar:SetPos(iContentX + (iSlot - 1) * (iAvatarSize + RY(10)), 0)
		vAvatar:SetVisible(false)
		vAvatar.Slot = iSlot
		vAvatar.Hover = 0

		vAvatar.Paint = function(self, aw, ah)
			PaintAvatar(RNDX, tUI, self, aw, ah)
		end
		vAvatar.PaintOver = function(self, aw)
			PaintAvatarTooltip(RNDX, tUI, self, aw)
		end
		vAvatar.DoClick = function(self)
			local tItemData = Aeris.Items[tUI.selected or ""]
			if not self.Action or not tItemData then return end

			RunSlotAction(tUI, tUI.selected, tItemData, GetTeamSlots()[iSlot], self.Action)
		end

		tAvatars[iSlot] = vAvatar
	end

	vPanel.Think = function()
		local bShow = tUI.avatarsY ~= nil
		for _, vAvatar in ipairs(tAvatars) do
			vAvatar:SetVisible(bShow)
			if bShow then
				vAvatar:SetY(tUI.avatarsY)
			end
		end
	end

	vPanel.Paint = function(self, pw, ph)
		local tItemData = Aeris.Items[tUI.selected or ""]

		RNDX.Draw(RY(35), 0, 0, pw, ph, C.soft)
		PaintScene(RNDX, tUI, self, tItemData, iBorder, iBorder, pw - iBorder * 2, iSceneH)
		RNDX.DrawOutlined(RY(35), 0, 0, pw, ph, C.white70, iBorder)
		PaintDetailContent(RNDX, tUI, self, tItemData, iContentX, iBorder + iSceneH + RY(24), iContentW)

		if tItemData and IsTeamTargetItem(tItemData) then
			local iHelpH = GetHelpBoxHeight(tItemData, iContentW)
			local iHelpY = (#tUI.actionButtons > 0 and iActionsY - RY(14) or iBottom) - iHelpH
			PaintHelpBox(RNDX, tItemData, iContentX, iHelpY, iContentW, iHelpH)
		end
	end

	function tUI.RefreshDetail()
		local tItemData = Aeris.Items[tUI.selected or ""]
		if tItemData and Draw.ShouldUseModel(tItemData) then
			Draw.SetupModel(tUI.detailModel, tItemData.model)
		end

		LayoutDetailActions(tUI, vPanel, RNDX, iContentX, iActionsY, iContentW)
	end

	return vPanel
end


local function PaintToast(RNDX, tUI, w)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local tToast = tUI.toast
	if not tToast then return end

	local flAge = RealTime() - tToast.time
	if flAge > TOAST_DURATION then
		tUI.toast = nil

		return
	end

	local flIn = Draw.EaseOutBack(math.Clamp(flAge / 0.4, 0, 1))
	local flOut = math.Clamp((TOAST_DURATION - flAge) / 0.3, 0, 1)
	local sFont = Draw.Font(17)
	local iH = RY(64)
	local iW = RY(10) + RY(46) + RY(14) + Argon:GetTextWidth(tToast.text, sFont) + RY(24)
	local x = w / 2 - iW / 2
	local y = RY(1010) + (1 - flIn) * RY(80) + (1 - flOut) * RY(20)

	surface.SetAlphaMultiplier(math.min(flAge / 0.2, 1) * flOut)
	Draw.Shadow(RNDX, iH / 2, x, y, iW, iH, C.shadowPanel, RY(24), RY(48))
	RNDX.Draw(iH / 2, x, y, iW, iH, C.navy)
	RNDX.DrawCircle(x + RY(10) + RY(23), y + iH / 2, RY(46), color_white)
	Draw.ItemIcon(RNDX, tToast.item, x + RY(10) + RY(6), y + iH / 2 - RY(17), RY(34))
	draw.SimpleText(tToast.text, sFont, x + RY(70), y + iH / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

local function PaintDragGhost(RNDX, tUI, vOverlay)
	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors
	local tDrag = tUI.drag
	if not tDrag then return end

	local mx, my = vOverlay:LocalCursorPos()
	local flPop = Draw.EaseOutBack(Draw.Progress(tDrag.start, 0.25))
	local iSize = RY(96) * flPop
	local flAngle = 8 + math.sin(RealTime() * 6) * 4

	Draw.Shadow(RNDX, iSize / 2, mx - iSize / 2, my - iSize / 2, iSize, iSize, C.shadowDrag, RY(16), RY(30))
	RNDX.DrawCircle(mx, my, iSize, color_white)
	Draw.ItemIconRotated(tDrag.data, mx, my, RY(64) * flPop, flAngle)
end

local function WatchHeldItems(tUI)
	for _, tSlot in ipairs(GetTeamSlots()) do
		local sHeld = tSlot.heldItem or false
		local sKnown = tUI.knownHeld[tSlot.index]
		tUI.knownHeld[tSlot.index] = sHeld

		if sKnown == nil or sKnown == sHeld or tSlot.state ~= "pokemon" then continue end

		local tItemData = Aeris.Items[sHeld or sKnown]
		if not tItemData then continue end

		local sVerb = sHeld and " confié à " or " retiré de "
		tUI.ShowToast(tItemData, tItemData.name .. sVerb .. tSlot.name)
	end
end

local function CreateOverlay(vRoot, RNDX, tUI)
	local vOverlay = vRoot:Add("DPanel")
	vOverlay:SetSize(vRoot:GetSize())
	vOverlay:SetMouseInputEnabled(false)

	vOverlay.Think = function()
		WatchHeldItems(tUI)

		if tUI.drag and not input.IsMouseDown(MOUSE_LEFT) then
			tUI.EndDrag()
		end
	end

	vOverlay.Paint = function(self, w)
		PaintDragGhost(RNDX, tUI, self)
		PaintToast(RNDX, tUI, w)
	end

	return vOverlay
end


local function AnimatePanelIn(vPanel, flDelay)
	local iX, iY = vPanel:GetPos()
	vPanel:SetAlpha(0)
	vPanel:SetPos(iX, iY + RY(30))
	vPanel:AlphaTo(255, 0.35, flDelay)
	vPanel:MoveTo(iX, iY, 0.45, flDelay, 0.3)
end

local function SelectFirstItemIfNeeded(tUI)
	if tUI.selected and Aeris.Inventory.Client.items[tUI.selected] then return end

	local tFirst = GetFilteredItems(tUI)[1]
	tUI.Select(tFirst and tFirst.classname)
end

local function CreateInventoryInterface(vContent)
	local RNDX = Argon.RNDX
	if not RNDX then return end

	local Draw = Aeris.Inventory.Draw
	local C = Draw.Colors

	local tUI = {
		category = CATEGORY_ALL,
		search = "",
		cards = {},
		knownHeld = {},
		actionButtons = {},
		useCount = 1,
		selectTime = RealTime()
	}

	local vRoot = vContent:Add("DPanel")
	vRoot:SetSize(vContent:GetSize())
	vRoot:SetPaintBackground(false)
	tUI.root = vRoot

	function tUI.Select(sClass)
		if tUI.selected == sClass and sClass then return end

		tUI.selected = sClass
		tUI.useCount = 1
		tUI.selectTime = RealTime()
		if tUI.RefreshDetail then
			tUI.RefreshDetail()
		end
	end

	function tUI.ShowToast(tItemData, sText)
		tUI.toast = {item = tItemData, text = sText, time = RealTime()}
		Aeris:PlaySound("common_decide", 0.4)
	end

	function tUI.EndDrag()
		local tDrag = tUI.drag
		tUI.drag = nil
		if not tDrag then return end

		for _, vCard in ipairs(tUI.cards) do
			if not IsValid(vCard) or not vCard:ContainsCursor() then continue end

			local tSlot = GetTeamSlots()[vCard.Slot]
			local sAction = GetSlotAction(tDrag.class, tDrag.data, tSlot)
			if sAction and sAction ~= "unequip" then
				RunSlotAction(tUI, tDrag.class, tDrag.data, tSlot, sAction)
			end

			return
		end
	end

	local iPadX, iTop, iBottom, iGap = RY(48), RY(156), RY(40), RY(28)
	local iH = vRoot:GetTall() - iTop - iBottom
	local iTeamW, iDetailW = RY(520), RY(452)
	local iBagX = iPadX + iTeamW + iGap
	local iDetailX = vRoot:GetWide() - iPadX - iDetailW
	local iBagW = iDetailX - iGap - iBagX

	tUI.byCategory = BuildCategoriesLayout(Aeris.Inventory:GetClientInventory())

	local bPokemon = LocalPlayer():GetCharacterType() == "pokemon"
	local vTeam = bPokemon and CreateTrainerPanel(vRoot, RNDX, iPadX, iTop, iTeamW, iH)
		or CreateTeamPanel(vRoot, RNDX, tUI, iPadX, iTop, iTeamW, iH)
	local vBag = CreateBagPanel(vRoot, RNDX, tUI, iBagX, iTop, iBagW, iH)
	local vDetail = CreateDetailPanel(vRoot, RNDX, tUI, iDetailX, iTop, iDetailW, iH)
	CreateOverlay(vRoot, RNDX, tUI)

	vRoot.Paint = function()
		for _, vPanel in ipairs({vTeam, vBag, vDetail}) do
			local px, py = vPanel:GetPos()
			surface.SetAlphaMultiplier(vPanel:GetAlpha() / 255)
			Draw.Shadow(RNDX, RY(35), px, py, vPanel:GetWide(), vPanel:GetTall(), C.shadowPanel, RY(24), RY(48))
		end
		surface.SetAlphaMultiplier(1)
	end

	AnimatePanelIn(vTeam, 0)
	AnimatePanelIn(vBag, 0.06)
	AnimatePanelIn(vDetail, 0.12)

	tUI.FillGrid()
	SelectFirstItemIfNeeded(tUI)
	tUI.RefreshDetail()

	Aeris.Inventory:OnClientInventoryUpdated(function()
		if not IsValid(vRoot) then return end

		tUI.byCategory = BuildCategoriesLayout(Aeris.Inventory:GetClientInventory())
		tUI.FillGrid(true)
		SelectFirstItemIfNeeded(tUI)
		tUI.RefreshDetail()
	end)

	Aeris.Inventory:RequestSync()
end

Aeris.tMainFrameTabs = Aeris.tMainFrameTabs or {}
Aeris.tMainFrameTabs["inventory"] = {
	name = "Inventaire",
	icon = "aeris/inventory_v2/bag.png",
	order = 5,
	func = CreateInventoryInterface
}

hook.Add("PlayerButtonDown", "Aeris.Inventory:OpenMenu", function(pPlayer, iButton)
	if pPlayer ~= LocalPlayer() then return end
	if string.upper(input.GetKeyName(iButton)) ~= Aeris.Bind:GetBindValue("aeris_inventory_menu_key") then return end

	Aeris:OpenMainFrame("inventory")
end)

