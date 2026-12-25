-- oink.industries
-- lua source: lua/zph/sh_util.lua
local C = ZPH.Cfg

function ZPH.SID(ply)
	if not IsValid(ply) then return "" end
	if isfunction(ply.SteamID64) then
		local sid = ply:SteamID64()
		if sid and sid ~= "" and sid ~= "0" then return tostring(sid) end
	end
	local index = isfunction(ply.EntIndex) and ply:EntIndex() or nil
	return "BOT" .. tostring(index or ply)
end

function ZPH.FindBySID(sid)
	for _, p in ipairs(player.GetAll()) do
		if ZPH.SID(p) == sid then return p end
	end
end

-- 0 гравець, 1 Moderator, 2 operator, 3 admin, 4 superadmin
function ZPH.Level(ply)
	if not IsValid(ply) then return 0 end
	if ply:IsSuperAdmin() then return 4 end
	local g = string.lower(ply:GetUserGroup() or "user")
	return C.Ranks[g] or (ply:IsAdmin() and 3 or 0)
end

-- true, якщо хоч один із переданих ніків прихований у Forbes (Cfg.ForbesHidden)
function ZPH.ForbesHidden(...)
	for _, name in ipairs({ ... }) do
		local clean = string.lower(string.Trim(tostring(name)))
		for _, hidden in ipairs(C.ForbesHidden or {}) do
			if clean == string.lower(string.Trim(hidden)) then return true end
		end
	end
	return false
end

