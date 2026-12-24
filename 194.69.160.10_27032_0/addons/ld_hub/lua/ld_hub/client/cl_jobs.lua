-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/client/cl_jobs.lua
-- LD Hub · onglet Métiers (jobs carrière débloqués) · grille 2 colonnes
if not CLIENT then return end
if not LDUI then return end

LD_Hub = LD_Hub or {}

local S = function(v) return LDUI.S(v) end
local C = LDUI.C

--[[ Alpha effectif le long de la chaine parent (DModelPanel ignore l'alpha Derma).
	@param pnl Panel
	@return number 0..255 ]]
local function panelChainAlpha(pnl)
	local a = 255
	while IsValid(pnl) do
		if not pnl:IsVisible() then return 0 end
		a = math.min(a, pnl:GetAlpha() or 255)
		if a < 1 then return 0 end
		pnl = pnl:GetParent()
	end
	return a
end

--[[ Chemin modele playermodel du job DarkRP.
	@param job table
	@return string|nil ]]
local function jobModelPath(job)
	if not job then return nil end
	local m = job.model
	if istable(m) then m = m[1] end
	if not isstring(m) or m == "" then return nil end
	return m
end

--[[ Description courte (job DarkRP ou nœud carrière).
	@param text string
	@param maxLen number
	@return string ]]
local function shortDesc(text, maxLen)
	text = tostring(text or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
	text = text:gsub("[ \t]+", " "):gsub(" *\n *", "\n")
	text = string.Trim(text)
	if text == "" then return "Aucune description." end
	maxLen = maxLen or 140
	local len = utf8.len(text)
	if (len or #text) <= maxLen then return text end
	local cut = len and utf8.offset(text, maxLen) or maxLen
	return string.sub(text, 1, cut - 1) .. "…"
end

--[[ Texte description d'une entrée métier.
	@param entry table
	@return string ]]
local function entryDesc(entry)
	local jobDesc = entry.job and entry.job.description
	local nodeDesc = entry.node and entry.node.desc
	return shortDesc(jobDesc or nodeDesc, 150)
end

-- Alias catégorie DarkRP si le nom carrière ≠ category job (transition / legacy)
local DEPT_CATEGORY_ALIASES = {
	science = { "Scientifique" },
	security = { "Sécurité" },
	administration = { "Administratif", "Administration" },
	logistics = { "Opérations", "Civil" },
	scp = { "SCP", "Entités SCP" },
}

--[[ Le job DarkRP correspond-il au département carrière filtré ?
	Priorité : category == nom SCPC du dept, puis alias.
	@param deptId string|nil
	@param job table
	@return boolean ]]
local function jobMatchesDept(deptId, job)
	if not deptId or not job then return true end
	local cat = job.category
	if not isstring(cat) or cat == "" then return true end

	local Career = rawget(_G, "SCPC")
	local dept = Career and Career.Idx and Career.Idx.dept and Career.Idx.dept[deptId]
	local deptName = dept and dept.name
	if deptName and cat == deptName then return true end

	local aliases = DEPT_CATEGORY_ALIASES[deptId]
	if not aliases then return true end -- other / dept inconnu
	for i = 1, #aliases do
		if cat == aliases[i] then return true end
	end
	return false
end

--[[ Collecte les métiers accessibles, avec le meilleur grade par domaine scientifique hors bypass.
	@param deptId string|nil filtre département SCPC
	@param query string|nil filtre texte
	@return table entries ]]
function LD_Hub.CollectCareerJobs(deptId, query)
	C = LDUI.C
	if not C then return {} end
	local Career = rawget(_G, "SCPC")
	if not Career or not Career.Tree or not Career.Idx then return {} end

	local ply = LocalPlayer()
	local bypass = Career.BypassUnlocks and Career.BypassUnlocks(ply)
	local unl = (Career.Me and Career.Me.unl) or {}
	local curTeam = IsValid(ply) and ply:Team() or -1
	local q = isstring(query) and string.lower(string.Trim(query)) or ""
	local seen, out = {}, {}

	-- Source : index par dept (strict) ou arbre entier
	local nodes
	if deptId then
		nodes = (Career.Idx.byDept and Career.Idx.byDept[deptId]) or {}
	else
		nodes = Career.Tree.nodes or {}
	end

	local scienceDomains, bestScienceNode, bestScienceGrade = {}, {}, {}
	-- Choisir les grades avant la recherche pour qu'elle ne réaffiche pas les anciens grades.
	if not bypass and (not deptId or deptId == "science") then
		for _, n in ipairs(nodes) do
			if n.dept == "science" and (bypass or (Career.IsUnlocked and Career.IsUnlocked(n, unl))) then
				local job = Career.Job and Career.Job(n.job)
				if job and job.command and jobMatchesDept(deptId, job) then
					local domain, suffix = job.command:match("^sci_(%a+)_(%d+)$")
					local grade = tonumber(suffix)
					if grade and grade >= 1 and grade <= 9 and (not n.scienceDivision or n.scienceDivision == domain)
						and Career.ScienceDivisionById and Career.ScienceDivisionById[domain] then
						scienceDomains[n] = domain
						if grade > (bestScienceGrade[domain] or 0) then
							bestScienceGrade[domain] = grade
							bestScienceNode[domain] = n
						end
					end
				end
			end
		end
	end

	for _, n in ipairs(nodes) do
		if n and (not deptId or n.dept == deptId) then
			local unlocked = bypass or (Career.IsUnlocked and Career.IsUnlocked(n, unl))
			local domain = scienceDomains[n]
			if unlocked and (not domain or bestScienceNode[domain] == n) then
				local job = Career.Job and Career.Job(n.job) or nil
				local key = job and (job.command or job.name) or nil
				if key and not seen[key] and jobMatchesDept(deptId, job) then
					local label = (Career.NodeLabel and Career.NodeLabel(n)) or job.name or key
					local match = true
					if q ~= "" then
						local hay = string.lower(label .. " " .. (job.name or "") .. " " .. (job.command or ""))
						match = string.find(hay, q, 1, true) ~= nil
					end
					if match then
						seen[key] = true
						local dept = Career.Idx.dept and Career.Idx.dept[n.dept]
						local deptCol = (Career.Idx.color and Career.Idx.color[n.dept]) or C.muted
						out[#out + 1] = {
							key = key,
							job = job,
							node = n,
							deptId = n.dept,
							deptName = (dept and dept.name) or tostring(n.dept or "?"),
							deptCol = deptCol,
							label = label,
							active = job.team == curTeam,
							unlocked = unlocked,
						}
					end
				end
			end
		end
	end

	table.sort(out, function(a, b)
		if a.active ~= b.active then return a.active end
		if a.deptName ~= b.deptName then return a.deptName < b.deptName end
		return a.label < b.label
	end)
	return out
end

--[[ Preview 3D carte : buste + tête entière (marge casque).
	@param parent Panel
	@return Panel wrap ]]
local function createCardPreview(parent)
	local wrap = vgui.Create("DPanel", parent)
	wrap.Paint = function(_, w, h)
		draw.RoundedBox(S(3), 0, 0, w, h, C.void)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local mdl = vgui.Create("DModelPanel", wrap)
	mdl:Dock(FILL)
	mdl:DockMargin(S(1), S(1), S(1), S(1))
	mdl:SetFOV(30)
	mdl:SetAnimated(false)
	mdl._path = nil

	local basePaint = vgui.GetControlTable("DModelPanel").Paint
	mdl.Paint = function(self, w, h)
		if panelChainAlpha(self) < 20 then return end
		if not self._path then
			draw.SimpleText("—", "LD.Caption", w * 0.5, h * 0.5, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end
		basePaint(self, w, h)
	end

	mdl.LayoutEntity = function(self, ent)
		if not self._path or not IsValid(ent) then return end
		-- Descend le modele dans le cadre (evite tete / casque coupes)
		ent:SetPos(Vector(0, 0, -10))
		ent:SetAngles(Angle(0, 20, 0))
		ent:SetPoseParameter("head_yaw", 0)
		ent:SetPoseParameter("head_pitch", 0)
		local seq = ent:LookupSequence("idle_all_01")
		ent:SetSequence(seq > 0 and seq or 0)
		ent:SetCycle(0)
		ent:InvalidateBoneCache()
	end

	-- Cadre buste : vise le haut du thorax, caméra un peu basse
	mdl.Think = function(self)
		if not self._path or panelChainAlpha(self) < 20 then return end
		local ent = self:GetEntity()
		if not IsValid(ent) then return end

		local head = ent:LookupBone("ValveBiped.Bip01_Head1")
		local spine = ent:LookupBone("ValveBiped.Bip01_Spine2")
		local look = Vector(0, 0, 42)

		if spine then
			local m = ent:GetBoneMatrix(spine)
			if m then look = m:GetTranslation() end
		elseif head then
			local m = ent:GetBoneMatrix(head)
			if m then look = m:GetTranslation() - Vector(0, 0, 14) end
		end

		look = look + Vector(0, 0, 4)
		self:SetLookAt(look)
		self:SetCamPos(look + Vector(70, 14, 4))
	end

	wrap.SetJobModel = function(_, path)
		path = LD_Hub.ResolvePreviewModel(path)
		if mdl._path == path then return end
		mdl._path = path
		if not path then
			mdl:SetModel("")
			return
		end
		util.PrecacheModel(path)
		mdl:SetModel(path)
		local ent = mdl:GetEntity()
		if not IsValid(ent) then
			mdl._path = nil
			return
		end
		local got = string.lower(ent:GetModel() or "")
		if got == "" or got == "models/error.mdl" or string.EndsWith(got, "/error.mdl") then
			mdl:SetModel("")
			mdl._path = nil
		end
	end

	wrap.OnRemove = function()
		if IsValid(mdl) then
			mdl:SetVisible(false)
			mdl.Paint = function() end
			mdl.Think = function() end
			mdl:SetModel("")
		end
	end

	return wrap
end

--[[ Rejoint un job DarkRP (vote si requis).
	@param job table ]]
local function joinJob(job)
	if not job or not job.command then return end
	if LD_Hub.JoinJob then return LD_Hub.JoinJob(job) end
	local cmd = (job.vote and "vote" or "") .. job.command
	RunConsoleCommand("darkrp", cmd)
end

--[[ Carte métier (preview + infos + action).
	@param parent Panel
	@param entry table
	@param host Panel root (confirm)
	@param index number
	@return Panel ]]
local function createJobCard(parent, entry, host, index)
	local card = vgui.Create("DButton", parent)
	card:SetText("")
	card:SetCursor(entry.active and "arrow" or "hand")
	card._entry = entry
	card._hover = 0
	card._appear = 0
	card._delay = (index - 1) * 0.025
	card._born = RealTime()
	card._desc = entryDesc(entry)

	card.Think = function(self)
		local target = (not entry.active and self:IsHovered()) and 1 or 0
		self._hover = Lerp(FrameTime() * 14, self._hover, target)
		local age = RealTime() - (self._born + self._delay)
		self._appear = Lerp(FrameTime() * 10, self._appear, age >= 0 and 1 or 0)
	end

	card.Paint = function(self, w, h)
		local a = self._appear
		if a < 0.01 then return true end
		local hv = self._hover

		draw.RoundedBox(S(6), 0, 0, w, h, Color(C.card.r, C.card.g, C.card.b, math.floor(210 * a)))
		surface.SetDrawColor(255, 248, 240, math.floor((14 + hv * 16) * a))
		surface.DrawOutlinedRect(0, 0, w, h, 1)

		local stripe = entry.deptCol or C.red
		surface.SetDrawColor(stripe.r, stripe.g, stripe.b, math.floor(220 * a))
		surface.DrawRect(0, S(8), S(3), h - S(16))

		if entry.active then
			surface.SetDrawColor(C.ok.r, C.ok.g, C.ok.b, math.floor(90 * a))
			surface.DrawRect(0, h - S(2), w, S(2))
		end
		return true
	end

	local preview = createCardPreview(card)
	preview:Dock(LEFT)
	preview:SetWide(S(100))
	preview:DockMargin(S(10), S(10), S(10), S(10))
	preview:SetJobModel(jobModelPath(entry.job))
	preview:SetMouseInputEnabled(false)
	if IsValid(preview:GetChildren()[1]) then
		preview:GetChildren()[1]:SetMouseInputEnabled(false)
	end

	local right = vgui.Create("DPanel", card)
	right:Dock(FILL)
	right:DockMargin(0, S(10), S(12), S(10))
	right:SetMouseInputEnabled(false)
	right.Paint = function() end

	local head = vgui.Create("DPanel", right)
	head:Dock(TOP)
	head:SetTall(S(58))
	head:SetMouseInputEnabled(false)
	head.Paint = function(_, w, h)
		local a = card._appear
		if a < 0.01 then return end

		draw.SimpleText(
			LDUI.Upper(entry.deptName or ""),
			"LD.Overline",
			0, S(2),
			Color(C.dim.r, C.dim.g, C.dim.b, math.floor(255 * a)),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
		)
		draw.SimpleText(
			entry.label or "—",
			"LD.Subhead",
			0, S(18),
			Color(C.text.r, C.text.g, C.text.b, math.floor(255 * a)),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
		)

		local sal = entry.job and tonumber(entry.job.salary) or 0
		local salTxt = sal > 0 and (string.Comma(sal) .. " € / payday") or "Sans salaire"
		draw.SimpleText(
			salTxt,
			"LD.Caption",
			0, S(40),
			Color(C.gold.r, C.gold.g, C.gold.b, math.floor(255 * a)),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP
		)

		if entry.active then
			surface.SetFont("LD.Caption")
			local tw = select(1, surface.GetTextSize("ACTUEL"))
			local bw, bh = tw + S(10), S(16)
			local bx = w - bw
			draw.RoundedBox(S(3), bx, S(18), bw, bh, Color(C.ok.r, C.ok.g, C.ok.b, math.floor(40 * a)))
			draw.SimpleText(
				"ACTUEL",
				"LD.Caption",
				bx + bw * 0.5, S(18) + bh * 0.5,
				Color(C.ok.r, C.ok.g, C.ok.b, math.floor(255 * a)),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
			)
		end
	end

	local desc = vgui.Create("DLabel", right)
	desc:Dock(FILL)
	desc:SetZPos(2)
	desc:DockMargin(0, 0, 0, S(2))
	desc:SetFont("LD.Caption")
	desc:SetTextColor(C.muted)
	desc:SetContentAlignment(7)
	desc:SetMouseInputEnabled(false)
	desc:SetText("")

	-- Calcule les retours à la ligne et la hauteur requise pour la largeur de carte.
	-- @param width number Largeur de la carte en pixels.
	-- @return number Hauteur minimale de la carte.
	function card:LayoutDescription(width)
		local textW = math.max(1, width - S(100) - S(10) * 2 - S(12))
		if self._descWidth ~= textW then
			self._descWidth = textW
			local wrapped = DarkRP.textWrap(self._desc, "LD.Caption", textW)
			desc:SetText(wrapped)
			surface.SetFont("LD.Caption")
			local _, lineH = surface.GetTextSize("Ay")
			local _, breaks = wrapped:gsub("\n", "")
			self._descHeight = (breaks + 1) * lineH
		end
		return S(10) * 2 + S(58) + self._descHeight + S(2) + (entry.active and 0 or S(20))
	end

	if not entry.active then
		local foot = vgui.Create("DPanel", right)
		foot:Dock(BOTTOM)
		foot:SetZPos(1)
		foot:SetTall(S(20))
		foot:SetMouseInputEnabled(false)
		foot.Paint = function(_, w, h)
			local a = card._appear
			if a < 0.01 then return end
			surface.SetFont("LD.Caption")
			local label = "REJOINDRE"
			local tw = select(1, surface.GetTextSize(label))
			local bw, bh = tw + S(12), S(18)
			local bx, by = w - bw, (h - bh) * 0.5
			local soft = math.floor(18 + card._hover * 30)
			draw.RoundedBox(S(3), bx, by, bw, bh, Color(C.red.r, C.red.g, C.red.b, soft))
			surface.SetDrawColor(C.red.r, C.red.g, C.red.b, math.floor((120 + card._hover * 80) * a))
			surface.DrawOutlinedRect(bx, by, bw, bh, 1)
			draw.SimpleText(
				label,
				"LD.Caption",
				bx + bw * 0.5, by + bh * 0.5,
				Color(C.text.r, C.text.g, C.text.b, math.floor(255 * a)),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
			)
		end
	end

	card.DoClick = function()
		if entry.active or not entry.job then return end
		surface.PlaySound("buttons/button15.wav")
		local fr = LD_Hub.GetFrame and LD_Hub.GetFrame() or host
		local body = entry.label or entry.job.name or ""
		if card._desc and card._desc ~= "" and card._desc ~= "Aucune description." then
			body = body .. "\n\n" .. card._desc
		end
		body = DarkRP.textWrap(body, "LD.Body", S(380))
		LDUI.Confirm(fr, "Rejoindre ce métier ?", body, function()
			joinJob(entry.job)
			if LD_Hub.Close then LD_Hub.Close() end
		end, nil, "REJOINDRE")
	end

	return card
end

--[[ Construit l'onglet Métiers du hub.
	@param parent Panel
	@return Panel ]]
function LD_Hub.BuildJobs(parent)
	if not IsValid(parent) then return nil end
	C = LDUI.C
	if not C then return nil end

	local root = vgui.Create("DPanel", parent)
	root:Dock(FILL)
	root.Paint = function() end

	local Career = rawget(_G, "SCPC")
	if not Career or not Career.Tree then
		local empty = vgui.Create("DPanel", root)
		empty:Dock(FILL)
		empty.Paint = function(_, w, h)
			draw.SimpleText("MODULE CARRIÈRE INDISPONIBLE", "LD.Overline", w * 0.5, h * 0.45, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("L'arbre de carrière doit être chargé pour lister les métiers.", "LD.Body", w * 0.5, h * 0.45 + S(22), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		return root
	end

	local state = {
		dept = nil,
		query = "",
		entries = {},
	}

	--------------------------------------------------------------------
	-- Header
	--------------------------------------------------------------------
	local header = vgui.Create("DPanel", root)
	header:Dock(TOP)
	header:SetTall(S(56))
	header:DockMargin(0, 0, S(4), S(8))
	header._count = 0
	header._bypass = false
	header.Paint = function(self, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, C.void)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(C.red)
		surface.DrawRect(0, S(8), S(2), h - S(16))

		draw.SimpleText("CLEARANCE // JOBS", "LD.Overline", S(14), S(10), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Métiers débloqués", "LD.Subhead", S(14), S(26), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local right = w - S(14)
		local countTxt = tostring(self._count) .. " rôle" .. (self._count > 1 and "s" or "")
		draw.SimpleText(countTxt, "LD.Caption", right, S(14), C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		if self._bypass then
			local label = Career.BypassUnlocks() and "BÊTA · ACCÈS TOTAL" or "STAFF · ACCÈS TOTAL"
			surface.SetFont("LD.Caption")
			local tw = select(1, surface.GetTextSize(label))
			local bw, bh = tw + S(14), S(18)
			local bx, by = right - bw, S(30)
			draw.RoundedBox(S(3), bx, by, bw, bh, C.goldSoft)
			surface.SetDrawColor(C.goldFocus)
			surface.DrawOutlinedRect(bx, by, bw, bh, 1)
			draw.SimpleText(label, "LD.Caption", bx + bw * 0.5, by + bh * 0.5, C.gold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	local careerHint = LDUI.Card(root)
	careerHint:Dock(TOP)
	careerHint:SetTall(S(54))
	careerHint:DockMargin(0, 0, S(4), S(8))
	careerHint:DockPadding(S(14), S(8), S(8), S(8))

	local careerButton = LDUI.Button(careerHint, "Ouvrir la carrière", "primary", function()
		LD_Hub.Navigate("career")
	end)
	careerButton:Dock(RIGHT)
	careerButton:SetWide(S(174))
	careerButton:DockMargin(S(12), 0, 0, 0)

	local careerMessage = vgui.Create("DLabel", careerHint)
	careerMessage:Dock(FILL)
	careerMessage:SetFont("LD.Body")
	careerMessage:SetTextColor(C.text)
	careerMessage:SetWrap(true)
	careerMessage:SetContentAlignment(4)
	careerMessage:SetText("Débloquez de nouveaux métiers en progressant dans l’onglet Carrière.")

	--------------------------------------------------------------------
	-- Filtres
	--------------------------------------------------------------------
	local filterBar = vgui.Create("DPanel", root)
	filterBar:Dock(TOP)
	filterBar:SetTall(S(40))
	filterBar:DockMargin(0, 0, S(4), S(8))
	filterBar.Paint = function() end

	local searchWrap = LDUI.Input(filterBar, "Filtrer un métier…")
	searchWrap:Dock(RIGHT)
	searchWrap:SetWide(S(220))
	searchWrap:DockMargin(S(8), S(2), 0, S(2))
	searchWrap.Entry.OnChange = function(self)
		state.query = self:GetValue() or ""
		if IsValid(root) and root.RebuildList then root.RebuildList() end
	end

	local tabs
	--[[ Reconstruit les filtres depuis l'arbre courant et conserve le département sélectionné. ]]
	local function rebuildFilters()
		Career = rawget(_G, "SCPC")
		local tabNames = { "Tous" }
		-- false réserve réellement l'index de Tous (nil rendrait le tableau vide).
		local tabDepts = { false }
		local active = 1
		for _, d in ipairs((Career and Career.Tree and Career.Tree.depts) or {}) do
			local idx = #tabNames + 1
			tabNames[idx] = d.name or d.id
			tabDepts[idx] = d.id
			if d.id == state.dept then active = idx end
		end
		state.dept = tabDepts[active] or nil
		if IsValid(tabs) then tabs:Remove() end
		tabs = LDUI.TabBar(filterBar, tabNames, function(idx)
			state.dept = tabDepts[idx] or nil
			if IsValid(root) and root.RebuildList then root.RebuildList() end
		end)
		tabs._active = active
		tabs:Dock(FILL)
		filterBar:InvalidateLayout(true)
	end
	rebuildFilters()

	--------------------------------------------------------------------
	-- Grille 2 colonnes (rangées manuelles — fiable avec Dock)
	--------------------------------------------------------------------
	local scroll = vgui.Create("DScrollPanel", root)
	scroll:Dock(FILL)
	scroll:DockMargin(0, 0, S(4), 0)
	LDUI.StyleScroll(scroll)

	local list = vgui.Create("DPanel", scroll)
	list:Dock(TOP)
	list.Paint = function() end
	list._rows = {}
	list.PerformLayout = function(self)
		local previousHeight = self:GetTall()
		self:SizeToChildren(false, true)
		if self:GetTall() ~= previousHeight then scroll:InvalidateLayout() end
	end

	--[[ Largeur utile du canvas scroll. ]]
	local function scrollInnerW()
		local canvas = scroll:GetCanvas()
		local w = IsValid(canvas) and canvas:GetWide() or scroll:GetWide()
		return math.max(w, S(400))
	end

	--[[ Crée une rangée de 1–2 cartes.
		@param leftEntry table
		@param rightEntry table|nil
		@param index number ]]
	local function addRow(leftEntry, rightEntry, index)
		local gap = S(8)
		local row = vgui.Create("DPanel", list)
		row:Dock(TOP)
		row:SetTall(S(148))
		row:DockMargin(0, 0, 0, S(8))
		row.Paint = function() end
		list._rows[#list._rows + 1] = row

		local leftCard = createJobCard(row, leftEntry, root, index)
		leftCard:Dock(LEFT)
		if rightEntry then
			leftCard:DockMargin(0, 0, gap, 0)
		end

		local rightCard = nil
		if rightEntry then
			rightCard = createJobCard(row, rightEntry, root, index + 1)
			rightCard:Dock(FILL)
		else
			leftCard:Dock(FILL)
		end

		row.PerformLayout = function(self, w)
			if w < 1 then w = scrollInnerW() end
			local height
			if rightCard and IsValid(leftCard) and IsValid(rightCard) then
				local half = math.max(S(200), math.floor((w - gap) * 0.5))
				leftCard:SetWide(half)
				height = math.max(leftCard:LayoutDescription(half), rightCard:LayoutDescription(w - gap - half))
			else
				height = leftCard:LayoutDescription(w)
			end
			height = math.max(S(148), height)
			if self:GetTall() ~= height then
				self:SetTall(height)
				list:InvalidateLayout()
			end
		end
	end

	--[[ Reconstruit la grille filtrée. ]]
	function root.RebuildList()
		list:Clear()
		list._rows = {}

		Career = rawget(_G, "SCPC")
		local bypass = Career and Career.BypassUnlocks and Career.BypassUnlocks(LocalPlayer())
		local entries = LD_Hub.CollectCareerJobs(state.dept, state.query)
		state.entries = entries
		header._count = #entries
		header._bypass = bypass and true or false

		if #entries < 1 then
			local empty = vgui.Create("DLabel", list)
			empty:Dock(TOP)
			empty:SetTall(S(48))
			empty:SetFont("LD.Body")
			empty:SetTextColor(C.dim)
			empty:SetContentAlignment(5)
			empty:SetText(bypass and "Aucun métier trouvé." or "Aucun métier débloqué — progressez dans la carrière.")
			return
		end

		local i = 1
		while i <= #entries do
			addRow(entries[i], entries[i + 1], i)
			i = i + 2
		end

		list:InvalidateLayout(true)
		timer.Simple(0, function()
			if not IsValid(list) then return end
			list:SizeToChildren(false, true)
		end)
	end

	root.Think = function(self)
		local t = CurTime()
		if (self._nextRefresh or 0) > t then return end
		self._nextRefresh = t + 1.25

		local dirty = false
		local cur = IsValid(LocalPlayer()) and LocalPlayer():Team() or -1
		for _, e in ipairs(state.entries) do
			local nowActive = e.job and e.job.team == cur
			if e.active ~= nowActive then
				dirty = true
				break
			end
		end
		local bypassNow = Career and Career.BypassUnlocks and Career.BypassUnlocks(LocalPlayer())
		if dirty or (header._bypass ~= (bypassNow and true or false)) then
			self.RebuildList()
		end
	end

	local hookId = "LD_Hub.Jobs." .. tostring(root)
	hook.Add("SCPC_DataUpdated", hookId, function()
		if IsValid(root) and root.RebuildList then root.RebuildList() end
	end)
	hook.Add("SCPC_TreeUpdated", hookId, function()
		if not IsValid(root) then return end
		rebuildFilters()
		root.RebuildList()
	end)
	hook.Add("OnPlayerChangedTeam", hookId, function(p)
		if p == LocalPlayer() and IsValid(root) and root.RebuildList then
			root.RebuildList()
		end
	end)
	root.OnRemove = function()
		hook.Remove("SCPC_DataUpdated", hookId)
		hook.Remove("SCPC_TreeUpdated", hookId)
		hook.Remove("OnPlayerChangedTeam", hookId)
	end

	root.RebuildList()
	return root
end

