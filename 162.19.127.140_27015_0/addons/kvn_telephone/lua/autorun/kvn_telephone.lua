-- oink.industries
-- lua source: addons/kvn_telephone/lua/autorun/kvn_telephone.lua



KvnTel = KvnTel or {}
KvnTel.Version = "1.2.0"

local D = "kvn_tel/"
local PARTAGES = { "sh_config.lua", "sh_lieux.lua" }
local SERVEUR = { "sv_donnees.lua", "sv_telephone.lua", "sv_appels.lua" }


local CLIENT = { "cl_web.lua", "cl_fond.lua", "textures", "cl_modele.lua", "cl_mains.lua", "cl_notif.lua", "cl_telephone.lua", "cl_appels.lua" }
local ANCIEN_CHARGEUR = "cl_textures.lua"

local function estMorceau(f)
	return string.match(f, "^cl_web_%d+%.lua$") ~= nil or string.match(f, "^cl_carte_%d+%.lua$") ~= nil
		or string.match(f, "^cl_textures_%d+%.lua$") ~= nil
end

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end

	for _, f in ipairs(file.Find(D .. "cl_*.lua", "LUA")) do AddCSLuaFile(D .. f) end
end





local function chargerTextures()
	local morceaux = {}
	for _, f in ipairs(file.Find(D .. "cl_textures_*.lua", "LUA")) do
		local n = tonumber(string.match(f, "^cl_textures_(%d+)%.lua$"))
		if n then morceaux[#morceaux + 1] = { n = n, f = f } end
	end
	table.sort(morceaux, function(a, b) return a.n < b.n end)
	KvnTel.TexturesParts, KvnTel.TexturesAttendues = {}, nil
	for _, m in ipairs(morceaux) do include(D .. m.f) end
	local attendues, parts = KvnTel.TexturesAttendues, KvnTel.TexturesParts or {}
	KvnTel.TexturesParts = nil
	KvnTel.Textures, KvnTel.TexturesEtat = {}, {}
	if not attendues then

		if file.Exists(D .. ANCIEN_CHARGEUR, "LUA") then
			include(D .. ANCIEN_CHARGEUR)
		else
			ErrorNoHalt("[Kaven Téléphone] textures introuvables (" .. #morceaux .. " morceau(x) cl_textures_N.lua, aucun avec la liste des textures). Le téléphone s'affiche sans elles.\n")
		end
		KvnTel.TexturesMorceaux = nil
		return
	end
	KvnTel.TexturesMorceaux = nil
	local manque = {}
	for nom, a in SortedPairs(attendues) do
		local p, recues = parts[nom] or {}, 0
		for i = 1, a.parts do
			if isstring(p[i]) then recues = recues + 1 end
		end
		local s = recues == a.parts and table.concat(p, "", 1, a.parts) or nil
		local ok = s ~= nil and #s == a.taille and tostring(util.CRC(s)) == tostring(a.crc)
		if ok then KvnTel.Textures[nom] = s else manque[#manque + 1] = nom .. " (" .. recues .. "/" .. a.parts .. ")" end
		KvnTel.TexturesEtat[nom] = { ok = ok, recues = recues, parts = a.parts }
	end
	if #manque > 0 then
		ErrorNoHalt("[Kaven Téléphone] textures incomplètes : " .. table.concat(manque, ", ") .. ". Le téléphone s'affiche sans elles (détail : kvn_tel_diag).\n")
	end
end

for _, f in ipairs(PARTAGES) do include(D .. f) end

if SERVER then
	for _, f in ipairs(SERVEUR) do include(D .. f) end
else

	local faits = { [ANCIEN_CHARGEUR] = true }
	for _, f in ipairs(CLIENT) do
		if f == "textures" then
			chargerTextures()
		elseif file.Exists(D .. f, "LUA") then
			include(D .. f)
		end
		faits[f] = true
	end

	local autres = file.Find(D .. "cl_*.lua", "LUA")
	table.sort(autres)
	for _, f in ipairs(autres) do
		if not faits[f] and not estMorceau(f) then include(D .. f) end
	end
end




if SERVER then
	concommand.Add("kvn_tel_diag", function(ply)
		if IsValid(ply) and not ply:IsSuperAdmin() then return end
		local function dire(t) if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, t) else print(t) end end
		dire("[Kaven Téléphone] version " .. KvnTel.Version .. " : fichiers envoyés aux joueurs")
		local liste = { "autorun/kvn_telephone.lua", "weapons/kvn_telephone.lua" }
		for _, f in ipairs(file.Find(D .. "sh_*.lua", "LUA")) do liste[#liste + 1] = D .. f end
		local cl = file.Find(D .. "cl_*.lua", "LUA")
		table.sort(cl)
		for _, f in ipairs(cl) do liste[#liste + 1] = D .. f end
		for _, chemin in ipairs(liste) do
			local s = file.Read(chemin, "LUA")
			local c = s and util.Compress(s .. "\0")
			local n = c and #c or 0
			local note = not s and "  ILLISIBLE" or (n >= 65536 and "  REFUSÉ (64 Ko au plus)" or (n >= 48000 and "  trop près de la limite" or ""))
			dire(string.format("  %-28s %7d octets, %6d compressés%s", chemin, s and #s or 0, n, note))
		end
	end)
else
	concommand.Add("kvn_tel_diag", function()
		local function dire(t) MsgC(Color(34, 201, 190), "[Kaven Téléphone] ", Color(230, 240, 238), t .. "\n") end
		dire("version " .. KvnTel.Version)
		local recus, taille = {}, 0
		for i, t in SortedPairs(KvnTel.Web or {}) do
			recus[#recus + 1] = tostring(i)
			taille = taille + #t
		end
		dire("page : morceaux " .. (#recus > 0 and table.concat(recus, ", ") or "aucun") .. " sur " .. tostring(KvnTel.WebAttendus or "?") .. " (" .. taille .. " octets)")
		local etat = KvnTel.TexturesEtat or {}
		if next(etat) == nil then dire("textures : " .. table.Count(KvnTel.Textures or {}) .. " chargée(s), sans liste de contrôle (ancien format)") end
		for nom, e in SortedPairs(etat) do
			dire("texture " .. nom .. " : " .. (e.ok and "bonne" or ("ABSENTE (" .. e.recues .. " part(s) reçue(s) sur " .. e.parts .. ")")))
		end
		dire("plan du GPS : " .. #(KvnTel.CarteParts or {}) .. " morceau(x)")
		local f = file.Find(D .. "cl_*.lua", "LUA")
		table.sort(f)
		dire(#f .. " fichiers reçus dans kvn_tel/ : " .. table.concat(f, " "))
	end)
end

MsgC(Color(34, 201, 190), "[Kaven Téléphone] ", Color(230, 240, 238), "version " .. KvnTel.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")

