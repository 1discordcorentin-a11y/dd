-- oink.industries
-- lua source: lua/weapons/weapon_zspray_rag.lua
-- Spray Rag
-- A separate item: hold LMB to rub ALL spray paint (and drips) off walls and props.
-- Paint is handled by lua/autorun/zspray_ws_core.lua (ZSPRAY_WS.EraseAt).
AddCSLuaFile()

SWEP.PrintName = "Spray Rag"
SWEP.Author = "renchdedsex"
SWEP.Purpose = "Rub spray paint off walls and props."
SWEP.Instructions = "LMB (hold): rub the paint off"
SWEP.Category = "Spray Paint"
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModel = "models/weapons/z_city/c_spraypaint.mdl"
-- The newspaper is only the invisible physical body of the rag lying on the ground (it needs a model with physics).
-- What you see is the real rag mesh, drawn by SWEP:DrawWorldModel below.
SWEP.WorldModel = "models/props_junk/garbage_newspaper001a.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.HoldType = "normal"
SWEP.Slot = 5
SWEP.SlotPos = 4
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
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local ERASE_RANGE = 60 -- how far the rag reaches
local ERASE_RADIUS = 9 -- size of the rubbed spot
local ERASE_DELAY = 0.08
local WIPE_SND = "physics/cardboard/cardboard_box_scrape_smooth_loop1.wav"
local RAG_BONES = {"rag", "rag_tail"}

-- sequences of the arms model and how long they play
local SEQ_TIME = {draw = 0.75, idle = 2, wipe_in = 0.25, wipe = 0.6, wipe_out = 0.3, rag_out = 0.5, rag_in = 0.5}

if CLIENT then
	SWEP.WepSelectIcon = Material("entities/weapon_zspray_rag.png")
	SWEP.IconOverride = "entities/weapon_zspray_rag.png"
	SWEP.BounceWeaponIcon = false

	function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
		local size = math.min(wide, tall)
		surface.SetDrawColor(255, 255, 255, alpha)
		surface.SetMaterial(self.WepSelectIcon)
		surface.DrawTexturedRect(x + (wide - size) / 2, y + (tall - size) / 2, size, size)
	end
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	-- the engine would cast the shadow of the invisible newspaper (a dark square with a black blob of the rag)
	self:DrawShadow(false)
end

-- ---------------------------------------------------------------- view model animation (server)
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

function SWEP:StopWipe()
	if self.WipeLoop then self.WipeLoop:Stop() end
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	if SERVER then
		self.Stage = nil
		self:VMAnim("rag_out")
		self.BusyUntil = CurTime() + SEQ_TIME.rag_out
		self:EmitSound("physics/flesh/flesh_impact_bullet" .. math.random(1, 2) .. ".wav", 45, 140, 0.15)
	end
	return true
end

function SWEP:Holster()
	if SERVER then
		self:StopWipe()
		self.Stage = nil
	end
	return true
end

function SWEP:OnDrop()
	self:StopWipe()
	self.Stage = nil
end

function SWEP:OnRemove()
	if self.WipeLoop then self.WipeLoop:Stop() end
	if CLIENT and IsValid(self.RagCS) then self.RagCS:Remove() end -- the hidden copy of the model used as world model
end

function SWEP:PrimaryAttack() end -- everything happens in Think while LMB is held
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if SERVER then
	-- one rubbing step: erase the paint around the aim point, make the scraping sound
	function SWEP:EraseTick(owner)
		local start, aim = ZSPRAY_WS.AimRay(owner, ERASE_RANGE)
		local tr = util.TraceLine({start = start, endpos = start + aim, filter = owner, mask = MASK_SHOT})
		local rubbing = tr.Hit and not tr.HitSky
		if rubbing then
			-- the hand moves in circles around the aim point
			local ang = tr.HitNormal:Angle()
			local t = CurTime() * math.pi * 2 / 0.6
			ZSPRAY_WS.EraseAt(tr.HitPos + ang:Right() * math.cos(t) * 2.5 + ang:Up() * math.sin(t) * 1.5, ERASE_RADIUS)
		end
		self.WipeLoop = self.WipeLoop or CreateSound(self, WIPE_SND)
		if rubbing then
			if not self.WipeLoop:IsPlaying() then self.WipeLoop:PlayEx(0.25, 135) end
		elseif self.WipeLoop:IsPlaying() then
			self.WipeLoop:Stop()
		end
	end

	-- idle -> hand to the wall -> rubbing -> hand back -> idle
	function SWEP:Think()
		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:IsPlayer() then return end
		local now = CurTime()
		local lmb = owner:Alive() and owner:KeyDown(IN_ATTACK)
		local stage = self.Stage

		if stage == nil then
			if lmb and (self.BusyUntil or 0) <= now then
				self:VMAnim("wipe_in")
				self.Stage, self.StageT = "in", now + SEQ_TIME.wipe_in
			elseif self.AnimSeq ~= "idle" and (self.AnimEnd or 0) <= now then
				self:VMAnim("idle")
			end
		elseif stage == "in" then
			if now >= self.StageT then
				if lmb then
					self:VMAnim("wipe")
					self.Stage = "loop"
				else
					self:VMAnim("wipe_out")
					self.Stage, self.StageT = "back", now + SEQ_TIME.wipe_out
				end
			end
		elseif stage == "loop" then
			if not lmb then
				self:StopWipe()
				self:VMAnim("wipe_out")
				self.Stage, self.StageT = "back", now + SEQ_TIME.wipe_out
				return
			end
			if (self.AnimEnd or 0) <= now then self:VMAnim("wipe") end -- keep looping
			if (self.NextWipe or 0) <= now then
				self.NextWipe = now + ERASE_DELAY
				self:EraseTick(owner)
			end
		elseif stage == "back" and now >= self.StageT then
			self.Stage = nil
			self:VMAnim("idle")
		end
	end
	return
