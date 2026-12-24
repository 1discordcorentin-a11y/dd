-- oink.industries
-- lua source: addons/scp_keycards/lua/weapons/weapon_base_scpkc.lua
AddCSLuaFile()

SWEP.PrintName = "SCP Keycard"
SWEP.Category = "SCP - Keycards"
SWEP.Author = "LockDown"
SWEP.Instructions = "Clic gauche : utiliser la carte. Maintenir le clic droit pour l'inspecter."
SWEP.Spawnable = false
SWEP.AdminOnly = false
SWEP.AdminSpawnable = false

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Weight = 2
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

-- Hands + hidden grenade VM (GuthSCP approach) ; card drawn via SCK
SWEP.HoldType = "normal"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.WorldModel = "models/weapons/wania/w_keycard.mdl"
SWEP.ShowViewModel = false
SWEP.ShowWorldModel = false

local CARD_MDL = "models/weapons/wania/w_keycard.mdl"

-- SWEP Construction Kit
-- Pose premiere personne calibree avec ld_sck.
SWEP.VElements = {
	["keycard"] = {
		type = "Model",
		model = CARD_MDL,
		bone = "ValveBiped.Bip01_R_Finger0",
		rel = "",
		pos = Vector(4.760, -1.420, -1.200),
		angle = Angle(-15.233, 181.280, -99.351),
		size = Vector(0.900, 0.900, 0.900),
		color = Color(255, 255, 255, 255),
		surpresslightning = false,
		material = "",
		skin = 0,
		bodygroup = {},
	},
}

SWEP.WElements = {
	["keycard"] = {
		type = "Model",
		model = CARD_MDL,
		bone = "ValveBiped.Bip01_R_Hand",
		rel = "",
		pos = Vector(5.880, 1.720, -1.340),
		angle = Angle(304.000, -378.699, -258.299),
		size = Vector(0.900, 0.900, 0.900),
		color = Color(255, 255, 255, 255),
		surpresslightning = false,
		material = "",
		skin = 0,
		bodygroup = {},
	},
}

-- Masquer corps + goupille du c_grenade
SWEP.ViewModelBoneMods = {
	["ValveBiped.Grenade_body"] = {
		scale = Vector(0.001, 0.001, 0.001),
		pos = Vector(0, 0, 0),
		angle = Angle(0, 0, 0),
	},
	["ValveBiped.Pin"] = {
		scale = Vector(0.001, 0.001, 0.001),
		pos = Vector(0, 0, 0),
		angle = Angle(0, 0, 0),
	},
	["Pin"] = {
		scale = Vector(0.001, 0.001, 0.001),
		pos = Vector(0, 0, 0),
		angle = Angle(0, 0, 0),
	},
}

SWEP.SCPKC = {
	Skin = 0,
	Level = nil,
	Accred = nil,
	Omni = false,
	Cosmetic = false,
}

-- Champ lu par le PlayerUse façon Guth (rempli dans Initialize / SWEP enfants)
SWEP.GuthSCPLVL = nil

-- Conserve la pose detendue au repos et laisse le gamemode gerer la locomotion.
local cardIdle = {"idle_subtle", "idle_unarmed", "idle_all_01"}
hook.Add("CalcMainActivity", "SCPKC.StandingIdle", function(ply, velocity)
	local weapon = ply:GetActiveWeapon()
	if not IsValid(weapon) or weapon.Base ~= "weapon_base_scpkc" then return end
	if not ply:Alive() or ply:InVehicle() or ply:Crouching() or not ply:OnGround()
		or ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() > 1 then return end
	if velocity:Length2DSqr() > 0.25 then return end
	-- Les identifiants de séquence sont stables tant que le modèle du joueur est le même.
	local model = ply:GetModel()
	local cache = ply._scpkcCardSequences
	if not cache or cache.model ~= model then
		cache = { model = model }
		ply._scpkcCardSequences = cache
	end
	local cached = cache[ACT_MP_STAND_IDLE]
	if cached ~= nil then return ACT_MP_STAND_IDLE, cached end
	for _, name in ipairs(cardIdle) do
		local seq = ply:LookupSequence(name)
		if seq >= 0 then
			cache[ACT_MP_STAND_IDLE] = seq
			return ACT_MP_STAND_IDLE, seq
		end
	end
end)

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "CardSkin")
end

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

