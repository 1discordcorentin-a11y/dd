-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/cl_batiments.lua



















KvnGnTab = KvnGnTab or {}
KvnGnTab.Bat = KvnGnTab.Bat or {}
local Bat = KvnGnTab.Bat
Bat.Index = Bat.Index or {}
Bat.Par = Bat.Par or {}

local NET = "kvn_gnt_bat"
local DOSSIER = "kvn_gn_tablette/bat"
local OPAQUE, TRANCHE, VERRE, PORTE, TERRAIN, ARETE, ARETE_TRANCHE = 0, 1, 2, 3, 4, 5, 6
local TOUJOURS = 255
local BUDGET = 0.002
local ATTENTE_RESEAU = 25


Bat.Palette = Bat.Palette or {
	[OPAQUE] = { 255, 255, 255, 255 },
	[TRANCHE] = { 41, 54, 77, 255 },
	[VERRE] = { 115, 199, 255, 97 },
	[PORTE] = { 255, 184, 64, 255 },
	[TERRAIN] = { 128, 143, 168, 255 },
	[ARETE] = { 13, 20, 33, 217 },
	[ARETE_TRANCHE] = { 13, 20, 33, 217 },
}


if Bat.Modeles then
	for _, m in pairs(Bat.Modeles) do
		if m.Liberer then pcall(m.Liberer, m) end
	end
end
Bat.Modeles = {}
local etats = {}
local file_decodage = {}



local octet = string.byte

local function u16(s, p)
	local a, b = octet(s, p, p + 1)
	return a + b * 256
end

local function u32(s, p)
	local a, b, c, d = octet(s, p, p + 3)
	return a + b * 256 + c * 65536 + d * 16777216
end

local function f32(s, p)
	local a, b, c, d = octet(s, p, p + 3)
	local signe = d >= 128 and -1 or 1
	local expo = (d % 128) * 2 + math.floor(c / 128)
	local mant = (c % 128) * 65536 + b * 256 + a
	if expo == 0 then
		if mant == 0 then return 0 end
		return signe * mant * 2 ^ -149
	end
	return signe * (1 + mant / 8388608) * 2 ^ (expo - 127)
end



function Bat.Decoder(brut, pause)
	if not isstring(brut) or #brut < 24 or string.sub(brut, 1, 4) ~= "KGNB" then return nil, "plan illisible" end
	if octet(brut, 5) ~= 1 then return nil, "version de plan inconnue" end
	local ox, oy, oz, pas = f32(brut, 6), f32(brut, 10), f32(brut, 14), f32(brut, 18)
	local etages = octet(brut, 22)
	local nblocs = u16(brut, 23)
	local p = 25
	local taille = #brut
	local res = { ox = ox, oy = oy, oz = oz, pas = pas, etages = etages, triangles = 0, blocs = {} }
	for ib = 1, nblocs do
		if p + 9 > taille then return nil, "plan tronqué" end
		local genre, couche = octet(brut, p), octet(brut, p + 1)
		local nb, ns = u32(brut, p + 2), u32(brut, p + 6)
		p = p + 10
		local bloc = { genre = genre, couche = couche, nb = nb, sommets = ns, tris = 0, x = {}, y = {}, z = {} }
		local lignes = genre >= ARETE
		local besoin = lignes and ns * 6 or (nb + ns * 7)
		if p + besoin - 1 > taille or ns > 400000 or nb > 400000 then return nil, "plan tronqué" end
		if not lignes then
			local n, tris = {}, 0
			for i = 1, nb do
				local c = octet(brut, p + i - 1)
				n[i] = c
				tris = tris + c - 2
			end
			bloc.n, bloc.tris = n, tris
			res.triangles = res.triangles + tris
			p = p + nb
		end
		local bx, by, bz = bloc.x, bloc.y, bloc.z
		local px, py, pz = p, p + ns * 2, p + ns * 4
		for i = 1, ns do
			local q = (i - 1) * 2
			bx[i] = ox + u16(brut, px + q) * pas
			by[i] = oy + u16(brut, py + q) * pas
			bz[i] = oz + u16(brut, pz + q) * pas
			if pause and i % 2048 == 0 then pause() end
		end
		p = p + ns * 6
		if not lignes then
			local t = {}
			for i = 1, ns do t[i] = octet(brut, p + i - 1) end
			bloc.t = t
			p = p + ns
		end
		res.blocs[ib] = bloc
		if pause then pause() end
	end
	return res
end


