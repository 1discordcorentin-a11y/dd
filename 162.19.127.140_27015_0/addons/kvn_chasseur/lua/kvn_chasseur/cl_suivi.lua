-- oink.industries
-- lua source: addons/kvn_chasseur/lua/kvn_chasseur/cl_suivi.lua











if SERVER then return end

KvnChasseur = KvnChasseur or {}
local K = KvnChasseur
K.Suivi = K.Suivi or {}
local S = K.Suivi

local PROCHE = 64 * 64
local MEME_ENDROIT = 400 * 400

local function destinationActuelle()
	local E = KvnTel and KvnTel.Etat
	local d = istable(E) and E.dest or nil
	if istable(d) and isvector(d.pos) then return d end
	return nil
end

local function estLaNotre()
	local d = destinationActuelle()
	return d ~= nil and S.pos ~= nil and d.pos:DistToSqr(S.pos) < PROCHE
end

local function poser(nom, pos)
	local T = KvnTel
	if not (T and isfunction(T.Destination)) then return end

	local d = destinationActuelle()
	if d and d.pos:DistToSqr(pos) < PROCHE then return end
	local ok, err = pcall(T.Destination, nom, pos)
	if not ok then ErrorNoHalt("[Kaven Chasseur] GPS du téléphone : " .. tostring(err) .. "\n") end
end


function S.Arreter()
	if S.pos and estLaNotre() and KvnTel and isfunction(KvnTel.ArreterDestination) then
		local ok, err = pcall(KvnTel.ArreterDestination)
		if not ok then ErrorNoHalt("[Kaven Chasseur] GPS du téléphone : " .. tostring(err) .. "\n") end
	end
	S.id, S.cle, S.pos = nil, nil, nil
end


function S.Maj(t)
	local id = tonumber(t.id)
	if not id then return end
	if t.ferme ~= nil then
		if S.id == nil or S.id == id then S.Arreter() end
		return
	end
	local lieu = istable(t.lieu) and t.lieu or nil
	local x, y = lieu and tonumber(lieu.x), lieu and tonumber(lieu.y)
	if not (x and y) then return end
	local nom = (isstring(lieu.nom) and lieu.nom ~= "") and lieu.nom or "Ta cible"
	local cle = nom .. "|" .. tostring(lieu.detail or "")
	if S.id == id and S.cle == cle and S.pos and (S.pos.x - x) ^ 2 + (S.pos.y - y) ^ 2 < MEME_ENDROIT then return end
	local p = LocalPlayer()
	local pos = Vector(x, y, IsValid(p) and p:GetPos().z or 0)
	S.id, S.cle, S.pos = id, cle, pos

	poser((string.gsub(nom, "^%l", string.upper)), pos)
end


function S.Etat(t, ancien)
	if not S.id then return end
	if not t.chasseur or tonumber(t.suivi) ~= S.id then S.Arreter() end
end

