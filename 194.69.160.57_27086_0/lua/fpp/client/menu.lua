-- oink.industries
-- lua source: lua/fpp/client/menu.lua
local AdminPanel
local RetrieveBlockedModels
local BlockedLists = {}
local CatsOpened = {}
local ShowBlockedModels
FPP = FPP or {}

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

	if not canCleanup then return end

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

    local delnow = general:Add("DButton")
    delnow:SetText("Delete disconnected players' entities")
    delnow:SetConsoleCommand("FPP_cleanup", "disconnected")
    delnow:SetDisabled(not canCleanup)

    local other = general:Add(Label("\nDelete player's entities:"))
    other:SizeToContents()
    other:SetTextColor(Color(0, 0, 0, 255))

    local areplayers = false
	local EntitiesByPlayer = {}
	
	for _, ent in ipairs(ents.GetAll()) do
		local owner = ent:CPPIGetOwner()
		if IsValid(owner) and owner:IsPlayer() then
			local steamid = owner:SteamID()
			EntitiesByPlayer[steamid] = (EntitiesByPlayer[steamid] or 0) + 1
		end
	end

    for _, v in ipairs(nickSortedPlayers()) do
        if not IsValid(v) then continue end
        areplayers = true
		local count = EntitiesByPlayer[v:SteamID()] or 0
        local rm = general:Add("DButton")
		rm:SetText(v:Nick() .. " (" .. count .. ")")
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
    addchk("Admins can physgun world entities", {"FPP_PHYSGUN1", "adminworldprops"}, physgun)
    addchk("Admins can physgun blocked entities", {"FPP_PHYSGUN1", "admincanblocked"}, physgun)
    addblock(physgun, "Physgun1")

    local _, toolgun = MakeOption("Toolgun options")
    addchk("Toolgun protection enabled", {"FPP_TOOLGUN1", "toggle"}, toolgun)
    addchk("Admins can use tool all entities", {"FPP_TOOLGUN1", "adminall"}, toolgun)
    addchk("Admins can use tool on world entities", {"FPP_TOOLGUN1", "adminworldprops"}, toolgun)
    addchk("Admins can use tool on blocked entities", {"FPP_TOOLGUN1", "admincanblocked"}, toolgun)
    addblock(toolgun, "Toolgun1")

    addchk("Duplicator restriction (blocked list)", {"FPP_TOOLGUN1", "duplicatorprotect"}, toolgun)
    addchk("People can't duplicate weapons", {"FPP_TOOLGUN1", "duplicatenoweapons"}, toolgun)
    addchk("Duplicator blocked list is a white list", {"FPP_TOOLGUN1", "spawniswhitelist"}, toolgun)
    addchk("Admins can spawn blocked weapons", {"FPP_TOOLGUN1", "spawnadmincanweapon"}, toolgun)
    addchk("Admins can spawn blocked entities", {"FPP_TOOLGUN1", "spawnadmincanblocked"}, toolgun)
    addblock(toolgun, "Spawning1")

    local _, blockedmodels = MakeOption("Blocked models options")
    local BlockedModelsLabel = blockedmodels:Add("DLabel")
    BlockedModelsLabel:SetText("\nTo add a model in the blocked models list:\nOpen the spawn menu, right click a prop and\nadd it to the blocked list")
    BlockedModelsLabel:SetTextColor(Color(0, 0, 0, 255))
    BlockedModelsLabel:SizeToContents()

    addchk("Blocked models enabled", {"FPP_BLOCKMODELSETTINGS1", "toggle"}, blockedmodels)
    addchk("Apply to props only", {"FPP_BLOCKMODELSETTINGS1", "propsonly"}, blockedmodels)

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
        frame:SetTitle("Blocked models list")
        function frame:Close()
            ShowBlockedModels = nil
            self:Remove()
        end

        local Explanation = vgui.Create("DLabel", frame)
        Explanation:SetPos(5, 25)
        Explanation:SetText([[This is the list of props that are currently in the blocked props list.
        This is a blacklist, people will be able to spawn any model except for the ones in this list.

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

local function UpdateMenus()
    if IsValid(AdminPanel) then
        FPP.AdminMenu(AdminPanel)
    end
    if IsValid(BuddiesPanel) then
        FPP.BuddiesMenu(BuddiesPanel)
    end
    if IsValid(PrivateSettingsPanel) then
        FPP.PrivateSettings(PrivateSettingsPanel)
    end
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

