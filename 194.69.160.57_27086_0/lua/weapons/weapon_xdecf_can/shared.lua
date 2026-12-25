-- oink.industries
-- lua source: lua/weapons/weapon_xdecf_can/shared.lua
local AMOUNT = 200
local RISE, SMOKE_COL = Vector(0, 0, 2), Color(255, 255, 255)
local OFS_MODEL, OFS_HUD, OFS_STEAM = Vector(5, -2.5, -2.5), Vector(8, -2.5, -4), Vector(5, -3.25, -5.5)
local ANG_MODEL, ANG_HUD = Angle(170, 300, 0), Angle(180, 270, 0)

SWEP.PrintName		= "#xdecf.E7"
SWEP.Author 		= "LemonCola3424"
SWEP.ViewModelFOV	= 54
SWEP.ViewModelFlip	= false
SWEP.ViewModel		= "models/weapons/c_xdenopistol.mdl"
SWEP.WorldModel		= "models/nita/ph_resortmadness/can02.mdl"
SWEP.Spawnable		= false
SWEP.Weight					= 0
SWEP.AutoSwitchTo			= false
SWEP.AutoSwitchFrom			= false
SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "None"
SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "None"
if CLIENT then
	SWEP.Slot				= -1
	SWEP.SlotPos			= 0
	SWEP.DrawAmmo			= false
	SWEP.DrawCrosshair		= false
	SWEP.UseHands           = true
	SWEP.SwayScale			= 2
	SWEP.BobScale			= 2
	SWEP.CModel 			= nil
	SWEP.DrinkLerp 			= 0
	SWEP.InitDelay 			= 0
	function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha) end
	function SWEP:ViewModelDrawn(vm) local now, hotv, skn = CurTime(), self:GetHot(), self:GetSkin() if not IsValid(vm) or self.InitDelay > now then return end
		self.Particles = self.Particles or {}
		if not IsValid(self.CModel) then
			self.CModel = ClientsideModel(self:GetOpened() and "models/nita/ph_resortmadness/can02_open.mdl" or "models/nita/ph_resortmadness/can02.mdl", RENDERGROUP_OPAQUE)
			self.CModel:Spawn()
			local bone = vm:LookupBone("ValveBiped.Bip01_R_Hand") if not bone then return end
			local matrix = vm:GetBoneMatrix(bone) if not matrix then return end
			self.CModel:SetParent(vm) self.CModel:SetNoDraw(true) self.CModel:SetSkin(skn)
		else
			local bone = vm:LookupBone("ValveBiped.Bip01_R_Hand") if not bone then return end
			local matrix = vm:GetBoneMatrix(bone) if not matrix then return end
			local mpos, mang = matrix:GetTranslation(), matrix:GetAngles()
			local NPos, NAng = LocalToWorld(OFS_MODEL, ANG_MODEL, mpos, mang)
			self.CModel:SetPos(NPos) self.CModel:SetAngles(NAng) self.CModel:DrawModel()
			if self.CModel:GetSkin() ~= skn then self.CModel:SetSkin(skn) end
			cam.Start2D()
				NPos, NAng = LocalToWorld(OFS_HUD, ANG_HUD, mpos, mang)
				local pp = NPos:ToScreen()
				pp.x = math.Round(pp.x)  pp.y = math.Round(pp.y)
				draw.SimpleTextOutlined(self:GetAmount().."ml", "xdecf_Font3", pp.x - 32, pp.y - 144 - 24, Color(255, 255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 255))
				surface.SetDrawColor(0, 0, 0, 192)
				surface.SetMaterial(xdecf_mats["coffee"]) xdecf_Circle(pp.x - 72, pp.y - 144 - 24, 25, 12)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.SetMaterial(xdecf_mats["coffee"]) xdecf_Circle(pp.x - 72, pp.y - 144 - 24, 24, 100, self:GetAmount()/AMOUNT)
				draw.SimpleTextOutlined(math.Round(hotv, 1).."℃", "xdecf_Font3", pp.x - 32, pp.y - 144 + 24, Color(255, 255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 255))
				surface.SetDrawColor(0, 0, 0, 192)
				surface.SetMaterial(xdecf_mats["meter"]) xdecf_Circle(pp.x - 72, pp.y - 144 + 24, 25, 12)
				surface.SetDrawColor(255, 255, 255, 255)
				surface.SetMaterial(xdecf_mats["meter"]) xdecf_Circle(pp.x - 72, pp.y - 144 + 24, 24, 100, hotv/100)
			cam.End2D()
			render.SetMaterial(xdecf_mats["smoke"])
			NPos, NAng = LocalToWorld(OFS_STEAM, ANG_MODEL, mpos, mang)
			if hotv >= 40 and self:GetOpened() then local hot = math.Clamp(hotv/100 - 0.25, 0, 1)
				if not isnumber(self.NextEmit) or self.NextEmit <= now then self.NextEmit = now + 0.02 + 0.1*(1 - hot)
					local dt, sz = math.Rand(0.5, 1.5), math.Rand(1, 3)
					table.insert(self.Particles, { dt, sz, now + dt, NPos + VectorRand():GetNormalized()/2, 1 })
				end
			end
			local ft = FrameTime()
			for n = #self.Particles, 1, -1 do local v = self.Particles[n]
				if v[3] <= now then table.remove(self.Particles, n) else
					local dt = math.Clamp((v[3] - now)/v[1], 0, 1)
					local d = VectorRand()
					d:Normalize()
					d:Add(RISE)
					d:Mul(ft*v[5])
					v[4]:Add(d)
					SMOKE_COL.a = 64*dt*v[5]
					render.DrawSprite(v[4], v[2]*(0.25 + 0.75*dt), v[2]*(0.25 + 0.75*dt), SMOKE_COL)
				end
			end
		end
	end
	function SWEP:GetViewModelPosition(EyePos, EyeAng)
		self.DrinkLerp = Lerp(0.1, self.DrinkLerp, math.Clamp(1 - self:GetAmount()/AMOUNT, 0, 1)*AMOUNT)
		local per = self.DrinkLerp/AMOUNT
		local px, py, pz = 5 - 12*per, -27, -5
		local ax, ay, az = 40*per, 90, -20 - 30*per
		local mul = math.Clamp((self:GetAim() - CurTime())/0.3, 0, 1)
		if self:GetDrink() then mul = 1 - mul end
		EyeAng:RotateAroundAxis(EyeAng:Right(), ax*mul + EyeAng.pitch/2*(1 - mul))
		EyeAng:RotateAroundAxis(EyeAng:Up(), ay*mul)
		EyeAng:RotateAroundAxis(EyeAng:Forward(), az*mul)
		local own = self:GetOwner()
		local vel = (IsValid(own) and own:WorldToLocal(own:GetVelocity() + own:GetPos())/200 or vector_origin)
		EyePos = EyePos + px*EyeAng:Right()*mul
		EyePos = EyePos + py*EyeAng:Forward()*mul
		EyePos = EyePos + pz*EyeAng:Up()*mul + Vector(0, 0, -math.min(5, vel:Length()))
		if IsValid(own) then
			EyePos = EyePos - own:GetForward()*math.Clamp(vel.x, -5, 5) + own:GetRight()*math.Clamp(vel.y, -5, 5)
		end
		return EyePos, EyeAng
	end
	function SWEP:DrawWorldModel() end
