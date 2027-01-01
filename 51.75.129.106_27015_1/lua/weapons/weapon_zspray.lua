-- oink.industries
-- lua source: lua/weapons/weapon_zspray.lua
-- Spray Paint
-- Hold LMB to paint, R to shake the can, hold RMB to wipe paint drips off with a rag.
-- Paint is drawn by lua/autorun/zspray_ws_core.lua.
AddCSLuaFile()

local PICKER = false -- true: any colour, picked with the context menu key (C)

SWEP.PrintName = PICKER and "Spray Paint (Colour Picker)" or "Spray Paint"
SWEP.Author = "renchdedsex"
SWEP.Purpose = PICKER and "Paint walls in any colour you like." or "Paint walls. Every can has its own colour."
SWEP.Instructions = "LMB (hold): paint\nR: shake the can (badly mixed paint sputters)\nRMB (hold): wipe paint drips off with a rag"
	.. (PICKER and "\nC (context menu key): pick the colour" or "")
SWEP.Category = "Spray Paint"
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModel = "models/weapons/z_city/c_spraypaint.mdl"
SWEP.WorldModel = "models/props/graffiti-swep-1.mdl"
SWEP.UseHands = true -- the model only holds the can and the rag; the arms are the player's hands, driven by its bones
SWEP.ViewModelFOV = 62
SWEP.HoldType = "slam"
SWEP.Slot = 5
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

if CLIENT then
	SWEP.WepSelectIcon = Material("entities/weapon_zspray.png")
	SWEP.IconOverride = "entities/weapon_zspray.png"
	SWEP.BounceWeaponIcon = false

	-- the icon is square: centred instead of stretched over the slot
	function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
		local size = math.min(wide, tall)
		surface.SetDrawColor(255, 255, 255, alpha)
		surface.SetMaterial(self.WepSelectIcon)
		surface.DrawTexturedRect(x + (wide - size) / 2, y + (tall - size) / 2, size, size)
	end
end

local CAN_MODELS = {
	"models/props/graffiti-swep-1.mdl",
	"models/props/graffiti-swep-2.mdl",
	"models/props/graffiti-swep-3.mdl",
}

-- random colour of a new can
local PALETTE = {
	Color(25, 25, 25), Color(240, 240, 240), Color(180, 180, 185), Color(80, 80, 85), Color(55, 55, 70),
	Color(60, 62, 66), Color(30, 90, 50), Color(20, 160, 90), Color(140, 230, 180), Color(20, 70, 170),
	Color(110, 180, 240), Color(235, 225, 205), Color(250, 210, 80), Color(220, 170, 30), Color(250, 240, 60),
	Color(170, 20, 50), Color(200, 150, 100), Color(230, 180, 150), Color(250, 110, 90), Color(220, 30, 30),
	Color(250, 130, 20), Color(180, 150, 230), Color(200, 120, 200), Color(110, 40, 100),
}

local PAINT_MAX = 100
local PAINT_PER_DOT = 0.25 -- 400 dots per can
local DOT_DELAY = 0.04
local RANGE = 110
local MIX_DRAIN = 0.08 -- per second of painting
local MIX_LOW = 0.35 -- below this the paint sputters and leaves gaps
local WIPE_RANGE = 48
local WIPE_RADIUS = 5
local WIPE_DELAY = 0.08
local SPRAY_SND = "graffiti-swep/spraying_long.mp3"
-- spraying_long.mp3 is the original spraying.mp3 (7.6 s, steady hiss) repeated with smooth crossfades into one
-- 3 minute sound, because an mp3 has no loop point and restarting the short one did not work in the game.
-- If the button is held longer than that, the sound is stopped and started again (SprayLoopThink).
local SPRAY_LEN = 183.5 -- length of spraying_long.mp3 in seconds
local SPRAY_VOL = 0.7
-- console: zspray_debug_sound 1 prints a line every time the spray sound is (re)started
local cvSprayDebug = CreateConVar("zspray_debug_sound", "0", FCVAR_NONE, "Print a line every time the spray sound is (re)started")
local SHAKE_SND = "graffiti-swep/reloading.mp3"
local WIPE_SND = "physics/cardboard/cardboard_box_scrape_smooth_loop1.wav"

