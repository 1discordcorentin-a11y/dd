-- oink.industries
-- lua source: addons/marnal_lanceurs_fr/lua/weapons/marnal_at4_2.lua
if SERVER then AddCSLuaFile() end
SWEP.Base = "tfa_gun_base"
SWEP.Gun = "marnal_at4_2"
SWEP.Author = "Shtormer"
SWEP.PrintName = "AT4 n° 2"
SWEP.Category = "Armes France"
SWEP.SubCategory = "Lance-roquettes"
SWEP.Spawnable = false
SWEP.AdminSpawnable = false
SWEP.Slot = 1
SWEP.SlotPos = 4
SWEP.HoldType = "rpg"
SWEP.UseHands = true
SWEP.ViewModel = "models/marnal/v_at4_uc.mdl"
SWEP.WorldModel = "models/marnal/w_at4_uc.mdl"
SWEP.ViewModelFOV = 76
SWEP.ViewModelFlip = false
SWEP.ShowWorldModel = true
SWEP.Offset = {
    Pos = {Up=-5.12, Right=1.01, Forward=12.47},
    Ang = {Up=0, Right=-10, Forward=180}, Scale=1.371
}
SWEP.VMPos = Vector(2.4,-3,1.05)
SWEP.VMAng = Vector(11.5,-10.7,29.3)
SWEP.VMPos_Additive = false
SWEP.IronSightsPos = Vector(-1.0,11,-1.7)
SWEP.IronSightsAng = Vector(10.85,-11.35,29.3)
SWEP.RunSightsPos = Vector(2.4,-3,1.05)
SWEP.RunSightsAng = Vector(11.7,-11,25.3)
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_LUA
SWEP.Secondary.IronFOV = 76
SWEP.IronSightTime = 0.36
SWEP.DrawCrosshair = false
SWEP.FiresUnderwater = false
SWEP.DisableChambering = true
SWEP.Primary.Sound = Sound("marnal/at4_uc/fire.ogg")
SWEP.Primary.Automatic = false
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.NumShots = 1
SWEP.Primary.Ammo = "RPG_Round"
SWEP.Primary.RPM = 30
SWEP.Primary.Damage = 240
SWEP.Primary.Spread = .005
SWEP.Primary.IronAccuracy = .005
SWEP.ProjectileEntity = "tfa_exp_contact"
SWEP.ProjectileVelocity = 8000
SWEP.ProjectileModel = "models/marnal/armes/weapons/tfa_ins/w_rpg7_projectile.mdl"
-- Single-use TFA tube. The armory owns the pair and chooses the next instance.
local TIME = MARNAL_TUBE.Times.marnal_at4_2
local DRAW, TOSS, RELEASE, FINISH = TIME.ready, TIME.lower, TIME.release, TIME.swap
local function base() return weapons.GetStored("tfa_gun_base") end
function SWEP:ChooseDrawAnim()
    self:SetLastDeployAnim(CurTime())
    self.LastDeployAnim = CurTime()
    return MARNAL_TUBE.Ready(self,"base_ready",0.11,3.5)
end
function SWEP:Deploy()
    if self.MarnalSpent then return false end
    self.MarnalReady = CurTime()+DRAW
    local ok = base().Deploy(self)
    self:SetNextPrimaryFire(math.max(self:GetNextPrimaryFire(),self.MarnalReady))
    return ok
end
function SWEP:Reload() return false end
function SWEP:CanPrimaryAttack()
    if self.MarnalSpent or self:Clip1()<1 or CurTime()<(self.MarnalReady or 0) then return false end
    return base().CanPrimaryAttack(self)
end
function SWEP:Holster(target)
    if self.MarnalSpent or self:GetNW2Bool("MRP.TubeSpent",false) then
        if SERVER and not self.MarnalMayLeave then return false end
        return true
    end
    return base().Holster(self,target)
