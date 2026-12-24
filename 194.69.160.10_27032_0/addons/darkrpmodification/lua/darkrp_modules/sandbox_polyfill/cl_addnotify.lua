-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/sandbox_polyfill/cl_addnotify.lua
--[[---------------------------------------------------------------------------
	Polyfill Sandbox manquant — AddNotify & stubs critiques
	Cause: garrysmod/gamemodes/sandbox absent sur ce dedicated server.
	DarkRP DeriveGamemode("sandbox") → GAMEMODE:AddNotify nil.

	CECI EST UN PALLIATIF. Restaurer sandbox via SteamCMD reste obligatoire :
	  steamcmd +login anonymous +force_install_dir <DS> +app_update 4020 validate +quit
---------------------------------------------------------------------------]]

if SERVER then
	AddCSLuaFile()
end

local function installPolyfills()
	local gm = GM or GAMEMODE
	if not gm then return end

	-- Notifications DarkRP (cl_hud.lua → GAMEMODE:AddNotify)
	if not gm.AddNotify then
		function gm:AddNotify(text, typ, length)
			text = tostring(text or "")
			typ = tonumber(typ) or 0
			length = tonumber(length) or 4

			if CLIENT and notification and notification.AddLegacy then
				-- Map DarkRP/NOTIFY types roughly
				local ntype = NOTIFY_GENERIC or 0
				if typ == 1 then ntype = NOTIFY_ERROR or 1
				elseif typ == 2 then ntype = NOTIFY_HINT or 3
				elseif typ == 3 then ntype = NOTIFY_UNDO or 2
				elseif typ == 4 then ntype = NOTIFY_CLEANUP or 4
				end
				notification.AddLegacy(text, ntype, length)
			elseif CLIENT then
				chat.AddText(Color(255, 80, 80), "[DarkRP] ", color_white, text)
			end
		end
	end

	-- Stubs souvent manquants si sandbox n'a pas chargé
	gm.IsSandboxDerived = true

	if not gm.PaintNotes then
		function gm:PaintNotes() end
	end

	if not gm.PaintWorldTips then
		function gm:PaintWorldTips() end
	end

	if CLIENT and not gm.DrawDeathNotice then
		-- DarkRP override exists; keep no-op only if totally missing
	end
end

-- Plusieurs timings : DeriveGamemode peut échouer tôt
hook.Add("Initialize", "LD_SandboxPolyfill", installPolyfills)
hook.Add("InitPostEntity", "LD_SandboxPolyfill", installPolyfills)
timer.Simple(0, installPolyfills)
timer.Simple(1, installPolyfills)

if CLIENT then
	-- Remplace le hook DarkRP si AddNotify était encore nil au moment du usermessage
	local function SafeDisplayNotify(msg)
		local txt = msg:ReadString()
		local typ = msg:ReadShort()
		local len = msg:ReadLong()
		local gm = GAMEMODE
		if gm and gm.AddNotify then
			gm:AddNotify(txt, typ, len)
		elseif notification and notification.AddLegacy then
			notification.AddLegacy(tostring(txt), NOTIFY_GENERIC or 0, tonumber(len) or 4)
		else
			chat.AddText(Color(255, 80, 80), "[DarkRP] ", color_white, tostring(txt))
		end
		local snd = (gm and gm.Config and gm.Config.notificationSound) or "buttons/lightswitch2.wav"
		surface.PlaySound(snd)
		MsgC(Color(255, 20, 20), "[DarkRP] ", Color(200, 200, 200), tostring(txt), "\n")
	end

	-- Ré-enregistre par-dessus le hook DarkRP après chargement
	hook.Add("InitPostEntity", "LD_SandboxPolyfill_NotifyHook", function()
		usermessage.Hook("_Notify", SafeDisplayNotify)
	end)
	timer.Simple(2, function()
		usermessage.Hook("_Notify", SafeDisplayNotify)
	end)
end

MsgC(Color(255, 180, 60), "[LD] ", color_white, "Polyfill Sandbox/AddNotify actif — restaurez gamemodes/sandbox !\n")

