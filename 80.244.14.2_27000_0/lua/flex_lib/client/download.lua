-- oink.industries
-- lua source: lua/flex_lib/client/download.lua
function FlexLib:SelectLanguage()
    local frame = vgui.Create("DFrame")
        frame:SetSize(500, 145)
        frame:Center()
        frame:SetTitle("FlexLib | Select language")
        frame:MakePopup()
        frame:DockPadding(10, 35, 10, 10)

    local pnlAddon = vgui.Create("DTextEntry", frame)   
        pnlAddon:Dock(TOP)
        pnlAddon:DockMargin(0, 0, 0, 10)
        pnlAddon:SetTall(25)
        pnlAddon:SetPlaceholderText("Enter addon id (gmodstore) ...")

    local pnlLang = vgui.Create("DTextEntry", frame)   
        pnlLang:Dock(TOP)
        pnlLang:DockMargin(0, 0, 0, 10)
        pnlLang:SetTall(25)
        pnlLang:SetPlaceholderText("Enter the language you want (en, fr, it etc...) ...")
    
    local btnValid = vgui.Create("DButton", frame)
        btnValid:Dock(TOP)
        btnValid:SetTall(30)
        btnValid:SetText("Save")
        function btnValid:DoClick()
            RunConsoleCommand("fl_download", pnlAddon:GetValue() or "", pnlLang:GetValue() or "")
        end
end

concommand.Add("fl_language", function(pPlayer)
    if ( not pPlayer:IsSuperAdmin() ) then return end
    FlexLib:SelectLanguage()
end)

concommand.Add("fl_download", function(pPlayer, _, tblArgs)
    if ( not pPlayer:IsSuperAdmin() ) then return end

    if ( not tblArgs[1] ) then return end
    if ( not tblArgs[2] ) then return end

    local intScriptID = tblArgs[1]
    local strLang = tblArgs[2]

    FlexLib:DownloadLanguage(intScriptID, strLang)
end)
