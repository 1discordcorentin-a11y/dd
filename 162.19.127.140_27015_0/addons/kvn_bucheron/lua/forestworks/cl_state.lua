-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_state.lua





local FW = ForestWorks

local function emptyProfile()
	local profile = {
		loaded = false, level = 1, xp = 0, money = 0,
		skills = {}, inventory = {}, stats = {},
		axe = 100, saw = 100, fuel = 100, stored = 0,
		axeLevel = 1, axeXP = 0,
		sawLevel = 1, sawXP = 0, upgrades = {},
	}

	for _, id in ipairs(FW.Config.SkillOrder) do profile.skills[id] = 0 end

	return profile
end

FW.Local = FW.Local or emptyProfile()


CreateClientConVar("fw_key_menu", tostring(FW.Config.Keys.Menu), true, true, "ForestWorks : touche du carnet (numéro KEY_)")


do
	local cv = GetConVar("fw_key_menu")
	if cv and cv:GetInt() == KEY_F7 then RunConsoleCommand("fw_key_menu", "0") end
end
CreateClientConVar("fw_key_drop", tostring(FW.Config.Keys.Drop), true, true, "ForestWorks : touche de dépose (numéro KEY_)")

function FW.KeyName(convar, default)
	if convar == "fw_key_menu" then return FW.MenuKeyName() end

	local cvar = GetConVar(convar)
	local name = input.GetKeyName(cvar and cvar:GetInt() or default)

	return string.upper(name or "?")
end







FW.MenuBind = "gm_showteam"

function FW.MenuKeyName()
	local cvar = GetConVar("fw_key_menu")
	local extra = cvar and cvar:GetInt() or 0
	local bound = input.LookupBinding(FW.MenuBind, true)

	if bound then return string.upper(bound) end
	if extra > 0 then return string.upper(input.GetKeyName(extra) or "?") end

	return "F2"
end

function FW.MenuKeyCode()
	local bound = input.LookupBinding(FW.MenuBind, true)
	local code = bound and input.GetKeyCode and input.GetKeyCode(bound)

	if isnumber(code) and code > 0 then return code end

	return KEY_F2
end

hook.Add("PlayerBindPress", "ForestWorks.MenuKey", function(ply, bind, pressed)
	if not pressed or not isstring(bind) or not string.find(string.lower(bind), FW.MenuBind, 1, true) then return end
	if not FW.IsLumberjack(ply) then return end
	if KvnPolice and isfunction(KvnPolice.ToucheMenuPourPorte) and KvnPolice.ToucheMenuPourPorte() then return end

	RunConsoleCommand("forestworks_menu")

	return true
end)

function FW.UseKey()
	return string.upper(input.LookupBinding("+use") or "E")
end

function FW.Money()
	local ply = LocalPlayer()

	if FW.IsDarkRP() and IsValid(ply) and isfunction(ply.getDarkRPVar) then return ply:getDarkRPVar("money") or 0 end

	return FW.Local.money
end

local function readBlob(maxSize, ignoreConversions)
	local length = net.ReadUInt(16)
	if length == 0 then return end

	local text = util.Decompress(net.ReadData(length), maxSize or 2 ^ 20)
	if not text or text == "" then return end

	local value = util.JSONToTable(text, false, ignoreConversions == true)

	return istable(value) and value or nil
end

FW.ReadBlob = readBlob

local function changed()
	if FW.MenuUI then FW.MenuUI.ScheduleRefresh() end
end

FW.ProfileChanged = changed




function FW.SendMenu(action, argument)
	net.Start("ForestWorks.MenuAction")
	net.WriteUInt(action, 8)
	net.WriteString(argument or "")
	net.SendToServer()
end

function FW.SendStation(ent, action, argument, amount)
	if not IsValid(ent) then return end

	net.Start("ForestWorks.StationAction")
	net.WriteEntity(ent)
	net.WriteUInt(action, 8)
	net.WriteUInt(math.Clamp(amount or 1, 0, 255), 8)
	net.WriteString(argument or "")
	net.SendToServer()
end




net.Receive("ForestWorks.Config", function()
	local data = readBlob()
	if not data or not istable(data.config) or not istable(data.language) or data.config.Complete ~= true then return end

	FW.Config = data.config
	FW.Language = data.language

	FW.BuildItems()
	FW.BuildRecipes()
	FW.ClearModelCache()
	FW.UI.ResetTheme()
	FW.Visual.Reset()

	changed()
end)

net.Receive("ForestWorks.Profile", function()
	local fields = readBlob(nil, true)
	if not fields then return end

	local profile = FW.Local

	if fields.full then
		profile = emptyProfile()
		profile.loaded = true
		FW.Local = profile
		fields.full = nil
	end

	for key, value in pairs(fields) do profile[key] = value end

	changed()
end)

net.Receive("ForestWorks.Stack", function()
	local stack = net.ReadString()
	local count = net.ReadUInt(16)

	FW.Local.inventory[stack] = count > 0 and count or nil

	changed()
end)

net.Receive("ForestWorks.XP", function()
	local amount = net.ReadUInt(16)
	local level = net.ReadUInt(8)
	local xp = net.ReadUInt(32)

	local old = FW.Local.level

	FW.Local.level, FW.Local.xp = level, xp
	FW.HUD.ShowXP(amount)


	if FW.Local.loaded and level > old and FW.Config.UI.LevelBanners then
		FW.HUD.Banner(FW.L("banner_level", level), FW.L("banner_level_sub"), "ui_star")
	end

	changed()
end)

net.Receive("ForestWorks.AxeXP", function()
	local level = net.ReadUInt(8)
	local points = net.ReadUInt(32)
	local profile = FW.Local
	local old = profile.axeLevel

	profile.axeLevel, profile.axeXP = level, points

	if profile.loaded and level > old and FW.Config.UI.LevelBanners then
		local cfg = FW.Config.AxeProgress
		local oldTier = FW.AxeTier(old)
		local tier, def = FW.AxeTier(level)

		if old < cfg.ChainsawLevel and level >= cfg.ChainsawLevel then
			FW.HUD.Banner(FW.L("wep_chainsaw"), FW.L("banner_chainsaw_sub"), cfg.ChainsawTiers[1].icon)
		elseif tier > oldTier then
			FW.HUD.Banner(FW.L("axe_tier_" .. def.id), FW.L("banner_tier_sub"), def.icon)
		end
	end

	changed()
end)

net.Receive("ForestWorks.SawXP", function()
	local level = net.ReadUInt(8)
	local points = net.ReadUInt(32)
	local profile = FW.Local
	local old = profile.sawLevel or level

	profile.sawLevel, profile.sawXP = level, points

	if profile.loaded and level > old and FW.Config.UI.LevelBanners then
		FW.HUD.Banner(FW.L("banner_saw_level", level), FW.L("banner_saw_sub"), FW.Config.AxeProgress.ChainsawTiers[1].icon)
	end

	changed()
end)




local function ready()
	if FW.SentReady or not IsValid(LocalPlayer()) then return end
	FW.SentReady = true

	net.Start("ForestWorks.Ready")
	net.SendToServer()
end

hook.Add("InitPostEntity", "ForestWorks.Ready", function()
	ready()


	timer.Simple(8, function()
		if FW.Local.loaded or not IsValid(LocalPlayer()) then return end

		net.Start("ForestWorks.Ready")
		net.SendToServer()
	end)
end)

