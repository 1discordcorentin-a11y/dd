-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/50b-voix-proximite.lua

























KAVEN.Voix = KAVEN.Voix or {}
local V = KAVEN.Voix

V.Debut = 550
V.Marge = 100
V.Garde = 3













V.NW_MODE = "kvn_voix_mode"
V.CHUCHOTER, V.PARLER, V.CRIER = 1, 2, 3
V.Modes = {
	[1] = { cle = "chuchoter", nom = "Chuchoter", debut = 80, marge = 20,
		texte = "Tu chuchotes : seuls les joueurs collés à toi t'entendent." },
	[2] = { cle = "parler", nom = "Parler", debut = 275, marge = 50,
		texte = "Tu parles normalement : on t'entend à cinq mètres environ." },
	[3] = { cle = "crier", nom = "Crier", debut = 550, marge = 50,
		texte = "Tu cries : on t'entend jusqu'à une dizaine de mètres." },
}



function V.ModeDe(ply)
	if SERVER then return (V.Choix and V.Choix[ply]) or V.PARLER end
	local m = ply:GetNW2Int(V.NW_MODE, V.PARLER)
	return V.Modes[m] and m or V.PARLER
end


function V.Portee(ply)
	local m = V.Modes[V.ModeDe(ply)]
	if m and m.debut then return m.debut, m.marge end
	return V.Debut, V.Marge
end

local ECART = 20
local DESSUS = 30
local POITRINE = -24

local res = {}
local tr = { output = res, mask = MASK_SOLID_BRUSHONLY, collisiongroup = COLLISION_GROUP_WORLD }
local a2, b2 = Vector(), Vector()

V.Traces = 0

local function libre(a, b)
	V.Traces = V.Traces + 1
	tr.start, tr.endpos = a, b
	util.TraceLine(tr)
	return not res.HitWorld
end

local function decale(a, b, dx, dy, dz)
	a2:SetUnpacked(a.x + dx, a.y + dy, a.z + dz)
	b2:SetUnpacked(b.x + dx, b.y + dy, b.z + dz)
	return libre(a2, b2)
end



function V.Mur(oeilA, oeilB, filtre)
	tr.filter = filtre
	if libre(oeilA, oeilB) then return false end
	local tex = res.HitTexture
	if tex ~= "**studio**" and tex ~= "**displacement**" then return true end
	local dx, dy = oeilB.x - oeilA.x, oeilB.y - oeilA.y
	local l = math.sqrt(dx * dx + dy * dy)
	if l > 1 then
		local sx, sy = -dy / l * ECART, dx / l * ECART
		if decale(oeilA, oeilB, sx, sy, 0) or decale(oeilA, oeilB, -sx, -sy, 0) then return false end
	end
	if decale(oeilA, oeilB, 0, 0, DESSUS) or decale(oeilA, oeilB, 0, 0, POITRINE) then return false end
	return true
end


function V.LirePortee()
	local G = (GAMEMODE or GM) and (GAMEMODE or GM).Config
	if G and isnumber(G.voiceDistance) then V.Debut = G.voiceDistance end
end
V.LirePortee()
hook.Add("Initialize", "kaven_voix_proximite", function() V.LirePortee() end)

