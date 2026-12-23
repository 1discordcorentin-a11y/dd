-- oink.industries
-- lua source: addons/scp_radio/lua/scp_radio/cl_options.lua
-- SCP Radio · options spawn menu + binds client
local Cfg, NET = SCPR.Config, SCPR.NET

local cvMic = CreateClientConVar("scpr_key_mic", tostring(Cfg.KeyMic or KEY_P), true, false, "Touche micro radio")
local cvMute = CreateClientConVar("scpr_key_mute", tostring(Cfg.KeyMute or KEY_M), true, false, "Touche écoute radio")
local cvChannel = CreateClientConVar("scpr_key_channel", tostring(Cfg.KeyChannel or KEY_J), true, false, "Touche canal radio")

function SCPR.GetBind(name)
	if name == "mic" then return cvMic:GetInt() end
	if name == "mute" then return cvMute:GetInt() end
	if name == "channel" then return cvChannel:GetInt() end
	return 0
end

--[[-------------------------------------------------------------------------
	Spawn menu → Options → Radio
---------------------------------------------------------------------------]]
hook.Add("PopulateToolMenu", "SCPR.Options", function()
	spawnmenu.AddToolMenuOption("Options", "Radio", "scpr_binds", "Touches", "", "", function(panel)
		panel:ClearControls()
		panel:Help("Raccourcis de la radio (par joueur).")

		local function AddBinder(title, cvar)
			panel:ControlHelp(title)
			local row = vgui.Create("DPanel")
			row:SetTall(28)
			row.Paint = function() end

			local binder = vgui.Create("DBinder", row)
			binder:Dock(FILL)
			binder:SetValue(cvar:GetInt())
			binder.OnChange = function(_, code)
				cvar:SetInt(code or 0)
			end

			panel:AddItem(row)
		end

		AddBinder("Micro ON / OFF", cvMic)
		AddBinder("Écoute ON / OFF", cvMute)
		AddBinder("Canal suivant", cvChannel)

		panel:Button("Fréquence personnalisée", "scpr_frequency")
		panel:Button("Réinitialiser", "scpr_keys_reset")
	end)
end)

concommand.Add("scpr_frequency", function()
	if SCPR.OpenFrequency then SCPR.OpenFrequency() end
end)

concommand.Add("scpr_keys_reset", function()
	cvMic:SetInt(Cfg.KeyMic or KEY_P)
	cvMute:SetInt(Cfg.KeyMute or KEY_M)
	cvChannel:SetInt(Cfg.KeyChannel or KEY_J)
end)

--[[-------------------------------------------------------------------------
	Détection des touches → serveur
---------------------------------------------------------------------------]]
local ACT_MIC, ACT_MUTE, ACT_CHANNEL = 0, 1, 2
local nextPress = 0

local function KeysBlocked()
	if gui.IsConsoleVisible() then return true end
	if IsValid(g_SpawnMenu) and g_SpawnMenu:IsVisible() then return true end
	if IsValid(g_ContextMenu) and g_ContextMenu:IsVisible() then return true end
	local focus = vgui.GetKeyboardFocus()
	if IsValid(focus) then return true end
	return false
end

hook.Add("PlayerButtonDown", "SCPR.Binds", function(ply, btn)
	if ply ~= LocalPlayer() then return end
	if KeysBlocked() then return end

	local action
	if btn == cvMic:GetInt() then
		action = ACT_MIC
	elseif btn == cvMute:GetInt() then
		action = ACT_MUTE
	elseif btn == cvChannel:GetInt() then
		action = ACT_CHANNEL
	else
		return
	end

	local t = CurTime()
	if nextPress > t then return end
	nextPress = t + 0.25

	net.Start(NET)
	net.WriteUInt(2, 2) -- action touche
	net.WriteUInt(action, 2)
	net.SendToServer()
end)

