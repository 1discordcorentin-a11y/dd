-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/82-vitrine.lua



























KAVEN.Vitrine = KAVEN.Vitrine or {}
local VT = KAVEN.Vitrine


VT.Assemblages = VT.Assemblages or {}
VT.Cadres = VT.Cadres or {}




VT.ModeleVape = "models/swamponions/vape.mdl"
VT.Vapes = {
	weapon_vape_juicy = { accent = Vector(1, 1, 1), parfums = true },
	weapon_vape_american = { accent = Vector(0.5, 0.5, 0.5), reservoir = Vector(-2, -2, -2) },
	weapon_vape_butterfly = { accent = Vector(0.2, 0.2, 0.3), reservoir = Vector(0.1, 0.1, 0.1) },
	weapon_vape_hallucinogenic = { accent = Vector(0.5, 1, 0), reservoir = Vector(-1, -1, -1) },
}


VT.Parfums = {
	Vector(150, 255, 100) / 255, Vector(255, 180, 100) / 255, Vector(250, 100, 200) / 255,
	Vector(255, 255, 100) / 255, Vector(210, 180, 140) / 255,
}






VT.Orientations = {
	couteau = { { Vector(0, 1, 0), -90 }, { Vector(0, 1, 0), 22 } },
	vape = { { Vector(0, 1, 0), -90 }, { Vector(0, 1, 0), 28 } },
}

local function orienter(genre)
	local a = Angle(0, 0, 0)
	for _, r in ipairs(VT.Orientations[genre] or {}) do a:RotateAroundAxis(r[1], r[2]) end
	return a
end



