-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/36c-imprimantes-ecran.lua























KAVEN.ImprimantesEcran = KAVEN.ImprimantesEcran or {}
local IE = KAVEN.ImprimantesEcran



IE.Distance = 22500

local function aLaMain(orig)
	return function(self, ent, ...)
		local d = orig(self, ent, ...)
		if IsValid(d) then d:SetPaintedManually(true) end
		return d
	end
end


function IE.Poser()
	local O = OnePrint
	if not (istable(O) and isfunction(O.Create3DUI)) then return false end
	if O.Create3DUI ~= IE.Enveloppe then
		IE.Origine = O.Create3DUI
		IE.Enveloppe = aLaMain(IE.Origine)
		O.Create3DUI = IE.Enveloppe
	end
	for _, e in ipairs(ents.FindByClass("oneprint")) do
		if IsValid(e.dPrinter) then e.dPrinter:SetPaintedManually(true) end
	end
	return true
end


hook.Add("OnePrint_OnLoaded", "kaven_imprimantes_ecran", function() IE.Poser() end)
hook.Add("InitPostEntity", "kaven_imprimantes_ecran", function() IE.Poser() end)

timer.Create("kaven_imprimantes_ecran", 2, 0, function()
	if OnePrint and OnePrint.Create3DUI ~= IE.Enveloppe then IE.Poser() end
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	local pos = lp:GetPos()
	for _, e in ipairs(ents.FindByClass("oneprint")) do
		if IsValid(e.dPrinter) and (e:IsDormant() or pos:DistToSqr(e:GetPos()) > IE.Distance) then
			e.dPrinter:Remove()
			e.dPrinter = nil
		end
	end
end)