-- Звідки реально качати картинку за посиланням.
-- cdn.discordapp.com відбиває запити GMod (403 від Cloudflare на user-agent "Valve/Steam HTTP Client"),
-- а media.discordapp.net з тим самим підписом (ex/is/hm) віддає її і ще й зменшує до 256x256
-- (оригінал часто важить 2+ МБ). Інші посилання не змінюються.
function ZPH.ImageFetchURL(url)
	if not isstring(url) then return url end
	local host, rest = string.match(url, "^[hH][tT][tT][pP][sS]?://([^/%?#]+)(/[^#]*)")
	if not host then return url end
	host = string.lower(host)
	if host ~= "cdn.discordapp.com" and host ~= "media.discordapp.net" then return url end
	local path, query = string.match(rest, "^([^%?]*)%??(.*)$")
	if string.sub(path, 1, 13) ~= "/attachments/" then return url end
	local keep = {}
	for pair in string.gmatch(query or "", "[^&]+") do
		local k = string.match(pair, "^([^=]*)")
		if k ~= "" and k ~= "format" and k ~= "width" and k ~= "height" and k ~= "quality" then keep[#keep + 1] = pair end
	end
	keep[#keep + 1] = "format=png"
	keep[#keep + 1] = "width=256"
	keep[#keep + 1] = "height=256"
	return "https://media.discordapp.net" .. path .. "?" .. table.concat(keep, "&")
end

-- ===== Великі суми (більше 2 147 483 647) =====
-- %d і NWInt у GMod 32-бітні, тому гроші пишемо через %.0f і шлемо рядком.
function ZPH.BigInt(v)
	return string.format("%.0f", math.floor(tonumber(v) or 0))
end

function ZPH.SetNetMoney(ply, key, v)
	if not IsValid(ply) then return end
	v = math.max(0, math.floor(tonumber(v) or 0))
	ply:SetNWString(key .. "_S", ZPH.BigInt(v))
	ply:SetNWInt(key, math.min(v, 2147483647))
end

function ZPH.GetNetMoney(ply, key)
	if not IsValid(ply) then return 0 end
	return tonumber(ply:GetNWString(key .. "_S", "")) or ply:GetNWInt(key, 0)
end

function ZPH.RankName(lvl)
	return C.RankNames[lvl] or C.RankNames[0]
end

function ZPH.Fmt(n)
	n = math.floor(tonumber(n) or 0)
	return (ZPH.Cfg.CurrencySymbol or "$") .. string.Comma(n)
end

-- Крипто: units -> "1,234.5678" (1 монета = 10 000 units, зайві нулі в дробовій частині відкидаються)
function ZPH.FmtCoins(units)
	units = math.floor(tonumber(units) or 0)
	local whole = math.floor(math.abs(units) / 10000)
	local frac = math.abs(units) % 10000
	local text = string.Comma(whole)
	if frac > 0 then text = text .. "." .. string.gsub(string.format("%04d", frac), "0+$", "") end
	return (units < 0 and "-" or "") .. text
end

-- Курс монети: великі з 2 знаками, копійчані монети з 3 значущими цифрами ($0.0000213)
function ZPH.FmtPrice(p)
	p = tonumber(p) or 0
	if p <= 0 then return "$0" end
	if p >= 1 then
		local cents = math.floor(p * 100 + 0.5)
		return "$" .. string.Comma(math.floor(cents / 100)) .. "." .. string.format("%02d", cents % 100)
	end
	local digits = math.Clamp(math.ceil(-math.log10(p)) + 2, 2, 12)
	return "$" .. string.format("%." .. digits .. "f", p)
end

function ZPH.Today()
	return tonumber(os.date("%Y%m%d"))
end

function ZPH.Week()
	-- Use the date of this week's Monday as a stable reset key across New Year.
	local t = os.date("*t")
	t.day = t.day - ((t.wday + 5) % 7)
	t.hour, t.min, t.sec = 0, 0, 0
	return tonumber(os.date("%Y%m%d", os.time(t))) or 0
end

function ZPH.SecondsToReset()
	local t = os.date("*t")
	return 86400 - (t.hour * 3600 + t.min * 60 + t.sec)
end

function ZPH.SecondsToWeekReset()
	local t = os.date("*t")
	local days = (9 - t.wday) % 7
	if days == 0 then days = 7 end
	local secondsToMidnight = 86400 - (t.hour * 3600 + t.min * 60 + t.sec)
	return secondsToMidnight + (days - 1) * 86400
end

function ZPH.WeaponMatch(want, got)
	if not want or want == "" then return true end
	if not got then return false end
	want = string.lower(want)
	got = string.lower(got)
	if want == got then return true end
	local al = C.WeaponAlias[want]
	if al then
		for _, a in ipairs(al) do
			if a == got then return true end
		end
	end
	return false
end

-- Цілі квестів
ZPH.Goals = {
	playtime = { name = "Time on server", time = true },
	survive = { name = "Survive without dying", time = true },
	kill = { name = "Kill players", weapon = true },
	killnpc = { name = "Kills NPC", weapon = true },
	spend = { name = "Spend money", money = true },
	earn = { name = "Earn money", money = true },
}
ZPH.GoalOrder = { "playtime", "survive", "kill", "killnpc", "spend", "earn" }

ZPH.ShopKinds = { hp = true, armor = true, ammo = true, weapon = true, entity = true, prop = true, npc = true, vehicle = true, noclip = true }

-- Remaster: технічні назви ("prop_glados_core_crush", "models/props_c17/door01_left.mdl") показуємо по-людськи.
-- Лише для показу: у базі й у запитах лишається справжня назва. Назви з пробілами вже написані людиною, їх не чіпаємо.
local NICE_PREFIX = { "prop_physics_", "prop_", "weapon_", "item_", "sent_", "npc_", "ent_", "gmod_" }
local niceCache = {}
function ZPH.NiceName(name)
	name = tostring(name or "")
	local hit = niceCache[name]
	if hit then return hit end
	local out = name
	if name ~= "" and not string.find(name, " ", 1, true) and (string.find(name, "_", 1, true) or string.find(name, "/", 1, true)) then
		local s = string.match(name, "([^/\\]+)$") or name
		s = string.gsub(s, "%.mdl$", "")
		for _, p in ipairs(NICE_PREFIX) do
			if string.sub(s, 1, #p) == p and #s > #p then s = string.sub(s, #p + 1) break end
		end
		s = string.gsub(s, "_+", " ")
		s = string.gsub(s, "(%a)(%d)", "%1 %2")
		s = string.gsub(s, "(%a)(%w*)", function(a, b) return string.upper(a) .. b end)
		s = string.Trim(s)
		if s ~= "" then out = s end
	end
	niceCache[name] = out
	return out
end

