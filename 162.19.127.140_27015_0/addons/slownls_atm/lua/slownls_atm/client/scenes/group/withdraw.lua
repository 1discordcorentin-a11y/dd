-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/group/withdraw.lua
local SCENE = {}

SCENE.back = "g_choice"

function SCENE:Load(ent, w, h)
    ent.strKeypad = ""

    ent:BackBtn()

    ent.funcValid = function()
        SlownLS.ATM:Withdraw(ent, ent:GetKeypad(), true)
    end    
end 

function SCENE:Draw(ent, w, h)
	SlownLS.ATM.Scenes["background"]:Draw(ent, w, h)

    draw.SimpleText(SlownLS.ATM:GetLanguage("withdraw"), "SlownLS:ATM:45", w / 2, 120, color_white, 1)

    SlownLS.ATM:DrawRect(w / 2 - w / 1.5 / 2, h / 2 - 40 / 2 + 50, w / 1.5, 40, SlownLS.ATM:GetColor("text"))

    local str = SlownLS.ATM:GetLanguage("enter_with_keypad")

    if( string.len(ent.strKeypad) > 0 ) then
        str = ent.strKeypad
    end

    draw.SimpleText(str, "SlownLS:ATM:24:B", 120, h / 2 + 50, SlownLS.ATM:GetColor("outline"), 0, 1)
end

SlownLS.ATM:RegisterScene(SCENE, "g_withdraw")
