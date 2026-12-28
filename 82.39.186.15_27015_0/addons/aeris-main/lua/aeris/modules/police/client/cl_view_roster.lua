-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_view_roster.lua
local UI = Aeris.Police.UI
local COLORS = UI.Colors

local FORM_W = 420

local function confirmDismissal(tOfficer)
	Aeris.Modals:CreateModal({
		title = "Renvoyer un agent",
		content = tOfficer.name .. " ne fera plus partie de la PokéPolice.",
		confirm = "Renvoyer",
		type = "two-choices",
		callback = function()
			Aeris.Police.Request("setgrade", {steamid = tOfficer.steamid, slot = tOfficer.slot, grade = 0})
		end,
	})
end

local function createOfficer(vList, tOfficer)
	local iMine = Aeris.Police.GetGrade(LocalPlayer())
	local vRow = UI.Row(vList, 88, function(_, w, h)
		local cState = tOfficer.duty and COLORS.green or tOfficer.online and COLORS.gold or COLORS.border
		Argon.RNDX.DrawCircle(RY(46), h / 2, RY(56), COLORS.navy)
		UI.Icon("badge", RY(30), h / 2 - RY(16), RY(32), COLORS.gold)
		Argon.RNDX.DrawCircle(RY(68), h / 2 + RY(20), RY(18), COLORS.white)
		Argon.RNDX.DrawCircle(RY(68), h / 2 + RY(20), RY(12), cState)
		draw.SimpleText(UI.Fit(tOfficer.name, UI.Font(21, "Bold"), w - RY(560)), UI.Font(21, "Bold"), RY(94),
			h / 2 + RY(2), COLORS.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		draw.SimpleText(Aeris.Police.GetGradeName(tOfficer.grade) .. " · matricule " .. tOfficer.badge .. " · "
			.. UI.Duration(tOfficer.duty_time) .. " de service", UI.Font(17, "Medium"), RY(94), h / 2 + RY(5), COLORS.muted)
	end)
	if not Aeris.Police.Can(LocalPlayer(), "Recruit") or tOfficer.grade >= iMine then return end

	local tButtons = {}
	local function addButton(sText, sStyle, iWide, fnClick, bEnabled)
		local vButton = UI.Button(vRow, sText, sStyle, fnClick)
		vButton:SetSize(RY(iWide), RY(44))
		vButton:SetEnabled(bEnabled and Aeris.Police.IsOnDuty(LocalPlayer()))
		tButtons[#tButtons + 1] = vButton
	end
	local function setGrade(iGrade)
		return function()
			Aeris.Police.Request("setgrade", {steamid = tOfficer.steamid, slot = tOfficer.slot, grade = iGrade})
		end
	end

	addButton("Renvoyer", "danger", 130, function() confirmDismissal(tOfficer) end, true)
	addButton("Rétrograder", "ghost", 150, setGrade(tOfficer.grade - 1), tOfficer.grade > 1)
	addButton("Promouvoir", "ghost", 150, setGrade(tOfficer.grade + 1), tOfficer.grade + 1 < iMine)

	vRow.PerformLayout = function(_, w, h)
		local iX = w - RY(20)
		for _, vButton in ipairs(tButtons) do
			iX = iX - vButton:GetWide()
			vButton:SetPos(iX, h / 2 - vButton:GetTall() / 2)
			iX = iX - RY(10)
		end
	end
end

local function createRecruitment(vBody, tCandidates)
	local vForm = UI.Panel(vBody, function(_, w, h)
		UI.Box(RY(22), 0, 0, w, h, COLORS.surface)
		draw.SimpleText("Recruter", UI.Font(25, "Bold"), RY(24), RY(20), COLORS.ink)
		draw.SimpleText("La personne reçoit une proposition", UI.Font(17, "Medium"), RY(24), RY(52), COLORS.muted)
	end)
	vForm:SetPos(vBody:GetWide() - RY(FORM_W), 0)
	vForm:SetSize(RY(FORM_W), vBody:GetTall())

	local vList = UI.Scroll(vForm)
	vList:SetPos(RY(24), RY(90))
	vList:SetSize(RY(FORM_W - 36), vForm:GetTall() - RY(110))

	for _, tCandidate in ipairs(tCandidates) do
		UI.Row(vList, 56, function(_, w, h)
			draw.SimpleText(UI.Fit(tCandidate.name, UI.Font(18, "Bold"), w - RY(130)), UI.Font(18, "Bold"), RY(16), h / 2,
				COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("Proposer", UI.Font(17, "Bold"), w - RY(16), h / 2, COLORS.brand, TEXT_ALIGN_RIGHT,
				TEXT_ALIGN_CENTER)
		end, function()
			Aeris.Police.Request("recruit", {target = tCandidate.index})
		end)
	end
	if #tCandidates == 0 then UI.Empty(vList, "Aucun civil en ligne.") end
end

UI.RegisterView("roster", {
	name = "Effectifs",
	subtitle = "Agents, grades et temps de service",
	icon = "team",
	build = function(vBody)
		UI.Handlers.roster = function(tData)
			vBody:Clear()
			local bRecruit = Aeris.Police.Can(LocalPlayer(), "Recruit")
			local vList = UI.Scroll(vBody)
			vList:SetSize(vBody:GetWide() - (bRecruit and RY(FORM_W + 24) or 0), vBody:GetTall())

			table.sort(tData.officers, function(a, b)
				if a.grade ~= b.grade then return a.grade > b.grade end

				return a.badge < b.badge
			end)
			for _, tOfficer in ipairs(tData.officers) do
				createOfficer(vList, tOfficer)
			end
			if bRecruit then createRecruitment(vBody, tData.candidates) end
		end

		Aeris.Police.Request("roster")
	end,
})

