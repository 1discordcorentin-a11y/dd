-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/player.lua
local PLAYER = FindMetaTable("Player")

function PLAYER:GetFightAttackSlot(iSlot)
    local tBasic = Aeris.Fight.Config.BasicAttack
    if iSlot == tBasic.Slot then return Aeris.Fight:HasBasicAttack(self) and tBasic.ID or "" end

    return self:GetNWString("AerisFightAttack" .. iSlot, "")
end

function PLAYER:GetFightSelectedAttack()
    return self:GetNWString("AerisFightSelected", "")
end

function PLAYER:GetFightSelectedSlot()
    return self:GetNWInt("AerisFightSelectedSlot", 0)
end

function PLAYER:InPVP()
    return self:GetNWBool("AerisInPVP", false)
end

function PLAYER:GetIsFlying()
    local tPrediction = self.AerisFlyPrediction
    if tPrediction then return tPrediction.flying end

    return self:GetNWBool("AerisFlying", false)
end

function PLAYER:GetFlyStaminaMax()
    return (Aeris.Fight.Config.Fly or {}).MaxStamina or 100
end

function PLAYER:GetFlyStamina()
    return self:GetNWFloat("AerisFlyStamina", self:GetFlyStaminaMax())
end

function PLAYER:GetFlyStaminaPercent()
    local fMax = self:GetFlyStaminaMax()
    if fMax <= 0 then return 1 end

    return math.Clamp(self:GetFlyStamina() / fMax, 0, 1)
end
