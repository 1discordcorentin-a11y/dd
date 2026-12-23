-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/scenes/group/history.lua
local SCENE = {}

SCENE.back = "g_choice"
SCENE.intPage = 1

function SCENE:Load(ent, w, h)
    local tblLogs = SlownLS.ATM:GetLogs(SlownLS.ATM.CurrentGroup)

    ent.strKeypad = ""
    SCENE.intPage = 1
    SCENE.intMaxPage = math.ceil(table.Count(tblLogs) / 6)

    local intBtnW = w / 2.1

    ent:AddBtn(4, SlownLS.ATM:GetLanguage("previous"), 10, h - 35 - 10, intBtnW, 35, function()
        if ( SCENE.intPage == 1 ) then
            ent:Back()
            return
        end

        if ( SCENE.intPage - 1 < 1 ) then return end
        SCENE.intPage = SCENE.intPage - 1
    end)    
    ent:AddBtn(8, SlownLS.ATM:GetLanguage("next"), w - 10 - intBtnW, h - 35 - 10, intBtnW, 35, function()
        if ( SCENE.intPage + 1 > SCENE.intMaxPage ) then return end
        SCENE.intPage = SCENE.intPage + 1
    end)    
end 

function SCENE:Draw(ent, w, h)
	SlownLS.ATM.Scenes["background"]:Draw(ent, w, h)

    draw.SimpleText(SlownLS.ATM:GetLanguage("history"), "SlownLS:ATM:45", w / 2, 80, color_white, 1)

    local tblLogs = SlownLS.ATM:GetLogs(SlownLS.ATM.CurrentGroup)

    for i = 1, 6 do
        local intIndex = ( ( SCENE.intPage -1 ) * 6 ) + i

        local tbl = tblLogs[intIndex]
        if ( not tbl ) then continue end

        local h = 34
        local y = 150 + ( ( h + 5 ) * ( i - 1 ) )

        SlownLS.ATM:DrawRect(10, y, w - 20, h, SlownLS.ATM:GetColor("secondary"))

        draw.SimpleText(tbl.text, "SlownLS:ATM:20", 15, y + h / 2, SlownLS.ATM:GetColor("text"), 0, 1)
        draw.SimpleText(os.date("%d/%m/%Y", tbl.time), "SlownLS:ATM:20", w - 25, y + h / 2 + 2, SlownLS.ATM:GetColor("text"), 2, 1)
    end
end

SlownLS.ATM:RegisterScene(SCENE, "g_history")
