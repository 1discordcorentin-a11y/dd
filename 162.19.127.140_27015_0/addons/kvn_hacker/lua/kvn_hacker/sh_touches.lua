-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/sh_touches.lua








KvnHacker = KvnHacker or {}
local K = KvnHacker

hook.Add("StartCommand", "KvnHacker_Espace", function(ply, cmd)
	local jeu
	if SERVER then


		local S = K.Sessions
		if not S or next(S) == nil then return end
		jeu = S[ply]
	elseif ply == LocalPlayer() then
		jeu = K.UI and K.UI.Jeu
	end
	if not jeu then
		ply.KvnHackEspace = nil
		return
	end
	if CLIENT and not IsFirstTimePredicted() then return end
	local bas = cmd:KeyDown(IN_JUMP)
	local avant = ply.KvnHackEspace
	ply.KvnHackEspace = bas
	if bas and not avant and K.Frappe then K.Frappe(ply, jeu, cmd:TickCount()) end
end)

