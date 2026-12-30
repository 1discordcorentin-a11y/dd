-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/ui.lua
local btn
local wasSeated = false
local shown = false

local function ensure()
    if IsValid(btn) then return end

    btn = vgui.Create("DButton")
    btn:SetText("Leave")
    btn:SetPos(10, 10)
    btn:SetSize(80, 30)

    btn.DoClick = function()
        net.Start("durak_leave")
        net.SendToServer()
    end
end

local function setCursor(seated)
    if seated == wasSeated then return end
    wasSeated = seated
    gui.EnableScreenClicker(seated)
end

local function setBtn(state)
    if state == shown then return end
    shown = state

    if state then
        ensure()
        btn:SetVisible(true)
    elseif IsValid(btn) then
        btn:SetVisible(false)
    end
end

hook.Add("Think", "durak_ui", function()
    local ply = LocalPlayer()
    local tbl = IsValid(ply) and ply:GetNWEntity("DurakTable", NULL)

    setCursor(IsValid(tbl))
    setBtn(IsValid(tbl) and tbl.state.phase ~= "playing")
end)

