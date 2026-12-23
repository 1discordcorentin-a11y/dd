-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_test.lua








































KvnPolice = KvnPolice or {}
KvnPolice.OP = KvnPolice.OP or {}
local OP = KvnPolice.OP

OP.TEST_COMMENCER = 50
OP.TEST_REPONDRE = 51
OP.TEST_ABANDONNER = 52
OP.TEST_QUESTIONS = 201
OP.TEST_RESULTAT = 202
OP.TEST_REFUS = 203


function KvnPolice.TestOk(ply)
	if not IsValid(ply) then return false end
	if SERVER then
		local f = KvnPolice.Fiche and KvnPolice.Fiche(ply)
		return f ~= nil and (tonumber(f.test_ok) or 0) > 0
	end
	local m = ply == LocalPlayer() and KvnPolice.Moi
	return m ~= nil and m.testOk == true
end


function KvnPolice.TestAttente(ply)
	if not IsValid(ply) then return 0 end
	local prochain
	if SERVER then
		local f = KvnPolice.Fiche and KvnPolice.Fiche(ply)
		if not f then return 0 end
		local C = KvnPolice.Config
		local essai = tonumber(f.test_essai) or 0
		prochain = essai > 0 and (essai + C.Test.attente) or 0
	else
		local m = ply == LocalPlayer() and KvnPolice.Moi
		if not m then return 0 end
		prochain = tonumber(m.testProchain) or 0
	end
	return math.max(0, math.floor(prochain - KvnPolice.Maintenant()))
end

