-- oink.industries
-- lua source: SF:starfall/
--@name Нож стамдоф 2
--@author Слепой Пью
--@client

local ROD_MODEL = "models/props_junk/PopCan01a.mdl"
local ROD_SCALE = Vector(0.95, 0.95, 3.2)

local BALL_MODEL = "models/Combine_Helicopter/helicopter_bomb01.mdl"
local BALL_SCALE = Vector(0.11, 0.11, 0.11)

local COLOR = Color(255, 105, 180)
local MAT = "models/debug/debugwhite"
local WEAPON_CLASS = "simple_css_knife"

local own = owner()
if not isValid(own) then return end

local isLocalOwner = (own == player())

local function makePart(mdl, scale)
    if not hologram.canSpawn() then return nil end
    local h = hologram.create(Vector(0, 0, -30000), Angle(), mdl, scale)
    if isValid(h) then
        h:setMaterial(MAT)
        h:setColor(COLOR)
    end
    return h
end

-- Детали для третьего лица (видят все игроки)
local wmRod = makePart(ROD_MODEL, ROD_SCALE)
local wmBallL = makePart(BALL_MODEL, BALL_SCALE)
local wmBallR = makePart(BALL_MODEL, BALL_SCALE)

if not isValid(wmRod) or not isValid(wmBallL) or not isValid(wmBallR) then return end

local function hideWorldParts()
    local hidePos = Vector(0, 0, -30000)
    wmRod:setPos(hidePos)
    wmBallL:setPos(hidePos)
    wmBallR:setPos(hidePos)
end

-- Вид от третьего лица
hook.add("think", "pink_rod_wm", function()
    if not isValid(wmRod) or not isValid(own) then return end

    if not own:isAlive() or own:isDormant() then
        hideWorldParts()
        return
    end

    local wep = own:getActiveWeapon()
    if not isValid(wep) or wep:getClass() ~= WEAPON_CLASS then
        hideWorldParts()
        return
    end

    if isLocalOwner and not player():shouldDrawLocalPlayer() then
        hideWorldParts()
        return
    end

    local bone = own:lookupBone("ValveBiped.Bip01_R_Hand")
    if not bone or bone < 0 then
        hideWorldParts()
        return
    end

    local pos, ang = own:getBonePosition(bone)
    if not pos or not ang then
        hideWorldParts()
        return
    end

    -- Стержень опущен чуть-чуть ниже (-1.5 вместо -0.5)
    local rPos, rAng = localToWorld(Vector(3.4, -1.5, -1.5), Angle(180, 0, 0), pos, ang)
    wmRod:setPos(rPos)
    wmRod:setAngles(rAng)

    -- Шары сдвинуты строго на самый край верхнего конца стержня (7.6)
    local b1Pos, b1Ang = localToWorld(Vector(3.4, -2.9, 7.6), Angle(), pos, ang)
    local b2Pos, b2Ang = localToWorld(Vector(3.4, -0.1, 7.6), Angle(), pos, ang)
    wmBallL:setPos(b1Pos)
    wmBallL:setAngles(b1Ang)
    wmBallR:setPos(b2Pos)
    wmBallR:setAngles(b2Ang)
end)

-- Вид от первого лица (только у владельца чипа)
local vmRod, vmBallL, vmBallR
if isLocalOwner then
    vmRod = makePart(ROD_MODEL, ROD_SCALE)
    vmBallL = makePart(BALL_MODEL, BALL_SCALE)
    vmBallR = makePart(BALL_MODEL, BALL_SCALE)

    if isValid(vmRod) and isValid(vmBallL) and isValid(vmBallR) then
        vmRod:setNoDraw(true)
        vmBallL:setNoDraw(true)
        vmBallR:setNoDraw(true)

        hook.add("postdrawviewmodel", "pink_rod_vm", function(vm, ply, wep)
            if not isValid(wep) or wep:getClass() ~= WEAPON_CLASS then
                return
            end

            pcall(function() vm:setNoDraw(true) end)

            local bone = vm:lookupBone("v_weapon.knife_Parent")
            if not bone or bone < 0 then bone = 0 end

            local pos, ang = vm:getBonePosition(bone)
            if not pos or not ang then return end

            -- Стержень опущен чуть-чуть ниже (-0.5 вместо 0.5)
            local rPos, rAng = localToWorld(Vector(0, -0.5, 0.2), Angle(0, 0, 90), pos, ang)
            vmRod:setPos(rPos)
            vmRod:setAngles(rAng)

            -- Шары выдвинуты на самый конец стержня (8.6)
            local b1Pos, b1Ang = localToWorld(Vector(-1.4, 8.6, 0.2), Angle(), pos, ang)
            local b2Pos, b2Ang = localToWorld(Vector(1.4, 8.6, 0.2), Angle(), pos, ang)
            vmBallL:setPos(b1Pos)
            vmBallL:setAngles(b1Ang)
            vmBallR:setPos(b2Pos)
            vmBallR:setAngles(b2Ang)

            vmRod:setNoDraw(false)
            vmBallL:setNoDraw(false)
            vmBallR:setNoDraw(false)

            vmRod:draw()
            vmBallL:draw()
            vmBallR:draw()

            vmRod:setNoDraw(true)
            vmBallL:setNoDraw(true)
            vmBallR:setNoDraw(true)
        end)
    end
end

hook.add("removed", "pink_rod_cleanup", function()
    if isValid(wmRod) then wmRod:remove() end
    if isValid(wmBallL) then wmBallL:remove() end
    if isValid(wmBallR) then wmBallR:remove() end
    if isValid(vmRod) then vmRod:remove() end
    if isValid(vmBallL) then vmBallL:remove() end
    if isValid(vmBallR) then vmBallR:remove() end
end)