function SWEP:GetCardSkinIndex()
	-- SCPKC.Skin is authoritative (per SWEP class). Skin 0 is valid (LVL 0).
	if self.SCPKC and self.SCPKC.Skin ~= nil then
		return self.SCPKC.Skin
	end
	if self.GetCardSkin then
		return self:GetCardSkin()
	end
	return 0
end

function SWEP:ApplyCardSkin()
	local skin = self:GetCardSkinIndex()
	if self.SetCardSkin then
		self:SetCardSkin(skin)
	end
	self:SetSkin(skin)

	if self.VElements and self.VElements["keycard"] then
		self.VElements["keycard"].skin = skin
		self.VElements["keycard"].model = CARD_MDL
		local ent = self.VElements["keycard"].modelEnt
		if IsValid(ent) then ent:SetSkin(skin) end
	end
	if self.WElements and self.WElements["keycard"] then
		self.WElements["keycard"].skin = skin
		self.WElements["keycard"].model = CARD_MDL
		local ent = self.WElements["keycard"].modelEnt
		if IsValid(ent) then ent:SetSkin(skin) end
	end
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	if SERVER then self:SetModel(CARD_MDL) end

	-- Alias Guth (PlayerUse lit GuthSCPLVL — cf. guthscpkeycard)
	local meta = self.SCPKC or {}
	local maxLvl = (SCPKC and SCPKC.Config and SCPKC.Config.MaxLevel) or 6
	if meta.Omni then
		self.GuthSCPLVL = maxLvl
	elseif isnumber(meta.Level) then
		self.GuthSCPLVL = meta.Level
	end

	-- Copy FIRST so we never mutate the shared SWEP class VElements/WElements
	if CLIENT then
		self.VElements = tableFullCopy(self.VElements)
		self.WElements = tableFullCopy(self.WElements)
		self.ViewModelBoneMods = tableFullCopy(self.ViewModelBoneMods)
	end

	self:ApplyCardSkin()

	if CLIENT then
		self:CreateModels(self.VElements)
		self:CreateModels(self.WElements)
		self:ApplyCardSkin()
		self:ApplyVMHide()
	end
end

-- Masque le mesh c_grenade (SCK) — les mains UseHands restent visibles
function SWEP:HideGrenadeVM(vm)
	if not CLIENT or not IsValid(vm) then return end
	if vm:GetMaterial() ~= "Debug/hsv" then
		vm:SetMaterial("Debug/hsv")
	end
	vm:SetRenderMode(RENDERMODE_TRANSALPHA)
	local col = vm:GetColor()
	if col.a ~= 1 then
		vm:SetColor(Color(255, 255, 255, 1))
	end
end

function SWEP:RestoreGrenadeVM(vm)
	if not CLIENT or not IsValid(vm) then return end
	vm:SetMaterial("")
	vm:SetRenderMode(RENDERMODE_NORMAL)
	vm:SetColor(Color(255, 255, 255, 255))
end

function SWEP:ApplyVMHide(vm)
	if not CLIENT then return end
	vm = vm or (IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()) or NULL
	if not IsValid(vm) then return end
	self:HideGrenadeVM(vm)
	if self.UpdateBonePositions then
		self:UpdateBonePositions(vm)
	end
end

-- Joue le geste de presentation en troisieme personne pour tous les joueurs.
-- @return nil
function SWEP:PresentCard()
	if not SERVER then return end
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end
	self:SetNW2Float("SCPKC.PresentAt", CurTime())
end

function SWEP:Deploy()
	self._inspectProgress = 0
	self._inspectBlend = 0
	self._inspectYaw = 0
	self._inspectPitch = 0
	self._swipeStart = nil
	self:SetHoldType(self.HoldType)
	self:PresentCard()
	-- IDLE évite l'anim de tirage de goupille du c_grenade
	self:SendWeaponAnim(ACT_VM_IDLE)
	self:ApplyCardSkin()
	if CLIENT then
		self:ApplyVMHide()
		-- Filet 1–2 frames après le switch (VM parfois pas prêt dans Deploy)
		local wep = self
		timer.Simple(0, function()
			if IsValid(wep) then wep:ApplyVMHide() end
		end)
	end
	return true
end

