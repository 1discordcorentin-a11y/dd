-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/sh_noyau.lua





KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises

E.Version = "1.0.0"
E.Config = E.Config or {}



E.Nets = {
	ETAT = "kvn_ent_etat",
	ORDRE = "kvn_ent_ordre",
	REPONSE = "kvn_ent_reponse",
}
if SERVER then
	for _, n in pairs(E.Nets) do util.AddNetworkString(n) end
end


E.Ops = {
	DEMANDE = 1, ENCAISSER = 2, NIVEAU = 3, PRESTIGE = 4, MATERIEL = 5, SAUTER = 6, EMBAUCHER = 7, FORMER = 8,
	RENVOYER = 9, STOCK = 10, RELANCER = 11, REVENDRE = 12, ACHETER = 13, AUTO_STOCK = 14, MISSION = 15,
}



local floor = math.floor


function E.Somme(n)
	n = floor(tonumber(n) or 0)
	local s = tostring(math.abs(n))
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
	out = string.gsub(out, "^ ", "")
	return (n < 0 and "-" or "") .. out .. " $"
end

function E.Fini(x) return type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge end





function E.CoefDomaine(entOuId)
	local id = istable(entOuId) and entOuId.domaine or entOuId
	local ce = id and E.Config.Entreprises and E.Config.Entreprises[id]
	local k = ce and tonumber(ce.coef)
	return (k and E.Fini(k) and k > 0) and k or 1
end




function E.BonusRentabilite()
	local R = E.Config.Regles
	local b = R and tonumber(R.bonus_rentabilite) or 0
	if not E.Fini(b) then return 1 end
	return 1 + math.Clamp(b, 0, 1)
end


function E.PrixDomaine(entOuId, prix)
	prix = tonumber(prix) or 0
	local k = E.CoefDomaine(entOuId)
	if prix <= 0 or k == 1 then return prix end
	local v = prix * k
	local pas = v >= 100000 and 1000 or 100
	return floor(v / pas + 0.5) * pas
end





function E.Couper(s, n)
	s = tostring(s == nil and "" or s)
	n = floor(tonumber(n) or 0)
	if n <= 0 then return "" end
	if #s <= n then return s end
	while n > 0 do
		local b = string.byte(s, n + 1)
		if not b or b < 0x80 or b >= 0xC0 then break end
		n = n - 1
	end
	return string.sub(s, 1, n)
end





function E.Maintenant() return os.time() end

local function decalage(ts)
	local T = KAVEN and KAVEN.Temps
	if T and T.Decalage then return T.Decalage(ts) end
	return 3600
end


function E.CleJourCivil(ts)
	ts = ts or os.time()
	return os.date("!%Y-%m-%d", ts + decalage(ts))
end


function E.CleJour(ts)
	ts = ts or os.time()
	return os.date("!%Y-%m-%d", ts + decalage(ts) - 6 * 3600)
end




function E.JourAvant(cle, n)
	local a, m, j = string.match(tostring(cle or ""), "^(%d+)-(%d+)-(%d+)$")
	if not a then return nil end
	local midi = os.time({ year = tonumber(a), month = tonumber(m), day = tonumber(j), hour = 12 })
	return os.date("%Y-%m-%d", midi - (tonumber(n) or 1) * 86400)
end



function E.CleSemaine(ts)
	ts = ts or os.time()
	return tostring(floor((ts + decalage(ts) - 6 * 3600 - 345600) / 604800))
end


function E.CleMois(ts)
	ts = ts or os.time()
	return os.date("!%Y-%m", ts + decalage(ts))
end



function E.Hash(s)
	local h = 5381
	s = tostring(s)
	for i = 1, #s do h = (h * 33 + string.byte(s, i)) % 4294967296 end
	return h
end


function E.Dire(...)
	MsgC(Color(34, 201, 190), "[Entreprises] ", Color(230, 240, 238), string.format(...) .. "\n")
end







E.SequencesAttente = { "idle_all_01", "idle_subtle", "idle_all_02", "idle" }


function E.SequenceAttente(ent)
	for _, s in ipairs(E.SequencesAttente) do
		local i = ent:LookupSequence(s)
		if i and i > 0 then return i end
	end
end


function E.PoserAttente(ent)
	local i = E.SequenceAttente(ent)
	if not i then return false end
	ent:ResetSequence(i)
	ent:SetCycle(0)
	ent:SetPlaybackRate(1)
	return true
end



function E.AnimerAttente(ent)
	local m = ent:GetModel()
	if ent.kvnSeqModele ~= m then
		if (ent.kvnSeqT or 0) > CurTime() then return end
		local i = E.SequenceAttente(ent)
		if not i then ent.kvnSeqT = CurTime() + 1 return end
		ent.kvnSeq, ent.kvnSeqModele = i, m
		ent.kvnDuree = math.max(ent:SequenceDuration(i), 1)
	end
	if ent:GetSequence() ~= ent.kvnSeq then ent:SetSequence(ent.kvnSeq) end
	ent:SetCycle((CurTime() / ent.kvnDuree) % 1)
end









function E.CarteEntreprises()
	local CA = KAVEN and KAVEN.Cartes
	return CA ~= nil and isfunction(CA.Entreprises) and CA.Entreprises() == true
end


function E.CarteOk(def)
	local c = istable(def) and def.carte
	if c == nil then return true end
	if c == "entreprises" then return E.CarteEntreprises() end
	return false
end


function E.LieuEnService(def)
	return istable(def) and def.actif == true and E.CarteOk(def)
end

