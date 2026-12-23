-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/43c-vigne-pressoir.lua















KAVEN.VignePressoir = KAVEN.VignePressoir or {}
local VP = KAVEN.VignePressoir

VP.Portee = 9200

local pressoirs, prochaineListe = {}, 0


local function sertAuJoueur(moi)
	if not (IsValid(moi) and moi:Alive()) then return false end
	local W = Winemaking
	if W and isfunction(W.IsPlayerWorker) then return W:IsPlayerWorker(moi) == true end
	return true
end

hook.Add("Think", "kaven_vigne_pressoir", function()
	local t = RealTime()
	if t >= prochaineListe then
		prochaineListe = t + 0.5
		pressoirs = ents.FindByClass("wms_press")
	end
	if #pressoirs == 0 then return end
	local moi = LocalPlayer()
	local sert = sertAuJoueur(moi)
	local pos = sert and moi:GetPos()
	for i = 1, #pressoirs do
		local p = pressoirs[i]
		local r = IsValid(p) and p.dReceiver
		if IsValid(r) then
			if not r.KavenManuel then
				r.KavenManuel = true
				r:SetPaintedManually(true)
			end
			local voir = sert and not p:IsDormant() and pos:DistToSqr(p:GetPos()) <= VP.Portee
			if r:IsVisible() ~= voir then r:SetVisible(voir) end
		end
	end
end)