function SWEP:Holster(nextWep)
	if CLIENT then
		-- Reset seulement si on quitte clairement vers une arme non-keycard.
		-- nextWep nil / autre keycard → garder le hide (évite le flash grenade).
		if IsValid(nextWep) and nextWep.SCPKC == nil then
			local owner = self:GetOwner()
			local vm = IsValid(owner) and owner:GetViewModel() or NULL
			self:RestoreGrenadeVM(vm)
			if IsValid(vm) then self:ResetBonePositions(vm) end
		end
	end
	return true
end

function SWEP:OnRemove()
	if CLIENT then
		local owner = self:GetOwner()
		local vm = IsValid(owner) and owner:GetViewModel() or NULL
		self:RestoreGrenadeVM(vm)
		if IsValid(vm) then self:ResetBonePositions(vm) end
	end
end

-- Avant le draw: hide + bones (corrige le flash au switch rapide)
function SWEP:PreDrawViewModel(vm)
	self:ApplyVMHide(vm)
end

function SWEP:StartCardSwipe()
	if not CLIENT then return end
	self._swipeStart = CurTime()
	self._swipeDur = 0.62
end

-- 0→1→0 pendant le passage (anime la main via GetViewModelPosition)
function SWEP:GetSwipeWave()
	if not CLIENT or not self._swipeStart then return 0 end
	local dur = self._swipeDur or 0.62
	local t = (CurTime() - self._swipeStart) / dur
	if t >= 1 then
		self._swipeStart = nil
		return 0
	end
	if t < 0 then return 0 end
	local reach = math.sin(t * math.pi) ^ 2
	return reach, reach * math.sin(2 * math.pi * t)
end

function SWEP:PrimaryAttack()
	local cd = (SCPKC and SCPKC.Config and SCPKC.Config.UseCooldown) or 0.8
	self:SetNextPrimaryFire(CurTime() + cd)
	self:PresentCard()

	-- Guth: LMB → PlayerUse puis Use (serveur)
	if CLIENT then
		if IsFirstTimePredicted() then self:StartCardSwipe() end
		local ply = LocalPlayer()
		if IsValid(ply) and SCPKC and SCPKC.FindTarget and SCPKC.GetAccessEntity and SCPKC.TriggerAccessFX then
			local dist = (SCPKC.Config and SCPKC.Config.HudDistance) or 120
			local ent = SCPKC.FindTarget(ply, dist, false)
			local access = IsValid(ent) and SCPKC.GetAccessEntity(ent) or nil
			if IsValid(access) then
				SCPKC.TriggerAccessFX(SCPKC.ResolveAccess(ply, access) == true, access, ent)
			end
		end
		return
	end

	local ply = self:GetOwner()
	if not IsValid(ply) then return end

	local ent = ply:GetUseEntity()
	if SCPKC and SCPKC.FindTarget then
		ent = SCPKC.FindTarget(ply, nil, true) or ent
	end
	if SCPKC and SCPKC.ResolveButtonEntity then
		ent = SCPKC.ResolveButtonEntity(ent) or ent
	end
	if not IsValid(ent) then return end

	-- Même chemin que guthscp_keycard_base:PrimaryAttack
	if hook.Run("PlayerUse", ply, ent) == false then return end
	ent:Use(ply, ply)
end

function SWEP:SecondaryAttack()
	-- La pose suit le maintien de IN_ATTACK2 dans GetViewModelPosition.
end

function SWEP:Reload() end

if CLIENT then
	-- Oriente le poignet avec les deltas souris pendant l'inspection locale.
	hook.Remove("InputMouseApply", "SCPKC.InspectMouse")
	local inspectWeapon, viewAngles
	hook.Add("CreateMove", "SCPKC.InspectMouse", function(cmd)
		local ply = LocalPlayer()
		local weapon = IsValid(ply) and ply:GetActiveWeapon()
		if not IsValid(weapon) or weapon.Base ~= "weapon_base_scpkc" or not ply:Alive()
			or not cmd:KeyDown(IN_ATTACK2) or vgui.CursorVisible()
			or ply:GetViewEntity() ~= ply or ply:ShouldDrawLocalPlayer() then
			inspectWeapon, viewAngles = nil, nil
			return
		end
		if inspectWeapon ~= weapon then
			inspectWeapon = weapon
			viewAngles = cmd:GetViewAngles()
		end
		weapon._inspectYaw = math.Clamp((weapon._inspectYaw or 0) + cmd:GetMouseX() * 0.10, -34, 34)
		weapon._inspectPitch = math.Clamp((weapon._inspectPitch or 0) + cmd:GetMouseY() * 0.10, -24, 24)
		cmd:SetViewAngles(viewAngles)
	end)