end

-- ---------------------------------------------------------------- client: view model, world model
-- same placement as the spray can (tunable with the zspray_vm_* console variables)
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

-- the view model also holds a can: hide it (every can part uses a ".../graffiti-swep/..." material).
function SWEP:PreDrawViewModel(vm)
	vm:SetSkin(0)
	for i, m in ipairs(vm:GetMaterials()) do
		if string.find(m, "graffiti-swep", 1, true) then vm:SetSubMaterial(i - 1, "engine/occlusionproxy") end
	end
	for _, name in ipairs(RAG_BONES) do
		local b = vm:LookupBone(name)
		if b then vm:ManipulateBoneScale(b, Vector(1, 1, 1)) end
	end
end

function SWEP:PostDrawViewModel(vm)
	vm:SetSubMaterial()
end

-- The right arm (it holds the can in the animations) must not be visible: the rag stays in the left hand.
-- The visible arm is the player's separate "hands" model. Shrinking its bones does not work (vertices shared
-- between two bones get stretched into thin shards), so instead the part of the screen on the right of a
-- cut line is clipped away while the hands are drawn. The cut line follows the animation: every frame it is
-- placed between the left hand and the right hand, so the rag hand is never cut when it moves to the middle.
-- The rag itself is part of the view model, so it is not affected.
--   zspray_rag_clip         1 = cut the right hand away, 0 = off
--   zspray_rag_clip_offset  units: moves the cut line to the right (+) or left (-). Raise it if the rag hand
--                           still gets cut, lower it if a piece of the right hand still shows.
--   zspray_rag_clip_split   0..1: where the line sits between the left hand (0) and the right hand (1)
--   zspray_rag_clip_flip    1 = keep the right side instead of the left one (if the wrong hand disappears)
local clipCV = {
	enable = CreateClientConVar("zspray_rag_clip",        "1",   true, false, "Rag: cut away the right hand"),
	offset = CreateClientConVar("zspray_rag_clip_offset", "0",   true, false, "Rag: cut line offset to the right"),
	split  = CreateClientConVar("zspray_rag_clip_split",  "0.6", true, false, "Rag: cut line position between left hand (0) and right hand (1)"),
	flip   = CreateClientConVar("zspray_rag_clip_flip",   "0",   true, false, "Rag: keep the right side instead of the left one"),
}
local clipped, clipPrev = false, false

