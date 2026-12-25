-- oink.industries
-- lua source: lua/weapons/glide_lockpick.lua
AddCSLuaFile()
CFG = CFG or {}

if CLIENT then
    CreateClientConVar('octolib_blur', '1', true, false)
    SWEP.PrintName = "#glide_lockpick.swep.printname"
    SWEP.Instructions = "#glide_lockpick.swep.instructions"
    SWEP.Slot = 5
    SWEP.SlotPos = 1
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = false

    local cols = {
        b = Color(65, 132, 209, 255),
        y = Color(240, 202, 77, 255),
        r = Color(222, 91, 73, 255),
        g = Color(102, 170, 170, 255),
        o = Color(170, 119, 102, 255),
        bg = Color(85, 68, 85, 255),
    }

    local function CreateScaledFont()
        surface.CreateFont('dbg-lockpick.normal', {
            font = 'Calibri',
            extended = true,
            size = math.ceil(24 * (ScrH() / 720)),
            weight = 350,
        })
    end

    CreateScaledFont()

    cols.bg95 = Color(cols.bg.r, cols.bg.g, cols.bg.b, 241)
    cols.bg60 = Color(cols.bg.r, cols.bg.g, cols.bg.b, 150)
    cols.bg50 = Color(cols.bg.r / 2, cols.bg.g / 2, cols.bg.b / 2, 255)
    cols.bg_d = Color(70, 54, 70, 255)
    cols.bg_l = Color(cols.bg.r * 1.25, cols.bg.g * 1.25, cols.bg.b * 1.25, 255)
    cols.bg_grey = Color(180, 180, 180, 255)
    cols.g_d = Color(cols.g.r * 0.75, cols.g.g * 0.75, cols.g.b * 0.75, 255)
    cols.r_d = Color(cols.r.r * 0.75, cols.r.g * 0.75, cols.r.b * 0.75, 255)
    cols.hvr = Color(0, 0, 0, 50)
    cols.dsb = Color(255, 255, 255, 50)

    CFG.skinColors = cols

    net.Receive("glide_lockpick_open", function()
        local ply = LocalPlayer()
        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "glide_lockpick" then return end

        vzlom_menu()
        timer.Simple(0.7, function()
            net.Start("glide_lockpick_anim")
            net.SendToServer()
        end)
    end)
end

local function lockpick_push_sound()
    surface.PlaySound('weapons/357/357_reload' ..math.random(1, 4).. '.wav')
end

local function lockpick_failed_sound()
    surface.PlaySound('weapons/crowbar/crowbar_impact' ..math.random(1, 2).. '.wav')
end

local function lockpick_reach_sound()
    surface.PlaySound("doors/door_latch3.wav")
end

local function lockpick_correct_sound()
    surface.PlaySound("buttons/button3.wav")
end

SWEP.Author = "Adaptado para Glide"
SWEP.Contact = ""
SWEP.Purpose = ""
SWEP.ViewModelFOV = 60
SWEP.Slot = 2
SWEP.ViewModelFlip = true
SWEP.ViewModel = Model("models/weapons/custom/v_lockpick.mdl")
SWEP.WorldModel = Model("models/weapons/custom/w_lockpick.mdl")
SWEP.UseHands = true
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Category = "Glide"
SWEP.Sound = Sound("")
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
    self:SetHoldType("normal")
    self.InMiniGame = false
end

function SWEP:IsGlideVehicle(ent)
    return IsValid(ent) and (ent:GetClass():StartWith("base_glide") or 
           (ent.Base and ent.Base == "base_glide") or
           (ent.seats and type(ent.seats) == "table"))
end

if SERVER then
    util.AddNetworkString("car_unlocked")
    util.AddNetworkString("lockpick_success")
    util.AddNetworkString("glide_lockpick_anim")
    util.AddNetworkString("glide_lockpick_idle")

    net.Receive("glide_lockpick_idle", function(_, ply)
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and wep:GetClass() == "glide_lockpick" then
            wep:SendWeaponAnim(ACT_VM_IDLE)
        end
    end)

    net.Receive("glide_lockpick_anim", function(_, ply)
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and wep:GetClass() == "glide_lockpick" then
            wep:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
        end
    end)
    net.Receive("lockpick_success", function(_, ply)
        local veh = net.ReadEntity()
        if not IsValid(veh) then return end
        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "glide_lockpick" then return end
        wep.InMiniGame = false

        if wep:IsGlideVehicle(veh) then
            veh:SetNWBool("CarKeys_Locked", false)
            if SERVER then
                    ply:ChatPrint("#glide_lockpick.msg.success")
                return
            end
            veh:EmitSound("keys.mp3")
            veh:EmitSound("alarm.mp3")
        end
    end)
    util.AddNetworkString("glide_lockpick_open")

    net.Receive("car_unlocked", function(_, ply)
        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "glide_lockpick" then return end
        wep.InMiniGame = false
    end)

        util.AddNetworkString("lockpick_minigame_end")
    
    net.Receive("lockpick_minigame_end", function(_, ply)
        local wep = ply:GetActiveWeapon()
        if IsValid(wep) and wep:GetClass() == "glide_lockpick" then
            wep.InMiniGame = false
        end
    end)
