-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_6b49c2df724c.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/noclip/cl_init.lua",[=[
local sbox_noclip = GetConVar("sbox_noclip")

local function EnableDisableNoclip(ply)
    return ply:FAdmin_GetGlobal("FADmin_CanNoclip") or
        ((FAdmin.Access.PlayerHasPrivilege(ply, "Noclip") or sbox_noclip:GetBool())
            and not ply:FAdmin_GetGlobal("FADmin_DisableNoclip"))
end

FAdmin.StartHooks["zz_Noclip"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "noclipenable",
        hasTarget = true,
        message = {"instigator", " enabled noclip for ", "targets"},
    }

    FAdmin.Messages.RegisterNotification{
        name = "noclipdisable",
        hasTarget = true,
        message = {"instigator", " disabled noclip for ", "targets"},
    }

    FAdmin.Access.AddPrivilege("Noclip", 2)
    FAdmin.Access.AddPrivilege("SetNoclip", 2)

    FAdmin.Commands.AddCommand("SetNoclip", nil, "<Player>", "<Toggle 1/0>")

    FAdmin.ScoreBoard.Player:AddActionButton(function(ply)
        if EnableDisableNoclip(ply) then
            return "Disable noclip"
        end
        return "Enable noclip"
    end, function(ply) return "fadmin/icons/noclip", EnableDisableNoclip(ply) and "fadmin/icons/disable" end, Color(0, 200, 0, 255),

    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "SetNoclip") end, function(ply, button)
        if EnableDisableNoclip(ply) then
            RunConsoleCommand("_FAdmin", "SetNoclip", ply:UserID(), 0)
        else
            RunConsoleCommand("_FAdmin", "SetNoclip", ply:UserID(), 1)
        end

        if EnableDisableNoclip(ply) then
            button:SetText("Enable noclip")
            button:SetImage2("null")
            button:GetParent():InvalidateLayout()
            return
        end
        button:SetText("Disable noclip")
        button:SetImage2("fadmin/icons/disable")
        button:GetParent():InvalidateLayout()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/noclip/sh_shared.lua",[=[
local sbox_noclip = GetConVar("sbox_noclip")

local function sendNoclipMessage(ply)
    if not SERVER or ply.FADmin_HasGotNoclipMessage then return end

    FAdmin.Messages.SendMessage(ply, 4, "Noclip allowed")
    ply.FADmin_HasGotNoclipMessage = true
end

