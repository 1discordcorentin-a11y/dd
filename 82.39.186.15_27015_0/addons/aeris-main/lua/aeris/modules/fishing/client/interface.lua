-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fishing/client/interface.lua
hook.Add("PlayerBindPress", "Aeris:Fishing:BlockMovement", function(ply, bind, pressed)
    if IsValid(Aeris.Fishing.vInterface) then
        if string.find(bind, "forward") or string.find(bind, "back") or 
           string.find(bind, "moveleft") or string.find(bind, "moveright") or
           string.find(bind, "jump") or string.find(bind, "duck") or
           string.find(bind, "speed") or string.find(bind, "walk") then
            return true
        end
    end
end)

local KEY_SIZE = 46
local KEY_PULSE_SPEED = 8
local COLOR_KEY = Color(17, 17, 17, 200)
local COLOR_KEY_ACTIVE = Color(0, 176, 240)
local COLOR_KEY_BORDER = Color(255, 255, 255, 60)

local function getKeyName(sBind)
    return string.upper(input.LookupBinding(sBind) or "?")
end

local function drawKey(RNDX, sKey, sLabel, iX, iY, bActive)
    local iSize = RY(KEY_SIZE)
    local iGrow = bActive and math.abs(math.sin(RealTime() * KEY_PULSE_SPEED)) * RY(4) or 0
    local iBoxX, iBoxY, iBox = iX - iGrow, iY - iGrow, iSize + iGrow * 2
    local iCenterX, iCenterY = iX + iSize / 2, iY + iSize / 2

    RNDX.Draw(RY(10), iBoxX, iBoxY, iBox, iBox, bActive and COLOR_KEY_ACTIVE or COLOR_KEY)
    RNDX.DrawOutlined(RY(10), iBoxX, iBoxY, iBox, iBox, COLOR_KEY_BORDER, RY(2))
    draw.SimpleText(sKey, Aeris:Font(26, "Bold"), iCenterX, iCenterY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(sLabel, Aeris:Font(18, "Medium"), iCenterX, iY + iSize + RY(6), color_white, TEXT_ALIGN_CENTER)
end

function Aeris.Fishing:OpenInterface(iFishingTime)

    local RNDX = Argon.RNDX

    if IsValid(self.vInterface) then
        self.vInterface:Remove()
    end

    local vFrame = vgui.Create("Aeris:Frame")
    vFrame:SetSize(RY(820), RY(160))
    vFrame:CenterHorizontal()
    vFrame:SetY(ScrH()-vFrame:GetTall()-RY(127))
    vFrame.OnRemove = function()
    end

    self.vInterface = vFrame

    local iBarWidth = RY(648)
    local sLeftKey, sRightKey = getKeyName("+moveleft"), getKeyName("+moveright")
    local sHelp = "Maintenez " .. sLeftKey .. " ou " .. sRightKey .. " pour garder le trait bleu dans la zone blanche"
    local bCursorInValidZone = false

    local iValidZoneWide = RY(67)
    local iValidZoneX = RY(6)
    local iValidZoneMinX = RY(6)
    local iValidZoneMaxX = iBarWidth-iValidZoneWide-RY(6)
    local iValidZoneDirection = 1
    local iValidZoneSpeed = RY(200)
    local cValidZoneColor = color_white

    local iCursorX = iBarWidth/2-RY(4)/2
    local iCursorWide = RY(4)
    local iCursorMinX = RY(6)
    local iCursorMaxX = iBarWidth-iCursorWide-RY(6)
    local iCursorSpeed = RY(300)

    vFrame.Paint = function(self, w, h)
        draw.SimpleText("Vous avez une touche !", Aeris:Font(30, "Medium"), w / 2, 0, color_white, TEXT_ALIGN_CENTER)
        draw.SimpleText(sHelp, Aeris:Font(20, "Medium"), w / 2, RY(40), color_white, TEXT_ALIGN_CENTER)

        local iKeyY = RY(82)
        local bGoLeft = iCursorX > iValidZoneX + iValidZoneWide
        local bGoRight = iCursorX < iValidZoneX
        drawKey(RNDX, sLeftKey, "Gauche", RY(14), iKeyY, bGoLeft)
        drawKey(RNDX, sRightKey, "Droite", w - RY(14 + KEY_SIZE), iKeyY, bGoRight)
    end

    local vGameBar = vFrame:Add("DPanel")
    vGameBar:SetSize(iBarWidth, RY(30))
    vGameBar:SetY(RY(90))
    vGameBar:CenterHorizontal()
    vGameBar.Paint = function(self, w, h)
        RNDX.Draw(RY(7), 0, 0, w, h, color_white, RNDX.BLUR)
        RNDX.Draw(RY(7), 0, 0, w, h, Aeris:Color(17,17,17,255*0.2))
        RNDX.DrawOutlined(RY(7), 0, 0, w, h, Aeris:Color(255,255,255,255*0.1), RY(3))

        iValidZoneX = iValidZoneX + (iValidZoneSpeed * FrameTime() * iValidZoneDirection)
        
        if iValidZoneX >= iValidZoneMaxX then
            iValidZoneX = iValidZoneMaxX
            iValidZoneDirection = -1
        elseif iValidZoneX <= iValidZoneMinX then
            iValidZoneX = iValidZoneMinX
            iValidZoneDirection = 1
        end

        Aeris.Fishing.iZoneSide = iValidZoneDirection

        RNDX.Draw(RY(2), iValidZoneX, RY(6), iValidZoneWide, h-RY(6)*2, cValidZoneColor)

        if bCursorInValidZone then
            cValidZoneColor = cValidZoneColor:Lerp(Aeris:Color(255,220,0), FrameTime()*10)
        else
            cValidZoneColor = cValidZoneColor:Lerp(color_white, FrameTime()*10)
        end

        if input.IsKeyDown(input.GetKeyCode(input.LookupBinding("+moveleft"))) then
            iCursorX = iCursorX - (iCursorSpeed * FrameTime())
        end
        if input.IsKeyDown(input.GetKeyCode(input.LookupBinding("+moveright"))) then
            iCursorX = iCursorX + (iCursorSpeed * FrameTime())
        end

        iCursorX = math.Clamp(iCursorX, iCursorMinX, iCursorMaxX)

        RNDX.Draw(0, iCursorX, RY(3), iCursorWide, h-RY(3)*2, Aeris:Color(0,176,240))

        if iCursorX >= iValidZoneX and iCursorX <= iValidZoneX + iValidZoneWide then
            bCursorInValidZone = true
        else
            bCursorInValidZone = false
        end

    end

    local iProgress = 0
    local iTimeToFill = iFishingTime or 3
    local iTimeToEmpty = 1.5

    local vProgressBar = vFrame:Add("DPanel")
    vProgressBar:SetSize(RY(431), RY(19))
    vProgressBar:SetY(RY(134))
    vProgressBar:CenterHorizontal()
    vProgressBar.Paint = function(self, w, h)
        RNDX.Draw(RY(7), 0, 0, w, h, color_white, RNDX.BLUR)
        RNDX.Draw(RY(7), 0, 0, w, h, Aeris:Color(17,17,17,255*0.2))
        RNDX.DrawOutlined(RY(7), 0, 0, w, h, Aeris:Color(255,255,255,255*0.1), RY(3))

        local iBarWide = (w-RY(3)*2)*iProgress

        RNDX.Draw(RY(4), RY(3), RY(3), iBarWide, h-RY(3)*2, color_white)

        if bCursorInValidZone then
            iProgress = iProgress + (FrameTime() / iTimeToFill)
        else
            iProgress = iProgress - (FrameTime() / iTimeToEmpty)
        end

        iProgress = math.Clamp(iProgress, 0, 1)
        Aeris.Fishing.flProgress = iProgress

        if iProgress == 1 then
            net.Start("Aeris:Fishing:SucceedFishing")
            net.SendToServer()
            Aeris.Fishing:CloseInterface()
        end

    end

end

function Aeris.Fishing:CloseInterface()

    if IsValid(self.vInterface) then
        self.vInterface:Remove()
    end

end

net.Receive("Aeris:Fishing:StartFishing", function()
    local iFishingTime = net.ReadUInt(8)
    local sRarity = net.ReadString()
    Aeris.Fishing:OpenInterface(iFishingTime)
    Aeris.Fishing:OnBite(sRarity)
end)

net.Receive("Aeris:Fishing:StopFishing", function()
    Aeris.Fishing:CloseInterface()
end)