end

local function offlockpick()
    local wep = LocalPlayer():GetActiveWeapon()
    if IsValid(wep) and wep:GetClass() == "glide_lockpick" then
        net.Start("glide_lockpick_idle")
        net.SendToServer()
    end
    timer.Simple(0.1, function()
        hook.Remove('HUDPaint', 'dbg-lockpick')
        hook.Remove('Think', 'dbg-lockpick')
        hook.Remove('RenderScreenspaceEffects', 'dbg-lockpick')
        hook.Remove('InputMouseApply', 'dbg-lockpick')
        hook.Remove('CreateMove', 'dbg-lockpick')
        hook.Remove('dbg-view.chPaint', 'dbg-lockpick')
        timer.Remove('dbg-lockpick')
        timer.Remove("timer-dbg")
        opened = false

        local ply = LocalPlayer()
        if IsValid(ply) then
            local wep = ply:GetActiveWeapon()
            if IsValid(wep) and wep:GetClass() == "glide_lockpick" then
                wep.InMiniGame = false
            end
        end
        
        net.Start("lockpick_minigame_end")
        net.SendToServer()
    end)
end

function vzlom_menu()
    if not CLIENT then return end

    local opened = true
    local pinsInput = 5

    local R = "#glide_lockpick.instructions"
    
    local pinBgColor = Color(150, 150, 150)
    local pinColor = Color(50, 50, 50)
    local correctPinColor = Color(50, 200, 50)
    local wrongPinColor = Color(200, 50, 50)
    local h = CFG.skinColors

    local function GetScaledValues()
        local scrw, scrh = ScrW(), ScrH()
        local scale = scrh / 720
        
        return {
            scale = scale,
            pinWidth = math.max(math.ceil(25 * scale), 20),
            pinSpace = math.max(math.ceil(40 * scale), 35),
            pinHeight = math.ceil(150 * scale),
            pinDrawHeight = math.ceil(50 * scale),
            lockWidth = math.ceil(220 * scale),
            lockHeight = math.ceil(220 * scale),
            wrenchSize = math.ceil(50 * scale),
            instructionOffset = math.ceil(20 * scale),
            lineHeight = math.ceil(20 * scale),
            sensitivity = scale * 50
        }
    end

    local pins = {}
    local pin = {}
    local pins = pinsInput
    local pinTime = 0.5

    local pinOrder = {}
    local currentPinIndex = 1
    local lockedPins = {}
    
    for i = 1, pins do
        table.insert(pinOrder, i)
    end
    
    for i = #pinOrder, 2, -1 do
        local j = math.random(i)
        pinOrder[i], pinOrder[j] = pinOrder[j], pinOrder[i]
    end

    local function InitializePins()
        local values = GetScaledValues()
        local lockpick_Border = pins * values.pinSpace / 2
        local r_lockpickBorder = -lockpick_Border
        
        for pins = 1, pins do
            local o = r_lockpickBorder + (pins - 1) * values.pinSpace + (values.pinSpace - values.pinWidth) / 2

            pin[pins] = {
                xmin = o,
                xmax = o + values.pinWidth,
                time = pinTime,
                st = 0,
                locked = false,
                id = pins
            }
        end
        
        return lockpick_Border, r_lockpickBorder
    end

    local lockpick_Border, r_lockpickBorder = InitializePins()
    local a = 0
    local n = RealTime()
    local d = true

    local hookMat = Material("hooklockpick.png", "smooth")
    local pinMat = Material("pin.png", "smooth")
    local springMat = Material("spring.png", "smooth")
    local lockMat = Material("lock.png", "smooth")
    local wrenchMat = Material("wrench.png", "smooth")

    local function PaintLockPick(x, y, scale)
        x, y = math.floor(x), math.floor(y)
        draw.NoTexture()
        surface.SetDrawColor(150, 150, 150)
        surface.DrawRect(x - 1, y, math.ceil(4 * scale), math.ceil(8 * scale))

        if hookMat then
            local hookWidth = math.ceil(330.8 * scale)
            local hookHeight = math.ceil(26 * scale)
            surface.SetMaterial(hookMat)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(x, y, hookWidth, hookHeight)
        end
    end

    hook.Add('HUDPaint', 'dbg-lockpick', function()
        local scrw, scrh = ScrW(), ScrH()
        local c_x = scrw / 2
        local c_y = scrh / 2
        local values = GetScaledValues()
        
        local r = pins * values.pinSpace
        local o = (scrw - r) / 2 - math.ceil(5 * values.scale)
        local _ = scrh / 2 - math.ceil(110 * values.scale)
        local T = r + math.ceil(10 * values.scale)
        local k = values.lockHeight

        if lockMat then
            surface.SetMaterial(lockMat)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(o, _, T, k)
        else
            draw.RoundedBox(8, o, _, T, k, Color(85, 68, 85, 200))
        end

        if wrenchMat then
            local wrenchWidth = math.ceil(52 * values.scale)
            local wrenchHeight = math.ceil(168.8 * values.scale)
            surface.SetMaterial(wrenchMat)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(o + T - values.wrenchSize + math.ceil(25 * values.scale), _ + math.ceil(195 * values.scale), wrenchWidth, wrenchHeight)
        end

        for i=1, pins do
            local currentPin = pin[i]

            draw.RoundedBox(
                2,
                c_x + currentPin.xmin + 1,
                c_y - math.ceil(100 * values.scale),
                values.pinWidth - 2,
                values.pinHeight,
                pinBgColor
            )

            local topY = c_y - math.ceil(100 * values.scale)
            local pinY = c_y - math.ceil(100 * values.scale) + (values.pinHeight - values.pinDrawHeight) - currentPin.st * (values.pinHeight - values.pinDrawHeight)
            local springHeight = pinY - topY

            if springMat then
                surface.SetMaterial(springMat)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawTexturedRect(
                    c_x + currentPin.xmin + (values.pinWidth/4) - math.ceil(4 * values.scale),
                    topY,
                    values.pinWidth/2 + math.ceil(12 * values.scale),
                    springHeight
                )
            end

            if pinMat then
                surface.SetMaterial(pinMat)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawTexturedRect(
                    c_x + currentPin.xmin + 2,
                    pinY,
                    values.pinWidth - 2,
                    values.pinDrawHeight
                )
            else
                draw.RoundedBox(2, c_x + currentPin.xmin + 2, pinY, values.pinWidth - 2, values.pinDrawHeight, pinColor)
            end
        end

        local e = c_y + math.ceil(60 * values.scale)
        if RealTime() < n then
            e = e - (n - RealTime()) / .3 * math.ceil(16 * values.scale)
        end
        PaintLockPick(c_x + a, e, values.scale)

        local instr = language.GetPhrase("glide_lockpick.instructions")
        local lines = string.Explode("\n", instr)
        local startY = c_y - math.ceil(95 * values.scale)
        
        for i, line in ipairs(lines) do
            draw.DrawText(line, "dbg-lockpick.normal", c_x + r / 2 + values.instructionOffset, startY + (i - 1) * values.lineHeight, color_white, TEXT_ALIGN_LEFT)
        end
    end)

    local curtime = nil
    hook.Add('Think', 'dbg-lockpick', function()
        for i=1, pins do
            local currentPin = pin[i]
            if currentPin.st > 0 and not currentPin.locked then
                local curtime = CurTime() - (curtime or CurTime())
                currentPin.st = math.Approach(currentPin.st, 0, curtime / currentPin.time)
            end
        end
        curtime = CurTime()
    end)

    local c = 0
    local t, o = 0, 0
    timer.Create('dbg-lockpick', .5, 0, function()
        if (t ~= 0 and o == 0) or (t == 0 and o ~= 0) then
            c = c + 1
        elseif t ~= 0 or o ~= 0 then
            c = math.max(c - 1, 0)
        end
        if c > 3 then
            offlockpick()
            print("dbg-lockpick.exploit")
        end
        t, o = 0, 0
    end)
    
    hook.Add('InputMouseApply', 'dbg-lockpick', function(cmdinfo, mouseX, r)
        local values = GetScaledValues()
        local p = false
        if RealTime() > n and d then
            a = math.Clamp(a + mouseX * GetConVar('sensitivity'):GetFloat() / values.sensitivity, r_lockpickBorder, lockpick_Border)
            if -r / FrameTime() > 10000 then
                local targetPin
                for i=1, pins do
                    local currentPin = pin[i]
                    if a > currentPin.xmin and a < currentPin.xmax then
                        targetPin = currentPin
                        break
                    end
                end
                
                if not targetPin then
                    hook.Remove('Think', 'dbg-lockpick')
                    lockpick_failed_sound()
                    offlockpick()
                else
                    if targetPin.id == pinOrder[currentPinIndex] and not targetPin.locked then
                        targetPin.st = 1
                        targetPin.locked = true
                        currentPinIndex = currentPinIndex + 1
                        lockpick_correct_sound()
                    elseif not targetPin.locked then
                        targetPin.st = 1
                        lockpick_push_sound()
                    end
                end
                n = RealTime() + .3
                p = true
            end
        end
        if math.abs(c) > 1e-4 then
            t = t + mouseX
        end
        if math.abs(r) > 1e-4 and not p then
            o = o + r
        end
        cmdinfo:SetMouseX(0)
        cmdinfo:SetMouseY(0)
        return true
    end)

