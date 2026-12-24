-- oink.industries
-- lua source: addons/ld_hub/lua/ld_hub/client/cl_home.lua
-- LD Hub · Accueil SITE-TERM (profil 3D + patch notes + boot log)
if not CLIENT then return end
if not LDUI then return end

LD_Hub = LD_Hub or {}

local S = function(v) return LDUI.S(v) end
local C = LDUI.C

local function paintEncart(_, w, h)
	draw.RoundedBox(S(4), 0, 0, w, h, C.void)
	surface.SetDrawColor(C.border)
	surface.DrawOutlinedRect(0, 0, w, h, 1)
end

local function fmtTime(sec)
	local Career = rawget(_G, "SCPC")
	if Career and Career.FormatTime then return Career.FormatTime(sec) end
	sec = math.max(0, math.floor(tonumber(sec) or 0))
	local h, m = math.floor(sec / 3600), math.floor(sec % 3600 / 60)
	if h > 0 then return string.format("%dh%02d", h, m) end
	return m .. " min"
end

--[[ Applique le playermodel ; fallback UI si error.mdl / manquant.
	@param mdl DModelPanel
	@param ply Player ]]
local function syncPlayerModel(mdl, ply)
	if not IsValid(mdl) or not IsValid(ply) then return end
	local path = LD_Hub.ResolvePreviewModel(ply:GetModel())
	mdl._ok = path ~= nil
	if not path then
		if mdl:GetModel() ~= "" then mdl:SetModel("") end
		return
	end
	if mdl:GetModel() ~= path then
		util.PrecacheModel(path)
		mdl:SetModel(path)
	end
	local ent = mdl:GetEntity()
	if not IsValid(ent) then
		mdl._ok = false
		return
	end
	-- SetModel peut resoudre en error.mdl sans throw
	local got = string.lower(ent:GetModel() or "")
	if got == "" or got == "models/error.mdl" or string.EndsWith(got, "/error.mdl") then
		mdl:SetModel("")
		mdl._ok = false
		return
	end
	if ent.SetSkin then ent:SetSkin(ply:GetSkin() or 0) end
	local n = ply:GetNumBodyGroups() or 0
	for i = 0, n - 1 do
		ent:SetBodygroup(i, ply:GetBodygroup(i) or 0)
	end
	if ply.GetPlayerColor then
		local pc = ply:GetPlayerColor()
		if pc then ent.GetPlayerColor = function() return pc end end
	end
end

--[[ Preview torse + tête ]]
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

