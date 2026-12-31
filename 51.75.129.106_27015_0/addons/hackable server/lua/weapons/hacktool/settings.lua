-- oink.industries
-- lua source: addons/hackable server/lua/weapons/hacktool/settings.lua
local settings = {
    reloadingTime = CreateConVar("hacktool_reloadingtime", "5", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    overheatTime = CreateConVar("hacktool_overheattime", "10", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    hackingTime = CreateConVar("hacktool_hackingtime", "30", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    ropeLength = CreateConVar("hacktool_ropelength", "150", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    hackMoney = CreateConVar("hacktool_hackmoney", "3000", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    alertTime = CreateConVar("hacktool_server_alerttime", "120", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    alertTime = CreateConVar("hacktool_minpolice", "1", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    initialhackchance = CreateConVar("hacktool_server_initialhackchance", "1", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    languagesv = CreateConVar("hacktool_language_default", "english", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    canhackdoors = CreateConVar("hacktool_canhack_doors", "1", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    canhackkeypads = CreateConVar("hacktool_canhack_keypads", "1", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    canhackvehicles = CreateConVar("hacktool_canhack_vehicles", "1", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
    serversidecheck = CreateConVar("hacktool_serversidecheck", "1", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE),
}
if CLIENT then
	CreateConVar("hacktool_language", "", FCVAR_ARCHIVE)
end


local cvrs = {
	{
		text = "Default language",
		cvar = GetConVar("hacktool_language_default"),
		type = "cbox",
		setVals = function(cbox)
			local langs = hacktoolTranslate.GetLanguages()
			for i=1,#langs do
				cbox:AddChoice(langs[i], langs[i] == GetConVar("hacktool_language_default"):GetString())
			end
			cbox:SetValue(GetConVar("hacktool_language_default"):GetString())
		end
	},
	{
		text = "Reloading time",
		cvar = GetConVar("hacktool_reloadingtime"),
		type = "slider",
		min = 1, max = 60
	},
	{
		text = "Error reloading time",
		cvar = GetConVar("hacktool_overheattime"),
		type = "slider",
		min = 1, max = 60
	},
	{
		text = "Hacking time",
		cvar = GetConVar("hacktool_hackingtime"),
		type = "slider",
		min = 1, max = 60
	},
	{
		text = "Cable length",
		cvar = GetConVar("hacktool_ropelength"),
		type = "slider",
		min = 100, max = 300
	},
	{
		text = "Hacked money amount",
		cvar = GetConVar("hacktool_hackmoney"),
		type = "slider",
		min = 200, max = 20000, intOnly = true
	},
	{
		text = "Server alert time",
		cvar = GetConVar("hacktool_server_alerttime"),
		type = "slider",
		min = 10, max = 600
	},
	{
		text = "Initial hack chance",
		cvar = GetConVar("hacktool_server_initialhackchance"),
		type = "slider",
		min = 0.1, max = 1
	},
	{
		text = "Minimum police to steal money",
		cvar = GetConVar("hacktool_minpolice"),
		type = "slider",
		min = 0, max = 6, intOnly = true
	},
	{
		text = "Additional server side check",
		cvar = GetConVar("hacktool_serversidecheck"),
		type = "checkbox"
	},
	{
		text = "Can hack doors",
		cvar = GetConVar("hacktool_canhack_doors"),
		type = "checkbox"
	},
	{
		text = "Can hack keypads",
		cvar = GetConVar("hacktool_canhack_keypads"),
		type = "checkbox"
	},
	{
		text = "Can hack vehicles",
		cvar = GetConVar("hacktool_canhack_vehicles"),
		type = "checkbox"
	}
}


local menuOptions = include("cl_hackmenuoptions.lua")

hackMenuSettings = {}

for k,v in ipairs(menuOptions) do
	local chance = "hacktool_server_"..v.id.."_chance"
	local enabled = "hacktool_server_"..v.id.."_enabled"
	CreateConVar(chance, "0.5", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE)
	CreateConVar(enabled, v.isCustom and "0" or "1", FCVAR_ARCHIVE+FCVAR_REPLICATED+FCVAR_SERVER_CAN_EXECUTE)
	hackMenuSettings[v.id] = {
		text = v.isCustom and "[custom] "..v.text or v.text,
		chance = GetConVar(chance),
		enabled = GetConVar(enabled)
	}
end


if CLIENT then

	local emptyFunction = function() end


	local ignoreChanges = false

	local updateList = {}

	local function addToUpdateList(panel, cvar, fun)
		updateList[#updateList + 1] = {panel = panel, cvar = cvar, fun = fun}
	end

	local function updateSettings()
		ignoreChanges = true
		for k,v in ipairs(updateList) do
			if v.fun and v.cvar then
				v.panel:SetValue(v.fun(v.cvar))
			end
		end
		ignoreChanges = false
	end

	local function onValueChanged(self, val)
		if ignoreChanges then return end
		if not LocalPlayer():IsSuperAdmin() then
			updateSettings()
			return
		end
		if self.intOnly then
			if self.lastIntValue == val then return end
			val = math.Round(val)
			if self.lastIntValue == val then
				self:SetValue(val)
				return
			end
			self.lastIntValue = val
		end
		net.Start('hack_tool.settings')
			net.WriteUInt(self.cvarid,8)
			if cvrs[self.cvarid].type == "cbox" then
				net.WriteString(val)
			elseif cvrs[self.cvarid].type == "slider" then
				net.WriteFloat(val)
			elseif cvrs[self.cvarid].type == "checkbox" then
				net.WriteBool(val)
			end
		net.SendToServer()
	end

	local function onOpValueChanged(self, val)
		if ignoreChanges then return end
		if not LocalPlayer():IsSuperAdmin() then
			updateSettings()
			return
		end
		net.Start('hack_tool.optionsSettings')
			net.WriteString(self.opid)
			net.WriteBool(self.isSlider)
			if self.isSlider then
				net.WriteFloat(val)
			else
				net.WriteBool(val)
			end
		net.SendToServer()
	end



	net.Receive("hack_tool.settings", function()
		updateSettings()
	end)

	local function createAdminsMenu(panel)
		updateList = {}
		local notAllowed = not LocalPlayer():IsSuperAdmin()
		if notAllowed then
			local permissionNotice = panel:Help("You are not a superadmin - you cannot change these settings, only view them.")
	    	permissionNotice:SetColor(Color(153, 51, 0, 255))
		end

		for k,v in ipairs(cvrs) do
			if v.type == "cbox" then
				local langBlock = vgui.Create("Panel", panel)
				langBlock:SetSize(0,20)
				langBlock:Dock(TOP)
				langBlock:DockMargin(10,10,10,10)
				local label = vgui.Create("DLabel", langBlock)
				label:Dock(FILL)
				label:DockMargin(0,5,0,0)
				label:SetText(v.text)
				label:SetDark(true)

				local cbox = vgui.Create("DComboBox", langBlock)
				cbox.cvarid = k
				v.setVals(cbox)
				addToUpdateList(cbox, v.cvar, v.cvar.GetString)
				cbox.OnSelect = function(self,id,value)
					onValueChanged(self, value)
				end
				cbox:SetSize(120,0)
				cbox:Dock(RIGHT)
			elseif v.type == "slider" then
				local item = vgui.Create("DNumSlider", panel)
				item:SetText( v.text )
				item:SetMin( v.min )
				item:SetMax( v.max )
				item:SetValue( v.cvar:GetFloat())
				addToUpdateList(item, v.cvar, v.cvar.GetFloat)
				item.intOnly = v.intOnly
				item:Dock(TOP)
				item:DockMargin(10,5,10,0)
				item:SetDark(true)
				item.cvarid = k
				item:SetEnabled(true)
				item.OnValueChanged = onValueChanged
				item:SizeToContents()
			elseif v.type == "checkbox" then
				local cb = vgui.Create("DCheckBoxLabel", panel)
				cb:SetText(v.text)
				cb:SetValue(v.cvar:GetBool())
				addToUpdateList(cb, v.cvar, v.cvar.GetBool)
				cb:SetDark(true)
				cb:Dock(TOP)
				cb:DockMargin(10,10,10,0)
				cb.cvarid = k
				cb.OnChange = onValueChanged
			end
		end

		local collapsibleCategory = vgui.Create("DCollapsibleCategory", panel)

		collapsibleCategory:Dock(TOP)
		collapsibleCategory:DockMargin(0,10,0,0)
		collapsibleCategory:SetLabel("Hacking options")
		collapsibleCategory:SetExpanded(true)

		for k,v in pairs(hackMenuSettings) do
			local label = vgui.Create("DLabel", collapsibleCategory)
			label:SetText(v.text)
			label:Dock(TOP)
			label:DockMargin(10,5,5,0)
			label:SetDark(true)			

			local slider = vgui.Create("DNumSlider", collapsibleCategory)
			slider:SetText("Hack chance multiplier")
			slider:SetMin( 0 )
			slider:SetMax( 1 )
			slider:SetValue(v.chance:GetFloat())
			addToUpdateList(slider, v.chance, v.chance.GetFloat)
			slider:Dock(TOP)
			slider:DockMargin(20,0,10,0)
			slider:SetDark(true)
			slider:SetEnabled(true)
			slider:SizeToContents()
			slider.opid = k
			slider.isSlider = true

			slider.OnValueChanged = onOpValueChanged

			local cb = vgui.Create("DCheckBoxLabel", collapsibleCategory)
			cb:SetText("Enabled")
			cb:SetValue(v.enabled:GetBool())
			addToUpdateList(cb, v.enabled, v.enabled.GetBool)
			cb:SetDark(true)
			cb:Dock(TOP)
			cb:DockMargin(20,0,10,10)
			cb.opid = k

			cb.OnChange = onOpValueChanged
		end
	end

	hook.Add( "PopulateToolMenu", "HackToolMenuSettings", function()
		local langs = hacktoolTranslate.GetLanguages()
		spawnmenu.AddToolMenuOption( "Utilities", "HackingTool", "hackingtoolmenu_admin", "Admin", "", "", createAdminsMenu)
		spawnmenu.AddToolMenuOption( "Utilities", "HackingTool", "hackingtoolmenu_user", "User", "", "", function( panel )
			panel:ClearControls()
			panel:CheckBox( "Show panel in the center of the screen", "hacktool_showpanel")

			local langBlock = vgui.Create("Panel", panel)
			langBlock:SetSize(0,20)
			langBlock:Dock(TOP)
			langBlock:DockMargin(10,10,10,10)
			local label = vgui.Create("DLabel", langBlock)
			label:Dock(LEFT)
			label:SetText("Language: ")
			label:SetDark(true)

			local cbox = vgui.Create("DComboBox", langBlock)
			for i=1,#langs do
				cbox:AddChoice(langs[i], langs[i] == GetConVar("hacktool_language"):GetString())
			end
			cbox:SetValue(GetConVar("hacktool_language"):GetString())
			cbox.OnSelect = function(self,id,value)
				GetConVar("hacktool_language"):SetString(value)
			end
			cbox:SetSize(120,0)
			cbox:Dock(RIGHT)
		end )
	end)
else
	concommand.Add("hacktool_server_remove_all", function(ply)
		if IsValid(ply) and (ply:IsSuperAdmin() or ply == NULL) then
			for k,v in next, ents.FindByClass("hacktool_server") do
				v:Destroy()
			end
		end
	end)

	util.AddNetworkString('hack_tool.settings')
	util.AddNetworkString('hack_tool.optionsSettings')

	local function sendUpdateRequest()
		net.Start('hack_tool.settings')
		net.Broadcast()
	end

	net.Receive('hack_tool.optionsSettings', function(len, ply)
		if not (IsValid(ply) and ply:IsSuperAdmin()) then return end
		local id = net.ReadString()
		if hackMenuSettings[id] then
			timer.Create("SendSettingsUpdate", 0.5, 1, sendUpdateRequest)
			if net.ReadBool() then
				hackMenuSettings[id].chance:SetFloat(net.ReadFloat())
			else
				hackMenuSettings[id].enabled:SetBool(net.ReadBool())
			end
		end
	end)

	net.Receive('hack_tool.settings', function(len, ply)
		if not (IsValid(ply) and ply:IsSuperAdmin()) then return end 
		local ind = net.ReadUInt(8)
		if not ind or not cvrs[ind] then return end

		timer.Create("SendSettingsUpdate", 0.5, 1, sendUpdateRequest)

		if cvrs[ind].type == "cbox" then
			local val = net.ReadString()
			if cvrs[ind].cvar then
				cvrs[ind].cvar:SetString(val)
			end
		elseif cvrs[ind].type == "slider" then
			local val = net.ReadFloat()
			if cvrs[ind].cvar then
				cvrs[ind].cvar:SetFloat(val)
			end
		elseif cvrs[ind].type == "checkbox" then
			local val = net.ReadBool()
			if cvrs[ind].cvar then
				cvrs[ind].cvar:SetBool(val)
			end
		end
	end)
end