local lastAttemptTime = RealTime()
hook.Add('CreateMove', 'dbg-lockpick', function(o)
    if not o:KeyDown(IN_ATTACK) then
        d = true
    end
    
    -- Modificação: só processa o clique esquerdo quando todos os pinos estão corretos
    if o:KeyDown(IN_ATTACK) and d and (RealTime() - lastAttemptTime) >= 1.0 then
        lastAttemptTime = RealTime()
        
        -- Verifica se todos os pinos estão na ordem correta
        local allPinsCorrect = (currentPinIndex > pins)
        
        if allPinsCorrect then
            -- Sucesso - todos os pinos foram colocados na ordem correta
            offlockpick()
            lockpick_reach_sound()
            local veh = LocalPlayer():GetEyeTrace().Entity
            if IsValid(veh) then
                net.Start("lockpick_success")
                net.WriteEntity(veh)
                net.SendToServer()
            end
            hook.Remove('Think', 'dbg-lockpick')
            hook.Remove('CreateMove', 'dbg-lockpick')
        else
        end
        
        d = false
    end
    
    if o:KeyDown(IN_ATTACK2) then
        offlockpick()
    end
    
    o:RemoveKey(IN_ATTACK)
    o:RemoveKey(IN_ATTACK2)
    o:ClearMovement()
end)
local blurMaterial = Material('pp/blurscreen')
    hook.Add('RenderScreenspaceEffects', 'dbg-lockpick', function()
        local blurAmount = .89
        if blurAmount > 0 then
            local tab = {
                ['$pp_colour_addr'] = 0,
                ['$pp_colour_addg'] = 0,
                ['$pp_colour_addb'] = 0,
                ['$pp_colour_mulr'] = 0,
                ['$pp_colour_mulg'] = 0,
                ['$pp_colour_mulb'] = 0,
                ['$pp_colour_brightness'] = -blurAmount * .2,
                ['$pp_colour_contrast'] = 1 + .5 * blurAmount,
                ['$pp_colour_colour'] = 1 - blurAmount,
            }
            if GetConVar('octolib_blur'):GetBool() then
                DrawColorModify(tab)
                surface.SetDrawColor(255, 255, 255, blurAmount * 255)
                surface.SetMaterial(blurMaterial)
                for i = 1, 3 do
                    blurMaterial:SetFloat('$blur', blurAmount * i * 2)
                    blurMaterial:Recompute() 
                    render.UpdateScreenEffectTexture()
                    surface.DrawTexturedRect(-1, -1, ScrW() + 2, ScrH() + 2)
                end
            else
                tab['$pp_colour_brightness'] = -.4 * blurAmount
                tab['$pp_colour_contrast'] = 1 + .2 * blurAmount
                DrawColorModify(tab)
            end
            
            local o = h.bg
            draw.NoTexture()
            surface.SetDrawColor(o.r, o.g, o.b, blurAmount * 100)
            surface.DrawRect(-1, -1, ScrW() + 1, ScrH() + 1)
        end
    end)
end


function SWEP:PrimaryAttack()
    if self.InMiniGame then return end

    local owner = self:GetOwner()
    local veh = owner:GetEyeTrace().Entity

    if not self:IsGlideVehicle(veh) and SERVER then
        owner:ChatPrint("#glide_lockpick.msg.novehicle")
        return
    end

    if not veh:GetNWBool("CarKeys_Locked", false) and SERVER then
        owner:ChatPrint("#glide_lockpick.msg.already_unlocked")
        return
    end

    self.InMiniGame = true

    self:SendWeaponAnim(ACT_VM_DRAW)

    if SERVER then
        net.Start("glide_lockpick_open")
        net.Send(owner)
    end
end
function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_IDLE)
    self:SetHoldType("normal")
    return true
end

function SWEP:Holster()
    self.InMiniGame = false
    return true
end
function SWEP:SecondaryAttack()
    return
end