else
	SWEP.NextDrink 			= 0
	SWEP.NextHot 			= 0
	SWEP.DrinkSnd 			= nil
	SWEP.Dummy 				= nil
end

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Amount")
	self:NetworkVar("Float", 0, "Aim")
	self:NetworkVar("Float", 1, "Hot")
	self:NetworkVar("Bool", 0, "Drink")
	self:NetworkVar("Bool", 1, "Opened")
	self:NetworkVarNotify("Drink", function(_, name, old, new)
		if old == new then return end
		self:SetAim(CurTime() + 0.3)
		self:SetNextPrimaryFire(CurTime() + 0.3)
		if not new and self.DrinkSnd then
			self.DrinkSnd:Stop() self.DrinkSnd = nil
			local own = self:GetOwner() if IsValid(own) then own:EmitSound("xdecf.DrinkFinish")
				own:ViewPunch(Angle(math.Rand(0.5, 1.5), 0, math.Rand(-0.25, 0.25)))
			end
		end
		self:SetHoldType(new and "camera" or "slam")
	end)
	self:NetworkVarNotify("Amount", function(_, name, old, new)
		if old == new then return end
		if new <= 0 and self.DrinkSnd then self.DrinkSnd:FadeOut(0.5) end
		if IsValid(self.Dummy) then self.Dummy:SetAmount(new) end
	end)
	self:NetworkVarNotify("Opened", function(_, name, old, new)
		if old == new then return end
		if IsValid(self.CModel) then self.CModel:SetupBones()
			self.CModel:SetModel("models/nita/ph_resortmadness/can02_open.mdl")
		end
		if IsValid(self.Dummy) then self.Dummy:SetOpened(new) end
	end)
	self:NetworkVarNotify("Hot", function(_, name, old, new)
		if old == new then return end
		if IsValid(self.Dummy) then self.Dummy:SetHot(new) end
	end)
