-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/sh_modeles.lua







local C = KvnPompiers.Config

for i, m in ipairs(C.Modeles) do
	local nom = string.format("Pompier Kaven %02d", i)
	player_manager.AddValidModel(nom, m)
	player_manager.AddValidHands(nom, "models/weapons/c_arms_combine.mdl", 0, "00000000")
end






local function vestiaire()
	local job = TEAM_POMPIER ~= nil and RPExtraTeams and RPExtraTeams[TEAM_POMPIER]
	if not istable(job) then return end
	job.bodygroups = {}
	job.skins = { 0 }
end
vestiaire()
hook.Add("InitPostEntity", "KvnPompiers_Vestiaire", function() vestiaire() end)
hook.Add("OnReloaded", "KvnPompiers_Vestiaire", function() vestiaire() end)

