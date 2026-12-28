-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/client/cl_main.lua
local Quests = Aeris.Quests
local CFG = Quests.Config

local ACT_DELAY = 1.5
local PULSE_SPEED, PULSE_HEIGHT = 2, 2
local BADGE_HEIGHT, BADGE_SIZE = 90, 15
local COLOR_WAIT = Color(150, 160, 176)
local COLOR_READY = Color(120, 255, 150)
local MAT_BADGE = Material(CFG.Blip, "smooth mips")

Quests.States = Quests.States or {}

function Quests:GetWaitLeft(sId)
	local tState = self.States[sId]

	return tState and math.max(tState.waitUntil - CurTime(), 0) or 0
end

local function act(eNPC, sAction)
	return function(vFrame)
		vFrame:Remove()
		timer.Simple(ACT_DELAY, function()
			if IsValid(eNPC) == false then return end

			net.Start("Aeris.Quests:Act")
			net.WriteEntity(eNPC)
			net.WriteString(sAction)
			net.SendToServer()
		end)
	end
end

local function getNPC(tQuest)
	return ents.FindByClass(CFG.NPCPrefix .. tQuest.id)[1]
end

local function step(tTexts, tButtons)
	tButtons[#tButtons + 1] = {text = "Quitter", callback = function(vFrame) vFrame:Remove() end}

	return {{texts = tTexts, buttons = tButtons}}
end

local function fillTime(tTexts, tQuest)
	local tFilled = {}
	for iText, sText in ipairs(tTexts) do
		tFilled[iText] = string.Replace(sText, "{temps}", Quests:FormatTime(tQuest.duration))
	end

	return tFilled
end

local function getOffer(tQuest, tState)
	local tTexts = fillTime(tState.rewarded and tQuest.again or tQuest.offer, tQuest)
	local sReward = tState.rewarded and "" or ", plus une récompense exclusive"
	local sGain = Aeris.Leveling:FormatReward(Quests:GetReward(LocalPlayer(), tQuest.id))
	tTexts[#tTexts + 1] = "Prêté : " .. tQuest.loan .. ". À gagner : " .. sGain .. sReward .. "."

	return tTexts
end

function Quests:BuildSteps(tQuest)
	local eNPC = getNPC(tQuest)
	local tState = self.States[tQuest.id] or {}
	local tRun = self.Run
	if tRun and tRun.id == tQuest.id then
		if tRun.ready then return step(tQuest.ready, {{text = "Voilà !", callback = act(eNPC, "claim")}}) end

		local sLeft = self:FormatTime(math.max(tRun.finish - CurTime(), 0))

		return step({"Alors, tu t'en sors ? Il te reste " .. sLeft .. "."},
			{{text = "J'abandonne la quête.", callback = act(eNPC, "abandon")}})
	end
	if tState.owed then
		return step({"Je t'ai gardé ta récompense ! Il te faut juste une place libre dans ton inventaire."},
			{{text = "Récupérer ma récompense.", callback = act(eNPC, "collect")}})
	end
	if LocalPlayer():GetCharacterType() ~= "trainer" then
		return step({"Tu es adorable ! Mais pour ce travail, il me faut un dresseur."}, {})
	end
	if tRun then
		return step({"Tu as déjà quelqu'un à aider, je crois. Reviens me voir après."}, {})
	end

	local flWait = self:GetWaitLeft(tQuest.id)
	if flWait > 0 then
		local sWait = self:FormatTime(flWait)

		return step({"Merci pour ton aide ! J'ai besoin de souffler un peu. Reviens dans " .. sWait .. "."}, {})
	end

	return step(getOffer(tQuest, tState), {{text = "J'accepte !", callback = act(eNPC, "start")}})
end

function Quests:DrawBadge(eNPC)
	if eNPC:IsInDialogWithLocal() or LocalPlayer():GetCharacterType() ~= "trainer" then return end

	local tRun, tState = self.Run, self.States[eNPC.sQuest] or {}
	local bReady = tRun and tRun.id == eNPC.sQuest and tRun.ready or tState.owed
	if tRun and not bReady then return end

	local cBadge = bReady and COLOR_READY or self:GetWaitLeft(eNPC.sQuest) > 0 and COLOR_WAIT or color_white
	local flHeight = BADGE_HEIGHT + math.sin(CurTime() * PULSE_SPEED) * PULSE_HEIGHT
	render.SetMaterial(MAT_BADGE)
	render.DrawSprite(eNPC:GetPos() + Vector(0, 0, flHeight), BADGE_SIZE, BADGE_SIZE, cBadge)
end

net.Receive("Aeris.Quests:States", function()
	for _, sId in ipairs(CFG.Order) do
		Quests.States[sId] = {
			rewarded = net.ReadBool(),
			owed = net.ReadBool(),
			waitUntil = CurTime() + net.ReadUInt(17),
		}
	end
end)

net.Receive("Aeris.Quests:Run", function()
	local sId = net.ReadString()
	local tOld = Quests.Run
	if sId == "" then
		Quests.Run = nil
	else
		Quests.Run = {
			id = sId,
			finish = net.ReadFloat(),
			step = net.ReadUInt(4),
			ready = net.ReadBool(),
			bits = net.ReadUInt(8),
		}
	end

	local sBefore = tOld and tOld.id
	if sBefore == (Quests.Run and sId) then return end

	if sBefore and Quests.Kinds[sBefore].Leave then Quests.Kinds[sBefore].Leave() end
	if Quests.Run and Quests.Kinds[sId].Enter then Quests.Kinds[sId].Enter() end
end)

net.Receive("Aeris.Quests:Event", function()
	local iEvent, vPos, iValue = net.ReadUInt(4), net.ReadVector(), net.ReadUInt(32)
	if not Quests.Run then return end

	local fnEvent = Quests.Kinds[Quests.Run.id].Events[iEvent]
	if fnEvent then fnEvent(vPos, iValue) end
end)

net.Receive("Aeris.Quests:End", function()
	local sId, bSuccess, bReward = net.ReadString(), net.ReadBool(), net.ReadBool()
	Quests:ShowEnd(sId, bSuccess, bReward, net.ReadUInt(16), net.ReadUInt(16))
end)

hook.Add("Aeris:Loaded", "aeris/quests/add-blips", function()
	for _, sId in ipairs(CFG.Order) do
		local tPlace = Quests:GetPlace(sId)
		if tPlace then
			table.insert(Aeris.HUD.Config.MinimapBlips, {icon = CFG.Blip, size = 14, pos = tPlace.pos})
		end
	end
end)

