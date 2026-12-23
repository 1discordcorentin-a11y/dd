-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/sh_outils.lua



KvnFerrailleur = KvnFerrailleur or {}
local F = KvnFerrailleur
local C = F.Config




function F.Argent(n)
	n = math.floor(tonumber(n) or 0)
	local signe = n < 0 and "-" or ""
	local s = tostring(math.abs(n))
	local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return signe .. string.TrimLeft(r) .. " $"
end


function F.Prime(prix)
	prix = math.max(0, tonumber(prix) or 0)
	local P = C.Paliers
	local prime = P[#P].prime
	for i = 1, #P - 1 do
		local a, b = P[i], P[i + 1]
		if prix < b.prix then
			prime = a.prime + (b.prime - a.prime) * (prix - a.prix) / (b.prix - a.prix)
			break
		end
	end
	return math.floor(prime / 500 + 0.5) * 500
end


function F.Tranche(prix)
	prix = tonumber(prix) or 0
	for i, t in ipairs(C.Tranches) do
		if not t.sous or prix < t.sous then return i, t end
	end
	return #C.Tranches, C.Tranches[#C.Tranches]
end


function F.Rang(points)
	points = math.max(0, tonumber(points) or 0)
	local idx = 1
	for i, r in ipairs(C.Rangs) do
		if points >= r.seuil then idx = i end
	end
	return idx, C.Rangs[idx], C.Rangs[idx + 1]
end




function F.EstIllegal(ply)
	if not IsValid(ply) or not ply.getJobTable then return false end
	local metier = ply:getJobTable()
	return metier ~= nil and C.Categories[metier.category or ""] == true
end


function F.Categorie(ply)
	if not IsValid(ply) or not ply.getJobTable then return "" end
	local metier = ply:getJobTable()
	return metier and metier.category or ""
end




local CLASSES = {
	["Motos et loisirs"] = { "MOTO", "berline" }, ["Berlines"] = { "BERLINE", "berline" }, ["SUV"] = { "SUV", "suv" },
	["Utilitaires"] = { "UTILITAIRE", "suv" }, ["Sportives"] = { "SPORTIVE", "coupe" }, ["Collection"] = { "COLLECTION", "coupe" },
	["Supercars"] = { "SUPERCAR", "coupe" }, ["VIP"] = { "VIP", "coupe" },
}
function F.Classe(groupe)
	local c = CLASSES[groupe or ""]
	if c then return c[1], c[2] end
	return "VOITURE", "berline"
end


function F.CouleurNom(col)
	if not col then return "" end
	local r, g, b = (col.r or 255) / 255, (col.g or 255) / 255, (col.b or 255) / 255
	local mx, mn = math.max(r, g, b), math.min(r, g, b)
	local l = (mx + mn) / 2
	local s = mx == mn and 0 or (l > 0.5 and (mx - mn) / (2 - mx - mn) or (mx - mn) / (mx + mn))
	if s < 0.16 then
		if l < 0.18 then return "noire" end
		if l > 0.86 then return "blanche" end
		if l > 0.62 then return "argentée" end
		return "grise"
	end
	local h
	if mx == r then h = ((g - b) / (mx - mn)) % 6 elseif mx == g then h = (b - r) / (mx - mn) + 2 else h = (r - g) / (mx - mn) + 4 end
	h = h * 60
	if l < 0.22 and (h < 45 or h > 330) then return "bordeaux" end
	if h < 15 or h >= 340 then return "rouge" end
	if h < 40 then return l < 0.4 and "marron" or "orange" end
	if h < 70 then return "jaune" end
	if h < 165 then return "verte" end
	if h < 200 then return "turquoise" end
	if h < 255 then return "bleue" end
	if h < 290 then return "violette" end
	return "rose"
end




function F.Lieu(pos)
	if not pos then return "en ville" end
	local T = KvnTel
	if T and isfunction(T.LieuPlusProche) then
		local l = T.LieuPlusProche(pos, 3000)
		if l and l.nom then
			local pres = C.PresDe[l.id or ""] or "près de"

			return pres .. (string.sub(pres, -1) == "'" and "" or " ") .. l.nom
		end
	end
	return "en ville"
end


function F.Metres(u)
	local m = (tonumber(u) or 0) * 0.0254
	if m >= 1000 then
		local s = string.gsub(string.format("%.1f km", m / 1000), "%.", ",")
		return s
	end
	return math.floor(m + 0.5) .. " m"
end


function F.Duree(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

