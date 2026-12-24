-- oink.industries
-- lua source: addons/guthscp-999/lua/weapons/revscp999.lua
local guthscp = _G.guthscp
AddCSLuaFile()
if not guthscp then
    error("guthscp999 - fatal error! https://github.com/Guthen/guthscpbase must be installed on the server!")
    return
end

if not scp999 then scp999 = {} end
local revscp999 = guthscp.modules.revscp999
local config999 = guthscp.configs.revscp999

SWEP.Author = "RevanAngel"
SWEP.PrintName = "SCP-999"
SWEP.Instructions = config999.translation_1
SWEP.Category = "GuthSCP"

SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.Weight = 1
SWEP.Spawnable = true
SWEP.ViewModel = Model("models/weapons/c_arms.mdl")
SWEP.WorldModel = Model("")
SWEP.ViewModelFOV = 54
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false
SWEP.AdminOnly = false

local function HealTarget(self, target)
    if not SERVER or not IsValid(target) then return end
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:Alive() or owner:GetPos():DistToSqr(target:GetPos()) > 125 * 125 then return end
    if target:Health() <= 0 or (target:IsPlayer() and not target:Alive()) then return end
    if not (target:IsPlayer() or target:IsNPC()) then return end
    if not config999.scp999_heal then return end

    local doctor = guthscp.modules.revscp049
    if target:GetNWBool("IsZombie", false) or (doctor and doctor.is_scp_049_zombie and doctor.is_scp_049_zombie(target)) then
        if (self.LD999NextNotice or 0) <= CurTime() then
            self.LD999NextNotice = CurTime() + 1
            guthscp.player_message(self.Owner, config999.translation_5)
        end
        return
    end

    local ignoreSCPs = guthscp.configs.revscp999.ignore_scps
    if ignoreSCPs and guthscp.is_scp and guthscp.is_scp(target) then
        return
    end

    local ignoreTeams = guthscp.configs.revscp999.ignore_teams
    local targetTeam = target:IsPlayer() and target:Team() or nil
    local teamKeyName = targetTeam and guthscp.get_team_keyname and guthscp.get_team_keyname(targetTeam) or nil
    if teamKeyName and ignoreTeams and ignoreTeams[teamKeyName] then
        return
    end

    if not self.LastHealTime then
        self.LastHealTime = 0
    end

    local healTime = (guthscp and guthscp.configs and guthscp.configs.revscp999 and guthscp.configs.revscp999.heal_time) or 2

    if CurTime() > self.LastHealTime + healTime then
        local maxHealth = target:GetMaxHealth() or 100
        local curHealth = target:Health()

        if curHealth < maxHealth then
            local healAmount = (guthscp and guthscp.configs and guthscp.configs.revscp999 and guthscp.configs.revscp999.heal_number) or 1
            target:SetHealth(math.min(curHealth + healAmount, maxHealth))

            if not self.soundcd then
                self.soundcd = 1
            end

            if self.soundcd <= 0 then
                self.Owner:EmitSound('buttons/blip1.wav', 75, (20 + target:Health() / maxHealth * 105))
                self.soundcd = 2
            else
                self.soundcd = self.soundcd - 1
            end

            self.LastHealTime = CurTime()
        end
    end
end

function SWEP:Initialize()
    self:SetHoldType("none")
end

function SWEP:Think()
    if not SERVER or CurTime() < (self.LD999NextThink or 0) then return end
    self.LD999NextThink = CurTime() + 0.1
    if not IsValid(self.Owner) then return end
    if not self.Owner:Alive() then return end

    if not config999.scp999_heal then return end

    if self.Owner:KeyDown(IN_ATTACK2) then
        local trace = self.Owner:GetEyeTrace()
        local target = trace.Entity
        HealTarget(self, target)
    end
end

function SWEP:SecondaryAttack()
    if not SERVER then return end
    self:SetNextSecondaryFire(CurTime() + 0.5)
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    if not config999.scp999_heal then return end  -- vérification OK

    local trace = owner:GetEyeTrace()
    local target = trace.Entity
    HealTarget(self, target)
end

function SWEP:ShouldDropOnDie()
    return false
end

-- Capture les proportions avant changement et lance les sons serveur (Player -> nil).
function SWEP:Equip(newOwner)
    if not SERVER or not IsValid(newOwner) or not newOwner:IsPlayer() then return end
    revscp999.save_player_state(newOwner)
    newOwner:SetNW2Bool("REVSCP.999", true)
    local sounds = config999.random_sound
    if not sounds or #sounds == 0 then return end
    local timerName = "REVSCP.999Sounds." .. newOwner:SteamID64()
    timer.Create(timerName, 30, 0, function()
        if not IsValid(newOwner) or not newOwner:HasWeapon("revscp999") then timer.Remove(timerName) return end
        newOwner:EmitSound(sounds[math.random(#sounds)], 75, 100, 0.5)
    end)
end

-- Nettoie egalement lors du retrait direct de l'arme (aucun parametre/retour).
function SWEP:OnRemove()
    if not SERVER then return end
    local owner = self:GetOwner()
    if IsValid(owner) then revscp999.reset_player_state(owner) end
end

if CLIENT then
    guthscp.spawnmenu.add_weapon(SWEP, "SCPs")
end