end
local function animate(w,owner)
    w.MarnalThrowStart = CurTime()
    timer.Simple(TOSS,function()
        if not IsValid(w) or not IsValid(owner) or owner:GetActiveWeapon()~=w then return end
        w:SetIronSightsRaw(false)
        w:SendViewModelSeq("base_toss")
        w:SetNextIdleAnim(CurTime()+FINISH)
    end)
end
if CLIENT then
    function SWEP:DrawWorldModel() MARNAL_TUBE.DrawWorldModel(self,base().DrawWorldModel) end
    function SWEP:AT4Throw()
        animate(self,self:GetOwner())
    end
    function SWEP:CalculateViewModelOffset(delta)
        -- The generic TFA mid-pose rolls the launcher through the near plane.
        self.VM_IronPositionScore = 0
        return base().CalculateViewModelOffset(self,delta)
    end
    function SWEP:GetViewModelPosition(pos,ang)
        local p,a = base().GetViewModelPosition(self,pos,ang)
        if not p or not a then return pos,ang end
        local aim = math.Clamp(TFA.Cubic(self.IronSightsProgressUnpredicted2 or self.IronSightsProgressUnpredicted or self:GetIronSightsProgress()),0,1)
        if aim>0 then
            local lp,la=WorldToLocal(p,a,pos,ang)
            local target=Angle(7.28*aim,-3.95*aim,0)
            lp=lp+Vector(0,1.84,2.06)*aim
            lp,la=LocalToWorld(lp,la,vector_origin,target)
            lp.x=lp.x-7.5*aim
            p,a=LocalToWorld(lp,la,pos,ang)
        end
        local dt = self.MarnalThrowStart and CurTime()-self.MarnalThrowStart or 0
        local t=math.Clamp((dt-TOSS-0.18)/1.0,0,1)
        t=t*t*(3-2*t)
        p=p+ang:Right()*8*t-ang:Up()*2*t
        a:RotateAroundAxis(ang:Forward(),-18*t)
        a:RotateAroundAxis(ang:Up(),-15*t)
        return p,a
    end
end
local tubeHit = SERVER and include("marnal_mrp/sv_vehicle_hits.lua").tube
function SWEP:PostSpawnProjectile(rocket)
    if CLIENT or self.MarnalSpent then return end
    tubeHit(rocket)
    local ply=self:GetOwner()
    self.MarnalSpent=true
    self:SetNW2Bool("MRP.TubeSpent",true)
    self:SetNextPrimaryFire(CurTime()+FINISH+DRAW)
    self:SetClip1(0)
    if not IsValid(ply) then return end
    self:CallOnClient("AT4Throw","")
    animate(self,ply)
    timer.Simple(RELEASE,function()
        if not IsValid(self) or not IsValid(ply) or not ply:Alive() or ply:GetActiveWeapon()~=self then return end
        self:EmitSound("marnal/at4_uc/toss.wav",65,100,0.75)
        MARNAL_TUBE.Release(self,ply)
    end)
    timer.Simple(FINISH,function()
        if not IsValid(self) then return end
        self.MarnalMayLeave=true
        if not IsValid(ply) or self:GetOwner()~=ply then self:Remove() return end
        local nextTube = self.MarnalNextTube and self:MarnalNextTube(ply)
        if ply:Alive() and ply:GetActiveWeapon()==self then
            if IsValid(nextTube) then ply:SelectWeapon(nextTube:GetClass())
            elseif ply:HasWeapon("mrp_hands") then ply:SelectWeapon("mrp_hands") end
        end
        local function retire(attempt)
            if not IsValid(self) then return end
            if not IsValid(ply) or self:GetOwner()~=ply then self:Remove() return end
            if ply:GetActiveWeapon()==self and IsValid(nextTube) and nextTube:GetOwner()==ply and attempt<6 then
                ply:SelectWeapon(nextTube:GetClass())
                timer.Simple(.1,function() retire(attempt+1) end)
                return
            end
            if ply:GetWeapon(self:GetClass())==self then ply:StripWeapon(self:GetClass()) end
        end
        timer.Simple(.1,function() retire(0) end)
    end)
end

