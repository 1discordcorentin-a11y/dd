-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_taser.lua
-- Taser (guards; anybody who picks one up can use it, user 2026-12-26). Left click on a player within taserRange: he cannot move for JailBreak:StunTime(guard) seconds.
-- Recharges in JailBreak:TaserRecharge(guard) seconds (electrician class: faster). Models: "realrbn's Tazer" Workshop addon (578333531).
AddCSLuaFile()

SWEP.PrintName = "Taser"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.JBLayFlat = true -- on the floor: JailBreak:PlaceFrozen (police/sv_police.lua)

SWEP.ViewModel = "models/weapons/cg_ocrp2/v_taser.mdl" -- old style view model, arms included
SWEP.WorldModel = "models/weapons/cg_ocrp2/w_taser.mdl"
SWEP.UseHands = false
SWEP.ViewModelFOV = 70

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType("revolver")
end

function SWEP:Reload() end
function SWEP:SecondaryAttack() end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local cfg = JailBreak.PoliceConfig
	self:SetNextPrimaryFire(CurTime() + JailBreak:TaserRecharge(owner))

	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	owner:SetAnimation(PLAYER_ATTACK1)
	self:EmitSound("AlyxEMP.Discharge")

	owner:LagCompensation(true)
	local tr = util.TraceLine({
		start = owner:GetShootPos(),
		endpos = owner:GetShootPos() + owner:GetAimVector() * cfg.taserRange,
		filter = owner,
		mask = MASK_SHOT,
	})
	owner:LagCompensation(false)

	-- Electric arc (entities/effects/jb_taser_bolt). The shooter draws his own (prediction), the server sends it to the others.
	local ply = JailBreak:PlayerOf(tr.Entity) -- also the ragdoll of a player already on the floor
	local hitPlayer = ply ~= nil and ply:Alive()
	if IsFirstTimePredicted() then
		local fx = EffectData()
		fx:SetStart(owner:GetShootPos())
		fx:SetOrigin(tr.HitPos)
		fx:SetNormal(tr.HitNormal)
		fx:SetEntity(self)
		fx:SetMagnitude(hitPlayer and 1 or 0)
		util.Effect("jb_taser_bolt", fx)
	end

	if CLIENT then return end
	if hitPlayer and not JailBreak:StaffImmune(ply) then -- staff at work: no effect, no message
		if JailBreak:Stun(ply, owner) then
			hook.Run("JailBreak:PlayerTased", ply, owner) -- quests
			ply:EmitSound("ambient/energy/zap" .. math.random(1, 3) .. ".wav")
		else
			JailBreak:Notify(owner, "Trop tôt : il vient d'être tasé", NOTIFY_ERROR)
		end
	end
end

