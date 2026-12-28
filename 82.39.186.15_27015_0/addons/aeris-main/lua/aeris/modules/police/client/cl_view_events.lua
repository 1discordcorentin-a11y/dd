-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police/client/cl_view_events.lua
local UI = Aeris.Police.UI
local CFG = Aeris.Police.Config

local ALL = "Tout"

UI.RegisterView("events", {
	name = "Main courante",
	subtitle = "Tout ce qui s'est passé, du plus récent au plus ancien",
	icon = "log",
	build = function(vBody, tParams)
		local tNames, tIds, sSelected = {ALL}, {}, ALL
		for _, tType in ipairs(CFG.EventTypes) do
			tNames[#tNames + 1] = tType.name
			tIds[tType.name] = tType.id
			if tType.id == tParams.type then sSelected = tType.name end
		end

		local function request()
			Aeris.Police.Request("events", {type = tParams.type, page = tParams.page})
		end

		local vFilters = UI.Chips(vBody, {
			items = tNames,
			width = vBody:GetWide(),
			change = function(sName)
				tParams.type = tIds[sName]
				tParams.page = 1
				request()
			end,
		})
		vFilters:Select({sSelected})

		local iTop = vFilters:GetTall() + RY(20)
		local vList = UI.Scroll(vBody)
		vList:SetPos(0, iTop)
		vList:SetSize(vBody:GetWide(), vBody:GetTall() - iTop - RY(62))

		local vPager = UI.Pager(vBody, function(iPage)
			tParams.page = iPage
			request()
		end)
		vPager:SetPos(vBody:GetWide() / 2 - vPager:GetWide() / 2, vBody:GetTall() - RY(46))

		UI.Handlers.events = function(tData)
			vList:Clear()
			vPager:Update(tData.page, tData.more)
			for _, tEvent in ipairs(tData.rows) do
				UI.EventRow(vList, tEvent)
			end
			if #tData.rows == 0 then UI.Empty(vList, "Rien à signaler.") end
		end

		request()
	end,
})

