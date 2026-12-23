-- oink.industries
-- lua source: addons/kvn_bateaux/lua/kvn_bateaux/cl_menu.lua






local B = KvnBateaux


local function mesurer(ent)
	if not IsValid(ent) then return nil end
	local mn, mx = ent:GetRenderBounds()
	return math.max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z), (mn + mx) * 0.5
end

local function bateauChoisi()
	local choisi = RCD.ClientTable and RCD.ClientTable["vehicleSelected"]
	if istable(choisi) and B.EstBateau(choisi.class) then return choisi end
end



local function brancherCarrousel(pnl)
	if pnl.KvnBateaux then return end
	local poserCamera, viser = pnl.SetCamPos, pnl.SetLookAt
	pnl.SetCamPos = function(self, pos, ...)
		local choisi = bateauChoisi()
		if choisi and isvector(pos) then
			local taille, centre = mesurer(self.Vehicles and self.Vehicles[choisi.id])
			taille = taille or 300
			self.KvnTaille = Lerp(math.min(FrameTime() * 4, 1), self.KvnTaille or taille, taille)
			self.KvnCentreZ = centre and centre.z or 0
			local t = self.KvnTaille
			pos = Vector(200 + t * 1.1, pos.y, 60 + t * 0.3)
		else
			self.KvnTaille, self.KvnCentreZ = nil, nil
		end
		return poserCamera(self, pos, ...)
	end
	pnl.SetLookAt = function(self, pos, ...)
		if isvector(pos) and self.KvnCentreZ and bateauChoisi() then
			pos = pos + Vector(0, 0, self.KvnCentreZ)
		end
		return viser(self, pos, ...)
	end
	pnl.KvnBateaux = true
end


local function reglerVignette(bouton)
	if not (IsValid(bouton) and IsValid(bouton.vehicleModel)) then return end
	local vehicules = RCD.ClientTable and RCD.ClientTable["vehiclesTable"]
	local v = istable(vehicules) and vehicules[bouton.RCDUniqueId]
	if not (istable(v) and B.EstBateau(v.class)) then return end
	local modele = bouton.vehicleModel
	local taille, centre = mesurer(modele.Entity)
	if not taille then return end
	modele:SetCamPos(centre + Vector(taille, taille, taille * 0.5))
	modele:SetLookAt(centre)
end

function B.ReglerMenu()
	if not IsValid(RCDMainFrame) then return end
	for _, enfant in ipairs(RCDMainFrame:GetChildren()) do

		if istable(enfant.Vehicles) and isfunction(enfant.SetCamPos) then brancherCarrousel(enfant) end
	end
	for _, bouton in pairs(RCD.ClientTable["vehicleButtons"] or {}) do
		reglerVignette(bouton)
	end
end


local function brancherMenu()
	if B.MenuBranche or not (RCD and isfunction(RCD.ReloadVehiclesList)) then return end
	local recharger = RCD.ReloadVehiclesList
	RCD.ReloadVehiclesList = function(...)
		recharger(...)
		local ok, err = pcall(B.ReglerMenu)
		if not ok then ErrorNoHalt("[Kaven Bateaux] menu : " .. tostring(err) .. "\n") end
	end
	B.MenuBranche = true
end

brancherMenu()
hook.Add("Initialize", "kvn_bateaux_menu", brancherMenu)
timer.Simple(0, brancherMenu)

