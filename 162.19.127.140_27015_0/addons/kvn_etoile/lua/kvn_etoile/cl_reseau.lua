-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_reseau.lua



local E = KvnEtoile

E.SurMoment = E.SurMoment or {}
E.SurEtat = E.SurEtat or {}

local function lire()
	local n = net.ReadUInt(16)
	local brut = n > 0 and net.ReadData(n) or ""
	local json = util.Decompress(brut) or "{}"
	return util.JSONToTable(json) or {}
end

net.Receive("kvn_etoile_etat", function()
	local ancien = E.Etat
	local nouveau = lire()

	E.Etat = table.Merge(E.EtatVide(), nouveau)
	E.Etat.equipe = nouveau.equipe or {}
	for nom, f in pairs(E.SurEtat) do
		local ok, err = pcall(f, E.Etat, ancien)
		if not ok then ErrorNoHalt("[KAVEN] Étoile, état " .. nom .. " : " .. tostring(err) .. "\n") end
	end
end)

net.Receive("kvn_etoile_moment", function()
	local quoi = net.ReadString()
	local t = lire()
	local f = E.SurMoment[quoi]
	if f then
		local ok, err = pcall(f, t)
		if not ok then ErrorNoHalt("[KAVEN] Étoile, moment " .. quoi .. " : " .. tostring(err) .. "\n") end
	end
	hook.Run("KvnEtoile_Moment", quoi, t)
end)


function E.Action(nom, t)
	local json = util.TableToJSON(t or {}) or "{}"
	net.Start("kvn_etoile_action")
	net.WriteString(nom)
	net.WriteUInt(#json, 12)
	net.WriteData(json, #json)
	net.SendToServer()
end


function E.MonRole()
	local moi = LocalPlayer()
	if not IsValid(moi) then return nil end
	if E.Equipier(moi) then return "braqueur" end

	if E.EstPolicier(moi) then return (not E.PresDuCasse or E.PresDuCasse(moi:GetPos())) and "police" or nil end
	return nil
end

