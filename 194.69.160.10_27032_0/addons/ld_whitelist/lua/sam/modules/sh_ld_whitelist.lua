-- oink.industries
-- lua source: addons/ld_whitelist/lua/sam/modules/sh_ld_whitelist.lua
-- SAM · ld_whitelist
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("LD_Whitelist_Admin")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("LD_Whitelist_Admin", "LockDown", "superadmin")
	end
end

if command.get_command and command.get_command("ld_wl_list") then
	return
end

command.set_category("LockDown")

local function reply(ply, ui, ascii)
	if IsValid(ply) then
		ply:ChatPrint("[ld_whitelist] " .. ui)
	else
		print("[ld_whitelist] " .. (ascii or ui))
	end
end

command.new("ld_wl_add")
	:SetPermission("LD_Whitelist_Admin", "superadmin")
	:AddArg("text", { hint = "SteamID / SteamID64" })
	:Help("Ajoute un SteamID a la whitelist")
	:OnExecute(function(ply, raw)
		if not SERVER then return end
		if not LD_Whitelist or not LD_Whitelist.Add then
			return reply(ply, "Addon indisponible.", "addon unavailable")
		end
		local id64, err = LD_Whitelist.Add(raw, ply)
		if not id64 then
			return reply(ply, err or "échec", "failed")
		end
		reply(ply, "Ajouté : " .. id64, "added " .. id64)
	end)
:End()

command.new("ld_wl_remove")
	:SetPermission("LD_Whitelist_Admin", "superadmin")
	:AddArg("text", { hint = "SteamID / SteamID64" })
	:Help("Retire un SteamID de la whitelist")
	:OnExecute(function(ply, raw)
		if not SERVER then return end
		if not LD_Whitelist or not LD_Whitelist.Remove then
			return reply(ply, "Addon indisponible.", "addon unavailable")
		end
		local id64, err = LD_Whitelist.Remove(raw)
		if not id64 then
			return reply(ply, err or "échec", "failed")
		end
		reply(ply, "Retiré : " .. id64, "removed " .. id64)
		if LD_Whitelist.KickUnauthorized then
			LD_Whitelist.KickUnauthorized()
		end
	end)
:End()

command.new("ld_wl_list")
	:SetPermission("LD_Whitelist_Admin", "superadmin")
	:Help("Liste la whitelist SteamID")
	:OnExecute(function(ply)
		if not SERVER then return end
		local fn = concommand.GetTable()["ld_wl_list"]
		if fn then
			fn(ply, "ld_wl_list", {})
		else
			reply(ply, "Commande console indisponible.", "console command unavailable")
		end
	end)
:End()

command.new("ld_wl_on")
	:SetPermission("LD_Whitelist_Admin", "superadmin")
	:Help("Active la whitelist")
	:OnExecute(function(ply)
		if not SERVER then return end
		local fn = concommand.GetTable()["ld_wl_on"]
		if fn then fn(ply, "ld_wl_on", {}) end
	end)
:End()

command.new("ld_wl_off")
	:SetPermission("LD_Whitelist_Admin", "superadmin")
	:Help("Desactive la whitelist")
	:OnExecute(function(ply)
		if not SERVER then return end
		local fn = concommand.GetTable()["ld_wl_off"]
		if fn then fn(ply, "ld_wl_off", {}) end
	end)
:End()

