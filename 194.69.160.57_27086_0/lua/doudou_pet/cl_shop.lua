-- oink.industries
-- lua source: lua/doudou_pet/cl_shop.lua
-- Doudou Pet: the cat shelter's menu (E on a doudou_shelter): her fur, her name, the price, adopt. The server side is
-- sv_shop.lua (DP.ShelterOpen / DP.Adopt). Her fur + name become your own settings, like the Q menu.
local DP = DoudouPet

surface.CreateFont("DoudouShelterTitle", { font = "Trebuchet24", size = 26, weight = 800, antialias = true })
surface.CreateFont("DoudouShelterText", { font = "Trebuchet24", size = 19, weight = 700, antialias = true })
surface.CreateFont("DoudouShelterSmall", { font = "Trebuchet24", size = 16, weight = 600, antialias = true })
surface.CreateFont("DoudouShelterPrice", { font = "Trebuchet24", size = 32, weight = 900, antialias = true })
surface.CreateFont("DoudouShelterButton", { font = "Trebuchet24", size = 23, weight = 800, antialias = true })

local BG = Color(24, 16, 22, 255)
local BOX = Color(42, 29, 38, 255)
local FIELD = Color(14, 9, 13, 255)
local PINK = Color(255, 120, 175, 255)
local PINK_HI = Color(255, 150, 196, 255)
local PINK_SOFT = Color(255, 120, 175, 70)
local HOVER = Color(255, 255, 255, 18)
local TITLE = Color(255, 208, 226, 255)
local TEXT = Color(236, 224, 231, 255)
local DIM = Color(186, 166, 178, 255)
local WARN = Color(255, 150, 150, 255)
local OFF = Color(78, 68, 75, 255)
local WHITE = Color(255, 255, 255, 255)

local W, H = 640, 400

-- the cat in the menu: sitting, slowly turning, blinking, in the fur you pick
local function Preview(parent, coatNow)
    local mp = vgui.Create("DModelPanel", parent)
    mp:SetModel("models/doudou_pet/doudou.mdl")
    mp:SetFOV(24)
    mp:SetCamPos(Vector(58, 30, 24))
    mp:SetLookAt(Vector(1, 0, 11.5))
    mp:SetAmbientLight(Color(70, 64, 70))
    mp:SetDirectionalLight(BOX_TOP, Color(255, 245, 235))
    mp:SetDirectionalLight(BOX_FRONT, Color(150, 140, 150))
    local blinkUntil, nextBlink = 0, 0
    function mp:LayoutEntity(ent)
        local seq = ent:LookupSequence("sit")
        if seq and seq >= 0 and ent:GetSequence() ~= seq then ent:ResetSequence(seq) end
        ent:SetCycle((RealTime() / 2) % 1)
        ent:SetAngles(Angle(0, 20 + math.sin(RealTime() * 0.5) * 35, 0))
        local now = RealTime()
        if now > nextBlink then blinkUntil, nextBlink = now + 0.13, now + math.Rand(2, 5) end
        DP.SetCoatSkin(ent, coatNow(), now < blinkUntil)
    end
    return mp
end

