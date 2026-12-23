-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/37c-goto-vehicule.lua






if not (sam and sam.command and isfunction(sam.command.new)) then return end
KAVEN.GotoVehicule = KAVEN.GotoVehicule or {}
local GV = KAVEN.GotoVehicule

if SERVER then
	local CMIN, CMAX = Vector(-16, -16, 0), Vector(16, 16, 72)

	local function estVehicule(e)
		local V = KAVEN.Vehicules
		if V and isfunction(V.EstVehicule) then return V.EstVehicule(e) end
		return IsValid(e) and e:IsVehicle() and e:GetClass() ~= "prop_vehicle_prisoner_pod"
	end

	local function racine(e)
		local V = KAVEN.Vehicules
		if V and isfunction(V.Racine) then return V.Racine(e) end
		return e
	end


	function GV.De(p)
		local t, vus = {}, {}
		local function ajouter(v)
			v = racine(v)
			if IsValid(v) and not vus[v] and estVehicule(v) then vus[v] = true t[#t + 1] = v end
		end
		if p:InVehicle() then ajouter(p:GetVehicle()) end
		local reg = istable(p.RCD) and p.RCD["vehicleSpawned"]
		if istable(reg) then for _, v in pairs(reg) do ajouter(v) end end
		for _, v in ipairs(ents.GetAll()) do
			if IsValid(v) and (v.RCDOwner == p or v.KvnEntPatron == p
				or (v.CPPIGetOwner and estVehicule(v) and v:CPPIGetOwner() == p)) then ajouter(v) end
		end
		local pos = p:GetPos()
		table.sort(t, function(a, b) return a:GetPos():DistToSqr(pos) > b:GetPos():DistToSqr(pos) end)
		return t
	end

	function GV.Nom(v)
		local n = (istable(v.VehicleTable) and v.VehicleTable.Name) or v.VehicleName or v:GetClass()
		return (string.gsub(tostring(n), "[{}]", ""))
	end

	local function libre(pos, ply)
		local tr = util.TraceHull({ start = pos, endpos = pos, mins = CMIN, maxs = CMAX, mask = MASK_PLAYERSOLID, filter = ply })
		return not tr.Hit
	end



	function GV.Place(veh, ply)
		local c, mi, ma = veh:WorldSpaceCenter(), veh:OBBMins(), veh:OBBMaxs()
		local r = math.max(ma.x - mi.x, ma.y - mi.y) * 0.5
		for _, d in ipairs({ r * 0.6 + 24, r + 24, r + 72 }) do
			for a = 0, 330, 30 do
				local h = c + Vector(math.cos(math.rad(a)) * d, math.sin(math.rad(a)) * d, 0)
				if not util.TraceLine({ start = c, endpos = h, mask = MASK_PLAYERSOLID, filter = { veh, ply } }).Hit then
					local s = util.TraceLine({ start = h, endpos = h - Vector(0, 0, 400),
						mask = bit.bor(MASK_PLAYERSOLID, MASK_WATER), filter = { veh, ply } })
					if s.Hit and libre(s.HitPos + Vector(0, 0, 2), ply) then return s.HitPos + Vector(0, 0, 2) end
				end
			end
		end
		local toit = veh:LocalToWorld(Vector((mi.x + ma.x) * 0.5, (mi.y + ma.y) * 0.5, ma.z + 4))
		if libre(toit, ply) then return toit end
	end
end

sam.command.new("gotovehicle")
	:SetCategory("Teleport")
	:Aliases("gotovehicule")
	:DisallowConsole()
	:SetPermission("gotovehicle", "helper")
	:AddArg("player", { single_target = true, allow_higher_target = true })
	:AddArg("number", { hint = "numéro", optional = true, default = 1, min = 1, max = 20, round = true })
	:Help("Va à côté d'un véhicule du joueur. Plusieurs : le numéro choisit (1 = le plus loin de lui).")
	:OnExecute(function(ply, targets, numero)
		if ply:sam_get_exclusive(ply) then return ply:sam_send_message(ply:sam_get_exclusive(ply)) end
		local cible = targets[1]
		local liste = GV.De(cible)
		if #liste == 0 then return ply:sam_send_message("{T} n'a aucun véhicule sorti.", { T = targets }) end
		numero = math.Clamp(math.floor(tonumber(numero) or 1), 1, #liste)
		if #liste > 1 then
			local l = {}
			for i, v in ipairs(liste) do
				l[i] = i .. ". " .. GV.Nom(v) .. " (" .. math.Round(v:GetPos():Distance(cible:GetPos()) * 0.01905) .. " m)"
			end
			ply:sam_send_message("Véhicules de {T} : " .. table.concat(l, " · ") .. ". Tu vas au n° " .. numero .. ".",
				{ T = targets })
		end
		local veh = liste[numero]
		if not ply:Alive() then ply:Spawn() end
		ply:ExitVehicle()
		local pos = GV.Place(veh, ply)
		if not pos then return ply:sam_send_message("Aucune place libre à côté de ce véhicule : rejoins-le en noclip.") end
		ply.sam_tele_pos, ply.sam_tele_ang = ply:GetPos(), ply:EyeAngles()
		ply:SetVelocity(-ply:GetVelocity())
		ply:SetPos(pos)
		ply:SetEyeAngles((veh:WorldSpaceCenter() - ply:EyePos()):Angle())
		sam.player.send_message(nil, "{A} s'est téléporté au véhicule de {T}.", { A = ply, T = targets })
	end)
:End()

