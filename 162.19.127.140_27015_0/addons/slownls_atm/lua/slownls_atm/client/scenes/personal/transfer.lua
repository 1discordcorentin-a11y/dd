-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/personal/transfer.lua
local SCENE = {}

SCENE.back = "p_account"
SCENE.intSelected = 1

function SCENE:Load(ent, w, h)
    ent.strKeypad = ""
    SCENE.intSelected = 1

    local intBtnW = w / 2.1

    local tblPlayers = {}

    for k,v in ipairs(player.GetAll()) do
        if ( v == LocalPlayer() ) then continue end
        table.insert(tblPlayers, v)
    end

    SCENE.tblPlayers = tblPlayers

    ent:AddBtn(1, "", 0, 0, 0, 0, function()
        if( SCENE.intSelected - 1 < 1 ) then return end
        SCENE.intSelected = SCENE.intSelected - 1
    end, { hidden = true })    

    ent:AddBtn(5, "", 0, 0, 0, 0, function()
        if ( SCENE.intSelected + 1 > table.Count(SCENE.tblPlayers) ) then return end
        SCENE.intSelected = SCENE.intSelected + 1
    end, { hidden = true })    

    ent:BackBtn()

    ent.funcValid = function()
        SlownLS.ATM:Transfer(ent, ent:GetKeypad(), SCENE.tblPlayers[SCENE.intSelected])
    end    
end 

function SCENE:Draw(ent, w, h)
	SlownLS.ATM.Scenes["background"]:Draw(ent, w, h)

    draw.SimpleText(SlownLS.ATM:GetLanguage("transfer"), "SlownLS:ATM:45", w / 2, 80, color_white, 1)

    local tblPlayers = SCENE.tblPlayers
    local pPlayer = tblPlayers[SCENE.intSelected]

    if ( not pPlayer or not IsValid(pPlayer) ) then return end

    draw.SimpleText(pPlayer:Nick() .. " - " .. ( pPlayer:SteamID64() or "?????????????"), "SlownLS:ATM:35", w / 2, 190, color_white, 1)

    SlownLS.ATM:DrawRect(w / 2 - w / 1.5 / 2, h / 2 - 40 / 2 + 60, w / 1.5, 40, SlownLS.ATM:GetColor("text"))

    local str = SlownLS.ATM:GetLanguage("enter_with_keypad")

    if( string.len(ent.strKeypad) > 0 ) then
        str = ent.strKeypad
    end

    draw.SimpleText(str, "SlownLS:ATM:24:B", 120, h / 2 + 62, SlownLS.ATM:GetColor("outline"), 0, 1)
end

SlownLS.ATM:RegisterScene(SCENE, "p_transfer")