end

-- Déplace la main (VM entière) — la carte reste collée aux doigts
function SWEP:GetViewModelPosition(pos, ang)
	local owner = self:GetOwner()
	if not CLIENT or not IsValid(owner) then return pos, ang end
	local wave, sweep = self:GetSwipeWave()
	sweep = sweep or 0

	-- Une progression par image, meme si plusieurs passes dessinent le viewmodel.
	local frame = FrameNumber()
	if self._inspectFrame ~= frame then
		local held = owner:KeyDown(IN_ATTACK2)
		self._inspectProgress = math.Approach(self._inspectProgress or 0, held and 1 or 0,
			FrameTime() * (held and 3 or 4))
		if not held and self._inspectProgress == 0 then
			self._inspectYaw, self._inspectPitch = 0, 0
		end
		self._inspectFrame = frame
	end
	local t = self._inspectProgress or 0
	local inspect = t * t * (3 - 2 * t) * (1 - wave)
	self._inspectBlend = inspect
	if wave == 0 then return pos, ang end

	pos = pos + ang:Forward() * (3.8 * wave)
		+ ang:Right() * (1.8 * sweep)
		+ ang:Up() * (0.6 * wave)

	ang = Angle(ang.p, ang.y, ang.r)
	ang:RotateAroundAxis(ang:Right(), -8 * wave)
	ang:RotateAroundAxis(ang:Up(), 6 * sweep)
	ang:RotateAroundAxis(ang:Forward(), 7 * sweep)
	return pos, ang
end

function SWEP:ClearBonePositions()
	if not CLIENT then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local vm = ply:GetViewModel()
	if not IsValid(vm) then return end
	self:ResetBonePositions(vm)
end

if SERVER then
	-- Applique le modele/skin keycard a l'entite droppee (DarkRP /drop)
	hook.Add("onDarkRPWeaponDropped", "SCPKC.DropModel", function(_, ent, weapon)
		if not IsValid(ent) or not IsValid(weapon) then return end
		if not weapon.SCPKC then return end
		ent:SetModel(CARD_MDL)
		ent:SetSkin(weapon:GetCardSkinIndex())
	end)
end

