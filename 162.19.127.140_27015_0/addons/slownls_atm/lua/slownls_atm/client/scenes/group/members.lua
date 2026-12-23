-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/group/members.lua
local SCENE = {}

SCENE.back = "g_choice"
SCENE.intSelected = 1

function SCENE:Load(ent, w, h)
    ent.strKeypad = ""
    SCENE.intSelected = 1

    local intCurrentGroup = SlownLS.ATM.CurrentGroup
    local tblMembers = SlownLS.ATM.Groups[intCurrentGroup].members
    local tblPlayers = {}

    for k,v in ipairs(player.GetAll()) do
        if ( v == LocalPlayer() ) then continue end
        if ( tblMembers[v:SteamID64()] ) then continue end

        table.insert(tblPlayers, v)
    end

    SCENE.tblPlayers = tblPlayers

    ent:AddBtn(1, "", 0, 0, 0, 0, function()
        if( SCENE.intSelected - 1 < 1 ) then return end
        SCENE.intSelected = SCENE.intSelected - 1
    end, { hidden = true })    

	ent:AddBtn(3, SlownLS.ATM:GetLanguage("list_of_members"), 10, h - 100, 45, 10, function()
        ent:SetScene("g_members_list", true)
    end, { noBackground = true })

    ent:AddBtn(5, "", 0, 0, 0, 0, function()
        if ( SCENE.intSelected + 1 > table.Count(SCENE.tblPlayers) ) then return end
        SCENE.intSelected = SCENE.intSelected + 1
    end, { hidden = true })    

    ent:BackBtn()

	ent:AddBtn(8, SlownLS.ATM:GetLanguage("add_member"), w - 10, h - 30, 45, 10, function()
        SlownLS.ATM:AddMember(ent, SCENE.tblPlayers[SCENE.intSelected])
    end, { noBackground = true, textAlign1 = 2 }) 
end 

function SCENE:Draw(ent, w, h)
	SlownLS.ATM.Scenes["background"]:Draw(ent, w, h)

    draw.SimpleText(SlownLS.ATM:GetLanguage("members"), "SlownLS:ATM:45", w / 2, 80, color_white, 1)

    local tblPlayers = SCENE.tblPlayers or {}
    local pPlayer = tblPlayers[SCENE.intSelected]

    if ( not pPlayer or not IsValid(pPlayer) ) then return end

    draw.SimpleText(pPlayer:Nick() .. " - " .. ( pPlayer:SteamID64() or "?????????????"), "SlownLS:ATM:35", w / 2, 190, color_white, 1)
end

SlownLS.ATM:RegisterScene(SCENE, "g_members")
