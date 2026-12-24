-- oink.industries
-- lua source: addons/scp_keycards/lua/weapons/weapon_scpkc_hacker.lua
AddCSLuaFile()

SWEP.PrintName = "Hacking Device"
SWEP.Category = "SCP - Keycards"
SWEP.Author = "LockDown"
SWEP.Instructions = "Maintenir / clic gauche pour pirater un accès keycard."
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.AdminSpawnable = true

-- Automatic=false: le hold est géré dans Think (évite relance après succès)
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

SWEP.Slot = 1
SWEP.SlotPos = 4
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Weight = 3
SWEP.ShouldDropOnDie = false

SWEP.HoldType = "slam"
SWEP.UseHands = true
SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_slam.mdl"
SWEP.WorldModel = "models/weapons/w_slam.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true

-- Arsen CI Hacking Device (Augaton / Arsen)
local DEVICE_MDL = "models/arsen/cihackingdevice.mdl"

SWEP.ViewModelBoneMods = {
	["ValveBiped.Bip01_R_Finger41"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 76.401, 0) },
	["ValveBiped.Bip01_R_Finger4"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(1.445, 6.422, 0) },
	["ValveBiped.Bip01_R_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(1.062, -0.332, 2.141), angle = Angle(0.365, 0, 0) },
	["Detonator"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_L_Hand"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(1.542, 3.132, -36.667) },
	["ValveBiped.Bip01_L_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(-0.732, -0.028, -0.242), angle = Angle(-0.127, -0.856, 1.082) },
	["ValveBiped.Bip01_R_UpperArm"] = { scale = Vector(1, 1, 1), pos = Vector(-1.852, -0.48, 3.42), angle = Angle(0, 0, 0) },
	["Slam_base"] = { scale = Vector(0.009, 0.009, 0.009), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Hand"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(27.715, 40.37, -3.425) },
}

SWEP.VElements = {
	["CIHD"] = {
		type = "Model",
		model = DEVICE_MDL,
		bone = "ValveBiped.Bip01_L_Hand",
		rel = "",
		pos = Vector(4.903, 6.736, 1.467),
		angle = Angle(36.397, -176.864, 1.268),
		size = Vector(2, 2, 2),
		color = Color(255, 255, 255, 255),
		surpresslightning = false,
		material = "",
		skin = 0,
		bodygroup = {},
	},
}

SWEP.WElements = {
	["CIHD"] = {
		type = "Model",
		model = DEVICE_MDL,
		bone = "ValveBiped.Bip01_R_Hand",
		rel = "",
		pos = Vector(3.653, 6.964, -1.315),
		angle = Angle(-123.943, 6.752, 5.219),
		size = Vector(3.22, 2.378, 1.988),
		color = Color(255, 255, 255, 255),
		surpresslightning = false,
		material = "",
		skin = 0,
		bodygroup = {},
	},
}

SWEP.SCPKC = {
	Cosmetic = true,
	Hacker = true,
}

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "IsHacking")
	self:NetworkVar("Float", 0, "HackEndTime")
	self:NetworkVar("Float", 1, "HackDuration")
	self:NetworkVar("Entity", 0, "TargetEnt")
end

local function Cfg()
	return SCPKC and SCPKC.Config or {}
end

local function Lang()
	return (SCPKC and SCPKC.Config and SCPKC.Config.Lang) or {}
end

function SWEP:Notify(_)
	-- Pas de chat / texte écran
end

function SWEP:StopHacking()
	self:SetIsHacking(false)
	self:SetTargetEnt(NULL)
	if SERVER then
		timer.Remove("scpkc_hack_" .. self:EntIndex())
	end
end

function SWEP:Success(ent)
	if self._scpkcHackFinished then return end
	self._scpkcHackFinished = true
	self:StopHacking()
	-- Empêche PrimaryAttack/Think de relancer ou d'envoyer "échoué" juste après
	self:SetNextPrimaryFire(CurTime() + 1.5)
	self._scpkcHackLockout = CurTime() + 1.0

	if not SERVER then return end
	local ply = self:GetOwner()
	if not IsValid(ply) or not IsValid(ent) then return end
	self:Notify(Lang().hack_done or "OK")
	ply:EmitSound("ambient/energy/spark3.wav", 65, 100)

	-- Bypass + fenêtre auth (AcceptInput laisse passer Open des portes liées)
	ply._scpkcHackBypass = true
	ply._scpkcLastGate = true
	ply._scpkcLastUseTime = CurTime() + 2.5
	if IsValid(ent) then
		ent._scpkcAuthUntil = CurTime() + 1.25
	end
	if SCPKC.CollectLinkedDoors then
		for _, door in pairs(SCPKC.CollectLinkedDoors(ent)) do
			if IsValid(door) then door._scpkcAuthUntil = CurTime() + 1.25 end
		end
	end

	ent:Input("Use", ply, ply)

	timer.Simple(2.5, function()
		if IsValid(ply) then
			ply._scpkcHackBypass = nil
		end
	end)
end

function SWEP:Failure(kind)
	if self._scpkcHackFinished then return end
	if self._scpkcHackLockout and self._scpkcHackLockout > CurTime() then return end
	self:StopHacking()
	if not SERVER then return end
	local L = Lang()
	local cfg = Cfg()
	if kind == "high" then
		self:Notify((L.hack_too_high or "Max %d"):format(cfg.HackMaxLevel or 5))
	elseif kind == "blocked" then
		self:Notify(L.hack_blocked or "Blocked")
	elseif kind == "noneed" then
		self:Notify(L.hack_noneed or "No need")
	else
		self:Notify(L.hack_failed or "Failed")
	end
end

function SWEP:StartHacking(ent, duration)
	local cfg = Cfg()
	duration = math.max(0.1, tonumber(duration) or 0)

	self._scpkcHackFinished = false
	self:SetIsHacking(true)
	self:SetTargetEnt(ent)
	self:SetHackDuration(duration)
	self:SetHackEndTime(CurTime() + duration)

	if not SERVER then return end

	local ply = self:GetOwner()
	self:Notify(Lang().hack_start or "Hacking…")
	if IsValid(ply) then
		ply:EmitSound("ambient/machines/keyboard1_clicks.wav", 60, 100)
	end

	local id = "scpkc_hack_" .. self:EntIndex()
	local delay = cfg.HackSoundDelay or 1
	local snd = cfg.HackSound or "buttons/blip2.wav"
	timer.Create(id, delay, 0, function()
		if not IsValid(self) or not self:GetIsHacking() then
			timer.Remove(id)
			return
		end
		local target = self:GetTargetEnt()
		if IsValid(target) then
			target:EmitSound(snd, 80, 100, 1, CHAN_AUTO)
		end
	end)
end

function SWEP:PrimaryAttack()
	if self:GetIsHacking() then return end
	if self._scpkcHackLockout and self._scpkcHackLockout > CurTime() then return end
	self:SetNextPrimaryFire(CurTime() + 0.4)

	local ply = self:GetOwner()
	if not IsValid(ply) then return end

	local cfg = Cfg()
	local dist = cfg.HackDistance or 65
	local tr = ply:GetEyeTrace()
	local ent = tr.Entity

	if not IsValid(ent) or tr.StartPos:DistToSqr(tr.HitPos) > dist * dist then return end
	if not SCPKC or not SCPKC.IsCompatibleClass(ent:GetClass()) then return end
	if CLIENT then return end

	if not SCPKC.IsConfigured(ent) then
		self:Failure("noneed")
		return
	end
	if SCPKC.IsHackBlocked(ent) then
		self:Failure("blocked")
		return
	end

	local level = SCPKC.GetLevel(ent)
	if level < 0 then level = 0 end

	local maxLvl = cfg.HackMaxLevel or 5
	if level > maxLvl then
		self:Failure("high")
		return
	end

	local duration = SCPKC.GetHackDuration and SCPKC.GetHackDuration(ent) or 0
	if duration <= 0 then
		self:Success(ent)
		return
	end

	self:StartHacking(ent, duration)
end

function SWEP:SecondaryAttack()
	if self:GetIsHacking() then
		self._scpkcHackFinished = true -- annulation volontaire, pas un double message
		self:StopHacking()
		if SERVER then self:Notify(Lang().hack_failed or "Failed") end
		self._scpkcHackFinished = false
	end
end

function SWEP:Think()
	if not self:GetIsHacking() then return end

	local ply = self:GetOwner()
	local ent = self:GetTargetEnt()
	local cfg = Cfg()
	local dist = cfg.HackDistance or 65

	if not IsValid(ply) or not IsValid(ent) then
		self:StopHacking()
		return
	end

	-- Succès EN PREMIER (sinon lâcher LMB / perte de visée après Use → "échoué")
	if CurTime() >= self:GetHackEndTime() then
		if SERVER then
			self:Success(ent)
		else
			self:StopHacking()
		end
		return
	end

	local tr = ply:GetEyeTrace()
	if tr.Entity ~= ent or tr.StartPos:DistToSqr(tr.HitPos) > dist * dist then
		if SERVER then self:Failure("fail") end
		return
	end

	if not ply:KeyDown(IN_ATTACK) then
		if SERVER then self:Failure("fail") end
		return
	end
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	self._scpkcHackFinished = false
	self._scpkcHackLockout = nil
	self:StopHacking()
	return true
end

function SWEP:Holster()
	self:StopHacking()
	self._scpkcHackFinished = false
	if CLIENT then
		local owner = self:GetOwner()
		if IsValid(owner) and owner:IsPlayer() then
			local vm = owner:GetViewModel()
			if IsValid(vm) then self:ResetBonePositions(vm) end
		end
	end
	return true
end

function SWEP:OnRemove()
	self:Holster()
end

--------------------------------------------------------------------
-- SWEP Construction Kit (Clavus) — Arsen device overlay
--------------------------------------------------------------------
local function tableFullCopy(tab)
	if not tab then return nil end
	local res = {}
	for k, v in pairs(tab) do
		if istable(v) then
			res[k] = tableFullCopy(v)
		elseif isvector(v) then
			res[k] = Vector(v.x, v.y, v.z)
		elseif isangle(v) then
			res[k] = Angle(v.p, v.y, v.r)
		else
			res[k] = v
		end
	end
	return res
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:SetIsHacking(false)

	if CLIENT then
		self.VElements = tableFullCopy(self.VElements)
		self.WElements = tableFullCopy(self.WElements)
		self.ViewModelBoneMods = tableFullCopy(self.ViewModelBoneMods)
		self:CreateModels(self.VElements)
		self:CreateModels(self.WElements)
	end
end

if CLIENT then
	-- Tokens LD (pas Color() dans Paint) — fallback si ld_ui absent
	local COL = {
		text   = Color(236, 234, 230),
		muted  = Color(172, 168, 162),
		dim    = Color(128, 124, 118),
		red    = Color(194, 59, 59),
		ok     = Color(63, 158, 110),
		gold   = Color(196, 168, 140),
		bg     = Color(16, 16, 16, 220),
		void   = Color(14, 14, 14, 230),
		inset  = Color(20, 20, 20, 235),
		border = Color(255, 248, 240, 14),
	}
	local SCRATCH = Color(0, 0, 0, 255)
	local TYPE_LINES = {
		"BREACH PROTOCOL // BYPASS CLEARANCE",
		"INJECTION FIRMWARE // READER STACK",
		"SPOOFING ACCREDITATION TOKEN…",
		"HANDSHAKE DOOR I/O // HOLD TARGET",
	}

	local function uiS(v)
		local ui = rawget(_G, "LDUI")
		if istable(ui) and ui.S then return ui.S(v) end
		return math.floor(v * ScrH() / 1080)
	end

	local function uiC()
		local ui = rawget(_G, "LDUI")
		if istable(ui) and ui.C then return ui.C end
		return COL
	end

	local function uiMat()
		local ui = rawget(_G, "LDUI")
		return istable(ui) and ui.Mat or nil
	end

	local function fontsOk()
		local ui = rawget(_G, "LDUI")
		if istable(ui) and ui.CreateFonts then ui.CreateFonts() end
		return true
	end

	local function smoothstep(x)
		x = math.Clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end

	-- Biseau HG + BD (fallback si LDUI absent)
	local BEVEL_POLY = {
		{ x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 },
		{ x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 },
	}

	local function paintBevel(x, y, w, h, cut, fillCol, borderCol)
		local ui = rawget(_G, "LDUI")
		if istable(ui) and ui.PaintBevel then
			return ui.PaintBevel(x, y, w, h, cut, fillCol, borderCol)
		end
		cut = math.max(1, math.min(math.floor(cut or 8), math.floor(math.min(w, h) * 0.45)))
		BEVEL_POLY[1].x, BEVEL_POLY[1].y = x + cut, y
		BEVEL_POLY[2].x, BEVEL_POLY[2].y = x + w, y
		BEVEL_POLY[3].x, BEVEL_POLY[3].y = x + w, y + h - cut
		BEVEL_POLY[4].x, BEVEL_POLY[4].y = x + w - cut, y + h
		BEVEL_POLY[5].x, BEVEL_POLY[5].y = x, y + h
		BEVEL_POLY[6].x, BEVEL_POLY[6].y = x, y + cut
		if fillCol then
			surface.SetDrawColor(fillCol.r, fillCol.g, fillCol.b, fillCol.a or 255)
			draw.NoTexture()
			surface.DrawPoly(BEVEL_POLY)
		end
		if borderCol then
			surface.SetDrawColor(borderCol.r, borderCol.g, borderCol.b, borderCol.a or 255)
			for i = 1, 6 do
				local a = BEVEL_POLY[i]
				local b = BEVEL_POLY[i % 6 + 1]
				surface.DrawLine(a.x, a.y, b.x, b.y)
			end
		end
		return cut
	end

	local function drawIdlePrompt(self, ply)
		local cfg = Cfg()
		local dist = cfg.HackDistance or 65
		local tr = ply:GetEyeTrace()
		local ent = tr.Entity
		if not IsValid(ent) or tr.StartPos:DistToSqr(tr.HitPos) > dist * dist then
			self._idleAlpha = Lerp(FrameTime() * 12, self._idleAlpha or 0, 0)
			return
		end
		if not SCPKC or not SCPKC.IsConfigured or not SCPKC.IsConfigured(ent) then
			self._idleAlpha = Lerp(FrameTime() * 12, self._idleAlpha or 0, 0)
			return
		end

		self._idleAlpha = Lerp(FrameTime() * 12, self._idleAlpha or 0, 1)
		local a = self._idleAlpha or 0
		if a < 0.02 then return end

		local C = uiC()
		local S = uiS
		local fOv = "LD.Overline"
		local fCap = "LD.Caption"
		local fBody = "LD.Body"
		fontsOk()

		local blocked = SCPKC.IsHackBlocked and SCPKC.IsHackBlocked(ent)
		local lvl = SCPKC.GetLevel(ent)
		local title = SCPKC.GetTitle(ent)
		local maxLvl = cfg.HackMaxLevel or 5
		local tooHigh = lvl > maxLvl
		local est = (SCPKC.GetHackDuration and SCPKC.GetHackDuration(ent)) or 0
		local accredN = #(SCPKC.GetAccredsList and SCPKC.GetAccredsList(ent) or {})

		local status, accent
		if blocked then
			status, accent = "BLOQUÉ", C.err or COL.red
		elseif tooHigh then
			status, accent = "HORS PORTÉE", C.warn or COL.gold
		else
			status, accent = "CIBLE VALIDE", C.ok or COL.ok
		end

		self._idlePulse = (self._idlePulse or 0) + FrameTime() * 1.2
		local pulseA = 50 + math.floor(math.abs(math.sin(self._idlePulse * math.pi * 2)) * 140)

		local w, h = S(300), S(72)
		local x = math.floor(ScrW() * 0.5 - w * 0.5)
		local y = math.floor(ScrH() * 0.68)

		surface.SetAlphaMultiplier(a)
		local cut = paintBevel(x, y, w, h, S(10), C.bg or COL.bg, C.border or COL.border)
		surface.SetDrawColor(accent.r, accent.g, accent.b, 160)
		surface.DrawRect(x + cut, y + 1, w - cut - 1, S(3))
		surface.SetDrawColor(C.red.r, C.red.g, C.red.b, pulseA)
		surface.DrawRect(x + S(12), y + S(14), S(8), S(8))

		draw.SimpleText("INTRUSION // DEVICE", fOv, x + S(28), y + S(14), C.muted or COL.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local zone = (title ~= "" and title) or "LECTEUR KEYCARD"
		local meta = string.format("LVL %d", math.max(0, lvl))
		if accredN > 0 then
			meta = meta .. string.format("  ·  %d ACCRÉD", accredN)
		end
		if not blocked and not tooHigh and est > 0 then
			meta = meta .. string.format("  ·  ~%ds", math.ceil(est))
		end
		draw.SimpleText(meta .. "  ·  " .. zone, fBody, x + S(12), y + S(34), C.text or COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local hint = blocked and "NON PIRATABLE" or (tooHigh and ("MAX LVL " .. maxLvl) or "MAINTENIR C. GAUCHE")
		draw.SimpleText(hint, fCap, x + w - S(12), y + S(16), accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		draw.SimpleText(status, fCap, x + w - S(12), y + h - S(16), C.dim or COL.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
		surface.SetAlphaMultiplier(1)
	end

	function SWEP:DrawHUD()
		local ply = LocalPlayer()
		if not IsValid(ply) or ply:GetActiveWeapon() ~= self then return end

		fontsOk()
		local C = uiC()
		local S = uiS
		local Mat = uiMat()
		local fOv = "LD.Overline"
		local fHead = "LD.Headline"
		local fCap = "LD.Caption"
		local fMono = "LD.Mono"

		local hacking = self:GetIsHacking()
		if hacking and not self._hudWasHacking then
			self._hudSlide = 0
			self._hudFracDisp = 0
			self._hudPulse = 0
			self._hudShimmer = 0
			self._hudDots = 0
			self._hudTypeN = 0
			self._hudTypeTimer = 0
			self._hudTypeHold = 0
			self._hudTypeIdx = 1
			self._hudStagger = 0
			self._hudBlink = 0
		end
		self._hudWasHacking = hacking

		if not hacking then
			drawIdlePrompt(self, ply)
			return
		end

		local dur = self:GetHackDuration()
		if dur <= 0 then return end
		local left = math.max(0, self:GetHackEndTime() - CurTime())
		local frac = 1 - (left / dur)

		-- Motions showcase
		self._hudSlide = math.min(1, (self._hudSlide or 0) + FrameTime() / 0.38)
		local slideE = smoothstep(self._hudSlide)
		self._hudFracDisp = Lerp(FrameTime() * 6, self._hudFracDisp or 0, frac)
		self._hudPulse = (self._hudPulse or 0) + FrameTime() * 1.35
		self._hudShimmer = ((self._hudShimmer or 0) + FrameTime() * 0.75) % 1
		self._hudDots = (self._hudDots or 0) + FrameTime()
		self._hudStagger = (self._hudStagger or 0) + FrameTime()
		self._hudBlink = ((self._hudBlink or 0) + FrameTime() * 2.5) % 1

		-- Typewriter cycling
		local full = TYPE_LINES[self._hudTypeIdx or 1] or TYPE_LINES[1]
		if (self._hudTypeHold or 0) > 0 then
			self._hudTypeHold = self._hudTypeHold - FrameTime()
			if self._hudTypeHold <= 0 then
				self._hudTypeN = 0
				self._hudTypeIdx = ((self._hudTypeIdx or 1) % #TYPE_LINES) + 1
				full = TYPE_LINES[self._hudTypeIdx]
			end
		else
			self._hudTypeTimer = (self._hudTypeTimer or 0) + FrameTime()
			if self._hudTypeTimer > 0.04 then
				self._hudTypeTimer = 0
				self._hudTypeN = math.min(#full, (self._hudTypeN or 0) + 1)
				if self._hudTypeN >= #full then
					self._hudTypeHold = 1.25
				end
			end
		end

		local panelW, panelH = S(360), S(128)
		local x = math.floor(ScrW() * 0.5 - panelW * 0.5)
		local y = math.floor(ScrH() * 0.60 + (1 - slideE) * S(48))

		surface.SetAlphaMultiplier(slideE)

		-- Shell glass (biseaux HG + BD)
		local panelCut = paintBevel(x, y, panelW, panelH, S(12), C.bg or COL.bg, C.border or COL.border)
		surface.SetDrawColor(C.red.r, C.red.g, C.red.b, 160)
		surface.DrawRect(x + panelCut, y + 1, panelW - panelCut - 1, S(3))

		-- Pulse LIVE
		local pulseA = 50 + math.floor(math.abs(math.sin(self._hudPulse * math.pi * 2)) * 160)
		surface.SetDrawColor(C.red.r, C.red.g, C.red.b, pulseA)
		surface.DrawRect(x + S(16), y + S(14), S(8), S(8))
		draw.SimpleText("INTRUSION EN COURS", fOv, x + S(32), y + S(14), C.muted or COL.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		-- Count-up %
		local pct = math.floor((self._hudFracDisp or 0) * 100 + 0.5)
		draw.SimpleText(string.format("%03d%%", pct), fHead, x + panelW - S(14), y + S(10), C.text or COL.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

		-- Typewriter line
		local shown = string.sub(full, 1, self._hudTypeN or 0)
		local cursor = (self._hudBlink < 0.55) and "▌" or " "
		draw.SimpleText(shown .. cursor, fMono, x + S(16), y + S(36), C.text or COL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		-- Progress track + fill + shimmer + scan head
		local trackX, trackY = x + S(16), y + S(62)
		local trackW, trackH = panelW - S(32), S(14)
		local trackCut = paintBevel(trackX, trackY, trackW, trackH, S(4), C.void or COL.void, C.border or COL.border)

		-- Tick marks
		surface.SetDrawColor(255, 248, 240, 22)
		for i = 0, 8 do
			local tx = trackX + trackW * (i / 8)
			local tall = (i % 4 == 0) and S(6) or S(3)
			surface.DrawRect(tx, trackY + trackH - tall - 1, 1, tall)
		end

		local fw = trackW * (self._hudFracDisp or 0)
		if fw > 0.5 then
			fw = math.max(S(2), fw)
			paintBevel(trackX, trackY, fw, trackH, trackCut, C.red)
			-- Soft shimmer (LDUI.Progress)
			local sx = trackX + fw * self._hudShimmer - S(28)
			if Mat and Mat.gradRight and fw > S(10) then
				render.SetScissorRect(trackX, trackY, trackX + fw, trackY + trackH, true)
				surface.SetMaterial(Mat.gradRight)
				surface.SetDrawColor(255, 248, 240, 28)
				surface.DrawTexturedRect(sx, trackY, S(28), trackH)
				render.SetScissorRect(0, 0, 0, 0, false)
			end
			-- Scan head beam (showcase sweep)
			local headX = trackX + fw
			surface.SetDrawColor(255, 248, 240, 200)
			surface.DrawRect(headX - S(1), trackY + S(2), S(2), trackH - S(4))
			surface.SetDrawColor(255, 248, 240, 70)
			surface.DrawRect(headX - S(5), trackY + S(2), S(10), S(2))
			surface.DrawRect(headX - S(5), trackY + trackH - S(4), S(10), S(2))
		end

		-- Stagger meta rows
		local ent = self:GetTargetEnt()
		local lvl = IsValid(ent) and SCPKC.GetLevel(ent) or 0
		local title = IsValid(ent) and SCPKC.GetTitle(ent) or ""
		local rows = {
			string.format("CLEARANCE CIBLE  LVL %d", math.max(0, lvl)),
			(title ~= "" and title) or "LECTEUR SÉCURISÉ",
			string.format("TEMPS RESTANT  %.1fs", left),
		}
		for i, line in ipairs(rows) do
			local localT = math.Clamp((self._hudStagger - (i - 1) * 0.12) / 0.35, 0, 1)
			local e = smoothstep(localT)
			local aa = math.floor(e * 255)
			local xOff = math.floor((1 - e) * S(14))
			local ry = y + S(86) + (i - 1) * S(13)
			surface.SetDrawColor(C.red.r, C.red.g, C.red.b, math.floor(aa * 0.7))
			surface.DrawRect(x + S(16) + xOff, ry + S(3), S(2), S(8))
			SCRATCH.r, SCRATCH.g, SCRATCH.b, SCRATCH.a = (C.text or COL.text).r, (C.text or COL.text).g, (C.text or COL.text).b, aa
			draw.SimpleText(line, fCap, x + S(24) + xOff, ry, SCRATCH, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end

		-- Dot loader (droite)
		local baseX, baseY = x + panelW - S(54), y + S(98)
		for i = 0, 2 do
			local wave = math.sin(self._hudDots * 4 + i * 0.7)
			local da = 80 + math.floor((wave * 0.5 + 0.5) * 160)
			local dy = baseY + wave * S(3)
			surface.SetDrawColor(C.red.r, C.red.g, C.red.b, da)
			surface.DrawRect(baseX + i * S(12), dy, S(7), S(7))
		end

		surface.SetAlphaMultiplier(1)
	end

	function SWEP:GetBoneOrientation(basetab, tab, ent, bone_override)
		local pos, ang
		if tab.rel and tab.rel ~= "" then
			local v = basetab[tab.rel]
			if not v then return end
			pos, ang = self:GetBoneOrientation(basetab, v, ent)
			if not pos then return end
			pos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
			ang:RotateAroundAxis(ang:Up(), v.angle.y)
			ang:RotateAroundAxis(ang:Right(), v.angle.p)
			ang:RotateAroundAxis(ang:Forward(), v.angle.r)
		else
			local bone = ent:LookupBone(bone_override or tab.bone)
			if not bone then return end
			pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)
			local m = ent:GetBoneMatrix(bone)
			if m then
				pos, ang = m:GetTranslation(), m:GetAngles()
			end
			local owner = self:GetOwner()
			if IsValid(owner) and owner:IsPlayer()
				and ent == owner:GetViewModel() and self.ViewModelFlip then
				ang.r = -ang.r
			end
		end
		return pos, ang
	end

	function SWEP:CreateModels(tab)
		if not tab then return end
		for _, v in pairs(tab) do
			if v.type == "Model" and v.model and v.model ~= ""
				and (not IsValid(v.modelEnt) or v.createdModel ~= v.model)
				and string.find(v.model, ".mdl") and file.Exists(v.model, "GAME") then
				v.modelEnt = ClientsideModel(v.model, RENDER_GROUP_VIEW_MODEL_OPAQUE)
				if IsValid(v.modelEnt) then
					v.modelEnt:SetPos(self:GetPos())
					v.modelEnt:SetAngles(self:GetAngles())
					v.modelEnt:SetParent(self)
					v.modelEnt:SetNoDraw(true)
					v.createdModel = v.model
				else
					v.modelEnt = nil
				end
			end
		end
	end

	local function drawElement(self, v, pos, ang)
		local model = v.modelEnt
		if v.type ~= "Model" or not IsValid(model) then return end

		model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z)
		ang:RotateAroundAxis(ang:Up(), v.angle.y)
		ang:RotateAroundAxis(ang:Right(), v.angle.p)
		ang:RotateAroundAxis(ang:Forward(), v.angle.r)
		model:SetAngles(ang)

		local matrix = Matrix()
		matrix:Scale(v.size)
		model:EnableMatrix("RenderMultiply", matrix)

		if v.material == "" then
			model:SetMaterial("")
		elseif model:GetMaterial() ~= v.material then
			model:SetMaterial(v.material)
		end
		if v.skin and v.skin ~= model:GetSkin() then
			model:SetSkin(v.skin)
		end

		if v.surpresslightning then render.SuppressEngineLighting(true) end
		render.SetColorModulation(v.color.r / 255, v.color.g / 255, v.color.b / 255)
		render.SetBlend(v.color.a / 255)
		model:DrawModel()
		render.SetBlend(1)
		render.SetColorModulation(1, 1, 1)
		if v.surpresslightning then render.SuppressEngineLighting(false) end
	end

	function SWEP:ViewModelDrawn()
		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:IsPlayer() then return end
		local vm = owner:GetViewModel()
		if not IsValid(vm) or not self.VElements then return end

		self:UpdateBonePositions(vm)

		if not self.vRenderOrder then
			self.vRenderOrder = {}
			for k, v in pairs(self.VElements) do
				if v.type == "Model" then
					table.insert(self.vRenderOrder, 1, k)
				end
			end
		end

		for _, name in ipairs(self.vRenderOrder) do
			local v = self.VElements[name]
			if not v then self.vRenderOrder = nil break end
			if v.hide or not v.bone then continue end
			local pos, ang = self:GetBoneOrientation(self.VElements, v, vm)
			if pos then drawElement(self, v, pos, ang) end
		end
	end

	function SWEP:DrawWorldModel(flags)
		if self.ShowWorldModel == nil or self.ShowWorldModel then
			self:DrawModel(flags)
		end
		if not self.WElements then return end

		if not self.wRenderOrder then
			self.wRenderOrder = {}
			for k, v in pairs(self.WElements) do
				if v.type == "Model" then
					table.insert(self.wRenderOrder, 1, k)
				end
			end
		end

		local bone_ent = IsValid(self:GetOwner()) and self:GetOwner() or self
		for _, name in pairs(self.wRenderOrder) do
			local v = self.WElements[name]
			if not v then self.wRenderOrder = nil break end
			if v.hide then continue end
			local pos, ang
			if v.bone then
				pos, ang = self:GetBoneOrientation(self.WElements, v, bone_ent)
			else
				pos, ang = self:GetBoneOrientation(self.WElements, v, bone_ent, "ValveBiped.Bip01_R_Hand")
			end
			if pos then drawElement(self, v, pos, ang) end
		end
	end

	function SWEP:UpdateBonePositions(vm)
		if not self.ViewModelBoneMods or not vm:GetBoneCount() then return end
		for k, v in pairs(self.ViewModelBoneMods) do
			local bone = vm:LookupBone(k)
			if not bone then continue end
			local s = Vector(v.scale.x, v.scale.y, v.scale.z)
			local p = Vector(v.pos.x, v.pos.y, v.pos.z)
			if vm:GetManipulateBoneScale(bone) ~= s then vm:ManipulateBoneScale(bone, s) end
			if vm:GetManipulateBoneAngles(bone) ~= v.angle then vm:ManipulateBoneAngles(bone, v.angle) end
			if vm:GetManipulateBonePosition(bone) ~= p then vm:ManipulateBonePosition(bone, p) end
		end
	end

	function SWEP:ResetBonePositions(vm)
		if not IsValid(vm) or not vm:GetBoneCount() then return end
		for i = 0, vm:GetBoneCount() do
			vm:ManipulateBoneScale(i, Vector(1, 1, 1))
			vm:ManipulateBoneAngles(i, Angle(0, 0, 0))
			vm:ManipulateBonePosition(i, Vector(0, 0, 0))
		end
	end
end

