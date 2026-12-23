-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/23c-svmod-fiches.lua





















KAVEN = KAVEN or {}
KAVEN.SVModFiches = KAVEN.SVModFiches or {}
local K = KAVEN.SVModFiches

K.ReponseMax = 4 * 1048576
K.FicheMax = 65536
K.ProfondeurMax = 12
K.Bornes = { Count = 256, Width = 512, Height = 512, Size = 4096 }


function K.MesurerProfondeur(s)
	local p, max, chaine, i, n = 0, 0, false, 1, #s
	while i <= n do
		local c = string.byte(s, i)
		if chaine then
			if c == 92 then i = i + 1 elseif c == 34 then chaine = false end
		elseif c == 34 then chaine = true
		elseif c == 123 or c == 91 then p = p + 1 if p > max then max = p end
		elseif c == 125 or c == 93 then p = p - 1 end
		i = i + 1
	end
	return max
end


function K.LireFiche(texte)
	if not isstring(texte) or texte == "" or #texte > K.FicheMax then return nil end
	if K.MesurerProfondeur(texte) > K.ProfondeurMax then return nil end
	local t = util.JSONToTable(texte)
	if not istable(t) or not istable(t.Parts) then return nil end
	return t
end


function K.NettoyerReponse(corps)
	if not isstring(corps) or #corps > K.ReponseMax or K.MesurerProfondeur(corps) > K.ProfondeurMax then return "[]" end
	local liste = util.JSONToTable(corps)
	if not istable(liste) then return "[]" end
	local gardees = {}
	for _, v in pairs(liste) do
		if istable(v) and isstring(v.model) and #v.model <= 200 and string.match(v.model, "^[%w_%-%./]+$")
			and not string.find(v.model, "..", 1, true) and K.LireFiche(v.json) then
			gardees[#gardees + 1] = { model = v.model, json = v.json }
		end
	end
	return util.TableToJSON(gardees)
end


function K.Borner(t, niveau)
	niveau = niveau or 0
	if not istable(t) or niveau > K.ProfondeurMax + 2 then return end
	for cle, v in pairs(t) do
		local max = K.Bornes[cle]
		if max and isnumber(v) then
			if v ~= v then t[cle] = 0 elseif v > max then t[cle] = max elseif v < -max then t[cle] = -max end
		elseif istable(v) then
			K.Borner(v, niveau + 1)
		end
	end
end

local function cheminFiche(chemin)
	return isstring(chemin) and string.sub(chemin, 1, 6) == "svmod/" and string.sub(chemin, -4) == ".txt"
		and string.find(chemin, "/client_", 1, true) == nil and string.find(chemin, "/server_", 1, true) == nil
end

function K.Brancher()
	local S = SVMOD
	if not (istable(S) and isfunction(S.Data_Update) and isfunction(S.Data_Load) and isfunction(S.GetData)) then return false end
	if S.KavenFiches then return true end
	S.KavenFiches = true


	K.Update = S.Data_Update
	S.Data_Update = function(self, ...)
		local http = HTTP
		HTTP = function(req)
			if istable(req) and isstring(req.url) and string.find(req.url, "api.svmod.com", 1, true) and isfunction(req.success) then
				local succes = req.success
				req.success = function(code, corps, ...)
					if code == 200 then corps = K.NettoyerReponse(corps) end
					return succes(code, corps, ...)
				end
			end
			return http(req)
		end
		local ok, err = pcall(K.Update, self, ...)
		HTTP = http
		if not ok then ErrorNoHalt("[KAVEN] SVMod, mise a jour des fiches : " .. tostring(err) .. "\n") end
	end


	K.Load = S.Data_Load
	S.Data_Load = function(self, ...)
		local existe = file.Exists
		file.Exists = function(chemin, lieu)
			if lieu == "DATA" and cheminFiche(chemin) and existe(chemin, lieu) then
				return K.LireFiche(file.Read(chemin, "DATA")) ~= nil
			end
			return existe(chemin, lieu)
		end
		local ok, err = pcall(K.Load, self, ...)
		file.Exists = existe
		if istable(self.Data) then
			for _, fiche in pairs(self.Data) do K.Borner(fiche) end
		end
		if not ok then ErrorNoHalt("[KAVEN] SVMod, lecture des fiches : " .. tostring(err) .. "\n") end
	end

	K.GetData = S.GetData
	S.GetData = function(self, modele, ...)
		if not isstring(modele) then return nil end
		return K.GetData(self, modele, ...)
	end
	return true
end


K.Brancher()
hook.Add("Initialize", "kaven_svmod_fiches", function() K.Brancher() end)

