-- oink.industries
-- lua source: addons/ld_sck/lua/sam/modules/sh_ld_sck.lua
-- SAM · ld_sck (editeur pose SWEP)
if not sam or not sam.command or not sam.command.new then return end

local command = sam.command

if not (sam.permissions and sam.permissions.exists and sam.permissions.exists("LD_SCK_Edit")) then
	if sam.permissions and sam.permissions.add then
		sam.permissions.add("LD_SCK_Edit", "LockDown", "superadmin")
	end
end

if command.get_command and command.get_command("ld_sck_edit") then
	return
end

command.set_category("LockDown")

command.new("ld_sck_edit")
	:Aliases("ldsck")
	:SetPermission("LD_SCK_Edit", "superadmin")
	:Help("Ouvre l'editeur de pose SCK (viewmodel / worldmodel)")
	:DisableNotify()
	:OnExecute(function(ply)
		if not IsValid(ply) then return end
		local cmd = (LDSck and LDSck.Config and LDSck.Config.Command) or "ld_sck_edit"
		ply:SendLua(string.format([[RunConsoleCommand(%q)]], cmd))
	end)
:End()

