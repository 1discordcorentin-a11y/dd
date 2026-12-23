-- oink.industries
-- lua source: addons/kvn_combat/lua/kvn_combat/sh_outils.lua













KvnCombat = KvnCombat or {}
local C = KvnCombat.Config

KvnCombat.COINS = { "rouge", "bleu" }

function KvnCombat.Autre(coin)
	if coin == "rouge" then return "bleu" end
	if coin == "bleu" then return "rouge" end
	return nil
end



local NBSP = "\194\160"
KvnCombat.NBSP = NBSP


function KvnCombat.Devise()
	local d = KvnNotif and KvnNotif.Config and KvnNotif.Config.Devise
	if type(d) ~= "string" or d == "" then
		local cfg = GAMEMODE and GAMEMODE.Config
		d = cfg and cfg.currency
		if type(d) == "string" then d = string.gsub(string.gsub(d, NBSP, ""), "%s", "") end
	end
	if type(d) ~= "string" or d == "" then d = "$" end
	return d
end


local function montant(x)
	local n = tonumber(x)
	if not n or n ~= n or n == math.huge or n == -math.huge then return 0 end
	n = math.floor(n)
	if n < 0 then return 0 end
	return n
end
KvnCombat.Montant = montant

local function groupes(s)
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1" .. NBSP .. "%2") until k == 0
	return s
end


function KvnCombat.Argent(n)
	local v = tonumber(n) or 0
	if v ~= v or v == math.huge or v == -math.huge then v = 0 end
	v = math.floor(v + 0.5)
	local signe = v < 0 and "-" or ""

	return signe .. groupes(string.format("%.0f", math.abs(v))) .. NBSP .. KvnCombat.Devise()
end


function KvnCombat.Cote(x)
	x = tonumber(x)
	if not x or x ~= x or x == math.huge or x < 0 then return "\226\128\147" end
	local c = math.floor(x * 100 + 1e-6)
	return string.format("%.0f,%02d", math.floor(c / 100), c % 100)
end


function KvnCombat.Duree(s)
	s = montant(s)
	if s < 60 then return s .. NBSP .. "s" end
	local m, r = math.floor(s / 60), s % 60
	if r == 0 then return m .. NBSP .. "min" end
	return m .. NBSP .. "min" .. NBSP .. string.format("%02d", r)
end


function KvnCombat.Texte(cle, ...)
	local t = C.Textes[cle]
	if type(t) ~= "string" then return tostring(cle) end
	if select("#", ...) == 0 then return t end
	local ok, s = pcall(string.format, t, ...)
	if ok then return s end
	return t
end




function KvnCombat.EnLutte(ply)
	return IsValid(ply) and ply:IsPlayer() and ply:GetNW2String("kvn_combat_coin", "") ~= ""
end


