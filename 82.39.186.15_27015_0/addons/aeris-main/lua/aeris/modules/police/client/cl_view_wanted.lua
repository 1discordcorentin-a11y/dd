-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_view_wanted.lua
local UI = Aeris.Police.UI
local COLORS = UI.Colors
local CFG = Aeris.Police.Config

local FORM_W = 480
local FORM_TOP = 98
local PICKER_H = 330
local CHOSEN_H = 60

UI.DangerColors = {
	{back = COLORS.surface, text = COLORS.brand},
	{back = COLORS.goldSoft, text = COLORS.goldDark},
	{back = COLORS.redSoft, text = COLORS.red},
}

local function createTarget(vForm, iW, tChoice, fnResize)
	local vTarget = UI.Panel(vForm)
	vTarget:SetPos(RY(24), RY(FORM_TOP))

	function vTarget:ShowPicker()
		self:Clear()
		self:SetSize(iW, RY(PICKER_H))
		fnResize(RY(PICKER_H))
		UI.CitizenPicker(self, iW, RY(PICKER_H), function(tCitizen)
			tChoice.citizen = tCitizen
			self:ShowCitizen()
		end)
	end

	function vTarget:ShowCitizen()
		self:Clear()
		self:SetSize(iW, RY(CHOSEN_H))
		fnResize(RY(CHOSEN_H))
		local vChosen = UI.Row(self, CHOSEN_H, function(_, w, h)
			draw.SimpleText(UI.Fit(tChoice.citizen.name, UI.Font(20, "Bold"), w - RY(130)), UI.Font(20, "Bold"), RY(18),
				h / 2, COLORS.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("Changer", UI.Font(17, "Bold"), w - RY(18), h / 2, COLORS.brand, TEXT_ALIGN_RIGHT,
				TEXT_ALIGN_CENTER)
		end, function()
			tChoice.citizen = nil
			self:ShowPicker()
		end)
		vChosen:DockMargin(0, 0, 0, 0)
	end

	if tChoice.citizen then vTarget:ShowCitizen() else vTarget:ShowPicker() end
end

local function createForm(vBody, tCitizen)
	local tChoice = {citizen = tCitizen}
	local iW = RY(FORM_W)
	local iInnerW = iW - RY(48)
	local vForm = UI.Panel(vBody, function(_, w, h)
		UI.Box(RY(22), 0, 0, w, h, COLORS.surface)
		draw.SimpleText("Lancer un avis", UI.Font(25, "Bold"), RY(24), RY(20), COLORS.ink)
	end)
	vForm:SetPos(vBody:GetWide() - iW, 0)
	vForm:SetSize(iW, vBody:GetTall())
	UI.Label(vForm, "Personne recherchée", RY(24), RY(66))

	local vDetails = UI.Panel(vForm)
	vDetails:SetSize(iInnerW, RY(270))

	UI.Label(vDetails, "Dangerosité", 0, 0)
	local vDanger = UI.Chips(vDetails, {items = CFG.Dangers, width = iInnerW})
	vDanger:SetPos(0, RY(30))
	vDanger:Select({CFG.Dangers[1]})

	UI.Label(vDetails, "Motif", 0, RY(88))
	local vReason = UI.Entry(vDetails, {
		multiline = true,
		limit = CFG.Limits.WantedReason,
		placeholder = "Pourquoi cette personne est recherchée",
	})
	vReason:SetPos(0, RY(118))
	vReason:SetSize(iInnerW, RY(150))

	createTarget(vForm, iInnerW, tChoice, function(iTall)
		vDetails:SetPos(RY(24), RY(FORM_TOP + 18) + iTall)
	end)

	local vPublish = UI.Button(vForm, "Publier l'avis", "primary", function()
		local tTarget = tChoice.citizen or {}
		Aeris.Police.Request("addwanted", {
			steamid = tTarget.steamid,
			slot = tTarget.slot,
			danger = table.KeyFromValue(CFG.Dangers, vDanger:GetSelected()[1]),
			reason = vReason.vEntry:GetText(),
		})
	end)
	vPublish:SetPos(RY(24), vForm:GetTall() - RY(76))
	vPublish:SetWide(iInnerW)
	vPublish.Think = function(self)
		self:SetEnabled(Aeris.Police.IsOnDuty(LocalPlayer()))
	end
end

local function createWanted(vList, tWanted)
	local tDanger = UI.DangerColors[tWanted.danger]
	local vRow = UI.Row(vList, 108, function(_, w, h)
		UI.Box(RY(3), RY(14), RY(18), RY(6), h - RY(36), tDanger.text)
		draw.SimpleText(UI.Fit(tWanted.name, UI.Font(23, "Bold"), w - RY(420)), UI.Font(23, "Bold"), RY(36), RY(16),
			COLORS.ink)
		draw.SimpleText(UI.Fit(tWanted.reason, UI.Font(18, "SemiBold"), w - RY(200)), UI.Font(18, "SemiBold"), RY(36),
			RY(46), COLORS.text)
		draw.SimpleText("Par " .. tWanted.author_name .. " le " .. UI.Date(tWanted.created_at)
			.. (tWanted.online and " · en ligne" or " · hors ligne"), UI.Font(16, "Medium"), RY(36), RY(74), COLORS.muted)
		UI.Tag("Danger " .. string.lower(CFG.Dangers[tWanted.danger]), w - RY(20), RY(30), tDanger.back, tDanger.text, true)
	end, function()
		UI.Navigate("record", {steamid = tWanted.steamid, slot = tWanted.slot})
	end)
	if not Aeris.Police.Can(LocalPlayer(), "ManageWanted") then return end

	local vRemove = UI.Button(vRow, "Lever l'avis", "ghost", function()
		Aeris.Police.Request("removewanted", {steamid = tWanted.steamid, slot = tWanted.slot})
	end)
	vRemove:SetSize(RY(140), RY(42))
	vRow.PerformLayout = function(_, w, h)
		vRemove:SetPos(w - RY(160), h - RY(54))
	end
end

UI.RegisterView("wanted", {
	name = "Avis de recherche",
	subtitle = "Les agents en service voient ces personnes signalées en jeu",
	icon = "wanted",
	build = function(vBody, tParams)
		local bManage = Aeris.Police.Can(LocalPlayer(), "ManageWanted")
		local vList = UI.Scroll(vBody)
		vList:SetSize(vBody:GetWide() - (bManage and RY(FORM_W + 24) or 0), vBody:GetTall())
		if bManage then createForm(vBody, tParams.citizen) end
		tParams.citizen = nil

		UI.Handlers.wanted = function(tData)
			vList:Clear()
			table.sort(tData.rows, function(a, b)
				if a.danger ~= b.danger then return a.danger > b.danger end

				return a.created_at > b.created_at
			end)
			for _, tWanted in ipairs(tData.rows) do
				createWanted(vList, tWanted)
			end
			if #tData.rows == 0 then UI.Empty(vList, "Personne n'est recherché.") end
		end

		Aeris.Police.Request("wanted")
	end,
})

