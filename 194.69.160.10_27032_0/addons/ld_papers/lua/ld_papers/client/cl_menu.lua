-- oink.industries
-- lua source: addons/ld_papers/lua/ld_papers/client/cl_menu.lua
-- LD_Papers · UI Actualites + Rapports (LDNet / A.R.O.S.)
if not CLIENT then return end

LD_Papers = LD_Papers or {}
LDNet = LDNet or {}

local function S(v) return LDNet.S(v) end
local function C() return LDNet.C end

--[[
toast — feedback court.
@param msg string
@param kind string?
]]
local function toast(msg, kind)
	if LDNet.Toast then LDNet.Toast(msg, kind or "ok", 2) end
end

--[[
statusLabel — libelle FR d'un status workflow.
@param st string?
@return string
]]
local function statusLabel(st)
	st = tostring(st or "")
	if st == "draft" then return "Brouillon" end
	if st == "pending" then return "En validation" end
	if st == "approved" then return "Publié" end
	if st == "rejected" then return "Refusé" end
	return st
end

local currentTab = "news"

--[[
Prépare l'éditeur et les actions d'enregistrement et de soumission.
@param kindId string
@param opts table
@return table
]]
local function editorOpts(kindId, opts)
	local Docs = rawget(_G, "LD_Docs")
	return {
		title = opts.editorTitle or "Éditeur",
		host = IsValid(opts.frame) and opts.frame._content or nil,
		allowSubmit = true,
		onClose = opts.onEditorClose,
		onSave = function(d)
			return Docs and Docs.Save(d)
		end,
		onSubmit = function(d)
			if not Docs then return end
			Docs.Save(d)
			timer.Simple(0.4, function()
				Docs.Submit(d.id)
				timer.Simple(0.2, function() Docs.RequestList(kindId) end)
			end)
		end,
	}
end

