-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_garde.lua






local E = KvnEtoile
local vues = {}

local function envelopper(evenement, nom, f)
	return function(...)
		local r = { xpcall(f, debug.traceback, ...) }
		if not r[1] then
			local cle = evenement .. "/" .. nom
			if not vues[cle] then
				vues[cle] = true
				ErrorNoHalt("[KAVEN] Étoile, " .. cle .. " : " .. tostring(r[2]) .. "\n")
			end
			return
		end
		return unpack(r, 2)
	end
end

local function garder()
	for evenement, liste in pairs(hook.GetTable()) do
		for nom, f in pairs(liste) do
			if isstring(nom) and string.sub(nom, 1, 10) == "KvnEtoile_" and isfunction(f) and not E.Gardes[f] then
				local g = envelopper(evenement, nom, f)
				E.Gardes[g] = true
				hook.Add(evenement, nom, g)
			end
		end
	end
end

E.Gardes = E.Gardes or setmetatable({}, { __mode = "k" })
garder()

timer.Simple(5, garder)