local function createPlayerPreview(parent, ply)
	local wrap = vgui.Create("DPanel", parent)
	wrap.Paint = function(_, w, h)
		draw.RoundedBox(S(3), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local mdl = vgui.Create("DModelPanel", wrap)
	mdl:Dock(FILL)
	mdl:DockMargin(S(2), S(2), S(2), S(2))
	mdl:SetFOV(34)
	mdl:SetAnimated(false)
	-- DModelPanel ignore l'alpha parent → gate Paint + hide à la fermeture
	local basePaint = vgui.GetControlTable("DModelPanel").Paint
	mdl.Paint = function(self, w, h)
		if panelChainAlpha(self) < 20 then return end
		if not self._ok then
			draw.SimpleText("MODELE", "LD.Overline", w * 0.5, h * 0.5 - S(8), C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("indisponible", "LD.Caption", w * 0.5, h * 0.5 + S(8), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end
		basePaint(self, w, h)
	end
	mdl.LayoutEntity = function(self, ent)
		if not self._ok or not IsValid(ent) then return end
		if self._poseEntity == ent then return end
		self._poseEntity = ent
		ent:SetAngles(Angle(0, 22, 0))
		ent:SetPoseParameter("head_yaw", 0)
		ent:SetPoseParameter("head_pitch", 0)
		local sequence = ent:LookupSequence("idle_all_01")
		ent:SetSequence(sequence > 0 and sequence or 0)
		ent:SetCycle(0)
		ent:SetPlaybackRate(0)
		ent:InvalidateBoneCache()
	end

	-- Caméra buste (torse + tête)
	mdl.Think = function(self)
		if not self._ok or panelChainAlpha(self) < 20 then return end
		local ent = self:GetEntity()
		if not IsValid(ent) then return end
		local head = ent:LookupBone("ValveBiped.Bip01_Head1")
		local spine = ent:LookupBone("ValveBiped.Bip01_Spine2")
		local look = Vector(0, 0, 60)
		if head then
			local m = ent:GetBoneMatrix(head)
			if m then look = m:GetTranslation() end
		elseif spine then
			local m = ent:GetBoneMatrix(spine)
			if m then look = m:GetTranslation() + Vector(0, 0, 8) end
		end
		look = look - Vector(0, 0, 6)
		self:SetLookAt(look)
		self:SetCamPos(look + Vector(48, 12, 4))
	end

	syncPlayerModel(mdl, ply)
	wrap._mdl = mdl
	wrap.Sync = function()
		if IsValid(mdl) and panelChainAlpha(mdl) >= 20 then
			syncPlayerModel(mdl, LocalPlayer())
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

--[[ Ligne identité : TITRE  > valeur ]]
local function promptLine(parent, title, value, opts)
	opts = opts or {}
	local titleW = opts.titleW or 72
	local row = vgui.Create("DPanel", parent)
	row:Dock(TOP)
	row:SetTall(S(opts.tall or 18))
	row:DockMargin(0, 0, 0, S(opts.gap or 3))
	row._title = title or ""
	row._value = value or ""
	row._col = opts.col or C.text
	row._font = opts.font or "LD.Mono"
	row._titleW = titleW
	row.Paint = function(self, w, h)
		draw.SimpleText(self._title, "LD.Overline", 0, h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local tx = S(self._titleW)
		draw.SimpleText(">", "LD.Mono", tx, h * 0.5, C.red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(self._value, self._font, tx + S(12), h * 0.5, self._col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	row.SetValue = function(self, v)
		self._value = v or ""
	end
	return row
end

--[[ Donut : parts en triangles + trou central (DrawPoly ne gère pas les anneaux) ]]
local function drawFanSlice(cx, cy, radius, a0, a1, col)
	local span = a1 - a0
	if span <= 0.2 then return end
	local steps = math.max(3, math.ceil(span / 6))
	draw.NoTexture()
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 220)
	for i = 0, steps - 1 do
		local aA = math.rad(a0 + span * (i / steps))
		local aB = math.rad(a0 + span * ((i + 1) / steps))
		surface.DrawPoly({
			{ x = cx, y = cy },
			{ x = cx + math.cos(aA) * radius, y = cy + math.sin(aA) * radius },
			{ x = cx + math.cos(aB) * radius, y = cy + math.sin(aB) * radius },
		})
	end
end

local function drawDisk(cx, cy, radius, col)
	drawFanSlice(cx, cy, radius, 0, 360, col)
end

local function paintDeptDonut(self, w, h)
	local size = math.min(w, h)
	local cx, cy = w * 0.5, h * 0.5
	local rOut = math.floor(size * 0.46)
	local rIn = math.floor(rOut * 0.72)
	local gap = 3
	local holeCol = Color(C.void.r, C.void.g, C.void.b, 255)

	local slices = self._slices
	if not slices or #slices < 1 then
		drawFanSlice(cx, cy, rOut, -90, 270, Color(C.border.r, C.border.g, C.border.b, 55))
		drawDisk(cx, cy, rIn, holeCol)
		draw.SimpleText(self._center or "Temps", "LD.Body", cx, cy - S(8), C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(self._centerSub or "—", "LD.Subhead", cx, cy + S(8), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	local ang = -90
	for _, s in ipairs(slices) do
		local span = math.max(0, (s.frac or 0) * 360 - gap)
		if span > 0.4 then
			local col = s.col or C.muted
			drawFanSlice(cx, cy, rOut, ang, ang + span, Color(col.r, col.g, col.b, 215))
		end
		ang = ang + (s.frac or 0) * 360
	end

	drawDisk(cx, cy, rIn, holeCol)
	draw.SimpleText(self._center or "Temps", "LD.Body", cx, cy - S(8), C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(self._centerSub or "—", "LD.Subhead", cx, cy + S(8), C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function LD_Hub.BuildHome(parent)
	local ply = LocalPlayer()
	local cat = LD_Hub.GetJobCategory(ply) or "-"
	local job = LD_Hub.GetJobName(ply)
	local isScp = cat == "SCP"
	local nick = IsValid(ply) and ply:Nick() or "Agent"

	---@type table|nil
	local Docs = rawget(_G, "LD_Docs")
	if Docs and Docs.RequestSync then Docs.RequestSync() end

	local root = vgui.Create("DPanel", parent)
	root:Dock(FILL)
	root.Paint = function(_, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(C.red)
		surface.DrawRect(0, S(8), S(2), h - S(16))
		if isScp then
			LDUI.PaintScpBg(w, h, { radius = S(4), intensity = 0.22, glitch = false, chrome = false })
		end
	end

	local pad = vgui.Create("DPanel", root)
	pad:Dock(FILL)
	pad:DockPadding(S(14), S(12), S(14), S(10))
	pad.Paint = function() end

	--------------------------------------------------------------------
	-- Pied (sous le boot log) puis boot log
	--------------------------------------------------------------------
	local foot = vgui.Create("DPanel", pad)
	foot:Dock(BOTTOM)
	foot:SetTall(S(18))
	foot:DockMargin(0, S(4), 0, S(2))
	foot.Paint = function(_, w, h)
		draw.SimpleText("F4 fermer  ·  Esc annuler  ·  ready_", "LD.Mono", 0, h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if math.floor(CurTime() * 2) % 2 == 0 then
			draw.SimpleText("█", "LD.Mono", S(248), h * 0.5, C.red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	--------------------------------------------------------------------
	-- Boot log (au-dessus du pied)
	--------------------------------------------------------------------
	local logEncart = vgui.Create("DPanel", pad)
	logEncart:Dock(BOTTOM)
	logEncart:SetTall(S(72))
	logEncart:DockMargin(0, S(8), 0, 0)
	logEncart:DockPadding(S(12), S(8), S(12), S(8))
	logEncart.Paint = function(self, w, h)
		paintEncart(self, w, h)
		surface.SetDrawColor(C.red)
		surface.DrawRect(0, S(6), S(2), h - S(12))
	end

	local logTitle = vgui.Create("DLabel", logEncart)
	logTitle:Dock(TOP)
	logTitle:SetFont("LD.Overline")
	logTitle:SetTextColor(C.dim)
	logTitle:SetText("BOOT LOG")
	logTitle:SetTall(S(14))
	logTitle:DockMargin(S(6), 0, 0, S(2))

	local logBody = vgui.Create("DPanel", logEncart)
	logBody:Dock(FILL)
	logBody:DockMargin(S(6), 0, 0, 0)
	logBody.Paint = function() end

	local bootLines = {
		{ text = "[ .. ] SITE-TERM link established", delay = 0.08 },
		{ text = "[ .. ] " .. #player.GetAll() .. " opérateurs en ligne", delay = 0.32 },
	}

	for i, line in ipairs(bootLines) do
		local row = vgui.Create("DPanel", logBody)
		row:Dock(TOP)
		row:SetTall(S(15))
		row:SetAlpha(0)
		row._text = line.text
		row.Paint = function(self, w, h)
			draw.SimpleText(self._text, "LD.Mono", 0, h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		timer.Simple(line.delay, function()
			if IsValid(row) then row:AlphaTo(180, 0.2, 0) end
		end)
	end

	--------------------------------------------------------------------
	-- Header
	--------------------------------------------------------------------
	local header = vgui.Create("DPanel", pad)
	header:Dock(TOP)
	header:SetTall(S(40))
	header:DockMargin(0, 0, 0, S(10))
	header.Paint = function(_, w, h)
		draw.SimpleText("LOCKDOWN TERMINAL // SESSION", "LD.Overline", 0, S(2), C.red, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("terminal site · link established", "LD.Mono", 0, S(18), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		surface.SetDrawColor(C.border)
		surface.DrawRect(0, h - 1, w, 1)
	end

	--------------------------------------------------------------------
	-- 2 colonnes
	--------------------------------------------------------------------
	local columns = vgui.Create("DPanel", pad)
	columns:Dock(FILL)
	columns.Paint = function() end

	--------------------------------------------------------------------
	-- Gauche : profil 3D + progression
	--------------------------------------------------------------------
	local left = vgui.Create("DPanel", columns)
	left:Dock(LEFT)
	left:DockMargin(0, 0, S(10), 0)
	left:DockPadding(S(12), S(10), S(12), S(10))
	left.Paint = function(self, w, h)
		paintEncart(self, w, h)
		surface.SetDrawColor(C.red)
		surface.DrawRect(0, S(8), S(2), h - S(16))
	end
	left.PerformLayout = function(self)
		local parent = self:GetParent()
		if IsValid(parent) then
			self:SetWide(math.floor(parent:GetWide() * 0.48))
		end
	end

	local leftOver = vgui.Create("DLabel", left)
	leftOver:Dock(TOP)
	leftOver:SetFont("LD.Overline")
	leftOver:SetTextColor(C.dim)
	leftOver:SetText("OPERATOR // PROFILE")
	leftOver:SetTall(S(14))
	leftOver:DockMargin(S(2), 0, 0, S(8))

	-- Rangée identité : modèle | TITRE > valeur
	local idRow = vgui.Create("DPanel", left)
	idRow:Dock(TOP)
	idRow:SetTall(S(118))
	idRow:DockMargin(0, 0, 0, S(10))
	idRow.Paint = function() end

	local preview = createPlayerPreview(idRow, ply)
	preview:Dock(LEFT)
	preview:SetWide(S(78))
	preview:DockMargin(0, 0, S(12), 0)

	local idRight = vgui.Create("DPanel", idRow)
	idRight:Dock(FILL)
	idRight:DockPadding(0, S(2), 0, 0)
	idRight.Paint = function() end

	promptLine(idRight, "NOM", nick, { tall = 20, font = "LD.Body", col = C.text, gap = 4, titleW = 92 })
	promptLine(idRight, "DÉPARTEMENT", LDUI.Upper(cat), { col = C.muted, gap = 3, titleW = 92 })
	local jobLine = promptLine(idRight, "MÉTIER", job, { col = C.muted, gap = 3, titleW = 92 })

	local money
	if IsValid(ply) and ply.getDarkRPVar then money = ply:getDarkRPVar("money") end
	local moneyLine = promptLine(idRight, "SOLDE", money and (string.Comma(money) .. " €") or "—", {
		col = C.gold,
		gap = 2,
		titleW = 92,
	})

	local jobLbl = jobLine
	local moneyLbl = moneyLine

	--------------------------------------------------------------------
	-- Récap global (compact)
	--------------------------------------------------------------------
	local globalBox = vgui.Create("DPanel", left)
	globalBox:Dock(TOP)
	globalBox:SetTall(S(48))
	globalBox:DockMargin(0, 0, 0, S(10))
	globalBox._lvl = 1
	globalBox._time = "—"
	globalBox.Paint = function(self, w, h)
		draw.RoundedBox(S(3), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(C.red)
		surface.DrawRect(0, 0, S(2), h)
		draw.SimpleText("NIVEAU", "LD.Overline", S(12), S(6), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(tostring(self._lvl), "LD.Subhead", S(12), S(22), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("TEMPS", "LD.Overline", w * 0.42, S(6), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(self._time, "LD.Subhead", w * 0.42, S(22), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	--------------------------------------------------------------------
	-- Liste étroite + donut (reste de la place)
	--------------------------------------------------------------------
	local deptHead = vgui.Create("DLabel", left)
	deptHead:Dock(TOP)
	deptHead:SetFont("LD.Overline")
	deptHead:SetTextColor(C.dim)
	deptHead:SetText("REPARTITION // DEPTS")
	deptHead:SetTall(S(14))
	deptHead:DockMargin(S(2), 0, 0, S(6))

	local deptRow = vgui.Create("DPanel", left)
	deptRow:Dock(FILL)
	deptRow.Paint = function() end

	local listWrap = vgui.Create("DPanel", deptRow)
	listWrap:Dock(LEFT)
	listWrap:SetWide(S(260))
	listWrap:DockMargin(0, 0, S(8), 0)
	listWrap.Paint = function() end
	listWrap.PerformLayout = function(self)
		local parent = self:GetParent()
		if not IsValid(parent) then return end
		local target = math.floor(math.Clamp(parent:GetWide() * 0.62, S(210), S(300)))
		self:SetWide(target)
	end

	local deptScroll = vgui.Create("DScrollPanel", listWrap)
	deptScroll:Dock(FILL)
	LDUI.StyleScroll(deptScroll)

	local donutWrap = vgui.Create("DPanel", deptRow)
	donutWrap:Dock(FILL)
	donutWrap.Paint = function() end

	local donut = vgui.Create("DPanel", donutWrap)
	donut._slices = nil
	donut._center = "Temps"
	donut._centerSub = "—"
	donut.Paint = paintDeptDonut
	donutWrap.PerformLayout = function(self, w, h)
		local side = math.min(w, h, S(150))
		donut:SetSize(side, side)
		donut:SetPos(math.floor((w - side) * 0.5), math.max(0, math.floor((h - side) * 0.12)))
	end

	local function refreshCareer()
		---@type table|nil
		local Career = rawget(_G, "SCPC")
		local gLvl, gTime = 1, "—"
		if Career and Career.MyTime and Career.LevelFromTime then
			local t = Career.MyTime()
			gLvl = Career.LevelFromTime(t)
			gTime = fmtTime(t)
		end
		globalBox._lvl = gLvl
		globalBox._time = gTime

		deptScroll:Clear()
		local depts = (Career and Career.Tree and Career.Tree.depts) or {}
		local slices = {}
		local totalT = 0

		if #depts < 1 then
			donut._slices = nil
			donut._centerSub = "—"
			local empty = vgui.Create("DLabel", deptScroll)
			empty:Dock(TOP)
			empty:SetFont("LD.Mono")
			empty:SetTextColor(C.dim)
			empty:SetText(Career and "aucun département" or "module carrière indisponible")
			empty:SetTall(S(18))
			return
		end

		-- Classement temps décroissant (liste + camembert)
		local ranked = {}
		for _, d in ipairs(depts) do
			local dt = (Career.MyDeptTime and Career.MyDeptTime(d.id)) or 0
			dt = math.max(0, dt)
			totalT = totalT + dt
			local col = C.muted
			if Career.Idx and Career.Idx.color and Career.Idx.color[d.id] then
				col = Career.Idx.color[d.id]
			elseif istable(d.color) then
				col = Color(d.color[1] or 200, d.color[2] or 200, d.color[3] or 200)
			end
			ranked[#ranked + 1] = {
				d = d,
				dt = dt,
				lvl = Career.LevelFromTime(dt),
				col = col,
			}
		end
		table.sort(ranked, function(a, b)
			if a.dt == b.dt then
				return tostring(a.d.name or a.d.id) < tostring(b.d.name or b.d.id)
			end
			return a.dt > b.dt
		end)

		for _, e in ipairs(ranked) do
			if totalT > 0 and e.dt > 0 then
				slices[#slices + 1] = { frac = e.dt / totalT, col = e.col }
			end

			local row = vgui.Create("DPanel", deptScroll)
			row:Dock(TOP)
			row:SetTall(S(28))
			row:DockMargin(0, 0, 0, S(3))
			row._name = e.d.name or e.d.id
			row._lvl = e.lvl
			row._time = fmtTime(e.dt)
			row._col = e.col
			row.Paint = function(self, w, h)
				draw.RoundedBox(S(2), 0, 0, w, h, C.inset)
				surface.SetDrawColor(self._col.r, self._col.g, self._col.b, 210)
				surface.DrawRect(0, S(4), S(3), h - S(8))

				surface.SetFont("LD.Mono")
				local tw = select(1, surface.GetTextSize(self._time))
				local timeX = w - S(8)
				local lvlX = timeX - tw - S(10)

				draw.SimpleText(self._time, "LD.Mono", timeX, h * 0.5, C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				draw.SimpleText("LVL " .. self._lvl, "LD.Mono", lvlX, h * 0.5, C.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				draw.SimpleText(self._name, "LD.Body", S(10), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		if #slices < 1 then
			donut._slices = nil
			donut._centerSub = "—"
		else
			donut._slices = slices
			donut._centerSub = fmtTime(totalT)
		end
		donut._center = "Temps"

		if IsValid(preview) and preview.Sync then preview:Sync() end
		if IsValid(jobLbl) and jobLbl.SetValue then
			jobLbl:SetValue(LD_Hub.GetJobName(LocalPlayer()) or job)
		end
		local p = LocalPlayer()
		if IsValid(moneyLbl) and moneyLbl.SetValue and IsValid(p) and p.getDarkRPVar then
			local m = p:getDarkRPVar("money")
			moneyLbl:SetValue(m and (string.Comma(m) .. " €") or "—")
		end
	end
	refreshCareer()

	left.Think = function(self)
		local t = CurTime()
		if (self._nextCareer or 0) > t then return end
		self._nextCareer = t + 1
		refreshCareer()
	end

	--------------------------------------------------------------------
	-- Droite : PATCH NOTES
	--------------------------------------------------------------------
	local right = vgui.Create("DPanel", columns)
	right:Dock(FILL)
	right:DockPadding(S(14), S(12), S(12), S(10))
	right.Paint = function(self, w, h)
		paintEncart(self, w, h)
		surface.SetDrawColor(C.gold)
		surface.DrawRect(0, S(8), S(2), h - S(16))
	end

	local rightHead = vgui.Create("DPanel", right)
	rightHead:Dock(TOP)
	rightHead:SetTall(S(22))
	rightHead:DockMargin(S(4), 0, 0, S(8))
	rightHead.Paint = function() end

	local rightOver = vgui.Create("DLabel", rightHead)
	rightOver:Dock(LEFT)
	rightOver:SetFont("LD.Overline")
	rightOver:SetTextColor(C.dim)
	rightOver:SetText("PATCH NOTES")
	rightOver:SizeToContentsX()

	local more = LDUI.Button(rightHead, "Voir tout", "ghost", function()
		LD_Hub.Navigate("news")
	end)
	more:Dock(RIGHT)
	more:SetWide(S(88))
	more:SetTall(S(22))

	local patchScroll = vgui.Create("DScrollPanel", right)
	patchScroll:Dock(FILL)
	patchScroll:DockMargin(S(4), 0, 0, 0)
	LDUI.StyleScroll(patchScroll)

	local function refreshPatches()
		patchScroll:Clear()
		Docs = rawget(_G, "LD_Docs")
		local items = (Docs and Docs.GetNews and Docs.GetNews()) or {}
		if #items < 1 then
			local empty = vgui.Create("DLabel", patchScroll)
			empty:Dock(TOP)
			empty:SetFont("LD.Mono")
			empty:SetTextColor(C.dim)
			empty:SetText("aucun patch note")
			empty:SetTall(S(20))
			return
		end

		local n = math.min(6, #items)
		for i = 1, n do
			local it = items[i]
			local row = vgui.Create("DButton", patchScroll)
			row:SetText("")
			row:Dock(TOP)
			row:SetTall(S(52))
			row:DockMargin(0, 0, 0, S(6))
			row._title = it.title or "Sans titre"
			row._date = (Docs and Docs.FormatPublishedAt and Docs.FormatPublishedAt(it.publishedAt))
				or (it.publishedAt and os.date("%d/%m/%Y %H:%M", it.publishedAt) or "--")
			row._pinned = it.pinned
			row.Paint = function(self, w, h)
				draw.RoundedBox(S(3), 0, 0, w, h, C.inset)
				surface.SetDrawColor(C.border)
				surface.DrawOutlinedRect(0, 0, w, h, 1)
				if self:IsHovered() then
					surface.SetDrawColor(255, 248, 240, 8)
					surface.DrawRect(0, 0, w, h)
				end
				local prefix = self._pinned and "★ " or ""
				draw.SimpleText(self._date, "LD.Mono", S(10), S(10), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				draw.SimpleText(prefix .. self._title, "LD.Body", S(10), S(28), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				return true
			end
			row.DoClick = function()
				LD_Hub.Navigate("news")
			end
		end
	end
	refreshPatches()

	right.Think = function(self)
		local t = CurTime()
		if (self._nextRefresh or 0) > t then return end
		self._nextRefresh = t + 2
		refreshPatches()
	end

	local hookId = "LD_Hub.Home." .. tostring(root)
	hook.Add("LD_Docs.Synced", hookId, function()
		if not IsValid(root) then
			hook.Remove("LD_Docs.Synced", hookId)
			return
		end
		refreshPatches()
	end)
	hook.Add("SCPC_DataUpdated", hookId .. ".scpc", function()
		if not IsValid(root) then
			hook.Remove("SCPC_DataUpdated", hookId .. ".scpc")
			return
		end
		refreshCareer()
	end)
	root.OnRemove = function()
		hook.Remove("LD_Docs.Synced", hookId)
		hook.Remove("SCPC_DataUpdated", hookId .. ".scpc")
	end

	return root
end

