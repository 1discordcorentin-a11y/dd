-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/group/group.lua
local SCENE = {}

SCENE.back = "main"
SCENE.intSelected = 1
SCENE.tblGroups = SlownLS.ATM.Groups or {}

function SCENE:Load(ent, w, h)
    SCENE.intSelected = 1

    ent:AddBtn(2, "", 0, 0, 0, 0, function()
        if( SCENE.intSelected - 1 < 1 ) then return end
        SCENE.intSelected = SCENE.intSelected - 1
    end, { hidden = true })    

    ent:AddBtn(6, "", 0, 0, 0, 0, function()
        if ( SCENE.intSelected + 1 > #SCENE.tblGroups ) then return end
        SCENE.intSelected = SCENE.intSelected + 1
    end, { hidden = true })    

    ent:BackBtn()

    local function funcNext()
        SlownLS.ATM.CurrentGroup = SCENE.intSelected
        ent:SetScene("g_choice", true)
    end

	ent:AddBtn(8, SlownLS.ATM:GetLanguage("next"), w - 10, h - 30, 45, 10, function()
        funcNext()
    end, { noBackground = true, textAlign1 = 2 }) 

    
    ent.funcValid = function()
        funcNext()
    end    
end 

function SCENE:Draw(ent, w, h)
	SlownLS.ATM.Scenes["background"]:Draw(ent, w, h)

    SCENE.tblGroups = SlownLS.ATM.Groups or {}

    draw.SimpleText(SlownLS.ATM:GetLanguage("select_account"), "SlownLS:ATM:35", w / 2, 95, color_white, 1)

    if ( #SCENE.tblGroups == 1 ) then
        local intH = 80
        local intW = w / 1.2
        local intX = w / 2 - intW / 2
        local intY = ScrH() / 2 + 18

        local tblGroup = SCENE.tblGroups[1]
        local strName = ( tblGroup.steamid == LocalPlayer():SteamID64() and SlownLS.ATM:GetLanguage("personal_account") or tblGroup.ownerName ).. " - " .. tblGroup.steamid

        SlownLS.ATM:DrawRect(intX, intY, intW, intH, SlownLS.ATM:GetColor("secondary"))
        draw.SimpleText(strName, "SlownLS:ATM:24", intX + 10, intY + intH / 2 - 15, color_white, 0, 1)
        draw.SimpleText(SlownLS.ATM:GetLanguage("balance") .. " : " .. DarkRP.formatMoney(tblGroup.balance), "SlownLS:ATM:20", intX + 10, intY + intH / 2 + 15, color_white, 0, 1)

        return
    end 

    local intOffset = 170

    for i = 1, 3 do
        local intMore = 1
        local intLast = -1

        if ( SCENE.intSelected == 1 ) then intMore = 0 end
        if ( SCENE.intSelected == #SCENE.tblGroups ) then intLast = 1 end

        local intIndex = ( i - intMore ) + SCENE.intSelected
        local tblGroup = SCENE.tblGroups[intIndex - 1]

        if ( not tblGroup ) then continue end

        local intW = w / 1.5
        local intH = 50
        local boolShow = false 
        local strName = ( tblGroup.steamid == LocalPlayer():SteamID64() and SlownLS.ATM:GetLanguage("personal_account") or tblGroup.ownerName ).. " - " .. tblGroup.steamid

        if ( intIndex == SCENE.intSelected + 1 ) then
            intW = w / 1.2
            intH = 80
            boolShow = true
        end

        local intX = w / 2 - intW / 2

        SlownLS.ATM:DrawRect(intX, intOffset, intW, intH, SlownLS.ATM:GetColor("secondary"))
        
        if ( boolShow ) then
            draw.SimpleText(strName, "SlownLS:ATM:24", intX + 10, intOffset + intH / 2 - 15, color_white, 0, 1)
            draw.SimpleText(SlownLS.ATM:GetLanguage("balance") .. " : " .. DarkRP.formatMoney(tblGroup.balance), "SlownLS:ATM:20", intX + 10, intOffset + intH / 2 + 15, color_white, 0, 1)
        else
            draw.SimpleText(strName, "SlownLS:ATM:20", intX + 10, intOffset + intH / 2, color_white, 0, 1)
        end

        intOffset = intOffset + ( intH + 15 )
    end
end

SlownLS.ATM:RegisterScene(SCENE, "g_account")
