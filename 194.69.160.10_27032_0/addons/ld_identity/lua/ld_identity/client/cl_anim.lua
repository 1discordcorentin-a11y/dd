-- oink.industries
-- lua source: addons/ld_identity/lua/ld_identity/client/cl_anim.lua
-- LD_Identity - fax eject: paper SLIDES out of the slot (header first)
LD_Identity = LD_Identity or {}

local function EaseOutBack(t)
	t = math.Clamp(t, 0, 1)
	local c1 = 1.55
	local c3 = c1 + 1
	local u = t - 1
	return 1 + c3 * u * u * u + c1 * u * u
end

--[[ PaintFaxBezel ]]
local function PaintFaxBezel(_, w, h, printing)
	local S = LD_Identity.S
	surface.SetDrawColor(42, 44, 50)
	surface.DrawRect(0, 0, w, h)
	surface.SetDrawColor(62, 64, 72)
	surface.DrawRect(0, 0, w, S(3))
	surface.SetDrawColor(28, 30, 34)
	surface.DrawRect(0, h - S(2), w, S(2))

	local sx, sw = S(12), w - S(24)
	local sy = h - S(10)
	surface.SetDrawColor(10, 10, 12)
	surface.DrawRect(sx, sy, sw, S(5))
	-- Paper lip in the slit
	if printing then
		surface.SetDrawColor(230, 215, 185)
		surface.DrawRect(sx + S(8), sy + S(1), sw - S(16), S(3))
	end

	local on = printing and (math.floor(RealTime() * 10) % 2 == 0) or true
	surface.SetDrawColor(on and 70 or 30, on and 190 or 50, on and 90 or 35)
	surface.DrawRect(w - S(28), S(7), S(10), S(10))
	surface.SetDrawColor(20, 20, 24)
	surface.DrawOutlinedRect(w - S(28), S(7), S(10), S(10))

	draw.SimpleText("FAX", "LD_Identity.Seal", S(16), S(12), Color(190, 192, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("RECEPTION", "LD_Identity.Seal", S(48), S(12), Color(120, 124, 134), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

--[[ FinishFaxAnim ]]
local function FinishFaxAnim(self, clip, bezel, a)
	if a.interactive then return end
	a.interactive = true

	clip:SetPos(a.fx, a.fy)
	clip:SetSize(a.fw, a.fh)
	self:SetPos(0, 0)
	self:SetMouseInputEnabled(true)
	clip:SetMouseInputEnabled(true)

	if IsValid(bezel) then
		bezel._printing = false
		bezel.Paint = function(pnl, w, h)
			PaintFaxBezel(pnl, w, h, false)
			surface.SetDrawColor(70, 200, 90)
			surface.DrawRect(w - LD_Identity.S(28), LD_Identity.S(7), LD_Identity.S(10), LD_Identity.S(10))
		end
		if not a.keepBezel then bezel:Remove() end
	end

	if LD_Identity.SFX and LD_Identity.SFX.StopFax then
		LD_Identity.SFX.StopFax(true)
	end

	self._ldiAnim = nil
	self.Think = nil

	if isfunction(a.onInteractive) then
		timer.Simple(0, function()
			if IsValid(self) then a.onInteractive(self) end
		end)
	end
end

--[[ OpenWithPaperAnim(root, opts)
	Paper starts tucked under the fax slot (only header peeking), then
	SLIDES DOWN in chunky steps so the page exits top-first — like a real printout.
	opts: chunks, feedTime, holdTime, onInteractive, keepBezel
]]
function LD_Identity.OpenWithPaperAnim(root, opts)
	opts = opts or {}
	if not IsValid(root) then return root end

	local parent = root:GetParent()
	if not IsValid(parent) then return root end

	LD_Identity.EnsureFonts()

	local S = LD_Identity.S
	local fw, fh = root:GetSize()
	local fx, fy = root:GetPos()
	local slotH = S(32)
	local peek = math.max(S(48), math.floor(fh * 0.08)) -- header / seal visible first

	local chunks = math.max(4, math.floor(tonumber(opts.chunks) or 6))
	local feedTime = tonumber(opts.feedTime) or 0.11
	local holdTime = tonumber(opts.holdTime) or 0.30
	local cycle = feedTime + holdTime
	local totalDur = chunks * cycle + 0.1

	-- Visible window under the slot (full page height)
	local clip = vgui.Create("DPanel", parent)
	clip:SetPos(fx, fy)
	clip:SetSize(fw, fh)
	clip:SetZPos(5)
	clip:SetMouseInputEnabled(false)
	clip.Paint = function(_, w, h)
		LD_Identity.DrawPaperShadow(S(6), S(4), w - S(4), h - S(2), 70, S(10))
	end
	root._ldiFaxClip = clip

	-- Bezel sits ON the slot line (top of clip)
	local bezel = vgui.Create("DPanel", parent)
	bezel:SetSize(fw + S(28), slotH)
	bezel:SetPos(fx - S(14), fy - slotH + S(12))
	bezel:SetZPos(30)
	bezel:SetMouseInputEnabled(true)
	bezel._printing = true
	bezel.Paint = function(self, w, h)
		PaintFaxBezel(self, w, h, self._printing)
	end
	root._ldiFaxBezel = bezel

	-- Green LED = failsafe dismiss (clickable hit area slightly larger than the square)
	local ledSize = S(16)
	local led = vgui.Create("DButton", bezel)
	led:SetText("")
	led:SetSize(ledSize, ledSize)
	led:SetPos(bezel:GetWide() - S(31), S(4))
	led:SetZPos(40)
	led:SetCursor("hand")
	led:SetTooltip("Fermer")
	led.Paint = function() end
	led.DoClick = function()
		surface.PlaySound("buttons/button15.wav")
		if LD_Identity.Dismiss then
			LD_Identity.Dismiss()
		else
			LD_Identity.CloseFrame()
		end
	end
	bezel._ledClose = led

	root:SetParent(clip)
	root:SetSize(fw, fh)
	-- Start ABOVE the window: only the top `peek` px hang out of the slot
	-- paperY = peek - fh  => top of page at y=peek-fh, bottom at y=peek
	-- Visible band [0,fh] shows paper local [fh-peek, 2*fh-peek] ... wait.
	--
	-- paper local top at paperY. Visible clip is y in [0, fh].
	-- Intersection: paper content from (-paperY) to (-paperY+fh) in paper space.
	-- We want first visible to be paper [0, peek] (HEADER).
	-- So -paperY = 0 => paperY = 0, and clip height = peek. (old model)
	--
	-- Slide model with FULL clip: paper starts at paperY = peek - fh
	-- -paperY = fh - peek. Visible paper region starts at fh-peek = FOOTER. Wrong!
	--
	-- Correct slide for header-first with full-height clip:
	-- paperY starts at 0 with clipTall=peek, OR
	-- paperY starts at 0 and we use clip tall animation (wipe).
	--
	-- True "push out of slot": keep paperY=0, grow clipTall (header glued to slot).
	-- User wanted slide feel: each chunk increases clipTall AND a short downward shove.

	root:SetPos(0, 0)
	root:SetMouseInputEnabled(false)
	clip:SetTall(peek)

	--[[ Visible length after n chunks (header stays at slot). ]]
	local function visibleAfter(n)
		n = math.Clamp(n, 0, chunks)
		return math.floor(Lerp(n / chunks, peek, fh))
	end

	root._ldiAnim = {
		t0 = RealTime(),
		chunks = chunks,
		feedTime = feedTime,
		holdTime = holdTime,
		cycle = cycle,
		totalDur = totalDur,
		fw = fw,
		fh = fh,
		peek = peek,
		fx = fx,
		fy = fy,
		interactive = false,
		onInteractive = opts.onInteractive,
		keepBezel = opts.keepBezel ~= false,
		lastChunk = 0,
	}

	if LD_Identity.SFX and LD_Identity.SFX.StartFax then
		LD_Identity.SFX.StartFax()
	end

	root.Think = function(self)
		local a = self._ldiAnim
		if not a or not IsValid(clip) then return end

		local t = RealTime() - a.t0
		if t >= a.totalDur then
			FinishFaxAnim(self, clip, bezel, a)
			return
		end

		local idx = math.min(a.chunks, math.floor(t / a.cycle) + 1)
		local localT = t - (idx - 1) * a.cycle
		local fromV = visibleAfter(idx - 1)
		local toV = visibleAfter(idx)

		local vis, shove

		if localT < a.feedTime then
			-- Chunk punches out of the slot (length grows, slight shove)
			local u = EaseOutBack(localT / math.max(a.feedTime, 0.01))
			vis = math.floor(fromV + (toV - fromV) * math.min(u, 1.12))
			shove = (1 - localT / a.feedTime) * S(7)
		else
			vis = toV
			local holdU = (localT - a.feedTime) / math.max(a.holdTime, 0.01)
			shove = math.sin(RealTime() * 22) * S(1.2) * math.max(0, 1 - holdU * 2.5)
		end

		if idx ~= a.lastChunk then
			a.lastChunk = idx
			if LD_Identity.SFX and LD_Identity.SFX.FaxStep then
				LD_Identity.SFX.FaxStep(idx)
			end
		end

		-- Header glued under the slot; growing tall = page feeding out downward
		clip:SetTall(math.Clamp(vis, a.peek, a.fh))
		-- Whole sheet jolts down together (keeps header at the slot edge)
		clip:SetPos(a.fx, a.fy + math.floor(shove or 0))
		self:SetPos(0, 0)
	end

	return root
end

