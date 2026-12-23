-- oink.industries
-- lua source: addons/ld_intranet/lua/weapons/weapon_ld_intranet.lua
AddCSLuaFile()

--[[
SWEP tablette A.R.O.S. — ouvre LD_Intranet au clic.
Prop lt_c/tech/tablet_civ (skin 6) via SCK, mains c_grenade masquees (comme scp_keycards).
]]

SWEP.PrintName = "Tablette A.R.O.S."
SWEP.Category = "LockDown"
SWEP.Author = "LockDown"
SWEP.Instructions = "Clic gauche: ouvrir / fermer l'intranet"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.AdminSpawnable = true

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

SWEP.Slot = 1
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Weight = 2
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.HoldType = "slam"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.WorldModel = "models/weapons/w_grenade.mdl"
SWEP.ShowViewModel = false
SWEP.ShowWorldModel = false

SWEP.LD_Intranet = true
SWEP.TabletSkin = 6

local TABLET_MDL = "models/lt_c/tech/tablet_civ.mdl"
local TABLET_SKIN = 6

-- Pose FP : tablette face joueur, posee sur la main
SWEP.VElements = {
	["tablet"] = {
		type = "Model",
		model = TABLET_MDL,
		bone = "ValveBiped.Bip01_R_Hand",
		rel = "",
		pos = Vector(2.960, 6.020, -3.200),
		angle = Angle(63.950, -478.300, -246.599),
		size = Vector(0.850, 0.850, 0.850),
		color = Color(255, 255, 255, 255),
		surpresslightning = false,
		material = "",
		skin = TABLET_SKIN,
		bodygroup = {},
	},
}

SWEP.WElements = {
	["tablet"] = {
		type = "Model",
		model = TABLET_MDL,
		bone = "ValveBiped.Bip01_R_Hand",
		rel = "",
		pos = Vector(4.500, 5.960, -1.500),
		angle = Angle(469.950, -7.700, 378.051),
		size = Vector(0.850, 0.850, 0.850),
		color = Color(255, 255, 255, 255),
		surpresslightning = false,
		material = "",
		skin = TABLET_SKIN,
		bodygroup = {},
	},
}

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

local function useCooldown()
	local cfg = LD_Intranet and LD_Intranet.Config
	return (cfg and cfg.UseCooldown) or 0.5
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

--[[
Applique le skin tablette sur le SWEP et les modeles SCK.
]]
function SWEP:ApplyTabletSkin()
	local skin = self.TabletSkin or TABLET_SKIN
	self:SetSkin(skin)

	if self.VElements and self.VElements["tablet"] then
		self.VElements["tablet"].skin = skin
		local ent = self.VElements["tablet"].modelEnt
		if IsValid(ent) then ent:SetSkin(skin) end
	end
	if self.WElements and self.WElements["tablet"] then
		self.WElements["tablet"].skin = skin
		local ent = self.WElements["tablet"].modelEnt
		if IsValid(ent) then ent:SetSkin(skin) end
	end
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	-- Le worldmodel grenade est remplace par la tablette SCK.
	self:DrawShadow(false)

	if CLIENT then
		self:DestroyShadow()
		self.VElements = tableFullCopy(self.VElements)
		self.WElements = tableFullCopy(self.WElements)
		self.ViewModelBoneMods = tableFullCopy(self.ViewModelBoneMods)
		util.PrecacheModel(TABLET_MDL)
		if self.VElements then
			for _, v in pairs(self.VElements) do
				if istable(v) then v._ldsckIsView = true end
			end
		end
		if self.WElements then
			for _, v in pairs(self.WElements) do
				if istable(v) then v._ldsckIsView = false end
			end
		end
		self:CreateModels(self.VElements, true)
		self:CreateModels(self.WElements, false)
		self:ApplyTabletSkin()
	else
		self:ApplyTabletSkin()
	end
end

--[[
Coupe l'anim idle grenade (rate 0). Pas de SetCycle chaque frame (decroche au move).
@param vm Entity
]]
function SWEP:FreezeViewModel(vm)
	if not CLIENT or not IsValid(vm) then return end
	if vm:GetPlaybackRate() ~= 0 then
		vm:SetPlaybackRate(0)
	end
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	self:SendWeaponAnim(ACT_VM_IDLE)
	self:ApplyTabletSkin()
	if CLIENT then
		local owner = self:GetOwner()
		local vm = IsValid(owner) and owner:GetViewModel() or NULL
		if IsValid(vm) then
			vm:SetCycle(0)
			self:FreezeViewModel(vm)
		end
		if self.UpdateBonePositions then
			self:UpdateBonePositions(vm)
		end
	end
	return true
