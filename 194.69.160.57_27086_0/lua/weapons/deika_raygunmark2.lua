-- oink.industries
-- lua source: lua/weapons/deika_raygunmark2.lua
SWEP.Category = "Other"
SWEP.PrintName = "Raygun Mk. II"
SWEP.Author = "Me for fixing this thing"
SWEP.Instructions = "Bring me 115"

SWEP.Spawnable = true
SWEP.UseHands = true
SWEP.HoldType = "ar2"
SWEP.Slot = 3

SWEP.ViewModel = "models/weapons/v_bo2_raygunmk2.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true
SWEP.CSMuzzleFlashes = true
SWEP.ViewModelFOV = 60
SWEP.ViewModelFlip = false

SWEP.Primary.ClipSize = 21
SWEP.Primary.DefaultClip = 9999
SWEP.Primary.Automatic = true
SWEP.Primary.Sound = "weapons/raygun2/raygunmk2fire.wav"
SWEP.Primary.Damage = 30
SWEP.Primary.Force = 1
SWEP.Primary.NumShots = 1
SWEP.Primary.Delay = 0.3
SWEP.Primary.Ammo = "ar2"
SWEP.Primary.Spread = 0.009

SWEP.Secondary.Ammo = ""

SWEP.IronSightsPos = Vector(-14.16, -11.506, 1.919)
SWEP.IronSightsAng = Angle(0, 0, 0)

SWEP.WElements = {
	["element_name"] = {
		model = "models/lilrobot/raygunmk2/raygunmk2.mdl",
		bone = "ValveBiped.Bip01_R_Hand",
		pos = Vector(5.697, 1.447, -1.308),
		angle = Angle(-85.336, -154.926, -64.287),
		size = Vector(1.065, 1.065, 1.065),
		color = Color(255, 255, 255, 255)
	}
}

local IRONSIGHT_TIME = 0.25

function SWEP:SetupDataTables()
    self:NetworkVar("Bool", 0, "Ironsights")
end

function SWEP:Initialize()
	self:SetWeaponHoldType(self.HoldType)
	self:SetIronsights(false)

	if CLIENT then
		self:CreateModels(self.WElements)
	end
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    self:SetNextPrimaryFire(CurTime() + 1)
    self:EmitSound("weapons/raygun2/clipin.wav")
    return true
end

function SWEP:Holster()
    return true
end

function SWEP:OnRestore()
    self:SetIronsights(false)
    self.NextSecondaryAttack = 0
end

function SWEP:Think()
    if SERVER and IsValid(self.Owner) and self.Owner:KeyReleased(IN_ATTACK2) then
        self:SetIronsights(false)
    end
end

function SWEP:PrimaryAttack()
    if not self:CanPrimaryAttack() then return end

    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    local shootPos = owner:GetShootPos()
    local aimVector = owner:GetAimVector()

    local trace = util.TraceLine({
        start = shootPos,
        endpos = shootPos + aimVector * 10000,
        filter = owner,
		mask = MASK_SHOT
    })

    owner:ViewPunch(Angle(-0.3, -0.3, 0))

    self:FireBullets({
		Attacker = owner,
		Inflictor = self,
        Num = self.Primary.NumShots,
        Src = shootPos,
        Dir = aimVector,
        Spread = Vector(self.Primary.Spread, self.Primary.Spread, 0),
        Tracer = 1,
        TracerName = "AirboatGunHeavyTracer",
        Force = self.Primary.Force,
        Damage = self.Primary.Damage,
        AmmoType = self.Primary.Ammo
    })

    self:EmitSound(self.Primary.Sound)
    self:TakePrimaryAmmo(1)
    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
    self:SetNextSecondaryFire(CurTime() + self.Primary.Delay)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    owner:MuzzleFlash()
    owner:SetAnimation(PLAYER_ATTACK1)

    local muzzleEffect = EffectData()
    muzzleEffect:SetEntity(self)
    muzzleEffect:SetOrigin(shootPos)
    muzzleEffect:SetNormal(aimVector)
    util.Effect("fo3_muzzle_plasmarifle", muzzleEffect)

	if trace.Hit then
		local hitEffect = EffectData()
		hitEffect:SetOrigin(trace.HitPos)
		hitEffect:SetNormal(trace.HitNormal)
		hitEffect:SetScale(0)
		util.Effect("effect_fo3_plasmahit", hitEffect)
	end
