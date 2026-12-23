-- oink.industries
-- lua source: addons/scp_radio/lua/scp_radio/cl_core.lua
-- SCP Radio · client · LockDown UI (LDUI) · .cursor/DESIGN.md
if not LDUI then
	ErrorNoHalt("[scp_radio] LDUI manquant - activez l'addon ld_ui.\n")
	return
end

local Cfg, NET = SCPR.Config, SCPR.NET
local UI = LDUI
local S = function(v) return UI.S(v) end
local C = UI.C

local function KeyName(k) return string.upper(input.GetKeyName(k) or "?") end

--[[-------------------------------------------------------------------------
	Réseau
---------------------------------------------------------------------------]]
local OpenEditor

net.Receive(NET, function(bits)
	local op = net.ReadUInt(2)
	if op == 0 then
		local size = net.ReadUInt(16)
		local cfg = util.JSONToTable(util.Decompress(net.ReadData(size)) or "")
		if cfg then SCPR.SetConfig(cfg) end
	elseif op == 1 then
		OpenEditor()
	elseif op == 2 then
		local kind = net.ReadUInt(2)
		surface.PlaySound(kind == 1 and Cfg.SoundChannel or kind == 2 and "buttons/button10.wav" or Cfg.SoundToggle)
	elseif op == 3 and bits == 2 + SCPR.FrequencyBits + 31 then
		SCPR.FrequencyMHz = net.ReadUInt(SCPR.FrequencyBits)
		SCPR.FrequencyChannel = net.ReadUInt(31)
	end
end)

hook.Add("InitPostEntity", "SCPR", function()
	net.Start(NET)
	net.WriteUInt(0, 2)
	net.SendToServer()
end)

local frequencyDialog

-- Ouvre le réglage de la radio du joueur local.
function SCPR.OpenFrequency()
	local me = LocalPlayer()
	if not SCPR.HasRadio(me) or not me:Alive() then
		UI.Toast("Équipez-vous d’une radio pour choisir une fréquence.", "err")
		return
	end
	if IsValid(frequencyDialog) then
		frequencyDialog:MakePopup()
		return
	end

	local fr = UI.Frame({
		title = "Fréquence personnalisée",
		overline = "RADIO",
		minW = 340, maxW = 420,
		minH = 190, maxH = 190,
		footerH = 0,
	})
	frequencyDialog = fr
	local content = fr._content
	content:DockPadding(S(16), S(10), S(16), S(12))

	local help = vgui.Create("DLabel", content)
	help:Dock(TOP)
	help:SetTall(S(24))
	help:SetFont("LD.Body")
	help:SetTextColor(C.text)
	help:SetText("Fréquence en MHz (1 à 999)")

	local input = UI.Input(content, "Ex. 462")
	input:Dock(TOP)
	input:SetTall(S(36))
	input.Entry:SetValue(SCPR.FrequencyMHz and tostring(SCPR.FrequencyMHz) or "")

	local status = vgui.Create("DLabel", content)
	status:Dock(TOP)
	status:SetTall(S(22))
	status:SetFont("LD.Caption")
	status:SetTextColor(C.err)
	status:SetText("")

	local function Tune()
		if fr._closing then return end
		local frequency = tonumber(string.Trim(input.Entry:GetValue()):match("^%d%d?%d?$") or "")
		if not frequency or frequency < SCPR.FrequencyMin or frequency > SCPR.FrequencyMax then
			status:SetText("Saisissez un nombre entier de 1 à 999.")
			return
		end

		net.Start(NET)
		net.WriteUInt(3, 2)
		net.WriteUInt(frequency, SCPR.FrequencyBits)
		net.SendToServer()
		fr:Close()
	end

	local join = UI.Button(content, "Rejoindre", "primary", Tune)
	join:Dock(TOP)
	join:SetTall(S(32))
	input.Entry.OnEnter = Tune
	input.Entry:RequestFocus()
end

--[[-------------------------------------------------------------------------
	Sons de transmission + talkers
---------------------------------------------------------------------------]]
local talkers = {}

hook.Add("PlayerStartVoice", "SCPR", function(ply)
	if not IsValid(ply) then return end
	local me = LocalPlayer()
	if not SCPR.HasRadio(me) then return end
	local tx = ply:GetNW2Int("SCPR_Tx", 0)
	if tx == 0 then return end
	if ply == me or (tx == me:GetNW2Int("SCPR_Ch", 0) and not me:GetNW2Bool("SCPR_Mute")) then
		talkers[ply] = true
		surface.PlaySound(Cfg.SoundOn)
	end
end)

