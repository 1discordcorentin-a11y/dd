-- oink.industries
-- lua source: lua/weapons/glide_keys.lua
AddCSLuaFile()

SWEP.PrintName = "#glide_key.swep.printname"
SWEP.Author = "Odinzz"
SWEP.Category = "Glide"
SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.HoldType = "slam"

SWEP.Instructions = "#glide_key.swep.instructions"

SWEP.ViewModel = "models/sterling/c_enhanced_keys.mdl"
SWEP.WorldModel = "models/sterling/w_enhanced_keys.mdl"
SWEP.ViewModelFOV = 90
SWEP.UseHands = true

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.cd = 0

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:Deploy()
    if CLIENT or not IsValid(self:GetOwner()) then return true end
    self:GetOwner():DrawWorldModel(false)
    self.Weapon:SendWeaponAnim(ACT_VM_IDLE)
    return true
end

function SWEP:Holster()
    return true
end

function SWEP:IsGlideVehicle(ent)
    return IsValid(ent) and ent:GetClass():StartWith("base_glide") or 
           (ent.Base and ent.Base == "base_glide") or
           (ent.seats and type(ent.seats) == "table")
end

function SWEP:GetVehicleInSight()
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    
    local tr = util.TraceLine({
        start = owner:GetShootPos(),
        endpos = owner:GetShootPos() + owner:GetAimVector() * 500,
        filter = owner
    })

    if self:IsGlideVehicle(tr.Entity) then
        return tr.Entity
    end
    
    return nil
end

function SWEP:CanInteractWithVehicle(veh, ply)
    if GAMEMODE.Name == "DarkRP" then
        if veh.GetOwner and IsValid(veh:GetOwner()) then
            return ply:canKeysLock(veh) or ply:canKeysUnlock(veh)
        end
    end
    
    if (not veh.GetOwner) or (not IsValid(veh:GetOwner(veh))) then
        return true
    end
    
    if veh:GetOwner() == ply then
        return true
    end
    
    if veh.CPPICanUse and veh:CPPICanUse(ply) then
        return true
    end
    
    return false
end

local function lockUnlockAnimation(ply, snd)
    if not IsValid(ply) then return end
    
    ply:EmitSound("npc/metropolice/gear" .. math.floor(math.Rand(1,7)) .. ".wav")
    
    timer.Simple(0.9, function() 
        if IsValid(ply) then 
            ply:EmitSound(snd) 
        end 
    end)

    ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_PLACE, true)
end

function SWEP:SetNextFire(time)
    self:SetNextPrimaryFire(time)
    self:SetNextSecondaryFire(time)
end

function SWEP:ToggleLock(veh)
    if CLIENT then return end
    
    local owner = self:GetOwner()
    if not self:CanInteractWithVehicle(veh, owner) then
        if SERVER then
            owner:ChatPrint("#glide_key.msg.nopermission")
        end
        return
    end

    local isLocked = veh:GetNWBool("CarKeys_Locked", false)
    veh:SetNWBool("CarKeys_Locked", not isLocked)

    local soundFile = "bricksenhancedsweps/car_lock.wav"
    if file.Exists("sound/keys.mp3", "GAME") and not isLocked then
        soundFile = "keys.mp3"
    elseif file.Exists("sound/keys2.mp3", "GAME") and isLocked then
        soundFile = "keys2.mp3"
    end

    lockUnlockAnimation(owner, soundFile)

    if isLocked then
        self.Weapon:SendWeaponAnim(ACT_VM_HITRIGHT)
        if SERVER then
            owner:ChatPrint("#glide_key.msg.unlocked")
        end
    else
        self.Weapon:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
        if SERVER then
            owner:ChatPrint("#glide_key.msg.locked")
        end
    end

    timer.Simple(1, function() 
        if IsValid(self) and IsValid(owner) and owner:GetActiveWeapon() == self then
            self.Weapon:SendWeaponAnim(ACT_VM_IDLE)
        end
    end)

    self:SetNextFire(CurTime() + 1.1)
end

