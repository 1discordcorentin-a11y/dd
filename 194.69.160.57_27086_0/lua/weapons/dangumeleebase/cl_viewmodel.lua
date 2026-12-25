-- oink.industries
-- lua source: lua/weapons/dangumeleebase/cl_viewmodel.lua
AddCSLuaFile()

local Mul = 0
local MulB = 0
local MulI = 0
local MulBI = 0
local breath = 0

local ModX = 0
local ModY = 0
local ModZ = 0

local ModAngX = 0
local ModAngY = 0
local ModAngZ = 0
local SprintMul = 0

local nearwallang = 0
local rollmul = 0
local shovemul = 0
local stunmul = 0
local whipmul = 0
local fanmul = 0
local throwmul = 0
local veloshit = 0
local sprintmul = 0

local block_effect = 0
local shove_val = 0

net.Receive("ma2_blocked", function()
    block_effect = 8
end)

function SWEP:GetViewModelPosition(pos, ang)
    local tab = self:GetTable()
    local now = CurTime()
    local frame_time = FrameTime()
    local ply = self.Owner
    local wep = self

    if not IsValid(ply) then
        return
    end

    tab.SwayScale = tab.DefSwayScale
    tab.BobScale = tab.DefBobScale

    local FT = 0
    if game.SinglePlayer() then
        FT = frame_time
    else
        FT = frame_time / 2
    end

    --wep:SetNW2Int("NearWallMul", nearwallang)

    local speed = ply:GetVelocity():Length()
    local attacking = ply:GetNW2Bool("MeleeArtAttacking")
    local guarding = ply:GetNW2Bool("MAGuardening")

    if ply:KeyDown(IN_MOVERIGHT) then
        veloshit = Lerp(FT * 6, veloshit, - speed / 80)
    elseif ply:KeyDown(IN_MOVELEFT) then
        veloshit = Lerp(FT * 6, veloshit, speed / 80)
    else
        veloshit = Lerp(FT * 6, veloshit, 0)
    end

    ang = ang * 1

    local charge_strength = (tab.Charge-tab.DmgMin)/(tab.DmgMax-tab.DmgMin)
    local throw_strength = (tab.Charge2-tab.DmgMin2)/(tab.DmgMax2-tab.DmgMin2)

    if block_effect > 0.01 then
        block_effect = Lerp(FT * 6, block_effect, 0)--math.Approach(block_effect, 0, 10 * FrameTime() * 1.2)
    end

    if attacking then
        whipmul = Lerp(FT * (15 * charge_strength), whipmul, 1)
    else
        whipmul = Lerp(FT * 12, whipmul, 0)
    end

    local whip_shake_x = math.sin(now * 25) * ((charge_strength) * .05)
    local whip_shake_y = math.cos(now * 50 + math.pi/2) * (charge_strength * .15)
    local whip_shake_z = math.sin(now * 25 + math.pi) * (charge_strength * .05)

    if ply:GetNW2Bool("MeleeArtThrowing") then
        throwmul = Lerp(FT * (6 * (throw_strength * 1.5)), throwmul, 1)
    else
        throwmul = Lerp(FT * 30, throwmul, 0)
    end

    if guarding then
        fanmul = Lerp((FT * 15), fanmul, 1)
    else
        fanmul = Lerp(FT * 12, fanmul, 0)
    end

    if ply:GetNW2Bool("MeleeArtShoving") then
        shove_val = math.Approach(shove_val * 1.05, 30, 200 * frame_time)
        shovemul = Lerp(FT * shove_val, shovemul, 1)
    else
        shove_val = 0
        shovemul = Lerp(FT * 6, shovemul, 0)
    end

    if ply:GetNW2Bool("MeleeArtStunned") then
        stunmul = Lerp(FT * 15, stunmul, 1)
    else
        stunmul = Lerp(FT * 3, stunmul, 0)
    end

    if ply:IsSprinting() and not attacking and not guarding and speed > 200 then
        sprintmul = Lerp(FT * 8, sprintmul, 1)
    else
        sprintmul = Lerp(FT * 4, sprintmul, 0)
    end

    ang:RotateAroundAxis(ang:Right(), (ModAngX * Mul) + (tab.ThrowAng.x * throwmul) + (tab.StunAng.x * stunmul) + (tab.ShoveAng.x * shovemul) + (tab.WallAng.x * nearwallang) + (tab.RollAng.x * rollmul) + (tab.WhipAng.x * whipmul) + (tab.FanAng.x * fanmul) + (-12 * sprintmul) + (whip_shake_x * whipmul))
    ang:RotateAroundAxis(ang:Up(), (ModAngY * Mul) + (tab.ThrowAng.y * throwmul) + (tab.StunAng.y * stunmul) + (tab.ShoveAng.y * shovemul) + (tab.WallAng.y * nearwallang) + (tab.RollAng.y * rollmul) + (tab.WhipAng.y * whipmul) + (tab.FanAng.y * fanmul + (block_effect)) + (whip_shake_y * whipmul))
    ang:RotateAroundAxis(ang:Forward(), (ModAngZ * Mul) + (veloshit) + (tab.ThrowAng.z * throwmul) + (tab.StunAng.z * stunmul) + (tab.ShoveAng.z * shovemul) + (tab.WallAng.z * nearwallang) + (tab.RollAng.z * rollmul) + (tab.WhipAng.z * whipmul) + (tab.FanAng.z * fanmul) + (whip_shake_z * whipmul))

    local offset_x = tab.ThrowPos.x * throwmul + tab.ShovePos.x * shovemul + tab.StunPos.x * stunmul + tab.WallPos.x * nearwallang + tab.RollPos.x * rollmul + tab.WhipPos.x * whipmul + tab.FanPos.x * fanmul
    local offset_y = tab.ThrowPos.y * throwmul + tab.ShovePos.y * shovemul + tab.StunPos.y * stunmul + tab.WallPos.y * nearwallang + tab.RollPos.y * rollmul + tab.WhipPos.y * whipmul + tab.FanPos.y * fanmul
    local offset_z = tab.ThrowPos.z * throwmul + tab.ShovePos.z * shovemul + tab.StunPos.z * stunmul + tab.WallPos.z * nearwallang + tab.RollPos.z * rollmul + tab.WhipPos.z * whipmul + tab.FanPos.z * fanmul - block_effect

    ModX = ang:Right() * offset_x
    ModY = ang:Forward() * offset_y
    ModZ = ang:Up() * offset_z

    Mul = Lerp(FT * 7, Mul, 0)
    MulB = Lerp(FT * 15, MulB, .1)

    if ply:KeyDown(IN_DUCK) then
        MulI = Lerp(FT * 2, MulI, 0)
    else
        MulI = Lerp(FT * 15, MulI, 1)
    end

    breath = (math.sin(now) / (2)) * MulB
    pos = pos + ModX
    pos = pos + ModY + (EyeAngles():Up() * (breath))
    pos = pos + ModZ

    ang = ang

    local idle_sway = math.sin(now / 2) * MulI
    ang:RotateAroundAxis(ang:Right(), idle_sway)
    ang:RotateAroundAxis(ang:Up(), idle_sway)
    ang:RotateAroundAxis(ang:Forward(), idle_sway)

    return pos, ang
end