-- distance (along the view's right axis) of the cut line, or nil if the hand bones cannot be read
local function HandSplit(hands, right)
	local bl, br = hands:LookupBone("ValveBiped.Bip01_L_Hand"), hands:LookupBone("ValveBiped.Bip01_R_Hand")
	if not bl or not br then return end
	local ml, mr = hands:GetBoneMatrix(bl), hands:GetBoneMatrix(br)
	if not ml or not mr then return end
	local dl, dr = right:Dot(ml:GetTranslation()), right:Dot(mr:GetTranslation())
	return Lerp(clipCV.split:GetFloat(), dl, dr)
end

hook.Add("PreDrawPlayerHands", "zspray_rag_clip_right_hand", function(hands, vm, ply, wep)
	if not (IsValid(wep) and wep:GetClass() == "weapon_zspray_rag") or not clipCV.enable:GetBool() then return end
	local right = EyeAngles():Right()
	local normal = clipCV.flip:GetBool() and right or -right -- the side the normal points to stays visible
	-- cut line = plane right:Dot(p) == line; fall back to the screen centre if the bones are not available
	local line = (HandSplit(hands, right) or right:Dot(EyePos())) + clipCV.offset:GetFloat()
	clipPrev = render.EnableClipping(true)
	render.PushCustomClipPlane(normal, normal:Dot(right * line))
	clipped = true
end)

hook.Add("PostDrawPlayerHands", "zspray_rag_clip_right_hand", function()
	if not clipped then return end
	render.PopCustomClipPlane()
	render.EnableClipping(clipPrev)
	clipped = false
end)

-- nothing in the hand in third person; the rag is only drawn when it lies on the ground
if CLIENT then
	-- The rag mesh lives inside the arms model (models/weapons/z_city/c_spraypaint.mdl, bone "rag"). A hidden
	-- copy of that model is drawn in place of the newspaper: the can parts are made invisible, the animation is
	-- frozen on a frame where the rag is in the hand, and the copy is moved so the rag lies flat on the ground.
	local RAG_CENTER = Vector(2.07, -2.01, 0.05) -- centre of the rag mesh, in the space of the "rag" bone
	local RAG_HALF_THICK = 1.3 -- half of the rag's thickness once it lies flat
	-- lays the rag down: the thin side of the mesh (its Y axis) points up
	local LAY = Matrix({{1, 0, 0, 0}, {0, 0, -1, 0}, {0, 1, 0, 0}, {0, 0, 0, 1}})
	local CENTER_OFFSET = Matrix()
	CENTER_OFFSET:SetTranslation(-RAG_CENTER)
	local LAY_CENTERED = LAY * CENTER_OFFSET

	local function GetRagModel(self)
		local cs = self.RagCS
		if IsValid(cs) then return cs end
		if self.RagCSFailed then return end

		cs = ClientsideModel(self.ViewModel)
		if not IsValid(cs) then self.RagCSFailed = true return end
		cs:SetNoDraw(true)
		cs:DrawShadow(false) -- otherwise the engine projects hard black copies of the rag onto the ground
		cs:SetPos(vector_origin)
		cs:SetAngles(angle_zero)
		for i, m in ipairs(cs:GetMaterials()) do
			if string.find(m, "graffiti-swep", 1, true) then cs:SetSubMaterial(i - 1, "engine/occlusionproxy") end
		end

		-- freeze the animation at the end of "rag_out" (the rag is in the hand)
		local seq = cs:LookupSequence("rag_out")
		if seq and seq >= 0 then cs:SetSequence(seq) end
		cs:SetCycle(0.99)
		cs:SetPlaybackRate(0)
		for _, name in ipairs(RAG_BONES) do
			local b = cs:LookupBone(name)
			if b then cs:ManipulateBoneScale(b, Vector(1, 1, 1)) end
		end

		-- where the rag bone is in that pose (the copy sits at the origin, so this is in model space)
		local bone = cs:LookupBone("rag")
		cs:SetupBones()
		local pose = bone and cs:GetBoneMatrix(bone)
		if not pose then
			cs:Remove()
			self.RagCSFailed = true
			return
		end
		self.RagPoseInv = pose:GetInverse()
		self.RagCS = cs
		return cs
	end

	function SWEP:DrawWorldModel()
		if IsValid(self:GetOwner()) then return end
		local cs = GetRagModel(self)
		if not cs or not self.RagPoseInv then self:DrawModel() return end -- could not build it: the old model

		-- the rag lies on the bottom of the (invisible) physical body
		local c, mins = self:OBBCenter(), self:OBBMins()
		local world = Matrix()
		world:SetTranslation(self:LocalToWorld(Vector(c.x, c.y, mins.z + RAG_HALF_THICK + 0.1)))
		world:SetAngles(self:GetAngles())

		-- (copy transform) * (bone pose) = (weapon transform) * (lay down and centre): solve for the copy transform
		local place = world * LAY_CENTERED * self.RagPoseInv
		cs:SetPos(place:GetTranslation())
		cs:SetAngles(place:GetAngles())

		-- The origin of the copy is far from the rag (it is shifted so the rag lands in the right place) and can end
		-- up inside the floor, where the engine lighting is black. So the lighting is taken at the weapon instead.
		local l = render.GetLightColor(self:GetPos() + Vector(0, 0, RAG_HALF_THICK + 3))
		local r, g, b = math.min(l.x, 1.5), math.min(l.y, 1.5), math.min(l.z, 1.5)
		render.SuppressEngineLighting(true)
		render.ResetModelLighting(r * 0.65, g * 0.65, b * 0.65)
		render.SetModelLighting(BOX_TOP, r, g, b)
		cs:DrawModel()
		render.SuppressEngineLighting(false)
	end

else
	function SWEP:DrawWorldModel() end
end

