-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/04-grades.lua













KAVEN.Grades = KAVEN.Grades or {}
local GR = KAVEN.Grades
local P = KAVEN.Protections



local function ensemble(t, grades)
	if not istable(t) then return false end
	for k in pairs(t) do t[k] = nil end
	for _, g in ipairs(grades) do t[g] = true end
	return true
end


local function liste(t, grades)
	if not istable(t) then return false end
	for i = #t, 1, -1 do t[i] = nil end
	for i, g in ipairs(grades) do t[i] = g end
	return true
end





local function gradesVIP()
	local t = {}
	for id, g in SortedPairs(KAVEN.Roles.Grades) do
		if g.genre == "vip" or id == "fondateur" or id == "responsable" or id == "gerant" then t[#t + 1] = id end
	end
	return t
end


function GR.AppliquerAddons()
	local F = P.Fondateurs
	local n = 0
	local function compte(ok) if ok then n = n + 1 end end




	compte(RCD and ensemble(RCD.AdminRank, P.Responsables))

	compte(PerfectCasino and PerfectCasino.Config and ensemble(PerfectCasino.Config.AccessGroups, F))
	compte(perfectVault and perfectVault.Config and ensemble(perfectVault.Config.AccessGroups, F))

	compte(DKW and DKW.GunShop and DKW.GunShop.Config and ensemble(DKW.GunShop.Config.AdminRanks, F))


	compte(Decals and Decals.cfg and ensemble(Decals.cfg.Allowed, { "superadmin", "fondateur", "gerant", "responsable", "sadmin" }))



	if scb and scb.config and scb.config.permissions then
		ensemble(scb.config.permissions.menu, F)

		local arcEnCiel = gradesVIP()
		arcEnCiel[#arcEnCiel + 1] = "kvn_vip"
		ensemble(scb.config.permissions.rainbow, arcEnCiel)
		n = n + 1
	end



	if BODYMAN and BODYMAN.Ranks then
		local niveaux = {
			superadmin = 50, fondateur = 50,
			gerant = 30, responsable = 30, sadmin = 30, admin = 30,
			modoplus = 20, moderateur = 20, modotest = 20, animateur = 20,
			devassist = 20,
		}
		for g, v in pairs(niveaux) do BODYMAN.Ranks[g] = v end
		n = n + 1
	end




	compte(GlobalMusic and GlobalMusic.Config and ensemble(GlobalMusic.Config.AllowedGroups, F))


	compte(zfs and zfs.config and liste(zfs.config.AllowedRanks, F))
	compte(zrush and zrush.config and liste(zrush.config.allowedRanks, F))
	compte(zyb and zyb.config and liste(zyb.config.AdminRanks, F))






	local function fondateur(ply) return IsValid(ply) and ply:IsSuperAdmin() end
	if zmlab2 and zmlab2.Player then zmlab2.Player.IsAdmin = fondateur n = n + 1 end
	if zrmine and zrmine.f then zrmine.f.IsAdmin = fondateur n = n + 1 end
	if ztm and ztm.f then ztm.f.IsAdmin = fondateur n = n + 1 end

	return n
end






GR.AppliquerAddons()
hook.Add("InitPostEntity", "kaven_grades_addons", function()
	timer.Simple(3, function()
		local n = GR.AppliquerAddons()
		if SERVER then
			MsgC(KAVEN.Charte.Turquoise, string.format("[KAVEN] grades : %d addon(s) regle(s) sur les grades KAVEN.\n", n))
		end
	end)
end)