end
function SWEP:Initialize() self:SetHoldType("slam") if CLIENT then self.InitDelay = CurTime() + 0.1 end end
function SWEP:Deploy() local own = self:GetOwner()
	if SERVER and (not IsValid(own) or not own:IsPlayer()) then self:Remove() return end self:SetHoldType("slam")
	self:SendWeaponAnim(ACT_VM_DRAW) //self:SetHot( 100 ) self:SetAmount( AMOUNT ) self:SetOpened( false )
	return true
end
function SWEP:GetCoffee() return true end
function SWEP:PrimaryAttack() local own = self:GetOwner()
	if SERVER and own:KeyDown(IN_ATTACK) and not self:GetDrink() then
		if not self:GetOpened() then
			self:SetOpened(true) own:EmitSound("xdecf.CanOpen")
			self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
			xdecf_DoGesture(own, ACT_HL2MP_GESTURE_RANGE_ATTACK_PISTOL)
			self:SetNextPrimaryFire(CurTime() + 0.6)
		else
			self:SetDrink(true)
		end
	end
end
function SWEP:SecondaryAttack()
	if not self:GetDrink() and self:GetAim() <= CurTime() then self:Holster() end
end
function SWEP:Reload() local own = self:GetOwner()
	if CLIENT or self:GetDrink() or self:GetAim() > CurTime() or self:GetNextPrimaryFire() > CurTime() then return end
	if self:GetAmount() <= 0 then
		self:SendWeaponAnim(ACT_VM_DRYFIRE)
		xdecf_DoGesture(own, ACT_HL2MP_GESTURE_RANGE_ATTACK_PISTOL)
		self:SetNextPrimaryFire(CurTime() + 0.3)
	else
		if not self:GetOpened() then
			self:SetOpened(true) own:EmitSound("xdecf.CanOpen")
			self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
			xdecf_DoGesture(own, ACT_HL2MP_GESTURE_RANGE_ATTACK_PISTOL)
			self:SetNextPrimaryFire(CurTime() + 0.6)
		else
			self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
			xdecf_DoGesture(own, ACT_HL2MP_GESTURE_RANGE_ATTACK_KNIFE)
			local pos = (own:GetShootPos() + own:EyeAngles():Right()*5 + own:EyeAngles():Forward()*5)
			own:EmitSound("ambient/water/water_spray1.wav", 70, math.random(95, 105), 0.75, CHAN_ITEM)
			local liq = ents.Create("sent_xdecf_liquid")
			liq:SetPos(pos) liq:SetAngles(VectorRand():Angle())
			liq:SetOwner(own) liq:Spawn() liq:Activate()
			liq:GetPhysicsObject():SetVelocity(own:EyeAngles():Forward()*math.random(400, 512) + VectorRand():GetNormalized()*math.random(16, 48))
			SafeRemoveEntityDelayed(liq, 2) liq:SetPhysicsAttacker(own)
			liq:SetAmount(self:GetAmount() > 40 and 40 or self:GetAmount()) liq:SetHot(self:GetHot())
			self:SetAmount(math.max(self:GetAmount() - 40, 0)) liq:SetCoffee(true)
			self:SetNextPrimaryFire(CurTime() + (self:GetAmount() > 0 and 0.15 or 0.6))
		end
	end
