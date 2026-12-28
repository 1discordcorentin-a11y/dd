-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/missions/client/cl_main.lua
local CFG = Aeris.Missions.Config
local MENU_W = 1020
local HEADER_H, FOOTER_H = 112, 80
local PAD = 28
local LIST_TOP = 18
local ROW_H, ROW_GAP = 120, 12
local BADGE_SIZE = 56
local BADGE_X = 26
local STRIPE_W = 8
local ACTION_W, ACTION_H = 150, 52
local RIGHT_PAD = 22
local RIGHT_W = 400
local UNITS_TO_METERS = 0.01905
local NOTIFY_TIME = 5
local BAR_H = 10
local COIN_SIZE = 28
local REWARD_OFFSET = 19
local ITEM_SIZE = 40
local BADGE_FONT, LONG_BADGE_FONT = 16, 11
local LONG_GOAL = 100
local SOFT_ALPHA = 36
local MAT_HEADER = "aeris/police/report.png"
local MAT_COIN = "aeris/coin.png"

Aeris.Missions.Slots = Aeris.Missions.Slots or {}
Aeris.Missions.ResetAt = Aeris.Missions.ResetAt or 0

local STATES = {
	new = {
		label = "À prendre",
		back = "goldSoft",
		text = "goldDark",
		accent = "goldDark",
		action = "Accepter",
		style = "primary",
	},
	active = {label = "En cours", back = "surface", text = "brandStrong", accent = "brand"},
	ready = {
		label = "À rendre",
		back = "greenSoft",
		text = "green",
		accent = "green",
		action = "Rendre",
		style = "green",
	},
	done = {label = "Réussie", back = "greenSoft", text = "green", accent = "green"},
}

local RARITY_COLORS = {}
for iRarity, tRarity in ipairs(CFG.Rarities) do
	local cRarity = Aeris.Inventory.Draw.GetRarity(tRarity.style).color
	RARITY_COLORS[iRarity] = {soft = ColorAlpha(cRarity, SOFT_ALPHA), strong = cRarity}
end

local vMenu, eRanger, vGuide

local function getState(tSlot)
	if tSlot.done then return STATES.done end
	if not tSlot.taken then return STATES.new end

	return tSlot.progress >= Aeris.Missions:GetGoal(tSlot) and STATES.ready or STATES.active
end

local function countDone()
	local iDone = 0
	for _, tSlot in ipairs(Aeris.Missions.Slots) do
		if tSlot.done then iDone = iDone + 1 end
	end

	return iDone
end

function Aeris.Missions:HasPending()
	return countDone() < #self.Slots
end

function Aeris.Missions:NeedsRanger()
	for _, tSlot in ipairs(self.Slots) do
		if getState(tSlot).action then return true end
	end

	return false
end

function Aeris.Missions:RequestMenu(eNPC)
	eRanger = eNPC
	net.Start("Aeris.Missions:Request")
	net.SendToServer()
end

local function findRanger()
	local vPos = LocalPlayer():GetPos()
	local tFloor = Aeris.HUD.GetMapFloor(vPos.z)
	local vNearest, fNearest
	for _, tPosition in ipairs(CFG.Positions[game.GetMap()] or {}) do
		local fDistance = vPos:Distance(tPosition.pos)
		if Aeris.HUD.IsOnMapFloor(tPosition.pos, tFloor) and (not fNearest or fDistance < fNearest) then
			vNearest, fNearest = tPosition.pos, fDistance
		end
	end

	return vNearest, fNearest
end

local function paintIconTag(sText, sIcon, iIconSize, iRight, iY, cBack, cText)
	local iTagW = Aeris.Police.UI.Tag(sText, iRight, iY, cBack, cText, true)
	Argon.RNDX.DrawMaterial(0, iRight - iTagW - RY(iIconSize + 6), iY - RY(iIconSize / 2), RY(iIconSize),
		RY(iIconSize), color_white, Argon:Material(sIcon))
end

local function paintReward(tSlot, iRight, h)
	local UI = Aeris.Police.UI
	local iXP, iMoney = Aeris.Missions:GetReward(LocalPlayer(), tSlot)
	local tItem = Aeris.Items[tSlot.item]
	local iY = h / 2 - RY(REWARD_OFFSET)
	if iXP > 0 then
		UI.Tag("+" .. Aeris:FormatMoney(iXP) .. " XP", iRight, iY, UI.Colors.surface, UI.Colors.brandStrong, true)
	else
		paintIconTag("+" .. Aeris:FormatMoney(iMoney), MAT_COIN, COIN_SIZE, iRight, iY, UI.Colors.goldSoft,
			UI.Colors.goldDark)
	end
	paintIconTag(tSlot.count .. " × " .. tItem.name, tItem.icon, ITEM_SIZE, iRight, h / 2 + RY(REWARD_OFFSET),
		RARITY_COLORS[tSlot.rarity].soft, UI.Colors.ink)
