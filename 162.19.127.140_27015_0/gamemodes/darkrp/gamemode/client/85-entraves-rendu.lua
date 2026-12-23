-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/85-entraves-rendu.lua














local NOM, EVT = "Cuffs DragRope", "PostDrawOpaqueRenderables"
local CLASSE = "weapon_handcuffed"

KAVEN = KAVEN or {}

KAVEN.EntravesRendu = KAVEN.EntravesRendu or {}
local E = KAVEN.EntravesRendu
E.liste = E.liste or {}

local function noter(ent)
	if IsValid(ent) and ent:GetClass() == CLASSE then E.liste[ent] = true end
end
hook.Add("OnEntityCreated", "kaven_entraves_liste", function(ent)


	if not IsValid(ent) or ent:EntIndex() <= 0 then return end

	timer.Simple(0, function() noter(ent) end)
end)
hook.Add("EntityRemoved", "kaven_entraves_liste", function(ent) E.liste[ent] = nil end)

local function envelopper()
	local h = hook.GetTable()[EVT]
	local original = h and h[NOM]
	if not isfunction(original) or original == E.Enveloppe then return end
	E.Original = original
	for _, ent in ipairs(ents.FindByClass(CLASSE)) do E.liste[ent] = true end

	local vraieFouille = ents.FindByClass
	local resultat = {}
	local function fouilleRapide(classe)
		if classe ~= CLASSE then return vraieFouille(classe) end
		local n = 0
		for ent in pairs(E.liste) do
			if IsValid(ent) then n = n + 1 resultat[n] = ent else E.liste[ent] = nil end
		end
		for i = n + 1, #resultat do resultat[i] = nil end
		return resultat
	end

	E.Enveloppe = function(depth, skybox)
		if depth or skybox or next(E.liste) == nil then return end
		ents.FindByClass = fouilleRapide
		local ok, err = pcall(E.Original, depth, skybox)
		ents.FindByClass = vraieFouille
		if not ok then ErrorNoHalt("[KAVEN] entraves (corde) : " .. tostring(err) .. "\n") end
	end
	hook.Add(EVT, NOM, E.Enveloppe)


	timer.Create("kaven_entraves_resync", 2, 0, function()
		for _, ent in ipairs(vraieFouille(CLASSE)) do E.liste[ent] = true end
	end)
end





local NOM_INVITE, EVT_INVITE = "Cuffs CuffedInteractPrompt", "HUDPaint"
local function envelopperInvite()
	local h = hook.GetTable()[EVT_INVITE]
	local original = h and h[NOM_INVITE]
	if not isfunction(original) or original == E.EnveloppeInvite then return end
	E.OriginalInvite = original
	local vraiTout = ents.GetAll
	local liste = {}
	local function toutRapide()
		local n = 0
		for ent in pairs(E.liste) do
			if IsValid(ent) then n = n + 1 liste[n] = ent end
		end
		for i = n + 1, #liste do liste[i] = nil end
		return liste
	end
	E.EnveloppeInvite = function(...)
		ents.GetAll = toutRapide
		local ok, err = pcall(E.OriginalInvite, ...)
		ents.GetAll = vraiTout
		if not ok then ErrorNoHalt("[KAVEN] entraves (invite) : " .. tostring(err) .. "\n") end
	end
	hook.Add(EVT_INVITE, NOM_INVITE, E.EnveloppeInvite)
end



envelopper()
envelopperInvite()
hook.Add("InitPostEntity", "kaven_entraves_rendu", function() envelopper() envelopperInvite() end)

