-- oink.industries
-- lua source: lua/zph/cl_app_dialer.lua
-- Телефон як на iPhone: Контакти (гравці онлайн), дзвінок одним натиском, екран дзвінка на весь застосунок
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

-- Екран дзвінка: ім'я вгорі, круглі кнопки внизу. Спільний із FaceTime.
function ZPH.CallScreen(body, name, status, statusCol)
	local info = vgui.Create("DPanel", body)
	info:Dock(TOP)
	info:SetTall(S(220))
	info.Paint = function(s, w, h)
		UI.Avatar(w / 2, S(72), S(48), name)
		draw.SimpleText(UI.Trunc(name, "ZPH.xl", w - S(40)), "ZPH.xl", w / 2, S(150), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local text, col = status()
		draw.SimpleText(text, "ZPH.md", w / 2, S(186), col or C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	return info
end

-- Кнопки дзвінка внизу екрана
function ZPH.CallButtons(body, buttons)
	local row = vgui.Create("DPanel", body)
	row:Dock(BOTTOM)
	row:SetTall(S(132))
	row:DockMargin(0, 0, 0, S(24))
	row.Paint = UI.Nop
	for i, b in ipairs(buttons) do
		local btn = UI.RoundAction(row, b[1], b[2], b[3], b[4])
		btn.PerformLayout = function(s)
			local w = row:GetWide()
			local x = w * i / (#buttons + 1) - s:GetWide() / 2
			s:SetPos(x, S(10))
		end
	end
	return row
end

-- Список контактів із пошуком. tall - висота рядка, icon - значок виклику праворуч
function ZPH.ContactList(root, body, icon, onCall)
	local search = UI.Entry(body, "Search")
	search:Dock(TOP)
	search:SetTall(S(40))
	search:DockMargin(0, 0, 0, S(12))
	search:SetText(root.Query or "")

	local list = UI.Scroll(body)
	list:Dock(FILL)

	local function Fill()
		if not IsValid(list) then return end
		list:Clear()
		local q = string.lower(search:GetText() or "")
		local group
		for _, ply in ipairs(player.GetAll()) do
			if ply ~= LocalPlayer() and (q == "" or string.find(string.lower(ply:Nick()), q, 1, true)) then
				group = group or UI.Group(list)
				local target = ply
				UI.Row(group, {
					label = ply:Nick(), avatar = ply:Nick(), trail = icon, trailCol = C.green, tall = S(58),
					onClick = function()
						if IsValid(target) then onCall(target) end
					end,
				})
			end
		end
		if not group then
			local empty = vgui.Create("DPanel", list)
			empty:Dock(TOP)
			empty:SetTall(S(300))
			empty.Paint = function(s, w, h)
				UI.DrawEmpty(w, h, q == "" and "people" or "search", q == "" and "No Contacts Online" or "No Results", q == "" and "Other players will appear here when they join." or "Try a different name.", C.green)
			end
		end
	end
	search.OnChange = function(s)
		root.Query = s:GetText() or ""
		Fill()
	end
	Fill()
end

ZPH.RegisterApp("dialer", {
	name = "Phone", icon = "phone", asset = "zph/apps/ios_phone.png",
	c1 = Color(90, 220, 110), c2 = Color(35, 170, 72),
	build = function(root)
		local top = UI.TopBar(root, "Contacts")
		local body = vgui.Create("DPanel", root)
		body:Dock(FILL)
		body:DockMargin(S(16), 0, S(16), S(8))
		body.Paint = UI.Nop
		root.Query = root.Query or ""

		function root:Refresh()
			if not IsValid(body) then return end
			body:Clear()
			local voice = ZPH.Voice or { state = "idle" }
			local pending = ZPH.PendingVoiceCall

			if IsValid(pending) then
				top:SetVisible(false)
				ZPH.CallScreen(body, pending:Nick(), function() return "Incoming Call" end)
				ZPH.CallButtons(body, {
					{ "close", C.red, "Decline", function() ZPH.AnswerVoiceCall(false) end },
					{ "phone", C.green, "Accept", function() ZPH.AnswerVoiceCall(true) end },
				})
				return
			end

			if voice.state == "active" or voice.state == "connecting" or voice.state == "outgoing" then
				top:SetVisible(false)
				local name = IsValid(voice.peer) and voice.peer:Nick() or "Player"
				ZPH.CallScreen(body, name, function()
					if voice.state == "active" then return UI.Dur(CurTime() - (voice.started or CurTime())) end
					return voice.state == "outgoing" and "Calling…" or "Connecting…"
				end)
				ZPH.CallButtons(body, { { "close", C.red, "End", function() ZPH.EndVoiceCall() end } })
				return
			end

			top:SetVisible(true)
			ZPH.ContactList(root, body, "phone", function(ply) ZPH.CallPlayer(ply) end)
		end

		root:Refresh()
	end,
})