local function ajouterPiece(vit, modele, pos, ang, reglages)
	if not (isstring(modele) and modele ~= "") then return nil end
	util.PrecacheModel(modele)
	local e = ClientsideModel(modele, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return nil end
	e:SetNoDraw(true)
	e:SetPos(pos or vector_origin)
	e:SetAngles(ang or angle_zero)
	reglages = reglages or {}
	if reglages.skin then e:SetSkin(reglages.skin) end
	if reglages.bg then e:SetBodyGroups(reglages.bg) end
	if reglages.bgs then
		for id, v in pairs(reglages.bgs) do e:SetBodygroup(tonumber(id), v) end
	end
	if reglages.mat then e:SetMaterial(reglages.mat) end
	if reglages.sous then
		for i, mat in pairs(reglages.sous) do e:SetSubMaterial(tonumber(i), mat) end
	end

	e.KvnTranslucide = reglages.trans == true
	if reglages.echelle and reglages.echelle ~= 1 then
		local m = Matrix()
		m:Scale(isvector(reglages.echelle) and reglages.echelle or Vector(1, 1, 1) * reglages.echelle)
		e:EnableMatrix("RenderMultiply", m)
	end
	if reglages.os then
		for i, s in pairs(reglages.os) do e:ManipulateBoneScale(tonumber(i), s) end
	end
	if reglages.seq then
		local seq = isnumber(reglages.seq) and reglages.seq or e:LookupSequence(reglages.seq)
		if seq and seq >= 0 then e:ResetSequence(seq) e:SetCycle(reglages.cycle or 0) end
	end
	e:SetupBones()
	vit.pieces[#vit.pieces + 1] = e
	return e
end



local function bornes(vit)
	local mini, maxi
	for _, e in ipairs(vit.pieces) do
		local a, b = e:GetRenderBounds()
		local pos, ang = e:GetPos(), e:GetAngles()
		for _, c in ipairs({ Vector(a.x, a.y, a.z), Vector(b.x, a.y, a.z), Vector(a.x, b.y, a.z), Vector(b.x, b.y, a.z),
			Vector(a.x, a.y, b.z), Vector(b.x, a.y, b.z), Vector(a.x, b.y, b.z), Vector(b.x, b.y, b.z) }) do
			local w = LocalToWorld(c, angle_zero, pos, ang)
			if not mini then mini, maxi = Vector(w), Vector(w)
			else
				mini.x, mini.y, mini.z = math.min(mini.x, w.x), math.min(mini.y, w.y), math.min(mini.z, w.z)
				maxi.x, maxi.y, maxi.z = math.max(maxi.x, w.x), math.max(maxi.y, w.y), math.max(maxi.z, w.z)
			end
		end
	end
	return mini or Vector(-8, -8, -8), maxi or Vector(8, 8, 8)
end


function VT.Cle(o) return o.att or o.classe end



function VT.Creer(o)
	local vit = { pieces = {}, o = o, ne = RealTime() }
	if o.genre == "skin" then
		local a = VT.Assemblages[o.arme]
		local cuit = a and a.skins and a.skins[o.att]
		if cuit then
			for _, p in ipairs(cuit.pieces) do ajouterPiece(vit, p.m, p.p, p.a, p) end
		else

			local w = weapons.GetStored(o.arme)
			local att = ARC9 and ARC9.Attachments and ARC9.Attachments[o.att]
			ajouterPiece(vit, w and (w.WorldModelMirror or w.ViewModel), nil, nil,
				{ sous = att and { [0] = att.SubMaterial0, [1] = att.SubMaterial1 } or nil, bg = w and w.DefaultBodygroups })
		end
	elseif o.genre == "couteau" then
		local w = weapons.GetStored(o.classe)
		ajouterPiece(vit, w and w.WorldModel, nil, orienter("couteau"), { skin = w and w.SkinIndex or 0 })
	elseif o.genre == "vape" then
		local e = ajouterPiece(vit, VT.ModeleVape, nil, orienter("vape"))
		local r = VT.Vapes[o.classe]
		if IsValid(e) and r then
			e.VapeAccentColor = r.accent
			e.VapeTankColor = r.reservoir or VT.Parfums[1]
			e.KvnParfums = r.parfums
		end
	end
	if #vit.pieces == 0 then return nil end
	local cadre = VT.Cadres[VT.Cle(o)]
	if cadre then
		vit.centre, vit.taille = Vector(cadre.c), Vector(cadre.t)
	else
		local mini, maxi = bornes(vit)
		vit.centre, vit.taille = (mini + maxi) / 2, maxi - mini
	end
	vit.rayon = math.max(1, vit.taille:Length() / 2)
	return vit
end

function VT.Liberer(vit)
	if not vit then return end
	for _, e in ipairs(vit.pieces) do if IsValid(e) then e:Remove() end end
	vit.pieces = {}
end





VT.LacetBase = { skin = -90, couteau = -90, vape = -90 }
VT.Fov = 26





function VT.Camera(vit, w, h, r)
	r = r or {}
	local o = vit.o
	local reg = o and o.vitrine or {}
	local lacet = (r.lacet or 0) + (reg.lacet or 0)
	local tangage = (r.tangage or 8) + (reg.tangage or 0)
	local ang = Angle(tangage, (VT.LacetBase[o and o.genre] or -90) + lacet, 0)
	local avant, droite, haut = ang:Forward(), ang:Right(), ang:Up()
	local t = vit.taille / 2
	local larg, haute, prof = 0, 0, 0
	for _, sx in ipairs({ -1, 1 }) do
		for _, sy in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				local c = Vector(t.x * sx, t.y * sy, t.z * sz)
				larg = math.max(larg, math.abs(c:Dot(droite)))
				haute = math.max(haute, math.abs(c:Dot(haut)))
				prof = math.max(prof, math.abs(c:Dot(avant)))
			end
		end
	end
	local remplir = (r.remplir or 0.84) * (r.zoom or 1) * (reg.zoom or 1)
	local tanH = math.tan(math.rad(VT.Fov / 2)) * remplir
	local aspect = w / h

	local dist = math.max(larg / tanH, haute * aspect / tanH) + prof
	local decalage = r.decalage and (droite * r.decalage.x * larg + haut * r.decalage.y * haute) or vector_origin
	return vit.centre - avant * dist - decalage, ang, VT.Fov, dist
end












VT.Lumiere = {
	cle = { avant = 1, droite = -0.7, haut = 0.8, couleur = Vector(1, 0.95, 0.88), force = 3.1 },
	contre = { avant = -1.2, droite = 0.75, haut = 0.45, force = 4.3 },
	dessus = { avant = 0.15, droite = 0, haut = 1, couleur = Vector(0.9, 0.96, 1), force = 1 },
	remplissage = { avant = 0.8, droite = 1, haut = -0.2, couleur = Vector(0.55, 0.8, 0.86), force = 0.8 },
	ambiance = Vector(0.09, 0.115, 0.13),
	cube = { cotes = 0.2, dessus = 0.3, dessous = 0.07 },
}

local function direction(cam_, l)

	local pos = -cam_.avant * l.avant + cam_.droite * l.droite + cam_.haut * l.haut
	local d = -pos
	d:Normalize()
	return d
end








function VT.Dessiner(vit, x, y, w, h, r)
	if not (vit and vit.centre and w > 0 and h > 0) then return end
	r = r or {}
	local camPos, ang, fov, dist = VT.Camera(vit, w, h, r)
	local cam_ = { avant = ang:Forward(), droite = ang:Right(), haut = ang:Up() }


	for _, e in ipairs(vit.pieces) do
		if e.KvnParfums then
			local t = (RealTime() - vit.ne) / 1.6
			local i = math.floor(t) % #VT.Parfums + 1
			local j = i % #VT.Parfums + 1
			local f = math.Clamp((t % 1) * 3 - 2, 0, 1)
			e.VapeTankColor = LerpVector(f, VT.Parfums[i], VT.Parfums[j])
		end
	end

	cam.Start3D(camPos, ang, fov, x, y, w, h, math.max(1, dist - vit.rayon * 2), dist + vit.rayon * 3)

	render.ClearDepth(false)
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(vit.centre)
	local L = VT.Lumiere
	local amb = L.ambiance
	render.ResetModelLighting(amb.x, amb.y, amb.z)
	local cu = L.cube
	for _, face in ipairs({ BOX_FRONT, BOX_BACK, BOX_LEFT, BOX_RIGHT }) do
		render.SetModelLighting(face, cu.cotes, cu.cotes * 1.04, cu.cotes * 1.08)
	end
	render.SetModelLighting(BOX_TOP, cu.dessus, cu.dessus * 1.03, cu.dessus * 1.06)
	render.SetModelLighting(BOX_BOTTOM, cu.dessous, cu.dessous * 1.05, cu.dessous * 1.1)
	local teinte = r.teinte or Vector(0.5, 0.95, 0.9)
	local eclat = r.eclat or 0
	render.SetLocalModelLights({
		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = L.cle.couleur * (L.cle.force + eclat * 3), dir = direction(cam_, L.cle) },
		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = teinte * (L.contre.force + eclat * 2), dir = direction(cam_, L.contre) },
		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = L.dessus.couleur * L.dessus.force, dir = direction(cam_, L.dessus) },
		{ type = MATERIAL_LIGHT_DIRECTIONAL, color = L.remplissage.couleur * L.remplissage.force, dir = direction(cam_, L.remplissage) },
	})
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(r.alpha or 1)




	if r.masque then render.SetWriteDepthToDestAlpha(false) end
	for _, e in ipairs(vit.pieces) do
		if IsValid(e) and not e.KvnTranslucide then e:DrawModel() end
	end
	for _, e in ipairs(vit.pieces) do
		if IsValid(e) and e.KvnTranslucide then e:DrawModel() end
	end
	if r.masque then render.SetWriteDepthToDestAlpha(true) end
	render.SetBlend(1)
	render.SetLocalModelLights({})
	render.SuppressEngineLighting(false)
	cam.End3D()
