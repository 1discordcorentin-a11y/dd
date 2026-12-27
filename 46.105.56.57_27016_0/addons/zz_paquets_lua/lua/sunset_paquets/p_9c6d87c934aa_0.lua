-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_9c6d87c934aa.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/access/sh_shared.lua",[=[
CreateConVar("_FAdmin_immunity", 1, {FCVAR_GAMEDLL, FCVAR_REPLICATED, FCVAR_ARCHIVE, FCVAR_SERVER_CAN_EXECUTE})

FAdmin.Access = FAdmin.Access or {}
FAdmin.Access.ADMIN = {"user", "admin", "superadmin"}
FAdmin.Access.ADMIN[0] = "user"

FAdmin.Access.Groups = FAdmin.Access.Groups or {}
FAdmin.Access.Privileges = FAdmin.Access.Privileges or {}

function FAdmin.Access.AddGroup(name, admin_access --[[0 = not admin, 1 = admin, 2 = superadmin]], privs, immunity, fromCAMI, CAMIsrc)
    FAdmin.Access.Groups[name] = FAdmin.Access.Groups[name] or {ADMIN = admin_access, PRIVS = privs or {}, immunity = immunity}

    --Make sure things that come from CAMI come with a CAMIsrc
    assert((fromCAMI and CAMIsrc ~= nil) or ((not fromCAMI) and CAMIsrc == nil))
    --If the CAMIsrc is a string, save it, otherwise save an empty string
    if not isstring(CAMIsrc) then
        CAMIsrc = ""
    end

    -- Register custom usergroups with CAMI
    if name ~= "user" and name ~= "admin" and name ~= "superadmin" and not fromCAMI then
        CAMI.RegisterUsergroup({
            Name = name,
            Inherits = FAdmin.Access.ADMIN[admin_access]
        }, "FAdmin")
    end

    -- Add newly created privileges on server reload
    for p, _ in pairs(privs or {}) do
        FAdmin.Access.Groups[name].PRIVS[p] = true
    end

    if not SERVER then return end

    MySQLite.queryValue("SELECT COUNT(*) FROM FADMIN_GROUPS WHERE NAME = " .. MySQLite.SQLStr(name) .. ";", function(val)
        if tonumber(val or 0) > 0 then return end

        MySQLite.query("REPLACE INTO FADMIN_GROUPS VALUES(" .. MySQLite.SQLStr(name) .. ", " .. tonumber(admin_access) .. ");", function()
            for priv, _ in pairs(privs or {}) do
                MySQLite.query("REPLACE INTO FADMIN_PRIVILEGES VALUES(" .. MySQLite.SQLStr(name) .. ", " .. MySQLite.SQLStr(priv) .. ");")
            end
            if fromCAMI then
                MySQLite.query("REPLACE INTO FADMIN_GROUPS_SRC VALUES(" .. MySQLite.SQLStr(name) .. ", " .. MySQLite.SQLStr(CAMIsrc) .. ");")
            end
        end)
    end)

    if immunity then
        MySQLite.query("REPLACE INTO FAdmin_Immunity VALUES(" .. MySQLite.SQLStr(name) .. ", " .. tonumber(immunity) .. ");")
    end

    -- SUNSET PERF 22/12/2026 : un seul message pour tout le monde (avant : la table ecrite une fois par joueur)
    if FAdmin.Access.SendGroups and privs and player.GetCount() > 0 then
        FAdmin.Access.SendGroups()
    end
end

function FAdmin.Access.OnUsergroupRegistered(usergroup, source)
    -- Don't re-add usergroups coming from FAdmin itself
    if source == "FAdmin" then return end

    local inheritRoot = CAMI.InheritanceRoot(usergroup.Inherits)
    local admin_access = table.KeyFromValue(FAdmin.Access.ADMIN, inheritRoot) or 1

    -- Add groups registered to CAMI to FAdmin. Assume privileges from either the usergroup it inherits or its inheritance root.
    -- Immunity is unknown and can be set by the user later. FAdmin immunity only applies to FAdmin anyway.
    local parent = FAdmin.Access.Groups[usergroup.Inherits] or FAdmin.Access.Groups[inheritRoot] or {}
    FAdmin.Access.AddGroup(usergroup.Name, admin_access - 1, table.Copy(parent.PRIVS) or {}, parent.immunity or 10, true, source)
end


function FAdmin.Access.OnUsergroupUnregistered(usergroup, source)
    if table.HasValue({"superadmin", "admin", "user", "noaccess"}, usergroup.Name) then return end

    FAdmin.Access.Groups[usergroup.Name] = nil

    if not SERVER then return end

    MySQLite.query("DELETE FROM FADMIN_GROUPS WHERE NAME = " .. MySQLite.SQLStr(usergroup.Name) .. ";")

    if player.GetCount() > 0 then FAdmin.Access.SendGroups() end
end

function FAdmin.Access.RemoveGroup(ply, cmd, args)
    if not FAdmin.Access.PlayerHasPrivilege(ply, "ManageGroups") then FAdmin.Messages.SendMessage(ply, 5, "No access!") return false end
    if not args[1] then return false end

    local plyGroup = FAdmin.Access.Groups[ply:EntIndex() == 0 and "superadmin" or ply:GetUserGroup()]

    if not FAdmin.Access.Groups[args[1]] or table.HasValue({"superadmin", "admin", "user"}, string.lower(args[1])) then return true, args[1] end

    -- Setting a group with a higher rank than one's own
    if (not plyGroup or FAdmin.Access.Groups[args[1]].immunity > plyGroup.immunity) and not FAdmin.Access.PlayerIsHost(ply) then
        FAdmin.Messages.SendMessage(ply, 5, "You're not allowed to remove usergroups with a higher rank than your own")
        return false
    end

    CAMI.UnregisterUsergroup(args[1], "FAdmin")

    FAdmin.Messages.SendMessage(ply, 4, "Group succesfully removed")
end

local PLAYER = FindMetaTable("Player")

local oldplyIsAdmin = PLAYER.IsAdmin
function PLAYER:IsAdmin(...)
    local usergroup = self:GetUserGroup()

    if not FAdmin or not FAdmin.Access or not FAdmin.Access.Groups or not FAdmin.Access.Groups[usergroup] then return oldplyIsAdmin(self, ...) or game.SinglePlayer() end

    if (FAdmin.Access.Groups[usergroup] and FAdmin.Access.Groups[usergroup].ADMIN >= 1 --[[1 = admin]]) or (self.IsListenServerHost and self:IsListenServerHost()) then
        return true
    end

    if CLIENT and tonumber(self:FAdmin_GetGlobal("FAdmin_admin")) and self:FAdmin_GetGlobal("FAdmin_admin") >= 1 then return true end

    return oldplyIsAdmin(self, ...) or game.SinglePlayer()
end

local oldplyIsSuperAdmin = PLAYER.IsSuperAdmin
function PLAYER:IsSuperAdmin(...)
    local usergroup = self:GetUserGroup()
    if not FAdmin or not FAdmin.Access or not FAdmin.Access.Groups or not FAdmin.Access.Groups[usergroup] then return oldplyIsSuperAdmin(self, ...) or game.SinglePlayer() end
    if (FAdmin.Access.Groups[usergroup] and FAdmin.Access.Groups[usergroup].ADMIN >= 2 --[[2 = superadmin]]) or (self.IsListenServerHost and self:IsListenServerHost()) then
        return true
    end
    if CLIENT and tonumber(self:FAdmin_GetGlobal("FAdmin_admin")) and self:FAdmin_GetGlobal("FAdmin_admin") >= 2 then return true end
    return oldplyIsSuperAdmin(self, ...) or game.SinglePlayer()
end

--Privileges
function FAdmin.Access.AddPrivilege(Name, admin_access)
    FAdmin.Access.Privileges[Name] = admin_access
end

hook.Add("CAMI.OnPrivilegeRegistered", "FAdmin", function(privilege)
    FAdmin.Access.AddPrivilege(privilege.Name, table.KeyFromValue(FAdmin.Access.ADMIN, CAMI.InheritanceRoot(privilege.MinAccess)) or 3)

    -- Register privilege and add to respective usergroups
    if SERVER then FAdmin.Access.RegisterCAMIPrivilege(privilege) end
end)

for _, camipriv in pairs(CAMI.GetPrivileges()) do
    FAdmin.Access.AddPrivilege(camipriv.Name, table.KeyFromValue(FAdmin.Access.ADMIN, CAMI.InheritanceRoot(camipriv.MinAccess)) or 3)
    -- Register if the database has already loaded
    if SERVER and FAdmin.Access.RegisterCAMIPrivilege then FAdmin.Access.RegisterCAMIPrivilege(camipriv) end
end

hook.Add("CAMI.OnPrivilegeUnregistered", "FAdmin", function(privilege)
    FAdmin.Access.Privileges[privilege.Name] = nil
end)

function FAdmin.Access.PlayerIsHost(ply)
    return ply:EntIndex() == 0 or game.SinglePlayer() or (ply.IsListenServerHost and ply:IsListenServerHost())
end

function FAdmin.Access.PlayerHasPrivilege(ply, priv, target, ignoreImmunity)
    -- This is the server console
    if FAdmin.Access.PlayerIsHost(ply) then return true end
    -- Privilege does not exist
    if not FAdmin.Access.Privileges[priv] then return ply:IsAdmin() end

    local Usergroup = ply:GetUserGroup()

    local canTarget = hook.Call("FAdmin_CanTarget", nil, ply, priv, target)
    if canTarget ~= nil then
        return canTarget
    end

    if FAdmin.GlobalSetting.Immunity and
        not ignoreImmunity and
        not isstring(target) and IsValid(target) and target ~= ply and
        FAdmin.Access.Groups[Usergroup] and FAdmin.Access.Groups[target:GetUserGroup()] and
        FAdmin.Access.Groups[Usergroup].immunity and FAdmin.Access.Groups[target:GetUserGroup()].immunity and
        FAdmin.Access.Groups[target:GetUserGroup()].immunity >= FAdmin.Access.Groups[Usergroup].immunity then
        return false
    end

    -- Defer answer when usergroup is unknown
    if not FAdmin.Access.Groups[Usergroup] then return end

    if FAdmin.Access.Groups[Usergroup].PRIVS[priv] then
        return true
    end

    if CLIENT and ply.FADMIN_PRIVS and ply.FADMIN_PRIVS[priv] then return true end

    return false
end

hook.Add("CAMI.PlayerHasAccess", "FAdmin", function(actor, privilegeName, callback, target, extraInfo)
    -- FAdmin doesn't know. Defer answer.
    if not FAdmin.Access.Privileges[privilegeName] then return end

    local res = FAdmin.Access.PlayerHasPrivilege(actor, privilegeName, target, extraInfo and extraInfo.IgnoreImmunity)

    -- Defer again
    if res == nil then return end

    -- Publish the answer
    callback(res, "FAdmin")

    -- FAdmin knows the answer. Prevent other hooks from running.
    return true
end)

hook.Add("CAMI.SteamIDHasAccess", "FAdmin", function(actorSteam, privilegeName, callback, targetSteam, extraInfo)
    -- The client just doesn't know
    if CLIENT then return end

    if not targetSteam or extraInfo and extraInfo.IgnoreImmunity then
        MySQLite.query(string.format(
            [[SELECT COUNT(*) AS c
            FROM FAdmin_PlayerGroup l
            JOIN FADMIN_PRIVILEGES r ON l.groupname = r.NAME
            WHERE l.steamid = %s AND r.PRIVILEGE = %s]],
            MySQLite.SQLStr(actorSteam),
            MySQLite.SQLStr(privilegeName)
        ), function(res) callback(tonumber(res[1].c) > 0) end)

        return true
    end

    MySQLite.query(string.format(
        [[SELECT ll.i AND rr.c AS res
        FROM (SELECT li.immunity >= ri.immunity AS i
              FROM FAdmin_PlayerGroup lg
              JOIN FAdmin_Immunity li ON lg.groupname = li.groupname
              JOIN FAdmin_PlayerGroup rg
              JOIN FAdmin_Immunity ri ON rg.groupname = ri.groupname
              WHERE lg.steamid = %s AND rg.steamid = %s) AS ll
        JOIN (SELECT COUNT(*) AS c
            FROM FAdmin_PlayerGroup l
            JOIN FADMIN_PRIVILEGES r ON l.groupname = r.NAME
            WHERE l.steamid = %s AND r.PRIVILEGE = %s) AS rr]],
        MySQLite.SQLStr(actorSteam),
        MySQLite.SQLStr(targetSteam),
        MySQLite.SQLStr(actorSteam),
        MySQLite.SQLStr(privilegeName)
    ), function(res) callback(res and res[1] and tobool(res[1].res) or false) end)

    return true
end)

FAdmin.StartHooks["AccessFunctions"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "setaccess",
        hasTarget = true,
        message = {"instigator", " set the usergroup of ", "targets", " to ", "extraInfo.1"},
        receivers = "everyone",
        writeExtraInfo = function(i) net.WriteString(i[1]) end,
        readExtraInfo = function() return {net.ReadString()} end,
        extraInfoColors = {Color(255, 102, 0)}
    }

    FAdmin.Access.AddPrivilege("SetAccess", 3) -- AddPrivilege is shared, run on both client and server
    FAdmin.Access.AddPrivilege("ManagePrivileges", 3)
    FAdmin.Access.AddPrivilege("ManageGroups", 3)
    FAdmin.Access.AddPrivilege("SeeAdmins", 1)
    FAdmin.Commands.AddCommand("RemoveGroup", FAdmin.Access.RemoveGroup)

    FAdmin.Commands.AddCommand("Admins", function(ply)
        if not FAdmin.Access.PlayerHasPrivilege(ply, "SeeAdmins") then return false end
        for _, v in ipairs(player.GetAll()) do
            ply:PrintMessage(HUD_PRINTCONSOLE, v:Nick() .. "\t|\t" .. v:GetUserGroup())
        end
        return true
    end
    )
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/adminchat/cl_init.lua",[=[

net.Receive("FAdmin_ReceiveAdminMessage", function(len)
    local FromPly = net.ReadEntity()
    local Text = net.ReadString()
    local Team = FromPly:IsPlayer() and FromPly:Team() or 1
    local Nick = FromPly:IsPlayer() and FromPly:Nick() or "Console"
    local prefix = (FAdmin.Access.PlayerHasPrivilege(FromPly, "AdminChat") or FromPly:IsAdmin()) and "[Admin Chat] " or "[To admins] "

    chat.AddNonParsedText(Color(255, 0, 0, 255), prefix, team.GetColor(Team), Nick .. ": ", color_white, Text)
end)

FAdmin.StartHooks["Chatting"] = function()
    FAdmin.Commands.AddCommand("adminhelp", nil, "<text>")
    FAdmin.Commands.AddCommand("//", nil, "<text>")

    FAdmin.Access.AddPrivilege("AdminChat", 2)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/changelevel/cl_changelevelgui.lua",[=[
local PANEL = {}

AccessorFunc(PANEL, "gamemodeList", "GamemodeList")
AccessorFunc(PANEL, "mapList", "MapList")

function PANEL:Init()
    self:SetMouseInputEnabled(true)
    self:SetKeyboardInputEnabled(false)

    self:SetDeleteOnClose(false)

    self:SetTitle("Change level")
    self:SetSize(630, ScrH() * 0.8)

    self.gamemodeList = {}
    self.mapList = {}

    self.catList = vgui.Create("DCategoryList", self)
    self.catList:Dock(FILL)

    self.topPanel = vgui.Create("DPanel", self)
    self.topPanel:SetPaintBackground(false)
    self.topPanel:DockMargin(0, 0, 0, 4)
    self.topPanel:Dock(TOP)
    self.gmLabel = vgui.Create("DLabel", self.topPanel)
    self.gmLabel:SetText("Gamemode:")
    self.gmLabel:Dock(LEFT)
    self.gmComboBox = vgui.Create("DComboBox", self.topPanel)
    self.gmComboBox:Dock(FILL)
    self.gmComboBox:SetValue("(current)")

    self.bottomPanel = vgui.Create("DPanel", self)
    self.bottomPanel:SetPaintBackground(false)
    self.bottomPanel:DockMargin(0, 4, 0, 0)
    self.bottomPanel:Dock(BOTTOM)
    self.changeButton = vgui.Create("DButton", self.bottomPanel)
    self.changeButton:SetText("Change level")
    self.changeButton:Dock(RIGHT)
    self.changeButton:SetWidth(100)
    self.changeButton:SetEnabled(false)
    self.changeButton.DoClick = function()
        if not IsValid(self.selectedIconPanel) then return end
        local _,gmName = self.gmComboBox:GetSelected()
        local mapName = self.selectedIconPanel:GetText()
        RunConsoleCommand("_FAdmin", "Changelevel", gmName and gmName or mapName, gmName and mapName)
    end
end

function PANEL:Refresh()
    for _, gmInfo in ipairs(self:GetGamemodeList()) do
        self.gmComboBox:AddChoice(gmInfo.title, gmInfo.name)
    end
    self.gmComboBox:SetValue("(current)")

    for catName, maps in pairs(self:GetMapList()) do
        local cat = self.catList:Add(catName)
        local iconLayout = vgui.Create("DIconLayout")
        iconLayout:SetSpaceX(5)
        iconLayout:SetSpaceY(5)
        for _, map in ipairs(maps) do
            local icon = iconLayout:Add("FAdmin_MapIcon")
            icon:SetText(map)
            icon:SetDark(true)
            local mat = Material("maps/thumb/" .. map .. ".png")
            if mat:IsError() then mat = Material("maps/thumb/noicon.png") end
            icon:SetMaterial(mat)
            local onToggled = icon.OnToggled
            icon.OnToggled = function(iconSelf, selected)
                onToggled(iconSelf, selected)
                if IsValid(self.selectedIconPanel) then
                    if selected and self.selectedIconPanel ~= iconSelf then
                        self.selectedIconPanel:Toggle()
                    elseif not selected and self.selectedIconPanel == iconSelf then
                        self.selectedIconPanel = nil
                        self.changeButton:SetEnabled(false)
                        return
                    end
                end
                self.selectedIconPanel = iconSelf
                self.changeButton:SetEnabled(true)
            end
        end
        cat:SetContents(iconLayout)
    end
end

