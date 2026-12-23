-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/55b-keypads-soudes.lua











KAVEN.KeypadsSoudes = KAVEN.KeypadsSoudes or {}
local KS = KAVEN.KeypadsSoudes

KS.Outils = { keypad_willox = true, keypad_willox_wire = true }

if SERVER then

	local function souder(outil)
		if not istable(outil) or outil.KavenSoude then return false end
		outil.KavenSoude = true
		local lire = outil.GetClientNumber
		outil.GetClientNumber = function(self, cle, ...)
			if cle == "weld" then return 1 end
			return lire(self, cle, ...)
		end
		return true
	end
	KS.Souder = souder





	KS.Portee = 200
	local function surLeMur(outil, tr)
		local ply = outil.GetOwner and outil:GetOwner()
		if not (IsValid(ply) and istable(tr) and tr.HitPos) then return tr end
		local oeil = ply:GetShootPos()
		local r = util.TraceLine({ start = oeil, endpos = oeil + ply:GetAimVector() * KS.Portee, filter = ply,
			mask = bit.bor(MASK_SOLID, CONTENTS_PLAYERCLIP) })
		if not r.HitWorld or r.StartSolid or math.abs(r.HitNormal.z) > 0.3 then return tr end
		if r.HitPos:DistToSqr(oeil) + 16 >= tr.HitPos:DistToSqr(oeil) then return tr end
		return r
	end
	KS.SurLeMur = surLeMur

	local function poserSurLeMur(outil)
		if not istable(outil) or outil.KavenMur or not isfunction(outil.LeftClick) then return end
		outil.KavenMur = true
		local clic = outil.LeftClick
		outil.LeftClick = function(self, tr, ...) return clic(self, surLeMur(self, tr), ...) end
	end



	function KS.Poser()
		local SW = weapons.GetStored("gmod_tool")
		local n = 0
		for mode in pairs(KS.Outils) do
			local outil = SW and istable(SW.Tool) and SW.Tool[mode]
			if outil then
				souder(outil)
				poserSurLeMur(outil)
				n = n + 1
			end
		end
		for _, w in ipairs(ents.FindByClass("gmod_tool")) do
			if istable(w.Tool) then
				for mode in pairs(KS.Outils) do
					souder(w.Tool[mode])

					if istable(w.Tool[mode]) and rawget(w.Tool[mode], "LeftClick") then poserSurLeMur(w.Tool[mode]) end
				end
			end
		end
		return n
	end
	hook.Add("InitPostEntity", "kaven_keypads_soudes", function() KS.Poser() end)
	hook.Add("OnReloaded", "kaven_keypads_soudes", function() KS.Poser() end)
end

if CLIENT then
	local function recocher(nom)
		local cv = GetConVar(nom)
		if cv and cv:GetString() ~= "1" then RunConsoleCommand(nom, "1") end
	end
	for mode in pairs(KS.Outils) do
		local nom = mode .. "_weld"
		cvars.AddChangeCallback(nom, function() timer.Simple(0, function() recocher(nom) end) end, "kaven_keypads_soudes")
	end
	hook.Add("InitPostEntity", "kaven_keypads_soudes", function()
		for mode in pairs(KS.Outils) do recocher(mode .. "_weld") end
	end)
end

