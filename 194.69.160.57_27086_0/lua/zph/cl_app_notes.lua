-- oink.industries
-- lua source: lua/zph/cl_app_notes.lua
-- Нотатки iPhone: список, пошук, редактор. Перший рядок стає заголовком. Лежать на ПК гравця.
local UI = ZPH.UI
local C = UI.C
local S = ZPH.S
local Store = ZPH.Store

local YELLOW = Color(255, 204, 0)
local YELLOW_DARK = Color(200, 150, 0)

local function Accent()
	return UI.ThemeNow == "dark" and YELLOW or YELLOW_DARK
end

local function Notes()
	if not ZPH.NotesList then ZPH.NotesList = Store.Load("notes", {}) end
	return ZPH.NotesList
end

local function SaveNotes()
	local list = Notes()
	table.sort(list, function(a, b) return (a.mod or 0) > (b.mod or 0) end)
	Store.Save("notes", list)
end

local function Parts(text)
	local title, rest = string.match(text or "", "^%s*([^\n]*)\n?(.*)$")
	title = string.Trim(title or "")
	local preview = ""
	for _, line in ipairs(string.Explode("\n", rest or "")) do
		line = string.Trim(line)
		if line ~= "" then preview = line break end
	end
	return title ~= "" and title or "New Note", preview ~= "" and preview or "No additional text"
end

local function ShortDate(t)
	if os.date("%Y%m%d", t) == os.date("%Y%m%d") then return os.date("%H:%M", t) end
	if os.date("%Y", t) == os.date("%Y") then return os.date("%d.%m", t) end
	return os.date("%d.%m.%y", t)
end

