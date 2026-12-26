-- oink.industries
-- lua source: addons/mojito_weaponselector/lua/weaponselector/cl_weaponselector.lua
local size = math.Clamp(7.5, 5, 15) * 0.1
local scale = (ScrW() >= 2560 and size + 0.1) or (ScrW() / 175 >= 6 and size + 0.1) or 0.8
local curTb = 0
local curSlt = 1
local alpha = 0
local lastAction = -math.huge
local loadTable = {}
local slide = {}
local newInv
local curSwep = {}
local width = 220 * scale
local height = 16 * scale
local marge = 10
local x = 0

local hideElements = {
    ["CHudWeaponSelection"] = true
}

local fontTable = {}
local WeaponSelector = WeaponSelector or {}

for _, y in pairs(file.Find("scripts/weapon_*.txt", "MOD")) do
    local t = util.KeyValuesToTable(file.Read("scripts/" .. y, "MOD"))

    curSwep[y:match("(.+)%.txt")] = {
        Slot = t.bucket,
        SlotPos = t.bucket_position,
        TextureData = t.texturedata
    }
end

local function playSound(soundType)
    if Mojito and Mojito.HUD and Mojito.HUD.SoundEnabled and Mojito.HUD.Sounds and Mojito.HUD.Sounds[soundType] then
        surface.PlaySound(Mojito.HUD.Sounds[soundType])
    end
end

function WeaponSelector.Font(scales)
    local name = "WeaponSelector.Fonts." .. tostring(scales)

    if fontTable[name] then return name end

    surface.CreateFont(name, {
        font = "Outfit",
        size = scales * scale,
        weight = 200 * scale,
        antialias = true,
        blursize = 0
    })

    fontTable[name] = true

    return name
end

local function getCurSwep()
    if alpha <= 0 then
        table.Empty(slide)
        local class = IsValid(LocalPlayer():GetActiveWeapon()) and LocalPlayer():GetActiveWeapon():GetClass()

        for k1, v1 in pairs(loadTable) do
            for k2, v2 in pairs(v1) do
                if v2.classname == class then
                    curTb = k1
                    curSlt = k2

                    return
                end
            end
        end
    end
end

local function update()
    table.Empty(loadTable)

    for k, v in pairs(LocalPlayer():GetWeapons()) do
        local classname = v:GetClass()
        local slot = curSwep[classname] and curSwep[classname].Slot - 1 or v.Slot or 1
        loadTable[slot] = loadTable[slot] or {}

        table.insert(loadTable[slot], {
            classname = classname,
            name = v:GetPrintName(),
            slotpos = curSwep[classname] and curSwep[classname].SlotPos - 1 or v.SlotPos or 1
        })
    end

    for k, v in pairs(loadTable) do
        table.sort(v, function(a, b) return a.slotpos < b.slotpos end)
    end
end

hook.Add("OnScreenSizeChanged", "WeaponSelector.Hooks.OnScreenSizeChanged", function(oldWidth, oldHeight)
    scale = (ScrW() >= 2560 and size + 0.1) or (ScrW() / 175 >= 6 and size + 0.1) or 0.8
    table.Empty(fontTable)
end)

hook.Add("CreateMove", "WeaponSelector.Hooks.CreateMove", function(cmd)
    if newInv then
        local wep = LocalPlayer():GetWeapon(newInv)

        if wep:IsValid() and LocalPlayer():GetActiveWeapon() ~= wep then
            cmd:SelectWeapon(wep)
        else
            newInv = nil
        end
    end
end)

