-- oink.industries
-- lua source: addons/geraltmine/lua/weapons/cms_drill/shared.lua
if CLIENT then
	SWEP.PrintName = "JackHammer" -- For english translate this to Pickaxe
	SWEP.Slot = 1
	SWEP.SlotPos = 5
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false
end

-- sound.Add( {
	-- name = "cms_drilling",
	-- channel = CHAN_AUTO,
	-- volume = 0.3,
	-- level = 75,
	-- pitch = 100,
	-- sound = "physics/metal/metal_box_scrape_rough_loop2.wav"
-- } )

SWEP.Author = "\nCODE: Geralt Of Rivia\nMODEL: Preda"
SWEP.Instructions = "Left Click: Mine Ore" -- For english translate this to Left click to destroy rocks
SWEP.Contact = ""
SWEP.Purpose = ""

SWEP.ViewModelFOV = 55
SWEP.ViewModelFlip = false
SWEP.ViewModel 	= Model( "models/geralts/preda/v_bur.mdl" )
SWEP.WorldModel = Model( "models/geralts/preda/w_bur.mdl" )

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "Mining System"

SWEP.UseHands = true
SWEP.AttackSound = "miningsystem/jackhammer.wav"

SWEP.Primary.DefaultClip = 0;
SWEP.Primary.Automatic = true;
SWEP.Primary.ClipSize = -1;
SWEP.Primary.Damage = 1;
SWEP.Primary.Delay = 0.1;
SWEP.Primary.Ammo = "";

SWEP.Secondary.Automatic = true
SWEP.Secondary.Delay = 0.2;

local COOLING_RATE = 6.6 -- Points de température refroidis par seconde.
local OVERHEAT_DURATION = 5

function SWEP:Initialize()
	self:SetHoldType("crossbow")
	self:SendWeaponAnim(ACT_VM_DRAW);
	self.AttackSoundLooped = CreateSound(self, self.AttackSound)
	self.OverHeatRate = MININGSYSTEM.DrillOverheatRate or 1
end

function SWEP:Deploy()
	if MININGSYSTEM.FunMode then self:EmitSound("miningsystem/fun_mode/lube_it_up.mp3") end
end 

function SWEP:DoHitEffects()
	local trace = self.Owner:GetEyeTraceNoCursor();
		
	if (((trace.Hit or trace.HitWorld) and self.Owner:GetShootPos():Distance(trace.HitPos) <= 80)) then
		local effectdata = EffectData()
		effectdata:SetOrigin( trace.HitPos	)
		util.Effect( "ManhackSparks", effectdata )
	end;
end;

--- Déclenche le blocage de la foreuse à sa température maximale (serveur).
--- @param orgasm number
--- @param chance number
function SWEP:OverHeat(orgasm, chance)
	if not SERVER then return end

	local untilTime = CurTime() + OVERHEAT_DURATION
	self:SetNWFloat("OverheatUntil", untilTime)
	self:SetNextPrimaryFire(untilTime)
	self:SendWeaponAnim(ACT_VM_RELOAD)

	DarkRP.notify(self.Owner, 1, 5, "Votre foreuse est en surchauffe !")
	timer.Simple(0.1, function()
		if not IsValid(self) then return end

		if MININGSYSTEM.FunMode and chance < 40 then
			self:EmitSound("miningsystem/fun_mode/Orgasm"..orgasm..".mp3", 75, 100, 0.8, CHAN_AUTO)
		else
			self:EmitSound("weapons/crossbow/reload1.wav", 75, 100, 1, CHAN_AUTO)
		end
	end)
end

function SWEP:PrimaryAttack()
	local now = CurTime()
	local overheatUntil = self:GetNWFloat("OverheatUntil")
	if now < overheatUntil then
		self:SetNextPrimaryFire(overheatUntil)
		return
	end
	if SERVER and self:GetNWFloat("Overheat") >= 100 then
		return self:OverHeat(math.random(1,6), math.random(0,100))
	end

	if CLIENT then
		self.Attacking = true
	end
	self:SetNextPrimaryFire(now + self.Primary.Delay);
	self:DoHitEffects()
	if CLIENT then 
		if self.Attacking == true and self.AttackSoundLooped:IsPlaying() == false then 
			self.AttackSoundLooped:Play()
		end 
	end 	
	if (SERVER) then
		if (self.Owner.LagCompensation) then
			self.Owner:LagCompensation(true);
		end;
		
		local trace = self.Owner:GetEyeTraceNoCursor();
		
		if (self.Owner:GetShootPos():Distance(trace.HitPos) <= 80) then
			if (IsValid(trace.Entity)) then
				self.Owner:FireBullets({
					Spread = Vector(0, 0, 0),
					Damage = 1,
					Tracer = 0,
					Force = 1,
					Num = 1,
					Src = self.Owner:GetShootPos(),
					Dir = self.Owner:GetAimVector()
				});
			end;
		end;
		
		if (self.Owner.LagCompensation) then
			self.Owner:LagCompensation(false);
		end;
	end;
	self.Owner:SetAnimation(PLAYER_ATTACK1);
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

	if SERVER then
		local heat = math.Clamp(self:GetNWFloat("Overheat") + self.OverHeatRate, 0, 100)
		self:SetNWFloat("Overheat", heat)
		self.LastHeatUpdate = now

		if heat >= 100 then
			self:OverHeat(math.random(1,6), math.random(0,100))
		end
	end
end

function SWEP:SecondaryAttack()
end 


if CLIENT then
local outline = Color(0,0,0)
function SWEP:DrawHUD()
	local heat = math.Clamp(self:GetNWFloat("Overheat"), 0, 100)
	local red = (heat/210)^(1/2) * 255
	local grn = (1 - heat/100)^(1/2) * 255
	local col = Color(red, grn, 10)
	local label = CurTime() < self:GetNWFloat("OverheatUntil") and "Surchauffe" or "Température"
	draw.SimpleTextOutlined(label .. " : " .. math.floor(heat) .. " %", "CMS_ItemNameFont", ScrW() * 0.31, ScrH() * 0.97, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM, 1, outline)
end

hook.Add("PostDrawViewModel", "CMS_Drill_PostDrawViewModel", function( vm, ply, weapon )

	if ( weapon.UseHands || !weapon:IsScripted() ) then

		local hands = LocalPlayer():GetHands()
		if ( IsValid( hands ) ) then hands:DrawModel() end

	end

end)
end 

function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local now = CurTime()
	local overheated = now < self:GetNWFloat("OverheatUntil")
	local cooling = overheated or not owner:KeyDown(IN_ATTACK)

	if SERVER then
		local elapsed = now - (self.LastHeatUpdate or now)
		self.LastHeatUpdate = now
		local heat = self:GetNWFloat("Overheat")

		if cooling and heat > 0 then
			self:SetNWFloat("Overheat", math.max(0, heat - COOLING_RATE * elapsed))
		end
	elseif cooling and self.Attacking then
		self.Attacking = false
		self:SendWeaponAnim(ACT_VM_RELOAD)
		self.AttackSoundLooped:Stop()
	end
end

