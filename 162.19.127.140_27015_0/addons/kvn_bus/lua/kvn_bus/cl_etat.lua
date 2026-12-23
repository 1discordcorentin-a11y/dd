-- oink.industries
-- lua source: addons/kvn_bus/lua/kvn_bus/cl_etat.lua








KvnBus.Moi = KvnBus.Moi or nil
local OP = { ETAT = 1, PORTES = 2, VALIDE = 3, FIN = 4, INDICE = 5, SERVICE = 10, ABANDON = 11, NOUVELLE = 12 }
KvnBus.OP = OP

net.Receive("kvn_bus", function()
	local op = net.ReadUInt(8)
	if op == OP.ETAT then
		local m = { service = net.ReadBool(), stats = {} }
		m.stats.tournees = net.ReadUInt(32)
		m.stats.arrets = net.ReadUInt(32)
		m.stats.distance = net.ReadDouble()
		m.stats.gains = net.ReadDouble()
		m.stats.alheure = net.ReadUInt(32)
		if net.ReadBool() then
			local t = { ligne = net.ReadUInt(8), terminus = net.ReadString(), arrets = {}, prevus = {} }
			local n = net.ReadUInt(8)
			for k = 1, n do t.arrets[k] = net.ReadUInt(8) end
			t.etape = net.ReadUInt(8)
			t.debut = net.ReadDouble()
			t.conseille = net.ReadUInt(16)
			t.gagne = net.ReadUInt(32)
			for k = 1, n + 1 do t.prevus[k] = net.ReadUInt(16) end
			t.etapeDebut = net.ReadDouble()
			local abs = net.ReadDouble()
			t.absentDepuis = abs > 0 and abs or nil

			m.tour = t
		end
		m.recu = RealTime()
		KvnBus.Moi = m
		hook.Run("KvnBus_Etat", m)
	elseif op == OP.PORTES then
		local ouvertes, duree = net.ReadBool(), net.ReadFloat()
		local t = KvnBus.Moi and KvnBus.Moi.tour
		if t then t.portes = ouvertes and { debut = CurTime(), duree = duree } or nil end
		hook.Run("KvnBus_Portes", ouvertes, duree)
	elseif op == OP.VALIDE then
		local etape, montant, nom = net.ReadUInt(8), net.ReadUInt(32), net.ReadString()
		local t = KvnBus.Moi and KvnBus.Moi.tour
		if t then t.portes = nil end
		hook.Run("KvnBus_Valide", etape, montant, nom)
	elseif op == OP.FIN then
		local r = { ligne = net.ReadUInt(8), arrets = net.ReadUInt(8), duree = net.ReadUInt(16), conseille = net.ReadUInt(16),
			alheure = net.ReadBool(), abime = net.ReadBool(), prime = net.ReadUInt(32), total = net.ReadUInt(32), recu = RealTime() }
		KvnBus.DerniereFin = r
		hook.Run("KvnBus_Fin", r)
	elseif op == OP.INDICE then
		local texte = net.ReadString()
		local H = KvnPolice and KvnPolice.Hud
		if H and H.Indice then H.Indice(texte, 3) end
	end
end)


function KvnBus.Demander(op, ecrire)
	net.Start("kvn_bus")
	net.WriteUInt(op, 8)
	if ecrire then ecrire() end
	net.SendToServer()
end


function KvnBus.EnService()
	local m = KvnBus.Moi
	return m ~= nil and m.service == true and KvnBus.EstChauffeur(LocalPlayer())
end


function KvnBus.Tour()
	local m = KvnBus.Moi
	return m and m.service and m.tour or nil
end


function KvnBus.MonBus()
	local p = LocalPlayer()
	if not IsValid(p) or not p:InVehicle() then return nil end
	local siege = p:GetVehicle()
	if not IsValid(siege) then return nil end
	local car = siege
	local parent = siege:GetParent()
	if IsValid(parent) and parent:IsVehicle() then car = parent end

	if not car:GetNW2Bool("kvn_bus", false) then return nil end
	return car
end


hook.Add("InitPostEntity", "KvnBus_Etat", function()
	timer.Simple(5, function()
		if KvnBus.EstChauffeur(LocalPlayer()) then KvnBus.Demander(OP.ETAT) end
	end)
end)