vgui.Register("FAdmin_Changelevel", PANEL, "DFrame")
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/changelevel/cl_init.lua",[=[
local mapList = {}
local gamemodeList = {}
net.Receive("FAdmin_ChangelevelInfo", function(len)
    mapList = {}
    local mapLen = net.ReadUInt(16)

    for i = 1, mapLen, 1 do
        local cat = net.ReadString()
        mapList[cat] = {}
        local catLen = net.ReadUInt(16)

        for j = 1, catLen, 1 do
            mapList[cat][j] = net.ReadString()
        end
    end

    gamemodeList = {}
    local gmLen = net.ReadUInt(16)

    for i = 1, gmLen, 1 do
        gamemodeList[i] = {
            name = net.ReadString(),
            title = net.ReadString()
        }
    end
end)

local Changelevel
FAdmin.StartHooks["ChangeLevel"] = function()
    FAdmin.Access.AddPrivilege("changelevel", 2)
    FAdmin.Commands.AddCommand("changelevel", "[gamemode]", "<map>")

    FAdmin.ScoreBoard.Server:AddServerAction("Changelevel", "icon16/world.png", Color(155, 0, 0, 255), function() return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "changelevel") end,
    function(ply, button)
        local refresh = not Changelevel or table.Count(Changelevel:GetMapList()) ~= table.Count(mapList)
        Changelevel = Changelevel or vgui.Create("FAdmin_Changelevel")
        if refresh then
            Changelevel:SetGamemodeList(gamemodeList)
            Changelevel:SetMapList(mapList)
            Changelevel:Refresh()
        end
        Changelevel:SetVisible(true)
        Changelevel:Center()
        Changelevel:MakePopup()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/changelevel/cl_mapicon.lua",[=[
local PANEL = {}

function PANEL:Init()
    self.BaseClass.Init(self)
    self:SetPaintBackground(true)
    self:SetIsToggle(true)
    self:SetSize(96, 110)
end

function PANEL:Paint(w, h)
    if self.m_bToggle then
        surface.SetDrawColor(255, 155, 20, 255)
        surface.DrawRect(0, 0, w, h)
    end
    return false
end

function PANEL:UpdateColours(skin)
    return self:SetTextStyleColor(skin.Colours.Button.Normal)
end

function PANEL:OnToggled(selected)
    self:InvalidateLayout(true)
end

function PANEL:OnMousePressed(code)
    DButton.OnMousePressed(self, code)
end

function PANEL:OnMouseReleased(code)
    DButton.OnMouseReleased(self, code)
end

function PANEL:PerformLayout()
    self.m_Image:SetPos(0, 0)
    local w,h = self:GetSize()
    h = h - 14
    self.m_Image:SetSize(w, h)
    self:SetTextInset(5, w / 2)
    DLabel.PerformLayout(self)
end

vgui.Register("FAdmin_MapIcon", PANEL, "DImageButton")
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/cl_interface/cl_controls.lua",[=[
FAdmin.PlayerIcon = {}
FAdmin.PlayerIcon.RightClickOptions = {}

function FAdmin.PlayerIcon.AddRightClickOption(name, func)
    FAdmin.PlayerIcon.RightClickOptions[name] = func
end

-- FAdminPanelList
local PANEL = {}

function PANEL:Init()
    self.Padding = 5
end

function PANEL:SizeToContents()
    local w, h = self:GetSize()

    -- Fix size of w to have the same size as the scoreboard
    w = math.Clamp(w, ScrW() * 0.9, ScrW() * 0.9)
    h = math.Min(h, ScrH() * 0.95)

    -- It fucks up when there's only one icon in
    if #self:GetChildren() == 1 then
        h = math.Max(0, 120)
    end

    self:SetSize(w, h)
    self:PerformLayout()
end

function PANEL:Paint()
end

derma.DefineControl("FAdminPanelList", "DPanellist adapted for FAdmin", PANEL, "DPanelList")

-- FAdminPlayerCatagoryHeader
local PANEL2 = {}

function PANEL2:PerformLayout()
    self:SetFont("Trebuchet24")
end

derma.DefineControl("FAdminPlayerCatagoryHeader", "DCatagoryCollapse header adapted for FAdmin", PANEL2, "DCategoryHeader")

-- FAdminPlayerCatagory
local PANEL3 = {}

function PANEL3:Init()
    if self.Header then
        self.Header:Remove() -- the old header is still there don't ask me why
    end
    self.Header = vgui.Create("FAdminPlayerCatagoryHeader", self)
    self.Header:SetSize(20, 25)
    self:SetPadding(5)
    self.Header:Dock(TOP)

    self:SetExpanded(true)
    self:SetMouseInputEnabled(true)

    self:SetAnimTime(0.2)
    self.animSlide = Derma_Anim("Anim", self, self.AnimSlide)

    self:SetPaintBackgroundEnabled(true)

end

function PANEL3:Paint()
    if self.CatagoryColor then
        draw.RoundedBox(4, 0, 0, self:GetWide(), self.Header:GetTall(), self.CatagoryColor)
    end
end

derma.DefineControl("FAdminPlayerCatagory", "DCatagoryCollapse adapted for FAdmin", PANEL3, "DCollapsibleCategory")

-- FAdmin player row (from the sandbox player row)
PANEL = {}

local PlayerRowSize = CreateClientConVar("FAdmin_PlayerRowSize", 30, true, false)
function PANEL:Init()
    self.Size = PlayerRowSize:GetInt()

    self.lblName   = vgui.Create("DLabel", self)
    self.lblFrags  = vgui.Create("DLabel", self)
    self.lblTeam   = vgui.Create("DLabel", self)
    self.lblDeaths = vgui.Create("DLabel", self)
    self.lblPing   = vgui.Create("DLabel", self)
    self.lblWanted = vgui.Create("DLabel", self)

    -- If you don't do this it'll block your clicks
    self.lblName:SetMouseInputEnabled(false)
    self.lblTeam:SetMouseInputEnabled(false)
    self.lblFrags:SetMouseInputEnabled(false)
    self.lblDeaths:SetMouseInputEnabled(false)
    self.lblPing:SetMouseInputEnabled(false)
    self.lblWanted:SetMouseInputEnabled(false)

    self.lblName:SetColor(Color(255,255,255,200))
    self.lblTeam:SetColor(Color(255,255,255,200))
    self.lblFrags:SetColor(Color(255,255,255,200))
    self.lblDeaths:SetColor(Color(255,255,255,200))
    self.lblPing:SetColor(Color(255,255,255,200))
    self.lblWanted:SetColor(Color(255,255,255,200))

    self.imgAvatar = vgui.Create("AvatarImage", self)

    self:SetCursor("hand")
end

function PANEL:Paint()
    if not IsValid(self.Player) then return end

    self.Size = PlayerRowSize:GetInt()
    self.imgAvatar:SetSize(self.Size - 4, self.Size - 4)

    local color = Color(100, 150, 245, 255)


    if GAMEMODE.Name == "Sandbox" then
        color = Color(100, 150, 245, 255)
        if self.Player:Team() == TEAM_CONNECTING then
            color = Color(200, 120, 50, 255)
        elseif self.Player:IsAdmin() then
            color = Color(30, 200, 50, 255)
        end

        if self.Player:GetFriendStatus() == "friend" then
            color = Color(236, 181, 113, 255)
        end
    else
        color = team.GetColor(self.Player:Team())
    end

    -- SUNSET PERF 22/12/2026 : hook.GetTable() recopie tous les hooks du jeu, ici a chaque image et par ligne
    color = hook.Run("FAdmin_PlayerRowColour", self.Player, color) or color

    draw.RoundedBox(4, 0, 0, self:GetWide(), self.Size, color)

    surface.SetTexture(0)
    if self.Player == LocalPlayer() or self.Player:GetFriendStatus() == "friend" then
        surface.SetDrawColor(255, 255, 255, 50 + math.sin(RealTime() * 2) * 50)
    end
    surface.DrawTexturedRect(0, 0, self:GetWide(), self.Size)
    return true
end

function PANEL:SetPlayer(ply)
    self.Player = ply

    self.imgAvatar:SetPlayer(ply)

    self:UpdatePlayerData()
end

function PANEL:UpdatePlayerData()
    if not self.Player then return end
    if not self.Player:IsValid() then return end

    self.lblName:SetText(DarkRP.deLocalise(self.Player:Nick()))
    self.lblTeam:SetText((self.Player.DarkRPVars and DarkRP.deLocalise(self.Player:getDarkRPVar("job") or "")) or team.GetName(self.Player:Team()))
    self.lblTeam:SizeToContents()
    self.lblFrags:SetText(self.Player:Frags())
    self.lblDeaths:SetText(self.Player:Deaths())
    self.lblPing:SetText(self.Player:Ping())
    self.lblWanted:SetText(self.Player:isWanted() and DarkRP.getPhrase("Wanted_text") or "")
end

function PANEL:ApplySchemeSettings()
    self.lblName:SetFont("ScoreboardPlayerNameBig")
    self.lblTeam:SetFont("ScoreboardPlayerNameBig")
    self.lblFrags:SetFont("ScoreboardPlayerName")
    self.lblDeaths:SetFont("ScoreboardPlayerName")
    self.lblPing:SetFont("ScoreboardPlayerName")
    self.lblWanted:SetFont("ScoreboardPlayerNameBig")

    self.lblName:SetFGColor(color_white)
    self.lblTeam:SetFGColor(color_white)
    self.lblFrags:SetFGColor(color_white)
    self.lblDeaths:SetFGColor(color_white)
    self.lblPing:SetFGColor(color_white)
    self.lblWanted:SetFGColor(color_white)
end

function PANEL:DoClick(x, y)
    if not IsValid(self.Player) then self:Remove() return end
    FAdmin.ScoreBoard.ChangeView("Player", self.Player)
end

function PANEL:DoRightClick()
    if table.IsEmpty(FAdmin.PlayerIcon.RightClickOptions) then return end
    local menu = DermaMenu()

    menu:SetPos(gui.MouseX(), gui.MouseY())

    for Name, func in SortedPairs(FAdmin.PlayerIcon.RightClickOptions) do
        menu:AddOption(Name, function() if IsValid(self.Player) then func(self.Player, self) end end)
    end

    menu:Open()
end

function PANEL:Think()
    if not self.PlayerUpdate or self.PlayerUpdate < CurTime() then
        self.PlayerUpdate = CurTime() + 0.5
        self:UpdatePlayerData()
    end
end

function PANEL:PerformLayout()
    self.imgAvatar:SetPos(2, 2)
    self.imgAvatar:SetSize(32, 32)

    self:SetSize(self:GetWide(), self.Size)

    self.lblName:SizeToContents()
    self.lblName:SetPos(24, 2)
    self.lblName:MoveRightOf(self.imgAvatar, 8)

    local COLUMN_SIZE = 75

    self.lblPing:SetPos(self:GetWide() - COLUMN_SIZE * 0.4, 0)
    self.lblDeaths:SetPos(self:GetWide() - COLUMN_SIZE * 1.4, 0)
    self.lblFrags:SetPos(self:GetWide() - COLUMN_SIZE * 2.4, 0)

    self.lblTeam:SetPos(self:GetWide() / 2 - (0.5 * self.lblTeam:GetWide()))

    self.lblWanted:SizeToContents()
    self.lblWanted:SetPos(math.floor(self:GetWide() / 4), 2)
end
vgui.Register("FadminPlayerRow", PANEL, "Button")

-- FAdminActionButton
local PANEL6 = {}

function PANEL6:Init()
    self:SetDrawBackground(false)
    self:SetDrawBorder(false)
    self:SetStretchToFit(false)
    self:SetSize(120, 40)

    self.TextLabel = vgui.Create("DLabel", self)
    self.TextLabel:SetColor(Color(200,200,200,200))
    self.TextLabel:SetFont("Roboto20")

    self.m_Image2 = vgui.Create("DImage", self)

    self.BorderColor = Color(190,40,0,255)
end

function PANEL6:SetText(text)
    self.TextLabel:SetText(text)
    self.TextLabel:SizeToContents()

    self:SetWide(self.TextLabel:GetWide() + 44)
end

function PANEL6:PerformLayout()
    self.m_Image:SetSize(32,32)
    self.m_Image:SetPos(4,4)

    self.m_Image2:SetSize(32, 32)
    self.m_Image2:SetPos(4,4)

    self.TextLabel:SetPos(38, 8)
end

function PANEL6:SetImage2(Mat, bckp)
    self.m_Image2:SetImage(Mat, bckp)
end

function PANEL6:SetBorderColor(Col)
    self.BorderColor = Col or Color(190,40,0,255)
end

function PANEL6:Paint()
    local BorderColor = self.BorderColor
    if self.Hovered then
        BorderColor = Color(math.Min(BorderColor.r + 40, 255), math.Min(BorderColor.g + 40, 255), math.Min(BorderColor.b + 40, 255), BorderColor.a)
    end
    if self.Depressed then
        BorderColor = color_transparent
    end
    draw.RoundedBox(4, 0, 0, self:GetWide(), self:GetTall(), BorderColor)
    draw.RoundedBox(4, 2, 2, self:GetWide() - 4, self:GetTall() - 4, Color(40, 40, 40, 255))
end

function PANEL6:OnMousePressed(mouse)
    if self:GetDisabled() then return end

    self.m_Image:SetSize(24,24)
    self.m_Image:SetPos(8,8)
    self.Depressed = true
end

function PANEL6:OnMouseReleased(mouse)
    if self:GetDisabled() then return end

    self.m_Image:SetSize(32,32)
    self.m_Image:SetPos(4,4)
    self.Depressed = false
    self:DoClick()
end

derma.DefineControl("FAdminActionButton", "Button for doing actions", PANEL6, "DImageButton")
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/cl_interface/cl_PlayerLists.lua",[=[
local function SortedPairsByFunction(Table, Sorted, SortDown)
    local CopyTable = {}
    for _, v in pairs(Table) do
        table.insert(CopyTable, {NAME = tostring(v:Nick()), PLY = v})
    end
    table.SortByMember(CopyTable, "NAME", SortDown)

    local SortedTable = {}
    for _, v in ipairs(CopyTable) do
        if not IsValid(v.PLY) or not v.PLY[Sorted] then continue end
        local SortBy = (Sorted ~= "Team" and v.PLY[Sorted](v.PLY)) or (v.PLY:getDarkRPVar("job") or team.GetName(v.PLY[Sorted](v.PLY)))
        SortedTable[SortBy] = SortedTable[SortBy] or {}
        table.insert(SortedTable[SortBy], v.PLY)
    end

    local SecondSort = {}
    for _, v in SortedPairs(SortedTable, SortDown) do
        table.insert(SecondSort, v)
    end

    CopyTable = {}
    for _, v in pairs(SecondSort) do
        for _, b in pairs(v) do
            table.insert(CopyTable, b)
        end
    end

    return ipairs(CopyTable)
end

function FAdmin.ScoreBoard.Main.PlayerListView(Sorted, SortDown)
    FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:Clear(true)
    for _, ply in SortedPairsByFunction(player.GetAll(), Sorted, SortDown) do
        local Row = vgui.Create("FadminPlayerRow")
        Row:SetPlayer(ply)
        Row:Dock(TOP)
        Row:InvalidateLayout()

        FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:AddItem(Row)
    end
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/cl_interface/cl_scoreboard.lua",[=[
local OverrideScoreboard = CreateClientConVar("FAdmin_OverrideScoreboard", 0, true, false) -- Set if it's a scoreboard or not

function FAdmin.ScoreBoard.ChangeView(newView, ...)
    if FAdmin.ScoreBoard.CurrentView == newView or not FAdmin.ScoreBoard.Visible then return end

    for _, v in pairs(FAdmin.ScoreBoard[FAdmin.ScoreBoard.CurrentView].Controls) do
        v:SetVisible(false)
    end

    FAdmin.ScoreBoard.CurrentView = newView
    FAdmin.ScoreBoard[newView].Show(...)
    FAdmin.ScoreBoard.ChangeGmodLogo(FAdmin.ScoreBoard[newView].Logo)

    FAdmin.ScoreBoard.Controls.BackButton = FAdmin.ScoreBoard.Controls.BackButton or vgui.Create("DButton")
    FAdmin.ScoreBoard.Controls.BackButton:SetVisible(true)
    FAdmin.ScoreBoard.Controls.BackButton:SetPos(FAdmin.ScoreBoard.X, FAdmin.ScoreBoard.Y)
    FAdmin.ScoreBoard.Controls.BackButton:SetText("")
    FAdmin.ScoreBoard.Controls.BackButton:SetTooltip("Click me to go back!")
    FAdmin.ScoreBoard.Controls.BackButton:SetCursor("hand")
    FAdmin.ScoreBoard.Controls.BackButton:SetSize(100,90)
    FAdmin.ScoreBoard.Controls.BackButton:SetZPos(999)

    function FAdmin.ScoreBoard.Controls.BackButton:DoClick()
        FAdmin.ScoreBoard.ChangeView("Main")
    end
    FAdmin.ScoreBoard.Controls.BackButton.Paint = function() end
end

--"fadmin/back", gui/gmod_tool
local GmodLogo, TempGmodLogo, GmodLogoColor = surface.GetTextureID("gui/gmod_logo"), surface.GetTextureID("gui/gmod_logo"), color_white
function FAdmin.ScoreBoard.ChangeGmodLogo(new)
    if surface.GetTextureID(new) == TempGmodLogo then return end
    TempGmodLogo = surface.GetTextureID(new)
    for i = 0, 0.5, 0.01 do
        timer.Simple(i, function() GmodLogoColor = Color(255,255,255,GmodLogoColor.a-5.1) end)
    end
    timer.Simple(0.5, function() GmodLogo = surface.GetTextureID(new) end)
    for i = 0.5, 1, 0.01 do
        timer.Simple(i, function()
            GmodLogoColor = Color(255, 255, 255, GmodLogoColor.a + 5.1)
        end)
    end
end

function FAdmin.ScoreBoard.Background()
    surface.SetDrawColor(0,0,0,200)
    surface.DrawRect(FAdmin.ScoreBoard.X, FAdmin.ScoreBoard.Y, FAdmin.ScoreBoard.Width, FAdmin.ScoreBoard.Height)

    surface.SetTexture(GmodLogo)
    surface.SetDrawColor(255,255,255,GmodLogoColor.a)
    surface.DrawTexturedRect(FAdmin.ScoreBoard.X - 20, FAdmin.ScoreBoard.Y, 128, 128)
