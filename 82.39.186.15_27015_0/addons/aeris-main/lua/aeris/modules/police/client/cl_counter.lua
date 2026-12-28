-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_counter.lua
local UI = Aeris.Police.UI
local COLORS = UI.Colors
local CFG = Aeris.Police.Config

local COUNTER_W, COUNTER_H = 1240, 800
local TOP = 134
local LEFT_W = 560
local PAD = 32

local function fillFines(vList, tFines)
	for _, tFine in ipairs(tFines) do
		local sAmount = DarkRP.formatMoney(tonumber(tFine.amount))
		local vRow = UI.Row(vList, 76, function(_, w, h)
			draw.SimpleText(UI.Fit(sAmount .. " : " .. tFine.reason, UI.Font(19, "Bold"), w - RY(170)), UI.Font(19, "Bold"),
				RY(18), h / 2 + RY(2), COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			draw.SimpleText(UI.Fit("Par " .. tFine.officer_name .. " le " .. UI.Date(tFine.created_at),
				UI.Font(16, "Medium"), w - RY(170)), UI.Font(16, "Medium"), RY(18), h / 2 + RY(5), COLORS.muted)
		end)
		local vPay = UI.Button(vRow, "Payer", "gold", function()
			Aeris.Police.Request("payfine", {id = tonumber(tFine.id)})
		end)
		vPay:SetSize(RY(120), RY(46))
		vRow.PerformLayout = function(_, w, h)
			vPay:SetPos(w - RY(136), h / 2 - RY(23))
		end
	end
	if #tFines == 0 then UI.Empty(vList, "Aucune amende à payer.") end
end

local function fillComplaints(vList, tComplaints)
	for _, tComplaint in ipairs(tComplaints) do
		local tStatus = UI.ComplaintStatuses[tComplaint.status]
		UI.Row(vList, 58, function(_, w, h)
			draw.SimpleText(UI.Fit("n°" .. tComplaint.id .. " contre " .. tComplaint.target, UI.Font(18, "SemiBold"),
				w - RY(160)), UI.Font(18, "SemiBold"), RY(18), h / 2, COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			UI.Tag(tStatus.name, w - RY(16), h / 2, tStatus.back, tStatus.text, true)
		end)
	end
	if #tComplaints == 0 then UI.Empty(vList, "Vous n'avez déposé aucune plainte.") end
end

function UI.OpenCounter(tData)
	local vCounter = UI.Popup(COUNTER_W, COUNTER_H, "Accueil de la PokéPolice", "Bonjour " .. tData.name
		.. ", que pouvons-nous faire pour vous ?", "emblem")
	UI.vCounter = vCounter

	local vClose = UI.CloseButton(vCounter, function()
		UI.Handlers = {}
		vCounter:Remove()
	end)
	vClose:SetPos(RY(COUNTER_W - PAD - 48), RY(28))

	UI.Label(vCounter, "Mes amendes à payer", RY(PAD), RY(TOP))
	local vFines = UI.Scroll(vCounter)
	vFines:SetPos(RY(PAD), RY(TOP + 32))
	vFines:SetSize(RY(LEFT_W), RY(300))

	UI.Label(vCounter, "Mes plaintes", RY(PAD), RY(TOP + 348))
	local vComplaints = UI.Scroll(vCounter)
	vComplaints:SetPos(RY(PAD), RY(TOP + 380))
	vComplaints:SetSize(RY(LEFT_W), RY(COUNTER_H - TOP - 380 - PAD))

	local iX = PAD + LEFT_W + 28
	local iW = COUNTER_W - PAD - iX
	UI.Label(vCounter, "Porter plainte contre", RY(iX), RY(TOP))
	local vTarget = UI.Entry(vCounter, {
		placeholder = "Nom ou description de la personne",
		limit = CFG.Limits.ComplaintTarget,
	})
	vTarget:SetPos(RY(iX), RY(TOP + 32))
	vTarget:SetSize(RY(iW), RY(54))

	UI.Label(vCounter, "Que s'est-il passé ?", RY(iX), RY(TOP + 104))
	local vContent = UI.Entry(vCounter, {
		multiline = true,
		placeholder = "Racontez les faits : où, quand, comment...",
		limit = CFG.Limits.ComplaintText,
	})
	vContent:SetPos(RY(iX), RY(TOP + 136))
	vContent:SetSize(RY(iW), RY(COUNTER_H - TOP - 136 - PAD - 72))

	local vSend = UI.Button(vCounter, "Déposer la plainte", "primary", function()
		Aeris.Police.Request("addcomplaint", {
			target = vTarget.vEntry:GetText(),
			content = vContent.vEntry:GetText(),
		})
	end)
	vSend:SetPos(RY(iX), RY(COUNTER_H - PAD - 54))
	vSend:SetSize(RY(iW), RY(54))

	local iComplaints
	UI.Handlers.citizen = function(tCitizen)
		if not IsValid(vCounter) then return end

		vFines:Clear()
		vComplaints:Clear()
		fillFines(vFines, tCitizen.fines)
		fillComplaints(vComplaints, tCitizen.complaints)

		if iComplaints and #tCitizen.complaints > iComplaints then
			vTarget.vEntry:SetText("")
			vContent.vEntry:SetText("")
		end
		iComplaints = #tCitizen.complaints
	end

	Aeris.Police.Request("citizen")
end

