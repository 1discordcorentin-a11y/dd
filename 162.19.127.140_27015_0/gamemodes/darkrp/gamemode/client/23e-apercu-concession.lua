-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/23e-apercu-concession.lua













local A = KAVEN.ApercuConcession or {}
KAVEN.ApercuConcession = A

local function classeDe(vehc, options)
	local info = (isentity(vehc) or ispanel(vehc)) and vehc.RCDInfo
	if istable(info) and isstring(info.class) then return info.class end
	local liste = RCD and RCD.ClientTable and RCD.ClientTable["vehiclesTable"]
	if istable(liste) and istable(options) then
		for _, w in pairs(liste) do
			if istable(w) and w.options == options and isstring(w.class) then return w.class end
		end
	end
	return nil
end


function A.Habiller(vehc, options)
	local VP = KAVEN.VoituresPolice
	if not (VP and VP.Liste) then return end
	local v = VP.Liste[classeDe(vehc, options) or ""]
	if not (istable(v) and istable(v.sousmateriaux)) then return end
	local e = ispanel(vehc) and vehc.Entity or vehc
	if not IsValid(e) then return end
	for i, m in ipairs(e:GetMaterials() or {}) do
		local nom = string.match(string.lower(m), "([^/\\]+)$")
		if nom and v.sousmateriaux[nom] then e:SetSubMaterial(i - 1, v.sousmateriaux[nom]) end
	end
end


A.Enveloppe = A.Enveloppe or function(vehc, options, ...)
	local r = A.Origine and A.Origine(vehc, options, ...)
	local ok, err = pcall(A.Habiller, vehc, options)
	if not ok then ErrorNoHalt("[KAVEN] apercu du concessionnaire : " .. tostring(err) .. "\n") end
	return r
end

local function poser()
	if not (istable(RCD) and isfunction(RCD.SetVehicleParams)) then return false end
	if RCD.SetVehicleParams ~= A.Enveloppe then
		A.Origine = RCD.SetVehicleParams
		RCD.SetVehicleParams = A.Enveloppe
	end
	return true
end
if not poser() then
	hook.Add("InitPostEntity", "kaven_apercu_concession", function()
		if not poser() then timer.Simple(10, poser) end
	end)
end

