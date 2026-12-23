-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/00k-bijouterie-mer.lua









KAVEN.BijouMer = KAVEN.BijouMer or {}
local BM = KAVEN.BijouMer

BM.Entree = Vector(11778, -7030, 72)


function BM.Carte()
	if BM._carte ~= nil then return BM._carte end
	BM._carte = false
	local carte = string.lower(game.GetMap() or "")
	if carte ~= "rp_rockford_kaven" then return false end
	local f = file.Open("maps/" .. carte .. ".bsp", "rb", "GAME")
	if not f then return false end
	f:Seek(8)
	local debut, taille = f:ReadLong(), f:ReadLong()
	if debut and taille and debut > 0 and taille > 0 and taille < 16 * 1024 * 1024 then
		f:Seek(debut)
		local lump = f:Read(taille) or ""
		BM._carte = string.find(lump, "\"teleport_large\"", 1, true) ~= nil
	end
	f:Close()
	return BM._carte
end









function BM.Telephone()
	if not BM.Carte() or not KvnTel then return 0 end
	local carte = KvnTel.CarteActuelle and KvnTel.CarteActuelle()
	local n = 0
	local function corriger(liste)
		for _, l in ipairs(istable(liste) and liste or {}) do
			if l.id == "bijouterie" and (l.x ~= BM.Entree.x or l.y ~= BM.Entree.y) then
				l.x, l.y, l.z = BM.Entree.x, BM.Entree.y, BM.Entree.z
				n = n + 1
			end
		end
	end
	corriger(carte and carte.lieux)
	corriger(KvnTel.TousLieux)
	corriger(KvnTel.Lieux)
	return n
end
hook.Add("InitPostEntity", "kaven_bijouterie_mer_telephone", function()
	timer.Simple(1, function() pcall(BM.Telephone) end)
end)