function SWEP:ToggleOwnership(veh)
    if CLIENT then return end

    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    local currentOwnerID = veh:GetNWString("CarKeys_OwnerID", "")

    if currentOwnerID ~= "" and currentOwnerID ~= ply:SteamID64() then
        if SERVER then
            ply:ChatPrint("#glide_key.msg.alreadyowned")
        end
        return
    end

    lockUnlockAnimation(ply, "buttons/button24.wav")
    self.Weapon:SendWeaponAnim(ACT_VM_RELOAD)

    if currentOwnerID == ply:SteamID64() then
        veh:SetNWString("CarKeys_OwnerID", "")
        veh:SetNWString("CarKeys_OwnerName", "")
        if SERVER then
            ply:ChatPrint("#glide_key.msg.ownership.cleared")
        end
    else
        veh:SetNWString("CarKeys_OwnerID", ply:SteamID64())
        veh:SetNWString("CarKeys_OwnerName", ply:Nick())
        if SERVER then
            ply:ChatPrint("#glide_key.msg.ownership.set")
        end
    end

    timer.Simple(1.5, function() 
        if IsValid(self) and IsValid(ply) and ply:GetActiveWeapon() == self then
            self.Weapon:SendWeaponAnim(ACT_VM_IDLE)
        end
    end)

    self:SetNextFire(CurTime() + 1.6)
end

function SWEP:SecondaryAttack()
    self:PrimaryAttack()
end

function SWEP:PrimaryAttack()
    if self.cd > CurTime() or self:GetNextPrimaryFire() > CurTime() then return end
    self.cd = CurTime() + 1

    if CLIENT then return end

    local ply = self:GetOwner()
    local veh = self:GetVehicleInSight()
    
    if not veh then
        if SERVER then
            ply:ChatPrint("#glide_key.msg.novehicle")
        end
        return
    end

    if GAMEMODE.Name == "DarkRP" then
        if ply:canKeysLock(veh) then
            veh:keysLock()
            self:ToggleLock(veh)
            self:SetNextFire(CurTime() + 1.1)
        else
            if SERVER then
                DarkRP.notify(ply, 1, 3, DarkRP.getPhrase("do_not_own_ent"))
            end
        end
        return
    end

    local ownerID = veh:GetNWString("CarKeys_OwnerID", "")
    if ownerID == "" then
        if SERVER then
            ply:ChatPrint("#glide_key.msg.noowner")
        end
        return
    end

    if ownerID ~= ply:SteamID64() then
        if SERVER then
            ply:ChatPrint("#glide_key.msg.onlyowner")
        end
        return
    end

    self:ToggleLock(veh)
end

function SWEP:Reload()

    if self.cd > CurTime() or self:GetNextPrimaryFire() > CurTime() then return end
    self.cd = CurTime() + 1
    if GAMEMODE.Name == "DarkRP" then
        local trace = self:GetOwner():GetEyeTrace()
        if not IsValid(trace.Entity) or ((not trace.Entity:isDoor() and not trace.Entity:IsVehicle()) or self.Owner:EyePos():DistToSqr(trace.HitPos) > 40000) then
            if CLIENT and not DarkRP.disabledDefaults["modules"]["animations"] then 
                RunConsoleCommand("_DarkRP_AnimationMenu") 
            end
            return
        end
        self.Weapon:SendWeaponAnim(ACT_VM_RELOAD)
        if SERVER then
            umsg.Start("KeysMenu", self:GetOwner())
            umsg.End()
        end
        return
    end

    local veh = self:GetVehicleInSight()
    if not veh then
        if SERVER then
            self:GetOwner():ChatPrint("#glide_key.msg.novehicle")
        end
        return
    end

    self:ToggleOwnership(veh)
end

hook.Add("CanPlayerEnterVehicle", "GlideCarKeys_PreventLockedEntry", function(ply, veh, role)
    if not IsValid(veh) then return end
    
    if veh:IsVehicle() and veh:GetParent():IsValid() then
        veh = veh:GetParent()
    end
    
    if veh:GetNWBool("CarKeys_Locked") then
        if SERVER then
            ply:ChatPrint("#glide_key.msg.locked.vehicle")
        end
        return false
    end
end)