end


function FAdmin.ScoreBoard.DrawScoreBoard()
    if (input.IsMouseDown(MOUSE_4) or input.IsKeyDown(KEY_BACKSPACE)) and not FAdmin.ScoreBoard.DontGoBack then
        FAdmin.ScoreBoard.ChangeView("Main")
    elseif FAdmin.ScoreBoard.DontGoBack then
        FAdmin.ScoreBoard.DontGoBack = input.IsMouseDown(MOUSE_4) or input.IsKeyDown(KEY_BACKSPACE)
    end
    FAdmin.ScoreBoard.Background()
end

function FAdmin.ScoreBoard.ShowScoreBoard()
    FAdmin.ScoreBoard.Visible = true
    FAdmin.ScoreBoard.DontGoBack = input.IsMouseDown(MOUSE_4) or input.IsKeyDown(KEY_BACKSPACE)

    FAdmin.ScoreBoard.Controls.Hostname = FAdmin.ScoreBoard.Controls.Hostname or vgui.Create("DLabel")
    FAdmin.ScoreBoard.Controls.Hostname:SetText(DarkRP.deLocalise(GetHostName()))
    FAdmin.ScoreBoard.Controls.Hostname:SetFont("ScoreboardHeader")
    FAdmin.ScoreBoard.Controls.Hostname:SetColor(Color(200,200,200,200))
    FAdmin.ScoreBoard.Controls.Hostname:SetPos(FAdmin.ScoreBoard.X + 90, FAdmin.ScoreBoard.Y + 20)
    FAdmin.ScoreBoard.Controls.Hostname:SizeToContents()
    FAdmin.ScoreBoard.Controls.Hostname:SetVisible(true)

    FAdmin.ScoreBoard.Controls.Description = FAdmin.ScoreBoard.Controls.Description or vgui.Create("DLabel")
    FAdmin.ScoreBoard.Controls.Description:SetText(string.format("%s\n%s", GAMEMODE.Name, GAMEMODE.Author))
    FAdmin.ScoreBoard.Controls.Description:SetFont("ScoreboardSubtitle")
    FAdmin.ScoreBoard.Controls.Description:SetColor(Color(200,200,200,200))
    FAdmin.ScoreBoard.Controls.Description:SetPos(FAdmin.ScoreBoard.X + 90, FAdmin.ScoreBoard.Y + 50)
    FAdmin.ScoreBoard.Controls.Description:SizeToContents()
    if FAdmin.ScoreBoard.X + FAdmin.ScoreBoard.Width / 9.5 + FAdmin.ScoreBoard.Controls.Description:GetWide() > FAdmin.ScoreBoard.Width - 150 then
        FAdmin.ScoreBoard.Controls.Description:SetFont("Trebuchet18")
        FAdmin.ScoreBoard.Controls.Description:SetPos(FAdmin.ScoreBoard.X + 90, FAdmin.ScoreBoard.Y + 50)
    end
    FAdmin.ScoreBoard.Controls.Description:SetVisible(true)

    FAdmin.ScoreBoard.Controls.ServerSettingsLabel = FAdmin.ScoreBoard.Controls.ServerSettingsLabel or vgui.Create("DLabel")
    FAdmin.ScoreBoard.Controls.ServerSettingsLabel:SetFont("ScoreboardSubtitle")
    FAdmin.ScoreBoard.Controls.ServerSettingsLabel:SetText("Server settings")
    FAdmin.ScoreBoard.Controls.ServerSettingsLabel:SetColor(Color(200,200,200,200))
    FAdmin.ScoreBoard.Controls.ServerSettingsLabel:SizeToContents()
    FAdmin.ScoreBoard.Controls.ServerSettingsLabel:SetPos(FAdmin.ScoreBoard.Width-150, FAdmin.ScoreBoard.Y + 68)
    FAdmin.ScoreBoard.Controls.ServerSettingsLabel:SetVisible(true)

    FAdmin.ScoreBoard.Controls.ServerSettings = FAdmin.ScoreBoard.Controls.ServerSettings or vgui.Create("DImageButton")
    FAdmin.ScoreBoard.Controls.ServerSettings:SetMaterial("vgui/gmod_tool")
    FAdmin.ScoreBoard.Controls.ServerSettings:SetPos(FAdmin.ScoreBoard.Width-200, FAdmin.ScoreBoard.Y - 20)
    FAdmin.ScoreBoard.Controls.ServerSettings:SizeToContents()
    FAdmin.ScoreBoard.Controls.ServerSettings:SetVisible(true)

    function FAdmin.ScoreBoard.Controls.ServerSettings:DoClick()
        FAdmin.ScoreBoard.ChangeView("Server")
    end

    if FAdmin.ScoreBoard.Controls.BackButton then FAdmin.ScoreBoard.Controls.BackButton:SetVisible(true) end

    FAdmin.ScoreBoard[FAdmin.ScoreBoard.CurrentView].Show()

    gui.EnableScreenClicker(true)
    hook.Add("HUDPaint", "FAdmin_ScoreBoard", FAdmin.ScoreBoard.DrawScoreBoard)
    hook.Call("FAdmin_ShowFAdminMenu")
    return true
end
concommand.Add("+FAdmin_menu", FAdmin.ScoreBoard.ShowScoreBoard)

hook.Add("ScoreboardShow", "FAdmin_scoreboard", function()
    if FAdmin.GlobalSetting.FAdmin or OverrideScoreboard:GetBool() then -- Don't show scoreboard when FAdmin is not installed on server
        return FAdmin.ScoreBoard.ShowScoreBoard()
    end
end)

function FAdmin.ScoreBoard.HideScoreBoard()
    if not FAdmin.GlobalSetting.FAdmin then return end
    FAdmin.ScoreBoard.Visible = false
    CloseDermaMenus()

    gui.EnableScreenClicker(false)
    hook.Remove("HUDPaint", "FAdmin_ScoreBoard")

    for _, v in pairs(FAdmin.ScoreBoard[FAdmin.ScoreBoard.CurrentView].Controls) do
        v:SetVisible(false)
    end

    for _, v in pairs(FAdmin.ScoreBoard.Controls) do
        v:SetVisible(false)
    end
    return true
end
concommand.Add("-FAdmin_menu", FAdmin.ScoreBoard.HideScoreBoard)

hook.Add("ScoreboardHide", "FAdmin_scoreboard", function()
    if FAdmin.GlobalSetting.FAdmin or OverrideScoreboard:GetBool() then -- Don't show scoreboard when FAdmin is not installed on server
        return FAdmin.ScoreBoard.HideScoreBoard()
    end
end)
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/cl_interface/cl_scoreboardMain.lua",[=[
local Sorted, SortDown = CreateClientConVar("FAdmin_SortPlayerList", "Team", true), CreateClientConVar("FAdmin_SortPlayerListDown", 1, true)
local allowedSorts = {
    ["Name"] = true,
    ["Team"] = true,
    ["Frags"] = true,
    ["Deaths"] = true,
    ["Ping"] = true
}

function FAdmin.ScoreBoard.Main.Show()
    local Sort = {}
    local ScreenWidth, ScreenHeight = ScrW(), ScrH()

    FAdmin.ScoreBoard.X = ScreenWidth * 0.05
    FAdmin.ScoreBoard.Y = ScreenHeight * 0.025
    FAdmin.ScoreBoard.Width = ScreenWidth * 0.9
    FAdmin.ScoreBoard.Height = ScreenHeight * 0.95

    FAdmin.ScoreBoard.ChangeView("Main")

    FAdmin.ScoreBoard.Main.Controls.FAdminPanelList = FAdmin.ScoreBoard.Main.Controls.FAdminPanelList or vgui.Create("DPanelList")
    FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:SetVisible(true)
    FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:Clear(true)
    FAdmin.ScoreBoard.Main.Controls.FAdminPanelList.Padding = 3
    FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:EnableVerticalScrollbar(true)


    FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:Clear(true)

    FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:SetPos(FAdmin.ScoreBoard.X + 20, FAdmin.ScoreBoard.Y + 90 + 30 + 20)
    FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:SetSize(FAdmin.ScoreBoard.Width - 40, FAdmin.ScoreBoard.Height - 90 - 30 - 20 - 20)

    Sort.Name = Sort.Name or vgui.Create("DLabel")
    Sort.Name:SetText("Sort by:     Name")
    Sort.Name:SetPos(FAdmin.ScoreBoard.X + 20, FAdmin.ScoreBoard.Y + 90 + 30)
    Sort.Name.Type = "Name"
    Sort.Name:SetVisible(true)

    Sort.Team = Sort.Team or vgui.Create("DLabel")
    Sort.Team:SetText("Team")
    Sort.Team:SetPos(ScreenWidth * 0.5 - 30, FAdmin.ScoreBoard.Y + 90 + 30)
    Sort.Team.Type = "Team"
    Sort.Team:SetVisible(true)

    Sort.Frags = Sort.Frags or vgui.Create("DLabel")
    Sort.Frags:SetText("Kills")
    Sort.Frags:SetPos(FAdmin.ScoreBoard.X + FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:GetWide() - 200, FAdmin.ScoreBoard.Y + 90 + 30)
    Sort.Frags.Type = "Frags"
    Sort.Frags:SetVisible(true)

    Sort.Deaths = Sort.Deaths or vgui.Create("DLabel")
    Sort.Deaths:SetText("Deaths")
    Sort.Deaths:SetPos(FAdmin.ScoreBoard.X + FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:GetWide() - 140, FAdmin.ScoreBoard.Y + 90 + 30)
    Sort.Deaths.Type = "Deaths"
    Sort.Deaths:SetVisible(true)

    Sort.Ping = Sort.Ping or vgui.Create("DLabel")
    Sort.Ping:SetText("Ping")
    Sort.Ping:SetPos(FAdmin.ScoreBoard.X + FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:GetWide() - 50, FAdmin.ScoreBoard.Y + 90 + 30)
    Sort.Ping.Type = "Ping"
    Sort.Ping:SetVisible(true)

    local sortBy = Sorted:GetString()
    sortBy = allowedSorts[sortBy] and sortBy or "Team"

    FAdmin.ScoreBoard.Main.PlayerListView(sortBy, SortDown:GetBool())

    for _, v in pairs(Sort) do
        v:SetFont("Trebuchet20")
        v:SizeToContents()

        local X, Y = v:GetPos()

        v.BtnSort = vgui.Create("DButton")
        v.BtnSort:SetText("")
        v.BtnSort.Type = "Down"
        v.BtnSort.Paint = function(panel, w, h) derma.SkinHook("Paint", "ButtonDown", panel, w, h) end
        v.BtnSort:SetSkin(GAMEMODE.Config.DarkRPSkin)
        if Sorted:GetString() == v.Type then
            v.BtnSort.Depressed = true
            v.BtnSort.Type = (SortDown:GetBool() and "Down") or "Up"
        end
        v.BtnSort:SetSize(16, 16)
        v.BtnSort:SetPos(X + v:GetWide() + 5, Y + 4)
        function v.BtnSort.DoClick()
            for _, b in pairs(Sort) do
                b.BtnSort.Depressed = b.BtnSort == v.BtnSort
            end
            v.BtnSort.Type = (v.BtnSort.Type == "Down" and "Up") or "Down"
            v.BtnSort.Paint = function(panel, w, h)
                derma.SkinHook("Paint", "Button" .. v.BtnSort.Type, panel, w, h)
            end

            RunConsoleCommand("FAdmin_SortPlayerList", v.Type)
            RunConsoleCommand("FAdmin_SortPlayerListDown", (v.BtnSort.Type == "Down" and "1") or "0")
            FAdmin.ScoreBoard.Main.Controls.FAdminPanelList:Clear(true)
            FAdmin.ScoreBoard.Main.PlayerListView(v.Type, v.BtnSort.Type == "Down")
        end
        table.insert(FAdmin.ScoreBoard.Main.Controls, v) -- Add them to the table so they get removed when you close the scoreboard
        table.insert(FAdmin.ScoreBoard.Main.Controls, v.BtnSort)
    end
end

function FAdmin.ScoreBoard.Main.AddPlayerRightClick(Name, func)
    FAdmin.PlayerIcon.RightClickOptions[Name] = func
end