ZPH.RegisterApp("notes", {
	name = "Notes", icon = "edit", asset = "zph/apps/ic_notes.png",
	c1 = Color(255, 230, 120), c2 = Color(255, 204, 0),
	build = function(root)
		local shell = vgui.Create("DPanel", root)
		shell:Dock(FILL)
		shell.Paint = UI.Nop
		root.Query = ""
		local wide = root:GetWide() > S(800)
		local body = shell
		local noteHost = shell
		if wide then
			body = vgui.Create("DPanel", shell)
			body:Dock(LEFT)
			body:SetWide(math.floor(root:GetWide() * 0.36))
			body.Paint = UI.Nop
			noteHost = vgui.Create("DPanel", shell)
			noteHost:Dock(FILL)
			noteHost.Paint = function(s, w, h)
				surface.SetDrawColor(C.card)
				surface.DrawRect(0, 0, w, h)
				surface.SetDrawColor(C.line)
				surface.DrawRect(0, 0, 1, h)
				if not root.Open then
					draw.SimpleText("Select a note", "ZPH.md", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
		end

		function root:ShowList()
			if not wide then self.Open = nil end
			body:Clear()
			UI.TopBar(body, "Notes", nil, YELLOW)

			local search = UI.Entry(body, "Search")
			search:Dock(TOP)
			search:SetTall(S(40))
			search:DockMargin(S(16), 0, S(16), S(12))
			search:SetText(self.Query or "")

			-- нижня панель: кількість і нова нотатка
			local bottom = vgui.Create("DPanel", body)
			bottom:Dock(BOTTOM)
			bottom:SetTall(S(50))
			bottom.Paint = function(s, w, h)
				local n = #Notes()
				draw.SimpleText(n == 1 and "1 Note" or (n .. " Notes"), "ZPH.xs", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			local compose = vgui.Create("DButton", bottom)
			compose:SetText("")
			compose:SetSize(S(50), S(50))
			compose.ZPH_Label = "NewNote"
			compose.PerformLayout = function(s) s:SetPos(bottom:GetWide() - S(62), 0) end
			compose.Paint = function(s, w, h)
				UI.Icon("edit", w / 2, h / 2, S(28), s:IsDown() and C.sub or Accent(), S(3))
			end
			compose.DoClick = function()
				UI.Click()
				local n = { id = Store.NextId(Notes()), text = "", time = os.time(), mod = os.time() }
				table.insert(Notes(), 1, n)
				root:OpenNote(n, true)
				if wide then root:ShowList() end
			end

			local list = UI.Scroll(body)
			list:Dock(FILL)
			list:DockMargin(S(16), 0, S(16), 0)

			local function Fill()
				list:Clear()
				local q = string.lower(self.Query or "")
				local group
				for _, note in ipairs(Notes()) do
					if q == "" or string.find(string.lower(note.text or ""), q, 1, true) then
						local n = note
						local title, preview = Parts(n.text)
						group = group or UI.Group(list)
						UI.Row(group, {
							label = title, reserve = S(24), tall = S(70),
							sub = ShortDate(n.mod or n.time or os.time()) .. "   " .. preview,
							onClick = function() root:OpenNote(n) end,
						})
					end
				end
				if not group then
					local e = vgui.Create("DPanel", list)
					e:Dock(TOP)
					e:SetTall(S(300))
					e.Paint = function(s, w, h)
						UI.DrawEmpty(w, h, q == "" and "edit" or "search", q == "" and "No Notes" or "No Results", q == "" and "Tap the pencil below to write one." or "Try a different word.", C.yellow)
					end
				end
				list:InvalidateLayout(true)
			end
			search.OnChange = function(s)
				self.Query = s:GetText() or ""
				Fill()
			end
			Fill()
			self:InvalidateLayout(true)
		end

		function root:CloseNote()
			local n = self.Open
			if not n then return end
			self.Open = nil
			if string.Trim(n.text or "") == "" then table.RemoveByValue(Notes(), n) end
			SaveNotes()
		end

		function root:OpenNote(note, focus)
			if wide and self.Open and self.Open ~= note then self:CloseNote() end
			self.Open = note
			noteHost:Clear()
			local body = noteHost
			local header = UI.Header(body, "", function() ZPH.AppBack() end)
			if wide then header:GetChildren()[1]:SetVisible(false) end
			header.BackCol = YELLOW
			header.BackText = "Notes"
			header.Think = function(s) s.BackCol = Accent() end

			local trash = vgui.Create("DButton", header)
			trash:SetText("")
			trash:SetSize(S(44), S(44))
			trash.ZPH_Label = "DeleteNote"
			trash.PerformLayout = function(s) s:SetPos(header:GetWide() - S(54), S(3)) end
			trash.Paint = function(s, w, h)
				UI.Icon("trash", w / 2, h / 2, S(26), s:IsDown() and C.sub or Accent(), S(2.5))
			end
			trash.DoClick = function()
				UI.Click()
				table.RemoveByValue(Notes(), note)
				root.Open = nil
				SaveNotes()
				if wide then noteHost:Clear() end
				root:ShowList()
			end

			local stamp = vgui.Create("DPanel", body)
			stamp:Dock(TOP)
			stamp:SetTall(S(22))
			stamp.Paint = function(s, w, h)
				draw.SimpleText(os.date("%d.%m.%Y  %H:%M", note.mod or note.time or os.time()), "ZPH.cap", w / 2, h / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			local area = UI.TextArea(body, "New Note", "ZPH.md", "ZPH.lg", Accent())
			area:Dock(FILL)
			area:DockMargin(S(18), S(8), S(18), S(8))
			area:SetText(note.text or "")
			area.OnChange = function(s)
				note.text = s:GetText() or ""
				note.mod = os.time()
				root.Dirty = true
			end
			root.Area = area
			if focus then
				timer.Simple(0, function()
					if not IsValid(area) then return end
					area:RequestFocus()
				end)
			end
			self:InvalidateLayout(true)
		end

		-- запис не на кожну літеру: раз на дві секунди, поки нотатка відкрита
		root.NextSave = 0
		root.Think = function(s)
			if s.Dirty and RealTime() >= s.NextSave then
				s.Dirty = false
				s.NextSave = RealTime() + 2
				Store.Save("notes", Notes())
				-- на широкому екрані видно рядок нотатки: оновлюємо його заголовок і текст
				if wide then s:ShowList() end
			end
		end

		function root:OnBack()
			if self.Open and not wide then
				if ZPH.CloseKeyboard then ZPH.CloseKeyboard() end
				self:CloseNote()
				self:ShowList()
				return true
			end
		end

		function root:OnSwipe(dir)
			if dir == "right" and self.Open and not wide then
				UI.Click()
				self:OnBack()
				return true
			end
		end

		function root:OnClose()
			self:CloseNote()
		end

		root:ShowList()
	end,
})