-- a plain rounded button: pink when it can be pressed, grey when not
local function BigButton(parent, label)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b.label = label
    b.Paint = function(s, w, h)
        local col = s:GetDisabled() and OFF or (s:IsHovered() and PINK_HI or PINK)
        draw.RoundedBox(8, 0, 0, w, h, col)
        draw.SimpleText(s.label, "DoudouShelterButton", w / 2, h / 2, s:GetDisabled() and DIM or WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

-- info = what the server said (sv_shop.lua DP.ShelterOpen)
function DP.OpenShelterMenu(info)
    if IsValid(DP.ShelterMenu) then DP.ShelterMenu:Remove() end
    local shelter = info.shelter
    local coat = DP.FindCoat(DP.cl.coat:GetString()) or 1
    local function CoatNow() return coat end

    local f = vgui.Create("DFrame")
    DP.ShelterMenu = f
    f:SetSize(W, H)
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetDraggable(false)
    f:DockPadding(0, 0, 0, 0)
    f:MakePopup()
    f.Paint = function(s, w, h)
        draw.RoundedBox(12, 0, 0, w, h, BG)
        draw.SimpleText("cat shelter", "DoudouShelterTitle", 22, 15, TITLE)
    end
    -- closes when you walk away, the shelter is gone, you die, or ESC
    f.Think = function(s)
        local ply = LocalPlayer()
        if not IsValid(shelter) or not IsValid(ply) or not ply:Alive() or ply:GetPos():DistToSqr(shelter:GetPos()) > 280 * 280 then
            s:Close()
            return
        end
        if input.IsKeyDown(KEY_ESCAPE) then
            s:Close()
            gui.HideGameUI()
        end
    end

    local close = vgui.Create("DButton", f)
    close:SetText("")
    close:SetPos(W - 44, 12)
    close:SetSize(30, 30)
    close.Paint = function(s, w, h)
        if s:IsHovered() then draw.RoundedBox(6, 0, 0, w, h, HOVER) end
        surface.SetDrawColor(s:IsHovered() and TEXT or DIM)
        local m = 9
        for i = -1, 1 do
            surface.DrawLine(m + i, m, w - m + i, h - m)
            surface.DrawLine(w - m + i, m, m + i, h - m)
        end
    end
    close.DoClick = function() f:Close() end

    -- left: her
    local left = vgui.Create("DPanel", f)
    left:SetPos(18, 56)
    left:SetSize(252, H - 56 - 18)
    left.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, BOX)
        draw.SimpleText(DP.Coats[coat] and DP.Coats[coat].name or "", "DoudouShelterSmall", w / 2, h - 14, DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end
    local mp = Preview(left, CoatNow)
    mp:SetPos(0, 0)
    mp:SetSize(252, H - 56 - 18 - 30)

    -- right: her fur, her name, the price, adopt
    local x0, rw = 290, W - 290 - 22
    local function Label(text, y)
        local l = vgui.Create("DLabel", f)
        l:SetFont("DoudouShelterSmall")
        l:SetTextColor(DIM)
        l:SetText(text)
        l:SetPos(x0, y)
        l:SizeToContents()
        return l
    end

    Label("her fur", 58)
    local scroll = vgui.Create("DScrollPanel", f)
    scroll:SetPos(x0 - 3, 80)
    scroll:SetSize(rw + 6, 112)
    local grid = scroll:Add("DIconLayout")
    grid:Dock(TOP)
    grid:DockMargin(3, 3, 3, 3)
    grid:SetSpaceX(6)
    grid:SetSpaceY(6)
    f.dpCoatButtons = {}
    for i, c in ipairs(DP.Coats) do
        local b = grid:Add("DImageButton")
        f.dpCoatButtons[i] = b
        b:SetSize(48, 48)
        b:SetImage(DP.CoatIcon(i))
        b:SetTooltip(c.name)
        b:SetDepressImage(false)
        b.Paint = function(s, w, h)
            if coat == i then
                draw.RoundedBox(10, 0, 0, w, h, PINK_SOFT)
            elseif s:IsHovered() then
                draw.RoundedBox(10, 0, 0, w, h, HOVER)
            end
        end
        -- (the face a little inside its square, so the pink one behind shows round it)
        b.PerformLayout = function(s, w, h)
            s.m_Image:SetPos(3, 3)
            s.m_Image:SetSize(w - 6, h - 6)
        end
        b.DoClick = function()
            coat = i
            surface.PlaySound("garrysmod/ui_click.wav")
        end
    end

    Label("her name", 206)
    local entry = vgui.Create("DTextEntry", f)
    entry:SetPos(x0, 228)
    entry:SetSize(rw, 34)
    entry:SetFont("DoudouShelterText")
    entry:SetValue(DP.CleanName(DP.cl.name:GetString()))
    entry:SetPlaceholderText("doudou")
    entry.Paint = function(s, w, h)
        draw.RoundedBox(6, 0, 0, w, h, FIELD)
        s:DrawTextEntryText(TEXT, PINK, TEXT)
    end
    entry.OnTextChanged = function(s)
        local v = s:GetValue()
        if utf8 and utf8.len(v) and utf8.len(v) > 20 then
            s:SetText(string.sub(v, 1, utf8.offset(v, 21) - 1))
            s:SetCaretPos(#s:GetValue())
        end
    end

    -- the price (darkrp money) or free
    local priceText = "free"

    local priceLbl = vgui.Create("DLabel", f)
    priceLbl:SetFont("DoudouShelterPrice")
    priceLbl:SetTextColor(TITLE)
    priceLbl:SetText(priceText)
    priceLbl:SetPos(x0, H - 18 - 46 + 4)
    priceLbl:SizeToContents()

    local adopt = BigButton(f, "adopt")
    adopt:SetSize(150, 46)
    adopt:SetPos(W - 22 - 150, H - 18 - 46)
    adopt:SetDisabled(blocked)
    adopt.DoClick = function(s)
        if s:GetDisabled() or s.waiting then return end
        s.waiting = true
        s.label = "..."
        net.Start("doudou_shelter_adopt")
        net.WriteEntity(shelter)
        net.WriteString(DP.Coats[coat] and DP.Coats[coat].id or "doudou")
        net.WriteString(DP.CleanName(entry:GetValue()))
        net.SendToServer()
    end
    f.dpAdopt, f.dpName, f.dpPrice = adopt, entry, priceLbl
    f.dpCoat = CoatNow
    return f
end

net.Receive("doudou_shelter_open", function()
    local info = { shelter = net.ReadEntity() }
    info.ownsCat = net.ReadBool()
    if not IsValid(info.shelter) then return end
    DP.ShelterInfo = info
    DP.OpenShelterMenu(info)
end)

-- the answer to "adopt": done = the menu closes (she's out, next to the box), else why not
net.Receive("doudou_shelter_msg", function()
    local ok, msg = net.ReadBool(), net.ReadString()
    local f = DP.ShelterMenu
    if not IsValid(f) then return end
    if ok then f:Close() return end
    if IsValid(f.dpAdopt) then
        f.dpAdopt.waiting = nil
        f.dpAdopt.label = "adopt"
    end
end)