end
function SWEP:Think()
	if CLIENT then return true end
	local own, now = self:GetOwner(), CurTime()
	if not IsValid(own) or not own:IsPlayer() then self:Remove() return true end
	if not IsValid(self.Dummy) then self:Holster() return true end
	if self:GetDrink() then
		if not own:KeyDown(IN_ATTACK) and self:GetAim() <= now then self:SetDrink(false)
		elseif self:GetAim() <= now and self.NextDrink <= now and self:GetAmount() > 0 then
			self:SetAmount(math.max(0, self:GetAmount() - 2))
			self.NextDrink = now + 0.05
			if not self.DrinkSnd or not self.DrinkSnd:IsPlaying() then
				self.DrinkSnd = CreateSound(own, "xdecf.Drink2")
				self.DrinkSnd:Play() self.DrinkSnd:ChangeVolume(0, 0) self.DrinkSnd:ChangeVolume(0.5, 1)
			end
			if self:GetHot() >= 80 and math.random(1, 22 - (math.ceil(self:GetHot()) - 80)) == 1 then
				local dmg = DamageInfo()
				dmg:SetDamage(30)
				dmg:SetDamageType(DMG_BURN)
				dmg:SetDamagePosition(own:EyePos())
				dmg:SetDamageForce(Vector(0, 0, -128))
				dmg:SetAttacker(self)
				dmg:SetInflictor(self)
				own:TakeDamageInfo(dmg)
			else
				if own:Health() < own:GetMaxHealth() and math.random(1, 6) == 1 then
					own:SetHealth(math.min(own:GetMaxHealth(), own:Health() + 1))
				end
				if own:Armor() < own:GetMaxArmor() and math.random(1, 6) == 1 then
					own:SetArmor(math.min(own:GetMaxArmor(), own:Armor() + 2))
				end
			end
			if self:GetAmount() > 0 and own:Alive() then
				local bst = own:GetNWFloat("XDECF_Boost")  if bst < now then bst = now end
				own:SetNWFloat("XDECF_Boost", math.min(now + 600, bst + 1 + self:GetHot()/100))
				xdecf_BoostChanged()
				own:ViewPunch(Angle(0, 0, math.Rand(-0.25, 0.25)))
			end
		end
	end
	if self.NextHot <= now then self.NextHot = now + 1
		if own:IsOnFire() then
			self:SetHot(math.Clamp(self:GetHot() + math.Rand(2, 6), 20, 100))
		elseif self:GetHot() > 20 then
			self:SetHot(math.max(20, self:GetHot() - own:WaterLevel() - (self:GetAmount() > 0 and math.Rand(0, 3) or 5)*(1 - math.Clamp(self:GetAmount()/AMOUNT, 0, 0.8))))
		end
	end
	if self:GetAmount() > 0 and self:GetHot() >= 90 and not self:GetOpened() and math.random(1, 128) == 1 then
		self.Dummy:Explode()
	end
	return true
end
function SWEP:Holster(alt)
	self:Drop(alt)
	return true
end
function SWEP:Drop(alt)
	local own = self:GetOwner() if not IsValid(own) then own = alt end
	if CLIENT or (not IsValid(own) or not own:IsPlayer()) or self.Dropped then return end
	self.Dropped = true
	if IsValid(self.Dummy) and not self.Dummy.SVBoom then
		local tr = util.TraceHull({
			start = own:EyePos(),
			endpos = own:EyePos() + own:EyeAngles():Forward()*64,
			filter = { self, own },
			mask = MASK_SHOT_HULL,
			mins = Vector(-5, -4, -1),
			maxs = Vector(5, 4, 7)
		})
		if util.IsInWorld(tr.HitPos) then
			local ent = ents.Create("sent_xdecf_can")
			ent:SetPos(tr.HitPos + Vector(0, 0, 3))
			ent:SetAngles(Angle(0, own:EyeAngles().yaw - 90, 0))
			ent:Spawn() ent:Activate()
			ent:SetAmount(self:GetAmount())
			ent:SetOpened(self:GetOpened())
			ent:SetHot(self:GetHot())
			ent:SetSkin(IsValid(self.Dummy) and self.Dummy:GetSkin() or self:GetSkin())
			ent:SetCreator(own) own:AddCount("sents", ent)
			hook.Run("PlayerSpawnedSENT", own, ent)
			undo.Create(self.PrintName)
			undo.AddEntity(ent)
			undo.SetPlayer(own)
			undo.Finish()
		end
	end
	self:Remove()
end
function SWEP:OnRemove()
	if IsValid(self.Dummy) then self.Dummy:Remove() end
	if self.DrinkSnd then self.DrinkSnd:Stop() self.DrinkSnd = nil end
	if IsValid(self.CModel) then self.CModel:Remove() end
end