end

local function paintBadge(tSlot, tState, h)
	local UI = Aeris.Police.UI
	local iGoal = Aeris.Missions:GetGoal(tSlot)
	local iX = RY(BADGE_X + BADGE_SIZE / 2)
	Argon.RNDX.DrawCircle(iX, h / 2, RY(BADGE_SIZE), UI.Colors[tState.accent])
	local sFont = UI.Font(iGoal >= LONG_GOAL and LONG_BADGE_FONT or BADGE_FONT, "Bold")
	draw.SimpleText(math.min(tSlot.progress, iGoal) .. "/" .. iGoal, sFont, iX, h / 2, UI.Colors.white,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function paintMission(self, w, h)
	local UI = Aeris.Police.UI
	local tSlot = Aeris.Missions.Slots[self.iSlot]
	local cRarity = RARITY_COLORS[tSlot.rarity].strong
	local sFont = UI.Font(18, "Bold")
	local iX = RY(BADGE_X + BADGE_SIZE + 18)
	local iBarW = w - iX - RY(RIGHT_W)
	local tState = getState(tSlot)
	local iFilled = iBarW * math.min(tSlot.progress / Aeris.Missions:GetGoal(tSlot), 1)

	UI.Box(RY(STRIPE_W / 2), RY(8), RY(14), RY(STRIPE_W), h - RY(28), cRarity)
	paintBadge(tSlot, tState, h)
	if not tSlot.done then paintReward(tSlot, w - RY(RIGHT_PAD + ACTION_W + 16), h) end
	if not self.bAction then
		UI.Tag(tState.label, w - RY(RIGHT_PAD), h / 2, UI.Colors[tState.back], UI.Colors[tState.text], true)
	end
	UI.Tag(CFG.Rarities[tSlot.rarity].name, iX, RY(29), cRarity, UI.Colors.white)
	draw.SimpleText(UI.Fit(Aeris.Missions:GetText(tSlot), sFont, iBarW), sFont, iX, h / 2 + RY(24),
		UI.Colors.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	UI.Box(RY(BAR_H / 2), iX, h / 2 + RY(32), iBarW, RY(BAR_H), UI.Colors.border)
	if iFilled > 0 then
		UI.Box(RY(BAR_H / 2), iX, h / 2 + RY(32), iFilled, RY(BAR_H), UI.Colors[tState.accent])
	end
end

local function paintMenu(self, w, h)
	local UI = Aeris.Police.UI
	local bClipping = DisableClipping(true)
	surface.SetDrawColor(0, 0, 0, 110)
	surface.DrawRect(-self:GetX(), -self:GetY(), ScrW(), ScrH())
	DisableClipping(bClipping)

	UI.Card(RY(28), 0, 0, w, h, UI.Colors.white)
	Argon.RNDX.DrawCircle(RY(PAD + 30), RY(HEADER_H / 2), RY(60), UI.Colors.brand)
	Argon.RNDX.DrawMaterial(0, RY(PAD + 12), RY(HEADER_H / 2 - 18), RY(36), RY(36), color_white,
		Argon:Material(MAT_HEADER))
	draw.SimpleText("Missions du jour", UI.Font(27, "Bold"), RY(PAD + 78), RY(HEADER_H / 2 + 3), UI.Colors.ink,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(countDone() .. " / " .. CFG.Count .. " réussies", UI.Font(17, "Medium"), RY(PAD + 78),
		RY(HEADER_H / 2 + 5), UI.Colors.muted)
	surface.SetDrawColor(UI.Colors.surface)
	surface.DrawRect(RY(PAD), RY(HEADER_H), w - RY(PAD * 2), RY(2))

	local iLeft = math.max(0, Aeris.Missions.ResetAt - CurTime())
	draw.SimpleText("Nouvelles missions dans " .. UI.Duration(iLeft), UI.Font(16, "Medium"), RY(PAD),
		h - RY(FOOTER_H / 2), UI.Colors.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function addAction(vRow, tState)
	local vButton = Aeris.Police.UI.Button(vRow, tState.action, tState.style, function()
		net.Start("Aeris.Missions:Act")
		net.WriteEntity(vMenu.eNPC)
		net.WriteUInt(vRow.iSlot, 2)
		net.SendToServer()
	end)
	vButton:SetSize(RY(ACTION_W), RY(ACTION_H))
	vButton:SetPos(RY(MENU_W - PAD * 2 - RIGHT_PAD - ACTION_W), RY((ROW_H - ACTION_H) / 2))
end

local function fillRows()
	local UI = Aeris.Police.UI
	vMenu.vRows:Clear()
	for i, tSlot in ipairs(Aeris.Missions.Slots) do
		local vRow = UI.Panel(vMenu.vRows, function(self, w, h)
			UI.Box(RY(16), 0, 0, w, h, UI.Colors.soft, UI.Colors.surface)
			paintMission(self, w, h)
		end)
		local tState = getState(tSlot)
		vRow.iSlot = i
		vRow.bAction = tState.action ~= nil and IsValid(vMenu.eNPC)
		vRow:SetPos(0, RY((i - 1) * (ROW_H + ROW_GAP)))
		vRow:SetSize(RY(MENU_W - PAD * 2), RY(ROW_H))
		if vRow.bAction then addAction(vRow, tState) end
	end
end

local function addGuide()
	local vRanger, fDistance = findRanger()
	if not vRanger or not Aeris.Missions:NeedsRanger() then return end

	local sLabel = "Trouver un Ranger · " .. math.Round(fDistance * UNITS_TO_METERS) .. " m"
	local vButton = Aeris.Police.UI.Button(vMenu, sLabel, "primary", function()
		vGuide = vRanger
		Aeris.HUD.vWaypoint = vRanger
		vMenu:Remove()
		notification.AddLegacy("Le Ranger le plus proche est en rouge sur ta carte.", NOTIFY_HINT, NOTIFY_TIME)
	end)
	vButton:SetPos(RY(MENU_W - PAD) - vButton:GetWide(), vMenu:GetTall() - (RY(FOOTER_H) + vButton:GetTall()) / 2)
end

local function openMenu(eNPC)
	if IsValid(vMenu) then vMenu:Remove() end

	local UI = Aeris.Police.UI
	local iListH = CFG.Count * (ROW_H + ROW_GAP)
	vMenu = vgui.Create("Aeris:Frame")
	vMenu:SetSize(RY(MENU_W), RY(HEADER_H + LIST_TOP + iListH + FOOTER_H))
	vMenu:Center()
	vMenu:MakePopup()
	vMenu.Paint = paintMenu
	vMenu.eNPC = eNPC

	vMenu.vRows = UI.Panel(vMenu)
	vMenu.vRows:SetPos(RY(PAD), RY(HEADER_H + LIST_TOP))
	vMenu.vRows:SetSize(RY(MENU_W - PAD * 2), RY(iListH))
	fillRows()

	if IsValid(eNPC) == false then
		addGuide()
	elseif Aeris.HUD.vWaypoint == vGuide then
		Aeris.HUD.vWaypoint = nil
	end

	local vClose = UI.CloseButton(vMenu, function() vMenu:Remove() end)
	vClose:SetPos(RY(MENU_W - PAD - 48), RY(HEADER_H / 2 - 24))
end

net.Receive("Aeris.Missions:Sync", function()
	local bOpen = net.ReadBool()
	Aeris.Missions.ResetAt = CurTime() + net.ReadUInt(17)
	for i = 1, CFG.Count do
		Aeris.Missions.Slots[i] = {
			id = net.ReadString(),
			rarity = net.ReadUInt(2),
			item = net.ReadString(),
			count = net.ReadUInt(6),
			progress = net.ReadUInt(8),
			taken = net.ReadBool(),
			done = net.ReadBool(),
		}
	end

	if bOpen then
		openMenu(eRanger)
		eRanger = nil
	elseif IsValid(vMenu) then
		fillRows()
	end
end)

hook.Add("Aeris:Loaded", "aeris/missions/register-bind", function()
	Aeris.Bind:RegisterAction("aeris_missions_menu", function()
		if IsValid(vMenu) then return vMenu:Remove() end

		Aeris.Missions:RequestMenu()
	end)

	for _, tPosition in ipairs(CFG.Positions[game.GetMap()] or {}) do
		table.insert(Aeris.HUD.Config.MinimapBlips, {icon = CFG.Blip, size = 14, pos = tPosition.pos})
	end
end)