end

function SWEP:Reload()
    if self:Clip1() >= self.Primary.ClipSize or self:Ammo1() <= 0 then return end

    self:DefaultReload(ACT_VM_RELOAD)
    self:EmitSound("weapons/raygun2/reygunreload.wav")
    self:SetIronsights(false)
end

function SWEP:GetViewModelPosition(pos, ang)
    if not self.IronSightsPos then return pos, ang end

    local ironsights = self:GetIronsights()
    if ironsights ~= self.LastIron then
        self.LastIron = ironsights
        self.IronTime = CurTime()

        if ironsights then
            self.SwayScale = 0.3
            self.BobScale = 0.1
        else
            self.SwayScale = 1
            self.BobScale = 1
        end
    end

    local ironTime = self.IronTime or 0
    if not ironsights and ironTime < CurTime() - IRONSIGHT_TIME then
        return pos, ang
    end

    local multiplier = 1
    if ironTime > CurTime() - IRONSIGHT_TIME then
        multiplier = math.Clamp((CurTime() - ironTime) / IRONSIGHT_TIME, 0, 1)
        if not ironsights then
            multiplier = 1 - multiplier
        end
    end

    local offset = self.IronSightsPos
    local angleOffset = self.IronSightsAng

    ang:RotateAroundAxis(ang:Right(), angleOffset.p * multiplier)
    ang:RotateAroundAxis(ang:Up(), angleOffset.y * multiplier)
    ang:RotateAroundAxis(ang:Forward(), angleOffset.r * multiplier)

    pos = pos
        + ang:Right() * offset.x * multiplier
        + ang:Forward() * offset.y * multiplier
        + ang:Up() * offset.z * multiplier

    return pos, ang
end

function SWEP:SecondaryAttack()
    if not self.IronSightsPos then return end
    if (self.NextSecondaryAttack or 0) > CurTime() then return end

    self:SetIronsights(not self:GetIronsights())
    self.NextSecondaryAttack = CurTime() + 0.3
end

if CLIENT then

	function SWEP:CreateModels(tab)
		if not tab then return end
			for k, v in pairs(tab) do
				if not IsValid(v.modelEnt) then
					v.modelEnt = ClientsideModel(v.model, RENDER_GROUP_VIEW_MODEL_OPAQUE)

					if IsValid(v.modelEnt) then
						v.modelEnt:SetPos(self:GetPos())
						v.modelEnt:SetAngles(self:GetAngles())
						v.modelEnt:SetParent(self)
						v.modelEnt:SetNoDraw(true)
					else
						v.modelEnt = nil
					end
				end
			end
		end

	function SWEP:GetBoneOrientation(basetab, tab, ent, bone_override)
		local bone, pos, ang
		bone = ent:LookupBone(bone_override or tab.bone)
		if not bone then return end

		pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)
		local m = ent:GetBoneMatrix(bone)

		if m then pos, ang = m:GetTranslation(), m:GetAngles() end
		return pos, ang
	end

	function SWEP:DrawWorldModel()
		self:DrawModel()
		if not self.WElements then return end
		local bone_ent

		if IsValid(self.Owner) then
			bone_ent = self.Owner
		else
			bone_ent = self
		end

		for k, v in pairs(self.WElements) do
			if not v or v.hide then continue end	
			local pos, ang

			if v.bone then
				pos, ang = self:GetBoneOrientation(self.WElements, v, bone_ent)
			else
				pos, ang = self:GetBoneOrientation(self.WElements, v, bone_ent, "ValveBiped.Bip01_R_Hand")
			end

			if not pos then continue end

			local model = v.modelEnt

			if IsValid(model) then
				model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z)
				ang:RotateAroundAxis(ang:Up(), v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)
				model:SetAngles(ang)

				local matrix = Matrix()
				matrix:Scale(v.size)
				model:EnableMatrix("RenderMultiply", matrix)

				render.SetColorModulation(v.color.r / 255, v.color.g / 255, v.color.b / 255)
				render.SetBlend(v.color.a / 255)
				model:DrawModel()
				render.SetBlend(1)
				render.SetColorModulation(1, 1, 1)
			end
		end
	end
end