hook.Add("PlayerBindPress", "WeaponSelector.Hooks.PlayerBindPress", function(ply, bind, pressed)
    if not pressed then return end

    bind = bind:lower()

    if LocalPlayer():InVehicle() or gui.IsGameUIVisible() then return end

    if bind == "invnext" and not ply:KeyDown(IN_ATTACK) then
        update()

        if #loadTable < 1 then return true end

        getCurSwep()
        curSlt = curSlt + 1
        playSound("Hover")

        if curSlt > (loadTable[curTb] and #loadTable[curTb] or -1) then
            repeat
                curTb = curTb + 1

                if curTb > 5 then
                    curTb = 0
                end
            until loadTable[curTb]

            curSlt = 1
        end

        if GetConVarNumber("hud_fastswitch") > 0 then
            newInv = loadTable[curTb][curSlt].classname
        else
            lastAction = RealTime()
            alpha = 1
        end

        return true
    elseif bind == "invprev" and not ply:KeyDown(IN_ATTACK) then
        update()

        if #loadTable < 1 then return true end

        getCurSwep()
        curSlt = curSlt - 1
        playSound("Hover")

        if curSlt < 1 then
            repeat
                curTb = curTb - 1

                if curTb < 0 then
                    curTb = 5
                end
            until loadTable[curTb]

            curSlt = #loadTable[curTb]
        end

        if GetConVarNumber("hud_fastswitch") > 0 then
            newInv = loadTable[curTb][curSlt].classname
        else
            lastAction = RealTime()
            alpha = 1
        end

        return true
    elseif bind == "+attack" and alpha > 0 then
        local selected = loadTable[curTb] and loadTable[curTb][curSlt]

        if selected then
            newInv = selected.classname
        end

        playSound("Select")

        if selected and LocalPlayer():GetActiveWeapon() then
            RunConsoleCommand("use", selected.classname)
        end

        alpha = 0

        return true
    end
end)

hook.Add("HUDPaint", "WeaponSelector.Hooks.HUDPaint", function()
    if not IsValid(LocalPlayer()) then return end

    if alpha < 0.01 then
        if alpha ~= 0 then
            alpha = 0
        end

        return
    end

    update()

    if RealTime() - lastAction > 2 then
        alpha = Lerp(FrameTime() * 4, alpha, 0)
    end

    surface.SetTextColor(color_white)
    surface.SetFont(WeaponSelector.Font(20))

    local thisWidth = 0

    for i, v in pairs(loadTable) do
        thisWidth = thisWidth + width + marge
    end

    x = 10

    for i, v in SortedPairs(loadTable) do
        local y = marge
        local currentWeaponName = ""

        if IsValid(LocalPlayer():GetActiveWeapon()) and LocalPlayer():GetActiveWeapon():GetPrintName() then
            currentWeaponName = LocalPlayer():GetActiveWeapon():GetPrintName()
        end

        for j, wep in pairs(v) do
            local selected = curTb == i and curSlt == j
            local itemHeight = height + (height + marge) * 1

            draw.RoundedBox(0, x, y, width, itemHeight, selected and Color(200, 189, 0) or Color(0, 0, 0, 175))

            if currentWeaponName == wep.name then
                surface.SetDrawColor(Color(200, 189, 0))
            else
                surface.SetDrawColor(selected and Color(200, 189, 0) or color_black)
            end

            surface.DrawRect(x, y, 3, itemHeight)
            surface.DrawRect(x + width - 3, y, 3, itemHeight)

            if currentWeaponName == wep.name then
                surface.SetTextColor(selected and color_white or Color(200, 189, 0))
            else
                surface.SetTextColor(color_white)
            end

            local w, h = surface.GetTextSize(wep.name)

            if w > width - 10 then
                surface.SetFont(WeaponSelector.Font(18))
                w, h = surface.GetTextSize(wep.name)
            else
                surface.SetFont(WeaponSelector.Font(23))
                w, h = surface.GetTextSize(wep.name)
            end

            surface.SetTextPos(x + (width - w) / 2, y + (itemHeight - h) / 2)
            surface.DrawText(wep.name)
            y = y + itemHeight + marge
        end

        x = x + width + marge
    end

    surface.SetAlphaMultiplier(1)
end)

hook.Add("HUDShouldDraw", "WeaponSelector.Hooks.HUDShouldDraw", function(elementName)
    if hideElements[elementName] then return false end
end)