--------------------------------------------------------------------
-- SWEP Construction Kit (Clavus) — adapted from GuthSCP keycard base
--------------------------------------------------------------------
if CLIENT then
	local buildingCardArm
	local posedHands = setmetatable({}, { __mode = "k" })

	-- Oriente un segment et ses descendants selon le poids (0 a 1) de la pose.
	local function pointSegment(ply, bone, from, toward, weight)
		local axis = from:Cross(toward)
		if axis:LengthSqr() < 0.000001 then return end
		local degrees = math.deg(math.acos(math.Clamp(from:GetNormalized():Dot(toward:GetNormalized()), -1, 1))) * weight
		local pivot = Matrix()
		pivot:SetTranslation(ply:GetBoneMatrix(bone):GetTranslation())
		pivot:SetAngles(axis:Angle())
		local turn = Matrix()
		turn:SetAngles(Angle(0, 0, degrees))
		local rotation = pivot * turn * pivot:GetInverse()
		local function rotateBranch(index)
			if ply:GetBoneName(index) ~= "__INVALIDBONE__" and ply:BoneHasFlag(index, BONE_USED_BY_ANYTHING) then
				local matrix = ply:GetBoneMatrix(index)
				if matrix then ply:SetBoneMatrix(index, rotation * matrix) end
			end
			for _, child in ipairs(ply:GetChildBones(index)) do rotateBranch(child) end
		end
		rotateBranch(bone)
	end

	-- Resout la position du coude et du poignet depuis les longueurs du modele.
	local function poseCardArm(ply)
		if buildingCardArm ~= ply then return end
		buildingCardArm = nil
		local weapon = ply:GetActiveWeapon()
		if not IsValid(weapon) or weapon.Base ~= "weapon_base_scpkc" then return end
		-- Retablit progressivement le balancement naturel du bras pendant le sprint.
		local walkSpeed = ply:GetWalkSpeed()
		local runRange = math.max(ply:GetRunSpeed() - walkSpeed, 1)
		local weight = 1 - math.Clamp((ply:GetVelocity():Length2D() - walkSpeed) / runRange, 0, 1)
		local hand = ply:LookupBone("ValveBiped.Bip01_R_Hand")
		if not hand then return end
		if weight == 0 then
			posedHands[ply] = ply:GetBoneMatrix(hand)
			return
		end
		local upper = ply:LookupBone("ValveBiped.Bip01_R_UpperArm")
		local lower = ply:LookupBone("ValveBiped.Bip01_R_Forearm")
		if not upper or not lower then return end
		local u, l, h = ply:GetBoneMatrix(upper), ply:GetBoneMatrix(lower), ply:GetBoneMatrix(hand)
		if not u or not l or not h then return end
		local shoulder, elbow, wrist = u:GetTranslation(), l:GetTranslation(), h:GetTranslation()
		local a, b = shoulder:Distance(elbow), elbow:Distance(wrist)
		if a < 1 or b < 1 then return end
		local age = CurTime() - weapon:GetNW2Float("SCPKC.PresentAt", -10)
		local swipe = math.sin(math.pi * math.Clamp(age / 0.95, 0, 1)) ^ 2
		local facing = Angle(0, ply:GetRenderAngles().y, 0)
		local forward, right, down = facing:Forward(), facing:Right(), Vector(0, 0, -1)
		local offset = (forward * (0.28 + 0.20 * swipe) + down * 0.50 - right * 0.08) * (a + b)
		local dir = offset:GetNormalized()
		local reach = math.Clamp(offset:Length(), math.abs(a - b) + 0.01, a + b - 0.01)
		local along = (a*a - b*b + reach*reach) / (2 * reach)
		local pole = down + right * 0.15
		pole = (pole - dir * pole:Dot(dir)):GetNormalized()
		local targetElbow = dir * along + pole * math.sqrt(math.max(0, a*a - along*along))
		pointSegment(ply, upper, elbow - shoulder, targetElbow, weight)
		elbow = ply:GetBoneMatrix(lower):GetTranslation()
		wrist = ply:GetBoneMatrix(hand):GetTranslation()
		pointSegment(ply, lower, wrist - elbow, shoulder + dir * reach - elbow, weight)
		posedHands[ply] = ply:GetBoneMatrix(hand)
	end

	hook.Remove("DoAnimationEvent", "SCPKC.SoftPresentation")
	hook.Remove("PrePlayerDraw", "SCPKC.SoftPresentation")
	hook.Remove("PostPlayerDraw", "SCPKC.SoftPresentation")
	hook.Remove("PrePlayerDraw", "SCPKC.KeycardFingers")
	local poseVersion = {}
	hook.Add("PrePlayerDraw", "SCPKC.CardArm", function(ply)
		posedHands[ply] = nil
		local weapon = ply:GetActiveWeapon()
		if not IsValid(weapon) or weapon.Base ~= "weapon_base_scpkc" then return end
		if ply._scpkcPoseVersion ~= poseVersion then
			if ply._scpkcArmCallback then ply:RemoveCallback("BuildBonePositions", ply._scpkcArmCallback) end
			ply._scpkcArmCallback = ply:AddCallback("BuildBonePositions", poseCardArm)
			ply._scpkcPoseVersion = poseVersion
		end

		-- Un tracé peut avoir calculé uniquement les os des hitboxes.
		ply:InvalidateBoneCache()
		buildingCardArm = ply
		ply:SetupBones()
		buildingCardArm = nil
	end)

	function SWEP:GetTooltip()
		local meta = self.SCPKC or {}
		if meta.Omni then return "Omni" end
		if meta.Cosmetic then return "Cosmétique" end
		if meta.Accred and SCPKC and SCPKC.AccredById[meta.Accred] then
			return SCPKC.AccredById[meta.Accred].name
		end
		if isnumber(meta.Level) then
			return "LVL " .. meta.Level
		end
		return self.PrintName
	end

	function SWEP:GetBoneOrientation(basetab, tab, ent, bone_override, posedHand)
		local pos, ang
		if tab.rel and tab.rel ~= "" then
			local v = basetab[tab.rel]
			if not v then return end
			pos, ang = self:GetBoneOrientation(basetab, v, ent, nil, posedHand)
			if not pos then return end
			pos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
			ang:RotateAroundAxis(ang:Up(), v.angle.y)
			ang:RotateAroundAxis(ang:Right(), v.angle.p)
			ang:RotateAroundAxis(ang:Forward(), v.angle.r)
		else
			local boneName = bone_override or tab.bone
			if posedHand and boneName == "ValveBiped.Bip01_R_Hand" then
				return posedHand:GetTranslation(), posedHand:GetAngles()
			end
			local bone = ent:LookupBone(boneName)
			if not bone then
				if ent:IsPlayer() and tab.bone == "ValveBiped.Bip01_R_Hand" then
					local attachment = ent:GetAttachment(ent:LookupAttachment("anim_attachment_RH"))
					if attachment then return attachment.Pos, attachment.Ang end
				end
				return
			end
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

	local function drawModelElement(swep, v, pos, ang)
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

		-- Skin 0 is valid — never use `if v.skin` (falsy)
		local skin = swep:GetCardSkinIndex()
		v.skin = skin
		if model:GetSkin() ~= skin then
			model:SetSkin(skin)
		end

		if v.surpresslightning then render.SuppressEngineLighting(true) end
		render.SetColorModulation(v.color.r / 255, v.color.g / 255, v.color.b / 255)
		render.SetBlend(v.color.a / 255)
		model:DrawModel()
		render.SetBlend(1)
		render.SetColorModulation(1, 1, 1)
		if v.surpresslightning then render.SuppressEngineLighting(false) end
	end

	function SWEP:ViewModelDrawn(vm)
		if not self.VElements then return end
		if not IsValid(vm) then
			local owner = self:GetOwner()
			if not IsValid(owner) or not owner:IsPlayer() then return end
			vm = owner:GetViewModel()
		end
		if not IsValid(vm) then return end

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
			if pos then drawModelElement(self, v, pos, ang) end
		end
	end

	function SWEP:DrawWorldModel(flags)
		local owner = self:GetOwner()
		if not IsValid(owner) then
			self:DrawModel(flags)
		elseif not owner:IsPlayer() or self.Base ~= "weapon_base_scpkc" then
			self:DrawHeldCard(owner)
		end
	end

	-- Dessine les éléments SCK avec le poignet de la passe joueur, si disponible.
	-- owner (Entity) porte la carte ; posedHand (VMatrix|nil) contient la pose du poignet.
	function SWEP:DrawHeldCard(owner, posedHand)
		if not self.WElements then return end

		if not self.wRenderOrder then
			self.wRenderOrder = {}
			for k, v in pairs(self.WElements) do
				if v.type == "Model" then
					table.insert(self.wRenderOrder, 1, k)
				end
			end
		end

		for _, name in pairs(self.wRenderOrder) do
			local v = self.WElements[name]
			if not v then self.wRenderOrder = nil break end
			if v.hide then continue end

			local bone = v.bone or "ValveBiped.Bip01_R_Hand"
			local pos, ang = self:GetBoneOrientation(self.WElements, v, owner, bone, posedHand)
			if pos then drawModelElement(self, v, pos, ang) end
		end
	end

	-- L'arme peut être rendue avec la pose de base avant la passe du joueur.
	hook.Add("PostPlayerDraw", "SCPKC.DrawHeldCard", function(ply)
		local posedHand = posedHands[ply]
		posedHands[ply] = nil
		local weapon = ply:GetActiveWeapon()
		if not IsValid(weapon) or weapon.Base ~= "weapon_base_scpkc" or weapon:GetOwner() ~= ply
			or weapon:GetNoDraw() then return end
		weapon:DrawHeldCard(ply, posedHand)
	end)

	function SWEP:UpdateBonePositions(vm)
		if not self.ViewModelBoneMods or not IsValid(vm) or not vm:GetBoneCount() then return end

		-- La carte suit les doigts, descendants du poignet du viewmodel.
		local wrist = vm:LookupBone("ValveBiped.Bip01_R_Hand")
		if wrist then
			local blend = self._inspectBlend or 0
			local rotation = Angle((self._inspectPitch or 0) * blend, (self._inspectYaw or 0) * blend, 0)
			if vm:GetManipulateBoneAngles(wrist) ~= rotation then
				vm:ManipulateBoneAngles(wrist, rotation)
			end
		end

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