end

function SWEP:Holster(nextWep)
	if CLIENT then
		-- Les callbacks des tablettes distantes ne doivent pas fermer l'UI locale.
		if self:GetOwner() == LocalPlayer() and LD_Intranet and LD_Intranet.Close then
			LD_Intranet.Close()
		end
		if IsValid(nextWep) and not nextWep.LD_Intranet then
			local owner = self:GetOwner()
			local vm = IsValid(owner) and owner:GetViewModel() or NULL
			if IsValid(vm) then
				vm:SetPlaybackRate(1)
				self:ResetBonePositions(vm)
			end
		end
	end
	return true
end

function SWEP:OnRemove()
	if CLIENT then
		-- GetOwner peut deja etre NULL lors de la suppression : le Think local
		-- ferme aussi l'UI si le joueur ne tient plus sa tablette.
		if self:GetOwner() == LocalPlayer() and LD_Intranet and LD_Intranet.Close then
			LD_Intranet.Close()
		end
		local owner = self:GetOwner()
		local vm = IsValid(owner) and owner:GetViewModel() or NULL
		if IsValid(vm) then
			vm:SetPlaybackRate(1)
			self:ResetBonePositions(vm)
		end
		if self.RemoveModels then
			self:RemoveModels(self.VElements)
			self:RemoveModels(self.WElements)
		end
	end
end

function SWEP:PreDrawViewModel(vm)
	if not IsValid(vm) then return end
	self:FreezeViewModel(vm)
	if self.UpdateBonePositions then
		self:UpdateBonePositions(vm)
	end
end

function SWEP:ShouldDropOnDie()
	return false
end

--[[
Ouvre / ferme l'intranet (client, 1re prediction).
]]
function SWEP:PrimaryAttack()
	local cd = useCooldown()
	self:SetNextPrimaryFire(CurTime() + cd)
	self:SetNextSecondaryFire(CurTime() + cd)

	if not CLIENT then return end
	if not IsFirstTimePredicted() then return end
	if not LD_Intranet or not LD_Intranet.Open then return end
	LD_Intranet.Open()
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if SERVER then
	hook.Add("canDropWeapon", "LD_Intranet.NoDrop", function(_, weapon)
		if IsValid(weapon) and weapon.LD_Intranet then
			return false
		end
	end)

	hook.Add("onDarkRPWeaponDropped", "LD_Intranet.DropModel", function(_, ent, weapon)
		if not IsValid(ent) or not IsValid(weapon) then return end
		if not weapon.LD_Intranet then return end
		ent:SetModel(TABLET_MDL)
		ent:SetSkin(weapon.TabletSkin or TABLET_SKIN)
	end)
end

