-- oink.industries
-- lua source: addons/scp_radio/lua/weapons/weapon_scpradio_jammer.lua
if SERVER then AddCSLuaFile() end

local model = "models/lockdown/radio_jammer/jammer.mdl"

SWEP.Base = "weapon_base"
SWEP.PrintName = "Brouilleur radio"
SWEP.Author = "LockDown"
SWEP.Category = "SCP - Radio"
SWEP.Instructions = "Clic gauche : activer ou couper le brouillage.\nLe brouilleur doit être tenu en main."
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Slot = 5
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.ViewModel = "models/weapons/c_slam.mdl"
SWEP.WorldModel = model
SWEP.ViewModelFOV = 65
SWEP.UseHands = true
SWEP.HoldType = "slam"

-- Synchronise la position de l'interrupteur et le voyant du dispositif.
function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "JammerActive")
end

-- Initialise la posture de manipulation.
function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

-- Sort le dispositif, éteint jusqu'à activation volontaire.
function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	self:SetNextPrimaryFire(CurTime() + 0.5)
	return true
end

-- Bascule le brouillage côté serveur.
function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
	if CLIENT then return end
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() or owner:GetActiveWeapon() ~= self then return end
	if not SCPR or not SCPR.SetJammerEnabled then return end
	local enabled = not self:GetJammerActive()
	SCPR.SetJammerEnabled(self, enabled)
	self:EmitSound(enabled and "buttons/button17.wav" or "buttons/button19.wav", 60, 100)
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

-- Coupe l'émission dès que le dispositif n'est plus utilisé.
function SWEP:StopJammer()
	if SERVER and SCPR and SCPR.SetJammerEnabled then SCPR.SetJammerEnabled(self, false) end
end

function SWEP:Holster()
	self:StopJammer()
	if CLIENT then self:RestoreViewModel() end
	return true
end

function SWEP:OnDrop()
	self:StopJammer()
	if CLIENT then self:RestoreViewModel() end
end

function SWEP:OnRemove()
	self:StopJammer()
	if CLIENT then
		self:RestoreViewModel()
		if IsValid(self.JammerViewModel) then self.JammerViewModel:Remove() end
		if IsValid(self.JammerWorldModel) then self.JammerWorldModel:Remove() end
	end
end

function SWEP:ShouldDropOnDie()
	return false
end

if CLIENT then
	-- Seuls les os des objets SLAM sont réduits ; les os des bras et des mains restent intacts.
	local hiddenBones = { "Detonator", "Slam_base", "Slam_panel" }
	local hiddenScale = Vector(0.001, 0.001, 0.001)
	local viewScale = 0.78
	local worldPos, worldAng = Vector(3, -2.5, -1), Angle(-123.9, 6.8, 5.2)

	-- Masque la géométrie du SLAM avant le dessin, y compris ses écritures dans le tampon de profondeur.
	function SWEP:PreDrawViewModel(vm)
		if not IsValid(vm) then return end
		if self.JammerHiddenVM == vm and self.JammerOriginalScales then return end
		self:RestoreViewModel()
		self.JammerHiddenVM = vm
		self.JammerOriginalScales = {}
		for _, name in ipairs(hiddenBones) do
			local bone = vm:LookupBone(name)
			if bone then
				self.JammerOriginalScales[bone] = vm:GetManipulateBoneScale(bone)
				vm:ManipulateBoneScale(bone, hiddenScale)
			end
		end
		vm:InvalidateBoneCache()
		vm:SetupBones()
	end

	-- Dessine le brouilleur après les mains, avec la base au niveau de la paume droite.
	local function DrawJammerViewModel(self, vm)
		if not IsValid(vm) then return end
		local bone = vm:LookupBone("ValveBiped.Bip01_R_Hand")
		local matrix = bone and vm:GetBoneMatrix(bone)
		if not matrix then return end
		if not IsValid(self.JammerViewModel) then
			self.JammerViewModel = ClientsideModel(model, RENDER_GROUP_VIEW_MODEL_OPAQUE)
			if not IsValid(self.JammerViewModel) then return end
			self.JammerViewModel:SetNoDraw(true)
		end
		-- Avance l'écran vers l'œil et laisse le bas du boîtier au niveau de la prise.
		local ang = vm:GetAngles()
		local pos = matrix:GetTranslation() - ang:Forward() * 1.6 - ang:Right() * 2.3 + ang:Up() * 0.4
		ang:RotateAroundAxis(ang:Up(), 180)
		ang:RotateAroundAxis(ang:Right(), -12)
		local device = self.JammerViewModel
		if math.abs(device:GetModelScale() - viewScale) > 0.001 then device:SetModelScale(viewScale, 0) end
		device:SetPos(pos)
		device:SetAngles(ang)
		device:SetSkin(self:GetJammerActive() and 1 or 0)
		device:SetupBones()
		device:DrawModel()
	end

	-- L'ancien callback dessinait avant les mains. Le rendu se fait désormais dans PostDrawViewModel.
	function SWEP:ViewModelDrawn() end

	-- Restaure les os du viewmodel partagé après le rendu ou lors de l'interruption.
	function SWEP:RestoreViewModel()
		local vm = self.JammerHiddenVM
		if IsValid(vm) then
			if self.JammerOriginalScales then
				for bone, scale in pairs(self.JammerOriginalScales) do
					vm:ManipulateBoneScale(bone, scale)
				end
				vm:InvalidateBoneCache()
			end
			-- Nettoyage d'un ancien masquage par matériau lors d'un rafraîchissement Lua.
			if self.JammerOriginalMaterials then
				for i = 0, 2 do
					if vm:GetSubMaterial(i) == "!scpr_jammer_hidden" then vm:SetSubMaterial(i, self.JammerOriginalMaterials[i]) end
				end
			end
		end
		self.JammerHiddenVM = nil
		self.JammerOriginalScales = nil
		self.JammerOriginalMaterials = nil
	end

	function SWEP:PostDrawViewModel(vm)
		DrawJammerViewModel(self, vm)
		self:RestoreViewModel()
	end

	-- Aligne le modèle monde sur la main du porteur, ou sur le sol s'il est lâché.
	function SWEP:DrawWorldModel(flags)
		local owner = self:GetOwner()
		if not IsValid(owner) then self:DrawModel(flags) return end
		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local matrix = bone and owner:GetBoneMatrix(bone)
		if not matrix then self:DrawModel(flags) return end
		if not IsValid(self.JammerWorldModel) then
			self.JammerWorldModel = ClientsideModel(model, RENDERGROUP_OPAQUE)
			if not IsValid(self.JammerWorldModel) then return end
			self.JammerWorldModel:SetNoDraw(true)
		end
		local pos, ang = LocalToWorld(worldPos, worldAng, matrix:GetTranslation(), matrix:GetAngles())
		ang:RotateAroundAxis(ang:Up(), -90)
		local device = self.JammerWorldModel
		device:SetPos(pos)
		device:SetAngles(ang)
		device:SetSkin(self:GetJammerActive() and 1 or 0)
		device:SetupBones()
		device:DrawModel(flags)
	end
end

