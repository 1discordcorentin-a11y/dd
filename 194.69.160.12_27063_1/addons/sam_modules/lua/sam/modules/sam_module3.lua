-- oink.industries
-- lua source: addons/sam_modules/lua/sam/modules/sam_module3.lua
local sam, command, language = sam, sam.command, sam.language
local speed = 120

command.set_category("Utility")
command.new("Sound")
:SetPermission("tellall", "superadmin")
:AddArg("text", {hint = "blablabla.mp3"})
:GetRestArgs()
:Help("Lancé un son a tout les joueurs.")
:OnExecute(function(ply, son)
	net.Start("NAYTE::SoundSend")
	net.WriteString(son)
	net.Broadcast()
end)
:End()

if SERVER then
	util.AddNetworkString("NAYTE::SoundSend")
else

	net.Receive("NAYTE::SoundSend", function()
		surface.PlaySound(net.ReadString())
	end)
end

