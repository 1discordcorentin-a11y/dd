-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/sh_outils.lua


KvnGangs = KvnGangs or {}
local G = KvnGangs



G.NBSP = "\194\160"
local NBSP = G.NBSP


function G.Minuteur(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	local h, m, r = math.floor(s / 3600), math.floor(s % 3600 / 60), s % 60
	if h > 0 then return string.format("%d:%02d:%02d", h, m, r) end
	return string.format("%d:%02d", m, r)
end


function G.Duree(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	if s < 60 then return s .. NBSP .. "s" end
	local m = math.floor(s / 60)
	if m < 60 then return m .. NBSP .. "min" end
	local h, r = math.floor(m / 60), m % 60
	if r == 0 then return h .. NBSP .. "h" end
	return h .. NBSP .. "h" .. NBSP .. string.format("%02d", r)
end


function G.Nombre(n)
	n = math.floor(tonumber(n) or 0)
	local s = tostring(math.abs(n))
	local r = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1" .. string.reverse(NBSP))))
	r = string.gsub(r, "^" .. NBSP, "")
	return (n < 0 and "-" or "") .. r
end


function G.Argent(n) return G.Nombre(n) .. NBSP .. "$" end


function G.Longueur(t)
	t = tostring(t or "")
	return utf8.len(t) or #t
end



function G.Propre(t, max)
	t = tostring(t or "")
	t = string.gsub(t, "[%c]", " ")
	t = string.gsub(t, "%s+", " ")
	t = string.Trim(t)
	if max and G.Longueur(t) > max then
		local fin = utf8.offset(t, max + 1)
		if fin then t = string.Trim(string.sub(t, 1, fin - 1)) end
	end
	return t
end


function G.Hasard(t)
	if not t or #t == 0 then return nil end
	return t[math.random(#t)]
end


function G.Tirer(t, n)
	local copie, sortie = {}, {}
	for i, v in ipairs(t or {}) do copie[i] = v end
	for _ = 1, math.min(n, #copie) do
		sortie[#sortie + 1] = table.remove(copie, math.random(#copie))
	end
	return sortie
end


function G.MinutesParis()
	local T = KAVEN and KAVEN.Temps
	if T and T.Paris then
		local p = T.Paris()
		return p.hour * 60 + p.min
	end
	local p = os.date("*t")
	return p.hour * 60 + p.min
end


function G.Date(ts)
	local T = KAVEN and KAVEN.Temps
	if T and T.Lisible then return T.Lisible(ts, "%d/%m · %H:%M") end
	return os.date("%d/%m · %H:%M", ts)
end

