-- oink.industries
-- lua source: addons/ld_scp079_portable/lua/weapons/weapon_ld079_reader.lua
if SERVER then AddCSLuaFile() end
SWEP.Base = "weapon_base"
SWEP.PrintName = "SCP-079 · Lecteur portable"
SWEP.Spawnable = false
SWEP.UseHands = false
SWEP.ViewModelFlip = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/ld079/reader.mdl"
SWEP.WorldModel = SWEP.ViewModel
SWEP.ViewModelFOV = 64
SWEP.Slot = 4
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType("slam")
end
function SWEP:ShouldDropOnDie() return false end

-- Vérifie le lecteur et son éventuelle porte associée (Player -> Entity, Entity).
local function target(p)
    local kc = SCPKC
    if not kc or not LD079.allowed(p) or p ~= GetGlobalEntity("079.Owner") then return end
    local tr = p:GetEyeTrace()
    local ent = tr.Entity
    if not IsValid(ent) or not kc.IsCompatibleClass(ent:GetClass()) then return end
    if tr.HitPos:DistToSqr(p:EyePos()) > ((kc.Config or {}).HackDistance or 65)^2 then return end
    local gate = kc.GetGateAccessEntity(ent)
    if not IsValid(gate) or not kc.IsConfigured(gate) or kc.IsHackBlocked(gate) or kc.IsHackBlocked(ent) then return end
    return ent,gate
end

-- Termine l'interaction sans minuterie sonore (bool).
function SWEP:EndRead(cancel)
    if CLIENT or not self.gate then return end
    self.gate,self.focus = nil,nil
    self:SetNWBool("079.Hacking",false)
    if cancel then LD079.say(self:GetOwner(),"cancel") end
end

function SWEP:PrimaryAttack()
    if CLIENT or self.gate then return end
    local p = self:GetOwner()
    self:SetNextPrimaryFire(CurTime()+1)
    local ent,gate = target(p)
    if not gate then return LD079.say(p,"denied") end
    self.focus,self.gate = ent,gate
    local duration = 2+math.Clamp(_G.SCPKC.GetLevel(gate),0,6)*0.5
    self.deadline = CurTime()+duration
    self:SetNWFloat("079.Time",duration)
    self:SetNWFloat("079.Deadline",self.deadline)
    self:SetNWBool("079.Hacking",true)
    LD079.say(p,"start")
end

function SWEP:Think()
    if CLIENT or not self.gate then return end
    local p = self:GetOwner()
    local ent,gate = target(p)
    if ent ~= self.focus or gate ~= self.gate or not p:KeyDown(IN_ATTACK) then return self:EndRead(true) end
    if CurTime() < self.deadline then return end
    self:EndRead(false)
    self:SetNextPrimaryFire(CurTime()+5)
    -- AcceptInput de scp_keycards propage l'autorisation aux portes liées pendant cet appel.
    local previous = p._scpkcHackBypass
    p._scpkcHackBypass = true
    local ok = pcall(gate.Input,gate,"Use",p,p)
    p._scpkcHackBypass = previous
    LD079.say(p,ok and "done" or "denied")
end

-- Clic droit pour annuler. Recharger dépose le lecteur pour un autre porteur.
function SWEP:SecondaryAttack() self:EndRead(true) end
function SWEP:Reload()
    if SERVER and not self.gate and self:GetOwner():KeyPressed(IN_RELOAD) then LD079.drop(self:GetOwner(),true) end
end
function SWEP:Holster()
    self:EndRead(false)
    return true
end
if SERVER then return end

-- Place le lecteur dans le repère du viseur (Vector, Angle -> Vector, Angle).
function SWEP:GetViewModelPosition(pos,ang)
    local center = pos+ang:Forward()*23+ang:Right()*7.8-ang:Up()*(9.1+0.12*math.sin(CurTime()*2))
    local a = Angle(ang.p,ang.y,ang.r)
    a:RotateAroundAxis(a:Up(),162)
    a:RotateAroundAxis(a:Right(),11)
    return center,a
end
function SWEP:ViewModelDrawn(vm)
    LD079.screen(vm:GetPos(),vm:GetAngles(),self:GetOwner(),self)
end
function SWEP:DrawWorldModel()
    local p = self:GetOwner()
    if not IsValid(p) then return self:DrawModel() end
    local bone = p:LookupBone("ValveBiped.Bip01_R_Hand")
    local matrix = bone and p:GetBoneMatrix(bone)
    if not matrix then return end
    local a = Angle(0,p:EyeAngles().y+180,0)
    local pos = matrix:GetTranslation()+vector_up*1.6
    self:SetRenderOrigin(pos)
    self:SetRenderAngles(a)
    self:DrawModel()
    LD079.screen(pos,a,p,self)
    self:SetRenderOrigin()
    self:SetRenderAngles()
end

