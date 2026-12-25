-- oink.industries
-- lua source: lua/doudou_pet/cl_ui.lua
-- Doudou Pet: the little HUD panel for your cat + the Q menu page
local DP = DoudouPet

surface.CreateFont("DoudouPetHudName", { font = "Trebuchet24", size = 21, weight = 800, antialias = true })
surface.CreateFont("DoudouPetHudSmall", { font = "Trebuchet24", size = 15, weight = 600, antialias = true })
surface.CreateFont("DoudouPetKill", { font = "Trebuchet24", size = 26, weight = 900, antialias = true })

-- names in the kill feed / undo list instead of "#doudou_pet", and a cat face as her kill icon
language.Add("doudou_pet", "Doudou")
language.Add("doudou_yarn", "Yarn Ball")
language.Add("doudou_bowl", "Food Bowl")
language.Add("doudou_box", "Cardboard Box")
language.Add("weapon_doudou_laser", "Cat Laser")
killicon.AddFont("doudou_pet", "DoudouPetKill", "=^.^=", Color(255, 150, 190, 255))

local function SendCmd(cmd, arg, ent)
    net.Start("doudou_pet_cmd")
    net.WriteString(cmd)
    net.WriteString(arg or "")
    net.WriteEntity(ent or NULL)
    net.SendToServer()
end
DP.SendCmd = SendCmd

-- ============================================================
-- HUD: name, what she's doing, mood + food bars (only for your own cat)
-- ============================================================
local myPet, nextFind = nil, 0
local function FindMyPet()
    if CurTime() < nextFind and (myPet == nil or IsValid(myPet)) then return myPet end
    nextFind = CurTime() + 0.5
    myPet = nil
    for _, e in ipairs(ents.FindByClass("doudou_pet")) do
        if e:GetOwnerPlayer() == LocalPlayer() then myPet = e break end
    end
    return myPet
end

local ACT_TEXT = {
    [DP.ACT.SLEEP] = "sleeping", [DP.ACT.CHASE] = "chasing the dot", [DP.ACT.HISS] = "hissing",
    [DP.ACT.EAT] = "eating", [DP.ACT.BELLY] = "belly up", [DP.ACT.CARRY] = "fetching",
    [DP.ACT.ZOOM] = "zoomies", [DP.ACT.PLAY] = "playing", [DP.ACT.BOX] = "in a box",
    [DP.ACT.GROOM] = "grooming", [DP.ACT.MOURN] = "waiting...", [DP.ACT.GUARD] = "on the attack",
    [DP.ACT.HELD] = "in your arms", [DP.ACT.SQUIRM] = "wants down",
}

-- a smooth meter: dark track + a filled part + a thin shine on top
local METER_W, METER_H = 98, 10
local meterOff = Color(0, 0, 0, 110)
local shine = Color(255, 255, 255, 70)
local function Meter(x, y, frac, col)
    draw.RoundedBox(METER_H / 2, x, y, METER_W, METER_H, meterOff)
    local fw = math.floor(METER_W * math.Clamp(frac, 0, 1) + 0.5)
    if fw >= 2 then
        draw.RoundedBox(math.min(METER_H / 2, math.floor(fw / 2)), x, y, fw, METER_H, col)
        if fw > 6 then surface.SetDrawColor(shine) surface.DrawRect(x + 3, y + 2, fw - 6, 2) end
    end
    return METER_W
end

local FACE = Material("doudou_pet/hud_face.png", "smooth mips")
local ICON_HEART = Material("doudou_pet/hud_heart.png", "smooth mips")
local ICON_BOWL = Material("doudou_pet/hud_bowl.png", "smooth mips")
local PANEL = Color(25, 15, 22, 190)
local NAME_COL, STATUS_COL, OFF_COL = Color(255, 208, 226), Color(234, 221, 228, 205), Color(200, 200, 200, 150)
local MOOD_COL, FOOD_COL, FOOD_LOW = Color(255, 120, 165, 240), Color(255, 185, 90, 240), Color(255, 110, 70, 240)

