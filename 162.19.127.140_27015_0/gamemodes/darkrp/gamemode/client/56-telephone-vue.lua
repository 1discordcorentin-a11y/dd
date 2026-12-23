-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/56-telephone-vue.lua










local ARME = "kvn_telephone"
local VARIABLE = "simple_thirdperson_enabled"
local rendre = false

local function verifier()
	local ply = LocalPlayer()
	local cv = GetConVar(VARIABLE)
	if not (IsValid(ply) and cv) then return end
	local arme = ply:GetActiveWeapon()
	local enMain = IsValid(arme) and arme:GetClass() == ARME
	if enMain and cv:GetBool() then
		rendre = true
		RunConsoleCommand(VARIABLE, "0")
	elseif not enMain and rendre then
		rendre = false
		RunConsoleCommand(VARIABLE, "1")
	end
end


timer.Create("kaven_telephone_vue", 0.1, 0, verifier)



hook.Add("ShutDown", "kaven_telephone_vue", function()
	if rendre then RunConsoleCommand(VARIABLE, "1") end
end)

