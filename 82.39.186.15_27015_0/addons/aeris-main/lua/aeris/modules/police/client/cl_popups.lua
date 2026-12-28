-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_popups.lua
local UI = Aeris.Police.UI
local COLORS = UI.Colors
local CFG = Aeris.Police.Config

local PAD = 32
local TOP = 132
local FIELD_W = 716

local function addButtons(vPopup, sConfirm, sStyle, fnConfirm, sCancel, fnCancel)
	local iY = vPopup:GetTall() - RY(PAD + 54)
	local iW = (vPopup:GetWide() - RY(PAD * 2 + 16)) / 2

	local vCancel = UI.Button(vPopup, sCancel, "ghost", function()
		if fnCancel then fnCancel() end
		vPopup:Remove()
	end)
	vCancel:SetPos(RY(PAD), iY)
	vCancel:SetSize(iW, RY(54))

	local vConfirm = UI.Button(vPopup, sConfirm, sStyle, function()
		if fnConfirm() ~= false then vPopup:Remove() end
	end)
	vConfirm:SetPos(RY(PAD + 16) + iW, iY)
	vConfirm:SetSize(iW, RY(54))
end

local function addReasons(vPopup, iY)
	UI.Label(vPopup, "Motif", RY(PAD), iY)
	local vReasons = UI.Chips(vPopup, {items = CFG.Reasons, width = RY(FIELD_W)})
	vReasons:SetPos(RY(PAD), iY + RY(30))

	return vReasons, iY + RY(50) + vReasons:GetTall()
end

function UI.OpenFine(pTarget)
	local vPopup = UI.Popup(780, 620, "Dresser une amende", "À " .. pTarget:Nick(), "fine")
	local vReasons, iY = addReasons(vPopup, RY(TOP))

	UI.Label(vPopup, "Montant, de " .. DarkRP.formatMoney(CFG.Fine.Min) .. " à " .. DarkRP.formatMoney(CFG.Fine.Max),
		RY(PAD), iY)
	local vAmount = UI.Entry(vPopup, {placeholder = "Montant", numeric = true, limit = 5, size = 22})
	vAmount:SetPos(RY(PAD), iY + RY(32))
	vAmount:SetSize(RY(180), RY(54))

	local tSuggestions, tAmounts = {}, {}
	for i, iAmount in ipairs(CFG.Fine.Suggestions) do
		tSuggestions[i] = DarkRP.formatMoney(iAmount)
		tAmounts[tSuggestions[i]] = iAmount
	end
	local vSuggestions = UI.Chips(vPopup, {
		items = tSuggestions,
		width = RY(FIELD_W - 200),
		change = function(sAmount)
			vAmount.vEntry:SetText(tAmounts[sAmount])
		end,
	})
	vSuggestions:SetPos(RY(PAD + 200), iY + RY(39))

	vPopup:SetTall(iY + RY(32 + 54 + 28 + 54 + PAD))
	vPopup:Center()
	addButtons(vPopup, "Présenter l'amende", "primary", function()
		if not IsValid(pTarget) then return end

		Aeris.Police.Request("fine", {
			target = pTarget:EntIndex(),
			reason = vReasons:GetSelected()[1],
			amount = tonumber(vAmount.vEntry:GetText()),
		})

		return vReasons:GetSelected()[1] ~= nil and tonumber(vAmount.vEntry:GetText()) ~= nil
	end, "Annuler")
end

function UI.OpenJail(pTarget)
	local vPopup = UI.Popup(780, 620, "Mettre en cellule", pTarget:Nick(), "jail")
	local vReasons, iY = addReasons(vPopup, RY(TOP))

	local tDurations, tMinutes = {}, {}
	for i, iMinutes in ipairs(CFG.Jail.Minutes) do
		tDurations[i] = iMinutes .. " minutes"
		tMinutes[tDurations[i]] = iMinutes
	end
	UI.Label(vPopup, "Durée, sortie automatique à la fin", RY(PAD), iY)
	local vDurations = UI.Chips(vPopup, {items = tDurations, width = RY(FIELD_W)})
	vDurations:SetPos(RY(PAD), iY + RY(32))
	vDurations:Select({tDurations[1]})

	vPopup:SetTall(iY + RY(32 + 40 + 30 + 54 + PAD))
	vPopup:Center()
	addButtons(vPopup, "Incarcérer", "primary", function()
		if not IsValid(pTarget) then return end

		Aeris.Police.Request("jail", {
			target = pTarget:EntIndex(),
			reason = vReasons:GetSelected()[1],
			minutes = tMinutes[vDurations:GetSelected()[1]],
		})

		return vReasons:GetSelected()[1] ~= nil
	end, "Annuler")
end

Aeris.Police.On("fine", function(tFine)
	local flEnd = CurTime() + tFine.time
	local vPopup = UI.Popup(620, 440, "Amende", "Présentée par " .. tFine.officer, "fine")

	local vDetails = UI.Panel(vPopup, function(_, w)
		draw.SimpleText(DarkRP.formatMoney(tFine.amount), UI.Font(55, "ExtraBold"), w / 2, 0, COLORS.ink, TEXT_ALIGN_CENTER)
		draw.SimpleText(tFine.reason, UI.Font(22, "Bold"), w / 2, RY(70), COLORS.text, TEXT_ALIGN_CENTER)
		draw.SimpleText("Refuser laisse l'amende impayée dans votre casier.", UI.Font(17, "Medium"), w / 2, RY(108),
			COLORS.muted, TEXT_ALIGN_CENTER)
		draw.SimpleText("Réponse dans " .. math.max(0, math.ceil(flEnd - CurTime())) .. " s", UI.Font(17, "SemiBold"),
			w / 2, RY(134), COLORS.goldDark, TEXT_ALIGN_CENTER)
	end)
	vDetails:SetPos(RY(PAD), RY(TOP + 6))
	vDetails:SetSize(vPopup:GetWide() - RY(PAD * 2), RY(170))

	local function answer(bAccept)
		return function()
			vPopup.bAnswered = true
			Aeris.Police.Request("fineanswer", {accept = bAccept})
		end
	end
	addButtons(vPopup, "Payer", "primary", answer(true), "Refuser", answer(false))

	local fnThink = vPopup.Think
	vPopup.Think = function(self)
		if CurTime() > flEnd then
			self.bAnswered = true
			return self:Remove()
		end
		fnThink(self)
	end
	vPopup.OnRemove = function(self)
		if not self.bAnswered then Aeris.Police.Request("fineanswer", {accept = false}) end
	end
end)

Aeris.Police.On("invite", function(tInvite)
	Aeris.Modals:CreateModal({
		title = "Rejoindre la police",
		content = tInvite.author .. " vous propose un poste de " .. Aeris.Police.GetGradeName(1) .. " dans la PokéPolice.",
		confirm = "Accepter",
		type = "two-choices",
		second_choice_text = "Refuser",
		callback = function()
			Aeris.Police.Request("inviteanswer", {accept = true})
		end,
		second_choice_callback = function()
			Aeris.Police.Request("inviteanswer", {accept = false})
		end,
	})
end)

