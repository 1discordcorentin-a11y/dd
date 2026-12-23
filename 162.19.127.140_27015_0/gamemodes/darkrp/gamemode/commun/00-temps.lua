-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/00-temps.lua





















KAVEN.Temps = KAVEN.Temps or {}

local T = KAVEN.Temps

T.Fuseau = "Europe/Paris"





local function ecartMachine(ts)
	return ts - os.time(os.date("!*t", ts))
end




local function tableUtcVersHorodatage(t)
	t.isdst = false
	local ts = os.time(t)
	return ts + ecartMachine(ts)
end


local function dernierDimanche(annee, mois)

	local t = tableUtcVersHorodatage({ year = annee, month = mois, day = 31, hour = 12 })
	local jourSemaine = tonumber(os.date("!%w", t))
	return 31 - jourSemaine
end





function T.Decalage(ts)
	ts = ts or os.time()
	local annee = tonumber(os.date("!%Y", ts))

	local debut = tableUtcVersHorodatage({
		year = annee, month = 3, day = dernierDimanche(annee, 3), hour = 1, min = 0, sec = 0,
	})
	local fin = tableUtcVersHorodatage({
		year = annee, month = 10, day = dernierDimanche(annee, 10), hour = 1, min = 0, sec = 0,
	})

	if ts >= debut and ts < fin then return 7200 end
	return 3600
end




function T.Maintenant()
	return os.time()
end


function T.Paris(ts)
	ts = ts or os.time()
	return os.date("!*t", ts + T.Decalage(ts))
end



function T.Jour(ts)
	ts = ts or os.time()
	return os.date("!%Y-%m-%d", ts + T.Decalage(ts))
end


function T.Heure(ts)
	ts = ts or os.time()
	return tonumber(os.date("!%H", ts + T.Decalage(ts)))
end



function T.Minuit(ts)
	ts = ts or os.time()
	local p = T.Paris(ts)
	local secondesDepuisMinuit = p.hour * 3600 + p.min * 60 + p.sec
	return ts - secondesDepuisMinuit
end



function T.Lisible(ts, format)
	ts = ts or os.time()
	return os.date("!" .. (format or "%d/%m/%Y %H:%M:%S"), ts + T.Decalage(ts))
end



function T.JoursEntre(depuis, jusqua)
	jusqua = jusqua or os.time()
	return math.floor((T.Minuit(jusqua) - T.Minuit(depuis)) / 86400)
end



if SERVER then
	concommand.Add("kaven_temps", function(ply)
		if IsValid(ply) then return end
		local ts = os.time()
		MsgN("")
		MsgN(string.format("  horodatage UTC   : %d", ts))
		MsgN(string.format("  machine (locale) : %s", os.date("%Y-%m-%d %H:%M:%S", ts)))
		MsgN(string.format("  UTC              : %s", os.date("!%Y-%m-%d %H:%M:%S", ts)))
		MsgN(string.format("  PARIS            : %s", T.Lisible(ts)))
		MsgN(string.format("  decalage Paris   : +%d h", T.Decalage(ts) / 3600))
		MsgN(string.format("  jour retenu      : %s", T.Jour(ts)))
		MsgN(string.format("  heure retenue    : %dh", T.Heure(ts)))
		MsgN(string.format("  minuit parisien  : %s UTC", os.date("!%Y-%m-%d %H:%M:%S", T.Minuit(ts))))
		MsgN("")
	end)
end