end






VT.Vignettes = VT.Vignettes or {}
local demandees, file = {}, {}

local echecs = {}
local function rendreVignette(cle, o, cote, r, haute)
	local vit = VT.Creer(o)


	if not vit then echecs[cle] = RealTime() return end
	local w, h = cote, haute or cote
	local rt = GetRenderTargetEx("kvn_niv_vignette_" .. cle, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(2, 4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)
	render.PushRenderTarget(rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0, true, true)
	local reg = table.Copy(r or { lacet = 16, tangage = 10 })
	reg.masque = true
	VT.Dessiner(vit, 0, 0, w, h, reg)
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
	VT.Liberer(vit)
	local mat = CreateMaterial("kvn_niv_vignette_" .. cle, "UnlitGeneric", {
		["$basetexture"] = rt:GetName(), ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1,
	})
	mat:SetTexture("$basetexture", rt)
	VT.Vignettes[cle] = mat
end



local function travailler()
	local tache = table.remove(file, 1)
	if not tache then hook.Remove("PreRender", "kvn_niv_vignettes") return end
	demandees[tache.cle] = nil
	local ok, err = pcall(rendreVignette, tache.cle, tache.o, tache.cote, tache.r, tache.haute)
	if not ok then ErrorNoHalt("[KAVEN] vitrine : " .. tostring(err) .. "\n") end
end




function VT.Vignette(cle, o, cote, r, haute)
	local m = VT.Vignettes[cle]
	if m then return m end
	if not demandees[cle] and RealTime() - (echecs[cle] or -10) > 5 then
		demandees[cle] = true
		file[#file + 1] = { cle = cle, o = o, cote = cote or 256, r = r, haute = haute }
		hook.Add("PreRender", "kvn_niv_vignettes", travailler)
	end
	return nil
end