function KvnCombat.Etape(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return "" end
	return ply:GetNW2String("kvn_combat_etat", "")
end


function KvnCombat.Bodygroups(ent)
	if not IsValid(ent) or not ent.GetNumBodyGroups then return "" end
	local t = {}
	for i = 0, (ent:GetNumBodyGroups() or 0) - 1 do
		local v = tonumber(ent:GetBodygroup(i)) or 0
		t[#t + 1] = v < 10 and tostring(v) or string.char(87 + math.min(v, 35))
	end
	return table.concat(t)
end



local equipeMemo, equipeAbsenteJusqua = nil, 0
function KvnCombat.EquipeOrga()
	if TEAM_ORGANISATEUR then return TEAM_ORGANISATEUR end
	if not RPExtraTeams then return nil end
	local job = equipeMemo and RPExtraTeams[equipeMemo]
	if job and job.command == C.Metier then return equipeMemo end
	equipeMemo = nil
	local t = CurTime()
	if equipeAbsenteJusqua > t then return nil end
	for i, j in pairs(RPExtraTeams) do
		if type(j) == "table" and j.command == C.Metier then
			equipeMemo = i
			return i
		end
	end
	equipeAbsenteJusqua = t + 10
	return nil
end

function KvnCombat.EstOrga(ply)
	local e = KvnCombat.EquipeOrga()
	return e ~= nil and IsValid(ply) and ply:IsPlayer() and ply:Team() == e
end



local LIMITE = 4503599627370496


local function divmod(a, c)
	local q = math.floor(a / c)
	local r = a - q * c
	while r < 0 do q, r = q - 1, r + c end
	while r >= c do q, r = q + 1, r - c end
	return q, r
end



local function mulDiv(a, b, c)
	a, b, c = montant(a), montant(b), montant(c)
	if a == 0 or b == 0 or c == 0 then return 0 end
	if a >= LIMITE or b >= LIMITE or c >= LIMITE then return math.floor(a * b / c) end
	local qa, ra = divmod(a, c)
	local bits, n, x = {}, 0, b
	while x > 0 do
		local bit = x % 2
		n = n + 1
		bits[n] = bit
		x = (x - bit) / 2
	end
	local q, r = 0, 0
	for i = n, 1, -1 do
		q, r = q * 2, r * 2
		if r >= c then q, r = q + 1, r - c end
		if bits[i] == 1 then
			r = r + ra
			if r >= c then q, r = q + 1, r - c end
		end
	end
	return qa * b + q
end
KvnCombat.MulDiv = mulDiv


local function pour10000(x)
	return math.Clamp(math.floor((tonumber(x) or 0) * 10000 + 0.5), 0, 10000)
end


local function commissionDe(B)
	return mulDiv(B, pour10000(C.Commission), 10000)
end
KvnCombat.CommissionDe = commissionDe





local function cote(surX, autre)
	if surX <= 0 then return nil end
	if autre <= 0 then return 1 end
	return (100 + mulDiv(autre, 10000 - pour10000(C.Commission), surX * 100)) / 100
end


function KvnCombat.CalculerCotes(totaux)
	local r = montant(type(totaux) == "table" and totaux.rouge)
	local b = montant(type(totaux) == "table" and totaux.bleu)
	return { rouge = cote(r, b), bleu = cote(b, r) }
end


function KvnCombat.Potentiel(mise, surX, autre)
	mise, surX, autre = montant(mise), montant(surX), montant(autre)
	if mise <= 0 or surX <= 0 then return 0 end
	return mise + mulDiv(mise, autre - commissionDe(autre), surX)
end


function KvnCombat.Rapport(A, B)
	A, B = montant(A), montant(B)
	if A <= 0 then return nil end
	return (100 + mulDiv(B - commissionDe(B), 100, A)) / 100
end










function KvnCombat.Repartir(paris, vainqueur, orgaSid, rougeSid, bleuSid, methode)
	local T = C.Textes
	local liste, total, verse = {}, 0, 0
	local function sidValide(sid) return type(sid) == "string" and sid ~= "" end
	local function verser(sid, m, motif, genre, texte)
		if m <= 0 or not sidValide(sid) then return false end
		liste[#liste + 1] = { sid = sid, montant = m, motif = motif, genre = genre, texte = texte }
		verse = verse + m
		return true
	end

	local propres = {}
	for _, p in ipairs(type(paris) == "table" and paris or {}) do
		local m = montant(type(p) == "table" and p.mise)
		if m > 0 and sidValide(p.sid) then
			propres[#propres + 1] = { sid = p.sid, mise = m, coin = p.coin }
			total = total + m
		end
	end

	local function toutRendre()
		for _, p in ipairs(propres) do verser(p.sid, p.mise, "combat_gain", "rembourse", T["argent.rembourse"]) end
		return liste
	end
	if vainqueur ~= "rouge" and vainqueur ~= "bleu" then return toutRendre() end

	local perdant = KvnCombat.Autre(vainqueur)
	local A, B = 0, 0
	for _, p in ipairs(propres) do
		if p.coin == vainqueur then A = A + p.mise elseif p.coin == perdant then B = B + p.mise end
	end

	if A == 0 and C.PersonneSurVainqueur == "rembourser" then return toutRendre() end
	local Cm = commissionDe(B)
	local R = B - Cm

	for _, p in ipairs(propres) do
		if p.coin == vainqueur then
			if B == 0 then
				verser(p.sid, p.mise, "combat_gain", "rembourse", T["argent.rembourse"])
			else
				verser(p.sid, p.mise + mulDiv(p.mise, R, A), "combat_gain", "gain", T["argent.gain"])
			end
		elseif p.coin == perdant then

			if A == 0 then verser(p.sid, mulDiv(p.mise, R, B), "combat_gain", "rembourse", T["argent.rembourse"]) end
		else

			verser(p.sid, p.mise, "combat_gain", "rembourse", T["argent.rembourse"])
		end
	end

	local partOrga = mulDiv(Cm, pour10000(C.PartOrga), 10000)
	local partV = mulDiv(Cm, pour10000(C.PartVainqueur), 10000)
	local partP = Cm - partOrga - partV
	if methode == "abandon" then partV, partP = partV + partP, 0 end
	local sidV = vainqueur == "rouge" and rougeSid or bleuSid
	local sidP = vainqueur == "rouge" and bleuSid or rougeSid
	verser(sidV, partV, "combat_commission", "commission", T["argent.commission"])
	verser(sidP, partP, "combat_commission", "commission", T["argent.commission"])


	local reste = total - verse
	if reste > 0 then
		if not verser(orgaSid, reste, "combat_commission", "commission", T["argent.commission"]) then

			if not verser(sidV, reste, "combat_commission", "commission", T["argent.commission"]) then
				verser(sidP, reste, "combat_commission", "commission", T["argent.commission"])
			end
		end
	end
	return liste
end