function Bat.SommeBloc(d, bloc)
	local s = 0
	for i = 1, bloc.sommets do
		s = s + math.floor((bloc.x[i] - d.ox) / d.pas + 0.5) + math.floor((bloc.y[i] - d.oy) / d.pas + 0.5)
			+ math.floor((bloc.z[i] - d.oz) / d.pas + 0.5)
		if bloc.t then s = s + bloc.t[i] end
	end
	return s % 2147483647
end




local function visible(genre, couche, etage)
	if couche == TOUJOURS then return true end
	if etage == nil then return genre ~= TRANCHE and genre ~= ARETE_TRANCHE end
	if genre == TRANCHE or genre == ARETE_TRANCHE then return couche == etage end
	return couche <= etage
end
Bat.Visible = visible



local MAT
local function matieres()
	if MAT then return MAT end
	MAT = {


		plein = CreateMaterial("kvn_gnt_bat_plein_2", "UnlitGeneric", {
			["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$nocull"] = 1,
		}),
		verre = CreateMaterial("kvn_gnt_bat_verre_1", "UnlitGeneric", {
			["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1, ["$translucent"] = 1,
		}),
		ligne = CreateMaterial("kvn_gnt_bat_ligne_1", "UnlitGeneric", {
			["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1,
		}),
	}
	return MAT
end

local vtmp
local function fabriquer(bloc)
	vtmp = vtmp or Vector(0, 0, 0)
	local pal = Bat.Palette[bloc.genre] or Bat.Palette[OPAQUE]
	local pr, pg, pb, pa = pal[1] / 255, pal[2] / 255, pal[3] / 255, pal[4]
	local x, y, z, t = bloc.x, bloc.y, bloc.z, bloc.t
	local v = vtmp
	if bloc.genre >= ARETE then
		if bloc.nb < 1 then return end
		local m = Mesh()
		mesh.Begin(m, MATERIAL_LINES, bloc.nb)
		for i = 1, bloc.nb * 2 do
			v:SetUnpacked(x[i], y[i], z[i])
			mesh.Position(v)
			mesh.Color(pal[1], pal[2], pal[3], pa)
			mesh.AdvanceVertex()
		end
		mesh.End()
		bloc.maillage = m
		return
	end
	if bloc.tris < 1 then return end
	local m = Mesh()
	mesh.Begin(m, MATERIAL_TRIANGLES, bloc.tris)
	local k = 1
	local n = bloc.n
	for p = 1, bloc.nb do
		local c = n[p]
		for i = 2, c - 1 do
			local a, b2, c2 = k, k + i - 1, k + i
			local ta = t[a]
			v:SetUnpacked(x[a], y[a], z[a]); mesh.Position(v); mesh.Color(ta * pr, ta * pg, ta * pb, pa); mesh.AdvanceVertex()
			ta = t[b2]
			v:SetUnpacked(x[b2], y[b2], z[b2]); mesh.Position(v); mesh.Color(ta * pr, ta * pg, ta * pb, pa); mesh.AdvanceVertex()
			ta = t[c2]
			v:SetUnpacked(x[c2], y[c2], z[c2]); mesh.Position(v); mesh.Color(ta * pr, ta * pg, ta * pb, pa); mesh.AdvanceVertex()
		end
		k = k + c
	end
	mesh.End()
	bloc.maillage = m
end



local MODELE = {}
MODELE.__index = MODELE
local decalage


function MODELE:Dessiner(etage, o)
	if not self.pret then return end
	local e = etage and (math.Clamp(math.floor(etage), 1, math.max(1, self.etages)) - 1) or nil
	local mats = matieres()
	local blocs = self.blocs
	local sansTerrain = o and o.sansTerrain

	render.OverrideDepthEnable(true, true)
	render.SetMaterial(mats.plein)
	for i = 1, #blocs do
		local b = blocs[i]
		local g = b.genre
		if b.maillage and g ~= VERRE and g < ARETE and visible(g, b.couche, e) and not (sansTerrain and g == TERRAIN) then
			b.maillage:Draw()
		end
	end
	render.OverrideDepthEnable(false)
	if not (o and o.sansAretes) then


		local centre = self.fiche and self.fiche.centre
		local avance = centre and (EyePos() - centre)
		local dist = avance and avance:Length() or 0
		if dist > 1 then
			avance:Mul(math.Clamp(dist / 900, 0.6, 6) / dist)
			decalage = decalage or Matrix()
			decalage:SetTranslation(avance)
			cam.PushModelMatrix(decalage)
		end
		render.SetMaterial(mats.ligne)
		for i = 1, #blocs do
			local b = blocs[i]
			if b.maillage and b.genre >= ARETE and visible(b.genre, b.couche, e) then b.maillage:Draw() end
		end
		if dist > 1 then cam.PopModelMatrix() end
	end
	if not (o and o.sansVerre) then
		render.SetMaterial(mats.verre)
		for i = 1, #blocs do
			local b = blocs[i]
			if b.maillage and b.genre == VERRE and visible(VERRE, b.couche, e) then b.maillage:Draw() end
		end
	end
end


function MODELE:Rayon(origine, direction, etage)
	if not self.pret then return nil end
	local e = etage and (math.Clamp(math.floor(etage), 1, math.max(1, self.etages)) - 1) or nil
	local ox, oy, oz = origine.x, origine.y, origine.z
	local dx, dy, dz = direction.x, direction.y, direction.z
	local l = math.sqrt(dx * dx + dy * dy + dz * dz)
	if l < 1e-9 then return nil end
	dx, dy, dz = dx / l, dy / l, dz / l
	local meilleur, mnx, mny, mnz, mgenre = math.huge, 0, 0, 1, nil
	for _, b in ipairs(self.blocs) do
		local g = b.genre
		if g < ARETE and g ~= VERRE and visible(g, b.couche, e) then
			local x, y, z, n = b.x, b.y, b.z, b.n
			local k = 1
			for p = 1, b.nb do
				local c = n[p]
				local ax, ay, az = x[k], y[k], z[k]
				for i = 2, c - 1 do
					local i1, i2 = k + i - 1, k + i
					local e1x, e1y, e1z = x[i1] - ax, y[i1] - ay, z[i1] - az
					local e2x, e2y, e2z = x[i2] - ax, y[i2] - ay, z[i2] - az
					local hx, hy, hz = dy * e2z - dz * e2y, dz * e2x - dx * e2z, dx * e2y - dy * e2x
					local det = e1x * hx + e1y * hy + e1z * hz
					if det > 1e-9 or det < -1e-9 then
						local inv = 1 / det
						local sx, sy, sz = ox - ax, oy - ay, oz - az
						local u = (sx * hx + sy * hy + sz * hz) * inv
						if u >= 0 and u <= 1 then
							local qx, qy, qz = sy * e1z - sz * e1y, sz * e1x - sx * e1z, sx * e1y - sy * e1x
							local w = (dx * qx + dy * qy + dz * qz) * inv
							if w >= 0 and u + w <= 1 then
								local d = (e2x * qx + e2y * qy + e2z * qz) * inv
								if d > 0.01 and d < meilleur then
									meilleur = d
									mnx, mny, mnz = e1y * e2z - e1z * e2y, e1z * e2x - e1x * e2z, e1x * e2y - e1y * e2x
									mgenre = g
								end
							end
						end
					end
				end
				k = k + c
			end
		end
	end
	if meilleur == math.huge then return nil end
	local ln = math.sqrt(mnx * mnx + mny * mny + mnz * mnz)
	if ln < 1e-9 then mnx, mny, mnz, ln = 0, 0, 1, 1 end
	mnx, mny, mnz = mnx / ln, mny / ln, mnz / ln
	if mnx * dx + mny * dy + mnz * dz > 0 then mnx, mny, mnz = -mnx, -mny, -mnz end
	return Vector(ox + dx * meilleur, oy + dy * meilleur, oz + dz * meilleur), Vector(mnx, mny, mnz), mgenre
end

function MODELE:Liberer()
	for _, b in ipairs(self.blocs or {}) do
		if b.maillage then
			b.maillage:Destroy()
			b.maillage = nil
		end
	end
	self.pret = false
end



local function etat(id)
	local e = etats[id]
	if not e then
		e = { etat = "absent", progression = 0, rappels = {} }
		etats[id] = e
	end
	return e
end

function Bat.Etat(id)
	local m = Bat.Modeles[id]
	if m and m.pret then return "pret", 1 end
	local e = etats[id]
	if not e then return "absent", 0 end
	return e.etat, e.progression or 0
end

local function finir(id, modele, erreur)
	local e = etat(id)
	local rappels = e.rappels
	e.rappels = {}
	e.etat = modele and "pret" or "erreur"
	e.erreur = erreur
	e.progression = modele and 1 or 0
	e.recu, e.morceaux = nil, nil
	for _, f in ipairs(rappels) do
		local ok, err = pcall(f, modele, erreur)
		if not ok then ErrorNoHalt("[KvnGnTab] bâtiments : " .. tostring(err) .. "\n") end
	end
end



local function chemin(fiche)
	return DOSSIER .. "/" .. fiche.id .. "_" .. tostring(fiche.empreinte) .. ".dat"
end

local function lancerDecodage(id, comprime)
	local fiche = Bat.Par[id]
	local e = etat(id)
	e.etat, e.progression = "decodage", 0
	local co = coroutine.create(function()
		local fin = SysTime() + BUDGET
		local function pause()
			if SysTime() >= fin then
				coroutine.yield()
				fin = SysTime() + BUDGET
			end
		end
		local brut = util.Decompress(comprime, 16 * 1024 * 1024)
		if not brut then return nil, "plan illisible" end
		coroutine.yield()
		fin = SysTime() + BUDGET
		local d, err = Bat.Decoder(brut, pause)
		if not d then return nil, err end
		brut = nil
		local modele = setmetatable({ id = id, fiche = fiche, blocs = d.blocs, etages = d.etages, triangles = d.triangles,
			pret = false }, MODELE)
		for i, bloc in ipairs(d.blocs) do
			fabriquer(bloc)
			e.progression = i / #d.blocs
			coroutine.yield()
		end
		modele.pret = true
		return modele
	end)
	file_decodage[#file_decodage + 1] = { id = id, co = co }
end

hook.Add("Think", "KvnGnTab_BatDecodage", function()
	local t = file_decodage[1]
	if t then
		local ok, modele, err = coroutine.resume(t.co)
		if not ok then
			table.remove(file_decodage, 1)
			ErrorNoHalt("[KvnGnTab] bâtiments, décodage de " .. tostring(t.id) .. " : " .. tostring(modele) .. "\n")
			finir(t.id, nil, "Plan illisible")
		elseif coroutine.status(t.co) == "dead" then
			table.remove(file_decodage, 1)
			if modele then
				Bat.Modeles[t.id] = modele
				finir(t.id, modele)
			else

				local fiche = Bat.Par[t.id]
				if fiche then file.Delete(chemin(fiche)) end
				finir(t.id, nil, err or "Plan illisible")
			end
		end
	end

	local maintenant = RealTime()
	for id, e in pairs(etats) do
		if (e.etat == "attente" or e.etat == "reception") and e.depuis and maintenant - e.depuis > ATTENTE_RESEAU then
			finir(id, nil, "Le plan n'est pas arrivé")
		end
	end
end)



function Bat.Charger(id, rappel)
	id = tostring(id or "")
	local fiche = Bat.Par[id]
	if not fiche then
		if rappel then rappel(nil, "Bâtiment inconnu") end
		return
	end
	local m = Bat.Modeles[id]
	if m and m.pret then
		if rappel then rappel(m) end
		return
	end
	local e = etat(id)
	if rappel then e.rappels[#e.rappels + 1] = rappel end
	if e.etat == "attente" or e.etat == "reception" or e.etat == "decodage" then return end

	local garde = file.Read(chemin(fiche), "DATA")
	if garde and #garde > 32 then
		lancerDecodage(id, garde)
		return
	end
	e.etat, e.progression, e.depuis, e.recu, e.morceaux = "attente", 0, RealTime(), 0, {}
	net.Start(NET)
	net.WriteString(id)
	net.SendToServer()
end

net.Receive(NET, function()
	local id = net.ReadString()
	local i, total = net.ReadUInt(12), net.ReadUInt(12)
	local taille = net.ReadUInt(24)
	local crc = net.ReadString()
	local n = net.ReadUInt(16)
	local e = etats[id]
	local fiche = Bat.Par[id]
	if not e or not fiche or (e.etat ~= "attente" and e.etat ~= "reception") then return end
	if total == 0 then
		finir(id, nil, "Plan refusé par le serveur")
		return
	end
	if n < 1 or n > 60000 or i < 1 or i > total or taille < 32 or taille > 4 * 1024 * 1024 then return end
	local morceau = net.ReadData(n)
	if e.morceaux[i] then return end
	e.morceaux[i] = morceau
	e.recu = (e.recu or 0) + 1
	e.etat, e.depuis = "reception", RealTime()
	e.progression = e.recu / total
	if e.recu < total then return end
	local tout = table.concat(e.morceaux)
	if #tout ~= taille or util.CRC(tout) ~= crc then
		finir(id, nil, "Plan abîmé pendant l'envoi")
		return
	end
	file.CreateDir("kvn_gn_tablette")
	file.CreateDir(DOSSIER)

	for _, f in ipairs(file.Find(DOSSIER .. "/" .. id .. "_*.dat", "DATA") or {}) do file.Delete(DOSSIER .. "/" .. f) end
	file.Write(chemin(fiche), tout)
	lancerDecodage(id, tout)
end)


function Bat.Liberer(saufId)
	for id, m in pairs(Bat.Modeles) do
		if id ~= saufId then
			m:Liberer()
			Bat.Modeles[id] = nil
			etats[id] = nil
		end
	end
end