hook.Add("PlayerNoClip", "FAdmin_noclip", function(ply)
    if ply:FAdmin_GetGlobal("FADmin_DisableNoclip") then
        if SERVER then
            FAdmin.Messages.SendMessage(ply, 5, "Noclip disallowed!")
        end

        return false
    end

    -- No further judgement when sbox_noclip is on
    if sbox_noclip:GetBool() then return end

    if ply:FAdmin_GetGlobal("FADmin_CanNoclip") then
        sendNoclipMessage(ply)

        return true
    end

    if not ply:Alive() then return end

    -- Has privilege
    if not FAdmin.Access.PlayerHasPrivilege(ply, "Noclip") then return end

    -- Disallow if other hooks say no
    for k, v in pairs(hook.GetTable().PlayerNoClip) do
        if k == "FAdmin_noclip" then continue end
        if v(ply) == false then return false end
    end

    sendNoclipMessage(ply)

    return true
end)
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/ragdoll/cl_init.lua",[=[
FAdmin.StartHooks["Ragdoll"] = function()
    FAdmin.Access.AddPrivilege("Ragdoll", 2)
    FAdmin.Commands.AddCommand("Ragdoll", nil, "<Player>", "[normal/hang/kick]")
    FAdmin.Commands.AddCommand("UnRagdoll", nil, "<Player>")

    FAdmin.ScoreBoard.Player:AddActionButton(function(ply)
        if ply:FAdmin_GetGlobal("fadmin_ragdolled") then return "Unragdoll" end
        return "Ragdoll"
    end,
    function(ply)
        if ply:FAdmin_GetGlobal("fadmin_ragdolled") then return "fadmin/icons/ragdoll", "fadmin/icons/disable" end
        return "fadmin/icons/ragdoll"
    end,
    Color(255, 130, 0, 255),
    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Ragdoll", ply) end,
    function(ply, button)
        if ply:FAdmin_GetGlobal("fadmin_ragdolled") then
            RunConsoleCommand("_FAdmin", "unragdoll", ply:UserID())
            button:SetImage2("null")
            button:SetText("Ragdoll")
            button:GetParent():InvalidateLayout()
        return end

        local menu = DermaMenu()

        local Padding = vgui.Create("DPanel")
        Padding:SetPaintBackgroundEnabled(false)
        Padding:SetSize(1,5)
        menu:AddPanel(Padding)

        local Title = vgui.Create("DLabel")
        Title:SetText("  Ragdoll Type:\n")
        Title:SetFont("UiBold")
        Title:SizeToContents()
        Title:SetTextColor(color_black)

        menu:AddPanel(Title)

        for k, v in pairs(FAdmin.PlayerActions.RagdollTypes) do
            if v == "Unragdoll" then continue end
            FAdmin.PlayerActions.addTimeSubmenu(menu, v,
                function()
                    RunConsoleCommand("_FAdmin", "Ragdoll", ply:UserID(), k)
                    button:SetImage2("fadmin/icons/disable")
                    button:SetText("Unragdoll")
                    button:GetParent():InvalidateLayout()
                end,
                function(secs)
                    RunConsoleCommand("_FAdmin", "Ragdoll", ply:UserID(), k, secs)
                    button:SetImage2("fadmin/icons/disable")
                    button:SetText("Unragdoll")
                    button:GetParent():InvalidateLayout()
                end
            )
        end

        menu:Open()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/ragdoll/sh_shared.lua",[=[
-- lua_Run A = Player(5):GetEyeTrace().Entity
-- lua_run for i = 1, A:GetPhysicsObjectCount() do B = A:WorldToLocal(A:GetPhysicsObjectNum(i):GetPos()) print("Vector("..B.x..", "..B.y..", "..B.z.."),") end
-- lua_run for i = 1, A:GetPhysicsObjectCount() do B = A:GetPhysicsObjectNum(i):GetAngle() print("Angle("..B.p..", "..B.y..", "..B.r.."),") end

FAdmin.PlayerActions.RagdollTypes = {
    [1] = "Normal",
    [2] = "Kick them in the nuts",
    [3] = "Hang",
    [4] = "Unragdoll"
}

FAdmin.StartHooks["Ragdolling"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "ragdoll",
        hasTarget = true,
        message = {"instigator", " ragdolled ", "targets", " ", "extraInfo.1"},
        receivers = "involved+admins",
        writeExtraInfo = function(info) net.WriteUInt(info[1], 16) end,
        readExtraInfo = function()
            local time = net.ReadUInt(16)
            return {time == 0 and FAdmin.PlayerActions.commonTimes[time] or string.format("for %s", FAdmin.PlayerActions.commonTimes[time] or (time .. " seconds"))}
        end
    }

    FAdmin.Messages.RegisterNotification{
        name = "unragdoll",
        hasTarget = true,
        message = {"instigator", " unragdolled ", "targets"},
        receivers = "involved+admins",
    }
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/slap/cl_init.lua",[=[
local Damages = {0, 1, 10, 50, 100, 500, 9999999--[[for the 12-year-olds]]}
local Repetitions = {[1] = "once", [5] = "5 times", [10] = "10 times", [50] = "50 times", [100] = "100 times"}

FAdmin.StartHooks["Slap"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "slap",
        hasTarget = true,
        message = {"instigator", " slapped ", "targets"},
    }

    FAdmin.Access.AddPrivilege("Slap", 2)
    FAdmin.Commands.AddCommand("Slap", nil, "<Player>", "[Amount]", "[Repetitions]")

    -- Right click option
    FAdmin.ScoreBoard.Main.AddPlayerRightClick("Slap", function(ply)
        RunConsoleCommand("_FAdmin", "Slap", ply:UserID())
    end)

    -- Slap option in player menu
    FAdmin.ScoreBoard.Player:AddActionButton("Slap", "fadmin/icons/slap", Color(255, 130, 0, 255), function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Slap", ply) end, function(ply)
        local menu = DermaMenu()

        local Padding = vgui.Create("DPanel")
        Padding:SetPaintBackgroundEnabled(false)
        Padding:SetSize(1,5)
        menu:AddPanel(Padding)

        local Title = vgui.Create("DLabel")
        Title:SetText("  Damage:\n")
        Title:SetFont("UiBold")
        Title:SizeToContents()
        Title:SetTextColor(color_black)
        menu:AddPanel(Title)

        for _, v in ipairs(Damages) do
            local SubMenu = menu:AddSubMenu(v, function() RunConsoleCommand("_FAdmin", "slap", ply:UserID(), v) end)

            local SubMenuTitle = vgui.Create("DLabel")
            SubMenuTitle:SetText("  " .. v .. " damage\n")
            SubMenuTitle:SetFont("UiBold")
            SubMenuTitle:SizeToContents()
            SubMenuTitle:SetTextColor(color_black)

            SubMenu:AddPanel(SubMenuTitle)

            for reps, Name in SortedPairs(Repetitions) do
                local uid = ply:UserID()
                SubMenu:AddOption(Name, function() RunConsoleCommand("_FAdmin", "slap", uid, v, reps) end)
            end
        end
        menu:Open()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/slay/cl_init.lua",[=[
FAdmin.StartHooks["Slay"] = function()
    FAdmin.Access.AddPrivilege("Slay", 2)
    FAdmin.Commands.AddCommand("Slay", nil, "<Player>", "[Normal/Silent/Explode/Rocket]")

    FAdmin.ScoreBoard.Main.AddPlayerRightClick("Slay", function(ply)
        RunConsoleCommand("_FAdmin", "slay", ply:UserID())
    end)

    FAdmin.ScoreBoard.Player:AddActionButton("Slay", "fadmin/icons/slay", Color(255, 130, 0, 255),
    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Slay", ply) end,
    function(ply)
        local menu = DermaMenu()

        local Padding = vgui.Create("DPanel")
        Padding:SetPaintBackgroundEnabled(false)
        Padding:SetSize(1,5)
        menu:AddPanel(Padding)

        local Title = vgui.Create("DLabel")
        Title:SetText("  Kill Type:\n")
        Title:SetFont("UiBold")
        Title:SizeToContents()
        Title:SetTextColor(color_black)
        menu:AddPanel(Title)

        for k, v in pairs(FAdmin.PlayerActions.SlayTypes) do
            local uid = ply:UserID()
            menu:AddOption(v, function()
                RunConsoleCommand("_FAdmin", "slay", uid, k)
            end)
        end

        menu:Open()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/slay/sh_shared.lua",[=[
FAdmin.PlayerActions.SlayTypes = {}
FAdmin.PlayerActions.SlayTypes[1] = "Normal"
FAdmin.PlayerActions.SlayTypes[2] = "Silent"
FAdmin.PlayerActions.SlayTypes[3] = "Explode"
FAdmin.PlayerActions.SlayTypes[4] = "Rocket"

FAdmin.StartHooks["Slaying"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "slay",
        hasTarget = true,
        message = {"instigator", " slayed ", "targets"},
        receivers = "involved+admins",
    }
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/strip_weapons/cl_init.lua",[=[
FAdmin.StartHooks["StripWeapons"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "stripweapons",
        hasTarget = true,
        message = {"instigator", " stripped the weapons of ", "targets"},
    }

    FAdmin.Access.AddPrivilege("StripWeapons", 2)
    FAdmin.Commands.AddCommand("StripWeapons", nil, "<Player>")
    FAdmin.Commands.AddCommand("Strip", nil, "<Player>")

    FAdmin.ScoreBoard.Player:AddActionButton("Strip weapons", {"fadmin/icons/weapon", "fadmin/icons/disable"}, Color(255, 130, 0, 255),
    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "StripWeapons", ply) end, function(ply, button)
        RunConsoleCommand("_FAdmin", "StripWeapons", ply:UserID())
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/teleport/cl_init.lua",[=[

FAdmin.StartHooks["zz_Teleport"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "goto",
        hasTarget = true,
        message = {"instigator", " teleported to ", "targets"}
    }

    FAdmin.Messages.RegisterNotification{
        name = "bring",
        hasTarget = true,
        message = {"instigator", " brought ", "targets", " to them"}
    }

    FAdmin.Access.AddPrivilege("Teleport", 2)

    FAdmin.Commands.AddCommand("Teleport", nil, "[Player]")
    FAdmin.Commands.AddCommand("TP", nil, "[Player]")
    FAdmin.Commands.AddCommand("Bring", nil, "<Player>", "[Player]")
    FAdmin.Commands.AddCommand("goto", nil, "<Player>")


    FAdmin.ScoreBoard.Player:AddActionButton("Teleport", "fadmin/icons/teleport", Color(0, 200, 0, 255),
    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Teleport") end,
    function(ply, button)
        RunConsoleCommand("_FAdmin", "Teleport", ply:UserID())
    end)

    FAdmin.ScoreBoard.Player:AddActionButton("Goto", "fadmin/icons/teleport", Color(0, 200, 0, 255),
    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Teleport") and ply ~= LocalPlayer() end,
    function(ply, button)
        RunConsoleCommand("_FAdmin", "goto", ply:UserID())
    end)

    FAdmin.ScoreBoard.Player:AddActionButton("Bring", "fadmin/icons/teleport", Color(0, 200, 0, 255),
    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Teleport") and ply ~= LocalPlayer() end,
    function(ply, button)
        local menu = DermaMenu()

        local Padding = vgui.Create("DPanel")
        Padding:SetPaintBackgroundEnabled(false)
        Padding:SetSize(1,5)
        menu:AddPanel(Padding)

        local Title = vgui.Create("DLabel")
        Title:SetText("  Bring to:\n")
        Title:SetFont("UiBold")
        Title:SizeToContents()
        Title:SetTextColor(color_black)

        menu:AddPanel(Title)

        local uid = ply:UserID()
        menu:AddOption("Yourself", function() RunConsoleCommand("_FAdmin", "bring", uid) end)
        for _, v in pairs(DarkRP.nickSortedPlayers()) do
            if IsValid(v) and v ~= LocalPlayer() then
                local vUid = v:UserID()
                menu:AddOption(v:Nick(), function() RunConsoleCommand("_FAdmin", "bring", uid, vUid) end)
            end
        end
        menu:Open()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/voicemute/cl_init.lua",[=[
hook.Add("PlayerBindPress", "FAdmin_voicemuted", function(ply, bind, pressed)
    if ply:FAdmin_GetGlobal("FAdmin_voicemuted") and string.find(string.lower(bind), "voicerecord") then return true end
    -- The voice muting is not done clientside, this is just so people know they can't talk
end)

FAdmin.StartHooks["VoiceMute"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "voicemute",
        hasTarget = true,
        message = {"instigator", " voice muted ", "targets", " ", "extraInfo.1"},
        readExtraInfo = function()
            local time = net.ReadUInt(16)
            return {time == 0 and FAdmin.PlayerActions.commonTimes[time] or string.format("for %s", FAdmin.PlayerActions.commonTimes[time] or (time .. " seconds"))}
        end
    }

    FAdmin.Messages.RegisterNotification{
        name = "voiceunmute",
        hasTarget = true,
        message = {"instigator", " voice unmuted ", "targets"}
    }

    FAdmin.Access.AddPrivilege("Voicemute", 2)
    FAdmin.Commands.AddCommand("Voicemute", nil, "<Player>")
    FAdmin.Commands.AddCommand("UnVoicemute", nil, "<Player>")

    FAdmin.ScoreBoard.Player:AddActionButton(function(ply)
            if ply:FAdmin_GetGlobal("FAdmin_voicemuted") then return "Unmute voice globally" end
            return "Mute voice globally"
        end,

    function(ply)
        if ply:FAdmin_GetGlobal("FAdmin_voicemuted") then return "fadmin/icons/voicemute" end
        return "fadmin/icons/voicemute", "fadmin/icons/disable"
    end,
    Color(255, 130, 0, 255),

    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Voicemute", ply) end,
    function(ply, button)
        if not ply:FAdmin_GetGlobal("FAdmin_voicemuted") then
            FAdmin.PlayerActions.addTimeMenu(function(secs)
                RunConsoleCommand("_FAdmin", "Voicemute", ply:UserID(), secs)
                button:SetImage2("null")
                button:SetText("Unmute voice globally")
                button:GetParent():InvalidateLayout()
            end)
        else
            RunConsoleCommand("_FAdmin", "UnVoicemute", ply:UserID())
        end

        button:SetImage2("fadmin/icons/disable")
        button:SetText("Mute voice globally")
        button:GetParent():InvalidateLayout()
    end)

    FAdmin.ScoreBoard.Player:AddActionButton(function(ply)
        return ply.FAdminMuted and "Unmute voice" or "Mute voice"
    end,
    function(ply)
        if ply.FAdminMuted then return "fadmin/icons/voicemute" end
        return "fadmin/icons/voicemute", "fadmin/icons/disable"
    end,
    Color(255, 130, 0, 255),

    true,

    function(ply, button)
        ply:SetMuted(not ply.FAdminMuted)
        ply.FAdminMuted = not ply.FAdminMuted

        if ply.FAdminMuted then button:SetImage2("null") button:SetText("Unmute voice") button:GetParent():InvalidateLayout() return end

        button:SetImage2("fadmin/icons/disable")
        button:SetText("Mute voice")
        button:GetParent():InvalidateLayout()
    end)

    FAdmin.ScoreBoard.Main.AddPlayerRightClick("Mute/Unmute", function(ply, Panel)
        ply:SetMuted(not ply.FAdminMuted)
        ply.FAdminMuted = not ply.FAdminMuted
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/rcon/cl_init.lua",[=[
FAdmin.StartHooks["00RCon"] = function()
    FAdmin.Access.AddPrivilege("RCon", 3)
    FAdmin.Commands.AddCommand("RCon", "<command>", "<args>")

    FAdmin.ScoreBoard.Server:AddServerAction("RCon", "fadmin/icons/rcon", Color(155, 0, 0, 255), function() return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "RCon") end,
    function(ply, button)
        Derma_StringRequest("RCon comand", "Enter a command to be run on the server. Note: a lot of commands are blocked and they will not work!", "",
            function(text) RunConsoleCommand("_FAdmin", "RCon", unpack(string.Explode(" ", text))) end)
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/restrict/cl_restrict.lua",[=[
local function FillMenu(menu, SpawnName, GroupName)
    menu:AddOption("unrestrict", function() RunConsoleCommand("_FAdmin", "UnRestrictWeapon", SpawnName) end)

    menu:AddSpacer("")
    for k in SortedPairsByMemberValue(FAdmin.Access.Groups, "ADMIN", true) do
        menu:AddOption(k, function() RunConsoleCommand("_FAdmin", "RestrictWeapon", SpawnName, k) end)
    end
end

local function RestrictWeaponMenu()
    local frame = vgui.Create("DFrame")
    frame:SetTitle("Restrict weapons")
    frame:SetSize(ScrW() / 2, ScrH() - 50)
    frame:Center()
    frame:SetVisible(true)
    frame:MakePopup()

    local WeaponMenu = vgui.Create("FAdmin_weaponPanel", frame)
    WeaponMenu.HideAmmo = true
    function WeaponMenu:DoGiveWeapon(SpawnName)
        local menu = DermaMenu()
        menu:SetPos(gui.MouseX(), gui.MouseY())
        FillMenu(menu, SpawnName)
        menu:Open()
    end
    WeaponMenu:BuildList()
    WeaponMenu:StretchToParent(0,25,0,0)
end

FAdmin.StartHooks["Restrict"] = function()
    FAdmin.Access.AddPrivilege("Restrict", 3)
    FAdmin.ScoreBoard.Server:AddPlayerAction("Restrict weapons", "fadmin/icons/weapon", Color(0, 155, 0, 255), function(ply) return FAdmin.Access.PlayerHasPrivilege(ply, "Restrict") end, RestrictWeaponMenu)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/serversettings/cl_init.lua",[=[
local function SetLimits()
    local frame = vgui.Create("DFrame")
    frame:SetTitle("Set Limits")
    frame:SetSize(300, 460)
    frame:Center()
    frame:SetVisible(true)
    frame:MakePopup()

    local PanelList = vgui.Create("DPanelList", frame)
    PanelList:StretchToParent(5, 25, 5, 5)
    PanelList:EnableVerticalScrollbar(true)

    local Form = vgui.Create("DForm", PanelList)
    Form:SetName("")

    local Settings = util.KeyValuesToTable(file.Read("gamemodes/sandbox/sandbox.txt", "GAME")) -- All SBox limits are in here :D
    for _, v in SortedPairs(Settings.settings or {}) do
        if v.type == "Numeric" then
            local left, _ = Form:NumberWang(v.text, nil, v.low or 0, v.high or 1000, v.decimals or 0)
            left:SetFloatValue(GetConVar(v.name):GetFloat())
            left:SetValue(GetConVar(v.name):GetFloat())

            function left:OnValueChanged(val)
                if val == GetConVar(v.name):GetFloat() then
                    return
                end
                RunConsoleCommand("_FAdmin", "ServerSetting", v.name, val)
            end
        end
    end
    PanelList:AddItem(Form)
end

FAdmin.StartHooks["ServerSettings"] = function()
    FAdmin.Access.AddPrivilege("ServerSetting", 2)

    local sbox_godmode = GetConVar("sbox_godmode")
    FAdmin.ScoreBoard.Server:AddServerSetting(function() return (sbox_godmode:GetBool() and "Disable" or "Enable") .. " global god mode" end,
    function() return "fadmin/icons/god", sbox_godmode:GetBool() and "fadmin/icons/disable" end,
    Color(0, 0, 155, 255), function(ply) return FAdmin.Access.PlayerHasPrivilege(ply, "ServerSetting") end, function(button)
        local val = sbox_godmode:GetBool()

        button:SetImage2((not val and "fadmin/icons/disable") or "null")
        button:SetText((not val and "Disable" or "Enable") .. " global god mode")
        button:GetParent():InvalidateLayout()

        RunConsoleCommand("_FAdmin", "ServerSetting", "sbox_godmode", val and 0 or 1)
    end)

    local sbox_playershurtplayers = GetConVar("sbox_playershurtplayers")
    FAdmin.ScoreBoard.Server:AddServerSetting(function() return (sbox_playershurtplayers:GetBool() and "Disable" or "Enable") .. " player vs player damage" end,
    function() return "fadmin/icons/weapon", sbox_playershurtplayers:GetBool() and "fadmin/icons/disable" end,
    Color(0, 0, 155, 255), function(ply) return FAdmin.Access.PlayerHasPrivilege(ply, "ServerSetting") end, function(button)
        local val = sbox_playershurtplayers:GetBool()

        button:SetImage2(not val and "fadmin/icons/disable" or "null")
        button:SetText((not val and "Disable" or "Enable") .. " player vs player damage")
        button:GetParent():InvalidateLayout()

        RunConsoleCommand("_FAdmin", "ServerSetting", "sbox_playershurtplayers", val and 0 or 1)
    end)

    local sbox_noclip = GetConVar("sbox_noclip")
    FAdmin.ScoreBoard.Server:AddServerSetting(function() return (sbox_noclip:GetBool() and "Disable" or "Enable") .. " global noclip" end,
    function() return "fadmin/icons/noclip", sbox_noclip:GetBool() and "fadmin/icons/disable" end,
    Color(0, 0, 155, 255), function(ply) return FAdmin.Access.PlayerHasPrivilege(ply, "ServerSetting") end, function(button)
        local val = sbox_noclip:GetBool()

        button:SetImage2(not val and "fadmin/icons/disable" or "null")
        button:SetText((not val and "Disable" or "Enable") .. " global noclip")
        button:GetParent():InvalidateLayout()

        RunConsoleCommand("_FAdmin", "ServerSetting", "sbox_noclip", val and 0 or 1)
    end)


    FAdmin.ScoreBoard.Server:AddServerSetting("Set server limits", "fadmin/icons/serversetting", Color(0, 0, 155, 255), true, SetLimits)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/sh_fadmin_darkrp.lua",[=[
FAdmin = FAdmin or {}

FAdmin.PlayerActions = FAdmin.PlayerActions or {}
FAdmin.StartHooks = FAdmin.StartHooks or {}

--[[

Utilities!

]]
function FAdmin.FindPlayer(info)
    if not info then return nil end
    local pls = player.GetAll()
    local found = {}

    if string.lower(info) == "*" or string.lower(info) == "<all>" then return pls end

    local InfoPlayers = {}
    for A in string.gmatch(info .. ";", "([a-zA-Z0-9:_.]*)[;(,%s)%c]") do
        if A ~= "" then
            table.insert(InfoPlayers, A)
        end
    end

    for _, PlayerInfo in ipairs(InfoPlayers) do
        -- Playerinfo is always to be treated as UserID when it's a number
        -- otherwise people with numbers in their names could get confused with UserID's of other players
        if tonumber(PlayerInfo) then
            if IsValid(Player(PlayerInfo)) and not found[Player(PlayerInfo)] then
                found[Player(PlayerInfo)] = true
            end
            continue
        end

        for _, v in ipairs(pls) do
            -- Find by Steam ID
            if (PlayerInfo == v:SteamID() or v:SteamID() == "UNKNOWN") and not found[v] then
                found[v] = true
            end

            -- Find by Partial Nick
            if string.find(string.lower(v:Nick()), string.lower(tostring(PlayerInfo)), 1, true) ~= nil and not found[v] then
                found[v] = true
            end

            if v.SteamName and string.find(string.lower(v:SteamName()), string.lower(tostring(PlayerInfo)), 1, true) ~= nil and not found[v] then
                found[v] = true
            end
        end
    end

    local players = {}
    local empty = true
    for k in pairs(found or {}) do
        empty = false
        table.insert(players, k)
    end
    return not empty and players or nil
end

function FAdmin.SteamToProfile(ply) -- Thanks decodaman
    return "https://steamcommunity.com/profiles/" .. (ply:SteamID64() or "BOT")
end

--[[
    FAdmin global settings
]]
FAdmin.GlobalSetting = FAdmin.GlobalSetting or {}


--[[Dependency solver:
    Many plugins are dependant of one another.
    To prevent plugins calling functions from other plugins that haven't been opened yet
    there will be a hook that is called when all plugins are loaded.
    This way there will be no hassle with which plugin loads first, which one next etc.
]]
timer.Simple(0, function()
    for k in pairs(FAdmin.StartHooks) do if not isstring(k) then FAdmin.StartHooks[k] = nil end end
    for _, v in SortedPairs(FAdmin.StartHooks) do
        v()
    end
end)
]=])
A("gamemodes/","darkrp/gamemode/modules/fpp/cl_fpp.lua",[=[
include("pp/sh_settings.lua")
include("pp/client/menu.lua")
include("pp/client/hud.lua")
include("pp/client/buddies.lua")
include("pp/client/ownability.lua")
include("pp/sh_cppi.lua")
]=])
A("gamemodes/","darkrp/gamemode/modules/fpp/pp/client/buddies.lua",[=[
FPP = FPP or {}

--Make buddies if not there
sql.Query("CREATE TABLE IF NOT EXISTS FPP_Buddies('steamid' TEXT NOT NULL, 'name' TEXT NOT NULL, 'physgun' INTEGER NOT NULL, 'gravgun' INTEGER NOT NULL, 'toolgun' INTEGER NOT NULL, 'playeruse' INTEGER NOT NULL, 'entitydamage' INTEGER NOT NULL, PRIMARY KEY('steamid'));")

FPP.Buddies = {}
function FPP.LoadBuddies()
    local data = sql.Query("SELECT * FROM FPP_Buddies")
    for _, v in ipairs(data or {}) do
        FPP.Buddies[v.steamid] = {name = v.name, physgun = v.physgun, gravgun = v.gravgun, toolgun = v.toolgun, playeruse = v.playeruse, entitydamage = v.entitydamage} --Put all the buddies in the table
        for _, ply in ipairs(player.GetAll()) do --If the buddies are in the server then add them serverside
            if ply:SteamID() == v.steamid then
                -- update the name
                sql.Query("UPDATE FPP_Buddies SET name = " .. sql.SQLStr(ply:Nick()) .. " WHERE steamid = " .. sql.SQLStr(v.steamid) .. ";")
                FPP.Buddies[v.steamid].name = ply:Nick()
                RunConsoleCommand("FPP_SetBuddy", ply:UserID(), v.physgun, v.gravgun, v.toolgun, v.playeruse, v.entitydamage)
            end
        end
    end
end
hook.Add("InitPostEntity", "FPP_Start", FPP.LoadBuddies)

function FPP.SaveBuddy(SteamID, Name, Type, value)
    if Type == "remove" then
        FPP.Buddies[SteamID] = nil
        sql.Query("DELETE FROM FPP_Buddies WHERE steamid = " .. sql.SQLStr(SteamID) .. ";")
        for _, v in ipairs(player.GetAll()) do
            if v:SteamID() == SteamID then
                RunConsoleCommand("FPP_SetBuddy", v:UserID(), "0", "0", "0", "0", "0")
            end
        end
        return
    end

    FPP.Buddies[SteamID] = FPP.Buddies[SteamID] or {name = Name, physgun = 0, gravgun = 0, toolgun = 0, playeruse = 0, entitydamage = 0} -- Create if not there
    FPP.Buddies[SteamID][Type] = value

    local data = sql.Query("SELECT * FROM FPP_Buddies WHERE steamid = " .. sql.SQLStr(SteamID) .. ";")
    if data then
        sql.Query("UPDATE FPP_Buddies SET " .. Type .. " = " .. value .. " WHERE steamid = " .. sql.SQLStr(SteamID) .. ";")
        -- Oi! update the name!
        sql.Query("UPDATE FPP_Buddies SET name = " .. sql.SQLStr(Name) .. " WHERE steamid = " .. sql.SQLStr(SteamID) .. ";")
        FPP.Buddies[SteamID].name = Name
    else
        sql.Query("INSERT INTO FPP_Buddies VALUES(" .. sql.SQLStr(SteamID) .. ", " .. sql.SQLStr(Name) .. ", " .. FPP.Buddies[SteamID].physgun .. ", " .. FPP.Buddies[SteamID].gravgun .. ", " .. FPP.Buddies[SteamID].toolgun .. ", " .. FPP.Buddies[SteamID].playeruse .. ", " .. FPP.Buddies[SteamID].entitydamage .. ");")
    end

    --Let the server know of your changes
    for _, v in ipairs(player.GetAll()) do
        if v:SteamID() == SteamID then -- If the person you're adding is in the server then add him serverside
            RunConsoleCommand("FPP_SetBuddy", v:UserID(), FPP.Buddies[SteamID].physgun, FPP.Buddies[SteamID].gravgun, FPP.Buddies[SteamID].toolgun, FPP.Buddies[SteamID].playeruse, FPP.Buddies[SteamID].entitydamage)
            --Don't break because there can be people(bots actually) with the same steam ID
        end
    end

    local ShouldRemove = true -- Remove the buddy if he isn't buddy in anything anymore
    for _, v in pairs(FPP.Buddies[SteamID]) do
        if v == 1 or v == "1" then
            ShouldRemove = false
            break
        end
    end

    if ShouldRemove then -- If everything = 0 then he's not your friend anymore
        FPP.Buddies[SteamID] = nil
        sql.Query("DELETE FROM FPP_Buddies WHERE steamid = " .. sql.SQLStr(SteamID) .. ";")
        for _, v in ipairs(player.GetAll()) do
            if v:SteamID() == SteamID then
                RunConsoleCommand("FPP_SetBuddy", v:UserID(), "0", "0", "0", "0", "0")
            end
        end
    end
end

function FPP.NewBuddy(um)
    local ply = um:ReadEntity()

    if not IsValid(ply) or not ply:IsPlayer() then return end
    local SteamID = ply:SteamID()

    local data = sql.Query("SELECT * FROM FPP_Buddies")
    for _, v in ipairs(data or {}) do
        -- make the player buddy if they're in your buddies list
        if v.steamid ~= SteamID then continue end

        RunConsoleCommand("FPP_SetBuddy", ply:UserID(), v.physgun, v.gravgun, v.toolgun, v.playeruse, v.entitydamage)
        -- update the name
        sql.Query("UPDATE FPP_Buddies SET name = " .. sql.SQLStr(ply:Nick()) .. " WHERE steamid = " .. sql.SQLStr(SteamID) .. ";")
        FPP.Buddies[SteamID] = FPP.Buddies[SteamID] or {}
        FPP.Buddies[SteamID].name = ply:Nick()
    end
end
usermessage.Hook("FPP_CheckBuddy", FPP.NewBuddy)
]=])
A("gamemodes/","darkrp/gamemode/modules/fpp/pp/client/hud.lua",[=[
FPP = FPP or {}

surface.CreateFont("TabLarge", {
    size = 17,
    weight = 700,
    antialias = true,
    shadow = false,
    font = "Trebuchet MS"})

hook.Add("CanTool", "FPP_CL_CanTool", function(ply, trace, tool) -- Prevent client from SEEING his toolgun shoot while it doesn't shoot serverside.
    if IsValid(trace.Entity) and not FPP.canTouchEnt(trace.Entity, "Toolgun") then
        return false
    end
end)

-- This looks weird, but whenever a client touches an ent he can't touch, without the code it'll look like he picked it up. WITH the code it really looks like he can't
-- besides, when the client CAN pick up a prop, it also looks like he can.
hook.Add("PhysgunPickup", "FPP_CL_PhysgunPickup", function(ply, ent)
    if not FPP.canTouchEnt(ent, "Physgun") then
        return false
    end
end)

-- Makes sure the client doesn't think they can punt props
hook.Add("GravGunPunt", "FPP_CL_GravGunPunt", function(ply, ent)
    if tobool(FPP.Settings.FPP_GRAVGUN1.noshooting) then return false end
    if IsValid(ent) and not FPP.canTouchEnt(ent, "Gravgun") then
        return false
    end
end)

local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local surface_SetDrawColor = surface.SetDrawColor

local draw_SimpleText = draw.SimpleText
local draw_DrawText = draw.DrawText
local draw_RoundedBox = draw.RoundedBox

local HUDNote_c = 0
local HUDNote_i = 1
local HUDNotes = {}

-- Notify ripped off the Sandbox notify, changed to my likings
function FPP.AddNotify(str, type, total_time)
    local tab = {}
    tab.text    = str
    tab.recv    = SysTime()
    tab.velx    = 0
    tab.vely    = -5
    tab.time_visible = total_time ~= 0 and total_time or 6
    surface_SetFont( "TabLarge" )
    local w = surface_GetTextSize( str )

    tab.x       = ScrW() / 2 + w * 0.5 + (ScrW() / 20)
    tab.y       = ScrH()
    tab.a       = 255

    if type then
        tab.type = true
    else
        tab.type = false
    end

    table.insert( HUDNotes, tab )

    HUDNote_c = HUDNote_c + 1
    HUDNote_i = HUDNote_i + 1

    local ply = LocalPlayer()

    if not IsValid(ply) then return end -- I honestly got this error
    ply:EmitSound("npc/turret_floor/click1.wav", 10, 100)
end

usermessage.Hook("FPP_Notify", function(u) FPP.AddNotify(u:ReadString(), u:ReadBool(), u:ReadFloat()) end)

-- SUNSET PERF 30/10/2026 : 6 Color() neuves par notification et par image. Memes valeurs (Color()
-- plafonne a 255) ecrites dans une couleur reutilisee : chaque couleur est lue tout de suite par le dessin.
local colNotice = Color(0, 0, 0, 0)
local function NoticeColor(r, g, b, a)
    colNotice.r, colNotice.g, colNotice.b, colNotice.a = math.min(tonumber(r), 255), math.min(tonumber(g), 255), math.min(tonumber(b), 255), math.min(tonumber(a), 255)
    return colNotice
end

local function DrawNotice(k, v, i)

    local H = ScrH() / 1024
    local x = v.x - 75 * H
    local y = v.y - 20 * H - 2

    surface_SetFont( "TabLarge" )
    local w, h = surface_GetTextSize( v.text )

    w = w
    h = h + 10

    if v.type then
        draw_RoundedBox(4, x - w - h + 16, y - 8, w + h, h, NoticeColor(30, 100, 30, v.a * 0.4))
    else
        draw_RoundedBox(4, x - w - h + 16, y - 8, w + h, h, NoticeColor(100, 30, 30, v.a * 0.4))
    end

    -- Draw Icon

    surface_SetDrawColor( 255, 255, 255, v.a )

    draw_SimpleText(v.text, "TabLarge", x + 1, y + 1, NoticeColor(0, 0, 0, v.a * 0.8), TEXT_ALIGN_RIGHT)
    draw_SimpleText(v.text, "TabLarge", x - 1, y - 1, NoticeColor(0, 0, 0, v.a * 0.5), TEXT_ALIGN_RIGHT)
    draw_SimpleText(v.text, "TabLarge", x + 1, y - 1, NoticeColor(0, 0, 0, v.a * 0.6), TEXT_ALIGN_RIGHT)
    draw_SimpleText(v.text, "TabLarge", x - 1, y + 1, NoticeColor(0, 0, 0, v.a * 0.6), TEXT_ALIGN_RIGHT)
    draw_SimpleText(v.text, "TabLarge", x, y, NoticeColor(255, 255, 255, v.a), TEXT_ALIGN_RIGHT)

    local ideal_y = ScrH() - (HUDNote_c - i) * h
    local ideal_x = ScrW() / 2 + w * 0.5 + (ScrW() / 20)
    local timeleft = v.time_visible - (SysTime() - v.recv)

    -- Cartoon style about to go thing
    if (timeleft < 0.5) then
        ideal_x = ScrW() / 2 + w * 0.5 + 200
    end

    -- Gone!
    if (timeleft < 0.2) then
        ideal_y = ScrH() + 50
    end

    local spd = RealFrameTime() * 15
    v.y = v.y + v.vely * spd
    v.x = v.x + v.velx * spd
    local dist = ideal_y - v.y
    v.vely = v.vely + dist * spd * 1

    if (math.abs(dist) < 2 and math.abs(v.vely) < 0.1) then
        v.vely = 0
    end

    dist = ideal_x - v.x
    v.velx = v.velx + dist * spd * 1

    if math.abs(dist) < 2 and math.abs(v.velx) < 0.1 then
        v.velx = 0
    end

    -- Friction.. kind of FPS independant.
    v.velx = v.velx * (0.95 - RealFrameTime() * 8)
    v.vely = v.vely * (0.95 - RealFrameTime() * 8)
end

local weaponClassTouchTypes = {
    ["weapon_physgun"] = "Physgun",
    ["weapon_physcannon"] = "Gravgun",
    ["gmod_tool"] = "Toolgun",
}

local function FilterEntityTable(eyepos, t)
    local filtered = nil
    local filteredDistance = nil

    for i, ent in ipairs(t) do
        local class = ent:GetClass()
        if ent:IsWeapon() or ent:IsPlayer() or class == "viewmodel" then continue end

        -- Get the entity that is closest by
        local distance = ent:NearestPoint(eyepos):DistToSqr(eyepos)
        if filtered == nil or distance < filteredDistance then
            filtered = ent
            filteredDistance = distance
        end
    end

    return filtered
end

local boxBackground = Color(0, 0, 0, 110)
local canTouchTextColor = Color(0, 255, 0, 255)
local cannotTouchTextColor = Color(255, 0, 0, 255)

-- SUNSET PERF 21/12/2026 : capture client du 21/12 : 0,151 ms par image. Le rayon qui traverse toute la
-- carte (FindAlongRay sur 16 384 unites, puis le point le plus proche de chaque objet touche) etait refait
-- a chaque image pour une seule ligne de texte. Le texte est cherche 10 fois par seconde et dessine a
-- chaque image.
local ownerNext, ownerReason, ownerCanTouch, ownerW, ownerH = 0, nil, false, 0, 0

local function FindOwnerText(ply)
    local eyepos = ply:EyePos()
    -- SUNSET PERF 30/10/2026 : capture joueur du 30/10 : FPP_HUDPaint 102 Ko/s. Le bout du rayon est
    -- calcule dans le Vector neuf de Forward() (meme produit, meme addition composante par composante,
    -- l'addition ne depend pas de l'ordre ; FindAlongRay copie ses arguments) : 2 Vector de moins par image.
    local rayEnd = EyeAngles():Forward()
    rayEnd:Mul(16384)
    rayEnd:Add(eyepos)
    local LAEnt2 = ents.FindAlongRay(eyepos, rayEnd)

    local LAEnt = FilterEntityTable(eyepos, LAEnt2)
    if not IsValid(LAEnt) then return end
    -- Prevent being able to see ownership through walls
    local eyeTrace = ply:GetEyeTrace()
    -- GetEyeTrace can return nil before InitPostEntity
    if eyeTrace == nil then return end
    if eyeTrace.HitPos:DistToSqr(eyeTrace.StartPos) < LAEnt:NearestPoint(eyeTrace.StartPos):DistToSqr(eyeTrace.StartPos) then return end

    local weapon = ply:GetActiveWeapon()
    local class = weapon:IsValid() and weapon:GetClass() or ""

    local touchType = weaponClassTouchTypes[class] or "EntityDamage"
    local reason = FPP.entGetTouchReason(LAEnt, touchType)
    if not reason then return end
    local originalOwner = LAEnt:GetNW2String("FPP_OriginalOwner")
    originalOwner = originalOwner ~= "" and (" (previous owner: %s)"):format(originalOwner) or ""

    return reason .. originalOwner, FPP.canTouchEnt(LAEnt, touchType)
end

local function HUDPaint()
    if HUDNote_c > 0 or next(HUDNotes) ~= nil then
        local i = 0
        for k, v in pairs(HUDNotes) do
            if v ~= 0 then
                i = i + 1
                DrawNotice(k, v, i)
            end
        end

        for k, v in pairs(HUDNotes) do
            if v ~= 0 and v.recv + v.time_visible < SysTime() then
                HUDNotes[ k ] = 0
                HUDNote_c = HUDNote_c - 1
                if (HUDNote_c == 0) then HUDNotes = {} end
            end
        end
    end

    if FPP.getPrivateSetting("HideOwner") then return end

    --Show the owner:
    local ply = LocalPlayer()
    local now = RealTime()
    if now >= ownerNext then
        ownerNext = now + 0.1
        ownerReason, ownerCanTouch = FindOwnerText(ply)
        if ownerReason then
            surface_SetFont("Default")
            ownerW, ownerH = surface_GetTextSize(ownerReason)
        end
    end
    if not ownerReason then return end

    local w, h = ownerW, ownerH
    local col = ownerCanTouch and canTouchTextColor or cannotTouchTextColor
    local scrH = ScrH()

    draw_RoundedBox(4, 0, scrH / 2 - h - 2, w + 10, 20, boxBackground)
    draw_DrawText(ownerReason, "Default", 5, scrH / 2 - h, col, 0)
    surface_SetDrawColor(255, 255, 255, 255)
end
hook.Add("HUDPaint", "FPP_HUDPaint", HUDPaint)
]=])
A("gamemodes/","darkrp/gamemode/modules/fpp/pp/client/menu.lua",[=[
local AdminPanel
local EditGroupTools
local RetrieveRestrictedTool
local RetrieveBlockedModels
local BlockedLists = {}
local CatsOpened = {}
local ShowBlockedModels
FPP = FPP or {}

FPP.Groups = {}
FPP.GroupMembers = {}

net.Receive("FPP_Settings_Update", function()
    local skipK, skipS, value = net.ReadUInt(8), net.ReadUInt(8), net.ReadDouble()
    local K, S = 0, 0

    FPP.ForAllSettings(function(k, s)
        K = K + 1
        if K ~= skipK then return true end
        K, S = K - 1, S + 1
        if S ~= skipS then return end

        FPP.Settings[k][s] = value
    end)
end)

net.Receive("FPP_Settings", function()
    FPP.ForAllSettings(function(k, s, v)
        FPP.Settings[k][s] = net.ReadDouble()
    end)
end)

local canEditSettings = false
local canCleanup = false

local function updatePrivs()
    CAMI.PlayerHasAccess(LocalPlayer(), "FPP_Settings", function(b, _)
        canEditSettings = b
    end)

    CAMI.PlayerHasAccess(LocalPlayer(), "FPP_Cleanup", function(b, _)
        canCleanup = b
    end)
end
hook.Add("InitPostEntity", "FPP_Menu", updatePrivs)

local function nickSortedPlayers()
    local plys = player.GetAll()
    table.sort(plys, function(a,b) return a:Nick() < b:Nick() end)
    return plys
end

function FPP.AdminMenu(Panel)
    updatePrivs()
    AdminPanel = Panel
    AdminPanel:SetSize(100, 400)
    AdminPanel:Clear(true)

    AdminPanel.contents = AdminPanel.contents or vgui.Create("DListLayout")
    AdminPanel.contents:Clear()

    if not canEditSettings then
        AdminPanel.contents:Add(Label("You are not a superadmin\nThe changes you make will not have any effect."))
        local AmAdmin = AdminPanel.contents:Add("DButton")
        AmAdmin:SetText("Unlock buttons anyway")
        AmAdmin:SetTooltip("If you're REALLY not an admin it won't work")

        function AmAdmin:DoClick()
            AmAdmin:SetText("Buttons unlocked")
            AmAdmin:SetTooltip("The changes you make now DO have effect unless you're really not an admin")
            canEditSettings = true
        end
    end

    local function MakeOption(Name)
        local cat = AdminPanel.contents:Add("DCollapsibleCategory")
        cat:SetLabel(Name)
        cat:SetExpanded(CatsOpened[Name])
        cat.oldtoggle = cat.Toggle
        function cat:Toggle()
            self:oldtoggle()
            CatsOpened[Name] = cat:GetExpanded()
            AdminPanel:Toggle()
            timer.Simple(0, function() AdminPanel:Toggle() end)
        end

        local pan = vgui.Create("DListLayout")
        cat:SetContents(pan)
        return cat, pan
    end

    local function addchk(label, command, plist)
        local box = plist:Add("DCheckBoxLabel")
        box:SetText(label)
        box:SetDark(true)
        box:SetValue(tobool(FPP.Settings[command[1]][command[2]]))
        box.Button.Toggle = function()
            if not canEditSettings then return end--Hehe now you can't click it anymore non-admin!
            if box.Button:GetChecked() == nil or not box.Button:GetChecked() then
                box.Button:SetValue( true )
            else
                box.Button:SetValue( false )
            end
            local tonum = {}
            tonum[false] = "0"
            tonum[true] = "1"
            RunConsoleCommand("FPP_Setting", command[1], command[2], tonum[box.Button:GetChecked()])
        end
    end

    local function addblock(pan, Type)
        local label = pan:Add("DLabel")
        label:SetText("\n" .. Type .. " black/whitelist entities:")
        label:SetTextColor(Color(0, 0, 0, 255))
        label:SizeToContents()

        local lview = pan:Add("DListView")
        lview:AddColumn("Entity")

        BlockedLists[string.lower(Type)] = lview
        RunConsoleCommand("FPP_sendblocked", Type)

        local RemoveSelected = pan:Add("DButton")
        RemoveSelected:SetText("Remove Selected items from the list")
        RemoveSelected:SetDisabled(not canEditSettings)
        RemoveSelected.DoClick = function()
            for k, v in pairs(lview.Lines) do
                if v:IsLineSelected() then
                    local text = v.text
                    timer.Simple(k / 10, function() RunConsoleCommand("FPP_RemoveBlocked", Type, text) end)
                    lview:RemoveLine(k)
                    lview:SetTall(17 + #lview:GetLines() * 17)
                    pan:InvalidateLayout()
                    pan:GetParent():GetParent():InvalidateLayout()
                end
            end
        end

        local AddLA = pan:Add("DButton")
        AddLA:SetText("Add the entity you're looking at")
        AddLA:SetDisabled(not canEditSettings)
        AddLA.DoClick = function()
            local ent = LocalPlayer():GetEyeTraceNoCursor().Entity
            if not IsValid(ent) then return end
            for _, v in pairs(lview.Lines) do
                if v.text == string.lower(ent:GetClass()) then return end
            end
            RunConsoleCommand("FPP_AddBlocked", Type, ent:GetClass())

            lview:AddLine(ent:GetClass()).text = ent:GetClass()
            lview:SetTall(17 + #lview:GetLines() * 17)
            pan:InvalidateLayout()
            pan:GetParent():GetParent():InvalidateLayout()
        end

        local AddManual = pan:Add("DButton")
        AddManual:SetText("Add entity manually")
        AddManual:SetDisabled(not canEditSettings)
        AddManual.DoClick = function()
            Derma_StringRequest("Enter entity manually", "Enter the classname of the entity you would like to add.", nil,
            function(a)
            RunConsoleCommand("FPP_AddBlocked", Type, a)
            end, function() end )
        end
    end

    local function addsldr(max, command, text, plist, decimals)
        local label = plist:Add("DLabel")
        label:SetText(text)
        label:SetTextColor(Color(0, 0, 0, 255))
        label:SizeToContents()

        local sldr = plist:Add("DNumSlider")
        sldr.Label:SetVisible(false)
        sldr:SetMinMax(0, max)
        decimals = decimals or 1
        sldr:SetDecimals(decimals)
        sldr:SetDark(true)
        sldr:SetValue(FPP.Settings[command[1]][command[2]])
        function sldr.Slider:OnMouseReleased()
            self:SetDragging(false)
            self:MouseCapture(false)
            if not canEditSettings then
                sldr:SetValue(FPP.Settings[command[1]][command[2]])
                return
            end
            RunConsoleCommand("FPP_Setting", command[1], command[2], sldr:GetValue())
        end

        function sldr.TextArea:OnEnter()
            if not canEditSettings then
                sldr:SetValue(FPP.Settings[command[1]][command[2]])
                return
            end
            RunConsoleCommand("FPP_Setting", command[1], command[2], sldr:GetValue())
        end

        local KnobMouseReleased = sldr.Slider.Knob.OnMouseReleased
        function sldr.Slider.Knob:OnMouseReleased(...)
            KnobMouseReleased(self, ...)
            sldr.Slider:OnMouseReleased()
        end
    end

    local _, general = MakeOption("General options")
    addchk("Freeze disconnected players's entities", {"FPP_GLOBALSETTINGS1", "freezedisconnected"}, general)
    addchk("Cleanup disconnected players's entities", {"FPP_GLOBALSETTINGS1", "cleanupdisconnected"}, general)
    addchk("Cleanup admin's entities on disconnect", {"FPP_GLOBALSETTINGS1", "cleanupadmin"}, general)
    addsldr(600, {"FPP_GLOBALSETTINGS1", "cleanupdisconnectedtime"}, "Deletion time", general, 0)
    addchk("Anti E2 mingery (mass killing with E2)", {"FPP_GLOBALSETTINGS1", "antie2minge"}, general)

    local delnow = general:Add("DButton")
    delnow:SetText("Delete disconnected players' entities")
    delnow:SetConsoleCommand("FPP_cleanup", "disconnected")
    delnow:SetDisabled(not canCleanup)

    local other = general:Add(Label("\nDelete player's entities:"))
    other:SizeToContents()
    other:SetTextColor(Color(0, 0, 0, 255))

    local areplayers = false
    for _, v in ipairs(nickSortedPlayers()) do
        if not IsValid(v) then continue end
        areplayers = true
        local rm = general:Add("DButton")
        rm:SetText(v:Nick())
        rm:SetConsoleCommand("FPP_Cleanup", v:UserID())
        rm:SetDisabled(not canCleanup)
    end
    if not areplayers then
        local nope = general:Add(Label("<No players available>"))
        nope:SizeToContents()
    end

    local _, antispam = MakeOption("Antispam options")
    addchk("Spam protection enabled on/off", {"FPP_ANTISPAM1", "toggle"}, antispam)
    addchk("Prevent spawning a prop in a prop", {"FPP_ANTISPAM1", "antispawninprop"}, antispam)
    addchk("Big prop spam protection", {"FPP_ANTISPAM1", "bigpropantispam"}, antispam)
    addsldr(10, {"FPP_ANTISPAM1", "bigpropwait"}, "Time (seconds) between spawning two big props", antispam)
    addsldr(10, {"FPP_ANTISPAM1", "smallpropdowngradecount"}, "Spawn delay (in fraction) to consider spam", antispam)
    addsldr(10, {"FPP_ANTISPAM1", "smallpropghostlimit"}, "How many props to spam before ghosting", antispam)
    addsldr(20, {"FPP_ANTISPAM1", "smallpropdenylimit"}, "How many props to spam before blocking", antispam)
    addsldr(10, {"FPP_ANTISPAM1", "duplicatorlimit"}, "How many duplications to spam before blocking", antispam)

    local _, physgun = MakeOption("Physgun options")
    addchk("Physgun protection enabled", {"FPP_PHYSGUN1", "toggle"}, physgun)
    addchk("Privileged users can physgun all entities", {"FPP_PHYSGUN1", "adminall"}, physgun)
    addchk("People can physgun world entities", {"FPP_PHYSGUN1", "worldprops"}, physgun)
    addchk("Admins can physgun world entities", {"FPP_PHYSGUN1", "adminworldprops"}, physgun)
    addchk("People can physgun blocked entities", {"FPP_PHYSGUN1", "canblocked"}, physgun)
    addchk("Admins can physgun blocked entities", {"FPP_PHYSGUN1", "admincanblocked"}, physgun)
    addchk("Physgun reload protection enabled", {"FPP_PHYSGUN1", "reloadprotection"}, physgun)
    addchk("The blocked list is a white list", {"FPP_PHYSGUN1", "iswhitelist"}, physgun)
    addblock(physgun, "Physgun1")

    local _, gravgun = MakeOption("Gravity gun options")
    addchk("Gravity gun protection enabled", {"FPP_GRAVGUN1", "toggle"}, gravgun)
    addchk("Privileged users can gravgun all entities", {"FPP_GRAVGUN1", "adminall"}, gravgun)
    addchk("People can gravgun world entities", {"FPP_GRAVGUN1", "worldprops"}, gravgun)
    addchk("Admins can gravgun world entities", {"FPP_GRAVGUN1", "adminworldprops"}, gravgun)
    addchk("People can gravgun blocked entities", {"FPP_GRAVGUN1", "canblocked"}, gravgun)
    addchk("Admins can gravgun blocked entities", {"FPP_GRAVGUN1", "admincanblocked"}, gravgun)
    addchk("People can't punt props", {"FPP_GRAVGUN1", "noshooting"}, gravgun)
    addchk("The blocked list is a white list", {"FPP_GRAVGUN1", "iswhitelist"}, gravgun)
    addblock(gravgun, "Gravgun1")

    local _, toolgun = MakeOption("Toolgun options")
    addchk("Toolgun protection enabled", {"FPP_TOOLGUN1", "toggle"}, toolgun)
    addchk("Admins can use tool all entities", {"FPP_TOOLGUN1", "adminall"}, toolgun)
    addchk("People can use tool on world entities", {"FPP_TOOLGUN1", "worldprops"}, toolgun)
    addchk("Admins can use tool on world entities", {"FPP_TOOLGUN1", "adminworldprops"}, toolgun)
    addchk("People can use tool on blocked entities", {"FPP_TOOLGUN1", "canblocked"}, toolgun)
    addchk("Admins can use tool on blocked entities", {"FPP_TOOLGUN1", "admincanblocked"}, toolgun)
    addchk("The blocked list is a white list", {"FPP_TOOLGUN1", "iswhitelist"}, toolgun)
    addblock(toolgun, "Toolgun1")

    addchk("Duplicator restriction (blocked list)", {"FPP_TOOLGUN1", "duplicatorprotect"}, toolgun)
    addchk("People can't duplicate weapons", {"FPP_TOOLGUN1", "duplicatenoweapons"}, toolgun)
    addchk("Duplicator blocked list is a white list", {"FPP_TOOLGUN1", "spawniswhitelist"}, toolgun)
    addchk("Admins can spawn blocked weapons", {"FPP_TOOLGUN1", "spawnadmincanweapon"}, toolgun)
    addchk("Admins can spawn blocked entities", {"FPP_TOOLGUN1", "spawnadmincanblocked"}, toolgun)
    addblock(toolgun, "Spawning1")

    local _, playeruse = MakeOption("Player use options")
    addchk("Use protection enabled", {"FPP_PLAYERUSE1", "toggle"}, playeruse)
    addchk("Privileged users can use all entities", {"FPP_PLAYERUSE1", "adminall"}, playeruse)
    addchk("People can use world entities", {"FPP_PLAYERUSE1", "worldprops"}, playeruse)
    addchk("Admins can use world entities", {"FPP_PLAYERUSE1", "adminworldprops"}, playeruse)
    addchk("People can use blocked entities", {"FPP_PLAYERUSE1", "canblocked"}, playeruse)
    addchk("Admins can use blocked entities", {"FPP_PLAYERUSE1", "admincanblocked"}, playeruse)
    addchk("The blocked list is a white list", {"FPP_PLAYERUSE1", "iswhitelist"}, playeruse)
    addblock(playeruse, "PlayerUse1")

    local _, damage = MakeOption("Entity damage options")
    local antiDMGLabel = Label("Prevents players from damaging other players' props")
    antiDMGLabel:SetTextColor(Color(0, 0, 0, 255))
    damage:Add(antiDMGLabel)

    addchk("Damage protection enabled", {"FPP_ENTITYDAMAGE1", "toggle"}, damage)
    addchk("Protect against damage by props", {"FPP_ENTITYDAMAGE1", "protectpropdamage"}, damage)
    addchk("Privileged users can damage all entities", {"FPP_ENTITYDAMAGE1", "adminall"}, damage)
    addchk("People can damage world entities", {"FPP_ENTITYDAMAGE1", "worldprops"}, damage)
    addchk("Admins can damage world entities", {"FPP_ENTITYDAMAGE1", "adminworldprops"}, damage)
    addchk("People can damage blocked entities", {"FPP_ENTITYDAMAGE1", "canblocked"}, damage)
    addchk("Admins can damage blocked entities", {"FPP_ENTITYDAMAGE1", "admincanblocked"}, damage)
    addchk("The blocked list is a white list", {"FPP_ENTITYDAMAGE1", "iswhitelist"}, damage)
    addblock(damage, "EntityDamage1")

    local _, blockedmodels = MakeOption("Blocked models options")
    local BlockedModelsLabel = blockedmodels:Add("DLabel")
    BlockedModelsLabel:SetText("\nTo add a model in the blocked models list:\nOpen the spawn menu, right click a prop and\nadd it to the blocked list")
    BlockedModelsLabel:SetTextColor(Color(0, 0, 0, 255))
    BlockedModelsLabel:SizeToContents()

    addchk("Blocked models enabled", {"FPP_BLOCKMODELSETTINGS1", "toggle"}, blockedmodels)
    addchk("Apply to props only", {"FPP_BLOCKMODELSETTINGS1", "propsonly"}, blockedmodels)
    addchk("The blocked models list is a white list", {"FPP_BLOCKMODELSETTINGS1", "iswhitelist"}, blockedmodels)

    local BlockedModelsAddLA = blockedmodels:Add("DButton")
    BlockedModelsAddLA:SetText("Add model of entity you're looking at")
    function BlockedModelsAddLA:DoClick()
        if not IsValid(LocalPlayer():GetEyeTraceNoCursor().Entity) then return end
        RunConsoleCommand("FPP_AddBlockedModel", LocalPlayer():GetEyeTraceNoCursor().Entity:GetModel(), LocalPlayer():GetEyeTraceNoCursor().Entity:EntIndex())
    end

    local BlockedModelsList = blockedmodels:Add("DButton")
    BlockedModelsList:SetText("Show blocked models")
    BlockedModelsList:SetTooltip("If there are no models in the list THIS BUTTON WON'T DO ANYTHING")
    function BlockedModelsList:DoClick()
        RunConsoleCommand("FPP_sendblockedmodels")

        local frame = vgui.Create("DFrame")
        frame:MakePopup()
        frame:SetVisible(true)
        frame:SetSize(math.Min(1280, ScrW() - 100), math.Min(720, ScrH() - 100))
        frame:Center()
        frame:SetTitle(((tobool(FPP.Settings.FPP_BLOCKMODELSETTINGS1.iswhitelist) and "Allowed") or "Blocked") .. " models list")
        function frame:Close()
            ShowBlockedModels = nil
            self:Remove()
        end

        local Explanation = vgui.Create("DLabel", frame)
        Explanation:SetPos(5, 25)
        Explanation:SetText([[This is the list of props that are currently in the Blocked/Allowed props list.
        If this is a whitelist (set in settings), only the entities with the models in this list can be spawned
        If it's a blacklist, people will be able to spawn any model except for the ones in this list.

        To remove a model from the list, click the model in this list and click remove.
        To add a model to this list:
                - open your spawn menu (Q by default)
                - find the model in the props list
                - right click it
                - click "Add to blocked models"]])
        Explanation:SizeToContents()

        frame.pan = vgui.Create("DPanelList", frame)
        frame.pan:SetPos(5, 160)
        frame.pan:SetSize(frame:GetWide() - 10, frame:GetTall() - 165)
        frame.pan:EnableHorizontal(true)
        frame.pan:EnableVerticalScrollbar(true)
        frame.pan:SetSpacing(0)
        frame.pan:SetPadding(4)
        frame.pan:SetAutoSize(false)
        ShowBlockedModels = frame
    end

    local _, ToolRestrict = MakeOption("Tool restriction") --spawnmenu.GetTools()

    FPP.DtreeToolRestrict = ToolRestrict:Add(IsValid(FPP.DtreeToolRestrict) and FPP.DtreeToolRestrict or "DTree")
    FPP.multirestricttoollist = ToolRestrict:Add(IsValid(FPP.multirestricttoollist) and FPP.multirestricttoollist or "DListView")
    FPP.DtreeToolRestrict:SetVisible(true)
    FPP.DtreeToolRestrict:SetSize(0, 300)

    FPP.SELECTEDRESTRICTNODE = FPP.SELECTEDRESTRICTNODE or "weld"

    if not FPP.DtreeToolRestrict.Items then
        local nodeClick = function(self)
            FPP.SELECTEDRESTRICTNODE = self.Tool

            for k, v in pairs(weapons.Get("gmod_tool").Tool) do
                if not v.Mode or v.Mode ~= FPP.SELECTEDRESTRICTNODE then continue end
                --Add to DListView
                for a, b in pairs(FPP.multirestricttoollist:GetLines()) do
                    if b.Columns[1].Value == k then
                        return
                    end
                end
                FPP.multirestricttoollist:AddLine(k)
                return
            end
        end
        FPP.DtreeToolRestrict.Items = true
        for a, b in pairs(spawnmenu.GetTools()) do
            for c, d in pairs(spawnmenu.GetTools()[a].Items) do
                local addnodes = {}
                for _, f in pairs(spawnmenu.GetTools()[a].Items[c]) do
                    if istable(f) and string.find(f.Command or "", "gmod_tool") then
                        table.insert(addnodes, {f.Text, f.ItemName})
                    end
                end
                if #addnodes == 0 then continue end

                local node1 = FPP.DtreeToolRestrict:AddNode(d.ItemName)
                for _, f in pairs(addnodes) do
                    local node2 = node1:AddNode(f[1])
                    node2.Icon:SetImage("gui/silkicons/wrench")
                    node2.Tool = f[2]
                    node2.DoClick = nodeClick
                end
            end
        end
    end

    local SingleEditTool = ToolRestrict:Add("DButton")
    SingleEditTool:SetText("Edit/view selected tool restrictions")
    SingleEditTool:SetTooltip("Edit or view the restrictions of the selected tool!")
    SingleEditTool.DoClick = function()
        for k, v in pairs(weapons.Get("gmod_tool").Tool) do
            if v.Mode and v.Mode == FPP.SELECTEDRESTRICTNODE then
                RunConsoleCommand("FPP_SendRestrictTool", k)
                return
            end
        end
        SingleEditTool:SetText("No tool selected!")

        timer.Simple(1, function()
            if IsValid(SingleEditTool) then
                SingleEditTool:SetText("Edit/view selected tool's restrictions")
            end
        end)
    end

    local multiToolEditLabel = Label("\nMultiple tool editor.\nAdd tools in this list by clicking on them,\nthen click \"Edit multiple tools\"\nto edit multiple tools at once!")
    multiToolEditLabel:SetTextColor(Color(0, 0, 0, 255))
    local EditToolListLabel = ToolRestrict:Add(multiToolEditLabel)
    EditToolListLabel:SizeToContents()

    if #FPP.multirestricttoollist.Columns ~= 1 then
        FPP.multirestricttoollist:AddColumn("Tool names")
    end

    FPP.multirestricttoollist:SetTall(150)
    function FPP.multirestricttoollist:OnClickLine(line)
        line:SetSelected(true)
        FPP.multirestricttoollist:RemoveLine(FPP.multirestricttoollist:GetSelectedLine())
    end

    local StartEditMultiTool = ToolRestrict:Add("DButton")
    StartEditMultiTool:SetText("Edit multiple tools")
    StartEditMultiTool:SetTooltip("Start editing the tools in above list!")
    StartEditMultiTool:SetDisabled(not canEditSettings)
    StartEditMultiTool.DoClick = function()
        local lines = FPP.multirestricttoollist:GetLines()
        local EditTable = {}
        if #lines > 0 then
            for _, v in ipairs(lines) do
                table.insert(EditTable, v.Columns[1].Value)
            end
            RetrieveRestrictedTool(EditTable)

            return
        end

        StartEditMultiTool:SetText("List is empty!")


        timer.Simple(1, function()
            if IsValid(StartEditMultiTool) then
                StartEditMultiTool:SetText("Edit multiple tools")
            end
        end)
    end

    local _, GroupRestrict = MakeOption("Group tool restriction")

    local pressLoadFirstLabel = Label("Press \"Load groups and members\" first!")
    pressLoadFirstLabel:SetTextColor(Color(0, 0, 0, 255))
    local PressLoadFirst = GroupRestrict:Add(pressLoadFirstLabel)
    local  membersLabel = Label("Group Members: NOTE: People who have the\nusergroup that matches with this group\nare automatically in this group!")
    membersLabel:SizeToContents()
    membersLabel:SetTextColor(Color(0, 0, 0, 255))
    GroupRestrict:Add(membersLabel)

    local LoadGroups = GroupRestrict:Add("DButton")
    LoadGroups:SetText("Load groups and members")
    LoadGroups.DoClick = function()
        RunConsoleCommand("FPP_SendGroups")
        RunConsoleCommand("FPP_SendGroupMembers")
        PressLoadFirst:SetText("Groups loaded!")
    end

    local ChkAllowDefault
    local GroupList = GroupRestrict:Add("DListView")
    GroupList:AddColumn("Group names")
    GroupList:SetSize(0, 100)
    function GroupList:OnClickLine(line)
        self:ClearSelection()
        line:SetSelected(true)
        ChkAllowDefault:SetValue(FPP.Groups[GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue()].allowdefault)
    end

    ChkAllowDefault = GroupRestrict:Add("DCheckBoxLabel")
    ChkAllowDefault:SetText("Allow all tools by default")
    ChkAllowDefault:SetDark(true)
    ChkAllowDefault:SetTooltip([[Ticked: All tools are allowed, EXCEPT for the tools in the tool list
    Unticked: NO tools will be allowed, EXCEPT for the tools in the tool list]])
    if GroupList:GetSelectedLine() and FPP.Groups[GroupList:GetSelectedLine().Columns[1]:GetValue()] then
        ChkAllowDefault:SetValue(FPP.Groups[GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue()].allowdefault)
    end
    ChkAllowDefault.Button.Toggle = function()
        local line = GroupList:GetSelectedLine()
        if not line then return end
        local value = 0
        if not ChkAllowDefault.Button:GetChecked() then value = 1 end
        local lineObj = GroupList:GetLine(line)
        RunConsoleCommand("FPP_ChangeGroupStatus", lineObj.Columns[1]:GetValue(), value)
        ChkAllowDefault.Button:SetValue(not ChkAllowDefault.Button:GetChecked())
    end

    local AddGroupBtn = GroupRestrict:Add("DButton")
    AddGroupBtn:SetText("Add a group")
    AddGroupBtn.DoClick = function()
        Derma_StringRequest("Name of the group", "What will be the name of the group?\nNOTE: YOU WILL NOT BE ABLE TO CHANGE THIS AFTERWARDS", "", function(text)
            RunConsoleCommand("FPP_AddGroup", text)
        end)
    end

    local RemGroupBtn = GroupRestrict:Add("DButton")
    RemGroupBtn:SetText("Remove selected group")
    RemGroupBtn.DoClick = function()
        if not GroupList:GetLine(GroupList:GetSelectedLine()) or not GroupList:GetLine(GroupList:GetSelectedLine()).Columns
        or not GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue() then
            LocalPlayer():ChatPrint("No item selected!")
            return
        end
        RunConsoleCommand("FPP_RemoveGroup", GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue())
        GroupList:RemoveLine(GroupList:GetSelectedLine())
        PressLoadFirst:SetText("List might be corrupted, reload is recommended")
    end

    local EditGroupBtn = GroupRestrict:Add("DButton")
    EditGroupBtn:SetText("Edit selected group's tools")
    EditGroupBtn.DoClick = function()
        if not GroupList:GetLine(GroupList:GetSelectedLine()) or not GroupList:GetLine(GroupList:GetSelectedLine()).Columns
        or not GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue() then
            LocalPlayer():ChatPrint("No item selected!")
            return
        end
        EditGroupTools(GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue())
    end

    local groupMemLabel = Label("Group Members:")
    groupMemLabel:SetTextColor(Color(0, 0, 0, 255))
    GroupRestrict:Add(groupMemLabel)
    local GroupMembers = GroupRestrict:Add("DListView")
    GroupMembers:AddColumn("SteamID")
    GroupMembers:AddColumn("Name")
    GroupMembers:AddColumn("Member of")
    GroupMembers:SetSize(0, 150)

    local AddPerson = GroupRestrict:Add("DButton")
    AddPerson:SetText("Change group of this person to selected")
    AddPerson.DoClick = function()
        if not GroupList:GetLine(GroupList:GetSelectedLine()) or not GroupList:GetLine(GroupList:GetSelectedLine()).Columns
        or not GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue() then
            LocalPlayer():ChatPrint("No item selected!")
            return
        end

        for k, v in pairs(GroupMembers:GetSelected()) do
            timer.Simple(k / 10, function() RunConsoleCommand("FPP_SetPlayerGroup", v.Columns[1]:GetValue(), GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue()) end)
        end
    end

    local AddPersonManual = GroupRestrict:Add("DButton")
    AddPersonManual:SetText("Add person/SteamID to selected group")
    AddPersonManual.DoClick = function()
        if not GroupList:GetLine(GroupList:GetSelectedLine()) or not GroupList:GetLine(GroupList:GetSelectedLine()).Columns
        or not GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue() then
            LocalPlayer():ChatPrint("No item selected!")
            return
        end

        local menu = DermaMenu()
        menu:SetPos(gui.MouseX(), gui.MouseY())

        for _, b in ipairs(player.GetAll()) do
            if not IsValid(b) then continue end
            menu:AddOption(b:Nick(), function()
                RunConsoleCommand("FPP_SetPlayerGroup", b:UserID(), GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue())
                PressLoadFirst:SetText("List might be corrupted, reload is recommended")
            end)
        end

        menu:AddOption("other...", function()
            Derma_StringRequest("Enter steam ID", "Enter the Steam ID of the person you would like to add to this group.", "", function(text)
                RunConsoleCommand("FPP_SetPlayerGroup", text, GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue())
            end)
        end)
        menu:Open()
    end

    local function RetrieveGroups(len)
        FPP.Groups = net.ReadTable()
        GroupList:Clear()
        for k, _ in pairs(FPP.Groups) do
            GroupList:AddLine(k)
        end
        GroupList:SelectFirstItem()
        if #FPP.Groups == 0 then return end
        ChkAllowDefault:SetValue(FPP.Groups[GroupList:GetLine(GroupList:GetSelectedLine()).Columns[1]:GetValue()].allowdefault)
    end
    net.Receive("FPP_Groups", RetrieveGroups)

    local function RetrieveGroupMembers(len)
        FPP.GroupMembers = net.ReadTable()
        GroupMembers:Clear()
        for k, v in pairs(FPP.GroupMembers) do
            local name = "Unknown"
            for _, ply in ipairs(player.GetAll()) do
                if ply:SteamID() == k then
                    name = ply:Nick()
                    break
                end
            end
            GroupMembers:AddLine(k, name, v)
        end
        GroupMembers:SelectFirstItem()
    end
    net.Receive("FPP_GroupMembers", RetrieveGroupMembers)

    local lbl = Label("\nFalco's Prop Protection\nMade by Falco A.K.A. FPtje")
    lbl:SizeToContents()
    lbl:SetTextColor(Color(0, 0, 0, 255))
    AdminPanel.contents:Add(lbl)
    AdminPanel:SetContents(AdminPanel.contents)
    AdminPanel:Dock(FILL)
end

RetrieveBlockedModels = function(len)
    if not ShowBlockedModels then return end
    local data = net.ReadData(len)

    local models = string.Explode('\0', util.Decompress(data))

    for _, model in pairs(models) do
        local Icon = vgui.Create("SpawnIcon", ShowBlockedModels.pan)
        Icon:SetModel(model, 1)
        Icon:SetSize(64, 64)
        Icon.DoClick = function()
            local menu = DermaMenu()
            menu:AddOption("Remove from FPP blocked models list", function() -- I use a DMenu so people don't accidentally click the wrong icon and go FFFUUU
                RunConsoleCommand("FPP_RemoveBlockedModel", model)
                Icon:Remove()
                ShowBlockedModels.pan:InvalidateLayout()
            end)
            menu:Open()
        end
        ShowBlockedModels.pan:AddItem(Icon)
    end
end
net.Receive("FPP_BlockedModels", RetrieveBlockedModels)

RetrieveRestrictedTool = function(um)
    local tool, admin, Teams = um, 0, {}--Settings when it's not a usermessage
    if not istable(um) then
        tool = net.ReadString()
        admin = net.ReadUInt(2)
        local teamCount = net.ReadUInt(10)

        for i = 1, teamCount do
            Teams[net.ReadUInt(10)] = true
        end
    end

    local frame = vgui.Create("DFrame")
    if istable(tool) then
        frame:SetTitle("Edit multiple tools' restrictions")
    else
        frame:SetTitle("Edit/view " .. tool .. " restrictions")
    end
    frame:MakePopup()
    frame:SetVisible( true )
    frame:SetSize(250, 400)
    frame:Center()

    local pan = vgui.Create("DPanelList", frame)
    pan:SetPos(10, 30)
    pan:SetSize(230, 1)
    pan:SetSpacing(5)
    pan:EnableHorizontal(false)
    pan:EnableVerticalScrollbar(true)
    pan:SetAutoSize(true)

    local adminsCHKboxes = {}

    adminsCHKboxes[1] = vgui.Create("DCheckBoxLabel")
    adminsCHKboxes[1]:SetText("for everyone")
    adminsCHKboxes[1].GoodValue = 0
    if admin == 0 then
        adminsCHKboxes[1].Button:SetValue(1)
    end
    pan:AddItem(adminsCHKboxes[1])

    adminsCHKboxes[2] = vgui.Create("DCheckBoxLabel")
    adminsCHKboxes[2]:SetText("Admin only")
    adminsCHKboxes[2].GoodValue = 1
    if admin == 1 then
        adminsCHKboxes[2].Button:SetValue(1)
    end
    pan:AddItem(adminsCHKboxes[2])

    adminsCHKboxes[3] = vgui.Create("DCheckBoxLabel")
    adminsCHKboxes[3]:SetText("Superadmin only")
    adminsCHKboxes[3].GoodValue = 2
    if admin == 2 then
        adminsCHKboxes[3].Button:SetValue(1)
    end
    pan:AddItem(adminsCHKboxes[3])

    for k in pairs(adminsCHKboxes) do
        adminsCHKboxes[k].Button.Toggle = function()
            if adminsCHKboxes[k].Button:GetChecked() then
                return false -- You can't turn a checkbox off
            end
            for a in pairs(adminsCHKboxes) do
                adminsCHKboxes[a].Button:SetValue(false)
            end
            adminsCHKboxes[k].Button:SetValue(true)
            if not istable(tool) then
                RunConsoleCommand("FPP_restricttool", tool, "admin", adminsCHKboxes[k].GoodValue)
            else
                local i = 0
                for _, b in pairs(tool) do
                    i = i + 1
                    timer.Simple(i / 10, function() -- Timer to prevent lag of executing multiple commands at the same time.
                        RunConsoleCommand("FPP_restricttool", b, "admin", adminsCHKboxes[k].GoodValue)
                    end)
                end
            end
        end
    end

    local RestrictPlayerButton = vgui.Create("DButton", frame)
    RestrictPlayerButton:SetPos(10, #adminsCHKboxes * 20 + 35)
    RestrictPlayerButton:SetSize(230, 20)
    RestrictPlayerButton:SetText("Restrict per player")
    RestrictPlayerButton:SetTooltip[[Default: reset their privileges and let them use this/these tool(s) like anyone else
    Allow: Allow them to use this tool no matter what team/admin access the tool is restricted to
    Disallow: Disallow them to use this tool no matter what team/admin access the tool is restricted to]]

    RestrictPlayerButton.DoClick = function(self)
        local menu = DermaMenu(self)
        menu:SetPos(gui.MouseX(), gui.MouseY())

        for _, v in ipairs(player.GetAll()) do
            if not IsValid(v) then continue end
            local submenu = menu:AddSubMenu(v:Nick())


            submenu:AddOption( "Default", function()
                if not istable(tool) then
                    RunConsoleCommand("FPP_restricttoolplayer", tool, v:UserID(), 2)
                    return
                end
                for a, b in pairs(tool) do
                    timer.Simple(a / 10, function()
                        RunConsoleCommand("FPP_restricttoolplayer", b, v:UserID(), 2)
                    end)
                end
            end)


            submenu:AddOption( "Allow", function()
                if not istable(tool) then
                    RunConsoleCommand("FPP_restricttoolplayer", tool, v:UserID(), 1)
                    return
                end
                for a, b in pairs(tool) do
                    timer.Simple(a / 10, function()
                        RunConsoleCommand("FPP_restricttoolplayer", b, v:UserID(), 1)
                    end)
                end
            end)


            submenu:AddOption( "Disallow", function()
                if not istable(tool) then
                    RunConsoleCommand("FPP_restricttoolplayer", tool, v:UserID(), 0)
                end
                for a, b in pairs(tool) do
                    timer.Simple(a / 10, function()
                        RunConsoleCommand("FPP_restricttoolplayer", b, v:UserID(), 0)
                    end)
                end
            end)
        end
        menu:Open()
    end

    local Tpan = vgui.Create("DPanelList", frame)
    local count = #adminsCHKboxes
    Tpan:SetPos(10, count * 20 + 65)
    Tpan:SetSize(230, 325 - count * 20)
    Tpan:SetSpacing(5)
    Tpan:EnableHorizontal(false)
    Tpan:EnableVerticalScrollbar(true)

    for k, v in pairs(team.GetAllTeams()) do
        local chkbx = vgui.Create("DCheckBoxLabel")
        chkbx:SetText(v.Name)
        chkbx:SetDark(true)
        chkbx.Team = k
        chkbx.Button:SetValue(Teams[k])

        chkbx.Button.Toggle = function()
            if chkbx.Button:GetChecked() == nil or not chkbx.Button:GetChecked() then
                chkbx.Button:SetValue(true)
            else
                chkbx.Button:SetValue(false)
            end

            local tonum = {}
            tonum[false] = "0"
            tonum[true] = "1"
            if not istable(tool) then
                RunConsoleCommand("FPP_restricttool", tool, "team", chkbx.Team, tonum[chkbx.Button:GetChecked()] )
            else
                for a, b in pairs(tool) do
                    timer.Simple(a / 10, function()
                        RunConsoleCommand("FPP_restricttool", b, "team", chkbx.Team, tonum[chkbx.Button:GetChecked()])
                    end)
                end
            end
        end

        Tpan:AddItem(chkbx)
    end

end
net.Receive("FPP_RestrictedToolList", RetrieveRestrictedTool)

EditGroupTools = function(groupname)
    if not FPP.Groups[groupname] then return end
    local tools = FPP.Groups[groupname].tools
    local frame = vgui.Create("DFrame")
    frame:SetTitle("Edit tools of " .. groupname)
    frame:MakePopup()
    frame:SetVisible( true )
    frame:SetSize(640, 480)
    frame:Center()

    local GroupTools = vgui.Create("DListView", frame)
    GroupTools:SetPos(340, 25)
    GroupTools:SetSize(295, 450)
    GroupTools:AddColumn("Tools currently in " .. groupname)

    for _, v in pairs(tools or {}) do
        GroupTools:AddLine(v)
    end

    local SelectTool = Label("Select a tool or a folder", frame)
    SelectTool:SetPos(5, 25)
    SelectTool:SizeToContents()

    local ToolList = vgui.Create("DTree", frame)
    ToolList:SetPos(5, 45)
    ToolList:SetSize(300, 430)

    for a in pairs(spawnmenu.GetTools()) do
        for c,d in pairs(spawnmenu.GetTools()[a].Items) do
            local addnodes = {}
            for g, h in pairs(weapons.Get("gmod_tool").Tool) do
                if h.Category and h.Category == d.ItemName then
                    table.insert(addnodes, {h.Name, g})
                end
            end

            if #addnodes ~= 0 then
                local node1 = ToolList:AddNode(d.ItemName)
                node1.Tool = d.ItemName
                for _, f in pairs(addnodes) do
                    local node2 = node1:AddNode(f[1])
                    node2.Icon:SetImage("icon16/wrench.png")
                    node2.Tool = f[2]
                end
            end
        end
    end

    local AddTool = vgui.Create("DButton", frame)
    AddTool:SetPos(310, 45)
    AddTool:SetSize(25, 25)
    AddTool:SetText(">")
    AddTool.DoClick = function()

        if not ToolList.m_pSelectedItem then return end
        local SelectedTool = string.lower(ToolList.m_pSelectedItem.Tool)

        if not ToolList.m_pSelectedItem.ChildNodes then -- if it's not a folder
            for _, v in pairs(GroupTools:GetLines()) do
                if v.Columns[1]:GetValue() == SelectedTool then
                    return
                end
            end
            RunConsoleCommand("FPP_AddGroupTool", groupname, SelectedTool)
            GroupTools:AddLine(SelectedTool)
        else--if it's a folder:
            for k, v in pairs(ToolList.m_pSelectedItem.ChildNodes:GetChildren()) do
                local found = false
                for _, b in pairs(GroupTools:GetLines()) do
                    if b.Columns[1]:GetValue() == string.lower(v.Tool) then
                        found = true
                        break
                    end
                end
                if not found then
                    GroupTools:AddLine(string.lower(v.Tool))
                    timer.Simple(k / 10, function()
                        RunConsoleCommand("FPP_AddGroupTool", groupname, v.Tool)
                    end)
                end
            end
        end
    end

    local RemTool = vgui.Create("DButton", frame)
    RemTool:SetPos(310, 75)
    RemTool:SetSize(25, 25)
    RemTool:SetText("<")
    RemTool.DoClick = function()
        for k, v in pairs(GroupTools:GetSelected()) do
            local toolname = v.Columns[1]:GetValue()
            timer.Simple(k / 10, function()
                RunConsoleCommand("FPP_RemoveGroupTool", groupname, toolname)
            end)
            GroupTools:RemoveLine(v.m_iID)
        end
    end
end

local function retrieveblocked(um)
    local Type = string.lower(um:ReadString())
    if not BlockedLists[Type] then return end
    local text = um:ReadString()
    local line = BlockedLists[Type]:AddLine(text)
    line.text = text
    BlockedLists[Type]:SetTall(18 + #BlockedLists[Type]:GetLines() * 17)
end
usermessage.Hook("FPP_blockedlist", retrieveblocked)

local BuddiesPanel
function FPP.BuddiesMenu(Panel)
    BuddiesPanel = BuddiesPanel or Panel
    if not IsValid(BuddiesPanel) then return end

    Panel:ClearControls()
    BuddiesPanel:Clear()

    Panel:AddControl("Label", {Text = "\nBuddies menu\nNote: Your buddies are saved and will work in all servers with FPP\nThe buddies list includes players that aren't here\n\nYour buddies:"})
    local BuddiesList = vgui.Create("DListView")
    BuddiesList:AddColumn("Steam ID")
    BuddiesList:AddColumn("Name")
    BuddiesList:SetTall(150)
    BuddiesList:SetMultiSelect(false)
    BuddiesPanel:AddPanel(BuddiesList)
    for k, v in SortedPairsByMemberValue(FPP.Buddies, "name", false) do
        BuddiesList:AddLine(k, v.name)
    end
    BuddiesList:SelectFirstItem()

    local remove = vgui.Create("DButton")
    remove:SetText("Remove selected buddy")
    remove.DoClick = function()
        local line = BuddiesList:GetLine(BuddiesList:GetSelectedLine()) -- Select the only selected line
        if not line then return end
        FPP.SaveBuddy(line.Columns[1]:GetValue(), line.Columns[2]:GetValue(), "remove")
        FPP.BuddiesMenu(BuddiesPanel) -- Restart the entire menu
    end
    BuddiesPanel:AddPanel(remove)

    local edit = vgui.Create("DButton")
    edit:SetText("Edit selected buddy")
    edit.DoClick = function()
        local line = BuddiesList:GetLine(BuddiesList:GetSelectedLine()) -- Select the only selected line
        if not line then return end
        local tmp = FPP.Buddies[line.Columns[1]:GetValue()]
        if not tmp then return end
        local data = {tmp.physgun, tmp.gravgun, tmp.toolgun, tmp.playeruse, tmp.entitydamage}
        FPP.SetBuddyMenu(line.Columns[1]:GetValue(), line.Columns[2]:GetValue(), data)
    end
    BuddiesPanel:AddPanel(edit)

    local AddManual = vgui.Create("DButton")
    AddManual:SetText("Add steamID manually")
    AddManual.DoClick = function()
        Derma_StringRequest("Add buddy manually",
        "Please enter the SteamID of the player you want to add in your buddies list",
        "",
        function(ID)

            Derma_StringRequest("Name of buddy",
            "What is the name of this buddy? (You can enter any name, it will change the next time you meet in a server with FPP)",
            "",
            function(Name)
                FPP.SetBuddyMenu(ID, Name)
            end)
        end)
    end
    BuddiesPanel:AddPanel(AddManual)

    Panel:AddControl("Label", {Text = "\nAdd buddy:"})
    local AvailablePlayers = false
    for _, v in SortedPairs(player.GetAll(), function(a, b) return a:Nick() > b:Nick() end) do
        if not IsValid(v) then continue end
        local cantadd = false
        if v == LocalPlayer() then cantadd = true end
        for a in pairs(FPP.Buddies) do
            if a == v:SteamID() then
                cantadd = true
                break
            end
        end

        if not cantadd then
            local add = vgui.Create("DButton")
            add:SetText(v:Nick())
            add.DoClick = function()
                FPP.SetBuddyMenu(v:SteamID(), v:Nick())
            end
            BuddiesPanel:AddPanel(add)
            AvailablePlayers = true
        end
    end
    if not AvailablePlayers then
        Panel:AddControl("Label", {Text = "<No players available>"})
    end
end

function FPP.SetBuddyMenu(SteamID, Name, data)
    local frame = vgui.Create("DFrame")
    frame:SetTitle(Name)
    frame:MakePopup()
    frame:SetVisible( true )
    frame:SetSize(150, 130)
    frame:Center()

    local count = 1.5
    local function AddChk(name, Type, value)
        local box = vgui.Create("DCheckBoxLabel", frame)
        box:SetText(name .. " buddy")
        box:SetDark(true)

        box:SetPos(10, count * 20)
        count = count + 1
        box:SetValue(tobool(value))
        box.Button.Toggle = function()
            if box.Button:GetChecked() == nil or not box.Button:GetChecked() then
                box.Button:SetValue( true )
            else
                box.Button:SetValue( false )
            end
            local tonum = {}
            tonum[false] = 0
            tonum[true] = 1

            FPP.SaveBuddy(SteamID, Name, Type, tonum[box.Button:GetChecked()])
            FPP.BuddiesMenu(BuddiesPanel) -- Restart the entire menu
        end
        box:SizeToContents()
    end

    data = data or {0,0,0,0,0}
    AddChk("Physgun", "physgun", data[1])
    AddChk("Gravgun", "gravgun", data[2])
    AddChk("Toolgun", "toolgun", data[3])
    AddChk("Use", "playeruse", data[4])
    AddChk("Entity damage", "entitydamage", data[5])
end

local PrivateSettings = {
    ["touch my own entities"] = "OwnProps",
    ["touch world entities"] = "WorldProps",
    ["touch other people's entities"] = "OtherPlayerProps",
    ["touch blocked entities"] = "BlockedProps",
    ["see the owners of props"] = "HideOwner"
}

local privateSettingVars = {}
for _, v in pairs(PrivateSettings) do
    privateSettingVars[v] = CreateClientConVar("FPP_PrivateSettings_" .. v, 0, true, true)
end
CreateClientConVar("cl_pickupplayers", 1, true, true)

function FPP.getPrivateSetting(setting)
    return privateSettingVars[setting]:GetBool()
end

local PrivateSettingsPanel
function FPP.PrivateSettings(Panel)
    PrivateSettingsPanel = PrivateSettingsPanel or Panel

    Panel:ClearControls()
    PrivateSettingsPanel:Clear()

    Panel:AddControl("Label", {Text = "\nPrivate settings menu\nUse to set settings that override server settings\n\nThese settings can only restrict you further.\n"})
    for k, v in pairs(PrivateSettings) do
        local box = vgui.Create("DCheckBoxLabel")
        box:SetText("I don't want to " .. k)
        box:SetValue(GetConVar("FPP_PrivateSettings_" .. v):GetBool())
        box:SetDark(true)

        box.Button.Toggle = function(self)
            RunConsoleCommand("FPP_PrivateSettings_" .. v, self:GetChecked() and "0" or "1")
            self:SetValue(not self:GetChecked())
            RunConsoleCommand("_FPP_RefreshPrivatePlayerSettings")
        end

        box:SizeToContents()
        Panel:AddItem(box)
    end
    Panel:AddControl("CheckBox", {Label = "I want to pick up players", Command = "cl_pickupplayers"})

    local fallbackChoice = Panel:ComboBox("Fallback player")
    fallbackChoice:AddChoice("None", -1, true)

    for _, v in ipairs(player.GetAll()) do
        if v == LocalPlayer() then continue end
        fallbackChoice:AddChoice(v:Nick(), v:UserID(), PrivateSettingsPanel.FallbackSelected == v:UserID())
    end

    fallbackChoice.OnSelect = function(_, _, nick, uid)
        RunConsoleCommand("FPP_FallbackOwner", uid)
        PrivateSettingsPanel.FallbackSelected = uid
    end
end

local function makeMenus()
    spawnmenu.AddToolMenuOption( "Utilities", "Falco's prop protection", "Falco's prop protection admin settings", "Admin settings", "", "", FPP.AdminMenu)
    spawnmenu.AddToolMenuOption( "Utilities", "Falco's prop protection", "Falco's prop protection buddies", "Buddies", "", "", FPP.BuddiesMenu)
    spawnmenu.AddToolMenuOption( "Utilities", "Falco's prop protection", "Falco's prop protection Private settings", "Private Settings", "", "", FPP.PrivateSettings)
end
hook.Add("PopulateToolMenu", "FPPMenus", makeMenus)

-- SUNSET PERF 22/12/2026 : les pages deja visitees etaient toutes reconstruites a chaque ouverture du menu Q
-- (un bouton par joueur), meme cachees. Think ne tourne que sur un panneau visible : la page affichee est refaite
-- a la premiere image, une page cachee seulement quand on y revient.
local function rebuildWhenVisible(panel, rebuild)
    if not IsValid(panel) or panel.SunsetAttente then return end
    panel.SunsetAttente = true

    local oldThink = panel.Think
    panel.Think = function(self, ...)
        self.Think = oldThink
        self.SunsetAttente = nil
        rebuild(self)
        if oldThink then return oldThink(self, ...) end
    end
end

local function UpdateMenus()
    rebuildWhenVisible(AdminPanel, FPP.AdminMenu)
    rebuildWhenVisible(BuddiesPanel, FPP.BuddiesMenu)
    rebuildWhenVisible(PrivateSettingsPanel, FPP.PrivateSettings)
end
hook.Add("SpawnMenuOpen", "FPPMenus", UpdateMenus)

function FPP.SharedMenu(um)
    local ent = um:ReadEntity()
    local frame = vgui.Create("DFrame")
    if not IsValid(ent) then frame:Close() return end
    frame:SetTitle("Share " .. ent:GetClass())
    frame:MakePopup()
    frame:SetVisible( true )

    local count = 1.5
    local row = 1
    local function AddChk(name, Type, value)
        local box = vgui.Create("DCheckBoxLabel", frame)
        if isstring(name) then
            box:SetText(name .. " share this entity")
        elseif name:IsPlayer() and name:IsValid() then
            box:SetText(name:Nick() .. " can touch this")
        else
            return
        end

        if count * 20 - (row - 1) * ScrH() > ScrH() - 30 - (row - 1) * 50 then
            row = row + 1
        end

        box:SetPos(10 + (row - 1) * 155, count * 20 - (row - 1) * ScrH() + (row - 1) * 40)
        count = count + 1
        box:SetValue(value)
        box.Button.Toggle = function()
            if not IsValid(ent) then frame:Close() return end
            if box.Button:GetChecked() == nil or not box.Button:GetChecked() then
                box.Button:SetValue( true )
            else
                box.Button:SetValue( false )
            end
            local tonum = {}
            tonum[false] = "0"
            tonum[true] = "1"
            RunConsoleCommand("FPP_ShareProp", ent:EntIndex(), Type, tonum[box.Button:GetChecked()])
        end
        box:SizeToContents()
    end
    AddChk("Physgun", "SharePhysgun1", um:ReadBool())
    AddChk("Gravgun", "ShareGravgun1", um:ReadBool())
    AddChk("Use", "SharePlayerUse1", um:ReadBool())
    AddChk("Damage", "ShareEntityDamage1", um:ReadBool())
    AddChk("Toolgun", "ShareToolgun1", um:ReadBool())

    local long = um:ReadLong()
    local SharedWith = {}

    if long > 0 then
        for i = 1, long do
            table.insert(SharedWith, um:ReadEntity())
        end
    end

    if player.GetCount() ~= 1 then
        count = count + 1
    end
    for _, v in ipairs(player.GetAll()) do
        if IsValid(v) and v ~= LocalPlayer() then
            local IsShared = false
            if table.HasValue(SharedWith, v) then
                IsShared = true
            end
            AddChk(v, v:UserID(), IsShared)
        end
    end
    local height = count * 20
    if row > 1 then
        height = ScrH() - 20
    end
    frame:SetSize(math.Min(math.Max(165 + (row - 1) * 165, 165), ScrW()), height)
    frame:Center()
end
usermessage.Hook("FPP_ShareSettings", FPP.SharedMenu)

properties.Add("addFPPBlocked",
{
    MenuLabel   =   "Add to FPP blocked models",
    Order       =   2001,
    MenuIcon    =   "icon16/cross.png",

    Filter      =   function(self, ent, ply)
                        if not IsValid(ent) or ent:IsPlayer() then return false end
                        return ply:IsSuperAdmin()
                    end,

    Action      =   function(self, ent)
                        if not IsValid(ent) then return end
                        RunConsoleCommand("FPP_AddBlockedModel", ent:GetModel(), ent:EntIndex())
                    end
})

properties.Add("removeFPPBlocked",
{
    MenuLabel   =   "Remove from FPP blocked models",
    Order       =   2002,
    MenuIcon    =   "icon16/tick.png",

    Filter      =   function(self, ent, ply)
                        if not IsValid(ent) or ent:IsPlayer() then return false end
                        return ply:IsSuperAdmin()
                    end,

    Action      =   function(self, ent)
                        if not IsValid(ent) then return end
                        RunConsoleCommand("FPP_RemoveBlockedModel", ent:GetModel(), ent:EntIndex())
                    end
})
]=])

