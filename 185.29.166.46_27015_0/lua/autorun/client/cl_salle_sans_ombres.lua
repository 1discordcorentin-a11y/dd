-- oink.industries
-- lua source: lua/autorun/client/cl_salle_sans_ombres.lua
-- Coupe toutes les ombres dynamiques tant que le joueur est dans une salle de jeu de la carte V4, devant sa porte,
-- ou qu'un jeu lui est envoyé. Les remet en sortant. L'éclairage de la carte ne change pas.
local HOOK_ID = "ParadoxMRP:SalleSansOmbres"
local CHECK_DELAY = 0.25

-- Salles en coordonnées de la carte, avec 300 unités de marge sur les côtés pour couvrir le couloir devant la porte.
local MAPS = {
	rp_highland_marnalrp_v4 = {
		{Vector(10628, 13428, 80), Vector(11948, 15068, 400)},
		{Vector(-9548, -10796, 48), Vector(-7908, -9476, 368)},
	},
}

local TABLES = {
	ruleta_mesa = true, blackjack_mesa = true, poker_mesa = true, pool_mesa = true, ajedrez_mesa = true,
	lastcard_mesa = true, isla_mesa = true, magnate_mesa = true, traga_maquina = true, traga_clasica = true,
	traga_egipto = true, traga_navidad = true, traga_piratas = true, traga_zombies = true,
}

local rooms = MAPS[game.GetMap()] or {}
local received = {}
local disabled = false

-- Le joueur et sa vue : assis à un jeu, ou devant un écran de caméra, les deux ne sont pas au même endroit.
local function isNearRoom()
	local ply = LocalPlayer()
	local eye = EyePos()
	local pos = IsValid(ply) and ply:GetPos() or eye

	for _, room in ipairs(rooms) do
		if eye:WithinAABox(room[1], room[2]) or pos:WithinAABox(room[1], room[2]) then return true end
	end

	return false
end

local function refresh()
	local wanted = next(received) ~= nil or isNearRoom()
	if wanted == disabled then return end

	disabled = wanted
	render.SetShadowsDisabled(wanted)
end

-- Un jeu peut arriver de plus loin, vu par la porte ouverte : les ombres sont coupées avant sa première image.
hook.Add("NotifyShouldTransmit", HOOK_ID, function(ent, shouldTransmit)
	if not TABLES[ent:GetClass()] then return end

	received[ent] = shouldTransmit or nil
	refresh()
end)

hook.Add("OnEntityCreated", HOOK_ID, function(ent)
	if not TABLES[ent:GetClass()] or ent:IsDormant() then return end

	received[ent] = true
	refresh()
end)

-- Une resynchronisation complète annonce des retraits, mais les jeux restent là.
hook.Add("EntityRemoved", HOOK_ID, function(ent, fullUpdate)
	if fullUpdate then return end

	received[ent] = nil
end)

-- Répété à chaque image dans la salle : un autre script peut remettre les ombres.
hook.Add("PreRender", HOOK_ID, function()
	if disabled then
		render.SetShadowsDisabled(true)
	end
end)

timer.Create(HOOK_ID, CHECK_DELAY, 0, refresh)