hook.Add("PlayerEndVoice", "SCPR", function(ply)
	if talkers[ply] then
		talkers[ply] = nil
		surface.PlaySound(Cfg.SoundOff)
	end
end)

--[[-------------------------------------------------------------------------
	HUD — pas de CreateFonts ici (recyclerait surface.CreateFont chaque frame)
---------------------------------------------------------------------------]]
if Cfg.HUD then
	local L = {}
	local bindLbl = { channel = "", mute = "", mic = "", nextAt = 0 }
	local chLbl = { id = 0, raw = "", text = "" }
	local nickLbl = {} -- [Player] = { raw, text }
	local hasRadio, nextHasRadio = false, 0

	local function RebuildLayout()
		local w, h = S(168), S(64)
		L.w, L.h = w, h
		L.x, L.y = ScrW() - w - S(16), S(16)
		L.r, L.pad = S(6), S(10)
		L.stripeY, L.stripeW, L.stripeH = S(5), S(2), h - S(10)
		L.nameMax, L.rightX = w - S(56), w - S(8)
		L.yOver, L.yName, L.yBind = S(5), S(17), S(18)
		L.yListen, L.yMic = S(36), S(48)
		L.talkY, L.talkH, L.talkR = S(3), S(16), S(4)
		L.talkPad, L.talkMax, L.talkStep = S(8), w - S(16), S(18)
		L.talkStripeY = S(3)
		L.jamH, L.jamGap = S(18), S(2)
		chLbl.id = 0 -- force re-truncate after rescale
		nickLbl = {}
	end

	RebuildLayout()
	hook.Add("OnScreenSizeChanged", "SCPR.HUD", RebuildLayout)

	hook.Add("HUDPaint", "SCPR", function()
		local me = LocalPlayer()
		if not IsValid(me) then
			hasRadio, nextHasRadio = false, 0
			return
		end
		local now = RealTime()

		if now >= nextHasRadio then
			hasRadio = SCPR.HasRadio(me)
			nextHasRadio = now + 0.5
		end
		if not hasRadio then return end

		local chId = me:GetNW2Int("SCPR_Ch", 0)
		local ch = SCPR.ById[chId]
		local name, col
		if ch then
			name, col = ch.name, ch.col
		elseif chId > SCPR.ConfiguredChannelMax and chId == SCPR.FrequencyChannel and SCPR.FrequencyMHz then
			name, col = SCPR.FrequencyMHz .. " MHz", C.text
		else
			return
		end

		if now >= bindLbl.nextAt then
			bindLbl.channel = "[" .. KeyName(SCPR.GetBind("channel")) .. "]"
			bindLbl.mute = "[" .. KeyName(SCPR.GetBind("mute")) .. "]"
			bindLbl.mic = "[" .. KeyName(SCPR.GetBind("mic")) .. "]"
			bindLbl.nextAt = now + 0.25
		end

		if chLbl.id ~= chId or chLbl.raw ~= name then
			chLbl.id, chLbl.raw = chId, name
			chLbl.text = UI.Truncate(name, "LD.Body", L.nameMax)
		end

		local mute, mic = me:GetNW2Bool("SCPR_Mute"), me:GetNW2Bool("SCPR_Mic")
		local x, y, w, h = L.x, L.y, L.w, L.h

		draw.RoundedBox(L.r, x, y, w, h, C.card)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(x, y, w, h, 1)
		surface.SetDrawColor(col)
		surface.DrawRect(x, y + L.stripeY, L.stripeW, L.stripeH)

		draw.SimpleText("COMMS // RADIO", "LD.Overline", x + L.pad, y + L.yOver, C.muted)
		draw.SimpleText(chLbl.text, "LD.Body", x + L.pad, y + L.yName, col)
		draw.SimpleText(bindLbl.channel, "LD.Caption", x + L.rightX, y + L.yBind, C.dim, TEXT_ALIGN_RIGHT)

		draw.SimpleText("Écoute " .. (mute and "OFF" or "ON"), "LD.Caption", x + L.pad, y + L.yListen, mute and C.err or C.ok)
		draw.SimpleText(bindLbl.mute, "LD.Caption", x + L.rightX, y + L.yListen, C.dim, TEXT_ALIGN_RIGHT)

		local micOn = mic and not mute
		draw.SimpleText("Micro " .. (micOn and "ON" or "OFF"), "LD.Caption", x + L.pad, y + L.yMic, micOn and C.ok or C.err)
		draw.SimpleText(bindLbl.mic, "LD.Caption", x + L.rightX, y + L.yMic, C.dim, TEXT_ALIGN_RIGHT)

		local ty = y + h + L.talkY
		if me:Alive() and me:GetNW2Bool("SCPR_Jammed", false) then
			UI.PaintBevel(x, ty, w, L.jamH, L.talkR, C.inset, C.border)
			surface.SetDrawColor(C.warn)
			surface.DrawRect(x, ty + L.talkStripeY, L.stripeW, L.jamH - L.talkStripeY * 2)
			draw.SimpleText("Brouillage en cours", "LD.Caption", x + L.talkPad, ty + L.jamH * 0.5,
				C.warn, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			ty = ty + L.jamH + L.jamGap
		end
		for ply in pairs(talkers) do
			if not IsValid(ply) then
				talkers[ply] = nil
				nickLbl[ply] = nil
			elseif not mute and ply:GetNW2Int("SCPR_Tx", 0) == chId then
				local nick = ply:Nick()
				local cached = nickLbl[ply]
				if not cached or cached.raw ~= nick then
					cached = { raw = nick, text = UI.Truncate(nick, "LD.Caption", L.talkMax) }
					nickLbl[ply] = cached
				end
				local jammed = ply:GetNWBool("SCPR_VoiceJammed", false)
				local rowH = jammed and L.talkH + L.jamH or L.talkH
				local stripe = jammed and C.warn or col
				draw.RoundedBox(L.talkR, x, ty, w, rowH, C.inset)
				surface.SetDrawColor(stripe.r, stripe.g, stripe.b, 160)
				surface.DrawRect(x, ty + L.talkStripeY, L.stripeW, rowH - L.talkStripeY * 2)
				draw.SimpleText(cached.text, "LD.Caption", x + L.talkPad, ty + L.talkH * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				if jammed then
					draw.SimpleText("Brouillage en cours", "LD.Caption", x + L.talkPad, ty + L.talkH + L.jamH * 0.5,
						C.warn, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				ty = ty + L.talkStep + (jammed and L.jamH or 0)
			end
		end
	end)
end

--[[-------------------------------------------------------------------------
	Éditeur des canaux (admin) — LDUI.Frame
---------------------------------------------------------------------------]]
local editor

local function ColorDialog(title, startRGB, onChange)
	local fr = UI.Frame({
		title = title or "Couleur",
		overline = "STAFF // COULEUR",
		accent = C.staffAccent,
		wFrac = 0.22,
		hFrac = 0.32,
		minW = 300, minH = 280,
		maxW = 360, maxH = 340,
		footerH = 0,
		draggable = true,
	})
	local mixer = vgui.Create("DColorMixer", fr._content)
	mixer:Dock(FILL)
	mixer:SetAlphaBar(false)
	mixer:SetPalette(false)
	mixer:SetColor(Color(startRGB[1], startRGB[2], startRGB[3]))
	mixer.ValueChanged = function(_, c)
		if onChange then onChange({ c.r, c.g, c.b }) end
	end
	return fr
end

function OpenEditor()
	if not LDUI then return end
	if IsValid(editor) then editor:Close() end

	UI.CreateFonts()

	local work = { nextId = SCPR.Cfg.nextId, channels = {} }
	for i, ch in ipairs(SCPR.Cfg.channels) do
		work.channels[i] = {
			id = ch.id, name = ch.name, color = table.Copy(ch.color),
			all = ch.all, jobs = table.Copy(ch.jobs),
			tag = ch.tag, -- preserve (ex. escouades ld_intranet)
		}
	end
	local sel = work.channels[1]

	local fr = UI.Frame({
		title = "Configuration radio",
		overline = "STAFF // CANAUX",
		accent = C.staffAccent,
		wFrac = 0.58,
		hFrac = 0.68,
		minW = 780, minH = 520,
		maxW = 1100, maxH = 780,
		footerH = 0,
		draggable = true,
		onClose = function()
			editor = nil
		end,
		onRemove = function()
			editor = nil
		end,
	})
	editor = fr

	local host = fr._content
	host:DockPadding(S(12), S(8), S(12), S(12))

	local left = vgui.Create("DPanel", host)
	left:Dock(LEFT)
	left:SetWide(S(240))
	left:DockMargin(0, 0, S(10), 0)
	left.Paint = function(_, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local right = vgui.Create("DPanel", host)
	right:Dock(FILL)
	right.Paint = function(_, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local list = vgui.Create("DScrollPanel", left)
	list:Dock(FILL)
	list:DockMargin(S(6), S(8), S(6), S(8))
	UI.StyleScroll(list)

	local RefreshList, RefreshRight

	local function Index(ch)
		for i, c in ipairs(work.channels) do if c == ch then return i end end
	end

	local actions = vgui.Create("DPanel", left)
	actions:Dock(BOTTOM)
	actions:SetTall(S(168))
	actions:DockMargin(S(6), 0, S(6), S(8))
	actions.Paint = function() end

	local function addAction(label, variant, fn)
		local b = UI.Button(actions, label, variant or "ghost", fn)
		b:Dock(BOTTOM)
		b:DockMargin(0, S(4), 0, 0)
		b:SetTall(S(28))
		return b
	end

	addAction("ENREGISTRER", "ok", function()
		local blob = util.Compress(util.TableToJSON(work))
		net.Start(NET)
		net.WriteUInt(1, 2)
		net.WriteUInt(#blob, 16)
		net.WriteData(blob, #blob)
		net.SendToServer()
		fr:Close()
	end)
	addAction("SUPPRIMER", "secondary", function()
		local i = sel and Index(sel)
		if not i then return end
		table.remove(work.channels, i)
		sel = work.channels[math.min(i, #work.channels)]
		RefreshList()
		RefreshRight()
	end)
	addAction("DESCENDRE", "ghost", function()
		local i = sel and Index(sel)
		if i and i < #work.channels then
			work.channels[i], work.channels[i + 1] = work.channels[i + 1], work.channels[i]
			RefreshList()
		end
	end)
	addAction("MONTER", "ghost", function()
		local i = sel and Index(sel)
		if i and i > 1 then
			work.channels[i], work.channels[i - 1] = work.channels[i - 1], work.channels[i]
			RefreshList()
		end
	end)
	addAction("+ CANAL", "staff", function()
		sel = { id = work.nextId, name = "Canal " .. work.nextId, color = { 200, 200, 200 }, all = false, jobs = {} }
		work.nextId = work.nextId + 1
		work.channels[#work.channels + 1] = sel
		RefreshList()
		RefreshRight()
	end)

	function RefreshList()
		list:Clear()
		for _, ch in ipairs(work.channels) do
			local b = list:Add("DButton")
			b:SetText("")
			b:Dock(TOP)
			b:DockMargin(0, 0, 0, S(4))
			b:SetTall(S(36))
			b._hover = 0
			b.Think = function(self)
				UI.HoverStep(self, 14, self:IsHovered() and 1 or 0)
			end
			b.Paint = function(s, w, h)
				local on = sel == ch
				local hv = s._hover
				local c = ch.color
				if on then
					surface.SetDrawColor(C.redSoft)
					surface.DrawRect(0, 0, w, h)
				elseif hv > 0.01 then
					surface.SetDrawColor(255, 248, 240, math.floor(8 * hv))
					surface.DrawRect(0, 0, w, h)
				end
				surface.SetDrawColor(c[1], c[2], c[3])
				surface.DrawRect(0, S(6), S(3), h - S(12))
				draw.SimpleText(UI.Truncate(ch.name, "LD.Body", w - S(56)), "LD.Body", S(12), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				draw.SimpleText(ch.all and "tous" or (#ch.jobs .. ""), "LD.Caption", w - S(8), h * 0.5, C.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				return true
			end
			b.DoClick = function()
				surface.PlaySound("ui/buttonclick.wav")
				sel = ch
				RefreshList()
				RefreshRight()
			end
		end
	end

	function RefreshRight()
		right:Clear()
		if not sel then
			local empty = vgui.Create("DPanel", right)
			empty:Dock(FILL)
			empty.Paint = function(_, w, h)
				draw.SimpleText("Aucun canal sélectionné", "LD.Body", w * 0.5, h * 0.5, C.dim, 1, 1)
			end
			return
		end
		local ch = sel

		local pad = vgui.Create("DPanel", right)
		pad:Dock(FILL)
		pad:DockPadding(S(12), S(12), S(12), S(12))
		pad.Paint = function() end

		local head = vgui.Create("DPanel", pad)
		head:Dock(TOP)
		head:SetTall(S(22))
		head.Paint = function()
			draw.SimpleText("CANAL", "LD.Overline", 0, S(4), C.muted)
		end

		local row = vgui.Create("DPanel", pad)
		row:Dock(TOP)
		row:SetTall(S(32))
		row:DockMargin(0, 0, 0, S(8))
		row.Paint = function() end

		local nameWrap = vgui.Create("DPanel", row)
		nameWrap:Dock(FILL)
		nameWrap._focused = false
		nameWrap.Paint = function(self, w, h)
			draw.RoundedBox(S(4), 0, 0, w, h, C.void)
			surface.SetDrawColor(self._focused and C.redFocus or C.border)
			surface.DrawOutlinedRect(0, 0, w, h, 1)
		end
		local name = vgui.Create("DTextEntry", nameWrap)
		name:Dock(FILL)
		name:DockMargin(S(8), S(4), S(8), S(4))
		name:SetFont("LD.Body")
		name:SetTextColor(C.text)
		name:SetCursorColor(C.red)
		name:SetDrawBackground(false)
		name:SetPaintBackground(false)
		name:SetValue(ch.name)
		name.OnChange = function(s) ch.name = s:GetValue():sub(1, 32) end
		name.OnGetFocus = function() nameWrap._focused = true end
		name.OnLoseFocus = function() nameWrap._focused = false end

		local colBtn = UI.Button(row, "COULEUR", "ghost", function()
			ColorDialog("Couleur du canal", ch.color, function(rgb)
				ch.color = rgb
			end)
		end)
		colBtn:Dock(RIGHT)
		colBtn:SetWide(S(96))
		colBtn:DockMargin(S(8), 0, 0, 0)

		local all = UI.Checkbox(pad, "Accessible à TOUS les jobs", ch.all, function(v)
			ch.all = v
			RefreshRight()
		end)
		all:Dock(TOP)
		all:SetTall(S(28))
		all:DockMargin(0, 0, 0, S(8))

		local jobsHead = vgui.Create("DPanel", pad)
		jobsHead:Dock(TOP)
		jobsHead:SetTall(S(20))
		jobsHead.Paint = function()
			draw.SimpleText("JOBS AUTORISÉS", "LD.Overline", 0, S(2), C.muted)
		end

		local jobsPanel = vgui.Create("DScrollPanel", pad)
		jobsPanel:Dock(FILL)
		UI.StyleScroll(jobsPanel)

		if ch.all then
			local l = jobsPanel:Add("DPanel")
			l:Dock(TOP)
			l:SetTall(S(28))
			l.Paint = function(_, w, h)
				draw.SimpleText("Tous les jobs ont accès à ce canal.", "LD.Body", 0, h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			return
		end

		local set = {}
		for _, j in ipairs(ch.jobs) do set[j] = true end
		local cats, order = {}, {}
		for _, j in ipairs(RPExtraTeams or {}) do
			local cat = j.category or "Autres"
			if not cats[cat] then cats[cat] = {} order[#order + 1] = cat end
			table.insert(cats[cat], j)
		end
		for _, cat in ipairs(order) do
			local l = jobsPanel:Add("DPanel")
			l:Dock(TOP)
			l:DockMargin(0, S(8), 0, S(2))
			l:SetTall(S(18))
			l.Paint = function(_, w, h)
				draw.SimpleText(UI.Upper(cat), "LD.Overline", 0, h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			local canvas = jobsPanel:GetCanvas()
			for _, j in ipairs(cats[cat]) do
				local on = set[j.command] or set[j.name] or false
				local cb = UI.Checkbox(canvas, j.name, on, function(v)
					table.RemoveByValue(ch.jobs, j.command)
					table.RemoveByValue(ch.jobs, j.name)
					if v then ch.jobs[#ch.jobs + 1] = j.command end
				end)
				cb:Dock(TOP)
				cb:DockMargin(S(8), 0, 0, S(2))
				cb:SetTall(S(26))
			end
		end
	end

	RefreshList()
	RefreshRight()
end

