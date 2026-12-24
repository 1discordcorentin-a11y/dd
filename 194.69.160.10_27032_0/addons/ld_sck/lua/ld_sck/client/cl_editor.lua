-- oink.industries
-- lua source: addons/ld_sck/lua/ld_sck/client/cl_editor.lua
-- LD SCK Pose · panneau LDUI + commande ld_sck_edit
LDSck = LDSck or {}

local FRAME
local REF = {} -- widgets a rafraichir

local function canUse()
	local cfg = LDSck.Config or {}
	local fn = cfg.CanUse
	local ply = LocalPlayer()
	if isfunction(fn) then return fn(ply) end
	return IsValid(ply)
end

local function fmtVec(v)
	if not isvector(v) then return "0, 0, 0" end
	return string.format("%.3f, %.3f, %.3f", v.x, v.y, v.z)
end

local function fmtAng(a)
	if not isangle(a) then return "0, 0, 0" end
	return string.format("%.3f, %.3f, %.3f", a.p, a.y, a.r)
end

local function parseVec(str, fallback)
	local x, y, z = string.match(str or "", "([-%d%.]+)%s*,%s*([-%d%.]+)%s*,%s*([-%d%.]+)")
	if not x then return fallback end
	return Vector(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0)
end

local function parseAng(str, fallback)
	local p, y, r = string.match(str or "", "([-%d%.]+)%s*,%s*([-%d%.]+)%s*,%s*([-%d%.]+)")
	if not p then return fallback end
	return Angle(tonumber(p) or 0, tonumber(y) or 0, tonumber(r) or 0)
end

--[[
Met a jour les champs chiffres depuis l'element actif.
]]
function LDSck.RefreshPanel()
	local tab = LDSck.GetActiveElement()
	if not tab then return end
	if IsValid(REF.pos) then REF.pos:SetValue(fmtVec(tab.pos)) end
	if IsValid(REF.ang) then REF.ang:SetValue(fmtAng(tab.angle)) end
	if IsValid(REF.size) then REF.size:SetValue(fmtVec(tab.size)) end
	if IsValid(REF.status) then REF.status:InvalidateLayout(true) end
end

LDSck.OnElementChanged = function()
	LDSck.RefreshPanel()
end

local function stopSession()
	local sess = LDSck.Session
	sess.active = false
	sess.wep = NULL
	sess.element = nil
	if IsValid(FRAME) then
		FRAME:Remove()
		FRAME = nil
	end
	REF = {}
end

