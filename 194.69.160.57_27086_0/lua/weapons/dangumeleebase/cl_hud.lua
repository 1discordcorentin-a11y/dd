-- oink.industries
-- lua source: lua/weapons/dangumeleebase/cl_hud.lua
local bar_alpha = 255
local bar_alpha_2 = 255
local charge_bar = {
    x = (ScrW() / 2.0),
    y = ScrH() / 2.0 + ScreenScale(80),
    w = ScreenScale(120),
    h = ScreenScale(3)
}
local attack_bar_length = charge_bar.w
local staff_bar_length = charge_bar.w
local bar_time

local staff_bar_color = Color(80, 255, 120, 255)
local charge_bar_color = Color(255, 255, 255, 255)
local charge_bar_full = Color(255, 213, 0, 255)

function SWEP:DrawHUD()
    local tab = self:GetTable()
    local owner = self.Owner
    local now = CurTime()
    local frame_time = FrameTime()
    local ratio = 66 / (1/frame_time)
    staff_bar_color.a = bar_alpha_2
    charge_bar_color.a = bar_alpha
    charge_bar_full.a = bar_alpha

    if tab.Type == 7 and MA2_CV.togglestaffcomboui:GetFloat() == 1 then
        local combo = self:GetNW2Int("QSChain")

        if combo == 0 then
            bar_alpha_2 = math.Approach(bar_alpha_2, 0, 255 * frame_time * 1.2)
        else
            bar_alpha_2 = math.Approach(bar_alpha_2, 255, 255 * frame_time * .8)
        end

        local bar_speed = combo>0 and 3 or 2
        staff_bar_length = math.Approach(staff_bar_length, charge_bar.w * (combo/6), 255 * frame_time * bar_speed)
        surface.SetDrawColor(staff_bar_color)
        surface.DrawRect(charge_bar.x - (staff_bar_length / 2), charge_bar.y + ScreenScale(3), staff_bar_length, ScreenScale(2))
    end

    if tab.Charge <= 0 and tab.Charge2 <= 0 then
        bar_time = now + 0.1
        bar_alpha = 0
    else
        if bar_time < now then
            bar_alpha = math.Approach(bar_alpha, 255, 255 * frame_time * 3)
        end
    end

    if tab.Charge2<= 0 and owner:KeyDown(IN_ATTACK) and !owner:GetNW2Bool("MAGuardening") and !owner:GetNW2Bool("MeleeArtAttacking2") then --Primary Attack
		if owner:GetNW2Bool("MeleeArtStunned")==true or owner:GetNW2Bool("MeleeArtThrowing")==true or self:GetNextPrimaryFire() > now then 
            return 
        end
        tab.Charge2=0

        if tab.Type==7 then
            tab.Charge = math.Clamp(tab.Charge + ((tab.ChargeSpeed*(1+((self:GetNW2Int("QSChain")/8)*tab.Speed))) * ratio), tab.DmgMin, tab.DmgMax)
        else
            tab.Charge = math.Clamp(tab.Charge + ((tab.ChargeSpeed * MA2_CV.chargemultiplier:GetFloat()) * ratio), tab.DmgMin, tab.DmgMax)
        end
        local charge_amount = (tab.Charge-tab.DmgMin)/(tab.DmgMax-tab.DmgMin)
        attack_bar_length = charge_bar.w * charge_amount

        if charge_amount == 1 then
            surface.SetDrawColor(charge_bar_full)
        else
            surface.SetDrawColor(charge_bar_color)
        end
        
        if MA2_CV.togglechargeui:GetFloat() == 1 then
            surface.DrawRect(charge_bar.x - (attack_bar_length / 2), charge_bar.y, attack_bar_length, charge_bar.h)
        end
    else
        tab.Charge = 0
    end
    
    local throwing = owner:GetNW2Bool("MA2ThrowCompat") or owner:KeyDown(IN_WALK)

    if throwing and !owner:GetNW2Bool("MAGuardening") and tab.CanThrow == true and MA2_CV.togglethrowing:GetFloat() == 1 and owner:GetNW2Bool("MeleeArtStunned")==false then
        if self:GetNextSecondaryFire() < now then
			tab.Charge2 = math.Clamp(tab.Charge2 + ((tab.ChargeSpeed2 * MA2_CV.chargemultiplier:GetFloat())  * ratio), tab.DmgMin2, tab.DmgMax2)
        end
        local charge_amount = (tab.Charge2-tab.DmgMin2)/(tab.DmgMax2-tab.DmgMin2)
        attack_bar_length = charge_bar.w * charge_amount
        if charge_amount == 1 then
            surface.SetDrawColor(charge_bar_full)
        else
            surface.SetDrawColor(charge_bar_color)
        end

        if MA2_CV.togglechargeui:GetFloat() == 1 then
            surface.DrawRect(charge_bar.x - (attack_bar_length / 2), charge_bar.y, attack_bar_length, charge_bar.h)
        end
    else
        tab.Charge2 = 0
    end
end
