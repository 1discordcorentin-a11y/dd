-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/client/cl_news.lua
-- LD Hub · feed panels (Nouveautés / Astuces) via LD_Docs
if not CLIENT then return end
if not LDUI then return end

LD_Hub = LD_Hub or {}

local S = function(v) return LDUI.S(v) end
local C = LDUI.C

--[[ opts:
  overline, emptySelect, newLabel, newTitle,
  getList, getById, upsert, delete, openEditor
]]
function LD_Hub.BuildFeedPanel(parent, opts)
	opts = opts or {}
	---@type table|nil
	local Docs = rawget(_G, "LD_Docs")
	if Docs and Docs.RequestSync then Docs.RequestSync() end

	local root = vgui.Create("DPanel", parent)
	root:Dock(FILL)
	root.Paint = function(_, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local bar = vgui.Create("DPanel", root)
	bar:Dock(TOP)
	bar:SetTall(S(40))
	bar:DockPadding(S(12), S(6), S(12), S(6))
	bar.Paint = function(_, w, h)
		surface.SetDrawColor(C.border)
		surface.DrawRect(0, h - 1, w, 1)
		draw.SimpleText(opts.overline or "FEED", "LD.Overline", S(12), h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local body = vgui.Create("DPanel", root)
	body:Dock(FILL)
	body.Paint = function() end

	local listPane = vgui.Create("DPanel", body)
	listPane:Dock(LEFT)
	listPane:SetWide(S(280))
	listPane:DockMargin(S(8), S(8), S(8), S(8))
	listPane.Paint = function(_, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, C.void)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local detail = vgui.Create("DPanel", body)
	detail:Dock(FILL)
	detail:DockMargin(0, S(8), S(8), S(8))
	detail.Paint = function() end

	local selectedId
	local rebuildList, rebuildDetail

	rebuildDetail = function()
		detail:Clear()
		Docs = rawget(_G, "LD_Docs")
		if not Docs then return end
		local it = selectedId and opts.getById(selectedId)
		if not it then
			local empty = vgui.Create("DLabel", detail)
			empty:Dock(TOP)
			empty:SetFont("LD.Body")
			empty:SetTextColor(C.muted)
			empty:SetText(opts.emptySelect or "Sélectionnez une entrée.")
			empty:SetTall(S(24))
			empty:DockMargin(S(8), S(8), 0, 0)
			return
		end

		local tools = vgui.Create("DPanel", detail)
		tools:Dock(TOP)
		tools:SetTall(S(36))
		tools:DockMargin(0, 0, 0, S(6))
		tools.Paint = function() end

		if Docs.IsEditor() then
			local edit = LDUI.Button(tools, "Modifier", "secondary", function()
				local cur = opts.getById(selectedId)
				if not cur then return end
				opts.openEditor(cur, function(out)
					return opts.upsert(out)
				end)
			end)
			edit:Dock(LEFT)
			edit:SetWide(S(100))
			edit:DockMargin(0, 0, S(6), 0)

			local pin = LDUI.Button(tools, it.pinned and "Désépingler" or "Épingler", "ghost", function()
				local cur = table.Copy(opts.getById(selectedId) or {})
				cur.pinned = not cur.pinned
				opts.upsert(Docs.SanitizeNewsItem(cur))
			end)
			pin:Dock(LEFT)
			pin:SetWide(S(110))
			pin:DockMargin(0, 0, S(6), 0)

			local del = LDUI.Button(tools, "Supprimer", "ghost", function()
				LDUI.Confirm(root, "Supprimer cette entrée ?", it.title or "", function()
					opts.delete(selectedId)
					selectedId = nil
				end)
			end)
			del:Dock(LEFT)
			del:SetWide(S(100))
		end

		local viewHost = vgui.Create("DPanel", detail)
		viewHost:Dock(FILL)
		viewHost.Paint = function() end
		Docs.Render(viewHost, {
			title = it.title,
			author = it.author,
			publishedAt = it.publishedAt,
			blocks = it.blocks,
		}, { showMeta = true })
	end

	rebuildList = function()
		listPane:Clear()
		listPane:DockPadding(S(6), S(6), S(6), S(6))
		Docs = rawget(_G, "LD_Docs")

		if Docs and Docs.IsEditor() then
			local add = LDUI.Button(listPane, opts.newLabel or "Nouvelle", "primary", function()
				local item = Docs.NewNewsItem(opts.newTitle or "Nouvelle entrée")
				item.author = LocalPlayer():Nick()
				opts.openEditor(item, function(out)
					selectedId = out.id
					return opts.upsert(out)
				end)
			end)
			add:Dock(TOP)
			add:SetTall(S(32))
			add:DockMargin(0, 0, 0, S(8))
		end

		local scroll = vgui.Create("DScrollPanel", listPane)
		scroll:Dock(FILL)
		LDUI.StyleScroll(scroll)

		local items = (opts.getList and opts.getList()) or {}
		if #items < 1 then
			local empty = vgui.Create("DLabel", scroll)
			empty:Dock(TOP)
			empty:SetFont("LD.Mono")
			empty:SetTextColor(C.dim)
			empty:SetText("aucune entrée")
			empty:SetTall(S(20))
			rebuildDetail()
			return
		end

		if not selectedId then selectedId = items[1].id end

		for _, it in ipairs(items) do
			local row = vgui.Create("DButton", scroll)
			row:SetText("")
			row:Dock(TOP)
			row:SetTall(S(48))
			row:DockMargin(0, 0, 0, S(2))
			row._id = it.id
			row._title = it.title or ""
			row._date = (Docs and Docs.FormatPublishedAt and Docs.FormatPublishedAt(it.publishedAt))
				or (it.publishedAt and os.date("%d/%m/%Y %H:%M", it.publishedAt) or "")
			row._pinned = it.pinned
			row._sel = (it.id == selectedId)
			row.Paint = function(self, w, h)
				if self._sel then
					surface.SetDrawColor(C.redSoft)
					surface.DrawRect(0, 0, w, h)
					surface.SetDrawColor(C.red)
					surface.DrawRect(0, 0, S(2), h)
				end
				local prefix = self._pinned and "★ " or ""
				draw.SimpleText(prefix .. self._title, "LD.Body", S(10), h * 0.36, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(self._date, "LD.Mono", S(10), h * 0.68, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				return true
			end
			row.DoClick = function(self)
				selectedId = self._id
				rebuildList()
				rebuildDetail()
			end
		end

		rebuildDetail()
	end

	rebuildList()

	local hookId = "LD_Hub.Feed." .. tostring(root)
	hook.Add("LD_Docs.Synced", hookId, function()
		if not IsValid(root) then
			hook.Remove("LD_Docs.Synced", hookId)
			return
		end
		rebuildList()
	end)
	root.OnRemove = function()
		hook.Remove("LD_Docs.Synced", hookId)
	end

	return root
end

function LD_Hub.BuildNews(parent)
	return LD_Hub.BuildFeedPanel(parent, {
		overline = "PATCH NOTES",
		emptySelect = "Sélectionnez un patch note.",
		newLabel = "Nouveau",
		newTitle = "Nouveau patch note",
		getList = function()
			local D = rawget(_G, "LD_Docs")
			return D and D.GetNews() or {}
		end,
		getById = function(id)
			local D = rawget(_G, "LD_Docs")
			return D and D.GetNewsById(id)
		end,
		upsert = function(item)
			local D = rawget(_G, "LD_Docs")
			return D and D.UpsertNews(item)
		end,
		delete = function(id)
			local D = rawget(_G, "LD_Docs")
			return D and D.DeleteNews(id)
		end,
		openEditor = function(item, onSave)
			local D = rawget(_G, "LD_Docs")
			if D then D.OpenNewsEditor(item, onSave) end
		end,
	})
end

function LD_Hub.BuildTips(parent)
	return LD_Hub.BuildFeedPanel(parent, {
		overline = "TIPS // HELP",
		emptySelect = "Sélectionnez une astuce.",
		newLabel = "Nouvelle",
		newTitle = "Nouvelle astuce",
		getList = function()
			local D = rawget(_G, "LD_Docs")
			return D and D.GetTips() or {}
		end,
		getById = function(id)
			local D = rawget(_G, "LD_Docs")
			return D and D.GetTipById(id)
		end,
		upsert = function(item)
			local D = rawget(_G, "LD_Docs")
			return D and D.UpsertTip(item)
		end,
		delete = function(id)
			local D = rawget(_G, "LD_Docs")
			return D and D.DeleteTip(id)
		end,
		openEditor = function(item, onSave)
			local D = rawget(_G, "LD_Docs")
			if not D then return end
			-- reuse news editor chrome with tips labels
			item = D.SanitizeNewsItem(item) or D.NewNewsItem("Astuce")
			local asDoc = {
				id = item.id,
				kind = "tip",
				title = item.title,
				updatedAt = item.publishedAt,
				updatedBy = item.author,
				blocks = item.blocks,
			}
			D.OpenEditor(asDoc, {
				title = "Éditeur astuce",
				overline = "TIPS // EDIT",
				onSave = function(doc)
					local out = D.SanitizeNewsItem({
						id = item.id,
						title = doc.title,
						author = item.author,
						publishedAt = item.publishedAt or os.time(),
						pinned = item.pinned,
						blocks = doc.blocks,
					})
					if onSave then return onSave(out) end
					return true
				end,
			})
		end,
	})
end

