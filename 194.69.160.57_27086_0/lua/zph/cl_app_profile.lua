-- oink.industries
-- lua source: lua/zph/cl_app_profile.lua
-- Profile: картка гравця, статистика плитками, кільце дуелей і налаштування звуку/шпалер.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S

local function DonutPic(wins, losses)
	return function(x, y, w, h)
		draw.RoundedBox(S(12), x, y, w, h, C.card2)
		local r = h * 0.36
		local cx, cy = x + r + S(24), y + h / 2
		local total = wins + losses
		local th = math.max(S(10), r * 0.32)
		UI.Ring(cx, cy, r, th, C.fill, 0, 360, 48)
		if total > 0 then
			local a = 360 * wins / total
			if a > 0 then UI.Ring(cx, cy, r, th, C.green, -90, -90 + a, 48) end
			if a < 360 then UI.Ring(cx, cy, r, th, C.red, -90 + a, 270, 48) end
		end
		local rate = total > 0 and math.floor(wins * 100 / total + 0.5) or 0
		draw.SimpleText(rate .. "%", "ZPH.lg", cx, cy - S(4), C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("wins", "ZPH.cap", cx, cy + S(16), C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local tx = cx + r + S(30)
		UI.Circle(tx + S(6), cy - S(22), S(6), C.green, 12)
		draw.SimpleText(wins .. " won", "ZPH.md", tx + S(20), cy - S(22), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		UI.Circle(tx + S(6), cy + S(10), S(6), C.red, 12)
		draw.SimpleText(losses .. " lost", "ZPH.md", tx + S(20), cy + S(10), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

ZPH.RegisterApp("profile", {
	name = "Profile", icon = "user", asset = "zph/apps/ic_profile.png", c1 = Color(160, 170, 195), c2 = Color(80, 92, 125),
	build = function(root)
		local K = ZPH.AppKit
		local scroll = K.Page(root, "Profile")

		local function Build()
			local d = ZPH.Data.profile
			scroll:Clear()
			if not d then return end
			local me = LocalPlayer()
			local sid = ZPH.SID(me)

			-- картка гравця
			local head = vgui.Create("DPanel", scroll)
			head:Dock(TOP)
			head:SetTall(S(150))
			head:DockMargin(0, 0, 0, S(14))
			head.Paint = function(s, w, h)
				K.FlatBox(S(22), 0, 0, w, h, Color(94, 92, 230), Color(36, 30, 110))
				local cx, cy, r = S(62), h / 2, S(40)
				UI.Circle(cx, cy, r + S(3), Color(255, 255, 255, 200), 40)
				if not (ZPH.TgAvatar and ZPH.TgAvatar.Draw(cx, cy, r, sid)) then
					UI.Circle(cx, cy, r, Color(255, 255, 255, 60), 40)
					local nm = me:Nick()
					draw.SimpleText(string.upper(string.sub(nm, 1, utf8.offset(nm, 2) and utf8.offset(nm, 2) - 1 or 1)), "ZPH.xl", cx, cy, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				local x = S(122)
				draw.SimpleText(UI.Trunc(me:Nick(), "ZPH.lg", w - x - S(14)), "ZPH.lg", x, S(32), color_white)
				K.Pill(x, S(64), ZPH.RankName(d.lvl), color_white, "ZPH.xs")
				draw.SimpleText(ZPH.Fmt(ZPH.GetNetMoney(me, "ZPH_Money")), "ZPH.xl", x, S(96), Color(150, 255, 170))
			end

			-- плитки статистики
			local kills, deaths = tonumber(d.kills) or 0, tonumber(d.deaths) or 0
			local stats = {
				{ "Time played", UI.Dur(d.playtime), "clock", Color(10, 132, 255) },
				{ "Quests done", tostring(d.quests or 0), "star", Color(255, 159, 10) },
				{ "Kills", tostring(kills), "target", Color(255, 69, 58) },
				{ "Deaths", tostring(deaths), "warning", Color(142, 142, 147) },
				{ "K/D", deaths > 0 and string.format("%.2f", kills / deaths) or tostring(kills), "swords", Color(191, 90, 242) },
				{ "Best streak", tostring(tonumber(d.duelBestStreak) or 0), "flag", Color(48, 209, 88) },
			}
			K.Section(scroll, "Stats")
			local grid = vgui.Create("DPanel", scroll)
			grid:Dock(TOP)
			local rows = math.ceil(#stats / 2)
			grid:SetTall(rows * S(84) + (rows - 1) * S(10))
			grid:DockMargin(0, 0, 0, S(14))
			grid.Paint = function(s, w, h)
				local cw, ch = (w - S(10)) / 2, S(84)
				for i, st in ipairs(stats) do
					local x = ((i - 1) % 2) * (cw + S(10))
					local y = math.floor((i - 1) / 2) * (ch + S(10))
					draw.RoundedBox(S(14), x, y, cw, ch, C.card)
					UI.Circle(x + S(26), y + S(26), S(14), K.Alpha(st[4], 50), 20)
					UI.Icon(st[3], x + S(26), y + S(26), S(16), st[4], math.max(1, S(2)))
					draw.SimpleText(st[1], "ZPH.xs", x + S(48), y + S(26), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(UI.Trunc(st[2], "ZPH.lg", cw - S(28)), "ZPH.lg", x + S(14), y + ch - S(24), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			end

			-- дуелі
			local wins, losses = tonumber(d.duelWins) or 0, tonumber(d.duelLosses) or 0
			K.Section(scroll, "Duels")
			K.HowCard(scroll, "Win rate", "Current streak: " .. (tonumber(d.duelStreak) or 0) .. " wins in a row. Challenge someone in the Duel app.",
				DonutPic(wins, losses), nil, 2.4)

			-- налаштування
			K.Section(scroll, "Phone")
			local wall = UI.Group(scroll)
			wall:DockMargin(0, 0, 0, S(14))
			UI.Row(wall, { label = "Wallpaper", icon = "image", iconCol = Color(50, 173, 230), chevron = true, onClick = function() ZPH.OpenApp("settings_wallpaper") end })
			UI.Row(wall, { label = "Duel", icon = "swords", iconCol = Color(255, 69, 58), chevron = true, onClick = function() ZPH.OpenApp("duel") end })

			K.SliderCard(scroll, {
				label = "Notification volume", value = tonumber(d.volume) or 50, min = 0, max = 100, decimals = 0,
				fmt = function(v) return math.Round(v) .. "%" end,
				set = function(v)
					ZPH.Volume = v
					d.volume = v
					ZPH.Send("profile_set", { volume = v })
					UI.Click()
				end,
			})
		end

		function root:OnData(action)
			if action == "profile" then Build() end
		end

		ZPH.Send("profile_get")
		Build()
	end,
})

