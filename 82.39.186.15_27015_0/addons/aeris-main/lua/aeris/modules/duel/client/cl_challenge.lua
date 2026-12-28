-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/duel/client/cl_challenge.lua
local CFG = Aeris.Duel.Config

local ANSWER_CLOSED, ANSWER_REFUSED, ANSWER_ACCEPTED = 0, 1, 2
local MENU_W, MENU_H = 620, 560
local MENU_REFRESH = 1
local HEADER_H = 112
local PAD = 28
local ROW_H = 76
local MAT_HEADER = "aeris/weaponselector/fight.png"

local vChallenge
local vMenu

local function sendAnswer(iAnswer)
	net.Start("Aeris.Duel:Answer")
	net.WriteUInt(iAnswer, 2)
	net.SendToServer()
end

net.Receive("Aeris.Duel:Challenge", function()
	local pChallenger = Entity(net.ReadUInt(8))
	local flEnd = net.ReadFloat()
	if IsValid(pChallenger) == false then return sendAnswer(ANSWER_CLOSED) end

	local sIntro = pChallenger:Nick() .. " te défie en duel !"
	local bAnswered = false
	local function answer(iAnswer)
		if bAnswered then return end

		bAnswered = true
		sendAnswer(iAnswer)
	end

	local tData = {
		title = "Duel",
		content = sIntro,
		confirm = "Accepter",
		type = "two-choices",
		second_choice_text = "Refuser",
		callback = function() answer(ANSWER_ACCEPTED) end,
		second_choice_callback = function() answer(ANSWER_REFUSED) end,
	}

	if IsValid(vMenu) then vMenu:Remove() end
	vChallenge = Aeris.Modals:CreateModal(tData)
	Aeris:PlaySound("notification", 1)

	local fnThink = vChallenge.Think
	vChallenge.Think = function(self)
		tData.content = sIntro .. " Réponse dans " .. math.max(0, math.ceil(flEnd - CurTime())) .. " s"
		fnThink(self)
	end
	vChallenge.OnRemove = function() answer(ANSWER_CLOSED) end
end)

net.Receive("Aeris.Duel:CloseChallenge", function()
	if IsValid(vChallenge) == false then return end

	vChallenge.OnRemove = nil
	vChallenge:Close()
end)

local function getRivals()
	local pLocal = LocalPlayer()
	local iTerrain = Aeris.Duel:GetTerrainAt(pLocal:GetPos())
	local tRivals = {}
	if not iTerrain then return tRivals end

	for _, ply in player.Iterator() do
		if ply == pLocal or ply:IsDormant() or ply:Alive() == false or not ply:GetCharacterType() then continue end
		if Aeris.Fight.IsStaffOnDuty(ply) or Aeris.PokemonCatch:IsPokemonInBall(ply) then continue end
		if Aeris.Duel:IsInTerrain(iTerrain, ply:GetPos()) then tRivals[#tRivals + 1] = ply end
	end

	return tRivals, iTerrain
end

local function getDescription(ply)
	if ply:GetCharacterType() == "trainer" then return "Dresseur, combat avec son Pokémon sorti" end

	return "Pokémon, niveau " .. ply:GetAerisPokemonLevel()
end

local function addRival(vList, ply)
	local UI = Aeris.Police.UI
	local sName, sDescription = ply:Nick(), getDescription(ply)
	local vRow = UI.Row(vList, ROW_H, function(_, _, h)
		draw.SimpleText(sName, UI.Font(20, "Bold"), RY(22), h / 2 + RY(1), UI.Colors.ink, TEXT_ALIGN_LEFT,
			TEXT_ALIGN_BOTTOM)
		draw.SimpleText(sDescription, UI.Font(15, "Medium"), RY(22), h / 2 + RY(3), UI.Colors.muted)
	end)

	local vButton = UI.Button(vRow, "Défier", "primary", function()
		if IsValid(ply) then Aeris.Duel:SendChallenge(ply) end
		vMenu:Remove()
	end)
	vButton:Dock(RIGHT)
	vButton:SetWide(RY(140))
	vButton:DockMargin(0, RY(14), RY(16), RY(14))
end

local function fillRivals(vList)
	local tRivals = getRivals()
	local sKey = ""
	for _, ply in ipairs(tRivals) do sKey = sKey .. ply:EntIndex() .. "," end
	if vList.sKey == sKey then return end

	vList.sKey = sKey
	vList:Clear()
	for _, ply in ipairs(tRivals) do addRival(vList, ply) end
end

local function paintMenu(sTerrain, vList)
	return function(self, w, h)
		local UI = Aeris.Police.UI
		local bClipping = DisableClipping(true)
		surface.SetDrawColor(0, 0, 0, 110)
		surface.DrawRect(-self:GetX(), -self:GetY(), ScrW(), ScrH())
		DisableClipping(bClipping)

		UI.Card(RY(28), 0, 0, w, h, UI.Colors.white)
		Argon.RNDX.DrawCircle(RY(PAD + 30), RY(HEADER_H / 2), RY(60), UI.Colors.brand)
		Argon.RNDX.DrawMaterial(0, RY(PAD + 12), RY(HEADER_H / 2 - 18), RY(36), RY(36), color_white,
			Argon:Material(MAT_HEADER))
		draw.SimpleText("Défier un joueur", UI.Font(27, "Bold"), RY(PAD + 78), RY(HEADER_H / 2 + 3), UI.Colors.ink,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(sTerrain, UI.Font(17, "Medium"), RY(PAD + 78), RY(HEADER_H / 2 + 5), UI.Colors.muted)
		surface.SetDrawColor(UI.Colors.surface)
		surface.DrawRect(RY(PAD), RY(HEADER_H), w - RY(PAD * 2), RY(2))
		if vList.sKey ~= "" then return end

		draw.SimpleText("Aucun adversaire sur le terrain", UI.Font(20, "Bold"), w / 2, h / 2 + RY(30), UI.Colors.ink,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		draw.SimpleText("Ton rival doit se tenir sur le terrain avec toi.", UI.Font(16, "Medium"), w / 2,
			h / 2 + RY(36), UI.Colors.muted, TEXT_ALIGN_CENTER)
	end
end

net.Receive("Aeris.Duel:Menu", function()
	local iTerrain = Aeris.Duel:GetTerrainAt(LocalPlayer():GetPos())
	if not iTerrain then return end
	if IsValid(vMenu) then vMenu:Remove() end

	local UI = Aeris.Police.UI
	vMenu = vgui.Create("Aeris:Frame")
	vMenu:SetSize(RY(MENU_W), RY(MENU_H))
	vMenu:Center()
	vMenu:MakePopup()

	local vList = UI.Scroll(vMenu)
	vList:SetPos(RY(PAD), RY(HEADER_H + 20))
	vList:SetSize(RY(MENU_W - PAD * 2), RY(MENU_H - HEADER_H - 40))
	fillRivals(vList)

	local vClose = UI.CloseButton(vMenu, function() vMenu:Remove() end)
	vClose:SetPos(RY(MENU_W - PAD - 48), RY(HEADER_H / 2 - 24))

	vMenu.Paint = paintMenu(CFG.MapTerrains[game.GetMap()][iTerrain].name, vList)
	timer.Create("aeris/duel/refresh-menu", MENU_REFRESH, 0, function()
		if IsValid(vList) == false then return timer.Remove("aeris/duel/refresh-menu") end

		fillRivals(vList)
	end)
end)

