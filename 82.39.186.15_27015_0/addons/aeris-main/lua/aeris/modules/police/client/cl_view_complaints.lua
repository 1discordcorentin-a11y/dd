-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_view_complaints.lua
local UI = Aeris.Police.UI
local COLORS = UI.Colors

local LIST_W = 560

UI.ComplaintStatuses = {
	open = {name = "Nouvelle", back = COLORS.redSoft, text = COLORS.red},
	active = {name = "En cours", back = COLORS.goldSoft, text = COLORS.goldDark},
	closed = {name = "Classée", back = COLORS.greenSoft, text = COLORS.green},
}

local function showComplaint(vDetail, tComplaint)
	vDetail:Clear()

	local tLines = UI.Wrap(tComplaint.content, UI.Font(20, "Medium"), vDetail:GetWide() - RY(76))
	local vText = UI.Panel(vDetail, function()
		draw.SimpleText("Plainte n°" .. tComplaint.id, UI.Font(27, "Bold"), RY(28), RY(24), COLORS.ink)
		draw.SimpleText(UI.Fit(tComplaint.name .. " met en cause : " .. tComplaint.target, UI.Font(20, "SemiBold"),
			vDetail:GetWide() - RY(56)), UI.Font(20, "SemiBold"), RY(28), RY(62), COLORS.brand)
		draw.SimpleText("Déposée le " .. UI.Date(tComplaint.created_at) .. (tComplaint.officer_name ~= ""
			and " · suivie par " .. tComplaint.officer_name or ""), UI.Font(17, "Medium"), RY(28), RY(92), COLORS.muted)
	end)
	vText:SetSize(vDetail:GetWide(), RY(124))

	local vScroll = UI.Scroll(vDetail)
	vScroll:SetPos(RY(28), RY(136))
	vScroll:SetSize(vDetail:GetWide() - RY(56), vDetail:GetTall() - RY(136 + 90))
	local vContent = UI.Panel(vScroll, function()
		for i, sLine in ipairs(tLines) do
			draw.SimpleText(sLine, UI.Font(20, "Medium"), 0, (i - 1) * RY(28), COLORS.text)
		end
	end)
	vContent:Dock(TOP)
	vContent:SetTall(#tLines * RY(28) + RY(10))

	local iX, iY = vDetail:GetWide() - RY(24), vDetail:GetTall() - RY(76)
	local function addButton(sText, sStyle, fnClick)
		local vButton = UI.Button(vDetail, sText, sStyle, fnClick)
		iX = iX - vButton:GetWide()
		vButton:SetPos(iX, iY)
		iX = iX - RY(12)
	end

	addButton("Ouvrir un rapport", "primary", function()
		UI.Navigate("report", {
			story = "Suite à la plainte n°" .. tComplaint.id .. " de " .. tComplaint.name .. " contre "
				.. tComplaint.target .. " :\n" .. tComplaint.content,
		})
	end)
	if not Aeris.Police.Can(LocalPlayer(), "ManageComplaints") or tComplaint.status == "closed" then return end

	local function setStatus(sStatus)
		return function()
			Aeris.Police.Request("setcomplaint", {id = tonumber(tComplaint.id), status = sStatus})
		end
	end
	addButton("Classer", "ghost", setStatus("closed"))
	if tComplaint.status == "open" then addButton("Prendre en charge", "gold", setStatus("active")) end
end

UI.RegisterView("complaints", {
	name = "Plaintes",
	subtitle = "Déposées par les citoyens à la borne",
	icon = "complaint",
	build = function(vBody, tParams)
		local vList = UI.Scroll(vBody)
		vList:SetSize(RY(LIST_W), vBody:GetTall())

		local vDetail = UI.Panel(vBody, function(self, w, h)
			UI.Box(RY(22), 0, 0, w, h, COLORS.surface)
			if self:ChildCount() > 0 then return end

			draw.SimpleText("Choisissez une plainte dans la liste.", UI.Font(20, "SemiBold"), w / 2, h / 2, COLORS.muted,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end)
		vDetail:SetPos(RY(LIST_W + 20), 0)
		vDetail:SetSize(vBody:GetWide() - RY(LIST_W + 20), vBody:GetTall())

		UI.Handlers.complaints = function(tData)
			vList:Clear()
			for _, tComplaint in ipairs(tData.rows) do
				local tStatus = UI.ComplaintStatuses[tComplaint.status]
				UI.Row(vList, 84, function(_, w, h)
					draw.SimpleText(UI.Fit("Contre " .. tComplaint.target, UI.Font(20, "Bold"), w - RY(170)),
						UI.Font(20, "Bold"), RY(20), h / 2 + RY(2), COLORS.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
					draw.SimpleText(UI.Fit("Par " .. tComplaint.name, UI.Font(17, "Medium"), w - RY(170)),
						UI.Font(17, "Medium"), RY(20), h / 2 + RY(5), COLORS.muted)
					UI.Tag(tStatus.name, w - RY(20), h / 2, tStatus.back, tStatus.text, true)
				end, function()
					tParams.id = tComplaint.id
					showComplaint(vDetail, tComplaint)
				end)
				if tComplaint.id == tParams.id then showComplaint(vDetail, tComplaint) end
			end
			if #tData.rows == 0 then UI.Empty(vList, "Aucune plainte.") end
		end

		Aeris.Police.Request("complaints")
	end,
})

