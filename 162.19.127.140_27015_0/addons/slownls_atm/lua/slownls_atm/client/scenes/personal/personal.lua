-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/personal/personal.lua
local SCENE = {}

SCENE.back = "main"

function SCENE:Load(ent, w, h)
    local intBtnW = w / 2.2

    ent:AddBtn(1, SlownLS.ATM:GetLanguage("deposit"), 10, 190, intBtnW, 50, function()
        ent:SetScene("p_deposit", true)
    end)

    ent:AddBtn(2, SlownLS.ATM:GetLanguage("withdraw"), 10, 255, intBtnW, 50, function()
        ent:SetScene("p_withdraw", true)
    end)

    ent:AddBtn(5, SlownLS.ATM:GetLanguage("history"), w - intBtnW - 10, 190, intBtnW, 50, function()
        ent:SetScene("p_history", true)
    end)

    ent:AddBtn(6, SlownLS.ATM:GetLanguage("transfer"), w - intBtnW - 10, 255, intBtnW, 50, function()
        ent:SetScene("p_transfer", true)
    end)

    ent:BackBtn()
end 

function SCENE:Draw(ent, w, h)
	SlownLS.ATM.Scenes["background"]:Draw(ent, w, h)

    draw.SimpleText(SlownLS.ATM:GetLanguage("what_do_you_want_to_do"), "SlownLS:ATM:35", w / 2, 105, color_white, 1)
    draw.SimpleText(DarkRP.formatMoney(LocalPlayer():SlownLS_ATM_Balance()), "SlownLS:ATM:35", w / 2, h - 45, color_white, 1, 4)
end

SlownLS.ATM:RegisterScene(SCENE, "p_account")