-- View model placement: the animations face +X like any viewmodel, so no rotation is needed.
-- Tunable live from the console: zspray_vm_forward / _right / _up (units) and _pitch / _yaw / _roll (degrees).

-- nozzle in the space of the arms model's bone "spray" / of a can prop
local NOZZLE_BONE = Vector(-0.6, 0.1, 8.0)
local NOZZLE_PROP = Vector(-0.33, 0.11, 9.42)

-- the can in the right hand (third person), relative to ValveBiped.Bip01_R_Hand
SWEP.WMPos = Vector(3.5, -1.8, 0)
SWEP.WMAng = Angle(0, 0, 180)

-- sequences of the arms model and how long they play
local SEQ_TIME = {draw = 0.75, idle = 2, shake = 1.2, startsh = 0.27, stopsh = 0.27,
	wipe_in = 0.25, wipe = 0.6, wipe_out = 0.3, rag_out = 0.5, rag_in = 0.5}

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "Paint")
	self:NetworkVar("Float", 1, "Mixed")
	self:NetworkVar("Bool", 0, "Spraying")
	self:NetworkVar("Bool", 1, "Wiping")
	self:NetworkVar("Bool", 2, "RagOut")
	self:NetworkVar("Int", 0, "CanModel")
	self:NetworkVar("Vector", 0, "PaintColor")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self.PaintState = {}
	if SERVER then
		self:SetPaint(PAINT_MAX)
		self:SetMixed(0.5)
		local c = PALETTE[math.random(#PALETTE)]
		self:SetPaintColor(Vector(c.r, c.g, c.b))
		local mdl = math.random(#CAN_MODELS)
		self:SetCanModel(mdl)
		self:SetModel(CAN_MODELS[mdl])
	end
end

function SWEP:GetRGB()
	local v = self:GetPaintColor()
	return Color(v.x, v.y, v.z)
end

function SWEP:CanModelPath()
	return CAN_MODELS[self:GetCanModel()] or CAN_MODELS[1]
end

-- ---------------------------------------------------------------- view model animation
function SWEP:VMAnim(seq)
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end
	local vm = owner:GetViewModel()
	if not IsValid(vm) then return end
	local id = vm:LookupSequence(seq)
	if not id or id < 0 then return end
	vm:SendViewModelMatchingSequence(id)
	local dur = vm:SequenceDuration(id)
	local want = SEQ_TIME[seq] or dur
	if want > 0 then vm:SetPlaybackRate(dur / want) end
	self.AnimSeq = seq
	self.AnimEnd = CurTime() + want
end

function SWEP:Busy()
	return (self.BusyUntil or 0) > CurTime() or self.WipeStage ~= nil or self.Discarding
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	if SERVER then
		self:VMAnim("draw")
		self.BusyUntil = CurTime() + SEQ_TIME.draw
		self:EmitSound("physics/metal/soda_can_impact_soft1.wav", 55)
	end
	return true
end

function SWEP:Holster()
	if SERVER then
		self:StopSpray(true)
		self:StopWipe(true)
		self.Shaking = false
	end
	return true
end

function SWEP:OnDrop()
	self:StopSpray(true)
	self:StopWipe(true)
	self.Shaking = false
	-- an empty can is garbage
	if SERVER and self:GetPaint() <= 0 then self:Remove() end
end

function SWEP:OnRemove()
	self:StopSprayLoop()
	if self.WipeLoop then self.WipeLoop:Stop() end
	if CLIENT and IsValid(self.CanMdl) then self.CanMdl:Remove() end
end

-- ---------------------------------------------------------------- actions
function SWEP:Reload()
	if CLIENT or self:Busy() or self:GetSpraying() then return end
	local owner = self:GetOwner()
	self.Shaking = true
	self.BusyUntil = CurTime() + SEQ_TIME.shake
	self:VMAnim("shake")
	owner:EmitSound(SHAKE_SND, 60, math.random(95, 105), 0.8)
	timer.Simple(0.6, function()
		if IsValid(self) and self.Shaking and IsValid(owner) then owner:EmitSound(SHAKE_SND, 60, math.random(105, 115), 0.8) end
	end)
end

function SWEP:CanSpray()
	local owner = self:GetOwner()
	return IsValid(owner) and owner:Alive() and self:GetPaint() > 0 and owner:KeyDown(IN_ATTACK)
end

-- ---------------------------------------------------------------- spray sound (plays until you stop)
function SWEP:StartSprayLoop()
	self:StopSprayLoop()
	self.SprayLoop = CreateSound(self, SPRAY_SND)
	self.SprayLoop:PlayEx(SPRAY_VOL, 100)
	self.SprayLoopAt = CurTime()
	if cvSprayDebug:GetBool() then print("[zspray] spray sound started at " .. string.format("%.2f", CurTime())) end
end

function SWEP:StopSprayLoop()
	if self.SprayLoop then self.SprayLoop:Stop() self.SprayLoop = nil end
	self.SprayGapUntil = nil
end

-- called while spraying. The sound is minutes long, so this only does something after a very long spray:
-- the old copy is stopped just before it ends and a new one is started a moment later.
function SWEP:SprayLoopThink()
	local now = CurTime()
	if self.SprayGapUntil then
		if now >= self.SprayGapUntil then self:StartSprayLoop() end
		return
	end
	if not self.SprayLoop then self:StartSprayLoop() return end
	if now - (self.SprayLoopAt or now) >= SPRAY_LEN - 0.4 then
		self.SprayLoop:Stop()
		self.SprayLoop = nil
		self.SprayGapUntil = now + 0.15
	end
end

function SWEP:PrimaryAttack()
	if CLIENT or self:GetSpraying() or self:Busy() or not self:CanSpray() then return end
	self:SetSpraying(true)
	self:VMAnim("startsh")
	self:StartSprayLoop()
	self.NextDot = CurTime()
end

function SWEP:StopSpray(silent)
	if not self:GetSpraying() then return end
	self:SetSpraying(false)
	self:StopSprayLoop()
	if not silent then
		self:VMAnim("stopsh")
		self.BusyUntil = CurTime() + SEQ_TIME.stopsh
	end
end

function SWEP:SecondaryAttack() end -- the rag works while RMB is held (WipeThink)

function SWEP:StopWipe(silent)
	if self.WipeLoop then self.WipeLoop:Stop() end
	self:SetWiping(false)
	if silent then
		self.WipeStage = nil
		self:SetRagOut(false)
	end
end

if SERVER then
	-- rag: out -> hand to the wall -> rubbing -> hand back -> rag away
	function SWEP:WipeThink()
		local owner = self:GetOwner()
		local rmb = owner:KeyDown(IN_ATTACK2)
		local now = CurTime()
		local stage = self.WipeStage

		if stage == nil then
			if rmb and not self:GetSpraying() and (self.BusyUntil or 0) <= now and not self.Discarding then
				self:SetRagOut(true)
				self:VMAnim("rag_out")
				self.WipeStage, self.WipeT = "out", now + SEQ_TIME.rag_out
			end
			return
		end
		if stage == "out" and now >= self.WipeT then
			if rmb then
				self:VMAnim("wipe_in")
				self.WipeStage, self.WipeT = "in", now + SEQ_TIME.wipe_in
			else
				self:VMAnim("rag_in")
				self.WipeStage, self.WipeT = "away", now + SEQ_TIME.rag_in
			end
		elseif stage == "in" and now >= self.WipeT then
			self:VMAnim("wipe")
			self:SetWiping(true)
			self.WipeStage = "loop"
		elseif stage == "loop" then
			if not rmb then
				self:StopWipe()
				self:VMAnim("wipe_out")
				self.WipeStage, self.WipeT = "back", now + SEQ_TIME.wipe_out
				return
			end
			if self.AnimEnd and now >= self.AnimEnd then self:VMAnim("wipe") end -- keep looping
			if (self.NextWipe or 0) > now then return end
			self.NextWipe = now + WIPE_DELAY

			local start, aim = ZSPRAY_WS.AimRay(owner, WIPE_RANGE)
			local tr = util.TraceLine({start = start, endpos = start + aim, filter = owner, mask = MASK_SOLID_BRUSHONLY})
			local rubbing = tr.Hit and not tr.HitSky
			if rubbing then
				-- the hand moves in circles around the aim point
				local ang = tr.HitNormal:Angle()
				local t = now * math.pi * 2 / 0.6
				ZSPRAY_WS.WipeAt(tr.HitPos + ang:Right() * math.cos(t) * 2.5 + ang:Up() * math.sin(t) * 1.5, WIPE_RADIUS)
			end
			self.WipeLoop = self.WipeLoop or CreateSound(self, WIPE_SND)
			if rubbing then
				if not self.WipeLoop:IsPlaying() then self.WipeLoop:PlayEx(0.25, 135) end
			elseif self.WipeLoop:IsPlaying() then
				self.WipeLoop:Stop()
			end
		elseif stage == "back" and now >= self.WipeT then
			self:VMAnim("rag_in")
			self.WipeStage, self.WipeT = "away", now + SEQ_TIME.rag_in
		elseif stage == "away" and now >= self.WipeT then
			self:SetRagOut(false)
			self.WipeStage = nil
			self:VMAnim("idle")
		end
	end

	function SWEP:DiscardEmpty()
		local owner = self:GetOwner()
		if IsValid(owner) then
			ZSPRAY_WS.ThrowCan(owner, self:CanModelPath())
			owner:StripWeapon(self:GetClass())
			if owner.SwitchToDefaultWeapon then owner:SwitchToDefaultWeapon() end
		else
			self:Remove()
		end
	end

	function SWEP:Think()
		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:IsPlayer() then return end
		local now = CurTime()

		if self.Shaking and (self.BusyUntil or 0) <= now then
			self.Shaking = false
			self:SetMixed(1)
		end

		self:WipeThink()

		if self:GetSpraying() then
			if not self:CanSpray() then
				self:StopSpray()
			elseif (self.NextDot or 0) <= now then
				self.NextDot = now + DOT_DELAY
				self:SprayTick(owner)
			end
		end

		-- back to the idle loop after one-shot animations
		if not self:GetSpraying() and self.WipeStage == nil and self.AnimSeq ~= "idle" and (self.AnimEnd or 0) <= now then
			self:VMAnim("idle")
		end
	end

	function SWEP:SprayTick(owner)
		self:SprayLoopThink() -- the mp3 does not loop by itself

		local start, aim = ZSPRAY_WS.AimRay(owner, RANGE)
		local tr = util.TraceLine({start = start, endpos = start + aim, filter = owner, mask = MASK_SHOT})

		self:SetPaint(math.max(self:GetPaint() - PAINT_PER_DOT, 0))
		local mixed = self:GetMixed()
		self:SetMixed(math.max(mixed - MIX_DRAIN * DOT_DELAY, 0))

		-- badly mixed paint sputters: some dots are lost and the stroke breaks up
		local skip = mixed < MIX_LOW and math.random() < (MIX_LOW - mixed) / MIX_LOW * 0.75
		if skip then self.PaintState.last = nil end

		if not skip and tr.Hit and not tr.HitSky then
			local col = self:GetRGB()
			local victim = tr.Entity
			if IsValid(victim) and (victim:IsPlayer() or victim:IsNPC()) then
				ZSPRAY_WS.PaintPerson(owner, self, victim, tr, col)
			else
				self.PaintState.owner = owner -- for the paint size setting
				ZSPRAY_WS.PaintSurface(self.PaintState, tr, col, tr.Fraction * RANGE, DOT_DELAY)
			end
		end

		if self:GetPaint() <= 0 then
			self:StopSpray()
			self:EmitSound(SHAKE_SND, 55, 120, 0.5)
			self.Discarding = true
			timer.Simple(0.6, function() if IsValid(self) then self:DiscardEmpty() end end)
		end
	end
end

-- ---------------------------------------------------------------- colour picker
if PICKER then
	if SERVER then
		util.AddNetworkString("zspray_ws_setcolor")
		net.Receive("zspray_ws_setcolor", function(_, ply)
			if (ply.zspray_ws_colorT or 0) > CurTime() then return end
			ply.zspray_ws_colorT = CurTime() + 0.05
			local r, g, b = net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)
			local wep = ply:GetActiveWeapon()
			if IsValid(wep) and wep:GetClass() == "weapon_zspray" then wep:SetPaintColor(Vector(r, g, b)) end
		end)
	else
		local frame

		local function openPicker(wep)
			if IsValid(frame) then frame:Remove() end
			frame = vgui.Create("DFrame")
			frame:SetTitle("Spray paint colour")
			frame:SetSize(300, 300)
			frame:Center()
			frame:MakePopup()

			local mixer = vgui.Create("DColorMixer", frame)
			mixer:Dock(FILL)
			mixer:SetPalette(true)
			mixer:SetAlphaBar(false)
			mixer:SetWangs(true)
			mixer:SetColor(wep:GetRGB())

			local pending
			function mixer:ValueChanged(col) pending = col end
			function frame:Think()
				if pending and (self.nextSend or 0) < CurTime() then
					self.nextSend = CurTime() + 0.1
					net.Start("zspray_ws_setcolor")
					net.WriteUInt(math.floor(pending.r), 8)
					net.WriteUInt(math.floor(pending.g), 8)
					net.WriteUInt(math.floor(pending.b), 8)
					net.SendToServer()
					pending = nil
				end
			end
		end

		-- the context menu key opens the picker while holding this can (works in any gamemode)
		hook.Add("PlayerBindPress", "zspray_ws_picker", function(ply, bind, pressed)
			if not pressed or not string.find(bind, "+menu_context", 1, true) then return end
			local wep = ply:GetActiveWeapon()
			if not IsValid(wep) or wep:GetClass() ~= "weapon_zspray" then return end
			openPicker(wep)
			return true
		end)
	end
end

if SERVER then return end

-- ---------------------------------------------------------------- client: view model, world model, mist, HUD
local vmCV = {
	forward = CreateClientConVar("zspray_vm_forward", "-11.5", true, false, "Spray can view model: forward offset"),
	right   = CreateClientConVar("zspray_vm_right",   "0",     true, false, "Spray can view model: right offset"),
	up      = CreateClientConVar("zspray_vm_up",      "5.5",   true, false, "Spray can view model: up offset"),
	pitch   = CreateClientConVar("zspray_vm_pitch",   "0",     true, false, "Spray can view model: pitch"),
	yaw     = CreateClientConVar("zspray_vm_yaw",     "0",     true, false, "Spray can view model: yaw"),
	roll    = CreateClientConVar("zspray_vm_roll",    "0",     true, false, "Spray can view model: roll"),
}

function SWEP:GetViewModelPosition(pos, ang)
	pos = pos + ang:Forward() * vmCV.forward:GetFloat() + ang:Right() * vmCV.right:GetFloat() + ang:Up() * vmCV.up:GetFloat()
	ang = Angle(ang.p, ang.y, ang.r)
	ang:RotateAroundAxis(ang:Up(), vmCV.yaw:GetFloat())
	ang:RotateAroundAxis(ang:Right(), vmCV.pitch:GetFloat())
	ang:RotateAroundAxis(ang:Forward(), vmCV.roll:GetFloat())
	return pos, ang
end

local RAG_BONES = {"rag", "rag_tail"}

function SWEP:PreDrawViewModel(vm)
	vm:SetSkin(self:GetCanModel() - 1) -- the three can wraps
	ZSPRAY_WS.PaintModel(vm, self:GetRGB())
	local out = self:GetRagOut()
	for _, name in ipairs(RAG_BONES) do
		local b = vm:LookupBone(name)
		if b then vm:ManipulateBoneScale(b, out and Vector(1, 1, 1) or Vector(0, 0, 0)) end
	end
end

-- the view model is shared with other weapons: undo the changes
function SWEP:PostDrawViewModel(vm)
	vm:SetSkin(0)
	vm:SetSubMaterial()
	for _, name in ipairs(RAG_BONES) do
		local b = vm:LookupBone(name)
		if b then vm:ManipulateBoneScale(b, Vector(1, 1, 1)) end
	end
end

function SWEP:GetCanMdl()
	local path = self:CanModelPath()
	if not IsValid(self.CanMdl) then
		self.CanMdl = ClientsideModel(path, RENDERGROUP_OPAQUE)
		if not IsValid(self.CanMdl) then return end
		self.CanMdl:SetNoDraw(true)
	elseif self.CanMdl:GetModel() ~= path then
		self.CanMdl:SetModel(path)
	end
	return self.CanMdl
end

function SWEP:DrawWorldModel()
	local mdl = self:GetCanMdl()
	if not IsValid(mdl) then self:DrawModel() return end
	local owner = self:GetOwner()
	local pos, ang = self:GetPos(), self:GetAngles()
	if IsValid(owner) then
		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = bone and owner:GetBoneMatrix(bone)
		if m then pos, ang = LocalToWorld(self.WMPos, self.WMAng, m:GetTranslation(), m:GetAngles()) end
	end
	mdl:SetPos(pos)
	mdl:SetAngles(ang)
	mdl:SetupBones()
	ZSPRAY_WS.PaintModel(mdl, self:GetRGB())
	mdl:DrawModel()
end

local emitter

function SWEP:NozzlePos()
	local owner = self:GetOwner()
	if owner == LocalPlayer() and not owner:ShouldDrawLocalPlayer() then
		local vm = owner:GetViewModel()
		local b = IsValid(vm) and vm:LookupBone("spray")
		local m = b and vm:GetBoneMatrix(b)
		if m then return LocalToWorld(NOZZLE_BONE, angle_zero, m:GetTranslation(), m:GetAngles()) end
	elseif IsValid(self.CanMdl) then
		return self.CanMdl:LocalToWorld(NOZZLE_PROP)
	end
end

function SWEP:Think()
	if not self:GetSpraying() then return end
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	if (self.NextParticle or 0) > CurTime() then return end
	self.NextParticle = CurTime() + 0.02

	local start, aim = ZSPRAY_WS.AimRay(owner, RANGE)
	local tr = util.TraceLine({start = start, endpos = start + aim, filter = owner})
	local pos = self:NozzlePos() or (start + aim:GetNormalized() * 12)
	local dir = (tr.HitPos - pos):GetNormalized()

	if not emitter or not emitter:IsValid() then emitter = ParticleEmitter(pos) end
	emitter:SetPos(pos)
	local col = self:GetRGB()
	local p = emitter:Add("particle/particle_smokegrenade", pos)
	if p then
		p:SetVelocity(dir * math.Rand(250, 350) + owner:GetVelocity() + VectorRand() * 10)
		p:SetDieTime(math.Rand(0.25, 0.4))
		p:SetStartAlpha(120)
		p:SetEndAlpha(0)
		p:SetStartSize(0.5)
		p:SetEndSize(math.Rand(5, 9))
		p:SetRoll(math.Rand(0, 360))
		p:SetColor(col.r, col.g, col.b)
		p:SetAirResistance(300)
		p:SetCollide(true)
	end
end

function SWEP:DrawHUD()
	local col = self:GetRGB()
	local w, h = 120, 8
	local x, y = ScrW() - w - 40, ScrH() - 60
	draw.RoundedBox(2, x, y, w, h, Color(0, 0, 0, 120))
	draw.RoundedBox(2, x + 1, y + 1, (w - 2) * self:GetPaint() / PAINT_MAX, h - 2, Color(col.r, col.g, col.b, 220))
	local hint
	if self:GetMixed() < MIX_LOW and self:GetPaint() > 0 then hint = "R - shake" end
	if PICKER then hint = (hint and hint .. "   " or "") .. "C - colour" end
	if hint then
		draw.SimpleText(hint, "DermaDefault", x + w, y - 4, Color(255, 255, 255, 150), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	end
end