--------------------------------------------------------------------
-- SWEP Construction Kit (Clavus) — adapte de scp_keycards
--------------------------------------------------------------------
if CLIENT then
	-- Purge hook FP obsolete (lua_refresh laisse l'ancien callback vivant)
	hook.Remove("PostDrawViewModel", "LD_Intranet.TabletFP")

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

	--[[
	Cree les ClientsideModel SCK. Pas de SetParent (evite le stutter).
	@param tab table
	@param isView boolean render group viewmodel vs monde
	]]
	function SWEP:CreateModels(tab, isView)
		if not tab then return end
		local group = isView and RENDER_GROUP_VIEW_MODEL_OPAQUE or RENDER_GROUP_OPAQUE_ENTITY
		for _, v in pairs(tab) do
			if v.type == "Model" and v.model and v.model ~= ""
				and (not IsValid(v.modelEnt) or v.createdModel ~= v.model)
				and string.find(v.model, ".mdl") and file.Exists(v.model, "GAME") then
				if IsValid(v.modelEnt) then
					v.modelEnt:Remove()
					v.modelEnt = nil
				end
				v.modelEnt = ClientsideModel(v.model, group)
				if IsValid(v.modelEnt) then
					v.modelEnt:SetNoDraw(true)
					v.modelEnt:DrawShadow(false)
					v.modelEnt:DestroyShadow()
					v.createdModel = v.model
					if v.skin ~= nil then
						v.modelEnt:SetSkin(v.skin)
					end
				else
					v.modelEnt = nil
				end
			end
		end
	end

	function SWEP:RemoveModels(tab)
		if not tab then return end
		for _, v in pairs(tab) do
			if istable(v) and IsValid(v.modelEnt) then
				v.modelEnt:Remove()
				v.modelEnt = nil
			end
		end
	end

	local function drawModelElement(swep, v, pos, ang)
		local model = v.modelEnt
		if v.type ~= "Model" then return end
		if not IsValid(model) then
			if swep.CreateModels then
				swep:CreateModels({ tablet = v }, v._ldsckIsView == true)
			end
			model = v.modelEnt
			if not IsValid(model) then return end
		end

		local drawAng = Angle(ang.p, ang.y, ang.r)
		model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z)
		drawAng:RotateAroundAxis(drawAng:Up(), v.angle.y)
		drawAng:RotateAroundAxis(drawAng:Right(), v.angle.p)
		drawAng:RotateAroundAxis(drawAng:Forward(), v.angle.r)
		model:SetAngles(drawAng)

		local sx, sy, sz = v.size.x, v.size.y, v.size.z
		-- Scale uniforme: SetModelScale (plus stable que EnableMatrix)
		if sx == sy and sy == sz then
			if model:GetModelScale() ~= sx then
				model:DisableMatrix("RenderMultiply")
				model:SetModelScale(sx, 0)
			end
		else
			if not v._scaleMat or v._sx ~= sx or v._sy ~= sy or v._sz ~= sz then
				v._scaleMat = Matrix()
				v._scaleMat:Scale(Vector(sx, sy, sz))
				v._sx, v._sy, v._sz = sx, sy, sz
			end
			model:EnableMatrix("RenderMultiply", v._scaleMat)
		end

		local skin = swep.TabletSkin or TABLET_SKIN
		if model:GetSkin() ~= skin then
			model:SetSkin(skin)
		end

		model:DrawModel()
	end

	--[[
	Draw FP dans ViewModelDrawn (= meme camera que la VM).
	PostDrawViewModel etait hors cam VM → OK a l'arret, clignote au move.
	]]
	function SWEP:ViewModelDrawn(vm)
		if not self.VElements then return end
		if not IsValid(vm) then return end

		local fn = FrameNumber()
		if self._ldTabletVMFrame == fn then return end
		self._ldTabletVMFrame = fn

		vm:SetupBones()

		if not self.vRenderOrder then
			self.vRenderOrder = {}
			for k, v in pairs(self.VElements) do
				if v.type == "Model" then
					v._ldsckIsView = true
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

	function SWEP:DrawWorldModel(_flags)
		if not self.WElements then return end

		local owner = self:GetOwner()
		-- Le rendu SCK est independant de PrePlayerDraw : respecter le masquage du porteur.
		if self:GetNoDraw() then return end
		if IsValid(owner) then
			if owner:GetNoDraw() or owner:GetColor().a == 0 then return end
			if owner:IsPlayer() then
				local job = owner:Team()
				if (job == TEAM_IA or job == TEAM_SCP079) and owner:GetNWBool("LD_SiteAI.Hidden") then return end
				if job == TEAM_SCP079 and LD_SCP079 and LD_SCP079.IsOffline(owner) then return end
			end
		end
		-- Evite le double-draw V+W en 1st person (stutter / clignote)
		if IsValid(owner) and owner == LocalPlayer() and not owner:ShouldDrawLocalPlayer() then
			return
		end

		if not self.wRenderOrder then
			self.wRenderOrder = {}
			for k, v in pairs(self.WElements) do
				if v.type == "Model" then
					v._ldsckIsView = false
					table.insert(self.wRenderOrder, 1, k)
				end
			end
		end

		local bone_ent = (IsValid(owner) and owner) or self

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
			if pos then drawModelElement(self, v, pos, ang) end
		end
	end

	function SWEP:UpdateBonePositions(vm)
		if not self.ViewModelBoneMods or not IsValid(vm) or not vm:GetBoneCount() then return end

		for k, v in pairs(self.ViewModelBoneMods) do
			local bone = vm:LookupBone(k)
			if not bone then continue end
			-- Comparaison composante (userdata Vector/Angle ~= toujours true sinon)
			local cs = vm:GetManipulateBoneScale(bone)
			local s = v.scale
			if cs.x ~= s.x or cs.y ~= s.y or cs.z ~= s.z then
				vm:ManipulateBoneScale(bone, Vector(s.x, s.y, s.z))
			end
			local ca = vm:GetManipulateBoneAngles(bone)
			local a = v.angle
			if ca.p ~= a.p or ca.y ~= a.y or ca.r ~= a.r then
				vm:ManipulateBoneAngles(bone, Angle(a.p, a.y, a.r))
			end
			local cp = vm:GetManipulateBonePosition(bone)
			local p = v.pos
			if cp.x ~= p.x or cp.y ~= p.y or cp.z ~= p.z then
				vm:ManipulateBonePosition(bone, Vector(p.x, p.y, p.z))
			end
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

