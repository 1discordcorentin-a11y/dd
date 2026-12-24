-- oink.industries
-- lua source: lua/weapons/weapon_suicide_glock_cof/shared.lua
if SERVER then
    AddCSLuaFile()
end

SWEP.Base = "weapon_base"

SWEP.PrintName = "Suicide Glock (COF)"
SWEP.Author = "You"
SWEP.Category = "Cry of Fear"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.UseHands = false
SWEP.ViewModelFOV = 70

SWEP.ViewModel = "models/weapons/v_glock.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"

SWEP.HoldType = "pistol"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.InSequence = false
SWEP.ReadyToDecide = false

SWEP.WasSprinting = false
SWEP.WasInAir = false

SWEP.FirstDeployDone = false

function SWEP:Initialize()

    self:SetHoldType("pistol")

end

function SWEP:PlaySequence(name)

    local owner = self:GetOwner()

    if not IsValid(owner) then return end

    local vm = owner:GetViewModel()

    if not IsValid(vm) then return end

    local seq = vm:LookupSequence(name)

    if seq ~= -1 then

        vm:SendViewModelMatchingSequence(seq)

    end

end

function SWEP:Deploy()

    local owner = self:GetOwner()

    if not IsValid(owner) then return true end

    owner:EmitSound("cof/sleeve_generic1.wav", 70, 100, 1)

    -- FIRST TIME ONLY
    if not self.FirstDeployDone then

        self.FirstDeployDone = true

        self:PlaySequence("draw_first")

        timer.Simple(1.1, function()

            if IsValid(owner) then

                owner:EmitSound("cof/glock_rackback.wav", 70, 100, 1)

            end

        end)

        timer.Simple(1.35, function()

            if IsValid(owner) then

                owner:EmitSound("cof/glock_slide.wav", 70, 100, 1)

            end

        end)

    else

        self:PlaySequence("draw")

    end

    return true

end

function SWEP:Holster()

    self:PlaySequence("holster")

    return true

end

function SWEP:Think()

    local owner = self:GetOwner()

    if not IsValid(owner) then return end

    local isSprinting = owner:KeyDown(IN_SPEED)
        and owner:GetVelocity():Length() > 100
        and owner:OnGround()

    local isInAir = not owner:OnGround()

    -- While sequence is active, silently track states but play NO animations
    if self.InSequence then
        self.WasSprinting = isSprinting
        self.WasInAir = isInAir
        return
    end

    -- SPRINT

    if isSprinting then

        if not self.WasSprinting then

            self.WasSprinting = true

            self:PlaySequence("sprint_idle")

        end

    else

        if self.WasSprinting then

            self.WasSprinting = false

            self:PlaySequence("sprint_from")

        end

    end

    -- JUMP

    if isInAir then

        if not self.WasInAir then

            self.WasInAir = true

            self:PlaySequence("jump_to")

        end

    else

        if self.WasInAir then

            self.WasInAir = false

            self:PlaySequence("jump_from")

        end

    end

end

function SWEP:PrimaryAttack()

    local owner = self:GetOwner()

    if not IsValid(owner) then return end

    local vm = owner:GetViewModel()

    if not IsValid(vm) then return end

    -- CONFIRM SHOT

    if self.ReadyToDecide then

        self.ReadyToDecide = false
        self.InSequence = false

        owner:EmitSound("cof/glock_fire.wav", 75, 100, 1)

        timer.Simple(0.1, function()

            if IsValid(owner) then

                owner:Kill()

            end

        end)

        return

    end

    if self.InSequence then return end

    self.InSequence = true

    -- RESET movement states so Think() doesn't fire stale transitions
    self.WasSprinting = false
    self.WasInAir = false

    self:SetNextPrimaryFire(CurTime() + 5)

    local seq = vm:LookupSequence("suicide")

    if seq == -1 then

        print("SUICIDE SEQUENCE NOT FOUND")

        self.InSequence = false

        return

    end

    vm:SendViewModelMatchingSequence(seq)

    owner:EmitSound("cof/suicide_panic1.wav", 75, 100, 1)

    -- WAIT UNTIL GUN REACHES HEAD

    timer.Simple(2.2, function()

        if not IsValid(self) then return end
        if not IsValid(owner) then return end

        self.ReadyToDecide = true

    end)

end

function SWEP:SecondaryAttack()

    local owner = self:GetOwner()

    if not IsValid(owner) then return end

    local vm = owner:GetViewModel()

    if not IsValid(vm) then return end

    -- CANCEL

    if self.ReadyToDecide then

        self.ReadyToDecide = false
        self.InSequence = false

        local seq = vm:LookupSequence("draw")

        if seq ~= -1 then

            vm:SendViewModelMatchingSequence(seq)

        end

        owner:EmitSound("cof/sleeve_generic1.wav", 70, 100, 1)

    end

end