--[[
Demarre l'editeur sur l'arme active (VElements / WElements).
@param wep Weapon|nil
]]
function LDSck.Open(wep)
	if not canUse() then
		chat.AddText(Color(194, 59, 59), "[ld_sck] ", color_white, "Acces refuse.")
		return
	end
	if not istable(LDUI) then
		chat.AddText(Color(194, 59, 59), "[ld_sck] ", color_white, "LDUI requis.")
		return
	end

	wep = wep or LocalPlayer():GetActiveWeapon()
	if not IsValid(wep) then
		chat.AddText(Color(194, 59, 59), "[ld_sck] ", color_white, "Aucune arme active.")
		return
	end

	local vList = LDSck.ListElements(wep.VElements)
	local wList = LDSck.ListElements(wep.WElements)
	if #vList == 0 and #wList == 0 then
		chat.AddText(Color(194, 59, 59), "[ld_sck] ", color_white, "Pas de VElements/WElements sur cette arme.")
		return
	end

	if IsValid(FRAME) then
		stopSession()
	end

	local sess = LDSck.Session
	sess.active = true
	sess.wep = wep
	sess.space = (#vList > 0) and "V" or "W"
	sess.element = (sess.space == "V") and vList[1] or wList[1]
	sess.mode = "translate"
	sess.axis = "x"

	local S = LDUI.S
	local C = LDUI.C

	local fr = LDUI.Frame({
		title = "SCK Pose",
		overline = "GIZMO // DEV",
		accent = C.staffAccent,
		wFrac = 0.28,
		hFrac = 0.62,
		minW = 340,
		minH = 480,
		maxW = 420,
		maxH = 760,
		footerH = 0,
		draggable = true,
		menuIdle = false,
		noOpenAnim = true,
		onClose = stopSession,
		onRemove = stopSession,
	})
	FRAME = fr

	-- Ancrer a droite pour laisser la vue libre
	local fw, fh = fr:GetSize()
	fr:SetPos(ScrW() - fw - S(16), math.floor((ScrH() - fh) * 0.5))

	-- Souris uniquement au survol du panneau (look libre ailleurs)
	fr.Think = function(self)
		if not self:IsValid() then return end
		local mx, my = gui.MousePos()
		local x, y = self:LocalToScreen(0, 0)
		local over = mx >= x and my >= y and mx <= x + self:GetWide() and my <= y + self:GetTall()
		self:SetMouseInputEnabled(over)
		self:SetKeyboardInputEnabled(over)
	end

	local host = fr._content
	host:DockPadding(S(12), S(8), S(12), S(12))

	local status = vgui.Create("DPanel", host)
	status:Dock(TOP)
	status:SetTall(S(52))
	status:DockMargin(0, 0, 0, S(8))
	REF.status = status
	status.Paint = function(_, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, C.inset)
		local s = LDSck.Session
		local line1 = string.format("%s  ·  %s  ·  axe %s",
			s.space == "V" and "VIEW" or "WORLD",
			string.upper(s.mode or "?"),
			string.upper(s.axis or "?"))
		local line2 = string.format("elem: %s", tostring(s.element or "—"))
		draw.SimpleText(line1, "LD.Caption", S(10), S(12), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(line2, "LD.Small", S(10), S(30), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	-- Espace V / W
	local rowSpace = vgui.Create("DPanel", host)
	rowSpace:Dock(TOP)
	rowSpace:SetTall(S(34))
	rowSpace:DockMargin(0, 0, 0, S(6))
	rowSpace.Paint = function() end

	local combo
	local refillCombo

	local function setSpace(space)
		sess.space = space
		local list = LDSck.ListElements(space == "V" and wep.VElements or wep.WElements)
		sess.element = list[1]
		if refillCombo then refillCombo() end
		LDSck.RefreshPanel()
		status:InvalidateLayout(true)
	end

	local btnV = LDUI.Button(rowSpace, "VIEW", "secondary", function() setSpace("V") end)
	btnV:Dock(LEFT)
	btnV:SetWide(S(96))

	local btnW = LDUI.Button(rowSpace, "WORLD", "secondary", function() setSpace("W") end)
	btnW:Dock(LEFT)
	btnW:SetWide(S(96))
	btnW:DockMargin(S(6), 0, 0, 0)

	-- Mode
	local rowMode = vgui.Create("DPanel", host)
	rowMode:Dock(TOP)
	rowMode:SetTall(S(34))
	rowMode:DockMargin(0, 0, 0, S(6))
	rowMode.Paint = function() end

	local function setMode(mode)
		sess.mode = mode
		status:InvalidateLayout(true)
	end

	local bT = LDUI.Button(rowMode, "Move 1", "secondary", function() setMode("translate") end)
	bT:Dock(LEFT)
	bT:SetWide(S(84))
	local bR = LDUI.Button(rowMode, "Rot 2", "secondary", function() setMode("rotate") end)
	bR:Dock(LEFT)
	bR:SetWide(S(84))
	bR:DockMargin(S(4), 0, 0, 0)
	local bS = LDUI.Button(rowMode, "Scale 3", "secondary", function() setMode("scale") end)
	bS:Dock(LEFT)
	bS:SetWide(S(90))
	bS:DockMargin(S(4), 0, 0, 0)

	-- Axe
	local rowAxis = vgui.Create("DPanel", host)
	rowAxis:Dock(TOP)
	rowAxis:SetTall(S(34))
	rowAxis:DockMargin(0, 0, 0, S(8))
	rowAxis.Paint = function() end

	local function setAxis(ax)
		sess.axis = ax
		status:InvalidateLayout(true)
	end

	for _, ax in ipairs({ "x", "y", "z", "free" }) do
		local label = string.upper(ax)
		local b = LDUI.Button(rowAxis, label, "ghost", function() setAxis(ax) end)
		b:Dock(LEFT)
		b:SetWide(S(56))
		b:DockMargin(0, 0, S(4), 0)
	end

	-- Select element
	local elemLabel = vgui.Create("DPanel", host)
	elemLabel:Dock(TOP)
	elemLabel:SetTall(S(20))
	elemLabel.Paint = function(_, w, h)
		draw.SimpleText("ELEMENT", "LD.Overline", 0, h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	combo = vgui.Create("DComboBox", host)
	combo:Dock(TOP)
	combo:SetTall(S(32))
	combo:DockMargin(0, 0, 0, S(10))
	REF.combo = combo

	refillCombo = function()
		combo:Clear()
		local list = LDSck.ListElements(sess.space == "V" and wep.VElements or wep.WElements)
		for _, name in ipairs(list) do
			combo:AddChoice(name, name, name == sess.element)
		end
		if sess.element then
			combo:SetValue(sess.element)
		end
	end
	refillCombo()

	combo.OnSelect = function(_, _, value)
		sess.element = value
		LDSck.RefreshPanel()
		status:InvalidateLayout(true)
	end

	local function addField(label, key, parser)
		local hdr = vgui.Create("DPanel", host)
		hdr:Dock(TOP)
		hdr:SetTall(S(18))
		hdr.Paint = function(_, w, h)
			draw.SimpleText(label, "LD.Overline", 0, h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local wrap = LDUI.Input(host, "0, 0, 0")
		wrap:Dock(TOP)
		wrap:SetTall(S(34))
		wrap:DockMargin(0, 0, 0, S(8))
		REF[key] = wrap.Entry

		wrap.Entry.OnEnter = function(self)
			local tab = LDSck.GetActiveElement()
			if not tab then return end
			if key == "pos" then
				tab.pos = parser(self:GetValue(), tab.pos)
			elseif key == "ang" then
				tab.angle = parser(self:GetValue(), tab.angle)
			else
				tab.size = parser(self:GetValue(), tab.size)
			end
			LDSck.RefreshPanel()
		end
		wrap.Entry.OnFocusChanged = function(self, gained)
			if gained then return end
			wrap.Entry:OnEnter()
		end
	end

	addField("POS (x, y, z)", "pos", parseVec)
	addField("ANGLE (p, y, r)", "ang", parseAng)
	addField("SIZE (x, y, z)", "size", parseVec)

	LDSck.RefreshPanel()

	local hint = vgui.Create("DPanel", host)
	hint:Dock(TOP)
	hint:SetTall(S(88))
	hint.Paint = function(_, w, h)
		draw.DrawText(
			"ALT + souris : drag gizmo\nShift : precision\nTab : View / World\n1/2/3 : move rot scale\nX Y Z F : axe · fleches : nudge",
			"LD.Small",
			0, S(4),
			C.muted,
			TEXT_ALIGN_LEFT
		)
	end

	local rowAct = vgui.Create("DPanel", host)
	rowAct:Dock(BOTTOM)
	rowAct:SetTall(S(36))
	rowAct.Paint = function() end

	local btnCopy = LDUI.Button(rowAct, "COPIER LUA", "ok", function()
		local tab = LDSck.GetActiveElement()
		if not tab then return end
		local snippet = LDSck.FormatElementLua(tab)
		SetClipboardText(snippet)
		chat.AddText(Color(63, 158, 110), "[ld_sck] ", color_white, "Snippet copie.")
		print("-------- ld_sck --------")
		print(snippet)
		print("------------------------")
	end)
	btnCopy:Dock(LEFT)
	btnCopy:SetWide(S(140))

	local btnClose = LDUI.Button(rowAct, "FERMER", "secondary", function()
		if IsValid(fr) then fr:Close() end
	end)
	btnClose:Dock(RIGHT)
	btnClose:SetWide(S(100))
end

function LDSck.Close()
	stopSession()
end

local cfg = LDSck.Config or {}
concommand.Add(cfg.Command or "ld_sck_edit", function()
	if LDSck.Session.active and IsValid(FRAME) then
		LDSck.Close()
		return
	end
	LDSck.Open()
end)