local shownMood, shownFood, shownHP = nil, nil, nil
local HP_COL, HP_LOW = Color(125, 215, 120, 240), Color(235, 75, 70, 240)
hook.Add("HUDPaint", "DoudouPetHUD", function()
    if not DP.cl or not DP.cl.hud:GetBool() then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    local pet = FindMyPet()
    if not IsValid(pet) then return end

    local mood, food = pet:GetMood(), pet:GetHunger()
    shownMood = Lerp(FrameTime() * 4, shownMood or mood, mood)
    shownFood = Lerp(FrameTime() * 4, shownFood or food, food)

    local act = pet:GetAct()
    local status = ACT_TEXT[act] or DP.ModeText[pet:GetMode()] or ""
    local carrier = pet.GetCarrier and pet:GetCarrier()
    if pet.GetCar and IsValid(pet:GetCar()) then
        status = "riding along"
    elseif IsValid(carrier) then
        if act == DP.ACT.SQUIRM then status = "wants down"
        elseif carrier == ply then status = "in your arms"
        else status = "held by " .. string.lower(carrier:Nick()) end
    elseif pet.GetRiding and pet:GetRiding() then
        status = "on your head"
    elseif act == DP.ACT.IDLE and pet:GetGuarding() and DP.cv.guard:GetBool() and pet:GetMode() == DP.MODE_FOLLOW then
        status = status .. " + guarding"
    end
    local name = DP.PetName(pet)
    local hunger = DP.cv.hunger:GetBool()

    -- a pill: her face on the left, name + what she's doing, then mood + food meters.
    -- top left: the bottom left is taken by the OP gun's panel (and chat), nothing else draws up here
    local x, y, h, face = 32, 32, 62, 50
    surface.SetFont("DoudouPetHudName")
    local nw = surface.GetTextSize(name)
    surface.SetFont("DoudouPetHudSmall")
    local sw = surface.GetTextSize(status)
    local meterW = METER_W
    local foodW = hunger and (18 + 5 + meterW) or (18 + 5 + surface.GetTextSize("(hunger off)"))
    -- her hp: a third meter, only while she's hurt
    local hp = pet.GetHP and pet:GetHP() or 100
    shownHP = Lerp(FrameTime() * 4, shownHP or hp, hp)
    local hurt = hp < 100 or shownHP < 99.5
    local hpW = hurt and (12 + 14 + 5 + meterW) or 0
    local metersW = 16 + 5 + meterW + 12 + foodW + hpW
    local tx = x + 6 + face + 10
    local w = math.max(nw + 6 + sw, metersW) + (tx - x) + 18
    draw.RoundedBox(h / 2, x, y, w, h, PANEL)

    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(DP.CoatFace and DP.CoatFace(DP.CoatOf(pet)) or FACE) -- (her face in her fur)
    surface.DrawTexturedRect(x + 6, y + (h - face) / 2, face, face)

    draw.SimpleText(name, "DoudouPetHudName", tx, y + 7, NAME_COL, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText(status, "DoudouPetHudSmall", tx + nw + 6, y + 11, STATUS_COL, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    local my = y + 36
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(ICON_HEART)
    surface.DrawTexturedRect(tx, my - 1, 16, 16)
    local mx = tx + 16 + 5
    mx = mx + Meter(mx, my + 2, shownMood / 100, MOOD_COL) + 12

    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(ICON_BOWL)
    surface.DrawTexturedRect(mx, my - 2, 18, 18)
    if hunger then
        Meter(mx + 18 + 5, my + 2, shownFood / 100, food < 30 and FOOD_LOW or FOOD_COL)
    else
        draw.SimpleText("(hunger off)", "DoudouPetHudSmall", mx + 18 + 5, my - 1, OFF_COL, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    if hurt then
        -- a little plus, then the meter
        local hx = mx + foodW + 12
        local col = hp < (DP.HURT_HP or 35) and HP_LOW or HP_COL
        surface.SetDrawColor(col.r, col.g, col.b, 235)
        surface.DrawRect(hx + 5, my + 1, 4, 14)
        surface.DrawRect(hx, my + 6, 14, 4)
        Meter(hx + 14 + 5, my + 2, shownHP / 100, col)
    end
end)

-- ============================================================
-- Q menu: Utilities > nickeno's Mods > Doudou Pet
-- ============================================================
local function AdminCheck(panel, label, name)
    local cb = panel:CheckBox(label)
    local cv = GetConVar(name)
    cb:SetValue(cv and cv:GetBool() or false)
    cb.OnChange = function(s, val)
        if cb.doudouSetting then return end
        RunConsoleCommand("doudou_pet_admin", name, val and "1" or "0")
    end
    -- follow the real value (someone else might change it)
    local oldThink = cb.Think
    cb.Think = function(s)
        if oldThink then oldThink(s) end
        local c = GetConVar(name)
        if c and s:GetChecked() ~= c:GetBool() and not s:IsHovered() then
            cb.doudouSetting = true
            s:SetChecked(c:GetBool())
            cb.doudouSetting = false
        end
    end
    return cb
end

local function AdminSlider(panel, label, name, min, max)
    local sl = panel:NumSlider(label, nil, min, max, 0)
    local cv = GetConVar(name)
    sl:SetValue(cv and cv:GetFloat() or min)
    sl.OnValueChanged = function(s, v)
        timer.Create("doudou_pet_admin_" .. name, 0.3, 1, function()
            RunConsoleCommand("doudou_pet_admin", name, tostring(math.Round(v)))
        end)
    end
    return sl
end

-- a pick-one setting (choices = { { value, "text" }, ... }), following the real value like the boxes above
local function AdminCombo(panel, label, name, choices)
    local cb = panel:ComboBox(label)
    local function Now() local c = GetConVar(name) return c and c:GetInt() or 0 end
    for _, ch in ipairs(choices) do cb:AddChoice(ch[2], ch[1], ch[1] == Now()) end
    cb.OnSelect = function(s, idx, text, data)
        if cb.doudouSetting then return end
        RunConsoleCommand("doudou_pet_admin", name, tostring(data))
    end
    local oldThink = cb.Think
    cb.Think = function(s)
        if oldThink then oldThink(s) end
        if s:IsMenuOpen() then return end
        local v = Now()
        local _, cur = s:GetSelected()
        if cur ~= v then
            for i, ch in ipairs(choices) do
                if ch[1] == v then cb.doudouSetting = true s:ChooseOptionID(i) cb.doudouSetting = false break end
            end
        end
    end
    return cb
end

-- ============================================================
-- her look in the Q menu: a little 3D preview (her fur + hat, sitting, blinking, turning) + pickers
-- ============================================================
local function CoatNow() return DP.FindCoat(DP.cl.coat:GetString()) or 1 end
local function HatNow() return DP.FindHat(DP.cl.wear:GetString()) or 1 end

local function LookPreview(panel)
    local mp = vgui.Create("DModelPanel")
    mp:SetTall(230)
    mp:SetModel("models/doudou_pet/doudou.mdl")
    mp:SetFOV(34)
    mp:SetCamPos(Vector(52, 30, 26))
    mp:SetLookAt(Vector(2, 0, 11))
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
        DP.SetCoatSkin(ent, CoatNow(), now < blinkUntil)
    end
    function mp:PostDrawModel(ent)
        local hat = HatNow()
        -- (inside the panel's own cam.Start3D + lighting: an error here must not leave those open)
        if hat > 1 and DP.DrawHat then
            local ok, err = pcall(DP.DrawHat, ent, hat, Vector(1, 1, 1))
            if not ok and DP.DrawError then DP.DrawError("menu preview hat", err) end
        end
    end
    panel:AddItem(mp)
    return mp
end

local function CoatPicker(panel)
    local lbl = panel:Help("")
    local function SetLabel() lbl:SetText("her fur: " .. DP.Coats[CoatNow()].name) end
    SetLabel()
    local grid = vgui.Create("DIconLayout")
    grid:SetSpaceX(6)
    grid:SetSpaceY(6)
    for i, c in ipairs(DP.Coats) do
        local b = grid:Add("DImageButton")
        b:SetSize(52, 52)
        b:SetImage(DP.CoatIcon(i))
        b:SetTooltip(c.name)
        b.DoClick = function()
            RunConsoleCommand("doudou_pet_coat", c.id)
            surface.PlaySound("garrysmod/ui_click.wav")
            timer.Simple(0.05, SetLabel)
        end
        b.PaintOver = function(s, w, h)
            if CoatNow() == i then
                surface.SetDrawColor(255, 120, 175, 255)
                surface.DrawOutlinedRect(0, 0, w, h, 2)
            end
        end
    end
    panel:AddItem(grid)
end

local function HatPicker(panel)
    local cb = panel:ComboBox("her hat")
    for i, h in ipairs(DP.Hats) do cb:AddChoice(h.name, h.id, i == HatNow()) end
    cb.OnSelect = function(s, idx, text, data)
        RunConsoleCommand("doudou_pet_wear", data)
        surface.PlaySound("garrysmod/ui_click.wav")
    end
end

-- the follow / stay key (works when you're not typing in chat or a menu)
local keyWas = false
function DP.ToggleKeyPressed(force)
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    if not force then
        if not system.HasFocus() or vgui.GetKeyboardFocus() or gui.IsGameUIVisible() or gui.IsConsoleVisible() or ply:IsTyping() then return false end
    end
    if not IsValid(FindMyPet()) then return false end
    net.Start("doudou_pet_togglekey")
    net.SendToServer()
    return true
end
hook.Add("Think", "DoudouPetToggleKey", function()
    local key = DP.cl.togglekey:GetInt()
    local down = key > 0 and input.IsButtonDown(key)
    if down and not keyWas then DP.ToggleKeyPressed() end
    keyWas = down
end)

local function BuildMenu(panel)
    panel:ClearControls()
    panel:Help("doudou pet. E = pet her, hold E = pick her up. hold C + right click her = commands. chat: !doudou help")

    local function btn(label, cmd, arg)
        local b = panel:Button(label)
        b.DoClick = function() SendCmd(cmd, arg) surface.PlaySound("garrysmod/ui_click.wav") end
        return b
    end
    btn("spawn her / call her", "spawn")
    btn("follow / stay (switch)", "toggle")
    panel:KeyBinder("follow / stay key", "doudou_pet_togglekey")
    btn("come here", "come")
    btn("go where i'm aiming", "go")
    btn("take a nap", "sleep")
    btn("wake up", "wake")
    btn("do a trick", "trick")
    btn("pick her up / put her down", "carry")
    panel:KeyBinder("pet her on your lap (seats)", "doudou_pet_lapkey")
    panel:ControlHelp("she rides along in cars when she's following. in chairs she sits on your lap")
    btn("on my head mode (she sits on your head)", "hat")
    btn("guard mode on/off", "guard")
    btn("send her home", "bye")

    panel:Help("")
    panel:Help("her look (everyone sees it)")
    LookPreview(panel)
    CoatPicker(panel)
    HatPicker(panel)

    panel:Help("")
    panel:TextEntry("her name", "doudou_pet_name")
    panel:CheckBox("hold E on her = pick her up", "doudou_pet_hold_e")
    panel:CheckBox("show her panel (mood + food)", "doudou_pet_hud")
    panel:CheckBox("name tags above cats", "doudou_pet_nametags")
    panel:CheckBox("speech bubbles", "doudou_pet_emotes")
    panel:ControlHelp("tip: bind a key, like  bind v \"doudou_cmd come\"")

    panel:Help("")
    panel:Help("toys: Cat Laser (weapons tab), Yarn Ball, Food Bowl, Cardboard Box (entities tab)")

    panel:Help("")
    panel:Help("server settings (host / admins only)")
    AdminCheck(panel, "players can pick her up", "doudou_pet_carry")
    AdminCheck(panel, "anyone can pick up anyone's cat", "doudou_pet_carry_anyone")
    AdminCheck(panel, "guard mode allowed (swats whoever hurts her owner)", "doudou_pet_guard")
    AdminCheck(panel, "guard mode swats players too", "doudou_pet_guard_players")
    AdminSlider(panel, "guard swat damage", "doudou_pet_guard_dmg", 0, 200)
    AdminCheck(panel, "she knocks props over", "doudou_pet_knock_props")
    AdminCheck(panel, "she gets hungry", "doudou_pet_hunger")
    AdminSlider(panel, "your hp back per pet", "doudou_pet_heal", 0, 50)
    AdminSlider(panel, "her hp back per bite of food", "doudou_pet_hp_food", 0, 50)
    AdminSlider(panel, "her hp back per 10 s of rest", "doudou_pet_hp_rest", 0, 30)
    AdminSlider(panel, "her hp back per pet", "doudou_pet_hp_pet", 0, 30)
    AdminCheck(panel, "too many pets = swat (1 dmg)", "doudou_pet_overpet_swat")
    AdminCheck(panel, "random zoomies", "doudou_pet_zoomies")
    AdminSlider(panel, "max yarn balls per player", "doudou_pet_max_toys", 1, 20)
    AdminCheck(panel, "godmode (she can't get knocked out)", "doudou_pet_godmode")
    AdminCombo(panel, "knocked out", "doudou_pet_permadeath", {
        { 0, "she comes back" }, { 1, "she's gone for good" }, { 2, "auto (gone for good with the darkrp shop / a shelter)" } })
    panel:Help("")
end

DP.BuildMenu = BuildMenu

hook.Add("PopulateToolMenu", "DoudouPetMenu", function()
    spawnmenu.AddToolMenuOption("Utilities", "nickeno's Mods", "doudou_pet_settings", "Doudou Pet", "", "", BuildMenu)
end)

