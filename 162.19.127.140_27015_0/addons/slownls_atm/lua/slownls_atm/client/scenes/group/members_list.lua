-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/group/members_list.lua
local SCENE = {}

SCENE.back = "g_members"
SCENE.intSelected = 1
SCENE.tblGroups = SlownLS.ATM.Groups or {}
SCENE.tblMembers = {}

function SCENE:Load(ent, w, h)
    SCENE.intSelected = 1

    local intCurrentGroup = SlownLS.ATM.CurrentGroup
    local tblMembers = SlownLS.ATM.Groups[intCurrentGroup].members

    SCENE.tblMembers = {}

    for k,v in pairs(tblMembers or {}) do
        table.insert(SCENE.tblMembers, {
            steamid = k,
            name = ( v and v["name"] or "Error" )
        })
    end

    ent:AddBtn(2, "", 0, 0, 0, 0, function()
        if( SCENE.intSelected - 1 < 1 ) then return end
        SCENE.intSelected = SCENE.intSelected - 1
    end, { hidden = true })    

    ent:AddBtn(6, "", 0, 0, 0, 0, function()
        if ( SCENE.intSelected + 1 > #SCENE.tblMembers ) then return end
        SCENE.intSelected = SCENE.intSelected + 1
    end, { hidden = true })    

    ent:BackBtn()


	ent:AddBtn(8, SlownLS.ATM:GetLanguage("kick_member"), w - 10, h - 30, 45, 10, function()
        SlownLS.ATM:KickMember(ent, SCENE.tblMembers[SCENE.intSelected].steamid)
    end, { noBackground = true, textAlign1 = 2 }) 
end 

function SCENE:GetSteamID(steamid)
    return steamid:sub(4, #steamid)
end

function SCENE:Draw(ent, w, h)
	SlownLS.ATM.Scenes["background"]:Draw(ent, w, h)

    draw.SimpleText(SlownLS.ATM:GetLanguage("list_of_members"), "SlownLS:ATM:35", w / 2, 95, color_white, 1)

    if ( #SCENE.tblMembers == 1 ) then
        local intH = 80
        local intW = w / 1.2
        local intX = w / 2 - intW / 2
        local intY = ScrH() / 2 + 18

        local tblMembers = SCENE.tblMembers[1]
        local strName = ( tblMembers.name ) .. " - " .. self:GetSteamID(tblMembers.steamid)

        SlownLS.ATM:DrawRect(intX, intY, intW, intH, SlownLS.ATM:GetColor("secondary"))
        draw.SimpleText(strName, "SlownLS:ATM:24", intX + 10, intY + intH / 2, color_white, 0, 1)

        return
    end 

    local intOffset = 170

    for i = 1, 3 do
        local intMore = 1
        local intLast = -1

        if ( SCENE.intSelected == 1 ) then intMore = 0 end
        if ( SCENE.intSelected == #SCENE.tblMembers ) then intLast = 1 end

        local intIndex = ( i - intMore ) + SCENE.intSelected
        local tblMembers = SCENE.tblMembers[intIndex - 1]

        if ( not tblMembers ) then continue end

        local intW = w / 1.5
        local intH = 50
        local boolShow = false 
        local strName = ( tblMembers.name ) .. " - " .. self:GetSteamID(tblMembers.steamid)

        if ( intIndex == SCENE.intSelected + 1 ) then
            intW = w / 1.2
            intH = 80
            boolShow = true
        end

        local intX = w / 2 - intW / 2

        SlownLS.ATM:DrawRect(intX, intOffset, intW, intH, SlownLS.ATM:GetColor("secondary"))
        
        if ( boolShow ) then
            draw.SimpleText(strName, "SlownLS:ATM:24", intX + 10, intOffset + intH / 2, color_white, 0, 1)
        else
            draw.SimpleText(strName, "SlownLS:ATM:20", intX + 10, intOffset + intH / 2, color_white, 0, 1)
        end

        intOffset = intOffset + ( intH + 15 )
    end
end

SlownLS.ATM:RegisterScene(SCENE, "g_members_list")