--[[
BuildKindPanel — liste + detail pour un kind LD_Docs.
@param parent Panel
@param kindId string
@param opts table?
]]
local function BuildKindPanel(parent, kindId, opts)
	opts = opts or {}
	local Docs = rawget(_G, "LD_Docs")
	if not Docs then
		local err = vgui.Create("DLabel", parent)
		err:Dock(FILL)
		err:SetFont("LDN.Body")
		err:SetTextColor(C().err or color_white)
		err:SetText("Module ld_docs indisponible.")
		err:SetContentAlignment(5)
		return
	end

	LD_Papers.EnsureRegistered()
	Docs.RequestList(kindId)

	local colors = C()
	local root = vgui.Create("DPanel", parent)
	root:Dock(FILL)
	root.Paint = function() end

	local bar = vgui.Create("DPanel", root)
	bar:Dock(TOP)
	bar:SetTall(S(36))
	bar:DockMargin(0, 0, 0, S(8))
	bar.Paint = function() end

	local split = vgui.Create("DPanel", root)
	split:Dock(FILL)
	split.Paint = function() end

	local left = vgui.Create("DPanel", split)
	left:Dock(LEFT)
	left:SetWide(S(300))
	left:DockMargin(0, 0, S(8), 0)
	left.Paint = function(_, w, h)
		LDNet.PaintInset(0, 0, w, h, S(10))
	end

	local scroll = vgui.Create("DScrollPanel", left)
	scroll:Dock(FILL)
	scroll:DockMargin(S(6), S(6), S(6), S(6))
	LDNet.StyleScroll(scroll)

	local right = vgui.Create("DPanel", split)
	right:Dock(FILL)
	right.Paint = function(_, w, h)
		LDNet.PaintInset(0, 0, w, h, S(10))
	end
	right:DockPadding(S(10), S(10), S(10), S(10))

	local selectedId
	local filterStatus = opts.defaultFilter -- nil = all readable

	local function refreshView()
		right:Clear()
		local doc = selectedId and Docs.Get(selectedId)
		if not doc then
			local empty = vgui.Create("DLabel", right)
			empty:Dock(TOP)
			empty:SetFont("LDN.Body")
			empty:SetTextColor(colors.muted)
			empty:SetText("Sélectionnez un document.")
			empty:SetTall(S(24))
			return
		end

		local actions = vgui.Create("DPanel", right)
		actions:Dock(TOP)
		actions:SetTall(S(34))
		actions:DockMargin(0, 0, 0, S(8))
		actions.Paint = function() end

		local kind = Docs.GetKind(kindId)
		local lp = LocalPlayer()
		local canEdit = kind and kind.canEdit(lp, doc)
		local canApprove = Docs.CanApproveStep and Docs.CanApproveStep(lp, doc)
		local canDel = kind and kind.canDelete(lp, doc)

		if canEdit then
			local edit = LDNet.Button(actions, "Éditer", "primary", function()
				Docs.OpenEditor(doc, editorOpts(kindId, opts))
			end)
			edit:Dock(LEFT)
			edit:SetWide(S(90))
			edit:DockMargin(0, 0, S(4), 0)
		end

		if canApprove then
			local ap = LDNet.Button(actions, "Approuver", "primary", function()
				Docs.Approve(doc.id)
				toast("Approuvé", "ok")
				timer.Simple(0.2, function() Docs.RequestList(kindId) end)
			end)
			ap:Dock(LEFT)
			ap:SetWide(S(100))
			ap:DockMargin(0, 0, S(4), 0)

			local rj = LDNet.Button(actions, "Refuser", "ghost", function()
				Docs.Reject(doc.id, "refuse")
				toast("Refusé", "warn")
				timer.Simple(0.2, function() Docs.RequestList(kindId) end)
			end)
			rj:Dock(LEFT)
			rj:SetWide(S(90))
			rj:DockMargin(0, 0, S(4), 0)
		end

		if canDel then
			local del = LDNet.Button(actions, "Suppr.", "ghost", function()
				local confirmHost = (IsValid(opts.frame) and opts.frame._screenRoot) or parent
				LDNet.Confirm(confirmHost, "Supprimer ?", "Suppression définitive.", function()
					Docs.Delete(kindId, doc.id)
					selectedId = nil
					Docs.RequestList(kindId)
				end)
			end)
			del:Dock(RIGHT)
			del:SetWide(S(72))
		end

		local host = vgui.Create("DPanel", right)
		host:Dock(FILL)
		host.Paint = function() end
		Docs.Render(host, doc, { showMeta = true })
	end

	local function rebuildList()
		scroll:Clear()
		local list = Docs.List(kindId) or {}
		if filterStatus then
			local filtered = {}
			for _, d in ipairs(list) do
				if d.status == filterStatus then filtered[#filtered + 1] = d end
			end
			list = filtered
		end
		if #list < 1 then
			local empty = vgui.Create("DLabel", scroll)
			empty:Dock(TOP)
			empty:SetFont("LDN.Caption")
			empty:SetTextColor(colors.muted)
			empty:SetText("Aucun document.")
			empty:SetTall(S(28))
			return
		end
		for _, d in ipairs(list) do
			local row = vgui.Create("DButton", scroll)
			row:SetText("")
			row:Dock(TOP)
			row:SetTall(S(48))
			row:DockMargin(0, 0, 0, S(2))
			row._id = d.id
			row.Paint = function(self, w, h)
				if self._id == selectedId then
					draw.RoundedBox(S(8), 0, 0, w, h, colors.tealSoft)
					surface.SetDrawColor(colors.teal)
					surface.DrawRect(0, S(8), S(3), h - S(16))
				end
				local title = d.title or "?"
				if #title > 34 then title = string.sub(title, 1, 34) .. "..." end
				draw.SimpleText(title, "LDN.Body", S(10), h * 0.35, colors.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				local meta = statusLabel(d.status)
				if d.theme and d.theme ~= "" then
					local th = Docs.GetTheme(d.theme)
					meta = meta .. " · " .. (th and th.label or d.theme)
				end
				draw.SimpleText(meta, "LDN.Mono", S(10), h * 0.7, colors.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				return true
			end
			row.DoClick = function(self)
				LDNet.PlaySfx("click")
				selectedId = self._id
				rebuildList()
				refreshView()
			end
		end
	end

	-- Toolbar filters + create
	local kind = Docs.GetKind(kindId)
	local canCreate = kind and kind.canCreate(LocalPlayer())

	local fAll, fPend, fPub
	local function syncFilterButtons()
		if IsValid(fAll) then fAll._variant = (not filterStatus) and "primary" or "ghost" end
		if IsValid(fPend) then fPend._variant = (filterStatus == "pending") and "primary" or "ghost" end
		if IsValid(fPub) then fPub._variant = (filterStatus == "approved") and "primary" or "ghost" end
	end

	fAll = LDNet.Button(bar, "Tous", not filterStatus and "primary" or "ghost", function()
		filterStatus = nil
		syncFilterButtons()
		rebuildList()
	end)
	fAll:Dock(LEFT)
	fAll:SetWide(S(64))
	fAll:DockMargin(0, 0, S(4), 0)

	fPend = LDNet.Button(bar, "File", filterStatus == "pending" and "primary" or "ghost", function()
		filterStatus = "pending"
		syncFilterButtons()
		rebuildList()
	end)
	fPend:Dock(LEFT)
	fPend:SetWide(S(64))
	fPend:DockMargin(0, 0, S(4), 0)

	fPub = LDNet.Button(bar, "Publiés", filterStatus == "approved" and "primary" or "ghost", function()
		filterStatus = "approved"
		syncFilterButtons()
		rebuildList()
	end)
	fPub:Dock(LEFT)
	fPub:SetWide(S(80))
	fPub:DockMargin(0, 0, S(8), 0)

	if canCreate then
		local create = LDNet.Button(bar, "Nouveau", "primary", function()
			local doc = Docs.Create(kindId, opts.newTitle or "Nouveau document")
			Docs.OpenEditor(doc, editorOpts(kindId, opts))
		end)
		create:Dock(RIGHT)
		create:SetWide(S(100))
	end

	local refresh = LDNet.Button(bar, "Rafraîchir", "ghost", function()
		Docs.RequestList(kindId)
	end)
	refresh:Dock(RIGHT)
	refresh:SetWide(S(90))
	refresh:DockMargin(0, 0, S(6), 0)

	local hookId = "LD_Papers.List." .. kindId .. "." .. tostring(root)
	hook.Add("LD_Docs.ListSynced", hookId, function(k)
		if k ~= kindId then return end
		if not IsValid(root) then
			hook.Remove("LD_Docs.ListSynced", hookId)
			return
		end
		rebuildList()
		refreshView()
	end)
	root.OnRemove = function()
		hook.Remove("LD_Docs.ListSynced", hookId)
	end

	rebuildList()
	refreshView()
end

-- Affiche les rapports d'expérience dans la tablette Documents ou l'intranet.
-- @param parent Panel
-- @param frame Panel|nil  Tablette Documents pour l'édition intégrée.
-- @param onEditorClose function|nil
function LD_Papers.BuildReportsTab(parent, frame, onEditorClose)
	BuildKindPanel(parent, "xp_report", {
		editorTitle = "Rapport d’expérience",
		newTitle = "Rapport d’expérience",
		frame = frame,
		onEditorClose = onEditorClose,
	})
end

-- @return boolean Le joueur peut créer un rapport d'expérience.
function LD_Papers.CanWriteExperienceReport()
	local Docs = rawget(_G, "LD_Docs")
	if not Docs or not LD_Papers.EnsureRegistered() then return false end
	local ply = LocalPlayer()
	local kind = Docs.GetKind("xp_report")
	return IsValid(ply) and kind ~= nil and (kind.canCreate(ply) or Docs.IsEditor(ply))
end

-- Ouvre un brouillon dont le titre contient la référence utilisée pour le rattachement.
-- @param expId number
-- @param title string
-- @param clearance number
function LD_Papers.OpenExperienceReport(expId, title, clearance)
	expId = tonumber(expId)
	if not expId or expId < 1 or not LD_Papers.CanWriteExperienceReport() then return end
	local Docs = rawget(_G, "LD_Docs")
	local documentTitle = string.format("Rapport #%d — %s", expId, title)
	local doc = Docs.Create("xp_report", documentTitle, { clearance = clearance })
	Docs.OpenEditor(doc, editorOpts("xp_report", { editorTitle = "Rapport d’expérience" }))
end

--[[
LD_Papers.Open — tablette Actualites / Rapports.
@return Panel|nil
]]
function LD_Papers.Open()
	if not LDNet or not LDNet.Tablet then
		MsgC(Color(194, 59, 59), "[LD] ", color_white, "ld_papers: LDNet missing\n")
		return
	end
	LD_Papers.EnsureRegistered()
	LDNet.CreateFonts()

	if IsValid(LD_Papers._frame) then
		LD_Papers._frame:Close()
	end

	local fr = LDNet.Tablet({
		title = "Documents site",
		accreditation = "Papers",
		wFrac = 0.74,
		hFrac = 0.84,
		minW = 900,
		minH = 560,
		maxW = 1500,
		maxH = 1100,
	})
	LD_Papers._frame = fr

	local function restoreCurrentTab()
		if IsValid(fr) and LD_Papers._rebuild then LD_Papers._rebuild(currentTab) end
	end

	--[[
	LD_Papers._rebuild — reconstruit l'UI apres edition embarquee.
	@param which string? "news"|"reports"
	]]
	LD_Papers._rebuild = function(which)
		if not IsValid(fr) or not IsValid(fr._content) then return end
		which = which or currentTab or "news"
		currentTab = which
		local host = fr._content
		host:Clear()
		local pad = LDNet.Pad("page")
		host:DockPadding(pad, pad, pad, pad)

		local tabs = vgui.Create("DPanel", host)
		tabs:Dock(TOP)
		tabs:SetTall(S(34))
		tabs:DockMargin(0, 0, 0, S(8))
		tabs.Paint = function() end

		local body = vgui.Create("DPanel", host)
		body:Dock(FILL)
		body.Paint = function() end

		local bNews, bRep
		local function show(tab)
			currentTab = tab
			body:Clear()
			if tab == "news" then
				BuildKindPanel(body, "site_news", {
					editorTitle = "Actualite",
					newTitle = "Nouvelle actualite",
					frame = fr,
					onEditorClose = restoreCurrentTab,
				})
				if IsValid(bNews) then bNews._variant = "primary" end
				if IsValid(bRep) then bRep._variant = "ghost" end
			else
				LD_Papers.BuildReportsTab(body, fr, restoreCurrentTab)
				if IsValid(bNews) then bNews._variant = "ghost" end
				if IsValid(bRep) then bRep._variant = "primary" end
			end
			if IsValid(fr) and fr.SetTitle then
				fr:SetTitle("Documents site")
			end
		end

		bNews = LDNet.Button(tabs, "Actualites", which == "news" and "primary" or "ghost", function() show("news") end)
		bNews:Dock(LEFT)
		bNews:SetWide(S(120))
		bNews:DockMargin(0, 0, S(6), 0)

		bRep = LDNet.Button(tabs, "Rapports", which == "reports" and "primary" or "ghost", function() show("reports") end)
		bRep:Dock(LEFT)
		bRep:SetWide(S(120))

		show(which)
	end

	LD_Papers._rebuild("news")
	return fr
end

concommand.Add("ld_papers", function()
	LD_Papers.Open()
end)