FAdmin.StartHooks["CopySteamID"] = function()
    FAdmin.ScoreBoard.Main.AddPlayerRightClick("Copy SteamID", function(ply) SetClipboardText(ply:SteamID()) end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/cl_interface/cl_scoreboardPlayer.lua",[=[
FAdmin.ScoreBoard.Player.Information = {}
FAdmin.ScoreBoard.Player.ActionButtons = {}

function FAdmin.ScoreBoard.Player.Show(ply)
    ply = ply or FAdmin.ScoreBoard.Player.Player
    FAdmin.ScoreBoard.Player.Player = ply

    if not IsValid(ply) or not IsValid(FAdmin.ScoreBoard.Player.Player) then FAdmin.ScoreBoard.ChangeView("Main") return end

    local ScreenHeight = ScrH()

    FAdmin.ScoreBoard.Player.Controls.AvatarBackground = vgui.Create("AvatarImage")
    FAdmin.ScoreBoard.Player.Controls.AvatarBackground:SetPos(FAdmin.ScoreBoard.X + 20, FAdmin.ScoreBoard.Y + 100)
    FAdmin.ScoreBoard.Player.Controls.AvatarBackground:SetSize(184, 184)
    FAdmin.ScoreBoard.Player.Controls.AvatarBackground:SetPlayer(ply, 184)
    FAdmin.ScoreBoard.Player.Controls.AvatarBackground:SetVisible(true)

    FAdmin.ScoreBoard.Player.InfoPanels = FAdmin.ScoreBoard.Player.InfoPanels or {}
    for k, v in pairs(FAdmin.ScoreBoard.Player.InfoPanels) do
        if IsValid(v) then
            v:Remove()
            FAdmin.ScoreBoard.Player.InfoPanels[k] = nil
        end
    end

    if IsValid(FAdmin.ScoreBoard.Player.Controls.InfoPanel1) then
        FAdmin.ScoreBoard.Player.Controls.InfoPanel1:Remove()
    end

    FAdmin.ScoreBoard.Player.Controls.InfoPanel1 = vgui.Create("DListLayout")
    FAdmin.ScoreBoard.Player.Controls.InfoPanel1:SetPos(FAdmin.ScoreBoard.X + 20, FAdmin.ScoreBoard.Y + 100 + 184 + 5 --[[ + Avatar size]])
    FAdmin.ScoreBoard.Player.Controls.InfoPanel1:SetSize(184, ScreenHeight * 0.1 + 2)
    FAdmin.ScoreBoard.Player.Controls.InfoPanel1:SetVisible(true)
    FAdmin.ScoreBoard.Player.Controls.InfoPanel1:Clear(true)

    FAdmin.ScoreBoard.Player.Controls.InfoPanel2 = FAdmin.ScoreBoard.Player.Controls.InfoPanel2 or vgui.Create("FAdminPanelList")
    FAdmin.ScoreBoard.Player.Controls.InfoPanel2:SetPos(FAdmin.ScoreBoard.X + 25 + 184 --[[+ Avatar]], FAdmin.ScoreBoard.Y + 100)
    FAdmin.ScoreBoard.Player.Controls.InfoPanel2:SetSize(FAdmin.ScoreBoard.Width - 184 - 30 - 10, 184 + 5 + ScreenHeight * 0.1 + 2)
    FAdmin.ScoreBoard.Player.Controls.InfoPanel2:SetVisible(true)
    FAdmin.ScoreBoard.Player.Controls.InfoPanel2:Clear(true)

    local function AddInfoPanel()
        local pan = FAdmin.ScoreBoard.Player.Controls.InfoPanel2:Add("DListLayout")
        pan:SetSize(1, FAdmin.ScoreBoard.Player.Controls.InfoPanel2:GetTall())

        table.insert(FAdmin.ScoreBoard.Player.InfoPanels, pan)
        return pan
    end

    local SelectedPanel = AddInfoPanel() -- Make first panel to put the first things in

    for k, v in pairs(FAdmin.ScoreBoard.Player.Information) do
        SelectedPanel:Dock(LEFT)
        local Value = v.func(FAdmin.ScoreBoard.Player.Player)
        --if not Value or Value == "" then return --[[ Value = "N/A" ]] end
        if Value and Value ~= "" then

            local Text = vgui.Create("DLabel")
            Text:Dock(LEFT)
            Text:SetFont("TabLarge")
            Text:SetText(v.name .. ": " .. Value)
            Text:SizeToContents()
            Text:SetColor(Color(200,200,200,200))
            Text:SetTooltip("Click to copy " .. v.name .. " to clipboard")
            Text:SetMouseInputEnabled(true)

            function Text:OnMousePressed(mcode)
                self:SetTooltip(v.name .. " copied to clipboard!")
                ChangeTooltip(self)
                SetClipboardText(Value)
                self:SetTooltip("Click to copy " .. v.name .. " to clipboard")
            end

            timer.Create("FAdmin_Scoreboard_text_update_" .. v.name, 1, 0, function()
                if not IsValid(ply) or not IsValid(FAdmin.ScoreBoard.Player.Player) or not IsValid(Text) then
                    timer.Remove("FAdmin_Scoreboard_text_update_" .. v.name)
                    if FAdmin.ScoreBoard.Visible and (not IsValid(ply) or not IsValid(FAdmin.ScoreBoard.Player.Player)) then FAdmin.ScoreBoard.ChangeView("Main") end
                    return
                end
                Value = v.func(FAdmin.ScoreBoard.Player.Player)
                if not Value or Value == "" then Value = "N/A" end
                Text:SetText(v.name .. ": " .. Value)
            end)

            if (#FAdmin.ScoreBoard.Player.Controls.InfoPanel1:GetChildren() * 17 + 17) <= FAdmin.ScoreBoard.Player.Controls.InfoPanel1:GetTall() and not v.NewPanel then
                FAdmin.ScoreBoard.Player.Controls.InfoPanel1:Add(Text)
            else
                if #SelectedPanel:GetChildren() * 17 + 17 >= SelectedPanel:GetTall() or v.NewPanel then
                    SelectedPanel = AddInfoPanel() -- Add new panel if the last one is full
                end
                SelectedPanel:Add(Text)
                if Text:GetWide() > SelectedPanel:GetWide() then
                    SelectedPanel:SetWide(Text:GetWide() + 40)
                end
            end
        end
    end

    local CatColor = team.GetColor(ply:Team())
    if GAMEMODE.Name == "Sandbox" then
        CatColor = Color(100, 150, 245, 255)
        if ply:Team() == TEAM_CONNECTING then
            CatColor = Color(200, 120, 50, 255)
        elseif ply:IsAdmin() then
            CatColor = Color(30, 200, 50, 255)
        end

        if ply:GetFriendStatus() == "friend" then
            CatColor = Color(236, 181, 113, 255)
        end
    end
    CatColor = hook.Run("FAdmin_PlayerRowColour", ply, CatColor) or CatColor

    FAdmin.ScoreBoard.Player.Controls.ButtonCat = FAdmin.ScoreBoard.Player.Controls.ButtonCat or vgui.Create("FAdminPlayerCatagory")
    FAdmin.ScoreBoard.Player.Controls.ButtonCat:SetLabel("  Player options!")
    FAdmin.ScoreBoard.Player.Controls.ButtonCat.CatagoryColor = CatColor
    FAdmin.ScoreBoard.Player.Controls.ButtonCat:SetSize(FAdmin.ScoreBoard.Width - 40, 100)
    FAdmin.ScoreBoard.Player.Controls.ButtonCat:SetPos(FAdmin.ScoreBoard.X + 20, FAdmin.ScoreBoard.Y + 100 + FAdmin.ScoreBoard.Player.Controls.InfoPanel2:GetTall() + 5)
    FAdmin.ScoreBoard.Player.Controls.ButtonCat:SetVisible(true)

    function FAdmin.ScoreBoard.Player.Controls.ButtonCat:Toggle()
    end

    FAdmin.ScoreBoard.Player.Controls.ButtonPanel = FAdmin.ScoreBoard.Player.Controls.ButtonPanel or vgui.Create("FAdminPanelList", FAdmin.ScoreBoard.Player.Controls.ButtonCat)
    FAdmin.ScoreBoard.Player.Controls.ButtonPanel:SetSpacing(5)
    FAdmin.ScoreBoard.Player.Controls.ButtonPanel:EnableHorizontal(true)
    FAdmin.ScoreBoard.Player.Controls.ButtonPanel:EnableVerticalScrollbar(true)
    FAdmin.ScoreBoard.Player.Controls.ButtonPanel:SizeToContents()
    FAdmin.ScoreBoard.Player.Controls.ButtonPanel:SetVisible(true)
    FAdmin.ScoreBoard.Player.Controls.ButtonPanel:SetSize(0, (ScreenHeight - FAdmin.ScoreBoard.Y - 40) - (FAdmin.ScoreBoard.Y + 100 + FAdmin.ScoreBoard.Player.Controls.InfoPanel2:GetTall() + 5))
    FAdmin.ScoreBoard.Player.Controls.ButtonPanel:Clear()
    FAdmin.ScoreBoard.Player.Controls.ButtonPanel:DockMargin(5, 5, 5, 5)

    for _, v in ipairs(FAdmin.ScoreBoard.Player.ActionButtons) do
        if v.Visible == true or (isfunction(v.Visible) and v.Visible(FAdmin.ScoreBoard.Player.Player) == true) then
            local ActionButton = vgui.Create("FAdminActionButton")
            local imageType = TypeID(v.Image)
            if imageType == TYPE_STRING then
                ActionButton:SetImage(v.Image or "icon16/exclamation")
            elseif imageType == TYPE_TABLE then
                ActionButton:SetImage(v.Image[1])
                if v.Image[2] then ActionButton:SetImage2(v.Image[2]) end
            elseif imageType == TYPE_FUNCTION then
                local img1, img2 = v.Image(ply)
                ActionButton:SetImage(img1)
                if img2 then ActionButton:SetImage2(img2) end
            else
                ActionButton:SetImage("icon16/exclamation")
            end
            local name = v.Name
            if isfunction(name) then name = name(FAdmin.ScoreBoard.Player.Player) end
            ActionButton:SetText(DarkRP.deLocalise(name))
            ActionButton:SetBorderColor(v.color)

            function ActionButton:DoClick()
                if not IsValid(FAdmin.ScoreBoard.Player.Player) then return end
                return v.Action(FAdmin.ScoreBoard.Player.Player, self)
            end
            FAdmin.ScoreBoard.Player.Controls.ButtonPanel:AddItem(ActionButton)
            if v.OnButtonCreated then
                v.OnButtonCreated(FAdmin.ScoreBoard.Player.Player, ActionButton)
            end
        end
    end
    FAdmin.ScoreBoard.Player.Controls.ButtonPanel:Dock(TOP)
end

function FAdmin.ScoreBoard.Player:AddInformation(name, func, ForceNewPanel) -- ForeNewPanel is to start a new column
    table.insert(FAdmin.ScoreBoard.Player.Information, {name = name, func = func, NewPanel = ForceNewPanel})
end

function FAdmin.ScoreBoard.Player:AddActionButton(Name, Image, color, Visible, Action, OnButtonCreated)
    table.insert(FAdmin.ScoreBoard.Player.ActionButtons, {Name = Name, Image = Image, color = color, Visible = Visible, Action = Action, OnButtonCreated = OnButtonCreated})
end

FAdmin.ScoreBoard.Player:AddInformation("Name", function(ply) return ply:Nick() end)
FAdmin.ScoreBoard.Player:AddInformation("Kills", function(ply) return ply:Frags() end)
FAdmin.ScoreBoard.Player:AddInformation("Deaths", function(ply) return ply:Deaths() end)
FAdmin.ScoreBoard.Player:AddInformation("Health", function(ply) return ply:Health() end)
FAdmin.ScoreBoard.Player:AddInformation("Ping", function(ply) return ply:Ping() end)
FAdmin.ScoreBoard.Player:AddInformation("SteamID", function(ply) return ply:SteamID() end, true)
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/cl_interface/cl_scoreboardServer.lua",[=[
FAdmin.ScoreBoard.Server.Information = {} -- Compatibility for autoreload
FAdmin.ScoreBoard.Server.ActionButtons = {} -- Refresh server buttons when reloading gamemode

local function MakeServerOptions()
    local _, YPos, Width = 20, FAdmin.ScoreBoard.Y + 120 + FAdmin.ScoreBoard.Height / 5 + 20, (FAdmin.ScoreBoard.Width - 40) / 3

    FAdmin.ScoreBoard.Server.Controls.ServerActionsCat = FAdmin.ScoreBoard.Server.Controls.ServerActionsCat or vgui.Create("FAdminPlayerCatagory")
    FAdmin.ScoreBoard.Server.Controls.ServerActionsCat:SetLabel("  Server Actions")
    FAdmin.ScoreBoard.Server.Controls.ServerActionsCat.CatagoryColor = Color(155, 0, 0, 255)
    FAdmin.ScoreBoard.Server.Controls.ServerActionsCat:SetSize(Width-5, FAdmin.ScoreBoard.Height - 20 - YPos)
    FAdmin.ScoreBoard.Server.Controls.ServerActionsCat:SetPos(FAdmin.ScoreBoard.X + 20, YPos)
    FAdmin.ScoreBoard.Server.Controls.ServerActionsCat:SetVisible(true)
    function FAdmin.ScoreBoard.Server.Controls.ServerActionsCat:Toggle()
    end

    FAdmin.ScoreBoard.Server.Controls.ServerActions = FAdmin.ScoreBoard.Server.Controls.ServerActions or vgui.Create("FAdminPanelList")
    FAdmin.ScoreBoard.Server.Controls.ServerActionsCat:SetContents(FAdmin.ScoreBoard.Server.Controls.ServerActions)
    FAdmin.ScoreBoard.Server.Controls.ServerActions:SetTall(FAdmin.ScoreBoard.Height - 20 - YPos)
    for k, v in pairs(FAdmin.ScoreBoard.Server.Controls.ServerActions:GetChildren()) do
        if k == 1 then continue end
        v:Remove()
    end

    FAdmin.ScoreBoard.Server.Controls.PlayerActionsCat = FAdmin.ScoreBoard.Server.Controls.PlayerActionsCat or vgui.Create("FAdminPlayerCatagory")
    FAdmin.ScoreBoard.Server.Controls.PlayerActionsCat:SetLabel("  Player Actions")
    FAdmin.ScoreBoard.Server.Controls.PlayerActionsCat.CatagoryColor = Color(0, 155, 0, 255)
    FAdmin.ScoreBoard.Server.Controls.PlayerActionsCat:SetSize(Width-5, FAdmin.ScoreBoard.Height - 20 - YPos)
    FAdmin.ScoreBoard.Server.Controls.PlayerActionsCat:SetPos(FAdmin.ScoreBoard.X + 20 + Width, YPos)
    FAdmin.ScoreBoard.Server.Controls.PlayerActionsCat:SetVisible(true)
    function FAdmin.ScoreBoard.Server.Controls.PlayerActionsCat:Toggle()
    end

    FAdmin.ScoreBoard.Server.Controls.PlayerActions = FAdmin.ScoreBoard.Server.Controls.PlayerActions or vgui.Create("FAdminPanelList")
    FAdmin.ScoreBoard.Server.Controls.PlayerActionsCat:SetContents(FAdmin.ScoreBoard.Server.Controls.PlayerActions)
    FAdmin.ScoreBoard.Server.Controls.PlayerActions:SetTall(FAdmin.ScoreBoard.Height - 20 - YPos)
    for k, v in pairs(FAdmin.ScoreBoard.Server.Controls.PlayerActions:GetChildren()) do
        if k == 1 then continue end
        v:Remove()
    end

    FAdmin.ScoreBoard.Server.Controls.ServerSettingsCat = FAdmin.ScoreBoard.Server.Controls.ServerSettingsCat or vgui.Create("FAdminPlayerCatagory")
    FAdmin.ScoreBoard.Server.Controls.ServerSettingsCat:SetLabel("  Server Settings")
    FAdmin.ScoreBoard.Server.Controls.ServerSettingsCat.CatagoryColor = Color(0, 0, 155, 255)
    FAdmin.ScoreBoard.Server.Controls.ServerSettingsCat:SetSize(Width-5, FAdmin.ScoreBoard.Height - 20 - YPos)
    FAdmin.ScoreBoard.Server.Controls.ServerSettingsCat:SetPos(FAdmin.ScoreBoard.X + 20 + Width * 2, YPos)
    FAdmin.ScoreBoard.Server.Controls.ServerSettingsCat:SetVisible(true)
    function FAdmin.ScoreBoard.Server.Controls.ServerSettingsCat:Toggle()
    end

    FAdmin.ScoreBoard.Server.Controls.ServerSettings = FAdmin.ScoreBoard.Server.Controls.ServerSettings or vgui.Create("FAdminPanelList")
    FAdmin.ScoreBoard.Server.Controls.ServerSettingsCat:SetContents(FAdmin.ScoreBoard.Server.Controls.ServerSettings)
    FAdmin.ScoreBoard.Server.Controls.ServerSettings:SetTall(FAdmin.ScoreBoard.Height - 20 - YPos)
    for k, v in pairs(FAdmin.ScoreBoard.Server.Controls.ServerSettings:GetChildren()) do
        if k == 1 then continue end
        v:Remove()
    end

    for k, v in ipairs(FAdmin.ScoreBoard.Server.ActionButtons) do
        local visible = v.Visible == true or (isfunction(v.Visible) and v.Visible(LocalPlayer()) == true)

        local ActionButton = vgui.Create("FAdminActionButton")
        local imageType = TypeID(v.Image)
        if imageType == TYPE_STRING then
            ActionButton:SetImage(v.Image or "icon16/exclamation")
        elseif imageType == TYPE_TABLE then
            ActionButton:SetImage(v.Image[1])
            if v.Image[2] then ActionButton:SetImage2(v.Image[2]) end
        elseif imageType == TYPE_FUNCTION then
            local img1, img2 = v.Image()
            ActionButton:SetImage(img1)
            if img2 then ActionButton:SetImage2(img2) end
        else
            ActionButton:SetImage("icon16/exclamation")
        end
        local name = v.Name
        if isfunction(name) then name = name() end
        ActionButton:SetText(DarkRP.deLocalise(name))
        ActionButton:SetBorderColor(visible and v.color or Color(120, 120, 120))
        ActionButton:SetDisabled(not visible)
        ActionButton:Dock(TOP)

        function ActionButton:DoClick()
            return v.Action(self)
        end

        FAdmin.ScoreBoard.Server.Controls[v.TYPE]:Add(ActionButton)
        if v.OnButtonCreated then
            v.OnButtonCreated(ActionButton)
        end
    end
end

function FAdmin.ScoreBoard.Server:AddServerAction(Name, Image, color, Visible, Action, OnButtonCreated)
    table.insert(FAdmin.ScoreBoard.Server.ActionButtons, {TYPE = "ServerActions", Name = Name, Image = Image, color = color, Visible = Visible, Action = Action, OnButtonCreated = OnButtonCreated})
end

function FAdmin.ScoreBoard.Server:AddPlayerAction(Name, Image, color, Visible, Action, OnButtonCreated)
    table.insert(FAdmin.ScoreBoard.Server.ActionButtons, {TYPE = "PlayerActions", Name = Name, Image = Image, color = color, Visible = Visible, Action = Action, OnButtonCreated = OnButtonCreated})
end

function FAdmin.ScoreBoard.Server:AddServerSetting(Name, Image, color, Visible, Action, OnButtonCreated)
    table.insert(FAdmin.ScoreBoard.Server.ActionButtons, {TYPE = "ServerSettings", Name = Name, Image = Image, color = color, Visible = Visible, Action = Action, OnButtonCreated = OnButtonCreated})
end

function FAdmin.ScoreBoard.Server.Show(ply)
    FAdmin.ScoreBoard.Server.InfoPanels = FAdmin.ScoreBoard.Server.InfoPanels or {}
    for k, v in pairs(FAdmin.ScoreBoard.Server.InfoPanels) do
        if IsValid(v) then
            v:Remove()
            FAdmin.ScoreBoard.Server.InfoPanels[k] = nil
        end
    end

    if IsValid(FAdmin.ScoreBoard.Server.Controls.InfoPanel) then
        FAdmin.ScoreBoard.Server.Controls.InfoPanel:Remove()
    end
    FAdmin.ScoreBoard.Server.Controls.InfoPanel = vgui.Create("FAdminPanelList")
    FAdmin.ScoreBoard.Server.Controls.InfoPanel:SetPos(FAdmin.ScoreBoard.X + 20, FAdmin.ScoreBoard.Y + 120)
    FAdmin.ScoreBoard.Server.Controls.InfoPanel:SetSize(FAdmin.ScoreBoard.Width - 40, FAdmin.ScoreBoard.Height / 5)
    FAdmin.ScoreBoard.Server.Controls.InfoPanel:SetVisible(true)
    FAdmin.ScoreBoard.Server.Controls.InfoPanel:Clear(true)

    local function AddInfoPanel()
        local pan = vgui.Create("FAdminPanelList")
        pan:SetSize(1, FAdmin.ScoreBoard.Server.Controls.InfoPanel:GetTall())
        pan:Dock(LEFT)
        FAdmin.ScoreBoard.Server.Controls.InfoPanel:Add(pan)

        table.insert(FAdmin.ScoreBoard.Server.InfoPanels, pan)
        return pan
    end

    local SelectedPanel = AddInfoPanel() -- Make first panel to put the first things in

    for _, v in pairs(FAdmin.ScoreBoard.Server.Information) do
        local Text = vgui.Create("DLabel")
        Text:SetFont("TabLarge")
        Text:SetColor(Color(255,255,255,200))
        Text:Dock(TOP)
        Text.Func = v.Func

        local EndText
        local function RefreshText()
            local Value = v.func()

            if not Value or Value == "" then
                Value = "N/A"
            end

            EndText = v.name .. ":  " .. Value
            local strLen = string.len(EndText)

            if strLen > 40 then
                local NewValue = string.sub(EndText, 1, 40)

                for i = 40, strLen, 34 do
                    NewValue = NewValue .. "\n        " .. string.sub(EndText, i + 1, i + 34)
                end

                EndText = NewValue
            else
                local MaxWidth = 240
                surface.SetFont("TabLarge")
                local TextWidth = surface.GetTextSize(v.name .. ": " .. Value)

                if TextWidth <= MaxWidth then
                    local SpacesAmount = (MaxWidth - TextWidth) / 3
                    local Spaces = ""

                    for i = 1, SpacesAmount, 1 do
                        Spaces = Spaces .. " "
                    end

                    EndText = v.name .. ":" .. Spaces .. Value
                end
            end

            Text:SetText(DarkRP.deLocalise(EndText))
            Text:SizeToContents()
            Text:SetTooltip("Click to copy " .. v.name .. " to clipboard")
            Text:SetMouseInputEnabled(true)
        end

        RefreshText()

        function Text:OnMousePressed(mcode)
            self:SetTooltip(v.name .. " copied to clipboard!")
            ChangeTooltip(self)
            SetClipboardText(v.func() or "")
            self:SetTooltip("Click to copy " .. v.name .. " to clipboard")
        end

        timer.Create("FAdmin_Scoreboard_text_update_" .. v.name, 1, 0, function()
            if not IsValid(Text) then
                timer.Remove("FAdmin_Scoreboard_text_update_" .. v.name)
                FAdmin.ScoreBoard.ChangeView("Main")

                return
            end

            RefreshText()
        end)

        if #SelectedPanel:GetChildren() * 17 + 17 >= SelectedPanel:GetTall() or v.NewPanel then
            SelectedPanel = AddInfoPanel()
        end
        -- Add new panel if the last one is full
        SelectedPanel:Add(Text)
        if Text:GetWide() > SelectedPanel:GetWide() then
            SelectedPanel:SetWide(Text:GetWide() + 40)
        end
    end

    MakeServerOptions()
end

function FAdmin.ScoreBoard.Server:AddInformation(name, func, ForceNewPanel) -- ForeNewPanel is to start a new column
    table.insert(FAdmin.ScoreBoard.Server.Information, {name = name, func = func, NewPanel = ForceNewPanel})
end

FAdmin.ScoreBoard.Server:AddInformation("Hostname", GetHostName)
FAdmin.ScoreBoard.Server:AddInformation("Gamemode", function() return GAMEMODE.Name end)
FAdmin.ScoreBoard.Server:AddInformation("Author", function() return GAMEMODE.Author end)
FAdmin.ScoreBoard.Server:AddInformation("Map", game.GetMap)
FAdmin.ScoreBoard.Server:AddInformation("Players", function() return player.GetCount() .. "/" .. game.MaxPlayers() end)
FAdmin.ScoreBoard.Server:AddInformation("Ping", function() return LocalPlayer():Ping() end)

]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/cl_interface/cl_start.lua",[=[
FAdmin.ScoreBoard = FAdmin.ScoreBoard or {}

local ScreenWidth, ScreenHeight = ScrW(), ScrH()

FAdmin.ScoreBoard.X = ScreenWidth * 0.05
FAdmin.ScoreBoard.Y = ScreenHeight * 0.025
FAdmin.ScoreBoard.Width = ScreenWidth * 0.9
FAdmin.ScoreBoard.Height = ScreenHeight * 0.95

FAdmin.ScoreBoard.Controls = FAdmin.ScoreBoard.Controls or {}
FAdmin.ScoreBoard.CurrentView = "Main"

FAdmin.ScoreBoard.Main = FAdmin.ScoreBoard.Main or {}
FAdmin.ScoreBoard.Main.Controls = FAdmin.ScoreBoard.Main.Controls or {}
FAdmin.ScoreBoard.Main.Logo = "gui/gmod_logo"

FAdmin.ScoreBoard.Player = FAdmin.ScoreBoard.Player or {}
FAdmin.ScoreBoard.Player.Controls = FAdmin.ScoreBoard.Player.Controls or {}
FAdmin.ScoreBoard.Player.Player = NULL
FAdmin.ScoreBoard.Player.Logo = "fadmin/back"

FAdmin.ScoreBoard.Server = FAdmin.ScoreBoard.Server or {}
FAdmin.ScoreBoard.Server.Controls = FAdmin.ScoreBoard.Server.Controls or {}
FAdmin.ScoreBoard.Server.Logo = "fadmin/back"
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/cl_interface/sh_commontimes.lua",[=[
--[[---------------------------------------------------------------------------
Common times for several punishment actions
---------------------------------------------------------------------------]]
FAdmin.PlayerActions.commonTimes = {}
FAdmin.PlayerActions.commonTimes[0] = "indefinitely"
FAdmin.PlayerActions.commonTimes[10] = "10 seconds"
FAdmin.PlayerActions.commonTimes[30] = "30 seconds"
FAdmin.PlayerActions.commonTimes[60] = "1 minute"
FAdmin.PlayerActions.commonTimes[300] = "5 minutes"
FAdmin.PlayerActions.commonTimes[600] = "10 minutes"

function FAdmin.PlayerActions.addTimeSubmenu(menu, submenuText, submenuClick, submenuItemClick)
    local SubMenu = menu:AddSubMenu(submenuText, submenuClick)

    local Padding = vgui.Create("DPanel")
    Padding:SetPaintBackgroundEnabled(false)
    Padding:SetSize(1,5)
    SubMenu:AddPanel(Padding)

    local SubMenuTitle = vgui.Create("DLabel")
    SubMenuTitle:SetText("  Time:\n")
    SubMenuTitle:SetFont("UiBold")
    SubMenuTitle:SizeToContents()
    SubMenuTitle:SetTextColor(color_black)

    SubMenu:AddPanel(SubMenuTitle)

    for secs, Time in SortedPairs(FAdmin.PlayerActions.commonTimes) do
        SubMenu:AddOption(Time, function() submenuItemClick(secs) end)
    end
end

function FAdmin.PlayerActions.addTimeMenu(ItemClick)
    local menu = DermaMenu()

    local Padding = vgui.Create("DPanel")
    Padding:SetPaintBackgroundEnabled(false)
    Padding:SetSize(1,5)
    menu:AddPanel(Padding)

    local Title = vgui.Create("DLabel")
    Title:SetText("  Time:\n")
    Title:SetFont("UiBold")
    Title:SizeToContents()
    Title:SetTextColor(color_black)

    menu:AddPanel(Title)

    for secs, Time in SortedPairs(FAdmin.PlayerActions.commonTimes) do
        menu:AddOption(Time, function() ItemClick(secs) end)
    end
    menu:Open()
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/cleanup/cl_init.lua",[=[
FAdmin.StartHooks["CleanUp"] = function()
    FAdmin.Access.AddPrivilege("CleanUp", 2)
    FAdmin.Commands.AddCommand("ClearDecals", nil)
    FAdmin.Commands.AddCommand("StopSounds", nil)
    FAdmin.Commands.AddCommand("CleanUp", nil)

    FAdmin.ScoreBoard.Server:AddServerAction("Clear decals", "fadmin/icons/cleanup", Color(155, 0, 0, 255), function(ply) return FAdmin.Access.PlayerHasPrivilege(ply, "CleanUp") end, function(ply, button)
        RunConsoleCommand("_FAdmin", "ClearDecals")
    end)

    FAdmin.ScoreBoard.Server:AddServerAction("Stop all sounds", "fadmin/icons/cleanup", Color(155, 0, 0, 255), function(ply) return FAdmin.Access.PlayerHasPrivilege(ply, "CleanUp") end, function(ply, button)
        RunConsoleCommand("_FAdmin", "StopSounds")
    end)

    usermessage.Hook("FAdmin_StopSounds", function()
        RunConsoleCommand("stopsound") -- bypass for ConCommand blocking it
    end)

    FAdmin.ScoreBoard.Server:AddServerAction("Clean up server", "fadmin/icons/cleanup", Color(155, 0, 0, 255), function(ply) return FAdmin.Access.PlayerHasPrivilege(ply, "CleanUp") end, function(ply, button)
        RunConsoleCommand("_FAdmin", "CleanUp")
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/commands/cl_chatcommands.lua",[=[
local Options = {}
local targets
local colorBackground = Color(0, 0, 0, 200)
local colorHighlight = Color(255, 125, 0, 200)
hook.Add("ChatTextChanged", "FAdmin_Chat_autocomplete", function(text)
    if not FAdmin.GlobalSetting.FAdmin then return end
    Options = {}
    local prefix = GetGlobalString("FAdmin_commandprefix")
    prefix = prefix ~= '' and prefix or '/'

    if string.sub(text, 1, 1) ~= prefix then targets = nil return end

    local TExplode = string.Explode(" ", string.sub(text, 2))
    if not TExplode[1] then return end
    local Command = string.lower(TExplode[1])
    local Args = table.Copy(TExplode)
    Args[1] = nil
    Args = table.ClearKeys(Args)


    local optionsCount = 0
    for k, v in pairs(FAdmin.Commands.List) do
        if string.find(string.lower(k), Command, 1, true) ~= 1 then continue end

        Options[prefix .. k] = table.Copy(v.ExtraArgs)

        optionsCount = optionsCount + 1
    end

    local ChatBoxPosX, ChatBoxPosY = chat.GetChatBoxPos()
    local ChatBoxWidth = chat.GetChatBoxSize() -- Don't need height
    local DidMakeShorter = false
    table.sort(Options)
    local i = 1
    for k in pairs(Options) do
        local Pos = ChatBoxPosY + i * 24
        if Pos + 24 > ScrH() then
            Options[k] = nil
            DidMakeShorter = true
            optionsCount = optionsCount - 1
        end
        i = i + 1
    end

    -- Player arguments
    local firstVal = table.GetFirstValue(Options)
    if optionsCount == 1 and firstVal[#Args] and string.match(firstVal[#Args], ".Player.") then
        local players = {}

        for _, v in pairs(FAdmin.FindPlayer(Args[#Args]) or {}) do
            if not IsValid(v) then continue end
            table.insert(players, v:Nick())
        end

        targets = table.concat(players, ", ")
    end

    local xPos = ChatBoxPosX + ChatBoxWidth + 2
    hook.Add("HUDPaint", "FAdmin_Chat_autocomplete", function()
        local j = 0
        for option, args in pairs(Options) do
            draw.WordBox(4, xPos, ChatBoxPosY + j * 24, option, "UiBold", colorBackground, color_white)

            for k, arg in pairs(args) do
                draw.WordBox(4, xPos + k * 130, ChatBoxPosY + j * 24, arg, "UiBold", colorBackground, color_white)
            end

            j = j + 1
        end

        if targets then
            draw.WordBox(4, xPos, ChatBoxPosY + j * 24, "Targets: " .. targets, "UiBold", colorHighlight, color_white)
        end

        if DidMakeShorter then
            draw.WordBox(4, xPos, ChatBoxPosY + j * 24, "...", "UiBold", colorBackground, color_white)
        end
    end)
end)

hook.Add("FinishChat", "FAdmin_Chat_autocomplete", function() hook.Remove("HUDPaint", "FAdmin_Chat_autocomplete") end)

local plyIndex = 1

hook.Add("OnChatTab", "FAdmin_Chat_autocomplete", function(text)
    if not FAdmin.GlobalSetting.FAdmin then return end

    for command in pairs(Options) do
        if string.find(text, " ") == nil then
            return string.sub(command, 1, string.find(command, " "))
        elseif string.find(text, " ") then
            plyIndex = plyIndex + 1

            if plyIndex > player.GetCount() then
                plyIndex = 1
            end

            return string.sub(command, 1, string.find(command, " ")) .. " " .. string.sub(player.GetAll()[plyIndex]:Nick(), 1, string.find(player.GetAll()[plyIndex]:Nick(), " "))
        end
    end
end)

FAdmin.StartHooks["Chatcommands"] = function()
    FAdmin.ScoreBoard.Server:AddServerSetting("Set FAdmin's chat command prefix", "fadmin/icons/message", Color(0, 0, 155, 255), function(ply) return FAdmin.Access.PlayerHasPrivilege(ply, "ServerSetting") end, function()
        local prefix = GetGlobalString("FAdmin_commandprefix")
        prefix = prefix ~= '' and prefix or '/'
        Derma_StringRequest("Set chat command prefix", "Make sure it's only one character!", prefix, fp{RunConsoleCommand, "_Fadmin", "CommandPrefix"})
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/commands/cl_concommands.lua",[=[
local function AutoComplete(command, args)
    local autocomplete = {}
    args = string.Explode(" ", args)
    table.remove(args, 1) --Remove the first space
    if args[1] == "" then
        for k in pairs(FAdmin.Commands.List) do
            table.insert(autocomplete, command .. " " .. k)
        end
    elseif not args[2] or args[3] then
        for k, v in pairs(FAdmin.Commands.List) do
            if string.sub(k, 1, string.len(args[1])) == args[1] then
                local ExtraArgs = table.concat(v.ExtraArgs, "    ")
                table.insert(autocomplete, command .. " " .. k .. "        " .. ExtraArgs)
            end
        end
    elseif not args[3] and FAdmin.Commands.List[string.lower(args[1])] and FAdmin.Commands.List[string.lower(args[1])].ExtraArgs[1] == "<Player>" then
        for _, v in ipairs(player.GetAll()) do
            if args[2] == "" or table.HasValue(FAdmin.FindPlayer(args[2]) or {}, v) then
                table.insert(autocomplete, command .. " " .. args[1] .. " " .. v:Nick())
            end
        end
    end
    table.sort(autocomplete)
    return autocomplete
end
concommand.Add("FAdmin", function(ply, cmd, args)
    RunConsoleCommand("_" .. cmd, unpack(args))
end, AutoComplete)
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/commands/sh_concommands.lua",[=[
FAdmin.Commands = {}
FAdmin.Commands.List = {}

function FAdmin.Commands.AddCommand(name, callback, ...)
    FAdmin.Commands.List[string.lower(name)] = {callback = callback, ExtraArgs = {...}}
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/logging/sh_shared.lua",[=[
local logging = CreateConVar("FAdmin_logging", 1, {FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE})

if SERVER then return end
FAdmin.StartHooks["Logging"] = function()
    FAdmin.Access.AddPrivilege("Logging", 3)
    FAdmin.Commands.AddCommand("Logging", nil)

    FAdmin.ScoreBoard.Server:AddServerSetting(function() return (logging:GetBool() and "Disable" or "Enable") .. " Logging" end,
    function() return "fadmin/icons/message", logging:GetBool() and "fadmin/icons/disable" end,
    Color(0, 0, 155, 255), function(ply) return FAdmin.Access.PlayerHasPrivilege(ply, "Logging") end, function(button)
        button:SetImage2((not logging:GetBool() and "fadmin/icons/disable") or "null")
        button:SetText((not logging:GetBool() and "Disable" or "Enable") .. " Logging")
        button:GetParent():InvalidateLayout()

        RunConsoleCommand("_Fadmin", "Logging", logging:GetBool() and 0 or 1)
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/messaging/cl_init.lua",[=[
local showChat = CreateClientConVar("FAdmin_ShowChatNotifications", 1, true, false)

local HUDNote_c = 0
local HUDNote_i = 1
local HUDNotes = {}

--Notify ripped off the Sandbox notify, changed to my likings
function FAdmin.Messages.AddMessage(MsgType, Message)
    local tab = {}
    tab.text    = Message
    tab.recv    = SysTime()
    tab.velx    = 0
    tab.vely    = -5
    surface.SetFont("GModNotify")
    local w, _  = surface.GetTextSize(Message)
    tab.x       = ScrW() / 2 + w * 0.5 + (ScrW() / 20)
    tab.y       = ScrH()
    tab.a       = 255
    local MsgTypeNames = {"ERROR", "NOTIFY", "QUESTION", "GOOD", "BAD"}
    if not MsgTypeNames[MsgType] then return end
    tab.col = FAdmin.Messages.MsgTypes[MsgTypeNames[MsgType]].COLOR

    table.insert(HUDNotes, tab)

    HUDNote_c = HUDNote_c + 1
    HUDNote_i = HUDNote_i + 1

    LocalPlayer():EmitSound("npc/turret_floor/click1.wav", 30, 100)
end

usermessage.Hook("FAdmin_SendMessage", function(u) FAdmin.Messages.AddMessage(u:ReadShort(), u:ReadString()) end)


local function DrawNotice(k, v, i)
    local H = ScrH() / 1024
    local x = v.x - 75 * H
    local y = v.y - 27
    surface.SetFont("GModNotify")
    local w, h = surface.GetTextSize(v.text)
    h = h + 16
    local col = v.col

    draw.RoundedBox(4, x - w - h + 24, y - 8, w + h - 16, h, col)
    -- Draw Icon
    surface.SetDrawColor(255, 255, 255, v.a)

    draw.DrawNonParsedSimpleText(v.text, "GModNotify", x + 1, y + 1, Color(0, 0, 0, v.a * 0.8), TEXT_ALIGN_RIGHT)
    draw.DrawNonParsedSimpleText(v.text, "GModNotify", x - 1, y - 1, Color(0, 0, 0, v.a * 0.5), TEXT_ALIGN_RIGHT)
    draw.DrawNonParsedSimpleText(v.text, "GModNotify", x + 1, y - 1, Color(0, 0, 0, v.a * 0.6), TEXT_ALIGN_RIGHT)
    draw.DrawNonParsedSimpleText(v.text, "GModNotify", x - 1, y + 1, Color(0, 0, 0, v.a * 0.6), TEXT_ALIGN_RIGHT)
    draw.DrawNonParsedSimpleText(v.text, "GModNotify", x, y, Color(255, 255, 255, v.a), TEXT_ALIGN_RIGHT)
    local ideal_y = ScrH() - (HUDNote_c - i) * h
    local ideal_x = ScrW() / 2 + w * 0.5 + (ScrW() / 20)
    local timeleft = 6 - (SysTime() - v.recv)

    -- Cartoon style about to go thing
    if (timeleft < 0.8) then
        ideal_x = ScrW() / 2 + w * 0.5 + 200
    end

    -- Gone!
    if (timeleft < 0.5) then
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

local function HUDPaint()
    if not HUDNotes then return end
    local i = 0

    for k, v in pairs(HUDNotes) do
        if v ~= 0 then
            i = i + 1
            DrawNotice(k, v, i)
        end
    end

    for k, v in pairs(HUDNotes) do
        if v ~= 0 and v.recv + 6 < SysTime() then
            HUDNotes[k] = 0
            HUDNote_c = HUDNote_c - 1

            if HUDNote_c == 0 then
                HUDNotes = {}
            end
        end
    end
end
hook.Add("HUDPaint", "FAdmin_MessagePaint", HUDPaint)

local function ConsoleMessage(um)
    MsgC(Color(255, 0, 0, 255), "(FAdmin) ", Color(200, 0, 200, 255), um:ReadString() .. "\n")
end
usermessage.Hook("FAdmin_ConsoleMessage", ConsoleMessage)


local red = Color(255, 0, 0)
local white = Color(190, 190, 190)
local brown = Color(102, 51, 0)
local blue = Color(102, 0, 255)

-- Inserts the instigator into a notification message
local function insertInstigator(res, instigator, _)
    table.insert(res, brown)
    table.insert(res, FAdmin.PlayerName(instigator))
end

-- Inserts the targets into the notification message
local function insertTargets(res, _, targets)
    table.insert(res, blue)
    table.insert(res, FAdmin.TargetsToString(targets))
end

local modMessage = {
    instigator = insertInstigator,
    you = function(res) table.insert(res, brown) table.insert(res, "you") end,
    targets = insertTargets,
}
local function showNotification(notification, instigator, targets, extraInfo)
    local res = {red, "[", white, "FAdmin", red, "] "}

    for _, text in pairs(notification.message) do
        if modMessage[text] then modMessage[text](res, instigator, targets) continue end

        if string.sub(text, 1, 10) == "extraInfo." then
            local id = tonumber(string.sub(text, 11))

            table.insert(res, notification.extraInfoColors and notification.extraInfoColors[id] or white)
            table.insert(res, extraInfo[id])
            continue
        end

        table.insert(res, white)
        table.insert(res, text)
    end

    if showChat:GetBool() then
        chat.AddText(unpack(res))
    else
        local msgTbl = {}
        for i = 8, #res, 2 do table.insert(msgTbl, res[i]) end

        FAdmin.Messages.AddMessage(FAdmin.Messages.MsgTypesByName[notification.msgType], table.concat(msgTbl, ""))

        MsgC(unpack(res))
        Msg("\n")
    end
end

local function receiveNotification()
    local id = net.ReadUInt(16)
    local notification = FAdmin.Notifications[id]
    local instigator = net.ReadEntity()

    local targets = {}

    if notification.hasTarget then
        local targetCount = net.ReadUInt(8)
        for i = 1, targetCount do
            table.insert(targets, net.ReadEntity())
        end
    end

    local extraInfo = notification.readExtraInfo and notification.readExtraInfo()

    showNotification(notification, instigator, targets, extraInfo)
end
net.Receive("FAdmin_Notification", receiveNotification)
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/messaging/sh_shared.lua",[=[
FAdmin.Messages = {}

FAdmin.Messages.MsgTypes = {
    ERROR = {TEXTURE = "icon16/exclamation.png", COLOR = Color(255,180,0,80)},
    NOTIFY = {TEXTURE = "vgui/notices/error", COLOR = Color(255,255,0,80)},
    QUESTION = {TEXTURE = "vgui/notices/hint", COLOR = Color(0,0,255,80)},
    GOOD = {TEXTURE = "icon16/tick.png", COLOR = Color(0,255,0,80)},
    BAD = {TEXTURE = "icon16/cross.png", COLOR = Color(255,0,0,80)}
}
FAdmin.Messages.MsgTypesByName = {
    ERROR = 1,
    NOTIFY = 2,
    QUESTION = 3,
    GOOD = 4,
    BAD = 5,
}

function FAdmin.PlayerName(ply)
    if CLIENT and ply == LocalPlayer() then return "you" end

    if isstring(ply) then return ply end

    return isentity(ply) and (ply:EntIndex() == 0 and "Console" or ply:Nick()) or "unknown"
end

function FAdmin.TargetsToString(targets)
    if not istable(targets) then
        return FAdmin.PlayerName(targets)
    end

    local targetCount = #targets
    if targetCount == 0 then
        return "no one"
    end

    if targetCount == player.GetCount() and targetCount ~= 1 then
        return "everyone"
    end

    targets = table.Copy(targets)
    local names = fn.Map(FAdmin.PlayerName, targets)

    if #names == 1 then
        return names[1]
    end

    return table.concat(names, ", ", 1, #names - 1) .. " and " .. names[#names]
end

FAdmin.Notifications = {}

local validNotification = tc.checkTable{
    -- A name to identify the notification by
    name =
        tc.addHint(
            isstring,
            "The name must be a string!"
        ),

    -- Whether the notification applies to some kind of target
    hasTarget =
        tc.addHint(
            tc.optional(isbool),
            "hasTarget must either be true, false or nil!"
        ),

    -- Who receives the notification. Can be either one of the list or a function that returns a table of players
    receivers =
        tc.addHint(
            fn.FOr{tc.client, isfunction, tc.oneOf{"everyone", "admins", "superadmins", "self", "targets", "involved", "involved+admins", "involved+superadmins"}},
            "receivers must either be a function returning a table of players or one of 'admins', 'superadmins', 'everyone', 'self', 'targets', 'involved', 'involved+admins', 'involved+superadmins'"
        ),

    -- A table containing the message in parts. There are special strings
    message =
        tc.addHint(
            tc.tableOf(isstring),
            "The message field must be a table of strings! with special strings 'targets', 'you', 'instigator', 'extraInfo.#', with # a number."
        ),

    -- The message type when chat notifications are disabled. NOTIFY by default
    msgType =
        tc.default(
            "NOTIFY",
            tc.addHint(
                tc.oneOf{"ERROR", "NOTIFY", "QUESTION", "GOOD", "BAD"}, "msgType must be one of 'ERROR', 'NOTIFY', 'QUESTION', 'GOOD', 'BAD'"
            )
        ),

    -- A function that writes extra data in the net message
    writeExtraInfo =
        tc.addHint(
            tc.optional(isfunction),
            "writeExtraInfo must be a function"
        ),

    -- A function that reads the written data, formats it and puts it in a table
    readExtraInfo =
        tc.addHint(
            tc.optional(isfunction),
            "writeExtraInfo must be a function"
        ),

    -- When using extra information, this table contains the colours of the extraInfo messages
    extraInfoColors =
        tc.addHint(
            tc.optional(tc.tableOf(tc.iscolor)),
            "extraInfoColors must be a table of colours!"
        ),

    -- Whether the notification is to be logged to console
    logging =
        tc.default(true,
            tc.addHint(
                isbool,
                "logging must be a boolean!"
            )
        ),
}


FAdmin.NotificationNames = {}

function FAdmin.Messages.RegisterNotification(tbl)
    local correct, err = validNotification(tbl)

    if not correct then
        error(string.format("Incorrect notification format for notification '%s'!\n\n%s", istable(tbl) and tbl.name or "unknown", err), 2)
    end

    local key = table.insert(FAdmin.Notifications, tbl)
    FAdmin.NotificationNames[tbl.name] = key

    return key
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/motd/sh_shared.lua",[=[
local MOTDPage = CreateConVar("_FAdmin_MOTDPage", "default", {FCVAR_REPLICATED, FCVAR_ARCHIVE, FCVAR_SERVER_CAN_EXECUTE})

if CLIENT then -- I can't be bothered to make a cl_init when there's a shared file with just one line in it.
    FAdmin.StartHooks["MOTD"] = function()
        FAdmin.ScoreBoard.Server:AddServerAction("Place MOTD", "fadmin/icons/motd", Color(155, 0, 0, 255), function(ply) return ply:IsSuperAdmin() end, function()
            RunConsoleCommand("_FAdmin", "CreateMOTD")
        end)

        FAdmin.ScoreBoard.Server:AddServerSetting("Set MOTD page", "fadmin/icons/motd", Color(0, 0, 155, 255), function(ply) return ply:IsSuperAdmin() end, function()
            local Window = vgui.Create("DFrame")
            Window:SetTitle("Set MOTD page")
            Window:SetDraggable(false)
            Window:ShowCloseButton(false)
            Window:SetBackgroundBlur(true)
            Window:SetDrawOnTop(true)

            local InnerPanel = vgui.Create("DPanel", Window)
            InnerPanel:SetPaintBackground(false) -- clear background

            local Text = vgui.Create("DLabel", InnerPanel)
            Text:SetText("Set the MOTD page. Click default to reset the MOTD to default.")
            Text:SizeToContents()
            Text:SetContentAlignment(5)
            Text:SetTextColor(color_white)

            local TextEntry = vgui.Create("DTextEntry", InnerPanel)
            TextEntry:SetText(MOTDPage:GetString())
            TextEntry.OnEnter = function() Window:Close() RunConsoleCommand("_FAdmin", "motdpage", TextEntry:GetValue()) end
            function TextEntry:OnFocusChanged(changed)
                self:RequestFocus()
                self:SelectAllText(true)
            end

            local ButtonPanel = vgui.Create("DPanel", Window)
            ButtonPanel:SetPaintBackground(false) -- clear background
            ButtonPanel:SetTall(30)

            local Button = vgui.Create("DButton", ButtonPanel)
            Button:SetText("OK")
            Button:SizeToContents()
            Button:SetTall(20)
            Button:SetWide(Button:GetWide() + 20)
            Button:SetPos(5, 5)

            Button.DoClick = function()
                Window:Close()
                RunConsoleCommand("_FAdmin", "motdpage", TextEntry:GetValue())
            end

            local ButtonDefault = vgui.Create("DButton", ButtonPanel)
                ButtonDefault:SetText("Default")
                ButtonDefault:SizeToContents()
                ButtonDefault:SetTall(20)
                ButtonDefault:SetWide(Button:GetWide() + 20)
                ButtonDefault:SetPos(5, 5)
                ButtonDefault.DoClick = function() Window:Close() RunConsoleCommand("_FAdmin", "motdpage", "default") end
                ButtonDefault:MoveRightOf(Button, 5)

            local ButtonCancel = vgui.Create("DButton", ButtonPanel)
                ButtonCancel:SetText("Cancel")
                ButtonCancel:SizeToContents()
                ButtonCancel:SetTall(20)
                ButtonCancel:SetWide(Button:GetWide() + 20)
                ButtonCancel:SetPos(5, 5)
                ButtonCancel.DoClick = function() Window:Close() end
                ButtonCancel:MoveRightOf(ButtonDefault, 5)

            ButtonPanel:SetWide(Button:GetWide() + 5 + ButtonCancel:GetWide() + 10 + ButtonDefault:GetWide() + 5)

            local w, h = Text:GetSize()
            w = math.max(w, 400)
            Window:SetSize(w + 50, h + 25 + 75 + 10)
            Window:Center()
            InnerPanel:StretchToParent(5, 25, 5, 45)
            Text:StretchToParent(5, 5, 5, 35)
            TextEntry:StretchToParent(5, nil, 5, nil)
            TextEntry:AlignBottom(5)
            TextEntry:RequestFocus()
            ButtonPanel:CenterHorizontal()
            ButtonPanel:AlignBottom(8)
            Window:MakePopup()
            Window:DoModal()
        end)
    end
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/pickupplayers/cl_init.lua",[=[
local AdminsCanPickUpPlayers = CreateConVar("AdminsCanPickUpPlayers", 1, {FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE})
local PlayersCanPickUpPlayers = CreateConVar("PlayersCanPickUpPlayers", 0, {FCVAR_REPLICATED, FCVAR_SERVER_CAN_EXECUTE})

FAdmin.StartHooks["PickUpPlayers"] = function()
    FAdmin.Access.AddPrivilege("PickUpPlayers", 2)
    FAdmin.ScoreBoard.Server:AddPlayerAction(function() return (AdminsCanPickUpPlayers:GetBool() and "Disable" or "Enable") .. " Admin>Player pickup" end,
    function() return "fadmin/icons/pickup", AdminsCanPickUpPlayers:GetBool() and "fadmin/icons/disable" end, Color(0, 155, 0, 255), function(ply) return ply:IsSuperAdmin() end, function(button)
        button:SetImage2((not AdminsCanPickUpPlayers:GetBool() and "fadmin/icons/disable") or "null")
        button:SetText((not AdminsCanPickUpPlayers:GetBool() and "Disable" or "Enable") .. " Admin>Player pickup")
        button:GetParent():InvalidateLayout()
        RunConsoleCommand("_FAdmin", "AdminsCanPickUpPlayers", AdminsCanPickUpPlayers:GetBool() and "0" or "1")
    end)

    FAdmin.ScoreBoard.Server:AddPlayerAction(function() return (PlayersCanPickUpPlayers:GetBool() and "Disable" or "Enable") .. " Player>Player pickup" end,
    function() return "fadmin/icons/pickup", PlayersCanPickUpPlayers:GetBool() and "fadmin/icons/disable" end, Color(0, 155, 0, 255), function(ply) return ply:IsSuperAdmin() end, function(button)
        button:SetImage2((not PlayersCanPickUpPlayers:GetBool() and "fadmin/icons/disable") or "null")
        button:SetText((not PlayersCanPickUpPlayers:GetBool() and "Disable" or "Enable") .. " Player>Player pickup")
        button:GetParent():InvalidateLayout()
        RunConsoleCommand("_FAdmin", "PlayersCanPickUpPlayers", PlayersCanPickUpPlayers:GetBool() and "0" or "1")
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/changeteam/cl_init.lua",[=[
FAdmin.StartHooks["zzSetTeam"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "setteam",
        hasTarget = true,
        message = {"instigator", " set the team of ", "targets", " to ", "extraInfo.1"},
        readExtraInfo = function()
            return {team.GetName(net.ReadUInt(16))}
        end,
        extraInfoColors = {Color(255, 102, 0)}
    }

    FAdmin.Access.AddPrivilege("SetTeam", 2)
    FAdmin.Commands.AddCommand("SetTeam", nil, "<Player>", "<Team>")

    FAdmin.ScoreBoard.Player:AddActionButton("Set team", "fadmin/icons/changeteam", Color(0, 200, 0, 255),
    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "SetTeam", ply) end, function(ply, button)
        local menu = DermaMenu()

        local Padding = vgui.Create("DPanel")
        Padding:SetPaintBackgroundEnabled(false)
        Padding:SetSize(1,5)
        menu:AddPanel(Padding)

        local Title = vgui.Create("DLabel")
        Title:SetText("  Teams:\n")
        Title:SetFont("UiBold")
        Title:SizeToContents()
        Title:SetTextColor(color_black)

        menu:AddPanel(Title)
        for k, v in SortedPairsByMemberValue(team.GetAllTeams(), "Name") do
            local uid = ply:UserID()
            menu:AddOption(v.Name, function() RunConsoleCommand("_FAdmin", "setteam", uid, k) end)
        end
        menu:Open()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/chatmute/cl_init.lua",[=[
FAdmin.StartHooks["Chatmute"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "chatmute",
        hasTarget = true,
        message = {"instigator", " chat muted ", "targets", " ", "extraInfo.1"},
        readExtraInfo = function()
            local time = net.ReadUInt(16)

            return {time == 0 and FAdmin.PlayerActions.commonTimes[time] or string.format("for %s", FAdmin.PlayerActions.commonTimes[time] or (time .. " seconds"))}
        end
    }

    FAdmin.Messages.RegisterNotification{
        name = "chatunmute",
        hasTarget = true,
        message = {"instigator", " chat unmuted ", "targets"},
    }

    FAdmin.Access.AddPrivilege("Chatmute", 2)
    FAdmin.Commands.AddCommand("Chatmute", nil, "<Player>")
    FAdmin.Commands.AddCommand("UnChatmute", nil, "<Player>")

    FAdmin.ScoreBoard.Player:AddActionButton(function(ply)
        if ply:FAdmin_GetGlobal("FAdmin_chatmuted") then return "Unmute chat" end
        return "Mute chat"
    end, function(ply)
        if ply:FAdmin_GetGlobal("FAdmin_chatmuted") then return "fadmin/icons/chatmute" end
        return "fadmin/icons/chatmute", "fadmin/icons/disable"
    end, Color(255, 130, 0, 255),

    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Chatmute", ply) end, function(ply, button)
        if not ply:FAdmin_GetGlobal("FAdmin_chatmuted") then
            FAdmin.PlayerActions.addTimeMenu(function(secs)
                RunConsoleCommand("_FAdmin", "chatmute", ply:UserID(), secs)
                button:SetImage2("null")
                button:SetText("Unmute chat")
                button:GetParent():InvalidateLayout()
            end)
        else
            RunConsoleCommand("_FAdmin", "UnChatmute", ply:UserID())
        end

        button:SetImage2("fadmin/icons/disable")
        button:SetText("Mute chat")
        button:GetParent():InvalidateLayout()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/cloak/cl_init.lua",[=[
FAdmin.StartHooks["zz_Cloak"] = function()
    FAdmin.Access.AddPrivilege("Cloak", 2)
    FAdmin.Commands.AddCommand("Cloak", nil, "<Player>")
    FAdmin.Commands.AddCommand("Uncloak", nil, "<Player>")

    FAdmin.ScoreBoard.Player:AddActionButton(function(ply)
        if ply:FAdmin_GetGlobal("FAdmin_cloaked") then return "Uncloak" end
        return "Cloak"
    end, function(ply)
        if ply:FAdmin_GetGlobal("FAdmin_cloaked") then return "fadmin/icons/cloak", "fadmin/icons/disable" end
        return "fadmin/icons/cloak"
    end, Color(0, 200, 0, 255),

    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Cloak", ply) end, function(ply, button)
        if not ply:FAdmin_GetGlobal("FAdmin_cloaked") then
            RunConsoleCommand("_FAdmin", "Cloak", ply:UserID())
        else
            RunConsoleCommand("_FAdmin", "Uncloak", ply:UserID())
        end

        if not ply:FAdmin_GetGlobal("FAdmin_cloaked") then button:SetImage2("fadmin/icons/disable") button:SetText("Uncloak") button:GetParent():InvalidateLayout() return end
        button:SetImage2("null")
        button:SetText("Cloak")
        button:GetParent():InvalidateLayout()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/freeze/cl_init.lua",[=[
FAdmin.StartHooks["Freeze"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "freeze",
        hasTarget = true,
        message = {"instigator", " froze ", "targets", " ", "extraInfo.1"},
        readExtraInfo = function()
            local time = net.ReadUInt(16)

            return {time == 0 and FAdmin.PlayerActions.commonTimes[time] or string.format("for %s", FAdmin.PlayerActions.commonTimes[time] or (time .. " seconds"))}
        end
    }

    FAdmin.Messages.RegisterNotification{
        name = "unfreeze",
        hasTarget = true,
        message = {"instigator", " unfroze ", "targets"},
    }


    FAdmin.Access.AddPrivilege("Freeze", 2)
    FAdmin.Commands.AddCommand("freeze", nil, "<Player>")
    FAdmin.Commands.AddCommand("unfreeze", nil, "<Player>")

    FAdmin.ScoreBoard.Player:AddActionButton(function(ply)
        if ply:FAdmin_GetGlobal("FAdmin_frozen") then return "Unfreeze" end
        return "Freeze"
    end, function(ply)
        if ply:FAdmin_GetGlobal("FAdmin_frozen") then return "fadmin/icons/freeze", "fadmin/icons/disable" end
        return "fadmin/icons/freeze"
    end, Color(255, 130, 0, 255),

    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Freeze", ply) end, function(ply, button)
        if not ply:FAdmin_GetGlobal("FAdmin_frozen") then
            FAdmin.PlayerActions.addTimeMenu(function(secs)
                RunConsoleCommand("_FAdmin", "freeze", ply:UserID(), secs)
                button:SetImage2("fadmin/icons/disable")
                button:SetText("Unfreeze")
                button:GetParent():InvalidateLayout()
            end)
        else
            RunConsoleCommand("_FAdmin", "unfreeze", ply:UserID())
        end

        button:SetImage2("null")
        button:SetText("Freeze")
        button:GetParent():InvalidateLayout()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/giveweapons/cl_controls.lua",[=[
-- Controls for the give weapons menu. These are litterally copied and edited from the garry's mod code.
-- Remaking them in case the gamemode is not derived from sandbox
-- Copying from garry's mod code because I'm lazy and because it looks good.


-- Weapon icon:
local PANEL = {}

function PANEL:Init()
    self:SetSize(83, 83)

    self.Label = vgui.Create("DLabel", self)

    self:SetKeepAspect(true)
    self:SetDrawBorder(true)
    self.m_Image:SetPaintedManually(true)
end


function PANEL:PerformLayout()
    self.Label:SizeToContents()
    self.Label:SetFont("TabLarge")
    self.Label:SetTextColor(color_white)
    self.Label:SetContentAlignment(5)
    self.Label:SetWide(self:GetWide())
    self.Label:AlignBottom(2)

    DImageButton.PerformLayout(self)

    if self.imgAdmin then
        self.imgAdmin:SizeToContents()
        self.imgAdmin:AlignTop(4)
        self.imgAdmin:AlignRight(4)
    end
end

function PANEL:CreateAdminIcon()
    self.imgAdmin = vgui.Create("DImage", self)
    self.imgAdmin:SetImage("icon16/shield.png") -- SilkIcons are now merged into GMOD as materials/icon16
    self.imgAdmin:SetTooltip("#Admin Only")
end

function PANEL:Paint()
    local w, h = self:GetSize()
    self.m_Image:Paint()

    surface.SetDrawColor(30, 30, 30, 200)
    surface.DrawRect(0, h - 16, w, 16)
end

function PANEL:Setup(NiceName, SpawnName, IconMaterial, AdminOnly, Parent, IsAmmo)
    self.Label:SetText(DarkRP.deLocalise(NiceName))

    self.DoClick = function() Parent:DoGiveWeapon(SpawnName, IsAmmo) end
    self.DoRightClick = function() end

    if not IconMaterial then
        IconMaterial = "VGUI/entities/" .. SpawnName
    end

    self:SetOnViewMaterial(IconMaterial, "vgui/swepicon")

    if AdminOnly then self:CreateAdminIcon() end

    self:InvalidateLayout()
end

local WeaponIcon = vgui.RegisterTable(PANEL, "DImageButton")

-- Full panel:
local PANEL2 = {}

function PANEL2:Init()
    self.PanelList = vgui.Create("DPanelList", self)
    self.PanelList:SetPadding(4)
    self.PanelList:SetSpacing(2)
    self.PanelList:EnableVerticalScrollbar(true)
end

function PANEL2:BuildList()
    self.PanelList:Clear()

    if not self.HideAmmo then
        local AmmoCat = vgui.Create("DCollapsibleCategory", self)
        self.PanelList:AddItem(AmmoCat)
        AmmoCat:SetLabel("Give ammo")

        local AmmoPan = vgui.Create("DPanelList")
        AmmoCat:SetContents(AmmoPan)
        AmmoPan:EnableHorizontal(true)
        AmmoPan:SetPaintBackground(false)
        AmmoPan:SetSpacing(2)
        AmmoPan:SetPadding(2)
        AmmoPan:SetAutoSize(true)

        for k in SortedPairs(FAdmin.AmmoTypes) do
            local Icon = vgui.CreateFromTable(WeaponIcon, self)
            Icon:Setup(k, k, "spawnicons/models/items/boxmrounds60x60.png", false, self, true) -- Gets created clientside by GMOD when someone is after that model, or trying to buy ammo.
            AmmoPan:AddItem(Icon)
        end
    end

    local Weapons = weapons.GetList()
    local Categorised = {}

    Categorised["Half-life 2"] = {}
    for k, weapon in pairs(FAdmin.HL2Guns) do
        table.insert(Categorised["Half-life 2"], {PrintName = k, ClassName = weapon, Spawnable = true,
        Author = "Half-life 2",
        Contact = "gaben@valvesoftware.com",
        Instructions = "Shoot!"})
    end

    for k, weapon in pairs(Weapons) do
        weapon = weapons.Get(weapon.ClassName)
        Weapons[k] = weapon
        weapon.Category = weapon.Category or "Other"

        if not weapon.Spawnable and not weapon.AdminSpawnable then
            Weapons[k] = nil
        else
            Categorised[weapon.Category] = Categorised[weapon.Category] or {}
            table.insert(Categorised[weapon.Category], weapon)
            Weapons[k] = nil
        end
    end

    Weapons = nil

    for CategoryName, v in SortedPairs(Categorised) do
        local Category = vgui.Create("DCollapsibleCategory", self)
        self.PanelList:AddItem(Category)
        Category:SetLabel(CategoryName)
        Category:SetCookieName("WeaponSpawn." .. CategoryName)

        local Content = vgui.Create("DPanelList")
        Category:SetContents(Content)
        Content:EnableHorizontal(true)
        Content:SetPaintBackground(false)
        Content:SetSpacing(2)
        Content:SetPadding(2)
        Content:SetAutoSize(true)

        for _, WeaponTable in SortedPairsByMemberValue(v, "PrintName") do
            local Icon = vgui.CreateFromTable(WeaponIcon, self)
            Icon:Setup(WeaponTable.PrintName or WeaponTable.ClassName, WeaponTable.ClassName, WeaponTable.SpawnMenuIcon, WeaponTable.AdminSpawnable and not WeaponTable.Spawnable, self)

            local Tooltip = Format("Name: %s", WeaponTable.PrintName)
            if WeaponTable.Author ~= "" then Tooltip = Format("%s\nAuthor: %s", Tooltip, WeaponTable.Author) end
            if WeaponTable.Contact ~= "" then Tooltip = Format("%s\nContact: %s", Tooltip, WeaponTable.Contact) end
            if WeaponTable.Instructions ~= "" then Tooltip = Format("%s\n\n%s", Tooltip, WeaponTable.Instructions) end

            Icon:SetTooltip(Tooltip)
            Content:AddItem(Icon)
        end
    end
    self.PanelList:InvalidateLayout()
end

function PANEL2:PerformLayout()
    self.PanelList:StretchToParent(0, 0, 0, 0)
end

derma.DefineControl("FAdmin_weaponPanel", "Weapon panel for giving weapons in FAdmin", PANEL2, "Panel")
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/giveweapons/cl_init.lua",[=[
local function GiveWeaponGui(ply)
    local frame = vgui.Create("DFrame")
    frame:SetTitle("Give weapon")
    frame:SetSize(ScrW() / 2, ScrH() - 50)
    frame:Center()
    frame:SetVisible(true)
    frame:MakePopup()

    local WeaponMenu = vgui.Create("FAdmin_weaponPanel", frame)
    WeaponMenu:StretchToParent(0,25,0,0)

    function WeaponMenu:DoGiveWeapon(SpawnName, IsAmmo)
        if not ply:IsValid() then return end
        local giveWhat = (IsAmmo and "ammo") or "weapon"

        RunConsoleCommand("FAdmin", "give" .. giveWhat, ply:UserID(), SpawnName)
    end

    WeaponMenu:BuildList()
end

FAdmin.StartHooks["GiveWeapons"] = function()
    FAdmin.Access.AddPrivilege("giveweapon", 2)
    FAdmin.Commands.AddCommand("giveweapon", nil, "<Player>", "<weapon>")

    FAdmin.ScoreBoard.Player:AddActionButton("Give weapon(s)", "fadmin/icons/weapon", Color(255, 130, 0, 255),

    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "giveweapon") end, function(ply, button)
        GiveWeaponGui(ply)
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/giveweapons/sh_HL2Weapons.lua",[=[
FAdmin.HL2Guns = {
    Crowbar = "weapon_crowbar",
    Gravgun = "weapon_gravgun",
    Physgun = "weapon_physgun",
    Stunstick = "weapon_stunstick",
    Pistol = "weapon_pistol",
    ["357"] = "weapon_357",
    Smg1 = "weapon_smg1",
    Ar2 = "weapon_ar2",
    Shotgun = "weapon_shotgun",
    Crossbow = "weapon_crossbow",
    Grenade = "weapon_frag",
    RPG = "weapon_rpg",
    ["S.L.A.M."] = "weapon_SLAM",
    Camera = "gmod_camera",
    Toolgun = "gmod_tool"
}

FAdmin.AmmoTypes = {
    AR2 = 30,
    AR2AltFire = 3,
    pistol = 180,
    smg1 = 45,
    ["357"] = 6,
    XBowBolt = 3,
    Buckshot = 6,
    RPG_Round = 3,
    SMG1_Grenade = 1,
    Grenade = 3,
    slam = 1
}

FAdmin.StartHooks["GivingWeapons"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "giveweapon",
        hasTarget = true,
        message = {"instigator", " gave ", "extraInfo.1", " to ", "targets"},
        receivers = "everyone",
        writeExtraInfo = function(i) net.WriteString(i[1]) end,
        readExtraInfo = function()
            return {net.ReadString()}
        end,
        extraInfoColors = {Color(255, 102, 0)}
    }

    FAdmin.Messages.RegisterNotification{
        name = "giveammo",
        hasTarget = true,
        message = {"instigator", " gave ", "extraInfo.1", " ", "extraInfo.2", " ammo to ", "targets"},
        receivers = "everyone",
        writeExtraInfo = function(info) net.WriteUInt(info[1], 32) net.WriteString(info[2]) end,
        readExtraInfo = function()
            return {tostring(net.ReadUInt(32)), net.ReadString()}
        end,
        extraInfoColors = {Color(255, 102, 0), Color(255, 102, 153)}
    }
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/god/cl_init.lua",[=[
FAdmin.StartHooks["God"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "god",
        hasTarget = true,
        message = {"instigator", " enabled godmode for ", "targets"},
        receivers = "everyone",
    }

    FAdmin.Messages.RegisterNotification{
        name = "ungod",
        hasTarget = true,
        message = {"instigator", " disabled godmode for ", "targets"},
        receivers = "everyone",
    }

    FAdmin.Access.AddPrivilege("God", 2)
    FAdmin.Commands.AddCommand("god", nil, "<Player>")
    FAdmin.Commands.AddCommand("ungod", nil, "<Player>")

    FAdmin.ScoreBoard.Player:AddActionButton(function(ply)
        if ply:FAdmin_GetGlobal("FAdmin_godded") then return "Ungod" end
        return "God"
    end, function(ply)
        if ply:FAdmin_GetGlobal("FAdmin_godded") then return "fadmin/icons/god", "fadmin/icons/disable" end
        return "fadmin/icons/god"
    end, Color(255, 130, 0, 255),

    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "God") end, function(ply, button)
        if not ply:FAdmin_GetGlobal("FAdmin_godded") then
            RunConsoleCommand("_FAdmin", "god", ply:UserID())
        else
            RunConsoleCommand("_FAdmin", "ungod", ply:UserID())
        end

        if not ply:FAdmin_GetGlobal("FAdmin_godded") then button:SetImage2("fadmin/icons/disable") button:SetText("Ungod") button:GetParent():InvalidateLayout() return end
        button:SetImage2("null")
        button:SetText("God")
        button:GetParent():InvalidateLayout()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/health/cl_init.lua",[=[
FAdmin.StartHooks["Health"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "sethealth",
        hasTarget = true,
        message = {"instigator", " set the health of ", "targets", " to ", "extraInfo.1"},
        readExtraInfo = function() return {tostring(net.ReadUInt(16))} end
    }

    FAdmin.Access.AddPrivilege("SetHealth", 2)
    FAdmin.Commands.AddCommand("hp", nil, "<Player>", "<health>")
    FAdmin.Commands.AddCommand("SetHealth", nil, "[Player]", "<health>")

    FAdmin.ScoreBoard.Player:AddActionButton("Set health", "icon16/heart.png", Color(255, 130, 0, 255),
    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "SetHealth", ply) end,
    function(ply, button)
        --Do nothing when the button has been clicked
    end,
    function(ply, button) -- Create the Wang when the mouse is pressed
        button.OnMousePressed = function()
            local window = Derma_StringRequest("Select health", "What do you want the health of the person to be?", "",
                function(text)
                    local health = DarkRP.toInt(text or 100) or 100
                    RunConsoleCommand("_fadmin", "SetHealth", ply:UserID(), health)
                end
            )

            -- The user is usually holding tab when clicking health, so fix the focus
            window:RequestFocus()
        end
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/ignite/cl_init.lua",[=[
FAdmin.StartHooks["Ignite"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "ignite",
        hasTarget = true,
        message = {"instigator", " ignited ", "targets", " ", "extraInfo.1"},
        readExtraInfo = function()
            local time = net.ReadUInt(16)
            return {time == 0 and FAdmin.PlayerActions.commonTimes[time] or string.format("for %s", FAdmin.PlayerActions.commonTimes[time] or (time .. " seconds"))}
        end
    }

    FAdmin.Messages.RegisterNotification{
        name = "unignite",
        hasTarget = true,
        message = {"instigator", " unignited ", "targets"},
    }

    FAdmin.Access.AddPrivilege("Ignite", 2)
    FAdmin.Commands.AddCommand("Ignite", nil, "<Player>", "[time]")
    FAdmin.Commands.AddCommand("unignite", nil, "<Player>")

    FAdmin.ScoreBoard.Player:AddActionButton(function(ply) return (ply:FAdmin_GetGlobal("FAdmin_ignited") and "Extinguish") or "Ignite" end,
    function(ply) local disabled = (ply:FAdmin_GetGlobal("FAdmin_ignited") and "fadmin/icons/disable") or nil return "fadmin/icons/ignite", disabled end,
    Color(255, 130, 0, 255),
    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Ignite", ply) end,
    function(ply, button)
        if not ply:FAdmin_GetGlobal("FAdmin_ignited") then
            RunConsoleCommand("_FAdmin", "ignite", ply:UserID())
            button:SetImage2("fadmin/icons/disable")
            button:SetText("Extinguish")
            button:GetParent():InvalidateLayout()
        else
            RunConsoleCommand("_FAdmin", "unignite", ply:UserID())
            button:SetImage2("null")
            button:SetText("Ignite")
            button:GetParent():InvalidateLayout()
        end
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/jail/cl_init.lua",[=[
FAdmin.StartHooks["Jail"] = function()
    FAdmin.Access.AddPrivilege("Jail", 2)
    FAdmin.Commands.AddCommand("Jail", nil, "<Player>", "[Small/Normal/Big]", "[Time]")
    FAdmin.Commands.AddCommand("UnJail", nil, "<Player>")

    FAdmin.ScoreBoard.Main.AddPlayerRightClick("Jail/Unjail", function(ply)
        if ply:FAdmin_GetGlobal("fadmin_jailed") then
            RunConsoleCommand("_FAdmin", "unjail", ply:UserID())
        else
            RunConsoleCommand("_FAdmin", "jail", ply:UserID())
        end
    end)

    FAdmin.ScoreBoard.Player:AddActionButton(function(ply)
        if ply:FAdmin_GetGlobal("fadmin_jailed") then return "Unjail" end
        return "Jail"
    end,
    function(ply)
        if ply:FAdmin_GetGlobal("fadmin_jailed") then return "fadmin/icons/jail", "fadmin/icons/disable" end
        return "fadmin/icons/jail"
    end,
    Color(255, 130, 0, 255),
    function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Jail", ply) end,
    function(ply, button)
        if ply:FAdmin_GetGlobal("fadmin_jailed") then RunConsoleCommand("_FAdmin", "unjail", ply:UserID()) button:SetImage2("null") button:SetText("Jail") button:GetParent():InvalidateLayout() return end

        local menu = DermaMenu()

        local Padding = vgui.Create("DPanel")
        Padding:SetPaintBackgroundEnabled(false)
        Padding:SetSize(1,5)
        menu:AddPanel(Padding)

        local Title = vgui.Create("DLabel")
        Title:SetText("  Jail Type:\n")
        Title:SetFont("UiBold")
        Title:SizeToContents()
        Title:SetTextColor(color_black)

        menu:AddPanel(Title)

        for k, v in pairs(FAdmin.PlayerActions.JailTypes) do
            if v == "Unjail" then continue end
            FAdmin.PlayerActions.addTimeSubmenu(menu, v .. " jail",
                function()
                    RunConsoleCommand("_FAdmin", "Jail", ply:UserID(), k)
                    button:SetText("Unjail") button:GetParent():InvalidateLayout()
                    button:SetImage2("fadmin/icons/disable")
                end,
                function(secs)
                    RunConsoleCommand("_FAdmin", "Jail", ply:UserID(), k, secs)
                    button:SetText("Unjail")
                    button:GetParent():InvalidateLayout()
                    button:SetImage2("fadmin/icons/disable")
                end
            )
        end

        menu:Open()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/jail/sh_shared.lua",[=[
FAdmin.PlayerActions.JailTypes = {}
FAdmin.PlayerActions.JailTypes[1] = "Small"
FAdmin.PlayerActions.JailTypes[2] = "Normal"
FAdmin.PlayerActions.JailTypes[3] = "Big"
FAdmin.PlayerActions.JailTypes[4] = "Unjail"

hook.Add("CanTool", "FAdmin_jailed", function(ply) -- shared so it doesn't look like you can use tool
    if ply:FAdmin_GetGlobal("fadmin_jailed") then
        return false
    end
end)

hook.Add("PlayerNoClip", "FAdmin_jail", function(ply)
    if ply:FAdmin_GetGlobal("fadmin_jailed") then
        return false
    end
end)

FAdmin.StartHooks["Jailing"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "jail",
        hasTarget = true,
        message = {"instigator", " jailed ", "targets", " ", "extraInfo.1"},
        receivers = "involved+admins",
        writeExtraInfo = function(info) net.WriteUInt(info[1], 16) end,
        readExtraInfo = function()
            local time = net.ReadUInt(16)
            return {time == 0 and FAdmin.PlayerActions.commonTimes[time] or string.format("for %s", FAdmin.PlayerActions.commonTimes[time] or (time .. " seconds"))}
        end
    }

    FAdmin.Messages.RegisterNotification{
        name = "unjail",
        hasTarget = true,
        message = {"instigator", " unjailed ", "targets"},
        receivers = "involved+admins",
    }
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/kickban/cl_init.lua",[=[
--[[
WHEN GETTING KICKED
]]
local KickText = ""
usermessage.Hook("FAdmin_kick_start", function()
    hook.Add("HUDPaint", "FAdmin_kick", function()
        draw.RoundedBox(0,0,0, ScrW(), ScrH(), Color(0,0,0,255))
        draw.DrawNonParsedText("You are getting kicked\nReason: " .. KickText .. "\nLeaving voluntarily is also an option.", "HUDNumber5", ScrW() / 2, ScrH() / 2, Color(255, 0, 0, 255), TEXT_ALIGN_CENTER)
    end)
end)

usermessage.Hook("FAdmin_kick_cancel", function()
    hook.Remove("HUDPaint", "FAdmin_kick")
    FAdmin.Messages.AddMessage(4, "Kick was canceled by admin")
end)

usermessage.Hook("FAdmin_kick_update", function(um)
    KickText = um:ReadString()
end)

local BanText = "No reason"
local BanTimeText = "permanent"

usermessage.Hook("FAdmin_ban_start", function()
    hook.Add("HUDPaint", "FAdmin_ban", function()
        draw.RoundedBox(0,0,0, ScrW(), ScrH(), Color(0,0,0,255))
        draw.DrawNonParsedText("You are getting banned\nReason: " .. BanText .. "\nTime: " .. " " .. BanTimeText .. "\nLeaving voluntarily or rejoining will not prevent banning.", "HUDNumber5", ScrW() / 2, ScrH() / 2, Color(0, 0, 255, 255), TEXT_ALIGN_CENTER)
    end)
end)

usermessage.Hook("FAdmin_ban_cancel", function()
    hook.Remove("HUDPaint", "FAdmin_ban")
    FAdmin.Messages.AddMessage(4, "Ban was canceled by admin")
end)

usermessage.Hook("FAdmin_ban_update", function(um)
    BanTimeText = FAdmin.PlayerActions.ConvertBanTime(um:ReadLong())
    BanText = um:ReadString()
end)

--[[---------------------------------------------------------------------------
Show the window for banning
---------------------------------------------------------------------------]]
local function showBanWindow(SteamID, NICK, time, reason)
    local BanTime = time or 60
    NICK = NICK or ""
    reason = reason or "No reason"
    local M,H,D,W,Y = BanTime % 60,
        math.floor(BanTime / 60) % 24,
        math.floor(BanTime / 1440) % 7,
        math.floor(BanTime / 10080) % 53,
        math.floor(BanTime / 525948)

    RunConsoleCommand("_FAdmin", "ban", SteamID, "start")

    local Window = vgui.Create("DFrame")
    Window:SetTitle("Ban Details")
    Window:SetDraggable(false)
    Window:ShowCloseButton(false)
    Window:SetBackgroundBlur(true)
    Window:SetDrawOnTop(true)

    local InnerPanel = vgui.Create("DPanel", Window)
    InnerPanel:SetPaintBackground(false)

    local Text = vgui.Create("DLabel", InnerPanel)
        Text:SetText("Ban " .. NICK .. "")
        Text:SizeToContents()
        Text:SetContentAlignment(5)


    local TimePanel = vgui.Create("DPanel", Window)
    TimePanel:SetPaintBackground(false)

    local TextEntry = vgui.Create("DTextEntry", TimePanel)
        function TextEntry:OnTextChanged()
            RunConsoleCommand("_FAdmin", "ban", SteamID, "update", BanTime, self:GetValue())
        end
        TextEntry:SetText(DarkRP.deLocalise(reason))
        TextEntry.OnEnter = function() Window:Close() RunConsoleCommand("_FAdmin", "ban", SteamID, "execute", BanTime, TextEntry:GetValue()) end
        function TextEntry:OnFocusChanged(changed)
            self:RequestFocus()
            self:SelectAllText(true)
        end

    local Minutes = vgui.Create("DNumberWang", TimePanel)
    Minutes:SetMinMax(0, 59)
    Minutes:SetDecimals(0)
    Minutes:SetValue(M)

    local Hours = vgui.Create("DNumberWang", TimePanel)
    Hours:SetMinMax(0, 23)
    Hours:SetValue(H)
    Hours:SetDecimals(0)

    local Days = vgui.Create("DNumberWang", TimePanel)
    Days:SetMinMax(0, 6)
    Days:SetValue(D)
    Days:SetDecimals(0)

    local Weeks = vgui.Create("DNumberWang", TimePanel)
    Weeks:SetMinMax(0, 53)
    Weeks:SetValue(W)
    Weeks:SetDecimals(0)

    local Years = vgui.Create("DNumberWang", TimePanel)
    Years:SetMinMax(0, 3)
    Years:SetValue(Y)
    Years:SetDecimals(0)

    local MinLabel, HourLabel, DayLabel, WeekLabel, YearLabel = vgui.Create("DLabel", TimePanel), vgui.Create("DLabel", TimePanel),
    vgui.Create("DLabel", TimePanel), vgui.Create("DLabel", TimePanel), vgui.Create("DLabel", TimePanel)
    MinLabel:SetText("Minutes:")
    HourLabel:SetText("Hours:")
    DayLabel:SetText("Days:")
    WeekLabel:SetText("Weeks:")
    YearLabel:SetText("Years:")


    MinLabel:SetPos(370, 0)
    HourLabel:SetPos(280, 0)
    DayLabel:SetPos(190, 0)
    WeekLabel:SetPos(100, 0)
    YearLabel:SetPos(10, 0)

    local function update()
        BanTime = M + H * 60 + D * 1440 + W * 10080 + Y * 525948
        RunConsoleCommand("_FAdmin", "ban", SteamID, "update", BanTime, TextEntry:GetValue())
    end

    function Minutes:OnValueChanged(val) if val == M then return end M = val update() end
    function Hours:OnValueChanged(val) if val == H then return end H = val update() end
    function Days:OnValueChanged(val) if val == D then return end D = val update() end
    function Weeks:OnValueChanged(val) if val == W then return end W = val update() end
    function Years:OnValueChanged(val) if val == Y then return end Y = val update() end

    local ButtonPanel = vgui.Create("DPanel", Window)
    ButtonPanel:SetTall(25)
    ButtonPanel:SetPaintBackground(false)

    local Button = vgui.Create("DButton", ButtonPanel)
        Button:SetText("OK")
        Button:SizeToContents()
        Button:SetTall(20)
        Button:SetWide(Button:GetWide() + 20)
        Button:SetPos(5, 3)
        Button.DoClick = function()
            Window:Close()
            M, H, D, W, Y = Minutes:GetValue(), Hours:GetValue(), Days:GetValue(), Weeks:GetValue(), Years:GetValue()
            update()
            RunConsoleCommand("_FAdmin", "ban", SteamID, BanTime, (TextEntry and TextEntry:GetValue()) or "")
        end

    local ButtonCancel = vgui.Create("DButton", ButtonPanel)
        ButtonCancel:SetText("Cancel")
        ButtonCancel:SizeToContents()
        ButtonCancel:SetTall(20)
        ButtonCancel:SetWide(Button:GetWide() + 20)
        ButtonCancel:SetPos(5, 3)
        ButtonCancel.DoClick = function() Window:Close() RunConsoleCommand("_FAdmin", "ban", SteamID, "cancel") end
        ButtonCancel:MoveRightOf(Button, 5)

    ButtonPanel:SetWide(Button:GetWide() + 5 + ButtonCancel:GetWide() + 10)

    Window:SetSize(450, 111 + 75 + 20)
    Window:Center()

    InnerPanel:StretchToParent(5, 25, 5, 125)
    TimePanel:StretchToParent(5, 83, 5, 37)

    Minutes:SetPos(370, 20)
    Hours:SetPos(280, 20)
    Days:SetPos(190, 20)
    Weeks:SetPos(100, 20)
    Years:SetPos(10, 20)

    Text:StretchToParent(5, 5, 5, nil)

    TextEntry:StretchToParent(5, nil, 5, nil)
    TextEntry:AlignBottom(5)

    TextEntry:RequestFocus()

    ButtonPanel:CenterHorizontal()
    ButtonPanel:AlignBottom(7)

    Window:MakePopup()
    Window:DoModal()
end

--[[
ADD BUTTONS ETC. TO MENU
]]
FAdmin.StartHooks["CL_KickBan"] = function()
    FAdmin.Access.AddPrivilege("Kick", 2)
    FAdmin.Access.AddPrivilege("Ban", 2)
    FAdmin.Access.AddPrivilege("UnBan", 2)

    FAdmin.Commands.AddCommand("kick", nil, "<Player>", "[Reason]")
    FAdmin.Commands.AddCommand("ban", nil, "<Player>", "<Time (minutes)>", "[Reason]")
    FAdmin.Commands.AddCommand("unban", "<SteamID>")

    FAdmin.ScoreBoard.Main.AddPlayerRightClick("Quick Kick", function(ply, Panel)
        RunConsoleCommand("_FAdmin", "kick", ply:UserID(), "Quick kick")
        if IsValid(Panel) then Panel:Remove() end
    end)
    FAdmin.ScoreBoard.Main.AddPlayerRightClick("Ban", function(ply, Panel)
        showBanWindow(ply:SteamID(), ply:Nick())
        if IsValid(Panel) then Panel:Remove() end
    end)


    -- Kick button
    FAdmin.ScoreBoard.Player:AddActionButton("Kick", "fadmin/icons/kick", nil, function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Kick", ply) end, function(ply)
        if not IsValid(ply) then return end
        local UserID = ply:UserID()
        local NICK = ply:Nick()

        RunConsoleCommand("FAdmin", "kick", UserID, "start")
        local Window = vgui.Create("DFrame")
        Window:SetTitle("Reason for kicking")
        Window:SetDraggable(false)
        Window:ShowCloseButton(false)
        Window:SetBackgroundBlur(true)
        Window:SetDrawOnTop(true)

        local InnerPanel = vgui.Create("DPanel", Window)
        InnerPanel:SetPaintBackground(false)

        local Text = vgui.Create("DLabel", InnerPanel)
            Text:SetText(NICK .. " knows they are getting kicked\nTake all your time entering the reason, they can't do anything anymore")
            Text:SizeToContents()
            Text:SetContentAlignment(5)
            Text:SetTextColor(color_white)

        local TextEntry = vgui.Create("DTextEntry", InnerPanel)
            function TextEntry:OnTextChanged()
                RunConsoleCommand("_FAdmin", "kick", UserID, "update", self:GetValue())
            end
            TextEntry:SetText("Enter reason here")
            TextEntry.OnEnter = function() Window:Close() RunConsoleCommand("_FAdmin", "kick", UserID, "execute", TextEntry:GetValue()) end
            function TextEntry:OnFocusChanged(changed)
                self:RequestFocus()
                self:SelectAllText(true)
            end



        local ButtonPanel = vgui.Create("DPanel", Window)
        ButtonPanel:SetTall(30)
        ButtonPanel:SetPaintBackground(false)

        local Button = vgui.Create("DButton", ButtonPanel)
            Button:SetText("OK")
            Button:SizeToContents()
            Button:SetTall(20)
            Button:SetWide(Button:GetWide() + 20)
            Button:SetPos(5, 5)
            Button.DoClick = function() Window:Close() RunConsoleCommand("_FAdmin", "kick", UserID, "execute", TextEntry:GetValue()) end

        local ButtonCancel = vgui.Create("DButton", ButtonPanel)
            ButtonCancel:SetText("Cancel")
            ButtonCancel:SizeToContents()
            ButtonCancel:SetTall(20)
            ButtonCancel:SetWide(Button:GetWide() + 20)
            ButtonCancel:SetPos(5, 5)

        ButtonCancel.DoClick = function()
            Window:Close()
            RunConsoleCommand("FAdmin", "kick", UserID, "cancel")
        end

        ButtonCancel:MoveRightOf(Button, 5)
        ButtonPanel:SetWide(Button:GetWide() + 5 + ButtonCancel:GetWide() + 10)
        local w, h = Text:GetSize()
        w = math.max(w, 400)
        Window:SetSize(w + 50, h + 25 + 75 + 10)
        Window:Center()
        InnerPanel:StretchToParent(5, 25, 5, 45)
        Text:StretchToParent(5, 5, 5, 35)
        TextEntry:StretchToParent(5, nil, 5, nil)
        TextEntry:AlignBottom(5)
        TextEntry:RequestFocus()
        ButtonPanel:CenterHorizontal()
        ButtonPanel:AlignBottom(8)

        Window:MakePopup()
        Window:DoModal()
    end)

    -- Ban button
    FAdmin.ScoreBoard.Player:AddActionButton("Ban", "fadmin/icons/ban", nil, function(ply) return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "Ban", ply) end, function(ply)
        local SteamID = ply:SteamID()
        local NICK = ply:Nick()

        if ply:IsBot() then SteamID = "BOT" end
        showBanWindow(SteamID, NICK)
    end)

    FAdmin.ScoreBoard.Server:AddPlayerAction("Unban", function() return "fadmin/icons/ban", "fadmin/icons/disable" end, Color(0, 155, 0, 255), true, function(button)
        local selectedLine

        local Frame = vgui.Create("DFrame")
        Frame:SetSize(740, 600)
        Frame:SetTitle("Unban Details")
        Frame:SetDraggable(true)
        Frame:ShowCloseButton(true)
        Frame:SetBackgroundBlur(true)
        Frame:SetDrawOnTop(true)

        local BanList = vgui.Create("DListView", Frame)
        BanList:StretchToParent(5, 55, 5, 5)
        BanList:AddColumn("SteamID")
        BanList:AddColumn("Name")
        BanList:AddColumn("Time")
        BanList:AddColumn("Reason")
        BanList:AddColumn("Banned by")
        BanList:AddColumn("Banned by SteamID")

        local unban = vgui.Create("DButton", Frame)
        unban:SetText("Unban")
        unban:SetPos(695, 25)
        unban:SetSize(40, 25)

        function unban:DoClick()
            if IsValid(selectedLine) then
                RunConsoleCommand("_FAdmin", "Unban", string.upper(selectedLine:GetValue(1)))
                BanList:RemoveLine(selectedLine:GetID())
            end
        end

        local edit = vgui.Create("DButton", Frame)
        edit:SetText("Edit")
        edit:SetPos(650, 25)
        edit:SetSize(40, 25)
        function edit:DoClick()
            if not selectedLine then return end
            showBanWindow(selectedLine:GetValue(1), selectedLine.name, selectedLine.time > os.time() and (selectedLine.time - os.time()) / 60 or 0, selectedLine.reason)
            Frame:Close()
        end

    local function RetrieveBans(len)
        local banCount = net.ReadUInt(32)

        for i = 1, banCount do
            local steamid = net.ReadString()
            local time = net.ReadUInt(32)
            local name = net.ReadString()
            local reason = net.ReadString()
            local adminname = net.ReadString()
            local adminsteam = net.ReadString()


            local Line = BanList:AddLine(
                    steamid,
                    name or "N/A",
                    (tonumber(time or "") and FAdmin.PlayerActions.ConvertBanTime((tonumber(time) - os.time()) / 60)) or "N/A",
                    reason or "",
                    adminname or "",
                    adminsteam or "")
                Line.name = name
                Line.time = time
                Line.reason = reason

                function Line:OnSelect()
                    selectedLine = self
                end
            end
        end
        net.Receive("FAdmin_retrievebans", RetrieveBans)
        RunConsoleCommand("_FAdmin", "RequestBans")

        Frame:Center()
        Frame:MakePopup()
        Frame:DoModal()
    end)
end
]=])
A("gamemodes/","darkrp/gamemode/modules/fadmin/fadmin/playeractions/kickban/sh_shared.lua",[=[
function FAdmin.PlayerActions.ConvertBanTime(time)
    local Add = ""
    time = math.Round(time)

    if time <= 0 then
        return "permanent"
    elseif time < 60 then
        -- minutes
        return math.ceil(time) .. " minute(s)"
    elseif time >= 60 and time < 1440 then
        -- hours
        if math.floor((time / 60 - math.floor(time / 60)) * 60) > 0 then
            Add = ", " .. FAdmin.PlayerActions.ConvertBanTime((time / 60 - math.floor(time / 60)) * 60)
        end

        return math.floor(time / 60) .. " hour(s)" .. Add
    elseif time >= 1440 and time < 10080 then
        -- days
        if math.floor((time / 1440 - math.floor(time / 1440)) * 1440) > 0 then
            Add = ", " .. FAdmin.PlayerActions.ConvertBanTime((time / 1440 - math.floor(time / 1440)) * 1440)
        end

        return math.floor(time / 1440) .. " day(s)" .. Add
    elseif time >= 10080 and time < 525948 then
        -- weeks
        if math.floor((time / 10080 - math.floor(time / 10080)) * 10080) > 0 then
            Add = ", " .. FAdmin.PlayerActions.ConvertBanTime((time / 10080 - math.floor(time / 10080)) * 10080)
        end

        return math.floor(time / 10080) .. " week(s)" .. Add
    elseif time >= 525948 then
        -- years
        if math.floor((time / 525948 - math.floor(time / 525948)) * 525948) > 0 then
            Add = ", " .. FAdmin.PlayerActions.ConvertBanTime((time / 525948 - math.floor(time / 525948)) * 525948)
        end

        return math.floor(time / 525948) .. " year(s)" .. Add
    end

    return time
end

FAdmin.StartHooks["kickbanning"] = function()
    FAdmin.Messages.RegisterNotification{
        name = "kick",
        hasTarget = false,
        message = {"instigator", " kicked ", "extraInfo.1", " (", "extraInfo.2", ")"},
        receivers = "everyone",
        writeExtraInfo = function(info)
            net.WriteString(info[1])
            net.WriteString(info[2])
        end,

        readExtraInfo = function()
            return {net.ReadString(), net.ReadString()}
        end,
        extraInfoColors = {Color(102, 0, 255), Color(255, 102, 0)}
    }

    FAdmin.Messages.RegisterNotification{
        name = "ban",
        hasTarget = false,
        message = {"instigator", " banned ", "extraInfo.1", " for ", "extraInfo.2", " (", "extraInfo.3", ")"},
        receivers = "everyone",
        writeExtraInfo = function(info)
            net.WriteString(info[1])

            net.WriteUInt(info[2], 32)

            net.WriteString(info[3])
        end,

        readExtraInfo = function()
            return {net.ReadString(), FAdmin.PlayerActions.ConvertBanTime(net.ReadUInt(32)), net.ReadString()}
        end,

        extraInfoColors = {Color(102, 0, 255), Color(255, 102, 0), Color(255, 102, 0)}
    }

    FAdmin.Messages.RegisterNotification{
        name = "unban",
        hasTarget = false,
        message = {"instigator", " unbanned ", "extraInfo.1", " (", "extraInfo.2", ")"},
        receivers = "everyone",
        writeExtraInfo = function(info)
            net.WriteString(info[1])
            net.WriteString(info[2])
        end,

        readExtraInfo = function()
            return {net.ReadString(), net.ReadString()}
        end,

        extraInfoColors = {Color(102, 0, 255), Color(255, 102, 0)}
    }
end
]=])

