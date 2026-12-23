-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/main.lua
local SCENE = {}

local intOffsetY = 40

function SCENE:Load(ent, w, h)
    local intBtnW = w / 2.2

    ent:AddBtn(1, SlownLS.ATM:GetLanguage("personal_account"), 10, 190, intBtnW, 50, function()
        ent:SetScene("p_account")
    end)

    ent:AddBtn(5, SlownLS.ATM:GetLanguage("group_accounts"), w - intBtnW - 10, 190, intBtnW, 50, function()
        ent:SetScene("g_account")
    end)
end 

function SCENE:Draw(ent, w, h)
	SlownLS.ATM.Scenes["background"]:Draw(ent, w, h)

    draw.SimpleText(SlownLS.ATM:GetLanguage("select_account"), "SlownLS:ATM:35", w / 2, 100, color_white, 1)

    draw.SimpleText("Version 1.0.0", "SlownLS:ATM:18", w - 10, h - 10, color_white, 2, 4)
    draw.SimpleText(SlownLS.ATM:GetLanguage("wallet") .. " : " .. DarkRP.formatMoney(LocalPlayer():getDarkRPVar("money")), "SlownLS:ATM:18", 10, h - 10, color_white, 0, 4)
end

SlownLS.ATM:RegisterScene(SCENE, "main")
